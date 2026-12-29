# NX49 — Mini ALICE built-in learning and persistence
Parent: verified CI NX48 source 417c07ed22e56c3d82bf59f7db62aa6fb62e491a.

## Architecture
- The existing GPU adapter runs the same bounded short-term learner.
- A portable kernel event-driven long-term profile now observes actual
  eligible GPU samples and rebound events. It never creates a timer.
  At least 128 samples and 30 minutes are necessary for the first
  evaluation; subsequent evaluations are at least six monotonic-clock
  hours apart. High rebound fraction (>=3%) can add one to the prior,
  sparse rebounds (<1%) decrease it. Prior is 0..2, only influences
  the short-term score after a fresh observed rebound, never upclocks,
  raises OPP/voltage, enables OC, or lengthens one hold.
- The existing KernelSU kernel-side Android init extension already
  starts the installed KernelSU daemon after data mount and boot.
  This revision appends one disabled/oneshot, noncritical named service,
  started asynchronously after sys.boot_completed. Its static shell
  argument is embedded in the kernel source: no external module or
  user-supplied script, no new SELinux rules or domain.
- Keep disk I/O out of the governor/kernel hot path. The helper only
  restores a validated 5-byte v1 scalar from
  /data/adb/alice-nexus-memory/profile, then checks the actual kernel
  prior after 35 minutes and at most every six hours thereafter.
  Writes only changed values, with private directory/file modes and
  atomic rename; no disk-backed swap, writeback, raw block writes or
  wake alarms. Missing permission, invalid file, symlink, unavailable
  module parameters, or unavailable /data fails closed (RAM-only).
- If the earlier NX48 memory module is still installed and enabled,
  the built-in helper exits to avoid two file writers. Remove/disable
  the old module before testing NX49. The built-in GPU learner itself
  is not dependent on a successful userspace helper.
- No changes to SELinux, DTB, original ramdisk, vendor, GPU OPPs,
  CPU algorithms, camera, BT, ZRAM codec or VPU. No new flash action.

## Runtime verification
From an authorized root shell:
  getprop init.svc.alice_nexus_memory
  for p in /sys/module/*/parameters/nexus_gpu_stats; do cat "$p"; done
  ls -l /data/adb/alice-nexus-memory/profile
  cat /data/adb/alice-nexus-memory/profile
  cat /proc/swaps
  getenforce
Profile may not exist until the first changed prior is saved.
The Android service, persistence and battery/runtime impact are not
device-validated. If service launch is denied under existing SELinux,
do not make SELinux permissive; continue RAM-only or return to NX48.

## Disable and rollback
The root-only nexus_gpu_auto_memory parameter can disable long-term
learning and cause the helper to exit at its next check; stop the
named init service if access is authorized. Set nexus_gpu_prior to 0
if desired. Roll back to verified NX48 boot with the same NX05 vendor.
Remove only the small profile file if resetting memory is desired.
