/*
 * ALICE NEXUS governor: EGO search with adaptive OC residency budget.
 *
 * Copyright (C) 2016, Intel Corporation
 * Original scheduler/CPUFreq interface: Rafael J. Wysocki
 * Copyright (C) 2021, Samsung Electronic Corporation
 * A53 EGO search/idle-time mechanism backported for ALice / Exynos8895.
 * Licensed under the GNU General Public License version 2.
 */
#define pr_fmt(fmt) "alice_nexus: " fmt

#include <linux/cpufreq.h>
#include <linux/cpuidle.h>
#include <linux/cpu.h>
#include <linux/pm_opp.h>
#include <linux/rcupdate.h>
#include <trace/events/power.h>
#include <linux/kthread.h>
#include <linux/math64.h>
#include <linux/of.h>
#include <linux/pm_qos.h>
#include <linux/sched_energy.h>
#include <linux/slab.h>
#include <linux/moduleparam.h>
#include <linux/hrtimer.h>
#include <linux/timekeeping.h>
#include <linux/alice_nexus_modes.h>
#include <linux/alice_nexus_zram.h>
#include <linux/alice_nexus_graphics.h>
#include <linux/alice_nexus_power.h>
#include <linux/atomic.h>
#include <linux/export.h>

#include "sched.h"
#include "energy_aware_model.h"
#include "energy_aware_oc.h"
#include "energy_aware_idle.h"
#include "energy_aware_iowait.h"
#include "alice_nexus_budget.h"
#include "alice_nexus_fusion.h"
#include "alice_nexus_memory.h"
#include "alice_nexus_power.h"
#include "tune.h"

/* Exynos8895 adapter. The fusion math is reusable with other capacity
 * models and event sources; this profile does not define hardware OPPs.
 */
static const struct nexus_fusion_profile nexus_exynos8895 = {
	.lead_div = 8,
	.rise_div = 16,
	.eco_div = 8,
	.prediction_ns = 8000000ULL,
	.eco_scan_ns = 8000000ULL,
};

/* One atomic sample per policy leader. No GPU lock or polling in CPU path. */
/* No new wake source, sensor read, polling loop or kernel filesystem I/O.
 * The existing battery monitor provides cached mA/mV/SOC. Hot path only
 * reads a single atomic monotonic timestamp; expiry is fail-neutral.
 */
static DEFINE_SPINLOCK(nexus_power_lock);
static struct nexus_power_model nexus_power;
static atomic64_t nexus_conserve_since = ATOMIC64_INIT(0);
static bool eagov_battery_aware = true;
module_param_named(battery_aware, eagov_battery_aware, bool, 0644);
MODULE_PARM_DESC(battery_aware, "Bound automatic OC using validated battery observations");

void alice_nexus_power_reset(void)
{
	unsigned long flags;

	spin_lock_irqsave(&nexus_power_lock, flags);
	nexus_power_clear(&nexus_power);
	atomic64_set(&nexus_conserve_since, 0);
	spin_unlock_irqrestore(&nexus_power_lock, flags);
}
EXPORT_SYMBOL_GPL(alice_nexus_power_reset);

void alice_nexus_power_note(bool unplugged, int soc, int mv, int ma)
{
	unsigned long flags;
	u64 now_s = ktime_to_timespec(ktime_get_boottime()).tv_sec;
	u64 mono = ktime_get_ns();

	spin_lock_irqsave(&nexus_power_lock, flags);
	nexus_power_note(&nexus_power, now_s, unplugged, soc, mv, ma);
	atomic64_set(&nexus_conserve_since, nexus_power.valid &&
		     nexus_power.conserve ? mono : 0);
	spin_unlock_irqrestore(&nexus_power_lock, flags);
}
EXPORT_SYMBOL_GPL(alice_nexus_power_note);

static bool eagov_power_conserve(u64 now)
{
	return READ_ONCE(eagov_battery_aware) &&
		nexus_power_fresh(atomic64_read(&nexus_conserve_since), now);
}

static DEFINE_PER_CPU(atomic64_t, nexus_cpu_samples);
static atomic64_t nexus_display_sample = ATOMIC64_INIT(0);

static void nexus_publish_cpu(unsigned int cpu, u64 now,
			      unsigned int raw, unsigned int native)
{
	unsigned int pressure;

	if (!native)
		return;
	pressure = (unsigned int)div64_u64((u64)min(raw, native) * 100, native);
	atomic64_set(&per_cpu(nexus_cpu_samples, cpu),
		     ((now >> NEXUS_GRAPHICS_TICK_SHIFT) << 8) | (pressure + 1));
}

int alice_nexus_cpu_pressure(u64 now)
{
	unsigned int cpu;
	int peak = -1;
	u64 tick = now >> NEXUS_GRAPHICS_TICK_SHIFT;

	for_each_online_cpu(cpu) {
		u64 sample = atomic64_read(&per_cpu(nexus_cpu_samples, cpu));
		u64 stamp = sample >> 8;

		if ((sample & 0xff) && tick >= stamp &&
		    tick - stamp <= NEXUS_CPU_FRESH_TICKS)
			peak = max(peak, (int)(sample & 0xff) - 1);
	}
	return peak;
}
EXPORT_SYMBOL_GPL(alice_nexus_cpu_pressure);

/* DECON primary DSI mode on an already successful display update.
 * Not app FPS. One atomic store, no wakeups or display configuration writes.
 */
void alice_nexus_display_note(unsigned int width, unsigned int height,
			      unsigned int hz)
{
	u64 tick = ktime_get_ns() >> NEXUS_GRAPHICS_TICK_SHIFT;

	if (!width || width > 4095 || !height || height > 4095 ||
	    hz < 24 || hz > 240)
		return;
	atomic64_set(&nexus_display_sample,
		     (tick << 32) | ((u64)width << 20) |
		     ((u64)height << 8) | hz);
}
EXPORT_SYMBOL_GPL(alice_nexus_display_note);

void alice_nexus_display_read(u64 now, struct nexus_display_sample *out)
{
	u64 sample = atomic64_read(&nexus_display_sample);
	u32 age = (u32)(now >> NEXUS_GRAPHICS_TICK_SHIFT) -
		  (u32)(sample >> 32);

	*out = (struct nexus_display_sample){ 0 };
	if (!(sample & 0xff) || age > NEXUS_DISPLAY_FRESH_TICKS)
		return;
	out->width = (sample >> 20) & 0xfff;
	out->height = (sample >> 8) & 0xfff;
	out->hz = sample & 0xff;
}
EXPORT_SYMBOL_GPL(alice_nexus_display_read);

/* 8895 latency experiment: at most one 4 ms hint per CPU in 24 ms.
 * Require >=4 actual pages and >=64 us cumulative measured decode time
 * in a 4 ms batch. No periodic polling, direct DVFS or OC request.
 */
static const struct nexus_memory_profile nexus_8895_memory = {
	.batch_ns = 4000000ULL,
	.work_ns = 64000ULL,
	.sample_cap_ns = 32000ULL,
	.lease_ns = 4000000ULL,
	.interval_ns = 24000000ULL,
	.min_pages = 4,
	.lead_div = 8,
	.min_demand_div = 16,
};
static DEFINE_PER_CPU(struct nexus_memory_window, nexus_memory_windows);
static bool eagov_zram_aware = true;
module_param_named(zram_aware, eagov_zram_aware, bool, 0644);
MODULE_PARM_DESC(zram_aware, "Use bounded LZOKD-RLE swap-in latency hints");

bool alice_nexus_zram_enabled(void)
{
	return READ_ONCE(eagov_zram_aware);
}
EXPORT_SYMBOL_GPL(alice_nexus_zram_enabled);

void alice_nexus_zram_note_decode(u64 start_ns, u64 end_ns)
{
	unsigned long flags;

	if (!READ_ONCE(eagov_zram_aware))
		return;
	/* Producer is CPU-pinned by zcomp_stream_get(); local IRQ
	 * exclusion also serializes a scheduler tick reading this state.
	 * No rq/governor lock, timer, allocation or sleep under ZRAM locks.
	 */
	local_irq_save(flags);
	nexus_memory_note(&nexus_8895_memory,
			this_cpu_ptr(&nexus_memory_windows), start_ns, end_ns);
	local_irq_restore(flags);
}
EXPORT_SYMBOL_GPL(alice_nexus_zram_note_decode);

unsigned long boosted_cpu_util(int cpu);

/* Balanced: permit short automatic OC bursts, not sustained maximum clocks. */
static bool eagov_allow_oc;
static bool eagov_auto_oc = true;
module_param_named(auto_oc, eagov_auto_oc, bool, 0644);
MODULE_PARM_DESC(auto_oc, "Allow bounded automatic OC on responsive CPU demand");
module_param_named(allow_oc, eagov_allow_oc, bool, 0644);
MODULE_PARM_DESC(allow_oc, "Allow estimated overclock OPPs in EGO selection");
#define EAGOV_SCAN_NS 2000000ULL
#define EAGOV_MARGIN 12U
#define EAGOV_DOWN_NS 8000000ULL
#define EAGOV_OC_MARGIN 35U

struct eagov_policy {
	struct cpufreq_policy *policy;
	unsigned int qos_min_class;
	unsigned int qos_max_class;
	struct eagov_energy_model model;
	/* Native Samsung DTS entries are exact; later OC power is estimated. */
	unsigned int nr_native_states;
	struct gov_attr_set attr_set;
	struct list_head attr_hook;
	raw_spinlock_t lock;
	struct mutex work_lock;
	struct irq_work irq_work;
	struct kthread_work work;
	struct kthread_worker worker;
	struct task_struct *thread;
	unsigned int target_state;
	unsigned int applied_state;
	u64 last_scan;
	u64 last_freq_update;
	struct nexus_budget oc_budget;
	struct nexus_modes modes;
	struct hrtimer oc_timer;
	u64 oc_entries;
	bool oc_active;
	unsigned int last_peak, last_low, last_high;
	unsigned int last_demand, last_effective, last_fused_demand;
	unsigned int last_zram_peak;
	u64 zram_assists, zram_target_deadline;
	u64 forecast_scans, eco_skips, urgent_rises;
	unsigned int max_applied_khz;
	/* Samsung ego_policy org_freq/eng_freq observability. */
	unsigned int org_freq;
	unsigned int eng_freq;
	unsigned long long target_energy;
	s64 power_delta;
	bool enabled;
	bool queued;
};

struct eagov_cpu {
	struct update_util_data hook;
	struct eagov_policy *policy;
	u64 time, zram_deadline;
	unsigned int util, demand;
	bool valid;
	struct eagov_iowait iowait;
};

static DEFINE_PER_CPU(struct eagov_cpu, eagov_cpus);

struct ego_idle_cpu {
	raw_spinlock_t lock;
	struct ego_idle_history history;
};

static DEFINE_PER_CPU(struct ego_idle_cpu, ego_idle_cpus);

/* Native 4.4 replacement for A53 MLT CLKOFF/PWROFF event accounting. */
static void ego_idle_transition(void *unused, unsigned int state,
				unsigned int cpu)
{
	struct ego_idle_cpu *idle = &per_cpu(ego_idle_cpus, cpu);
	unsigned long flags;
	int next;

	if (state == (unsigned int)PWR_EVENT_EXIT)
		next = EGO_IDLE_RUNNING;
	else
		next = state ? EGO_IDLE_PWROFF : EGO_IDLE_CLKOFF;
	raw_spin_lock_irqsave(&idle->lock, flags);
	ego_idle_update(&idle->history, sched_clock_cpu(cpu), next);
	raw_spin_unlock_irqrestore(&idle->lock, flags);
}

/* A53 ego_compute_cpu_idle_ratio(), using eight native 4 ms periods. */
static unsigned int ego_compute_cpu_idle_ratio(unsigned int cpu)
{
	struct ego_idle_cpu *idle = &per_cpu(ego_idle_cpus, cpu);
	unsigned long flags;
	unsigned int ratio;

	raw_spin_lock_irqsave(&idle->lock, flags);
	ego_idle_update(&idle->history, sched_clock_cpu(cpu),
			idle->history.initialized ? idle->history.state :
			EGO_IDLE_RUNNING);
	ratio = ego_idle_clkoff_ratio(&idle->history);
	raw_spin_unlock_irqrestore(&idle->lock, flags);
	return ratio;
}

/* Resolve the same native Samsung QoS classes used by Exynos ACME. */
static int eagov_init_qos(struct eagov_policy *ea)
{
	struct device_node *node;
	const char *cpus;
	cpumask_t mask;
	int ret;

	for_each_node_by_type(node, "cpufreq-domain") {
		if (of_property_read_string(node, "sibling-cpus", &cpus) ||
		    cpulist_parse(cpus, &mask) ||
		    !cpumask_test_cpu(ea->policy->cpu, &mask))
			continue;
		ret = of_property_read_u32(node, "pm_qos-min-class",
					   &ea->qos_min_class);
		ret |= of_property_read_u32(node, "pm_qos-max-class",
					    &ea->qos_max_class);
		of_node_put(node);
		if (ret || !ea->qos_min_class || !ea->qos_max_class ||
		    ea->qos_min_class >= PM_QOS_NUM_CLASSES ||
		    ea->qos_max_class >= PM_QOS_NUM_CLASSES)
			return -EINVAL;
		return 0;
	}
	return -ENODEV;
}

/* Native replacement for A53's external fclamp/EMS frequency limits. */
static void eagov_qos_range(struct eagov_policy *ea, unsigned int *low,
			    unsigned int *high)
{
	struct cpufreq_policy *policy = ea->policy;
	int qos_min = pm_qos_request(ea->qos_min_class);
	int qos_max = pm_qos_request(ea->qos_max_class);

	*low = policy->min;
	*high = policy->max;
	/* Resolve constraints independently: a missing minimum must not
	 * discard a valid thermal/QoS maximum (or vice versa).
	 */
	if (qos_min >= 0)
		*low = clamp_val((unsigned int)qos_min, policy->min, policy->max);
	if (qos_max >= 0)
		*high = clamp_val((unsigned int)qos_max, policy->min, policy->max);
}

/* Preserve thermal and QoS ceilings; never create an unsupported OPP. */
static unsigned int eagov_limit_oc(struct eagov_policy *ea, unsigned int high)
{
	if (!READ_ONCE(eagov_allow_oc) &&
	    !(READ_ONCE(eagov_auto_oc) && ea->oc_active) && ea->nr_native_states)
		return min(high, max(ea->policy->min,
			ea->model.states[ea->nr_native_states - 1].frequency));
	return high;
}

/* Called under ea->lock. Monotonic budget is independent of scheduler clock. */
static void eagov_update_auto_oc(struct eagov_policy *ea, u64 time,
				 unsigned int peak, unsigned int high)
{
	const struct eagov_energy_state *native;
	u64 now = ktime_get_ns();
	bool fresh, eligible;

	if (!ea->nr_native_states || ea->nr_native_states >= ea->model.nr_states)
		return;
	native = &ea->model.states[ea->nr_native_states - 1];
	fresh = !ea->last_scan || ((s64)(time - ea->last_scan) >= 0 &&
		time - ea->last_scan <= 30000000ULL);
	eligible = READ_ONCE(eagov_auto_oc) && high > native->frequency;
	if (nexus_budget_step_policy(&ea->oc_budget, now, eligible, fresh, peak,
			      native->capacity, eagov_power_conserve(now))) {
		ea->oc_entries++;
		hrtimer_start(&ea->oc_timer, ns_to_ktime(ea->oc_budget.deadline),
			      HRTIMER_MODE_ABS);
	}
	/* Do not wake a CPU at the deadline of an already revoked lease.
	 * Never wait for a callback while holding ea->lock.
	 */
	if (ea->oc_active && !ea->oc_budget.active)
		hrtimer_try_to_cancel(&ea->oc_timer);
	ea->oc_active = ea->oc_budget.active;
}

/*
 * Revalidate queued targets against current QoS and the monotonic lease.
 * A stale OC target must not survive to the slow driver worker. Never
 * invent an OPP; a policy minimum imposed externally remains authoritative.
 * Called under ea->lock, from worker and timer.
 */
static void eagov_revalidate_target(struct eagov_policy *ea, u64 now)
{
	unsigned int low, high, state = ea->target_state;

	eagov_qos_range(ea, &low, &high);
	if (!READ_ONCE(eagov_auto_oc) ||
	    high <= ea->model.states[ea->nr_native_states - 1].frequency)
		nexus_budget_reset(&ea->oc_budget, now);
	else
		nexus_budget_expire(&ea->oc_budget, now);
	if (ea->oc_active && !ea->oc_budget.active)
		hrtimer_try_to_cancel(&ea->oc_timer);
	ea->oc_active = ea->oc_budget.active;
	if (!ea->oc_active)
		nexus_mode_revoke_burst(&ea->modes);
	high = eagov_limit_oc(ea, high);
	if (state == EAGOV_NO_STATE)
		return;
	while (state && ea->model.states[state].frequency > high)
		state--;
	if (ea->model.states[state].frequency > high)
		return; /* No modeled OPP: the driver/policy owns this conflict. */
	if (state != ea->target_state) {
		ea->target_state = state;
		ea->eng_freq = ea->model.states[state].frequency;
		ea->target_energy = 0; /* no energy prediction for emergency clamp */
	}
}

static enum hrtimer_restart eagov_oc_timer(struct hrtimer *timer)
{
	struct eagov_policy *ea = container_of(timer, struct eagov_policy,
					       oc_timer);
	unsigned long flags;
	u64 now;

	raw_spin_lock_irqsave(&ea->lock, flags);
	now = ktime_get_ns();
	/* A callback may already have started when its lease was canceled,
	 * or a new lease may have been armed while it waited for ea->lock.
	 */
	if (ea->enabled && ea->oc_active &&
	    (now >= ea->oc_budget.deadline || now < ea->oc_budget.accounted)) {
		eagov_revalidate_target(ea, now);
		if (!ea->queued && ea->target_state != EAGOV_NO_STATE &&
		    ea->target_state != ea->applied_state) {
			ea->queued = true;
			irq_work_queue(&ea->irq_work);
		}
	}
	raw_spin_unlock_irqrestore(&ea->lock, flags);
	return HRTIMER_NORESTART;
}

/* ACME registers the real CAL/ASV voltage for each supported OPP. */
static unsigned int eagov_opp_voltage(struct cpufreq_policy *policy,
				      unsigned int frequency)
{
	struct device *dev = get_cpu_device(cpumask_first(policy->cpus));
	struct dev_pm_opp *opp;
	unsigned long uv = 0;

	if (!dev)
		return 0;

	/* OPP pointers remain valid ONLY while holding rcu_read_lock(). */
	rcu_read_lock();
	opp = dev_pm_opp_find_freq_exact(dev,
					(unsigned long)frequency * 1000UL, true);
	if (!IS_ERR(opp))
		uv = dev_pm_opp_get_voltage(opp);
	rcu_read_unlock();
	return uv > (~0U) ? 0 : (unsigned int)uv;
}

/*
 * Extend the model ONLY with valid ACME/CAL OPPs above the native DTS
 * table. Missing or invalid ASV voltage causes initialization to FAIL,
 * never an invented OC OPP or fabricated "Samsung measured" power.
 *
 * The native busy power includes chip-specific effects not measured at
 * OC frequencies. P ~ f*V^2 is therefore an engineering estimate only.
 */
static int eagov_append_oc_states(struct eagov_policy *ea,
				   struct device_node *cost_node,
				   unsigned int allocated)
{
	struct cpufreq_policy *policy = ea->policy;
	struct eagov_energy_model *model = &ea->model;
	const struct eagov_energy_state *base;
	unsigned int base_uv, previous_freq;
	unsigned int nr = ea->nr_native_states;
	struct cpufreq_frequency_table *opp;
	int i, candidates;

	if (!nr)
		return -EINVAL;

	base = &model->states[nr - 1];
	previous_freq = base->frequency;
	candidates = of_property_count_u32_elems(cost_node,
						 "oc-frequency-data");
	/* Native-only is valid when no OC list is present in the DT. */
	if (candidates <= 0)
		return 0;

	/*
	 * Only documented OC candidate frequencies may enter the EGO table.
	 * The actual Exynos ACME/CAL OPP table and per-chip ASV voltage must
	 * also expose each candidate. Never invent or enable missing OPPs.
	 */
	base_uv = eagov_opp_voltage(policy, base->frequency);
	if (!base_uv) {
		pr_warn("CPU%u: missing base ASV voltage, native EGO only\n",
			policy->cpu);
		return 0;
	}

	for (i = 0; i < candidates; i++) {
		struct eagov_energy_state *state;
		unsigned int uv, core_power, cluster_power, capacity;
		bool supported = false;
		u32 freq;

		if (of_property_read_u32_index(cost_node, "oc-frequency-data",
					       i, &freq))
			return -EINVAL;
		if (freq <= previous_freq)
			return -EINVAL;
		previous_freq = freq;

		if (freq > policy->cpuinfo.max_freq)
			continue;

		cpufreq_for_each_valid_entry(opp, policy->freq_table) {
			if (opp->frequency == freq) {
				supported = true;
				break;
			}
		}
		if (!supported) {
			pr_warn("CPU%u: OC %u kHz absent from ACME/CAL, skip\n",
				policy->cpu, freq);
			continue;
		}

		uv = eagov_opp_voltage(policy, freq);
		core_power = eagov_estimate_oc_power(base->core_power,
				base->frequency, base_uv, freq, uv);
		cluster_power = eagov_estimate_oc_power(base->cluster_power,
				base->frequency, base_uv, freq, uv);
		capacity = eagov_estimate_oc_capacity(base->capacity,
				base->frequency, freq);

		/* No fake power or frequency entry if chip ASV is missing. */
		if (!uv || !core_power || !cluster_power || !capacity) {
			pr_warn("CPU%u: OC %u kHz has no valid ASV power estimate, skip\n",
				policy->cpu, freq);
			continue;
		}
		if (nr >= allocated)
			return -EOVERFLOW;

		state = &model->states[nr];
		state->frequency = freq;
		state->capacity = capacity;
		state->core_power = max(core_power,
					model->states[nr - 1].core_power + 1);
		state->cluster_power = max(cluster_power,
					model->states[nr - 1].cluster_power + 1);
		nr++;
	}

	model->nr_states = nr;
	pr_info("CPU%u: EGO %u native DTS + %u ASV OC_EST states; modeled top %u kHz\n",
		policy->cpu, ea->nr_native_states, nr - ea->nr_native_states,
		model->states[nr - 1].frequency);
	if (model->states[nr - 1].frequency < policy->cpuinfo.max_freq)
		pr_warn("CPU%u: CAL/ASV does not cover full CPUFreq range, EGO stays within modeled OPPs\n",
			policy->cpu);

	return 0;
}

/* Every Samsung native state is bound to a concrete frequency-data row. */
static int eagov_build_model(struct eagov_policy *ea)
{
	struct cpufreq_policy *policy = ea->policy;
	const struct sched_group_energy *core, *cluster;
	struct device_node *cpu_node, *cost_node;
	struct cpufreq_frequency_table *opp;
	unsigned int previous_freq = 0;
	unsigned int i, j, nr = 0, allocated = 0;
	int ret = -EINVAL;

	core = sge_array[policy->cpu][SD_LEVEL0];
	cluster = sge_array[policy->cpu][SD_LEVEL1];
	if (!core || !cluster || !core->nr_cap_states ||
	    core->nr_cap_states != cluster->nr_cap_states ||
	    !core->cap_states || !cluster->cap_states || !policy->freq_table)
		return -EINVAL;

	cpu_node = of_get_cpu_node(policy->cpu, NULL);
	if (!cpu_node)
		return -EINVAL;
	cost_node = of_parse_phandle(cpu_node, "sched-energy-costs", SD_LEVEL0);
	of_node_put(cpu_node);
	if (!cost_node)
		return -EINVAL;
	if (of_property_count_u32_elems(cost_node, "frequency-data") !=
	    core->nr_cap_states)
		goto put_node;

	cpufreq_for_each_valid_entry(opp, policy->freq_table)
		allocated++;
	allocated = max(allocated, (unsigned int)core->nr_cap_states);
	ea->model.states = kcalloc(allocated, sizeof(*ea->model.states),
				   GFP_KERNEL);
	if (!ea->model.states) {
		ret = -ENOMEM;
		goto put_node;
	}

	for (i = 0; i < core->nr_cap_states; i++) {
		struct eagov_energy_state *state = &ea->model.states[nr];
		u32 frequency;
		bool supported = false;

		if (of_property_read_u32_index(cost_node, "frequency-data", i,
					       &frequency) ||
		    frequency <= previous_freq || !core->cap_states[i].cap ||
		    core->cap_states[i].cap > SCHED_CAPACITY_SCALE ||
		    (i && core->cap_states[i].cap <=
			  core->cap_states[i - 1].cap))
			goto free_states;
		previous_freq = frequency;
		for (j = 0; j < cluster->nr_cap_states; j++)
			if (cluster->cap_states[j].cap ==
			    core->cap_states[i].cap)
				break;
		if (j == cluster->nr_cap_states)
			goto free_states;

		cpufreq_for_each_valid_entry(opp, policy->freq_table)
			if (opp->frequency == frequency) {
				supported = true;
				break;
			}
		if (!supported)
			continue;

		state->frequency = frequency;
		state->capacity = core->cap_states[i].cap;
		state->core_power = core->cap_states[i].power;
		state->cluster_power = cluster->cap_states[j].power;
		nr++;
	}
	if (!nr || policy->cpuinfo.min_freq < ea->model.states[0].frequency ||
	    ea->model.states[nr - 1].frequency != previous_freq)
		goto free_states;

	ea->nr_native_states = nr;
	ea->model.nr_states = nr;
	ret = eagov_append_oc_states(ea, cost_node, allocated);
	if (ret)
		goto free_states;

	ea->model.core_idle = core->nr_idle_states && core->idle_states ?
				core->idle_states[0].power : 0;
	ea->model.core_pwroff = core->nr_idle_states > 1 && core->idle_states ?
				  core->idle_states[1].power : 0;
	ea->model.cluster_idle =
		cluster->nr_idle_states && cluster->idle_states ?
		cluster->idle_states[0].power : 0;
	ret = 0;
	goto put_node;

free_states:
	kfree(ea->model.states);
	ea->model.states = NULL;
	ea->model.nr_states = 0;
put_node:
	of_node_put(cost_node);
	return ret;
}

static unsigned int eagov_read_util(struct eagov_policy *ea, u64 time,
				    unsigned int flags)
{
	struct rq *rq = cpu_rq(smp_processor_id());
	unsigned int capacity =
		ea->model.states[ea->model.nr_states - 1].capacity;
	unsigned long util, rt;
	s64 delta;
	bool pelt = true;

	if (flags & SCHED_CPUFREQ_DL)
		return capacity;
#ifdef CONFIG_SCHED_WALT
	pelt = !sysctl_sched_use_walt_cpu_util || walt_disabled;
#endif
	util = boosted_cpu_util(smp_processor_id());
	if (pelt) {
		sched_avg_update(rq);
		delta = max_t(s64, time - rq->age_stamp, 0);
		rt = div64_u64(rq->rt_avg, sched_avg_period() + delta);
		util += (rt * capacity) >> SCHED_CAPACITY_SHIFT;
	}
	return min_t(unsigned long, util, capacity);
}

/* Read only the local rq in its scheduler update callback. WALT's
 * current and cumulative runnable sums use the same full-window scale
 * as cpu_util_freq(). PELT, DL and negative SchedTune stay unchanged.
 */
static unsigned int eagov_read_demand(struct eagov_policy *ea,
		unsigned int util, unsigned int flags)
{
#ifdef CONFIG_SCHED_WALT
	int cpu = smp_processor_id();
	struct rq *rq = cpu_rq(cpu);
	unsigned int native = ea->model.states[ea->nr_native_states - 1].capacity;
	unsigned int divisor, observed, queued_util = 0, runnable;

	if ((flags & SCHED_CPUFREQ_DL) || READ_ONCE(walt_disabled) ||
	    !READ_ONCE(sysctl_sched_use_walt_cpu_util) ||
	    util >= native || schedtune_cpu_boost(cpu) < 0)
		return util;
	runnable = rq->nr_running;
	divisor = READ_ONCE(walt_ravg_window) >> SCHED_CAPACITY_SHIFT;
	if (!divisor || !runnable)
		return util;
	observed = min_t(u64, div64_u64(rq->curr_runnable_sum, divisor),
			  native);
	if (runnable >= 2 && observed >= util &&
	    observed >= max(1U, native / nexus_exynos8895.rise_div))
		queued_util = min_t(u64, div64_u64(rq->cumulative_runnable_avg,
						  divisor), native);
	return nexus_walt_demand(&nexus_exynos8895, util, observed,
				queued_util, native, runnable);
#else
	return util;
#endif
}

static u64 eagov_sample_window(void)
{
#ifdef CONFIG_SCHED_WALT
	if (!walt_disabled && sysctl_sched_use_walt_cpu_util)
		return (u64)walt_ravg_window + (walt_ravg_window >> 3);
#endif
	return 2 * TICK_NSEC;
}

static u64 eagov_busy_power(struct eagov_policy *ea, unsigned int index)
{
	struct eagov_energy_state *state = &ea->model.states[index];

	return (u64)state->core_power * cpumask_weight(ea->policy->cpus) +
		state->cluster_power;
}

/* Called under ea->lock. The energy model is the only decision path. */
static void eagov_request(struct eagov_policy *ea, u64 time, bool recheck)
{
	struct eagov_energy_choice choice;
	struct ego_cpu_work cpus[NR_CPUS];
	struct ego_workload work = { .cpus = cpus };
	unsigned int cpu, low, high, raw_peak = 0, native;
	unsigned int demand_peak = 0, io_peak = 0, fused_peak = 0, zram_peak = 0;
	u64 now = ktime_get_ns();
	bool zram_on = READ_ONCE(eagov_zram_aware);
	bool expired = ea->zram_target_deadline &&
		(!zram_on || !nexus_memory_live(&nexus_8895_memory,
						now, ea->zram_target_deadline));
	u64 zram_deadline = 0;
	s64 window = eagov_sample_window();

	native = ea->model.states[ea->nr_native_states - 1].capacity;

	for_each_cpu(cpu, ea->policy->cpus) {
		struct eagov_cpu *sample = &per_cpu(eagov_cpus, cpu);

		struct ego_cpu_work *input = &cpus[work.nr_cpus++];

		/*
		 * Peer callbacks capture their timestamp before taking ea->lock.
		 * Allow bounded skew in either direction, but never retain a
		 * far-future sample after a clock discontinuity.
		 */
		s64 age = (s64)(time - sample->time);
		bool fresh = sample->valid && age >= -window && age <= window;
		unsigned int demand;

		input->util = fresh ? sample->util : 0;
		raw_peak = max(raw_peak, input->util);
		demand = input->util;
		if (fresh && nexus_prediction_fresh(&nexus_exynos8895, age))
			demand = max(demand, sample->demand);
		demand_peak = max(demand_peak, demand);
		if (fresh && zram_on &&
		    nexus_prediction_fresh(&nexus_exynos8895, age) &&
		    nexus_memory_live(&nexus_8895_memory, now, sample->zram_deadline)) {
			unsigned int hinted = nexus_memory_demand(&nexus_8895_memory,
						input->util, demand, native);

			if (hinted > demand) {
				zram_peak = max(zram_peak, hinted);
				if (!zram_deadline || sample->zram_deadline < zram_deadline)
					zram_deadline = sample->zram_deadline;
			}
			demand = hinted;
		}
		fused_peak = max(fused_peak, demand);
		if (!fresh) {
			sample->valid = false;
			sample->iowait.boost = 0;
			sample->iowait.pending = false;
		} else {
			/* LongPlus schedutil expires peer I/O boost after one tick.
			 * Keep WALT's utilization window independent of that expiry.
			 */
			eagov_iowait_expire(&sample->iowait, time, TICK_NSEC);
			input->util = eagov_iowait_apply(&sample->iowait,
				input->util,
				ea->model.states[ea->nr_native_states - 1].capacity);
		}
		io_peak = max(io_peak, input->util);
		input->util = max(input->util, demand);
		input->clkoff_ratio = ego_compute_cpu_idle_ratio(cpu);
		work.peak = max(work.peak, input->util);
	}
	if (!recheck)
		nexus_publish_cpu(ea->policy->cpu, now, raw_peak, native);
	/*
	 * Direct Samsung A53 EGO get_next_freq() floor: its original
	 * ego_map_util_freq() originally uses a 25% PELT margin before the
	 * ego_find_energy_freq() energy search.  Exynos8895 model capacity
	 * and CAL frequencies replace the A53 energy_table lookups.
	 * NX04 adjusts the workload margin by event-driven NEXUS mode; the
	 * independent capacity floor still includes its 12.5% reserve.
	 */
	eagov_qos_range(ea, &low, &high);
	/* A storage wakeup alone must not arm an automatic OC burst. */
	if (!recheck)
		eagov_update_auto_oc(ea, time, raw_peak, high);
	high = eagov_limit_oc(ea, high);
	/* A forecast is not an I/O boost, and cannot grant OC. */
	nexus_mode_sample(&ea->modes, now, raw_peak, io_peak,
			  native, ea->oc_active);
	work.org_freq = ego_map_util_freq_8895(
		work.peak,
		ea->model.states[ea->model.nr_states - 1].frequency,
		ea->model.states[ea->model.nr_states - 1].capacity,
		nexus_mode_margin(ea->modes.mode,
			(u64)raw_peak * 100 >= (u64)native * 80));
	ea->last_scan = time;
	ea->last_peak = raw_peak;
	ea->last_demand = demand_peak;
	ea->last_fused_demand = fused_peak;
	ea->last_zram_peak = zram_peak;
	ea->zram_target_deadline = zram_deadline;
	if (zram_peak)
		ea->zram_assists++;
	ea->last_effective = work.peak;
	if (demand_peak > raw_peak)
		ea->forecast_scans++;
	ea->last_low = low;
	ea->last_high = high;
	choice = ego_find_energy_freq(&ea->model, &work, low, high);
	/* A conflicting QoS floor cannot defeat a thermal/QoS ceiling. */
	if (choice.state == EAGOV_NO_STATE)
		choice = ego_find_energy_freq(&ea->model, &work,
					    ea->policy->min, high);
	if (WARN_ON_ONCE(choice.state == EAGOV_NO_STATE))
		return;

	/* Match ESG1's 8 ms down response; never defer a reduced QoS ceiling. */
	if (!expired && !recheck && ea->target_state != EAGOV_NO_STATE &&
	    choice.state < ea->target_state &&
	    (s64)(time - ea->last_freq_update) >= 0 &&
	    time - ea->last_freq_update < EAGOV_DOWN_NS &&
	    ea->model.states[ea->target_state].frequency <= high) {
		choice.state = ea->target_state;
		choice.energy = ego_compute_energy(&ea->model, choice.state, &work);
	}
	if (choice.state != ea->target_state)
		ea->last_freq_update = time;

	/* QoS can change the hardware OPP outside this governor's worker. */
	if (!ea->queued && ea->applied_state != EAGOV_NO_STATE &&
	    ea->policy->cur != ea->model.states[ea->applied_state].frequency)
		ea->applied_state = EAGOV_NO_STATE;
	ea->target_energy = choice.energy;
	ea->org_freq = work.org_freq;
	ea->eng_freq = ea->model.states[choice.state].frequency;
	ea->target_state = choice.state;
	if (ea->enabled && !ea->queued && ea->applied_state != choice.state) {
		ea->queued = true;
		irq_work_queue(&ea->irq_work);
	}
}

/* Bound repeated full model scans, but never delay DL, QoS or a sharp rise. */
static bool eagov_should_scan(struct eagov_policy *ea, u64 time,
			      unsigned int util, unsigned int demand,
			      unsigned int flags)
{
	unsigned int low, high;
	unsigned int native = ea->model.states[ea->nr_native_states - 1].capacity;
	unsigned int threshold = max(1U,
		ea->model.states[ea->model.nr_states - 1].capacity / 16U);
	u64 interval = nexus_mode_scan_ns(ea->modes.mode);
	s64 elapsed = (s64)(time - ea->last_scan);

	eagov_qos_range(ea, &low, &high);
	high = eagov_limit_oc(ea, high);
	if (!ea->last_scan || elapsed < 0 ||
	    (flags & SCHED_CPUFREQ_DL) ||
	    low != ea->last_low || high != ea->last_high ||
	    ea->target_state == EAGOV_NO_STATE ||
	    (util > ea->last_peak && util - ea->last_peak >= threshold))
		return true;

	/* A real, locally observed WALT rise can wake the same energy
	 * selector early; no extra timer, no second frequency controller.
	 */
	if (demand > util &&
	    nexus_demand_rise(&nexus_exynos8895, ea->last_fused_demand, demand,
			native, ea->model.states[ea->target_state].capacity)) {
		ea->urgent_rises++;
		return true;
	}

	/* Only coalesce a confirmed quiet lowest-OPP state, not pending
	 * work, QoS changes, OC, busy cores, or a down transition.
	 */
	if (ea->modes.mode == NEXUS_ECO && !ea->oc_active && !ea->queued &&
	    ea->target_state == 0 && ea->applied_state == 0 &&
	    ea->policy->cur == ea->model.states[0].frequency &&
	    low <= ea->policy->cur && ea->policy->cur <= high &&
	    ea->last_effective <= native / nexus_exynos8895.eco_div &&
	    demand <= native / nexus_exynos8895.eco_div &&
	    elapsed >= (s64)interval &&
	    elapsed < (s64)nexus_exynos8895.eco_scan_ns) {
		ea->eco_skips++;
		return false;
	}
	return elapsed >= (s64)interval;
}

/* A pending native I/O boost that exceeds the current modeled target
 * should get an immediate EGO scan even when raw CPU utilization is flat.
 * In Eco, also react to meaningful I/O above the last raw utilization.
 * Other already-satisfied boosts retain normal scan pacing.
 */
static bool eagov_iowait_needs_scan(struct eagov_policy *ea,
				   const struct eagov_iowait *io)
{
	return io->pending && ea->target_state != EAGOV_NO_STATE &&
		(io->boost > ea->model.states[ea->target_state].capacity ||
		 (ea->modes.mode == NEXUS_ECO && io->boost > ea->last_peak));
}

static void eagov_update(struct update_util_data *hook, u64 time,
			 unsigned int flags)
{
	struct eagov_cpu *sample = container_of(hook, struct eagov_cpu, hook);
	struct eagov_policy *ea = sample->policy;
	unsigned int util = eagov_read_util(ea, time, flags);
	unsigned int demand = eagov_read_demand(ea, util, flags);
	unsigned int fused = demand;
	u64 deadline = 0;

	/* The hint can only influence a subsequent ordinary scheduler
	 * callback on the decoder CPU. Never independently drive a clock.
	 */
	if (READ_ONCE(eagov_zram_aware) && !(flags & SCHED_CPUFREQ_DL)) {
		unsigned long irqflags;
		struct nexus_memory_window *window;

		local_irq_save(irqflags);
		window = this_cpu_ptr(&nexus_memory_windows);
		deadline = window->deadline;
		if (deadline && !nexus_memory_live(&nexus_8895_memory,
						     ktime_get_ns(), deadline))
			deadline = window->deadline = 0;
		local_irq_restore(irqflags);
		if (deadline && current->mm && !(current->flags & PF_MEMALLOC) &&
		    schedtune_cpu_boost(smp_processor_id()) >= 0 &&
		    cpu_rq(smp_processor_id())->nr_running)
			fused = nexus_memory_demand(&nexus_8895_memory,
				util, demand,
				ea->model.states[ea->nr_native_states - 1].capacity);
		else
			deadline = 0;
	}

	raw_spin_lock(&ea->lock);
	eagov_iowait_update(&sample->iowait, time,
		flags & SCHED_CPUFREQ_IOWAIT,
		ea->model.states[ea->nr_native_states - 1].capacity,
		TICK_NSEC);
	sample->util = util;
	sample->demand = demand;
	sample->zram_deadline = deadline;
	sample->time = time;
	sample->valid = true;
	if (ea->enabled && (eagov_should_scan(ea, time, util, fused, flags) ||
			    eagov_iowait_needs_scan(ea, &sample->iowait)))
		eagov_request(ea, time, false);
	raw_spin_unlock(&ea->lock);
}

/* A queued memory-assisted choice can outlive its signal while the
 * driver worker sleeps. Re-evaluate from still-fresh samples before/after
 * the transition, with no new OC grant and no stale down hold.
 */
static void eagov_worker_revalidate(struct eagov_policy *ea)
{
	u64 now = ktime_get_ns();

	eagov_revalidate_target(ea, now);
	if (ea->zram_target_deadline &&
	    (!READ_ONCE(eagov_zram_aware) ||
	     !nexus_memory_live(&nexus_8895_memory, now, ea->zram_target_deadline)))
		eagov_request(ea, sched_clock_cpu(ea->policy->cpu), true);
}

/* The sleeping Exynos driver applies the OPP selected by EGO Energy Aware. */
static void eagov_work(struct kthread_work *work)
{
	struct eagov_policy *ea = container_of(work, struct eagov_policy, work);
	unsigned int state, frequency, previous;
	unsigned long flags;
	int attempt, ret;

	mutex_lock(&ea->work_lock);
	for (attempt = 0; attempt < 2; attempt++) {
		raw_spin_lock_irqsave(&ea->lock, flags);
		if (ea->enabled)
			eagov_worker_revalidate(ea);
		state = ea->target_state;
		if (!ea->enabled || state == EAGOV_NO_STATE) {
			ea->queued = false;
			raw_spin_unlock_irqrestore(&ea->lock, flags);
			break;
		}
		frequency = ea->model.states[state].frequency;
		previous = ea->applied_state;
		raw_spin_unlock_irqrestore(&ea->lock, flags);

		ret = __cpufreq_driver_target(ea->policy, frequency,
					      CPUFREQ_RELATION_L);

		raw_spin_lock_irqsave(&ea->lock, flags);
		/* QoS may clamp the driver: acknowledge only an applied OPP. */
		ea->applied_state = !ret && ea->policy->cur == frequency ?
				    state : EAGOV_NO_STATE;
		if (ea->applied_state != EAGOV_NO_STATE)
			ea->max_applied_khz = max(ea->max_applied_khz, frequency);
		if (ea->applied_state != EAGOV_NO_STATE && previous != state)
			ea->power_delta = previous == EAGOV_NO_STATE ? 0 :
				(s64)eagov_busy_power(ea, state) -
				(s64)eagov_busy_power(ea, previous);
		if (ea->enabled)
			eagov_worker_revalidate(ea);
		if (ret || !ea->enabled || ea->target_state == state) {
			ea->queued = false;
			raw_spin_unlock_irqrestore(&ea->lock, flags);
			break;
		}
		if (attempt == 1)
			irq_work_queue(&ea->irq_work);
		raw_spin_unlock_irqrestore(&ea->lock, flags);
	}
	mutex_unlock(&ea->work_lock);
}

static void eagov_irq_work(struct irq_work *irq)
{
	struct eagov_policy *ea =
		container_of(irq, struct eagov_policy, irq_work);

	queue_kthread_work(&ea->worker, &ea->work);
}

static struct eagov_policy *eagov_from_attrs(struct gov_attr_set *set)
{
	return container_of(set, struct eagov_policy, attr_set);
}

static ssize_t idle_ratios_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);
	unsigned int cpu;
	int len = 0;

	len += scnprintf(buf, PAGE_SIZE, "cpu clkoff pwroff (scale 1024)\n");
	for_each_cpu(cpu, ea->policy->cpus) {
		unsigned int ratio = ego_compute_cpu_idle_ratio(cpu);

		len += scnprintf(buf + len, PAGE_SIZE - len, "%u %u %u\n",
				 cpu, ratio, EAGOV_ENERGY_SCALE - ratio);
	}
	return len;
}

/* Samsung ego_policy: show the workload floor and energy-chosen OPP. */
static ssize_t org_freq_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);

	return sprintf(buf, "%u\n", READ_ONCE(ea->org_freq));
}

static ssize_t eng_freq_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);

	return sprintf(buf, "%u\n", READ_ONCE(ea->eng_freq));
}

/* Policy acknowledgements are separate from the live CAL clock readout. */
static ssize_t oc_status_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);
	unsigned int low, high;

	eagov_qos_range(ea, &low, &high);
	return scnprintf(buf, PAGE_SIZE,
		"auto_oc=%u allow_oc=%u active=%u bursts=%llu "
		"native_max_khz=%u modeled_max_khz=%u policy_max_khz=%u "
		"qos_min_khz=%u qos_max_khz=%u target_khz=%u "
		"policy_cur_khz=%u max_applied_khz=%u raw_peak=%u\n",
		READ_ONCE(eagov_auto_oc), READ_ONCE(eagov_allow_oc),
		READ_ONCE(ea->oc_active),
		(unsigned long long)READ_ONCE(ea->oc_entries),
		ea->model.states[ea->nr_native_states - 1].frequency,
		ea->model.states[ea->model.nr_states - 1].frequency,
		READ_ONCE(ea->policy->max), low, high,
		READ_ONCE(ea->eng_freq), READ_ONCE(ea->policy->cur),
		READ_ONCE(ea->max_applied_khz), READ_ONCE(ea->last_peak));
}

/* Shared pack-wide observation, not per-cluster energy attribution. */
static ssize_t power_stats_show(struct gov_attr_set *set, char *buf)
{
	struct nexus_power_model p;
	unsigned long flags;
	u64 now = ktime_to_timespec(ktime_get_boottime()).tv_sec;
	u64 age;

	spin_lock_irqsave(&nexus_power_lock, flags);
	p = nexus_power;
	spin_unlock_irqrestore(&nexus_power_lock, flags);
	age = p.valid && now >= p.last_s ? now - p.last_s : ~(u64)0;
	return scnprintf(buf, PAGE_SIZE,
		"enabled=%u valid=%u rate_valid=%u soc=%u sampled_mw=%u "
		"drain_permille_h=%u remaining_min=%u samples=%llu windows=%llu "
		"age_s=%llu conserve=%u refill_div=%u\n",
		READ_ONCE(eagov_battery_aware), p.valid && age <= 600,
		p.rate_valid && age <= 600, p.soc, p.mw, p.drain_permille_h,
		p.remaining_min, (unsigned long long)p.samples,
		(unsigned long long)p.windows, (unsigned long long)age,
		eagov_power_conserve(ktime_get_ns()),
		eagov_power_conserve(ktime_get_ns()) ? 16 : 8);
}

static ssize_t nexus_budget_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);
	unsigned long flags;
	u64 credit, deadline;
	bool active;

	raw_spin_lock_irqsave(&ea->lock, flags);
	credit = ea->oc_budget.credit;
	deadline = ea->oc_budget.deadline;
	active = ea->oc_budget.active;
	raw_spin_unlock_irqrestore(&ea->lock, flags);
	return scnprintf(buf, PAGE_SIZE,
		"engine=alice_nexus credit_ns=%llu deadline_ns=%llu active=%u\n",
		(unsigned long long)credit, (unsigned long long)deadline, active);
}

/* Active cluster mode and model-scan counts, not hardware residency.
 * Actual system sleep is recorded separately by /sys/power/nexus_sleep_stats.
 */
static ssize_t nexus_mode_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);
	struct nexus_modes modes;
	unsigned long flags;
	bool enabled;

	raw_spin_lock_irqsave(&ea->lock, flags);
	modes = ea->modes;
	enabled = ea->enabled;
	raw_spin_unlock_irqrestore(&ea->lock, flags);
	return scnprintf(buf, PAGE_SIZE,
		"mode=%s transitions=%llu eco_scans=%llu balanced_scans=%llu "
		"energy_aware_scans=%llu burst_scans=%llu\n",
		enabled ? nexus_mode_name(modes.mode) : "stopped",
		(unsigned long long)modes.transitions,
		(unsigned long long)modes.scans[NEXUS_ECO],
		(unsigned long long)modes.scans[NEXUS_BALANCED],
		(unsigned long long)modes.scans[NEXUS_ENERGY_AWARE],
		(unsigned long long)modes.scans[NEXUS_PERFORMANCE_BURST]);
}

/* Read-only observation of the fused decision path (not measured energy). */
static ssize_t fusion_stats_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);
	unsigned long flags;
	unsigned int raw, demand, effective;
	u64 forecasts, skips, rises;

	raw_spin_lock_irqsave(&ea->lock, flags);
	raw = ea->last_peak;
	demand = ea->last_demand;
	effective = ea->last_effective;
	forecasts = ea->forecast_scans;
	skips = ea->eco_skips;
	rises = ea->urgent_rises;
	raw_spin_unlock_irqrestore(&ea->lock, flags);
	return scnprintf(buf, PAGE_SIZE,
		"raw_peak=%u walt_demand_peak=%u effective_peak=%u "
		"forecast_scans=%llu eco_skips=%llu urgent_rises=%llu\n",
		raw, demand, effective, (unsigned long long)forecasts,
		(unsigned long long)skips, (unsigned long long)rises);
}

static ssize_t memory_stats_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);
	unsigned long flags;
	unsigned int cpu, peak, fused;
	u64 assists, samples = 0, grants = 0;

	raw_spin_lock_irqsave(&ea->lock, flags);
	peak = ea->last_zram_peak;
	fused = ea->last_fused_demand;
	assists = ea->zram_assists;
	raw_spin_unlock_irqrestore(&ea->lock, flags);
	/* Approximate cumulative per-CPU observations, not an atomic
	 * cluster snapshot. Unsigned producer counters can wrap.
	 */
	for_each_cpu(cpu, ea->policy->related_cpus) {
		struct nexus_memory_window *w = &per_cpu(nexus_memory_windows, cpu);

		samples += READ_ONCE(w->samples);
		grants += READ_ONCE(w->grants);
	}
	return scnprintf(buf, PAGE_SIZE,
		"enabled=%u zram_demand_peak=%u fused_demand_peak=%u "
		"zram_assist_scans=%llu decode_samples=%llu hint_grants=%llu\n",
		READ_ONCE(eagov_zram_aware), peak, fused,
		(unsigned long long)assists, (unsigned long long)samples,
		(unsigned long long)grants);
}

static ssize_t energy_state_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);
	unsigned int state = READ_ONCE(ea->applied_state);

	return sprintf(buf, "%u\n", state == EAGOV_NO_STATE ? 0 : state + 1);
}

/* Legacy read-only alias for existing ALice modules. */
static ssize_t energy_step_show(struct gov_attr_set *set, char *buf)
{
	return energy_state_show(set, buf);
}

static ssize_t energy_delta_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);

	return sprintf(buf, "%lld\n", (long long)READ_ONCE(ea->power_delta));
}

static ssize_t predicted_energy_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);

	return sprintf(buf, "%llu\n", READ_ONCE(ea->target_energy));
}

static ssize_t eagov_energy_states_show(struct gov_attr_set *set, char *buf,
					bool legacy)
{
	struct eagov_policy *ea = eagov_from_attrs(set);
	unsigned int i;
	int len = 0;
	u64 previous = 0;

	len += scnprintf(buf, PAGE_SIZE,
			 "%s kHz capacity core cluster busy_power delta_power source\n",
			 legacy ? "step" : "state");
	for (i = 0; i < ea->model.nr_states && len < PAGE_SIZE; i++) {
		struct eagov_energy_state *state = &ea->model.states[i];
		u64 power = eagov_busy_power(ea, i);

		len += scnprintf(buf + len, PAGE_SIZE - len,
				 "%u %u %u %u %u %llu %lld %s\n", i + 1,
				 state->frequency, state->capacity,
				 state->core_power, state->cluster_power,
				 (unsigned long long)power,
				 i ? (long long)(power - previous) : 0LL,
				 i < ea->nr_native_states ? "DTS" : "OC_EST");
		previous = power;
	}
	return len;
}

static ssize_t energy_states_show(struct gov_attr_set *set, char *buf)
{
	return eagov_energy_states_show(set, buf, false);
}

/* Preserve the original table header for legacy readers. */
static ssize_t energy_steps_show(struct gov_attr_set *set, char *buf)
{
	return eagov_energy_states_show(set, buf, true);
}

static struct governor_attr idle_ratios = __ATTR_RO(idle_ratios);
static struct governor_attr energy_state = __ATTR_RO(energy_state);
static struct governor_attr energy_states = __ATTR_RO(energy_states);
static struct governor_attr energy_step = __ATTR_RO(energy_step);
static struct governor_attr org_freq = __ATTR_RO(org_freq);
static struct governor_attr eng_freq = __ATTR_RO(eng_freq);
static struct governor_attr oc_status = __ATTR_RO(oc_status);
static struct governor_attr nexus_budget = __ATTR_RO(nexus_budget);
static struct governor_attr power_stats = __ATTR_RO(power_stats);
static struct governor_attr nexus_mode = __ATTR_RO(nexus_mode);
static struct governor_attr fusion_stats = __ATTR_RO(fusion_stats);
static struct governor_attr memory_stats = __ATTR_RO(memory_stats);
static struct governor_attr energy_delta = __ATTR_RO(energy_delta);
static struct governor_attr energy_steps = __ATTR_RO(energy_steps);
static struct governor_attr predicted_energy = __ATTR_RO(predicted_energy);
static struct attribute *eagov_attributes[] = {
	&idle_ratios.attr,
	&energy_state.attr,
	&energy_states.attr,
	&energy_step.attr,
	&org_freq.attr,
	&eng_freq.attr,
	&oc_status.attr,
	&nexus_budget.attr,
	&power_stats.attr,
	&nexus_mode.attr,
	&fusion_stats.attr,
	&memory_stats.attr,
	&energy_delta.attr,
	&energy_steps.attr,
	&predicted_energy.attr,
	NULL
};

static void eagov_release(struct kobject *kobj)
{
	struct gov_attr_set *set =
		container_of(kobj, struct gov_attr_set, kobj);
	struct eagov_policy *ea = eagov_from_attrs(set);

	kfree(ea->model.states);
	kfree(ea);
}

static struct kobj_type eagov_ktype = {
	.default_attrs = eagov_attributes,
	.sysfs_ops = &governor_sysfs_ops,
	.release = eagov_release,
};

static int eagov_init(struct cpufreq_policy *policy)
{
	struct sched_param param = { .sched_priority = MAX_USER_RT_PRIO / 2 };
	struct eagov_policy *ea;
	int ret;

	if (policy->governor_data)
		return -EBUSY;
	if (!have_governor_per_policy())
		return -EINVAL;
	ea = kzalloc(sizeof(*ea), GFP_KERNEL);
	if (!ea)
		return -ENOMEM;
	ea->policy = policy;
	ret = eagov_init_qos(ea);
	if (ret)
		goto free_policy;
	ret = eagov_build_model(ea);
	if (ret) {
		pr_err("CPU%u: complete frequency/capacity/power model required (%d)\n",
		       policy->cpu, ret);
		goto free_policy;
	}
	raw_spin_lock_init(&ea->lock);
	ea->modes.mode = NEXUS_BALANCED;
	mutex_init(&ea->work_lock);
	init_irq_work(&ea->irq_work, eagov_irq_work);
	hrtimer_init(&ea->oc_timer, CLOCK_MONOTONIC, HRTIMER_MODE_ABS);
	ea->oc_timer.function = eagov_oc_timer;
	init_kthread_work(&ea->work, eagov_work);
	init_kthread_worker(&ea->worker);
	ea->thread = kthread_create(kthread_worker_fn, &ea->worker,
				    "alice_nexus:%u", policy->cpu);
	if (IS_ERR(ea->thread)) {
		ret = PTR_ERR(ea->thread);
		goto free_model;
	}
	ret = sched_setscheduler_nocheck(ea->thread, SCHED_FIFO, &param);
	if (ret)
		goto stop_thread;
	kthread_bind_mask(ea->thread, policy->related_cpus);
	wake_up_process(ea->thread);

	ea->target_state = EAGOV_NO_STATE;
	ea->applied_state = EAGOV_NO_STATE;
	gov_attr_set_init(&ea->attr_set, &ea->attr_hook);
	ret = kobject_init_and_add(&ea->attr_set.kobj, &eagov_ktype,
				   get_governor_parent_kobj(policy),
				   "energy_aware");
	if (ret) {
		kthread_stop(ea->thread);
		mutex_destroy(&ea->work_lock);
		mutex_destroy(&ea->attr_set.update_lock);
		kobject_put(&ea->attr_set.kobj);
		return ret;
	}
	policy->governor_data = ea;
	return 0;

stop_thread:
	kthread_stop(ea->thread);
free_model:
	mutex_destroy(&ea->work_lock);
	kfree(ea->model.states);
free_policy:
	kfree(ea);
	return ret;
}

static int eagov_exit(struct cpufreq_policy *policy)
{
	struct eagov_policy *ea = policy->governor_data;

	hrtimer_cancel(&ea->oc_timer);
	flush_kthread_worker(&ea->worker);
	kthread_stop(ea->thread);
	mutex_destroy(&ea->work_lock);
	policy->governor_data = NULL;
	/* This embedded attr_set is freed by the kobject release callback. */
	mutex_destroy(&ea->attr_set.update_lock);
	kobject_put(&ea->attr_set.kobj);
	return 0;
}

static int eagov_start(struct cpufreq_policy *policy)
{
	struct eagov_policy *ea = policy->governor_data;
	unsigned long flags;
	unsigned int cpu;

	raw_spin_lock_irqsave(&ea->lock, flags);
	nexus_mode_restart(&ea->modes);
	ea->last_demand = ea->last_effective = ea->last_fused_demand = 0;
	ea->last_zram_peak = 0;
	ea->zram_assists = ea->zram_target_deadline = 0;
	ea->forecast_scans = ea->eco_skips = ea->urgent_rises = 0;
	raw_spin_unlock_irqrestore(&ea->lock, flags);

	ea->target_state = EAGOV_NO_STATE;
	ea->applied_state = EAGOV_NO_STATE;
	ea->queued = false;
	ea->power_delta = 0;
	ea->last_scan = 0;
	ea->last_freq_update = 0;
	nexus_budget_reset(&ea->oc_budget, ktime_get_ns());
	ea->oc_entries = 0;
	ea->oc_active = false;
	ea->max_applied_khz = 0;
	ea->last_peak = ea->last_low = ea->last_high = 0;
	ea->org_freq = 0;
	ea->eng_freq = 0;
	for_each_cpu(cpu, policy->cpus) {
		struct eagov_cpu *sample = &per_cpu(eagov_cpus, cpu);

		memset(sample, 0, sizeof(*sample));
		sample->policy = ea;
	}
	raw_spin_lock_irqsave(&ea->lock, flags);
	ea->enabled = true;
	raw_spin_unlock_irqrestore(&ea->lock, flags);
	for_each_cpu(cpu, policy->cpus) {
		struct eagov_cpu *sample = &per_cpu(eagov_cpus, cpu);

		cpufreq_add_update_util_hook(cpu, &sample->hook, eagov_update);
	}
	return 0;
}

static int eagov_stop(struct cpufreq_policy *policy)
{
	struct eagov_policy *ea = policy->governor_data;
	unsigned long flags;
	unsigned int cpu;

	for_each_cpu(cpu, policy->cpus)
		cpufreq_remove_update_util_hook(cpu);
	synchronize_sched();
	raw_spin_lock_irqsave(&ea->lock, flags);
	ea->enabled = false;
	atomic64_set(&per_cpu(nexus_cpu_samples, policy->cpu), 0);
	raw_spin_unlock_irqrestore(&ea->lock, flags);
	hrtimer_cancel(&ea->oc_timer);
	irq_work_sync(&ea->irq_work);
	kthread_cancel_work_sync(&ea->work);
	return 0;
}

static int eagov_limits(struct cpufreq_policy *policy)
{
	struct eagov_policy *ea = policy->governor_data;
	unsigned long flags;

	mutex_lock(&ea->work_lock);
	cpufreq_policy_apply_limits(policy);
	raw_spin_lock_irqsave(&ea->lock, flags);
	ea->applied_state = EAGOV_NO_STATE;
	if (ea->enabled)
		eagov_request(ea, sched_clock_cpu(policy->cpu), false);
	raw_spin_unlock_irqrestore(&ea->lock, flags);
	mutex_unlock(&ea->work_lock);
	return 0;
}

static int cpufreq_energy_aware_cb(struct cpufreq_policy *policy,
				   unsigned int event)
{
	switch (event) {
	case CPUFREQ_GOV_POLICY_INIT:
		return eagov_init(policy);
	case CPUFREQ_GOV_POLICY_EXIT:
		return eagov_exit(policy);
	case CPUFREQ_GOV_START:
		return eagov_start(policy);
	case CPUFREQ_GOV_STOP:
		return eagov_stop(policy);
	case CPUFREQ_GOV_LIMITS:
		return eagov_limits(policy);
	default:
		return -EINVAL;
	}
}

#ifndef CONFIG_CPU_FREQ_DEFAULT_GOV_ENERGYAWARE
static
#endif
struct cpufreq_governor cpufreq_gov_energy_aware = {
	.name = "alice_nexus",
	.governor = cpufreq_energy_aware_cb,
	.owner = THIS_MODULE,
};

static int __init eagov_register(void)
{
	int cpu, ret;

	for_each_possible_cpu(cpu)
		raw_spin_lock_init(&per_cpu(ego_idle_cpus, cpu).lock);
	ret = register_trace_cpu_idle(ego_idle_transition, NULL);
	if (ret)
		return ret;
	ret = cpufreq_register_governor(&cpufreq_gov_energy_aware);
	if (ret) {
		unregister_trace_cpu_idle(ego_idle_transition, NULL);
		tracepoint_synchronize_unregister();
	}
	return ret;
}
fs_initcall(eagov_register);
