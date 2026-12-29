# NX51 battery-first Mini ALICE observation fix
Parent: NX50 source e6eea407b7b1b0c60e8515ec580b8cb15ddd07d9.
User NX50 runtime: both CPU policies alice_nexus, Fusion and memory enabled,
LZOKD-RLE active, only zram0 swap, memory service running with expected
vendor payload hash, SELinux Enforcing. GPU stats samples=holds=rebounds=0.
During two snapshots separated by 40.43 seconds: little automatic OC grants
6767 -> 7144, big 1740 -> 1857. Model scan increments 22,848 / 25,761.
These are cumulative permission/scan counters, not energy measurements.
Device was USB-connected during snapshots; suspend=0 does not establish
off-cable suspend failure. Battery ASOC=72 is a firmware estimate only.

Changes:
* Correct primary DECON display observer: the actual decon_wait_for_vstatus
  implementation returns 1 on normal frame-start and returns recovery
  status after timeout. NX50 mistakenly required !chk_err. Require 1 AND
  actual frame counter at target, primary DSI, no timeout/emulation.
  The observer does not set resolution, FPS, brightness or touch timing.
* GPU statistics expose categorized reasons for rejected samples. Existing
  power, explicit lock, clock-limit and governor gates remain enforced.
  This fixes the confirmed observer bug but does not guarantee samples
  under all hardware/lock conditions. No VPU offload or new GPU OPPs.
* Reduce OC recharge rate from 1/4 inactive time to 1/8. Same 12..48ms
  leases, same pressure threshold, same table, unchanged native maximum
  and raw-demand immediate paths; sustained permission ceiling ~11.1%
  rather than 20% under an ideal continuous load. Not power savings proof.
* Pace ordinary Eco scans 4ms vs 2ms and Balanced 3ms vs 2ms. Keep 2ms for
  high demand/Burst and existing immediate QoS, DL, urgent rise, and I/O
  paths. No new polling/timer, no policy floor, no voltage/thermal edits.
* Reuse exact NX50 vendor; no missing ELF dependencies identified in the
  runtime evidence. Keep matched helper SHA and root mode unchanged.
  No new libraries, no camera/BT/DTB/ramdisk/storage change.
* Host test verifies actual display guard on normal, recovery, timeout,
  incomplete frame, and non-primary/emulated conditions; budget duty
  simulation and actual worker interleavings tested.
Device battery, UI latency and learner activity still require A/B testing.
Rollback: NX50 boot and unchanged NX50 vendor in private release.
