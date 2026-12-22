# NX06: measured native upward-clamp retry coalescing

Baseline: NX05 f33259836aff97ae109eebe2eb36308c0abe1ade, S8+ dream2lte.
Vendor unchanged: SHA256 29fe3a437f42dd430c3d722f6e97c717b4eb263782994e90ddbf558bb5ce09bc.

NX05 field report (aggregate only; private raw logs not committed):
* Launcher 960/5245 janky frames (18.30%), CPU/UI p95 85 ms vs GPU p95 19 ms.
* CPU sample over ~113 s: system_server 10%, Google Play services 6.3%, alice_nexus little worker 3.3% and big worker 0.7%, kswapd0 1.5% (percent of a core).
* MemAvailable ~977 MiB, swap in use ~943 MiB; PSI 0 at snapshot. Full meminfo dumps timed out; LMKD had short repeated attempts without an eligible cached process. No proof of persistent reclaim or insufficient swap.
* 56 accounted successful suspend entries, 2767.8 s accounted suspend; 13 failures. Battery history shows 58m unplugged, 51m screen off; 100% to 99% before reconnect. Fuel gauge reports ASOC 72 and authentication false; reading at full-charge plateau cannot establish runtime.
* Snapshot on USB: AP 36.5 C, battery 33 C, thermal status 0. Reported higher temperatures not captured at load.
* cpuset write denied and missing newer allocator/security HAL are separate compatibility leads; not enough evidence for permission or HAL changes.

The old worker retries a successful but lower-than-selected hardware OPP on the next model scan without a bounded retry; host regression reproduces the path. Whether this explains field worker usage remains unverified (there were no driver clamp counters in NX05).

NX06 adds an 8 ms scheduler-driven retry bound only for identical successful native upward clamps with an unchanged target/current OPP/effective limits and no burst lease. QoS changes, downward requests, errors, deadline callbacks, new targets, clock rollback and OC remain outside the deferral. No periodic timer or model change. Four counters in oc_status make the hypothesis measurable. Compare both policies over the same workload. If no skips, this was not a material contributor; do not attribute changes to it.

Preserve all NX05 modes, 2ms scan and OC budget, exact original config/DTB/ramdisk, memory subsystem, thermal, KSU and vendor bytes. No flash automation.
Rollback: nexus-nx05-exact-51026053404; same vendor. Test camera, AF/AE, flash/video, Bluetooth, wake, multitask, temperature, unplugged idle A/B. Keep tested NX05 boot before evaluation. No battery lifespan claim.
