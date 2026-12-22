# ALICE NEXUS NX03 — bounded I/O response and reliable suspend status
## Baseline
NX02 kernel 3b761f3af5800ff858999fae5f25e425b99af221. Vendor remains the
byte-identical R42A/NX01/NX02 image (SHA-256
29fe3a437f42dd430c3d722f6e97c717b4eb263782994e90ddbf558bb5ce09bc).
S8+ dream2lte / Exynos8895 only. No change to Kconfig, DTS, OPP tables,
thermal, voltage, KernelSU, SELinux, camera, memory reclaim or GPU drivers.
Keep the actual energy-aware model, adaptive automatic OC budget and native QoS.

## Evidence and bounded changes
User reported high screen-off drain and repeated suspension attempts. A live
snapshot showed 14022 accepted wakeup counts, 13630 reported successes and
392 failures, with USB and Wi-Fi wake sources while connected. This does not
identify the source of each wake. Do not disable wake sources or assume that
USB-connected samples represent battery-only operation.

The pinned Exynos platform driver converted arm_cpuidle_suspend() to bool
and returned that bool as a platform errno. A positive 1 propagates through
pm_suspend() to the state sysfs store (error ? error : n), i.e. a positive
short write rather than a negative errno. Preserve the actual negative errno;
normalize positive errors to -EAGAIN. Before entry, treat prepared hardware as
an abort until PSCI confirms success, including the core-pending wake path
where syscore_resume runs without platform enter. No changes to PMU masks,
power modes, suspend order, interrupts, platform clock programming or RTC.
Positive-return frequency and any battery benefit must be measured on device.

Read-only nexus_sleep_stats adds mem-success accounting duration buckets,
mem failures, total sleep nanoseconds (boot offset delta sampled inside the
PM mutex), and platform entry/failure counters. This is timekeeping-accounted
sleep, not measured physical residency. Buckets are disjoint. Snapshot fields
are best-effort independent counters; no timers or background sampling.

For UI responsiveness, when an outstanding native I/O boost crosses the
selected modeled capacity, scan the same EGO energy model immediately instead
of waiting up to the ordinary 2ms scan interval. Other samples retain pacing.
I/O alone cannot grant OC. No new governor or fixed high clock, no new timer.

## Tests
Host C tests execute extracted real platform entry, prepare, bucket and
governor worker functions, including PSCI errors, skipped entry, CP/VTS modes,
limits, native I/O, OC deadlines, and QoS. Exact-config CI verifies unchanged
DTBH, original ramdisk/header, policy restrictions and vendor hash.
Runtime results are unproven: verify device boot, camera, notifications, UI,
thermal, charging and same-condition 60+ minute unplugged sleep. Roll back to
private release nexus-nx02-exact-50781840398 if needed. Never auto-flash.
