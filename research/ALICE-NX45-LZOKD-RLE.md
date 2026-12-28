# ALICE NX45 — LZOKD-RLE v2 (one unified codec)
This experimental GPL codec derives the dictionary hash and adaptive search
strategy from the Huawei LZ4KD implementation in lib/lz4kd, and the
word-at-a-time zero-run detector from Linux LZO-RLE:
https://github.com/torvalds/linux/blob/v6.12/lib/lzo/lzo1x_compress.c
It does not call either legacy compressor or decoder. Both techniques execute
within the same match search and share one token stream, one dictionary and
one decoder. A page may contain both dictionary and explicit zero-run tokens.

Format for a 4 KiB page:
- 0xa2 header for a compressed stream.
- Each 24-bit little-endian tag contains a 12-bit offset, 6-bit match length
  (plus four bytes), and 6-bit literal length. Length 63 uses a bounded
  canonical base-128 extension. Literal extension/data precede match extension.
- Offset 4095 means explicit zeros; offset 0 means a terminal literal-only
  instruction. Normal offsets refer to already decoded data.
- A 4096-byte payload is raw, not another codec. Decoder checks all output,
  input, run-length, offset and exact stream termination bounds.
- One 8 KiB dictionary per crypto stream; no per-page dynamic allocation.
- All-same pages still use the existing ZRAM same-filled fast path.
- Codec is built for little-endian 4-KiB ARM64 only. No disk writeback.

The new stream is not wire-compatible with the former selector or either
legacy format. ZRAM is volatile across reboot. Do not reset active swap or
change the compressor on a live device. Keep LZ4KD in the kernel; revert
to the separate NX45 LZ4KD boot if needed.

Host tests: 24,000 exact page round trips, including 10,892 pages using both
instruction types; 20,000 randomized malformed streams and 4,093 zero-run
length / truncation cases under ASan and UBSan. Host synthetic payload sizes
are not hardware measurements. CPU cycles, ZRAM allocator consumption,
energy, heat, and latency on Exynos8895 still require device A/B testing.

## NX45.1 fast-path refinement (v2 stream preserved)

On the user-tested NX45 v2 compact baseline, change only the codec copy/fill
hot paths and tests/docs. Encoder short literals use exact constant-sized
stores (no additional compressor). Decoder short literal and zero operations
use bounded fixed-width copies or fills; dictionary fast paths require a
verified offset at least as large as the fixed-width copy. A fast store can
extend beyond the current instruction's logical end, but never outside the
validated page, and a subsequent instruction overwrites that suffix before
it is eligible for a backreference. Near the end of a page or input buffer
the original exact copy/fill remains. No NEON/SIMD requirement, no timer,
workqueue, scratch-memory increase, new format, or disk I/O.

Local x86 -O2, 7 equally weighted synthetic classes (random, long/short zeros,
repeated bytes, mixed repeats, long runs, low-entropy random), 512 pages per
class, 60 repeated alternating trials: two decoder runs averaged v2
1.699 / 1.515 us vs fast 1.257 / 1.072 us (26 / 29% lower). Separate encoder
runs: v2 3.695 / 4.164 us vs fast 3.538 / 4.009 us (4% lower). Timing varies
with host load; some input classes regress; not device power or latency data.
ASan/UBSan: 183,782 old/new decoder differential cases, 24,000 bit-identical
encodes against v2, plus original 24,000 round trips/20,000 malformed/4,093
boundary tests. Valid output byte-for-byte equal and errors match in test set.

The device report on v2 had 2,070,769,664 original bytes / 638,529,541
compressed bytes / 674,693,120 allocator bytes, no read/write/invalid I/O
errors; active PSI some avg10=0.18 and full avg10=0.00. USB notify/OTG were
pending on this snapshot, so neither suspend nor battery root cause is
established. Only codec hot path changes are justified by these observations
and host tests. Retest unplugged, control workload, measure swap/PSI deltas,
charge counter and suspend before/after; no assurance that battery improves.
