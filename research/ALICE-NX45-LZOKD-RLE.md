# NX45 LZOKD-RLE experimental codec
Linux v6.12 GPL LZO-RLE private compressor/decompressor and lzodefs imported from:
- https://github.com/torvalds/linux/blob/v6.12/lib/lzo/lzo1x_compress.c
- https://github.com/torvalds/linux/blob/v6.12/lib/lzo/lzo1x_decompress_safe.c
- https://github.com/torvalds/linux/blob/v6.12/lib/lzo/lzodefs.h

The upstream source remains GPL; copyright retained. Only includes, private
symbols, removal of unused v0 entry point and kernel exports/module declarations
adapted for this 4.4.302 backport. Existing LZO and LZ4KD implementations untouched.
New page format: one backend payload plus one byte suffix (0x4b KD, 0x52 RLE).
Exactly 4096 bytes means raw page. Selector samples 32 16-byte locations; 8
zero runs select LZO-RLE, otherwise LZ4KD. One encoder per page; no double
compression, no persistent storage format, no allocation on hot path. One
shared workspace per stream, maximum 16 KiB (8 KiB more than legacy LZ4KD).
All-zero or other same-filled pages are still handled by the existing ZRAM
path before this codec. A one-byte tag can increase actual allocator class;
some synthetic inputs compress less densely with the RLE route. No assertion
of better compression ratio, latency, or battery on Exynos8895 without A/B.
Keep CONFIG_ZRAM_DEF_COMP_LZOKD_RLE disabled to build the NX45 LZ4KD fallback.
Never reset active swap or change a live ZRAM compressor to test this.
Tests are host-only, not an ARM64 kernel concurrency or hardware certification.
