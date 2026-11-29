// do_get_version_tag VA=0xffffff8008cae690 Image offset=0xc2e690
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff8008cae690: ff4301d1  sub sp, sp, #0x50
ffffff8008cae694: c84b00d0  adrp x8, #0xffffff8009628000
ffffff8008cae698: fd7b03a9  stp x29, x30, [sp, #0x30]
ffffff8008cae69c: f32300f9  str x19, [sp, #0x40]
ffffff8008cae6a0: fdc30091  add x29, sp, #0x30
ffffff8008cae6a4: f30300aa  mov x19, x0
ffffff8008cae6a8: c14b0090  adrp x1, #0xffffff8009626000
ffffff8008cae6ac: 21e02391  add x1, x1, #0x8f8
ffffff8008cae6b0: 085144f9  ldr x8, [x8, #0x8a0]
ffffff8008cae6b4: e0230091  add x0, sp, #8
ffffff8008cae6b8: 02048052  mov w2, #0x20
ffffff8008cae6bc: a8831ff8  stur x8, [x29, #-8]
ffffff8008cae6c0: ffff01a9  stp xzr, xzr, [sp, #0x18]
ffffff8008cae6c4: ffff00a9  stp xzr, xzr, [sp, #8]
ffffff8008cae6c8: a66e0b94  bl #0xffffff8008f8a160 // strscpy+0x0
ffffff8008cae6cc: 68de78d3  lsl x8, x19, #8
ffffff8008cae6d0: 094138d5  mrs x9, sp_el0
ffffff8008cae6d4: 6822888a  and x8, x19, x8, asr #8
ffffff8008cae6d8: 2a0540f9  ldr x10, [x9, #8]
ffffff8008cae6dc: eb0308aa  mov x11, x8
ffffff8008cae6e0: 6b8100b1  adds x11, x11, #0x20
ffffff8008cae6e4: ea838a9a  csel x10, xzr, x10, hi
ffffff8008cae6e8: 6b319fda  csinv x11, x11, xzr, lo
ffffff8008cae6ec: 7f010afa  sbcs xzr, x11, x10
ffffff8008cae6f0: eb879f9a  cset x11, ls
ffffff8008cae6f4: 2b0100b4  cbz x11, #0xffffff8008cae718
ffffff8008cae6f8: e1230091  add x1, sp, #8
ffffff8008cae6fc: 02048052  mov w2, #0x20
ffffff8008cae700: 290540f9  ldr x9, [x9, #8]
ffffff8008cae704: 1f0129ea  bics xzr, x8, x9
ffffff8008cae708: 60029f9a  csel x0, x19, xzr, eq
ffffff8008cae70c: 9f2203d5  csdb
ffffff8008cae710: 7c2a0b94  bl #0xffffff8008f79100 // __arch_copy_to_user+0x0
ffffff8008cae714: a00000b4  cbz x0, #0xffffff8008cae728
ffffff8008cae718: 604200b0  adrp x0, #0xffffff80094fb000
ffffff8008cae71c: 00583591  add x0, x0, #0xd56
ffffff8008cae720: 8020d297  bl #0xffffff8008136920 // printk+0x0
ffffff8008cae724: a0018012  mov w0, #-0xe
ffffff8008cae728: c94b00d0  adrp x9, #0xffffff8009628000
ffffff8008cae72c: a8835ff8  ldur x8, [x29, #-8]
ffffff8008cae730: 295144f9  ldr x9, [x9, #0x8a0]
ffffff8008cae734: 3f0108eb  cmp x9, x8
ffffff8008cae738: a1000054  b.ne #0xffffff8008cae74c
ffffff8008cae73c: f32340f9  ldr x19, [sp, #0x40]
ffffff8008cae740: fd7b43a9  ldp x29, x30, [sp, #0x30]
ffffff8008cae744: ff430191  add sp, sp, #0x50
ffffff8008cae748: c0035fd6  ret
ffffff8008cae74c: 651bd097  bl #0xffffff80080b54e0 // __stack_chk_fail+0x0
