#!/usr/bin/env python3
"""Fail-closed static wiring checks; actual roundtrip compiled separately."""
from pathlib import Path
root=Path(__file__).resolve().parents[1]
def read(p): return (root/p).read_text()
assert 'select CRYPTO_LZOKD_RLE' in read('drivers/block/zram/Kconfig')
assert 'depends on ZRAM_DEF_COMP_LZ4KD' in read('drivers/block/zram/Kconfig')
assert 'IS_ENABLED(CONFIG_ZRAM_DEF_COMP_LZOKD_RLE) ? "lzokd-rle" :' in read('drivers/block/zram/zram_drv.c')
assert 'IS_ENABLED(CONFIG_ZRAM_DEF_COMP_LZ4KD) ? "lz4kd" : "lz4";' in read('drivers/block/zram/zram_drv.c')
for alg in ['lzokd-rle','lz4kd','lzo']:
    assert '"'+alg+'"' in read('drivers/block/zram/zcomp.c')
assert 'lzokd-rle-y := lzokd_rle.o lzokd_rle_encode.o lzokd_rle_decode.o' in read('crypto/Makefile')
assert 'cra_name = "lzokd-rle"' in read('crypto/lzokd_rle.c')
assert 'EXPORT_SYMBOL' not in read('crypto/lzokd_rle_encode.c')
assert 'EXPORT_SYMBOL' not in read('crypto/lzokd_rle_decode.c')
print('PASS: hybrid default is opt-in at build; legacy codec retained; private LZO symbols')
