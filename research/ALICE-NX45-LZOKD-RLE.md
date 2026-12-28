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
