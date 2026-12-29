#!/usr/bin/env python3
"""Execute the actual EGO-port request/worker C functions with driver interleavings."""
from pathlib import Path
import os
import re
import shlex
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def function(source, name):
    start = re.search(r"^static [^\n]*\b" + name + r"\(", source, re.M)
    if not start:
        raise ValueError(name)
    return source[start.start():source.index("\n}", start.start()) + 2]


PREAMBLE = r'''
#include <assert.h>
#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include "energy_aware_model.h"
#include "energy_aware_iowait.h"
typedef uint64_t u64;
typedef int64_t s64;
#include "alice_nexus_budget.h"
#include "alice_nexus_fusion.h"
#include "alice_nexus_memory.h"

#include "linux/alice_nexus_modes.h"
struct hrtimer { u64 deadline; };
enum hrtimer_restart { HRTIMER_NORESTART };
#define HRTIMER_MODE_ABS 0
#define ns_to_ktime(ns) (ns)
static void hrtimer_start(struct hrtimer *t, u64 d, int mode) { t->deadline = d; }
static bool timer_callback_running;
static int hrtimer_try_to_cancel(struct hrtimer *t) {
    if (timer_callback_running) return -1;
    int active = !!t->deadline;
    t->deadline = 0;
    return active;
}

#define NR_CPUS 2
#define CPUFREQ_RELATION_L 0
#define SCHED_CPUFREQ_DL 1
#define TICK_NSEC 4000000ULL
#define READ_ONCE(x) (x)
#define CONFIG_SCHED_WALT 1
#define SCHED_CAPACITY_SHIFT 10
#define min_t(type, a, b) ((type)(a)<(type)(b)?(type)(a):(type)(b))
struct rq { u64 curr_runnable_sum, cumulative_runnable_avg; unsigned int nr_running; };
static struct rq local_rq;
static unsigned int walt_ravg_window = 20000000;
static bool walt_disabled, sysctl_sched_use_walt_cpu_util = true;
static int test_boost;
static int smp_processor_id(void) { return 0; }
static struct rq *cpu_rq(int cpu) { return &local_rq; }
static int schedtune_cpu_boost(int cpu) { return test_boost; }
static u64 div64_u64(u64 n, u64 d) { return n/d; }
static bool eagov_allow_oc, eagov_auto_oc, eagov_zram_aware = true;
#define container_of(p, t, m) ((t *)((char *)(p) - offsetof(t, m)))
#define max(a, b) ((a) > (b) ? (a) : (b))
#define min(a, b) ((a) < (b) ? (a) : (b))
#define clamp_val(v, low, high) min(max(v, low), high)
#define WARN_ON_ONCE(x) (x)
#define per_cpu(name, cpu) (name[cpu])
#define for_each_cpu(cpu, mask) for (cpu = 0; cpu < NR_CPUS; cpu++) if (*(mask) & (1U << cpu))
static unsigned int cpumask_weight(const unsigned int *mask) { return __builtin_popcount(*mask); }
struct cpufreq_policy { unsigned int min, max, cur; unsigned int *cpus; unsigned int cpu; };
struct irq_work { int dummy; };
struct kthread_work { int dummy; };
struct kthread_worker { int dummy; };
struct eagov_policy {
    struct cpufreq_policy *policy;
    unsigned int qos_min_class, qos_max_class;
    struct eagov_energy_model model;
    int lock, work_lock;
    struct irq_work irq_work;
    struct kthread_work work;
    struct kthread_worker worker;
    unsigned int target_state, applied_state, org_freq, eng_freq;
    unsigned int nr_native_states, last_peak, last_low, last_high;
    unsigned int last_demand, last_effective, last_fused_demand, last_zram_peak;
    u64 zram_assists, zram_target_deadline;
    u64 forecast_scans, eco_skips, urgent_rises;
    u64 last_scan, last_freq_update;
    struct nexus_budget oc_budget;
    struct nexus_modes modes;
    struct hrtimer oc_timer;
    u64 oc_entries;
    unsigned int max_applied_khz;
    bool oc_active;
    unsigned long long target_energy;
    s64 power_delta;
    bool enabled, queued;
};
struct eagov_cpu { u64 time, zram_deadline; unsigned int util, demand; bool valid; struct eagov_iowait iowait; };
static struct eagov_cpu eagov_cpus[NR_CPUS];
static struct eagov_policy state;
static struct cpufreq_policy policy;
static unsigned int mask;
static int qos_min, qos_max;
static int pm_qos_request(unsigned int cls) { return cls == 1 ? qos_min : qos_max; }
static struct eagov_energy_state states[] = {
    {100, 100, 100, 10}, {200, 200, 250, 10}, {300, 300, 900, 10}
};
static bool irq_pending, work_pending, fail_driver, clamp_driver, stop_in_driver;
static unsigned int irq_calls, driver_calls, last_applied, inject_count;
static u64 now;
static u64 ktime_get_ns(void) { return now; }
static bool test_battery_conserve;
static bool eagov_power_conserve(u64 now) { (void)now; return test_battery_conserve; }
static void nexus_publish_cpu(unsigned int cpu, u64 now, unsigned int raw, unsigned int native)
{ (void)cpu; (void)now; (void)raw; (void)native; }
static u64 sched_clock_cpu(unsigned int cpu) { return now; }
static void request(unsigned int util);
#define raw_spin_lock_irqsave(lock, flags) do { (flags) = 0; assert(!*(lock)); *(lock) = 1; } while (0)
#define raw_spin_unlock_irqrestore(lock, flags) do { (void)(flags); assert(*(lock)); *(lock) = 0; } while (0)
static u64 eagov_sample_window(void) { return 20000000; }
static unsigned int ego_compute_cpu_idle_ratio(unsigned int cpu) { return 1024; }
static void irq_work_queue(struct irq_work *irq) {
    assert(state.lock); irq_calls++; irq_pending = true;
}
static void queue_kthread_work(struct kthread_worker *worker, struct kthread_work *work) {
    work_pending = true;
}
static void mutex_lock(int *lock) { assert(!state.lock && !*lock); *lock = 1; }
static void mutex_unlock(int *lock) { assert(*lock); *lock = 0; }
static int __cpufreq_driver_target(struct cpufreq_policy *p, unsigned int freq, int rel) {
    assert(state.work_lock && !state.lock);
    driver_calls++;
    if (stop_in_driver) state.enabled = false;
    if (inject_count) { inject_count--; request(freq == 100 ? 120 : 40); }
    if (fail_driver) { fail_driver = false; return -5; }
    p->cur = clamp_driver ? 150 : freq;
    last_applied = p->cur;
    return 0;
}
'''

TESTS = r'''
static void reset(void) {
    memset(&state, 0, sizeof(state)); memset(eagov_cpus, 0, sizeof(eagov_cpus));
    mask = 1; policy = (struct cpufreq_policy){100, 300, 100, &mask, 0};
    state.policy = &policy;
    state.qos_min_class = 1; state.qos_max_class = 2;
    qos_min = 0; qos_max = 300;
    state.model = (struct eagov_energy_model){states, 3, 0, 0, 0};
    state.nr_native_states = 2;
    eagov_allow_oc = true;
    eagov_zram_aware = true;
    eagov_auto_oc = false;
    test_battery_conserve = false;
    state.target_state = state.applied_state = EAGOV_NO_STATE;
    state.enabled = true;
    state.modes.mode = NEXUS_BALANCED;
    irq_pending = work_pending = fail_driver = clamp_driver = stop_in_driver = false;
    irq_calls = driver_calls = last_applied = inject_count = 0;
    timer_callback_running = false;
    now = 1;
    nexus_budget_reset(&state.oc_budget, now);
    state.oc_budget.credit = NEXUS_MAX_NS; /* rested device */
}
static void request(unsigned int util) {
    unsigned long flags;
    raw_spin_lock_irqsave(&state.lock, flags);
    now += 10000000ULL;
    eagov_cpus[0].time = now;
    eagov_cpus[0].util = util;
    eagov_cpus[0].valid = true;
    eagov_request(&state, eagov_cpus[0].time, false);
    raw_spin_unlock_irqrestore(&state.lock, flags);
}
static void request_at(unsigned int util, u64 time) {
    assert(time >= 10000000ULL);
    now = time - 10000000ULL;
    request(util);
}
static void run_once(void) {
    if (irq_pending) { irq_pending = false; eagov_irq_work(&state.irq_work); }
    if (work_pending) { work_pending = false; eagov_work(&state.work); }
}
static void drain(void) {
    unsigned int budget = 10;
    while (irq_pending || work_pending) { assert(budget--); run_once(); }
    assert(!state.queued);
}
int main(void) {
    reset(); request(40); request(120); drain();
    assert(driver_calls == 1 && last_applied == 200 && state.applied_state == 1);
    assert(state.org_freq == 144 && state.eng_freq == 200);
    request(120); assert(!irq_pending);  /* unchanged OPP */

    reset(); request(40); inject_count = 1; drain();
    assert(driver_calls == 2 && last_applied == 200 && state.applied_state == 1);

    reset(); request(40); inject_count = 5; run_once();
    assert(driver_calls == 2 && irq_pending && state.queued); /* bounded replay */
    drain(); assert(last_applied == 200);

    reset(); request(40); fail_driver = true; drain();
    assert(state.applied_state == EAGOV_NO_STATE);
    request(40); drain(); assert(state.applied_state == 0 && driver_calls == 2);

    reset(); request(40); clamp_driver = true; drain();
    assert(state.applied_state == EAGOV_NO_STATE); /* QoS clamp is not acknowledged */
    clamp_driver = false; request(40); drain(); assert(state.applied_state == 0);

    reset(); request(40); stop_in_driver = true; inject_count = 1; drain();
    assert(!state.enabled && driver_calls == 1 && !irq_pending);

    reset(); request(40); drain(); request(120); drain();
    assert(state.power_delta == 150); request(40); drain(); assert(state.power_delta == -150);

    reset(); mask = 3;
    eagov_cpus[1] = (struct eagov_cpu){.time = 5, .util = 270, .valid = true};
    request(40); assert(state.target_state == 2); drain();
    now = 30000000; request(40); drain(); assert(state.target_state == 0); /* stale peer */
    policy.max = 200; request(300); drain(); assert(last_applied == 200); /* thermal */

    reset(); qos_max = 200; request(300); drain();
    assert(last_applied == 200); request(300); assert(!irq_pending);
    qos_max = 300; request(300); drain(); assert(last_applied == 300);
    qos_min = 200; request(40); drain(); assert(last_applied == 200);
    qos_min = 300; qos_max = 200; request(300); drain(); assert(last_applied == 200);
    policy.cur = 100; request(300); drain(); assert(last_applied == 200);

    /* Peer timestamps can legitimately lead the current callback by a
     * bounded amount, but a large discontinuity cannot retain high demand.
     */
    reset(); mask = 3;
    eagov_cpus[1] = (struct eagov_cpu){
        .time = 30000000ULL, .util = 120, .valid = true
    };
    request_at(40, 10000000ULL); drain();
    assert(state.last_peak == 120 && eagov_cpus[1].valid);
    eagov_cpus[1].time = 40000000ULL;
    request_at(40, 10000001ULL); drain();
    assert(state.last_peak == 40 && !eagov_cpus[1].valid);
    request_at(40, 40000000ULL); drain();
    assert(state.last_peak == 40 && last_applied == 100);
    eagov_cpus[1] = (struct eagov_cpu){
        .time = 40000000ULL, .util = 120, .valid = true
    };
    request_at(40, 60000000ULL); drain();
    assert(state.last_peak == 120 && eagov_cpus[1].valid);
    request_at(40, 60000001ULL); drain();
    assert(state.last_peak == 40 && !eagov_cpus[1].valid);

    /* One unavailable QoS endpoint must not suppress the other. */
    reset(); qos_min = -1; qos_max = 200;
    request(300); drain(); assert(last_applied == 200);
    reset(); qos_min = 200; qos_max = -1;
    request(40); drain(); assert(last_applied == 200);
    reset(); qos_min = -1; qos_max = -1;
    request(40); drain(); assert(last_applied == 100);

    reset(); eagov_allow_oc = false;
    request(300); drain(); assert(last_applied == 200);
    assert(!eagov_should_scan(&state, now, 300, 300, 0));
    assert(eagov_should_scan(&state, now, 300, 300, SCHED_CPUFREQ_DL));
    assert(eagov_should_scan(&state, now + EAGOV_SCAN_NS, 300, 300, 0));
    eagov_allow_oc = true;
    assert(eagov_should_scan(&state, now, 300, 300, 0));
    request(300); drain(); assert(last_applied == 300);
    eagov_allow_oc = false; qos_max = 100;
    assert(eagov_should_scan(&state, now, 300, 300, 0));
    request(300); drain(); assert(last_applied == 100);
    reset(); request(40); drain();
    assert(!eagov_should_scan(&state, now, 41, 41, 0));
    assert(eagov_should_scan(&state, now, 100, 100, 0));
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    request(200); drain(); assert(last_applied == 200 && !state.oc_active);
    now += NEXUS_DEMAND_NS; request(200); drain();
    assert(state.oc_active && last_applied == 300);
    now += 2000000; request(120); drain();
    assert(!state.oc_active && last_applied == 200);
    assert(!state.oc_timer.deadline); /* revoked lease is disarmed */
    now += 2000000; request(300); drain(); assert(!state.oc_active);
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    request(200); drain(); now += NEXUS_DEMAND_NS; request(200); drain();
    assert(state.oc_active);
    qos_max = 200; now += 2000000; request(300); drain();
    assert(!state.oc_active && last_applied == 200);
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    request(200); drain(); now += NEXUS_DEMAND_NS; request(200); drain();
    assert(state.oc_active);
    /* Timer must revoke even if there is no next scheduler callback. */
    now = state.oc_timer.deadline;
    assert(eagov_oc_timer(&state.oc_timer) == HRTIMER_NORESTART);
    drain(); assert(!state.oc_active && last_applied == 200);
    assert(state.modes.mode != NEXUS_PERFORMANCE_BURST);

    /* A racing obsolete callback cannot enqueue extra driver work. */
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    request(200); drain(); now += NEXUS_DEMAND_NS; request(200); drain();
    u64 obsolete = state.oc_timer.deadline;
    timer_callback_running = true;
    now += 2000000; request(120); drain();
    assert(!state.oc_active);
    state.applied_state = EAGOV_NO_STATE; /* driver had clamped */
    unsigned int before_irq = irq_calls;
    now = obsolete;
    assert(eagov_oc_timer(&state.oc_timer) == HRTIMER_NORESTART);
    assert(irq_calls == before_irq && !irq_pending);
    timer_callback_running = false;

    /* An obsolete callback must not disturb a replacement deadline. */
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    request(200); drain(); now += NEXUS_DEMAND_NS; request(200); drain();
    obsolete = state.oc_timer.deadline;
    now += 2000000; request(120); drain();
    request_at(200, obsolete + 180000000ULL); drain();
    request_at(200, now + 10000000ULL); drain();
    request_at(200, now + 10000000ULL); drain();
    assert(state.oc_active && state.oc_timer.deadline > obsolete);
    before_irq = irq_calls;
    u64 new_deadline = state.oc_timer.deadline;
    assert(eagov_oc_timer(&state.oc_timer) == HRTIMER_NORESTART);
    assert(state.oc_active && state.oc_timer.deadline == new_deadline);
    assert(irq_calls == before_irq);

    /* A delayed worker cannot apply an expired previously queued grant. */
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    request(200); drain(); request_at(200, now + NEXUS_DEMAND_NS);
    assert(state.oc_active && irq_pending);
    now = state.oc_timer.deadline;
    drain(); assert(!state.oc_active && last_applied == 200);

    /* Worker also revalidates a QoS reduction while IRQ work is queued. */
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    request(200); drain(); request_at(200, now + NEXUS_DEMAND_NS);
    qos_max = 200; drain(); assert(!state.oc_active && last_applied == 200);

    /* The real selector can enter OC on a short, single-core 85% burst. */
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    request(170); drain(); assert(!state.oc_active && last_applied == 200);
    request_at(170, now + NEXUS_DEMAND_NS); drain();
    assert(state.oc_active && last_applied == 300 && state.oc_entries == 1);
    assert(state.max_applied_khz == 300);
    qos_max = 200; request_at(170, now + 1000000ULL); drain();
    assert(!state.oc_active && last_applied == 200); /* immediate QoS cut */

    /* A brief valley does not bounce down; a real ceiling takes effect now. */
    reset(); request(120); drain();
    u64 up_time = now;
    request_at(40, up_time + 2000000ULL); drain(); assert(last_applied == 200);
    request_at(40, up_time + EAGOV_DOWN_NS); drain(); assert(last_applied == 100);
    request_at(120, now + 1000000ULL); drain(); assert(last_applied == 200);
    qos_max = 100; request_at(40, now + 1000000ULL); drain();
    assert(last_applied == 100);

    /* Native I/O headroom never counts as raw CPU demand for auto OC. */
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    eagov_cpus[0].iowait.boost = 200;
    eagov_cpus[0].iowait.pending = true;
    eagov_cpus[0].iowait.initialized = true;
    eagov_cpus[0].iowait.last_update = now + 10000000ULL;
    request(40); drain(); assert(last_applied == 200 && !state.oc_active);
    eagov_cpus[0].iowait.pending = true;
    eagov_cpus[0].iowait.last_update = now + 10000000ULL;
    request(40); drain(); assert(!state.oc_active && state.oc_entries == 0);

    /* A sibling inside WALT's sample window cannot retain stale I/O boost.
     * Its real utilization remains valid; the I/O timer is independent.
     */
    reset(); mask = 3;
    eagov_cpus[1] = (struct eagov_cpu){
        .time = 10000000ULL, .util = 120, .valid = true,
        .iowait = { .last_update = 10000000ULL, .boost = 200,
                    .pending = true, .initialized = true }
    };
    request_at(40, 10000000ULL + TICK_NSEC); drain();
    assert(eagov_cpus[1].iowait.boost == 200); /* exact tick still live */
    request_at(40, 10000000ULL + TICK_NSEC + 1); drain();
    assert(eagov_cpus[1].iowait.boost == 0 && !eagov_cpus[1].iowait.pending);
    assert(state.last_peak == 120); /* preserve WALT utilization */
    request_at(40, now + EAGOV_DOWN_NS); drain();
    assert(last_applied == 200); /* real peer demand still selects native OPP */

    /* True I/O headroom crosses the selected capacity: scan now,
     * regardless of the ordinary 2ms utilization scan window. */
    reset(); request(40); drain();
    struct eagov_iowait io = {.pending = true, .boost = 100};
    assert(!eagov_iowait_needs_scan(&state, &io));
    io.boost = 101;
    assert(eagov_iowait_needs_scan(&state, &io));
    io.pending = false;
    assert(!eagov_iowait_needs_scan(&state, &io));
    io = (struct eagov_iowait){0};
    u64 wake = 1;
    for (unsigned int expected = 25; expected <= 200; expected *= 2) {
        eagov_iowait_update(&io, wake++, true, 200, 4000000ULL);
        assert(eagov_iowait_apply(&io, 0, 200) == expected);
    }
    eagov_iowait_update(&io, wake++, true, 200, 4000000ULL);
    assert(eagov_iowait_apply(&io, 0, 200) == 200);
    assert(eagov_iowait_apply(&io, 0, 200) == 100);
    assert(eagov_iowait_apply(&io, 0, 200) == 50);
    eagov_iowait_update(&io, wake + 5000000ULL, false, 200, 4000000ULL);
    assert(eagov_iowait_apply(&io, 0, 200) == 0);
    eagov_iowait_update(&io, 1, false, 200, 4000000ULL);
    assert(io.boost == 0 && !io.pending); /* clock discontinuity */
    eagov_iowait_update(&io, 100, true, 200, TICK_NSEC);
    eagov_iowait_expire(&io, 99, TICK_NSEC);
    assert(io.boost == 0 && !io.pending); /* shared-scan clock rollback */

    /* NX04: real request path selects all active modes and keeps EGO as
     * the single OPP decision path. Deep sleep is owned by system PM. */
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    request_at(20, 20000000ULL); drain();
    assert(state.modes.mode == NEXUS_BALANCED);
    request_at(20, 32000000ULL); drain();
    assert(state.modes.mode == NEXUS_ECO);
    assert(state.modes.scans[NEXUS_ECO] == 1);
    assert(!eagov_should_scan(&state, now + 1000000ULL, 20, 20, 0));
    assert(!eagov_should_scan(&state, now + 2000000ULL, 20, 20, 0));
    assert(state.eco_skips == 0);
    assert(!eagov_should_scan(&state, now + 4000000ULL, 20, 20, 0));
    assert(state.eco_skips == 1);
    assert(eagov_should_scan(&state, now + 8000000ULL, 20, 20, 0));
    qos_min = 200;
    assert(eagov_should_scan(&state, now + 1000000ULL, 20, 20, 0));
    qos_min = 0;
    state.queued = true;
    assert(eagov_should_scan(&state, now + 4000000ULL, 20, 20, 0));
    state.queued = false;
    assert(eagov_should_scan(&state, now, 160, 160, 0)); /* immediate rise */
    assert(eagov_should_scan(&state, now, 20, 20, SCHED_CPUFREQ_DL));
    struct eagov_iowait eco_io = {.pending=true, .boost=50};
    assert(eagov_iowait_needs_scan(&state,&eco_io));
    request_at(130, 34000000ULL); drain();
    assert(state.modes.mode == NEXUS_ENERGY_AWARE);
    assert(!eagov_should_scan(&state, now+1000000ULL, 130, 130, 0));
    assert(eagov_should_scan(&state, now+2000000ULL, 130, 130, 0));
    request_at(105, 36000000ULL); drain();
    assert(state.modes.mode == NEXUS_ENERGY_AWARE); /* 50% exit threshold */
    request_at(90, 38000000ULL); drain();
    assert(state.modes.mode == NEXUS_BALANCED);
    request_at(200, 50000000ULL); drain();
    request_at(200, 50000000ULL + NEXUS_DEMAND_NS); drain();
    assert(state.oc_active && state.modes.mode == NEXUS_PERFORMANCE_BURST);
    qos_max=200; drain(); /* no queued work; next callback enforces ceiling */
    request_at(200, now+1000000ULL); drain();
    assert(!state.oc_active && state.modes.mode == NEXUS_ENERGY_AWARE);
    assert(last_applied <= 200);
    assert(!state.modes.scans[NEXUS_DEEP_SLEEP]);

    /* Fresh low samples and sleep/accounting are independent. */
    struct nexus_modes m = {.mode=NEXUS_BALANCED};
    nexus_mode_sample(&m, 100000000, 20,20,200,false);
    nexus_mode_sample(&m, 112000000, 20,20,200,false);
    assert(m.mode==NEXUS_ECO);
    nexus_mode_sample(&m, 100,20,20,200,false); /* monotonic rollback */
    assert(m.mode==NEXUS_BALANCED);
    nexus_mode_sample(&m, 101,20,100,200,false);
    assert(m.mode==NEXUS_ENERGY_AWARE);
    assert(!nexus_sleep_accounted(0) && nexus_sleep_accounted(1));
    assert(nexus_mode_margin(NEXUS_ECO,false)==12);
    assert(nexus_mode_margin(NEXUS_ENERGY_AWARE,false)==20);
    assert(nexus_mode_margin(NEXUS_PERFORMANCE_BURST,true)==35);
    assert(nexus_mode_margin(NEXUS_PERFORMANCE_BURST,false)==12);
    assert(nexus_mode_scan_ns(NEXUS_PERFORMANCE_BURST)==2000000ULL);
    assert(nexus_mode_scan_ns(NEXUS_ECO)==4000000ULL);
    assert(nexus_mode_scan_ns(NEXUS_BALANCED)==3000000ULL);
    assert(nexus_mode_scan_ns(NEXUS_ENERGY_AWARE)==2000000ULL);
    nexus_mode_restart(&m);
    assert(m.mode==NEXUS_BALANCED && !m.low_tracking);

    /* The actual local-rq adapter uses full-window normalized WALT data.
     * No WALT prediction for PELT, disabled WALT, DL, negative SchedTune,
     * empty queues or invalid window divisors.
     */
    reset();
    unsigned int div=walt_ravg_window >> SCHED_CAPACITY_SHIFT;
    local_rq=(struct rq){.curr_runnable_sum=40ULL*div,
                         .cumulative_runnable_avg=180ULL*div,.nr_running=2};
    assert(eagov_read_demand(&state,20,0)==65);
    assert(eagov_read_demand(&state,20,SCHED_CPUFREQ_DL)==20);
    walt_disabled=true; assert(eagov_read_demand(&state,20,0)==20); walt_disabled=false;
    sysctl_sched_use_walt_cpu_util=false;
    assert(eagov_read_demand(&state,20,0)==20); sysctl_sched_use_walt_cpu_util=true;
    test_boost=-1; assert(eagov_read_demand(&state,20,0)==20); test_boost=0;
    local_rq.nr_running=0; assert(eagov_read_demand(&state,20,0)==20);
    local_rq.nr_running=1; assert(eagov_read_demand(&state,20,0)==40);
    walt_ravg_window=0; assert(eagov_read_demand(&state,20,0)==20);
    walt_ravg_window=20000000;

    /* Portable fusion core: capacity-scale invariance, no forced OPP,
     * no amplified stale history, no forecast-generated OC lease.
     */
    const struct nexus_fusion_profile *p = &nexus_exynos8895;
    assert(nexus_walt_demand(p,20,40,180,200,2)==65);
    assert(nexus_walt_demand(p,20,40,180,200,1)==40);
    assert(nexus_walt_demand(p,50,40,180,200,3)==50);
    assert(nexus_walt_demand(p,240,200,200,200,3)==240);
    assert(nexus_walt_demand(p,20,195,5000,200,2)==200);
    assert(nexus_walt_demand(p,20,195,5000,200,0)==20);
    assert(nexus_walt_demand(p,100,200,900,1000,2)==325);
    assert(nexus_prediction_fresh(p,8000000));
    assert(nexus_prediction_fresh(p,-8000000));
    assert(!nexus_prediction_fresh(p,8000001));
    assert(!nexus_prediction_fresh(p,-8000001));
    for (unsigned int native=1; native<=1024; native*=2)
        for (unsigned int base=0; base<=native; base+=native/8+1)
            for (unsigned int obs=0; obs<=native; obs+=native/8+1) {
                unsigned int d=nexus_walt_demand(p,base,obs,native*2,native,3);
                assert(d>=base && d>=obs && d<=native);
                assert(d<=max(base,obs)+native/8);
            }
    reset(); eagov_allow_oc=false; eagov_auto_oc=true;
    request(40); drain();
    assert(eagov_should_scan(&state, now, 40, 180, 0));
    assert(state.urgent_rises==1);
    eagov_cpus[0].demand=200;
    request(40); drain();
    assert(state.last_peak==40 && state.last_demand==200 &&
           state.last_effective==200 && state.forecast_scans==1);
    assert(last_applied==200 && !state.oc_active);
    request(40); drain();
    assert(!state.oc_active && state.oc_entries==0);
    reset(); mask=3;
    eagov_cpus[1]=(struct eagov_cpu){.time=10000000ULL,.util=40,.demand=200,.valid=true};
    request_at(40,18000000ULL); drain();
    assert(state.last_peak==40 && state.last_demand==200);
    request_at(40,18000001ULL); drain();
    assert(state.last_peak==40 && state.last_demand==40 && eagov_cpus[1].valid);
    /* Measured successful-read hints: minimum page count, accumulated
     * latency, fixed batch, cooldown, expiry, no stacked WALT boost.
     */
    const struct nexus_memory_profile *mp=&nexus_8895_memory;
    struct nexus_memory_window mw={0};
    for (unsigned int i=0; i<3; i++)
        nexus_memory_note(mp,&mw,100000+i*30000,120000+i*30000);
    assert(!mw.grants);
    nexus_memory_note(mp,&mw,190000,210000);
    assert(mw.grants==1 && mw.samples==4 && mw.deadline==4210000);
    assert(nexus_memory_live(mp,210000,mw.deadline));
    assert(!nexus_memory_live(mp,mw.deadline,mw.deadline));
    assert(!nexus_memory_live(mp,209999,mw.deadline));
    for (unsigned int i=0; i<100; i++)
        nexus_memory_note(mp,&mw,250000+i*100000,270000+i*100000);
    assert(mw.grants==1 && mw.samples==104);
    for (unsigned int i=0; i<4; i++)
        nexus_memory_note(mp,&mw,24210000+i*30000,24230000+i*30000);
    assert(mw.grants==2);
    mw=(struct nexus_memory_window){0};
    for (unsigned int i=0; i<12; i++)
        nexus_memory_note(mp,&mw,10000000+i*5000000ULL,10020000+i*5000000ULL);
    assert(!mw.grants); /* isolated reads do not qualify */
    mw=(struct nexus_memory_window){0};
    nexus_memory_note(mp,&mw,1000000,5000001);
    assert(!mw.samples); /* outlier, not measured decoder CPU time */
    for (unsigned int i=0; i<4; i++)
        nexus_memory_note(mp,&mw,6000000+i*1000,6000500+i*1000);
    assert(!mw.grants); /* even enough pages need actual duration */
    assert(nexus_memory_demand(mp,40,40,200)==65);
    assert(nexus_memory_demand(mp,40,80,200)==80);
    assert(nexus_memory_demand(mp,0,0,200)==0);
    assert(nexus_memory_demand(mp,149,149,200)==150);
    assert(nexus_memory_demand(mp,180,180,200)==180);
    for (unsigned int cap=1;cap<=1024;cap*=2)
        for (unsigned int raw=0;raw<=cap;raw++) {
            unsigned int u=nexus_memory_demand(mp,raw,raw,cap);
            assert(u>=raw && u<=cap && u-raw<=cap/8);
        }

    /* Actual EGO request: codec headroom never modifies raw/WALT or OC,
     * expired/disabled leases and already larger WALT demand do nothing.
     */
    reset(); eagov_allow_oc=false; eagov_auto_oc=true;
    eagov_cpus[0].zram_deadline=14000000ULL;
    request_at(80,11000000ULL); drain();
    assert(state.last_peak==80 && state.last_demand==80 &&
           state.last_fused_demand==105 && state.last_zram_peak==105);
    assert(state.zram_assists==1 && !state.oc_active);
    assert(!eagov_should_scan(&state,now,80,105,0)); /* no repeated urgent scan */
    request_at(80,14000000ULL); drain();
    assert(state.last_zram_peak==0 && state.last_fused_demand==80);
    eagov_cpus[0].zram_deadline=23000000ULL;
    eagov_zram_aware=false;
    request_at(80,20000000ULL); drain();
    assert(state.last_zram_peak==0);
    eagov_zram_aware=true; eagov_cpus[0].demand=130;
    request_at(80,21000000ULL); drain();
    assert(state.last_zram_peak==0 && state.last_fused_demand==130);
    reset(); eagov_allow_oc=false; eagov_auto_oc=true;
    qos_max=100;
    eagov_cpus[0].zram_deadline=14000000ULL;
    request_at(90,11000000ULL); drain();
    assert(state.last_zram_peak==115 && last_applied==100 && !state.oc_active);
    /* A delayed worker never applies a target raised only by an
     * expired memory hint. The existing QoS and native OC checks remain.
     */
    reset(); eagov_allow_oc=false; eagov_auto_oc=true;
    eagov_cpus[0].zram_deadline=14000000ULL;
    request_at(75,11000000ULL);
    assert(state.last_zram_peak==100 && state.target_state==1 && irq_pending);
    now=14000000ULL; drain();
    assert(state.last_zram_peak==0 && last_applied==100 && !state.oc_active);
    puts("PASS: NX47 measured decode leases, cooldown, expiry, no stacked hints, QoS and no hint OC");

    /* Actual governor bridge: with fresh conservative battery state, only
     * auto-OC refill is halved; disabled observation restores NX51 refill. */
    reset(); eagov_allow_oc=false; eagov_auto_oc=true;
    nexus_budget_reset(&state.oc_budget, 1);
    now=80000001ULL;
    eagov_update_auto_oc(&state, now, 100, 300);
    assert(state.oc_budget.credit==10000000ULL && !state.oc_active);
    reset(); eagov_allow_oc=false; eagov_auto_oc=true;
    test_battery_conserve=true;
    nexus_budget_reset(&state.oc_budget, 1);
    now=80000001ULL;
    eagov_update_auto_oc(&state, now, 100, 300);
    assert(state.oc_budget.credit==5000000ULL && !state.oc_active);
    puts("PASS: NX52 adaptive battery input reaches actual governor OC accounting");

    puts("PASS: NX46 fused WALT demand, urgent event path, portable capacity, Eco coalescing and no prediction OC");
    puts("PASS: NX04 mode engine, NEXUS worker, deadline, queued QoS, I/O wakeups, down pacing and QoS cuts");
    return 0;
}
'''

source = (ROOT / "kernel/sched/cpufreq_energy_aware.c").read_text()
zram = (ROOT / "drivers/block/zram/zram_drv.c").read_text()
read = function(zram, "__zram_bvec_read")
for needle in ("PageSwapCache(page)", "!partial_io", "current->mm",
               "!strcmp(zram->compressor, \"lzokd-rle\")",
               "if (!ret && start_ns)", "alice_nexus_zram_note_decode"):
    assert needle in read, needle
assert read.index("ret = zcomp_decompress") < read.index("alice_nexus_zram_note_decode") < read.index("zcomp_stream_put")
assert "alice_nexus_zram_note_decode" not in function(zram, "__zram_bvec_write")
assert zram.count("alice_nexus_zram_note_decode(") == 1
assert "eagov_update_auto_oc(ea, time, raw_peak, high)" in source
names = ("eagov_read_demand", "eagov_qos_range", "eagov_limit_oc", "eagov_update_auto_oc", "eagov_revalidate_target", "eagov_oc_timer", "eagov_busy_power", "eagov_request", "eagov_should_scan", "eagov_iowait_needs_scan", "eagov_worker_revalidate", "eagov_work", "eagov_irq_work")
defines = "\n".join(re.findall(r"^#define EAGOV_[^\n]+", source, re.M))
profile = re.search(r"static const struct nexus_fusion_profile nexus_exynos8895 = \{.*?\n\};", source, re.S).group()
memory_profile = re.search(r"static const struct nexus_memory_profile nexus_8895_memory = \{.*?\n\};", source, re.S).group()
code = PREAMBLE + defines + "\n" + profile + "\n" + memory_profile + "\n" + "\n".join(function(source, name) for name in names) + TESTS
with tempfile.TemporaryDirectory(prefix="ego-port-test-") as tmp:
    test = Path(tmp) / "test.c"
    binary = Path(tmp) / "test"
    test.write_text(code)
    subprocess.run(shlex.split(os.environ.get("HOSTCC", "cc")) + [
        "-std=gnu11", "-O2", "-Wall", "-Wextra", "-Werror",
        "-Wno-unused-parameter", "-fsanitize=undefined", "-fno-sanitize-recover=all",
        "-iquote" + str(ROOT / "kernel/sched"), "-iquote" + str(ROOT / "include"), str(test), "-o", str(binary)
    ], check=True)
    subprocess.run([str(binary)], check=True, cwd=tmp)
