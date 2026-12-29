# NX50 — integrated boot/vendor Mini ALICE
Baseline: NX49 source a9e7383d8899f9ff6316900cd57209548e294e3f.
- Keep all NX49 learning logic (event-driven bounded GPU prior), NX46 CPU
  fusion, NX47 ZRAM demand feedback, NX45.1 LZOKD-RLE, and NX05 hardware
  policies. No new frequencies, GPU voltage, VPU commands, thermal changes,
  SELinux rules, camera or Bluetooth modifications.
- Boot embeds the fixed init service launcher; vendor contains the exact
  persistence helper (/vendor/etc/alice_nexus_memory.sh), immutable root
  mode 0644. Before invoking it, the launcher verifies its exact SHA-256
  and ownership/mode, rejects symlinks, and exits if absent or mismatched.
  No external module installation. With an old vendor the kernel learner
  still works in RAM only. New vendor + old NX48 boot remains compatible
  with the old boot's behavior, because the file is not an init .rc.
- The helper restores/writes only the 5-byte bounded prior under /data,
  never creates storage-backed swap or directly writes blocks.
- Rebuild the pinned NX05 EROFS baseline in CI and require an exact
  read-only tree comparison of every existing path, file hash, symlink,
  hardlink relationship, ownership, permission and xattr, including
  SELinux labels. Reject unexpected additions, unsupported on-disk
  features, oversize images, or a mount/verification failure. Inode
  numbers, compression layout and timestamps may differ.
- Verify that the actual device BOOT/VENDOR capacity accommodates output
  before manually flashing. Never auto flash. Device service launch,
  power saving and responsiveness remain unverified.
- VPU offload not implemented: no validated graph/firmware API for this
  scalar learner. No artificial claim of VPU execution. No resolution/FPS
  change is forced; the kernel only observes the real display mode.
- Runtime: getprop init.svc.alice_nexus_memory; read nexus_gpu_stats and
  nexus_gpu_prior; verify getenforce and /proc/swaps. If service is denied
  by SELinux, leave Enforcing; learning stays in RAM. Rollback to NX48
  boot and the original NX05 vendor, both retained in private releases.
