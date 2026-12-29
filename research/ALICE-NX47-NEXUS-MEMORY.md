# ALICE Nexus Memory Fusion (NX47)

Experimental child of NX46 (fbf899906816b15966c6a301e0e368e3a5004a4a).
Target: dream2lte, Exynos8895, 4.4.302, 4 GB RAM, LZOKD-RLE Fast.
The existing governor name alice_nexus and legacy energy_aware directory
remain stable. Codec bitstream/implementation, ZRAM sizing, RAM-only
configuration, MGLRU, ION, memory policies, native/OC OPP/ASV tables,
thermal and all vendor bytes remain unchanged.

## Why this is a separate governor experiment

NX46 sees CPU load and I/O wakeups, but actual synchronous decompression
is CPU work, not necessarily a block I/O wait. ZRAM occupancy or compression
ratio alone cannot establish CPU starvation or prove a codec/governor
mismatch. In particular, the available device reports are not a controlled
NX46 vs NX47 comparison. This experiment measures the actual active
LZOKD-RLE read path rather than treating a large ZRAM as a boost request.

The existing mm/page_io.c swap_readpage() uses bdev_read_page() before
the bio fallback; zram_rw_page()/__zram_bvec_read() perform the synchronous
decompression. For a full swap-cache page in a user task context, the
compressed-page branch timestamps the successful LZOKD-RLE decode path
(including mapping overhead). Kernel threads, PF_MEMALLOC, interrupt
context, other compressors, writes, raw/zero/same pages and errors do not
supply hints. User-context read-ahead can qualify; this does not identify
a foreground fault. Elapsed time includes interrupts, not measured CPU
time or energy. CPU is pinned by zcomp_stream_get() until the note is
recorded. The producer only changes local per-CPU state with local IRQs
excluded; no allocation, timer, governor/rq lock, or driver invocation.

## Bounded adaptive decision

* Four-ms batch; at least 4 completed decode pages and >=64 us summed
  elapsed time. Each individual sample is capped at 32 us; reject
  durations exceeding the batch. No sparse/single-page trigger.
* At most one 4 ms eligibility lease per CPU per 24 ms. No renewal
  during cooldown. This is a **signal** duty bound, not hardware OPP
  residency, aggregate cluster power, or battery guarantee.
* At normal local scheduler events only, moderately busy user-context
  CPU (nonnegative SchedTune CPU boost, runnable work) can use
  max(WALT fusion, raw utilization + native_capacity/8), with the added
  candidate capped at 75% of native capacity. Nothing is added to already
  larger WALT demand; zero/very low or high raw demand gains nothing.
* Existing I/O signal and memory candidate combine through max, not
  cumulative boosts. EGO remains the single OPP selector; raw baseline
  still exclusively controls the existing auto-OC budget. EGO headroom,
  thermal/QoS limits, supported OPPs and OC rules are not modified.
* A worker revalidates an expired or disabled hint before and after
  driver transition using the existing fresh samples; this recheck
  cannot grant OC. Bypass stale memory-induced down hold only on
  memory expiry/revalidation. Normal NX46 down pacing is unchanged.
  Actual CPU clocks are not hard-timed; no timer wakes an idle CPU.
* No new periodic task, no disk/flash writeback or forced suspend.
  Separate generic integer core and per-platform Exynos8895 profile
  facilitate review/porting, not universal compatibility. Profile must
  have positive divisors, min_pages, work/lease/batch, and interval >=
  lease. Other kernels require a safe CPU-pinned producer and validated
  cpufreq/QoS/energy tables.

## Verification and paired device comparison

Host tests exercise actual EGO request and worker, write/read wiring,
minimum sample count, cumulative time, cap, sparse reads, cooldown,
expiry, zero/large demand, no WALT stacking, no prediction OC, QoS
ceiling, delayed worker and NX46 prior regressions. CI must preserve all
prior codec bitstream, source/config and DTB/ramdisk/vendor checks; boot
must fit original image size. No automatic flash.

Read per policy under /sys/devices/system/cpu/cpufreq/policy*/energy_aware/
memory_stats: decode_samples and hint_grants are approximate cumulative
32-bit per-CPU counters summed over related CPUs, may wrap/reset on
clock rollback. zram_assist_scans counts model evaluations where the
memory candidate raised WALT demand before existing I/O max; it is not
a count of changed OPPs or saved energy. Also inspect fusion_stats,
oc_status, time_in_state, zram mm_stat, PSI, SurfaceFlinger frame misses,
thermalservice and battery charge deltas.

Runtime A/B if the parameter is exposed:
 /sys/module/cpufreq_energy_aware/parameters/zram_aware (Y/N; root)
N disables timing/hints without changing codec (existing cooldown can
expire naturally); Y reenables. Do not disable thermal/SELinux. Verify
the actual parameter path and value on device before comparing.

Compare NX46 or NX47 N, then NX47 Y with identical workload, ambient,
network, brightness, resolution, battery state and unplugged operation.
Repeat app launch/recents with swap-in, camera and Bluetooth regression,
and measure separate screen-off idle without USB. A/B is necessary;
measured timing itself adds small overhead and workload/IRQ differences
can alter the hint. If instability, battery drain or jank worsens,
disable the feature or restore exact NX46 boot with unchanged vendor.
No performance/pin guarantee or assertion that RAM occupancy causes lag.
