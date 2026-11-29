// susfs_show_version VA=0xffffff80083162e0 Image offset=0x2962e0
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff80083162e0: ff0301d1  sub sp, sp, #0x40
ffffff80083162e4: 889800d0  adrp x8, #0xffffff8009628000
ffffff80083162e8: fd7b02a9  stp x29, x30, [sp, #0x20]
ffffff80083162ec: fd830091  add x29, sp, #0x20
ffffff80083162f0: f44f03a9  stp x20, x19, [sp, #0x30]
ffffff80083162f4: f30300aa  mov x19, x0
ffffff80083162f8: 144138d5  mrs x20, sp_el0
ffffff80083162fc: 085144f9  ldr x8, [x8, #0x8a0]
ffffff8008316300: a8831ff8  stur x8, [x29, #-8]
ffffff8008316304: 080040f9  ldr x8, [x0]
ffffff8008316308: ff1300b9  str wzr, [sp, #0x10]
ffffff800831630c: ff7f00a9  stp xzr, xzr, [sp]
ffffff8008316310: 8a0640f9  ldr x10, [x20, #8]
ffffff8008316314: 09dd78d3  lsl x9, x8, #8
ffffff8008316318: 0921898a  and x9, x8, x9, asr #8
ffffff800831631c: eb0309aa  mov x11, x9
ffffff8008316320: 6b5100b1  adds x11, x11, #0x14
ffffff8008316324: ea838a9a  csel x10, xzr, x10, hi
ffffff8008316328: 6b319fda  csinv x11, x11, xzr, lo
ffffff800831632c: 7f010afa  sbcs xzr, x11, x10
ffffff8008316330: eb879f9a  cset x11, ls
ffffff8008316334: 4b0700b4  cbz x11, #0xffffff800831641c
ffffff8008316338: e0030091  mov x0, sp
ffffff800831633c: 82028052  mov w2, #0x14
ffffff8008316340: 8a0640f9  ldr x10, [x20, #8]
ffffff8008316344: 3f012aea  bics xzr, x9, x10
ffffff8008316348: 01019f9a  csel x1, x8, xzr, eq
ffffff800831634c: 9f2203d5  csdb
ffffff8008316350: cc893194  bl #0xffffff8008f78a80 // __arch_copy_from_user+0x0
ffffff8008316354: 600700b5  cbnz x0, #0xffffff8008316440
ffffff8008316358: c84e86d2  mov x8, #0x3276
ffffff800831635c: ea031f2a  mov w10, wzr
ffffff8008316360: c865a6f2  movk x8, #0x332e, lsl #16
ffffff8008316364: ff7300f8  stur xzr, [sp, #7]
ffffff8008316368: c805c6f2  movk x8, #0x302e, lsl #32
ffffff800831636c: e80300f9  str x8, [sp]
ffffff8008316370: 680240f9  ldr x8, [x19]
ffffff8008316374: ea1300b9  str w10, [sp, #0x10]
ffffff8008316378: 8a0640f9  ldr x10, [x20, #8]
ffffff800831637c: 09dd78d3  lsl x9, x8, #8
ffffff8008316380: 0921898a  and x9, x8, x9, asr #8
ffffff8008316384: eb0309aa  mov x11, x9
ffffff8008316388: 6b5100b1  adds x11, x11, #0x14
ffffff800831638c: ea838a9a  csel x10, xzr, x10, hi
ffffff8008316390: 6b319fda  csinv x11, x11, xzr, lo
ffffff8008316394: 7f010afa  sbcs xzr, x11, x10
ffffff8008316398: eb879f9a  cset x11, ls
ffffff800831639c: 2b0100b4  cbz x11, #0xffffff80083163c0
ffffff80083163a0: e1030091  mov x1, sp
ffffff80083163a4: 82028052  mov w2, #0x14
ffffff80083163a8: 8a0640f9  ldr x10, [x20, #8]
ffffff80083163ac: 3f012aea  bics xzr, x9, x10
ffffff80083163b0: 00019f9a  csel x0, x8, xzr, eq
ffffff80083163b4: 9f2203d5  csdb
ffffff80083163b8: 528b3194  bl #0xffffff8008f79100 // __arch_copy_to_user+0x0
ffffff80083163bc: 600000b4  cbz x0, #0xffffff80083163c8
ffffff80083163c0: a8018012  mov w8, #-0xe
ffffff80083163c4: e81300b9  str w8, [sp, #0x10]
ffffff80083163c8: c8040190  adrp x8, #0xffffff800a3ae000
ffffff80083163cc: 08856239  ldrb w8, [x8, #0x8a1]
ffffff80083163d0: 48010034  cbz w8, #0xffffff80083163f8
ffffff80083163d4: 884644f9  ldr x8, [x20, #0x888]
ffffff80083163d8: e0960090  adrp x0, #0xffffff80095f2000
ffffff80083163dc: 00e43691  add x0, x0, #0xdb9
ffffff80083163e0: 82da46b9  ldr w2, [x20, #0x6d8]
ffffff80083163e4: e41340b9  ldr w4, [sp, #0x10]
ffffff80083163e8: 23980090  adrp x3, #0xffffff800961a000
ffffff80083163ec: 638c3891  add x3, x3, #0xe23
ffffff80083163f0: 010540b9  ldr w1, [x8, #4]
ffffff80083163f4: 4b81f897  bl #0xffffff8008136920 // printk+0x0
ffffff80083163f8: 899800d0  adrp x9, #0xffffff8009628000
ffffff80083163fc: a8835ff8  ldur x8, [x29, #-8]
ffffff8008316400: 295144f9  ldr x9, [x9, #0x8a0]
ffffff8008316404: 3f0108eb  cmp x9, x8
ffffff8008316408: a1010054  b.ne #0xffffff800831643c
ffffff800831640c: f44f43a9  ldp x20, x19, [sp, #0x30]
ffffff8008316410: fd7b42a9  ldp x29, x30, [sp, #0x20]
ffffff8008316414: ff030191  add sp, sp, #0x40
ffffff8008316418: c0035fd6  ret
ffffff800831641c: 82028052  mov w2, #0x14
ffffff8008316420: e8030091  mov x8, sp
ffffff8008316424: e1031f2a  mov w1, wzr
ffffff8008316428: 080102cb  sub x8, x8, x2
ffffff800831642c: 00510091  add x0, x8, #0x14
ffffff8008316430: 948d3194  bl #0xffffff8008f79a80 // __memset+0x0
ffffff8008316434: aa018012  mov w10, #-0xe
ffffff8008316438: ceffff17  b #0xffffff8008316370 // susfs_show_version+0x90
ffffff800831643c: 297cf697  bl #0xffffff80080b54e0 // __stack_chk_fail+0x0
ffffff8008316440: e20300aa  mov x2, x0
ffffff8008316444: f7ffff17  b #0xffffff8008316420 // susfs_show_version+0x140
ffffff8008316448: 1f2003d5  nop
ffffff800831644c: 1f2003d5  nop
