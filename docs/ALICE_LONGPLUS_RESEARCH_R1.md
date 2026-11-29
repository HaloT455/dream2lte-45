# ALice S8+ LongPlus research R1 (experimental, not a donor port)

Baseline: agent/s8plus-ego-responsive-oc-20261127 at
8e40d2e56f7b3d67294d07044babf689962fe13f (successful CI build).
Original branch is not changed. The exact currently running handset boot
has not been compared against this commit.

The supplied LongPlus A51 ZIP could not be read in the local environment.
Public source for df777a05 could not be identified. No LongPlus code or
binary is claimed to have been incorporated.

R1 changes independently developed against ALice:
- Preserve a valid QoS maximum when the minimum query is unavailable,
  and vice versa; test actual governor C with each unavailable endpoint.
- Extend read-only snapshot to include PSI, ZRAM, VM counters, idle
  residency, suspend and block statistics. Compare deltas between
  equally timed runs; counters alone do not demonstrate improvements.
- Preserve EGO, native CAL/ASV, auto-OC timing, thermal policy, existing
  KSU LSM hooks, LZ4KD and LMKD/PSI. No changes to clocks, DTB, GPU,
  display, charging, or vendor. Retain the baseline's disabled MGLRU
  configuration until the earlier display regression is understood.

Donor study remains open: actual KSU version/hook ABI, suspend, memory
reclaim, scheduler and I/O. A51 Exynos9611 binaries/DTBs cannot substitute
for Exynos8895 drivers. Require exact donor commit, license, patch review,
build and device testing before integration.

CI verifies the same pinned genuine EGO boot input as the baseline
workflow, preserves its ramdisk and checks output size and checksums.
No physical boot, battery improvement or donor feature support is claimed.
