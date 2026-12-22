# ALICE NEXUS NX04 — Unified Adaptive Energy Engine

Base NX03: c9b73eb4586088120630401f9ee359eefbb4b415 (CI passed).
S8+ dream2lte / Exynos8895 only. The sole governor remains alice_nexus;
no Interactive or Schedutil governor is introduced. All active modes continue
through the existing Samsung EGO OPP search with native DTS/CAL/ASV costs,
independent 12.5% capacity reserve, and existing native QoS constraints.

## Five cooperating states (event-driven, not a userspace governor switch)

- Deep Sleep: OS-owned suspend-to-RAM, existing CPUFreq STOP/START and NX03
  PSCI handling. Count only positive timekeeping-accounted sleep intervals
  under the system PM mutex. No forced suspend, new wakeup timers, masking
  interrupts, or blocking of Wi-Fi, calls, alarms or notifications.
- Eco: after at least 12 ms of observed low demand (<=25% native cluster
  capacity, no additional I/O headroom, no OC lease). EGO floor margin 6%,
  full scan interval 4 ms; large rises, DL, QoS changes and meaningful newly
  pending I/O still scan immediately. Capacity reserve remains unchanged.
- Balanced: margin 12%, interval 2 ms (NX03 baseline).
- Energy Aware: I/O effective demand exceeds raw peak or raw load >=60%
  native capacity; hold until raw falls below 50% without I/O headroom.
  EGO margin 20%, interval 1 ms. Not a separate Linux governor; high load
  is a workload heuristic, not a claim to detect touch or frame deadlines.
- Performance Burst: only while the existing adaptive automatic OC lease
  is active; retain NX03 12–60 ms grant, refill/duty accounting, 35% margin
  at >=80% raw native demand and 12% otherwise, 2 ms scan interval.
  When the timer or worker revokes the lease, leave Burst immediately.
  No new OC OPPs, no changes to thermal/voltage rules or to OC budget.

These thresholds are conservative experimental choices, not measured optimal
values. Scan intervals are minimum intervals on scheduler callbacks, not timers.
Native QoS and the existing driver still enforce caps. No manual unlimited OC
is enabled by the image (auto_oc=1, allow_oc=0).

## Verification and telemetry
Read each policy's energy_aware/nexus_mode for current active mode and scan
counts. A stopped policy reports stopped, not deep_sleep. System-level
deep_sleep_accounted_entries and mem_accounted_sleep_ns remain in read-only
/sys/power/nexus_sleep_stats. These are timekeeping-accounted intervals, not
physical power-domain residency. Mode counts last for a policy instance;
they may reset if a policy is destroyed/recreated. No userspace daemon.

Host harness exercises actual EGO worker/request functions, mode transitions,
I/O boost, scan pacing, hysteresis, constraint/OC revocation, sleep counters
and Exynos PSCI errors. CI pins exact original config, DTBH, ramdisk, layout,
and vendor hash. GPU, RAM, kernel config, camera HAL, thermal, SELinux,
KernelSU and DTB retained. Camera and power compatibility still require
real device testing. Compare wakeup counters and controlled idle drain,
camera and UI jank against NX03 before interpreting results.
Rollback: nexus-nx03-exact-51010849045. Never auto-flash.
