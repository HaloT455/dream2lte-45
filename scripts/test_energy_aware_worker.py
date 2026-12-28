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
static bool eagov_allow_oc, eagov_auto_oc;
static bool mock_battery_saver;
static bool is_battery_saver_on(void) { return mock_battery_saver; }
#define container_of(p, t, m) ((t *)((char *)(p) - offsetof(t, m)))
#define max(a, b) ((a) > (b) ? (a) : (b))
#define min(a, b) ((a) < (b) ? (a) : (b))
#define clamp_val(v, low, high) min(max(v, low), high)
#define WARN_ON_ONCE(x) (x)
#define per_cpu(name, cpu) (name[cpu])
#define for_each_cpu(cpu, mask) for (cpu = 0; cpu < NR_CPUS; cpu++) if (*(mask) & (1U << cpu))
static unsigned int cpumask_weight(const unsigned int *mask) { return __builtin_popcount(*mask); }
#define CONFIG_SCHED_WALT
#define SCHED_CAPACITY_SHIFT 10
#define min_t(type, a, b) min((type)(a), (type)(b))
#define max_t(type, a, b) max((type)(a), (type)(b))
struct rq { u64 age_stamp, rt_avg; };
static struct rq mock_rq;
static unsigned long mock_raw_util, mock_boosted_util;
static bool walt_disabled;
static unsigned int sysctl_sched_use_walt_cpu_util = 1;
static int smp_processor_id(void) { return 0; }
static struct rq *cpu_rq(int cpu) { return &mock_rq; }
static unsigned long cpu_util_freq(int cpu) { return mock_raw_util; }
static unsigned long boosted_cpu_util(int cpu) { return mock_boosted_util; }
static void sched_avg_update(struct rq *rq) {}
static u64 sched_avg_period(void) { return 1000; }
static u64 div64_u64(u64 x, u64 y) { return x/y; }

struct cpufreq_policy { unsigned int min, max, cur; unsigned int *cpus; };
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
    unsigned int applied_low, applied_high;
    u64 worker_runs, driver_calls, driver_skipped, driver_mismatch, driver_errors;
    unsigned int nr_native_states, last_peak, last_low, last_high;
    unsigned int last_unboosted_peak, last_oc_peak;
    u64 last_scan, last_freq_update, ramp_started_ns;
    unsigned int ramp_goal;
    bool ramp_step_used;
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
struct eagov_cpu { u64 time; unsigned int util, raw_util; bool valid; struct eagov_iowait iowait; };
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
static u64 now, mock_driver_ns;
static unsigned int applied_log[128], applied_count;
static u64 ktime_get_ns(void) { return now; }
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
    if (applied_count < 128) applied_log[applied_count++] = p->cur;
    now += mock_driver_ns;
    return 0;
}
'''

TESTS = r'''
static void reset(void) {
    memset(&state, 0, sizeof(state)); memset(eagov_cpus, 0, sizeof(eagov_cpus));
    mask = 1; policy = (struct cpufreq_policy){100, 300, 100, &mask};
    state.policy = &policy;
    state.qos_min_class = 1; state.qos_max_class = 2;
    qos_min = 0; qos_max = 300;
    state.model = (struct eagov_energy_model){states, 3, 0, 0, 0};
    state.nr_native_states = 2;
    mock_battery_saver = false;
    eagov_allow_oc = true;
    eagov_auto_oc = false;
    state.target_state = state.applied_state = state.ramp_goal = EAGOV_NO_STATE;
    state.enabled = true;
    state.modes.mode = NEXUS_BALANCED;
    irq_pending = work_pending = fail_driver = clamp_driver = stop_in_driver = false;
    irq_calls = driver_calls = last_applied = inject_count = applied_count = 0;
    mock_driver_ns = 0;
    timer_callback_running = false;
    now = 1;
    nexus_budget_reset(&state.oc_budget, now);
    state.oc_budget.credit = NEXUS_MAX_NS; /* rested device */
}
static void request_split(unsigned int util, unsigned int raw) {
    unsigned long flags;
    raw_spin_lock_irqsave(&state.lock, flags);
    now += 10000000ULL;
    eagov_cpus[0].time = now;
    eagov_cpus[0].util = util;
    eagov_cpus[0].raw_util = raw;
    eagov_cpus[0].valid = true;
    eagov_request(&state, eagov_cpus[0].time);
    raw_spin_unlock_irqrestore(&state.lock, flags);
}
static void request(unsigned int util) { request_split(util, util); }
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
    eagov_cpus[1] = (struct eagov_cpu){.time = 5, .util = 270, .raw_util = 270, .valid = true};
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
        .time = 30000000ULL, .util = 120, .raw_util = 120, .valid = true
    };
    request_at(40, 10000000ULL); drain();
    assert(state.last_peak == 120 && eagov_cpus[1].valid);
    eagov_cpus[1].time = 40000000ULL;
    request_at(40, 10000001ULL); drain();
    assert(state.last_peak == 40 && !eagov_cpus[1].valid);
    request_at(40, 40000000ULL); drain();
    assert(state.last_peak == 40 && last_applied == 100);
    eagov_cpus[1] = (struct eagov_cpu){
        .time = 40000000ULL, .util = 120, .raw_util = 120, .valid = true
    };
    request_at(40, 60000000ULL); drain();
    assert(state.last_peak == 120 && eagov_cpus[1].valid);
    request_at(40, 60000001ULL); drain();
    assert(state.last_peak == 40 && !eagov_cpus[1].valid);

    /* NX19: a raw external floor above native does not grant OC. */
    reset();
    state.nr_native_states = 2;
    qos_min = 300;
    unsigned int effective_low, effective_high;
    eagov_qos_range(&state, &effective_low, &effective_high);
    assert(effective_low == 200 && effective_high == 300);
    qos_max = 100;
    eagov_qos_range(&state, &effective_low, &effective_high);
    assert(effective_low == 200 && effective_high == 100);
    policy.min = 300; qos_max = 300;
    eagov_qos_range(&state, &effective_low, &effective_high);
    assert(effective_low == 300 && effective_high == 300);

    /* One unavailable QoS endpoint must not suppress the other. */
    reset(); qos_min = -1; qos_max = 200;
    request(300); drain(); assert(last_applied == 200);
    reset(); qos_min = 200; qos_max = -1;
    request(40); drain(); assert(last_applied == 200);
    reset(); qos_min = -1; qos_max = -1;
    request(40); drain(); assert(last_applied == 100);

    reset(); eagov_allow_oc = false;
    request(300); drain(); assert(last_applied == 200);
    assert(!eagov_should_scan(&state, now, 300, 0));
    assert(eagov_should_scan(&state, now, 300, SCHED_CPUFREQ_DL));
    assert(eagov_should_scan(&state, now + EAGOV_SCAN_NS, 300, 0));
    eagov_allow_oc = true;
    assert(eagov_should_scan(&state, now, 300, 0));
    request(300); drain(); assert(last_applied == 300);
    eagov_allow_oc = false; qos_max = 100;
    assert(eagov_should_scan(&state, now, 300, 0));
    request(300); drain(); assert(last_applied == 100);
    reset(); request(40); drain();
    assert(!eagov_should_scan(&state, now, 41, 0));
    assert(eagov_should_scan(&state, now, 100, 0));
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
    reset(); request(40); qos_min = 200; drain();
    assert(driver_calls == 1 && last_applied == 200 && state.applied_state == 1);
    reset(); request(40); qos_min = 200; qos_max = 100; drain();
    assert(last_applied == 100); /* conflicting floor never defeats ceiling */
    reset(); request(40); drain();
    state.queued = true; irq_pending = true;
    drain();
    assert(driver_calls == 1 && state.driver_skipped == 1 && state.driver_calls == 1);
    state.queued = true; irq_pending = true; qos_max = 200;
    drain(); /* changed bounds require driver revalidation */
    assert(driver_calls == 2 && state.driver_skipped == 1);
    state.queued = true; irq_pending = true; policy.cur = 200;
    drain(); /* external change requires actual driver work */
    assert(driver_calls == 3 && last_applied == 100);
    reset(); request(40); fail_driver = true; drain();
    assert(state.driver_errors == 1 && state.driver_calls == 1);
    reset(); request(40); clamp_driver = true; drain();
    assert(state.driver_mismatch == 1 && state.driver_calls == 1);
    puts("PASS: NX20 queued minimum, ceiling conflict, verified coalescing and worker counters");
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
        .time = 10000000ULL, .util = 120, .raw_util = 120, .valid = true,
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
    assert(!eagov_should_scan(&state, now + 1000000ULL, 20, 0));
    assert(!eagov_should_scan(&state, now + 2000000ULL, 20, 0));
    assert(eagov_should_scan(&state, now + 4000000ULL, 20, 0));
    assert(eagov_should_scan(&state, now, 160, 0)); /* immediate rise */
    assert(eagov_should_scan(&state, now, 20, SCHED_CPUFREQ_DL));

    /* NX13: saver-only, low-utilization ECO scan pacing. */
    mock_battery_saver = true;
    assert(!eagov_should_scan(&state, now + 2000000ULL, 20, 0));
    assert(!eagov_should_scan(&state, now + 3999999ULL, 20, 0));
    assert(eagov_should_scan(&state, now + 4000000ULL, 20, 0));
    state.last_peak = 49;
    assert(eagov_should_scan(&state, now + 2000000ULL, 51, 0));
    state.last_peak = 20;
    assert(eagov_should_scan(&state, now, 160, 0));
    assert(eagov_should_scan(&state, now, 20, SCHED_CPUFREQ_DL));
    qos_min = 200;
    assert(eagov_should_scan(&state, now, 20, 0));
    qos_min = 0;
    qos_max = 100;
    assert(eagov_should_scan(&state, now, 20, 0));
    qos_max = 300;
    /* Low-duty pacing must not affect normal wake or other active modes. */
    state.modes.mode = NEXUS_BALANCED;
    assert(eagov_should_scan(&state, now + 2000000ULL, 20, 0));
    state.modes.mode = NEXUS_ECO;
    mock_battery_saver = false;
    assert(!eagov_should_scan(&state, now + 2000000ULL, 20, 0));
    state.queued = true;
    assert(eagov_should_scan(&state, now + 2000000ULL, 20, 0));
    state.queued = false;
    policy.cur = 200;
    assert(eagov_should_scan(&state, now + 2000000ULL, 20, 0));
    policy.cur = 100;
    assert(eagov_should_scan(&state, now + 2000000ULL, 51, 0));
    struct eagov_iowait eco_io = {.pending=true, .boost=50};
    assert(eagov_iowait_needs_scan(&state,&eco_io));
    mock_battery_saver = true;
    assert(eagov_iowait_needs_scan(&state,&eco_io));
    mock_battery_saver = false;
    request_at(130, 34000000ULL); drain();
    assert(state.modes.mode == NEXUS_ENERGY_AWARE);
    assert(!eagov_should_scan(&state, now+1000000ULL,130,0));
    assert(eagov_should_scan(&state, now+2000000ULL,130,0));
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
    assert(nexus_mode_scan_ns(NEXUS_ECO)==2000000ULL);
    assert(nexus_mode_scan_ns(NEXUS_ENERGY_AWARE)==2000000ULL);
    nexus_mode_restart(&m);
    assert(m.mode==NEXUS_BALANCED && !m.low_tracking);

    /* Saver suppresses new automatic OC even with sustained demand. */
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    mock_battery_saver = true;
    request(200); drain(); request_at(200, now + NEXUS_DEMAND_NS); drain();
    assert(!state.oc_active && state.oc_entries == 0 && last_applied <= 200);
    mock_battery_saver = false;
    for (unsigned int i = 0; i < 10 && !state.oc_active; i++) {
        request(200); drain();
    }
    assert(state.oc_active && last_applied == 300);
    mock_battery_saver = true;
    request(200); drain(); assert(!state.oc_active && last_applied <= 200);

    /* A queued OC target is revalidated even without another util callback. */
    reset(); eagov_allow_oc = false; eagov_auto_oc = true;
    request(200); drain(); request_at(200, now + NEXUS_DEMAND_NS);
    assert(state.oc_active && irq_pending);
    mock_battery_saver = true;
    drain(); assert(!state.oc_active && last_applied <= 200);

    /* All pairs in the 17-OPP model, normal demand, adjacent up/down. */
    reset();
    struct eagov_energy_state ramp[17];
    for (unsigned int i = 0; i < 17; i++)
        ramp[i] = (struct eagov_energy_state){100*(i+1),100*(i+1),100*(i+1),10};
    state.model.states = ramp;
    state.model.nr_states = 17;
    state.nr_native_states = 17;
    policy.max = 1700; qos_max = 1700;
    state.last_peak = 20;
    for (unsigned int prev = 0; prev < 17; prev++) {
        policy.cur = ramp[prev].frequency;
        for (unsigned int target = 0; target < 17; target++) {
            unsigned int want = target > prev ? prev + 1 :
                                target < prev ? prev - 1 : target;
            assert(eagov_transition_state(&state, target, prev) == want);
        }
    }
    policy.cur = 100;
    assert(eagov_transition_state(&state, 16, 0) == 1);
    assert(eagov_transition_state(&state, 16, EAGOV_NO_STATE) == 16);
    qos_min = 900;
    assert(eagov_transition_state(&state, 16, 0) == 16);
    qos_min = 0;
    state.last_peak = 200;
    assert(eagov_transition_state(&state, 16, 0) == 1);
    state.last_peak = 201; /* intermediate cannot serve raw demand */
    assert(eagov_transition_state(&state, 16, 0) == 16);
    state.last_peak = 20;
    state.modes.mode = NEXUS_ENERGY_AWARE;
    assert(eagov_transition_state(&state, 16, 0) == 16);
    state.modes.mode = NEXUS_PERFORMANCE_BURST;
    assert(eagov_transition_state(&state, 16, 0) == 16);
    state.modes.mode = NEXUS_BALANCED;
    /* Bounded intermediate steps: even zero-latency drivers get at most two calls. */
    state.ramp_goal = EAGOV_NO_STATE;
    state.target_state = 16; state.applied_state = 0; state.queued = true;
    irq_pending = true;
    drain();
    assert(driver_calls == 2 && last_applied == 1700 && state.applied_state == 16);
    assert(applied_count == 2 && applied_log[0] == 200 && applied_log[1] == 1700);
    state.target_state = 0; state.queued = true; irq_pending = true;
    driver_calls = applied_count = 0;
    drain();
    assert(driver_calls == 2 && last_applied == 100 && state.applied_state == 0);
    assert(applied_log[0] == 1600 && applied_log[1] == 100);
    /* 1 ms per mock call: deadline spans requeues, then finishes directly. */
    mock_driver_ns = 1000000ULL;
    state.target_state = 16; state.queued = true; irq_pending = true;
    driver_calls = applied_count = 0;
    drain();
    assert(driver_calls == 2 && applied_log[0] == 200 &&
           applied_log[1] == 1700);
    assert(state.ramp_goal == EAGOV_NO_STATE);
    /* Current above thermal cap or revoked OC: immediate down-clamp. */
    qos_max = 900;
    assert(eagov_transition_state(&state, 8, 16) == 8);
    qos_max = 1700; state.nr_native_states = 13;
    mock_battery_saver = true;
    assert(eagov_transition_state(&state, 12, 16) == 12);
    mock_battery_saver = false;
    state.nr_native_states = 17; state.ramp_goal = EAGOV_NO_STATE;
    policy.cur = 100;
    assert(eagov_transition_state(&state, 16, 0) == 1);
    now += EAGOV_RAMP_NS;
    assert(eagov_transition_state(&state, 16, 0) == 16);


    /* Exact user-provided lists (kHz); mock capacities, eligible OPPs.
     * Explicit allow_oc is a test fixture only, never shipped in boot. */
    static const unsigned int big[] = {741000,858000,962000,1066000,1170000,
        1261000,1469000,1703000,1807000,1937000,2002000,2158000,2314000,
        2496000,2574000,2652000,2704000};
    static const unsigned int little[] = {455000,598000,715000,832000,949000,
        1053000,1248000,1456000,1690000,1794000,1898000,2002000};
    unsigned int pairs = 0;
    for (unsigned int cl = 0; cl < 2; cl++) {
        const unsigned int *freqs = cl == 0 ? big : little;
        unsigned int n = cl == 0 ? sizeof(big)/sizeof(big[0]) : sizeof(little)/sizeof(little[0]);
        reset();
        for (unsigned int i = 0; i < n; i++)
            ramp[i] = (struct eagov_energy_state){freqs[i], 100+50*i,100+10*i,10};
        state.model.states = ramp; state.model.nr_states = n;
        state.nr_native_states = cl == 0 ? 13 : 9;
        policy.min = freqs[0]; policy.max = freqs[n-1]; qos_max = freqs[n-1];
        state.last_peak = 20;
        for (unsigned int prev = 0; prev < n; prev++) {
            policy.cur = freqs[prev];
            for (unsigned int goal = 0; goal < n; goal++) {
                unsigned int want = goal > prev ? prev + 1 : goal < prev ? prev - 1 : goal;
                assert(eagov_transition_state(&state, goal, prev) == want);
                pairs++;
            }
        }
        policy.cur = freqs[0]; state.applied_state = 0; state.target_state = n-1;
        state.ramp_goal = EAGOV_NO_STATE; state.queued = true; irq_pending = true;
        drain();
        assert(applied_count == 2);
        assert(applied_log[0] == freqs[1] && applied_log[1] == freqs[n-1]);
        state.target_state = 0; state.queued = true; irq_pending = true;
        applied_count = driver_calls = 0;
        drain();
        assert(applied_count == 2);
        assert(applied_log[0] == freqs[n-2] && applied_log[1] == freqs[0]);
        /* Every OPP remains a selectable final target. */
        for (unsigned int i=0; i<n; i++) {
            state.target_state=i; state.queued=true; irq_pending=true;
            drain(); assert(policy.cur==freqs[i]);
        }
        printf("PASS: %s %u OPPs, bounded stages and all selectable\n", cl == 0 ? "BIG" : "LITTLE", n);
    }
    printf("PASS: %u exact-list transition pairs\n",pairs);
    puts("PASS: NX20 settled ECO pacing and unmodified urgent paths");
    /* Run actual sampling function, preserve WALT vs PELT and DL behavior. */
    reset(); unsigned int raw;
    mock_raw_util=40; mock_boosted_util=180;
    assert(eagov_read_util(&state,1000,0,&raw)==180 && raw==40);
    assert(eagov_read_util(&state,1000,SCHED_CPUFREQ_DL,&raw)==300 && raw==40);
    mock_raw_util=180; mock_boosted_util=40;
    assert(eagov_read_util(&state,1000,0,&raw)==40 && raw==180);
    sysctl_sched_use_walt_cpu_util=0;
    mock_rq.age_stamp=1000; mock_rq.rt_avg=102400;
    mock_raw_util=40; mock_boosted_util=180;
    assert(eagov_read_util(&state,1000,0,&raw)==209 && raw==69);
    sysctl_sched_use_walt_cpu_util=1;
    /* Positive synthetic boost or DL signal cannot grant OC. */
    reset(); eagov_allow_oc=false; eagov_auto_oc=true;
    for (int i=0;i<20;i++) { request_split(200,40); drain(); assert(!state.oc_active); }
    assert(state.oc_entries==0 && state.last_peak==200 &&
           state.last_unboosted_peak==40 && state.last_oc_peak==40);
    assert(policy.cur==200); /* native max still available for UI */
    reset(); eagov_allow_oc=false; eagov_auto_oc=true;
    request_split(40,200); drain(); request_split(40,200); drain();
    assert(!state.oc_active && state.last_oc_peak==40);
    reset(); eagov_allow_oc=false; eagov_auto_oc=true;
    request_split(200,200); drain(); request_split(200,200); drain();
    assert(state.oc_active && state.oc_entries==1 && state.last_oc_peak==200);
    assert(policy.cur==300);
    reset(); eagov_allow_oc=false; eagov_auto_oc=true; mask=3;
    eagov_cpus[1]=(struct eagov_cpu){.time=10000000,.util=40,.raw_util=200,.valid=true};
    request_split(200,40); drain(); request_split(200,40); drain();
    assert(!state.oc_active && state.last_oc_peak==40);
    puts("PASS: NX23 measured-demand OC gate, independent native UI demand and bounded ramps");
    puts("PASS: NX12 saver OC gate, stale queued grant and bounded OPP ramps, 2ms budget, urgent/thermal/QoS/OC bypass regressions");
    puts("PASS: NX04 mode engine, NEXUS worker, deadline, queued QoS, I/O wakeups, down pacing and QoS cuts");
    return 0;
}
'''

source = (ROOT / "kernel/sched/cpufreq_energy_aware.c").read_text()
names = ("eagov_read_util", "eagov_qos_range", "eagov_limit_oc", "eagov_update_auto_oc", "eagov_revalidate_target", "eagov_oc_timer", "eagov_busy_power", "eagov_request", "eagov_should_scan", "eagov_iowait_needs_scan", "eagov_transition_state", "eagov_work", "eagov_irq_work")
defines = "\n".join(re.findall(r"^#define EAGOV_[^\n]+", source, re.M))
code = PREAMBLE + defines + "\n" + "\n".join(function(source, name) for name in names) + TESTS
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
