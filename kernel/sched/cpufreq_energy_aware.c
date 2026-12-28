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
#include <linux/battery_saver.h>

#include "sched.h"
#include "energy_aware_model.h"
#include "energy_aware_oc.h"
#include "energy_aware_idle.h"
#include "energy_aware_iowait.h"
#include "alice_nexus_budget.h"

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
#define EAGOV_RAMP_NS 2000000ULL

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
	unsigned int applied_low, applied_high;
	u64 worker_runs, driver_calls, driver_skipped;
	u64 driver_mismatch, driver_errors;
	u64 last_scan;
	u64 last_freq_update;
	u64 ramp_started_ns;
	unsigned int ramp_goal;
	bool ramp_step_used;
	struct nexus_budget oc_budget;
	struct nexus_modes modes;
	struct hrtimer oc_timer;
	u64 oc_entries;
	bool oc_active;
	unsigned int last_peak, last_low, last_high;
	unsigned int last_unboosted_peak, last_oc_peak;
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
	u64 time;
	unsigned int util, raw_util;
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
	if (qos_min >= 0) {
		/* Match ACME: external minimum requests cannot grant OC. */
		unsigned int floor = (unsigned int)qos_min;

		if (ea->nr_native_states)
			floor = min(floor,
				ea->model.states[ea->nr_native_states - 1].frequency);
		*low = clamp_val(floor, policy->min, policy->max);
	}
	if (qos_max >= 0)
		*high = clamp_val((unsigned int)qos_max, policy->min, policy->max);
}

/* Preserve thermal and QoS ceilings; never create an unsupported OPP. */
static unsigned int eagov_limit_oc(struct eagov_policy *ea, unsigned int high)
{
	if (ea->nr_native_states &&
	    (is_battery_saver_on() ||
	     (!READ_ONCE(eagov_allow_oc) &&
	      !(READ_ONCE(eagov_auto_oc) && ea->oc_active))))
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
	eligible = !is_battery_saver_on() && READ_ONCE(eagov_auto_oc) &&
		high > native->frequency;
	if (nexus_budget_step(&ea->oc_budget, now, eligible, fresh, peak,
			      native->capacity)) {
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
	unsigned int low, high, floor, state = ea->target_state;

	eagov_qos_range(ea, &low, &high);
	if (is_battery_saver_on() || !READ_ONCE(eagov_auto_oc) ||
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
	/* A minimum can rise between queue and worker. Match the driver
	 * with an existing OPP, without overriding the current ceiling.
	 */
	floor = state;
	while (ea->model.states[floor].frequency < low &&
	       floor + 1 < ea->model.nr_states &&
	       ea->model.states[floor + 1].frequency <= high)
		floor++;
	if (ea->model.states[floor].frequency >= low)
		state = floor;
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
				    unsigned int flags, unsigned int *raw)
{
	struct rq *rq = cpu_rq(smp_processor_id());
	unsigned int capacity =
		ea->model.states[ea->model.nr_states - 1].capacity;
	unsigned long util, unboosted, rt;
	s64 delta;
	bool pelt = true;

	/* Do not treat an Android boost or synthetic DL maximum as load.
	 * Keep the original boosted/DL demand for native OPP selection.
	 */
	unboosted = cpu_util_freq(smp_processor_id());
	if (flags & SCHED_CPUFREQ_DL) {
		*raw = min_t(unsigned long, unboosted, capacity);
		return capacity;
	}
#ifdef CONFIG_SCHED_WALT
	pelt = !sysctl_sched_use_walt_cpu_util || walt_disabled;
#endif
	util = boosted_cpu_util(smp_processor_id());
	if (pelt) {
		sched_avg_update(rq);
		delta = max_t(s64, time - rq->age_stamp, 0);
		rt = div64_u64(rq->rt_avg, sched_avg_period() + delta);
		rt = (rt * capacity) >> SCHED_CAPACITY_SHIFT;
		util += rt;
		unboosted += rt;
	}
	*raw = min_t(unsigned long, unboosted, capacity);
	return min_t(unsigned long, util, capacity);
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
static void eagov_request(struct eagov_policy *ea, u64 time)
{
	struct eagov_energy_choice choice;
	struct ego_cpu_work cpus[NR_CPUS];
	struct ego_workload work = { .cpus = cpus };
	unsigned int cpu, low, high, boosted_peak = 0, native;
	unsigned int raw_peak = 0, oc_peak = 0;
	s64 window = eagov_sample_window();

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

		input->util = fresh ? sample->util : 0;
		boosted_peak = max(boosted_peak, input->util);
		if (fresh) {
			raw_peak = max(raw_peak, sample->raw_util);
			/* A positive boost must not buy OC; a negative one
			 * must not be overridden either. Compare per CPU.
			 */
			oc_peak = max(oc_peak,
				min(input->util, sample->raw_util));
		}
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
		input->clkoff_ratio = ego_compute_cpu_idle_ratio(cpu);
		work.peak = max(work.peak, input->util);
	}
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
	eagov_update_auto_oc(ea, time, oc_peak, high);
	high = eagov_limit_oc(ea, high);
	native = ea->model.states[ea->nr_native_states - 1].capacity;
	nexus_mode_sample(&ea->modes, ktime_get_ns(), boosted_peak, work.peak,
			  native, ea->oc_active);
	work.org_freq = ego_map_util_freq_8895(
		work.peak,
		ea->model.states[ea->model.nr_states - 1].frequency,
		ea->model.states[ea->model.nr_states - 1].capacity,
		nexus_mode_margin(ea->modes.mode,
			(u64)boosted_peak * 100 >= (u64)native * 80));
	ea->last_scan = time;
	ea->last_peak = boosted_peak;
	ea->last_unboosted_peak = raw_peak;
	ea->last_oc_peak = oc_peak;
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
	if (ea->target_state != EAGOV_NO_STATE &&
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
			      unsigned int util, unsigned int flags)
{
	unsigned int low, high;
	unsigned int threshold = max(1U,
		ea->model.states[ea->model.nr_states - 1].capacity / 16U);
	s64 elapsed = (s64)(time - ea->last_scan);
	u64 scan_ns = nexus_mode_scan_ns(ea->modes.mode);
	unsigned int native = ea->model.states[ea->nr_native_states - 1].capacity;

	eagov_qos_range(ea, &low, &high);
	high = eagov_limit_oc(ea, high);
	/* Extend the existing saver Eco window only to settled low demand.
	 * A pending transition, an external hardware change or rising demand
	 * restores the original pacing. QoS, DL and I/O bypass remain intact.
	 */
	if (ea->modes.mode == NEXUS_ECO &&
	    (u64)util * 4 <= native && scan_ns < 4000000ULL) {
		bool settled = !ea->queued && !ea->oc_active &&
			ea->target_state != EAGOV_NO_STATE &&
			ea->applied_state == ea->target_state &&
			READ_ONCE(ea->policy->cur) ==
				ea->model.states[ea->target_state].frequency &&
			(u64)ea->last_peak * 4 <= native &&
			low == ea->last_low && high == ea->last_high;

		if (is_battery_saver_on() || settled)
			scan_ns = 4000000ULL;
	}
	return !ea->last_scan || elapsed < 0 ||
		elapsed >= (s64)scan_ns ||
		(flags & SCHED_CPUFREQ_DL) ||
		low != ea->last_low || high != ea->last_high ||
		ea->target_state == EAGOV_NO_STATE ||
		(util > ea->last_peak && util - ea->last_peak >= threshold);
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
	unsigned int raw, util = eagov_read_util(ea, time, flags, &raw);

	raw_spin_lock(&ea->lock);
	eagov_iowait_update(&sample->iowait, time,
		flags & SCHED_CPUFREQ_IOWAIT,
		ea->model.states[ea->nr_native_states - 1].capacity,
		TICK_NSEC);
	sample->util = util;
	sample->raw_util = raw;
	sample->time = time;
	sample->valid = true;
	if (ea->enabled && (eagov_should_scan(ea, time, util, flags) ||
			    eagov_iowait_needs_scan(ea, &sample->iowait)))
		eagov_request(ea, time);
	raw_spin_unlock(&ea->lock);
}

/*
 * Use at most one adjacent intermediate OPP per ordinary target.
 * Preserve all valid OPPs and the existing 2 ms total staging deadline.
 * A rapid load change need not traverse the full frequency table.
 * Urgent demand, QoS changes, a revoked OC lease, and unknown hardware
 * state go directly to the revalidated final target.
 */
static unsigned int eagov_transition_state(struct eagov_policy *ea,
			unsigned int state, unsigned int previous)
{
	unsigned int low, high, intermediate;
	u64 now = ktime_get_ns();

	if (ea->ramp_goal != state || now < ea->ramp_started_ns) {
		ea->ramp_goal = state;
		ea->ramp_started_ns = now;
		ea->ramp_step_used = false;
	}

	if (ea->ramp_step_used || previous == EAGOV_NO_STATE || previous == state ||
	    ea->modes.mode == NEXUS_ENERGY_AWARE ||
	    ea->modes.mode == NEXUS_PERFORMANCE_BURST ||
	    READ_ONCE(ea->policy->cur) != ea->model.states[previous].frequency ||
	    now - ea->ramp_started_ns >= EAGOV_RAMP_NS ||
	    (u64)ea->last_peak * 100 >=
	    (u64)ea->model.states[ea->nr_native_states - 1].capacity * 80)
		return state;

	eagov_qos_range(ea, &low, &high);
	high = eagov_limit_oc(ea, high);
	if (ea->model.states[previous].frequency < low ||
	    ea->model.states[previous].frequency > high)
		return state;

	intermediate = previous < state ? previous + 1 : previous - 1;
	if (ea->model.states[intermediate].frequency < low ||
	    ea->model.states[intermediate].frequency > high ||
	    ea->model.states[intermediate].capacity < ea->last_peak)
		return state;

	return intermediate;
}

/* The sleeping Exynos driver applies the OPP selected by EGO Energy Aware. */
static void eagov_work(struct kthread_work *work)
{
	struct eagov_policy *ea = container_of(work, struct eagov_policy, work);
	unsigned int state, frequency, previous, low, high;
	unsigned long flags;
	int attempt, ret;

	mutex_lock(&ea->work_lock);
	for (attempt = 0; attempt < 2; attempt++) {
		raw_spin_lock_irqsave(&ea->lock, flags);
		if (!attempt)
			ea->worker_runs++;
		if (ea->enabled)
			eagov_revalidate_target(ea, ktime_get_ns());
		state = ea->target_state;
		if (!ea->enabled || state == EAGOV_NO_STATE) {
			ea->ramp_goal = EAGOV_NO_STATE;
			ea->queued = false;
			raw_spin_unlock_irqrestore(&ea->lock, flags);
			break;
		}
		previous = ea->applied_state;
		state = eagov_transition_state(ea, state, previous);
		if (state != ea->target_state)
			ea->ramp_step_used = true;
		frequency = ea->model.states[state].frequency;
		eagov_qos_range(ea, &low, &high);
		high = eagov_limit_oc(ea, high);
		/* A queued request can coalesce back to the last confirmed
		 * target before execution. Do not resubmit if both constraints
		 * and the reported current OPP are still unchanged.
		 */
		if (previous == state && ea->target_state == state &&
		    READ_ONCE(ea->policy->cur) == frequency &&
		    low == ea->applied_low && high == ea->applied_high &&
		    frequency >= low && frequency <= high) {
			ea->driver_skipped++;
			ea->queued = false;
			ea->ramp_goal = EAGOV_NO_STATE;
			raw_spin_unlock_irqrestore(&ea->lock, flags);
			break;
		}
		ea->driver_calls++;
		raw_spin_unlock_irqrestore(&ea->lock, flags);

		ret = __cpufreq_driver_target(ea->policy, frequency,
					      CPUFREQ_RELATION_L);

		raw_spin_lock_irqsave(&ea->lock, flags);
		/* QoS may clamp the driver: acknowledge only an applied OPP. */
		ea->applied_state = !ret && ea->policy->cur == frequency ?
				    state : EAGOV_NO_STATE;
		if (ret)
			ea->driver_errors++;
		else if (ea->applied_state == EAGOV_NO_STATE)
			ea->driver_mismatch++;
		else {
			ea->applied_low = low;
			ea->applied_high = high;
			ea->max_applied_khz = max(ea->max_applied_khz, frequency);
		}
		if (ea->applied_state != EAGOV_NO_STATE && previous != state)
			ea->power_delta = previous == EAGOV_NO_STATE ? 0 :
				(s64)eagov_busy_power(ea, state) -
				(s64)eagov_busy_power(ea, previous);
		if (ea->enabled)
			eagov_revalidate_target(ea, ktime_get_ns());
		if (ret || !ea->enabled || ea->target_state == state) {
			ea->ramp_goal = EAGOV_NO_STATE;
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
		"policy_cur_khz=%u max_applied_khz=%u raw_peak=%u raw_qos_min_khz=%d "
		"boosted_peak=%u oc_peak=%u\n",
		READ_ONCE(eagov_auto_oc), READ_ONCE(eagov_allow_oc),
		READ_ONCE(ea->oc_active),
		(unsigned long long)READ_ONCE(ea->oc_entries),
		ea->model.states[ea->nr_native_states - 1].frequency,
		ea->model.states[ea->model.nr_states - 1].frequency,
		READ_ONCE(ea->policy->max), low, high,
		READ_ONCE(ea->eng_freq), READ_ONCE(ea->policy->cur),
		READ_ONCE(ea->max_applied_khz), READ_ONCE(ea->last_unboosted_peak),
		pm_qos_request(ea->qos_min_class), READ_ONCE(ea->last_peak),
		READ_ONCE(ea->last_oc_peak));
}

/* Cumulative counters for the current governor activation, not residency. */
static ssize_t worker_stats_show(struct gov_attr_set *set, char *buf)
{
	struct eagov_policy *ea = eagov_from_attrs(set);
	unsigned long flags;
	u64 runs, calls, skips, mismatch, errors;

	raw_spin_lock_irqsave(&ea->lock, flags);
	runs = ea->worker_runs;
	calls = ea->driver_calls;
	skips = ea->driver_skipped;
	mismatch = ea->driver_mismatch;
	errors = ea->driver_errors;
	raw_spin_unlock_irqrestore(&ea->lock, flags);
	return scnprintf(buf, PAGE_SIZE,
		"worker_runs=%llu driver_calls=%llu skipped=%llu mismatch=%llu errors=%llu\n",
		(unsigned long long)runs, (unsigned long long)calls,
		(unsigned long long)skips, (unsigned long long)mismatch,
		(unsigned long long)errors);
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
static struct governor_attr worker_stats = __ATTR_RO(worker_stats);
static struct governor_attr nexus_budget = __ATTR_RO(nexus_budget);
static struct governor_attr nexus_mode = __ATTR_RO(nexus_mode);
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
	&worker_stats.attr,
	&nexus_budget.attr,
	&nexus_mode.attr,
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
	raw_spin_unlock_irqrestore(&ea->lock, flags);

	ea->target_state = EAGOV_NO_STATE;
	ea->applied_state = EAGOV_NO_STATE;
	ea->applied_low = ea->applied_high = 0;
	ea->worker_runs = ea->driver_calls = ea->driver_skipped = 0;
	ea->driver_mismatch = ea->driver_errors = 0;
	ea->queued = false;
	ea->power_delta = 0;
	ea->last_scan = 0;
	ea->last_freq_update = 0;
	ea->ramp_goal = EAGOV_NO_STATE;
	ea->ramp_started_ns = 0;
	nexus_budget_reset(&ea->oc_budget, ktime_get_ns());
	ea->oc_entries = 0;
	ea->oc_active = false;
	ea->max_applied_khz = 0;
	ea->last_peak = ea->last_low = ea->last_high = 0;
	ea->last_unboosted_peak = ea->last_oc_peak = 0;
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
		eagov_request(ea, sched_clock_cpu(policy->cpu));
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
