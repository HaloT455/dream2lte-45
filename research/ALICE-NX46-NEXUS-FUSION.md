# ALICE Nexus NX46 — unified CPU frequency demand engine

Base: 263c71f67c4deca7a7c4e0d60236a4afda58c850 (NX45.1 LZOKD-RLE Fast).
First target: Galaxy S8+ Exynos8895 / dream2lte, Linux 4.4.302.
One governor, `alice_nexus`; legacy sysfs directory `energy_aware` stays
compatible. No interactive or second governor, and no scheduler replacement.

## Architecture

* Energy Aware: keep the validated Samsung EGO native DTS/ASV power and
  capacity model, idle cost, existing QoS handling and sleeping driver worker.
* WALT: previous-window boosted utilization remains the measured baseline
  for automatic OC eligibility. For each local scheduler callback, integrate
  current-window normalized execution (no extrapolation) and at most
  native_capacity/8 queue lead when concurrent runnable work is observed.
  Clamp the added demand to native capacity. Do not add prediction for DL,
  PELT fallback, disabled WALT, no runnable task or negative SchedTune.
  Keep cross-CPU baseline samples valid for their existing window; expire
  the supplemental prediction after 8 ms (bounded timestamp skew).
* schedutil: exploit the existing scheduler hooks; a meaningful predicted
  rise can trigger an immediate EGO evaluation, and only when Eco is
  confirmed at the lowest applied OPP with no pending work/OC and unchanged
  QoS, merge ordinary 2 ms scan requests into up to 8 ms. No polling timer.
  I/O wakeups, DL and QoS bypass coalescing; existing 8 ms down hold remains.
* Combine measured demand, bounded WALT prediction and existing I/O boost
  by max, not sum. The existing EGO selector alone chooses a supported OPP.
  Neither supplemental WALT demand nor I/O headroom grants automatic OC.
  No compulsory sequence of intermediate OPPs or fake residency coverage.

## Porting contract

The new `kernel/sched/alice_nexus_fusion.h` is a GPL-2.0 portable,
allocation-free policy core. It uses only integer capacity units, signed
nanosecond sample age and a supplied nexus_fusion_profile. Profile divisors
must be positive, timestamp bounds representable as signed 64-bit values.
It does not contain CPU IDs, Exynos OPPs, voltages, QoS classes or hardware
registers. The Exynos8895 adapter is in cpufreq_energy_aware.c.

To port, provide a scheduler adapter with comparable invariant baseline,
observed and runnable-queue demand; if unavailable, use baseline only.
Supply a validated per-policy native capacity/energy table, real cpufreq
OPPs, QoS/thermal limits, platform transition API, and a reviewed profile.
Test on the target kernel API; do not copy 8895 DTS, ASV, OC budgets or
Samsung-specific QoS classes into another SoC. This is not a claim of
universal compatibility or a full WALT/schedutil backport.

Reference paths in the current tree: kernel/sched/sched.h (cpu_util_freq,
cpu_util), kernel/sched/walt.c, kernel/sched/cpufreq_schedutil.c,
kernel/sched/energy_aware_model.h and energy_aware_samsung_et.h.
Upstream CPUFreq/schedutil: https://docs.kernel.org/admin-guide/pm/cpufreq.html
WALT reference: https://android.googlesource.com/kernel/common/

## Verification and A/B gate

Host regression executes the real request/worker/scan functions and checks
bounded lead, multiple capacity scales, stale peer expiry, urgent rises,
Eco coalescing, DL/I/O/QoS bypass and no forecast-created OC lease, plus
existing OC timer/worker interleavings. CI repeats all NX45.1 codec,
memory, security and hardware invariants, checks exact source/config
whitelists, compiles ARM64 and repacks using the original DTB/ramdisk.
Vendor bytes must match NX05/NX45.1. No UFS/eMMC swap, no new frequency
or voltage table, no changed thermal/SELinux/BT/camera policies.

On device, compare NX45.1 with NX46 using same apps, brightness, resolution,
network, battery state and ambient conditions, unplugged. Record multiple
active runs (launcher/app open-close, camera, multitasking) and a separate
screen-off idle run with USB disconnected. Stop if instability or excessive
heating occurs. Inspect per-policy energy_aware/fusion_stats, nexus_mode,
oc_status, time_in_state, surfaceflinger misses/frame pacing, battery charge
delta, temperature and nexus_sleep_stats. A lower scan count alone does
not establish battery savings; a higher forecast count alone does not
establish improved responsiveness. Revert to the exact prior NX45.1 boot
if jank, camera/BT regression, battery drain, thermals or stability worsen.
No auto flash. Device results remain unverified until tested.
