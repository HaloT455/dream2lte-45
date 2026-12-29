# NX48 — Nexus GPU / display Mini ALICE
Parent: exact NX47 source, carrying NX05 vendor, LZOKD-RLE Fast and CPU fusion.
Device: Exynos8895 dream2lte, Mali r19p0. Experimental; not device-tested.

* Native GPU selector remains authoritative for every upclock. No new GPU
  OPP, voltage, clock, thermal threshold, QoS, CL boost, power state or
  polling interval. Existing final GPU target clamp remains authoritative.
* Read-only primary DSI DECON update publishes actual panel width, height
  and mode refresh rate after a successful normal update. It is **not**
  application FPS or logical Android render resolution. Stale context
  expires after about 126 ms. No mode, FPS, compositor or display writes.
* CPU publishes its own unboosted capacity utilization (per policy leader,
  bounded monotonic freshness). GPU reads it without taking CPU locks.
  No cross-domain boost, OC or new timer.
* The tiny per-GPU learner counts a real clock drop followed by utilization
  above the native upper threshold. It can defer one native downclock
  near the native lower threshold, only with fresh screen mode and real
  GPU load, sufficiently short existing sampling cadence, and CPU/render
  context. It cannot force an upclock or keep a low-load GPU high. A
  changed/stale mode or explicit QoS lock resets the transient learner.
* Runtime A/B: locate nexus_adaptive_gpu in /sys/module/*/parameters
  (root); 0 bypasses the learner, 1 enables. Read nexus_gpu_stats for
  samples, actual observed rebounds, holds and prior.
* Optional KernelSU userspace module stores only a bounded prior 0..2 in
  /data/adb/alice-nexus-memory/profile. This is a narrowly authorized
  settings file, NOT swap/writeback, no app names or activity log, no
  kernel filesystem I/O. Service checks every six ordinary sleep hours,
  no wakelock or alarm; writes only changed values via atomic rename.
  Prior only affects score after a fresh real rebound; cannot enable OC,
  alter thermal limits, increase max frequency or lengthen a hold.
  The service is **not** installed by the boot image. Install separately
  only if desired, and uninstall to remove profile. Learning without it
  is RAM-only and resets on reboot.
* Keep original vendor.img unchanged. Camera, Bluetooth, SELinux and
  ZRAM RAM-only are unchanged. NX47 boot rollback, if verified releasable,
  otherwise known stable NX46/NX05 boot as appropriate.
* Test A/B at identical brightness, actual display resolution and apps,
  unplugged. Compare SurfaceFlinger missed-frame deltas, nonzero
  gfxinfo frame count, GPU stats, CPU policy time_in_state, thermal and
  charge-counter delta during active and screen-off periods. No automatic
  resolution/FPS selection or battery-life claim until device validation.

## VPU feasibility
Exact source contains drivers/vision/vpu and vision-core. The VPU uses
VS4L graph configuration, stream/queue/dequeue and runtime-PM resume;
it is not a general-purpose CPU execution environment. No validated
graph/firmware or energy data exists for this scalar learning workload.
Do not open VPU, allocate vision buffers, inject firmware or interfere
with camera clients from a scheduler/GPU spinlock. The compact integer
learner remains on CPU; any later VPU backend must be separately tested
with a supported graph, off-path scheduling and measured energy benefit.
