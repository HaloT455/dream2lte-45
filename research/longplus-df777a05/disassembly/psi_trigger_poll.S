// psi_trigger_poll VA=0xffffff800812d390 Image offset=0xad390
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff800812d390: a82301b0  adrp x8, #0xffffff800a5a2000
ffffff800812d394: 088d4db9  ldr w8, [x8, #0xd8c]
ffffff800812d398: 1f010071  cmp w8, #0
ffffff800812d39c: 6d000054  b.le #0xffffff800812d3a8
ffffff800812d3a0: e0298052  mov w0, #0x14f
ffffff800812d3a4: c0035fd6  ret
ffffff800812d3a8: 09fcdfc8  ldar x9, [x0]
ffffff800812d3ac: a9ffffb4  cbz x9, #0xffffff800812d3a0
ffffff800812d3b0: ff8300d1  sub sp, sp, #0x20
ffffff800812d3b4: fd7b01a9  stp x29, x30, [sp, #0x10]
ffffff800812d3b8: fd430091  add x29, sp, #0x10
ffffff800812d3bc: 420100b4  cbz x2, #0xffffff800812d3e4
ffffff800812d3c0: 28a10091  add x8, x9, #0x28
ffffff800812d3c4: 080100b4  cbz x8, #0xffffff800812d3e4
ffffff800812d3c8: 4a0040f9  ldr x10, [x2]
ffffff800812d3cc: ca0000b4  cbz x10, #0xffffff800812d3e4
ffffff800812d3d0: e00301aa  mov x0, x1
ffffff800812d3d4: e10308aa  mov x1, x8
ffffff800812d3d8: e90700f9  str x9, [sp, #8]
ffffff800812d3dc: 40013fd6  blr x10
ffffff800812d3e0: e90740f9  ldr x9, [sp, #8]
ffffff800812d3e4: e8031f2a  mov w8, wzr
ffffff800812d3e8: 29010191  add x9, x9, #0x40
ffffff800812d3ec: 2a008052  mov w10, #1
ffffff800812d3f0: 310180f9  prfm pstl1strm, [x9]
ffffff800812d3f4: 2c7d5f88  ldxr w12, [x9]
ffffff800812d3f8: 8b010a4a  eor w11, w12, w10
ffffff800812d3fc: 8b000035  cbnz w11, #0xffffff800812d40c
ffffff800812d400: 28fd0b88  stlxr w11, w8, [x9]
ffffff800812d404: 8bffff35  cbnz w11, #0xffffff800812d3f4
ffffff800812d408: bf3b03d5  dmb ish
ffffff800812d40c: fd7b41a9  ldp x29, x30, [sp, #0x10]
ffffff800812d410: 9f050071  cmp w12, #1
ffffff800812d414: a8288052  mov w8, #0x145
ffffff800812d418: e9288052  mov w9, #0x147
ffffff800812d41c: 2001881a  csel w0, w9, w8, eq
ffffff800812d420: ff830091  add sp, sp, #0x20
ffffff800812d424: c0035fd6  ret
ffffff800812d428: 1f2003d5  nop
ffffff800812d42c: 1f2003d5  nop
