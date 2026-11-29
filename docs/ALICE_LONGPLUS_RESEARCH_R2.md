# ALice S8 Plus — LongPlus binary research R2

Research branch: `agent/s8plus-longplus-research-r2-20261130`.
Parent: R1 `ae6bbb4a9daae6d1baa07f36b3b5e9fcb4a58842`.
The R1 branch and the earlier EGO boot baseline are not modified.
This is a test kernel. Compilation, repack validation and physical boot are
separate checks; no physical boot, performance or battery result is claimed.

## Evidence and identity

The supplied ZIP was actually opened and its Image, embedded configuration,
compressed kallsyms, ARM64 instructions and appended DTB were examined.

| Item | Result |
| --- | --- |
| ZIP SHA-256 | `df777a05869051d242768459a8510347f108e26c4f6716ea4ce13002ab2d30a0` |
| Image SHA-256 | `700b3c548441c6a185bf29c686a69253784e4224f79e1feff93f481ac2701044` |
| File / ARM64 header Image size | 50,397,540 / 50,257,920 bytes |
| Trailing FDT | 139,620 bytes at `0x2fee000`; `samsung,exynos9610` |
| Banner | `4.14.358-LongPlus-a51xx-2026-11-26`, Neutron Clang 19.0.0git |
| IKCONFIG | gzip at `0xf2b4c8`, end marker `0xf34143`; describes Linux 4.14.113 |
| Kallsyms | 103,919 symbols; relative offsets at `0x1239200`, names at `0x129ec00` |
| Validated linked address | `_text = 0xffffff8008080000`; `linux_banner - _text = 0xf20018` |

`df777a05` is the archive checksum prefix. It is **not an identified source
commit**. Web/GitHub repository and commit searches did not identify the exact
LongPlus source revision. A nearby Grass/9611 tree cannot establish provenance
for this Image. No donor binary, DTB, object file or unknown source patch is
linked into the S8 Plus kernel.

The automatic vmlinux-to-elf base guess was wrong. Supplying the validated
base allowed all 107,754 ARM64 relocations to be applied. Both `_text` and the
banner's actual raw bytes were checked before trusting disassembly addresses.
A reconstructed ELF provides names and addresses, not original DWARF, exact
C source, build flags or line information. Function dumps use next-symbol
boundaries and can include alignment padding.

The embedded config is **not authoritative for the final binary**. For
example, it says `CONFIG_PSI=n` and has no KSU, MGLRU or EROFS options, while
their code is present. The analyzer records these contradictions rather than
inferring feature absence from this stale/incomplete configuration.

## Actual technologies and port decisions

| Area | Binary evidence and interpretation | ALice R2 decision |
| --- | --- | --- |
| CPU frequency | `sugov_update_shared` at Image `0x9eee0`; shared-policy maximum utilization, 25% mapping headroom, I/O boost growth/decay and a one-tick stale-peer cutoff | Keep EGO's energy selector and native energy model. Adapt only stale-peer I/O boost expiry |
| PELT response | `runnable_avg_yN_inv` at `0xf28be0`; next coefficient `0xf5257d14` corresponds to a 16-period half-life | Record as donor behavior; keep ALice's WALT selection and history |
| Scheduler | EMS/ontime migration symbols, schedtune/boosted utilization calls, A53/A73 energy data in decoded DTB | Keep Exynos8895 topology, capacity and EGO model; do not import 9611 placement tables |
| QoS / suspend | `sugov_pm_qos_callback` calls `cpufreq_driver_target`; `sugov_pm_notifier` and timer paths are compiled | Preserve native ACME QoS, thermal ceilings and existing suspend path; avoid duplicating driver target callbacks |
| MGLRU | `lru_gen_look_around`, MM list management, generation eviction/refault and sysfs/debugfs symbols; look-around code scans nearby PTEs and records accessed pages | Research evidence only. Keep ALice MGLRU disabled, consistent with R1's unresolved prior display regression |
| PSI | Real `psi_memstall_enter`, trigger creation/poll and pressure-file handlers | Already present in ALice. Preserve existing LMKD/PSI integration |
| ZRAM | `zram_bvec_rw` calls `zcomp_compress`, `zs_malloc` and `zs_map_object`; LZO-RLE and LZ4 crypto paths are compiled | Keep LZ4KD. No LZ4KD symbol is recovered in LongPlus |
| ZRAM writeback | Stale IKCONFIG advertises LRU writeback, but expected backing-device/writeback handlers are not recovered | Do not claim usable writeback from config alone or add storage-backed swap to ALice |
| Root stack | 219 `ksu_*` names, execve dispatch to ksud and sucompat, reboot transport; version-tag string `v3.0.1-legacy` | Keep ALice's existing native 4.4 KSU LSM and manager ABI |
| SUSFS | 76 `susfs_*` names; `susfs_show_version` constructs `v2.3.0` with MOVZ/MOVK, plus compiled VFS/mount hooks | Document evidence. No unreviewed VFS/SELinux backport across the 4.14/4.4 ABI |
| Filesystems | F2FS and EROFS code, including compressed EROFS LZ4 path | Keep ALice's existing implementations and on-disk compatibility |
| Device / power | FDT identifies 9610 family and native A53/A73 idle states; compiled Exynos cpuidle path | Preserve 8895 CAL/ASV, CLKOFF/PWROFF, Mali, display, charging, modem and camera drivers |
| Installer | AnyKernel reads the current boot, changes a ramdisk SELinux property based on volume keys and writes a new kernel; device checking is disabled | Do not run or reuse this A51 flasher. Repack the pinned genuine S8 Plus boot |

Symbol presence proves compiled code exists, not that it is selected, enabled
at runtime, beneficial or free of bugs. No benchmark or power measurement was
possible without the handset.

## Bounded algorithm adaptation

In LongPlus `sugov_update_shared`:

- `0xffffff800811f0e0` / `...f0e8` form `0x3d0900` = 4,000,000 ns.
- `...f12c` loads the peer's last update; `...f130` subtracts it from now.
- `...f134` / `...f138` compare against that tick and branch when older.
- `...f104` / `...f108` clear boost and its pending flag for that peer.
- `...f174` / `...f17c` halve a live boost when no new I/O event is pending.

R1 already expired boost on the local CPU's next update, but its EGO shared
scan retained a quiet sibling's boost for the longer WALT utilization window
(about 22.5 ms by default). R2 adds `eagov_iowait_expire()` to that shared scan.
At exactly one tick the boost is still valid; after one tick it is cleared.
Real CPU utilization continues to use the existing WALT window. Clock rollback
also clears boost. No timer, thread, allocation, OPP, voltage, OC threshold or
idle-state change is added.

The new regression executes the real governor C with a two-CPU policy. It
fails on unmodified R1 at the stale-peer assertion and passes on R2. It also
checks that native utilization survives expiry and that I/O headroom alone
does not activate Auto OC. Existing tests exercise QoS cuts, worker races,
driver failure/retry, energy selection, idle history and OC hysteresis.

## Preservation and build

`research/longplus-df777a05/protected-source.json` pins the complete Git trees
for `arch`, `drivers`, `mm`, `include`, `lib`, `crypto`, plus EGO model headers
and the defconfig. `scripts/check_longplus_scope.py` checks these in CI and
also rejects local changes to those paths. Only the I/O expiry helper and its
call in the governor change runtime code.

The R2 workflow builds `Image`, Samsung `dtb.img`, `vmlinux` and `System.map`
with Arm GCC 14.2. It keeps enforcing SELinux, energy_aware as the sole CPUFreq
governor, LZ4KD, PSI, native KSU LSM and MGLRU disabled. Its boot repack input
is the same genuine EGO boot bundle pinned at Vendor-45- commit
`7c0f966009db44cebc302db87c27c529e4a872df`, reconstructed boot SHA-256
`c09f62145c47926a423114a525ae695e10a127f4e8015f697082abd969729873`.
The repacker preserves ramdisk, second stage, header metadata and Samsung
trailer; it checks the new ARM64 Image and DTBH and enforces the 40 MiB limit.

Build artifacts carry the exact source SHA, config, hashes and repack
provenance. A successful CI run establishes compilation and packaging only.
The image is named `ALice_S8Plus_LongPlus_R2_UNTESTED_boot.img` pending an
actual S8 Plus boot and suspend/display/charger test. Keep the known working
boot for rollback. The included read-only snapshot script can capture before
and after measurements; counters alone cannot establish battery improvement.

## Reproduce the donor analysis

Install a working native C compiler, device-tree-compiler and the pinned
Python packages in `research/longplus-df777a05/requirements.txt`, then run:

```sh
CC=gcc python3 -m pip install -r research/longplus-df777a05/requirements.txt
python3 scripts/analyze_longplus.py /path/to/LongPlus_a51xx_261126_ksunV3_susfs-df777a05.zip \
  --out /path/to/analysis
```

The analyzer checks the exact archive and Image hashes, extracts config,
validates kallsyms, disassembles selected actual functions and decodes the FDT.
Committed evidence is under `research/longplus-df777a05/`, with SHA256SUMS.
It never executes the donor's ARM tools or installation script.

In this session command execution worked; the old ClientError was not
reproduced and its historical cause cannot be established. Concrete local
tool failures were resolved: minilzo's missing default Clang was replaced by
`CC=gcc`; native analysis/build dependencies were unpacked into a writable
tool directory; `TMPDIR` was set to an existing writable directory. This does
not claim that the platform's ClientError service itself was repaired.
