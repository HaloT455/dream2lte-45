// zs_page_migrate VA=0xffffff80082bb220 Image offset=0x23b220
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff80082bb220: ff4302d1  sub sp, sp, #0x90
ffffff80082bb224: 689b00b0  adrp x8, #0xffffff8009628000
ffffff80082bb228: fd7b03a9  stp x29, x30, [sp, #0x30]
ffffff80082bb22c: fdc30091  add x29, sp, #0x30
ffffff80082bb230: 7f0c0071  cmp w3, #3
ffffff80082bb234: fc6f04a9  stp x28, x27, [sp, #0x40]
ffffff80082bb238: 085144f9  ldr x8, [x8, #0x8a0]
ffffff80082bb23c: fa6705a9  stp x26, x25, [sp, #0x50]
ffffff80082bb240: f85f06a9  stp x24, x23, [sp, #0x60]
ffffff80082bb244: f65707a9  stp x22, x21, [sp, #0x70]
ffffff80082bb248: f44f08a9  stp x20, x19, [sp, #0x80]
ffffff80082bb24c: a8831ff8  stur x8, [x29, #-8]
ffffff80082bb250: 61000054  b.ne #0xffffff80082bb25c
ffffff80082bb254: b6028012  mov w22, #-0x16
ffffff80082bb258: 82010014  b #0xffffff80082bb860 // zs_page_migrate+0x640
ffffff80082bb25c: 571440f9  ldr x23, [x2, #0x28]
ffffff80082bb260: f30302aa  mov x19, x2
ffffff80082bb264: e80240b9  ldr w8, [x23]
ffffff80082bb268: 081d1212  and w8, w8, #0x3fc000
ffffff80082bb26c: 1f814571  cmp w8, #0x160, lsl #12
ffffff80082bb270: a1320054  b.ne #0xffffff80082bb8c4
ffffff80082bb274: 184138d5  mrs x24, sp_el0
ffffff80082bb278: 081b40b9  ldr w8, [x24, #0x18]
ffffff80082bb27c: e9a20091  add x9, x23, #0x28
ffffff80082bb280: 0a00b052  mov w10, #-0x80000000
ffffff80082bb284: 08050011  add w8, w8, #1
ffffff80082bb288: 081b00b9  str w8, [x24, #0x18]
ffffff80082bb28c: bf2003d5  sevl
ffffff80082bb290: 5f2003d5  wfe
ffffff80082bb294: 28fd5f88  ldaxr w8, [x9]
ffffff80082bb298: c8ffff35  cbnz w8, #0xffffff80082bb290
ffffff80082bb29c: 2a7d0888  stxr w8, w10, [x9]
ffffff80082bb2a0: a8ffff35  cbnz w8, #0xffffff80082bb294
ffffff80082bb2a4: 1f2003d5  nop
ffffff80082bb2a8: e80240b9  ldr w8, [x23]
ffffff80082bb2ac: 091d1212  and w9, w8, #0x3fc000
ffffff80082bb2b0: 3f814571  cmp w9, #0x160, lsl #12
ffffff80082bb2b4: 01310054  b.ne #0xffffff80082bb8d4
ffffff80082bb2b8: 094c40f9  ldr x9, [x0, #0x98]
ffffff80082bb2bc: 082942d3  ubfx x8, x8, #2, #9
ffffff80082bb2c0: 763240b9  ldr w22, [x19, #0x30]
ffffff80082bb2c4: f40301aa  mov x20, x1
ffffff80082bb2c8: 280d088b  add x8, x9, x8, lsl #3
ffffff80082bb2cc: e90300f9  str x9, [sp]
ffffff80082bb2d0: 190540f9  ldr x25, [x8, #8]
ffffff80082bb2d4: 081b40b9  ldr w8, [x24, #0x18]
ffffff80082bb2d8: 08050011  add w8, w8, #1
ffffff80082bb2dc: 081b00b9  str w8, [x24, #0x18]
ffffff80082bb2e0: 310380f9  prfm pstl1strm, [x25]
ffffff80082bb2e4: 28ff5f88  ldaxr w8, [x25]
ffffff80082bb2e8: 09414011  add w9, w8, #0x10, lsl #12
ffffff80082bb2ec: 297f0a88  stxr w10, w9, [x25]
ffffff80082bb2f0: aaffff35  cbnz w10, #0xffffff80082bb2e4
ffffff80082bb2f4: 0941c84a  eor w9, w8, w8, ror #16
ffffff80082bb2f8: c9000034  cbz w9, #0xffffff80082bb310
ffffff80082bb2fc: bf2003d5  sevl
ffffff80082bb300: 5f2003d5  wfe
ffffff80082bb304: 2aff5f48  ldaxrh w10, [x25]
ffffff80082bb308: 4941484a  eor w9, w10, w8, lsr #16
ffffff80082bb30c: a9ffff35  cbnz w9, #0xffffff80082bb300
ffffff80082bb310: e80640b9  ldr w8, [x23, #4]
ffffff80082bb314: 09008252  mov w9, #0x1000
ffffff80082bb318: 1f010071  cmp w8, #0
ffffff80082bb31c: 2801961a  csel w8, w9, w22, eq
ffffff80082bb320: 69e67ad3  lsl x9, x19, #6
ffffff80082bb324: 35655ab2  orr x21, x9, #0xffffffc000000000
ffffff80082bb328: 1a7d4093  sxtw x26, w8
ffffff80082bb32c: 1ffd3f71  cmp w8, #0xfff
ffffff80082bb330: 48030054  b.hi #0xffffff80082bb398
ffffff80082bb334: 7c820091  add x28, x19, #0x20
ffffff80082bb338: fb031aaa  mov x27, x26
ffffff80082bb33c: 06000014  b #0xffffff80082bb354 // zs_page_migrate+0x134
ffffff80082bb340: 284b40b9  ldr w8, [x25, #0x48]
ffffff80082bb344: 1601160b  add w22, w8, w22
ffffff80082bb348: db7e4093  sxtw x27, w22
ffffff80082bb34c: df064071  cmp w22, #1, lsl #12
ffffff80082bb350: 62020054  b.hs #0xffffff80082bb39c
ffffff80082bb354: 680240f9  ldr x8, [x19]
ffffff80082bb358: 88015037  tbnz w8, #0xa, #0xffffff80082bb388
ffffff80082bb35c: a8021b8b  add x8, x21, x27
ffffff80082bb360: 080140f9  ldr x8, [x8]
ffffff80082bb364: e8fe0736  tbz w8, #0, #0xffffff80082bb340
ffffff80082bb368: 091b40b9  ldr w9, [x24, #0x18]
ffffff80082bb36c: 01f97f92  and x1, x8, #0xfffffffffffffffe
ffffff80082bb370: e0031f2a  mov w0, wzr
ffffff80082bb374: 29050011  add w9, w9, #1
ffffff80082bb378: 091b00b9  str w9, [x24, #0x18]
ffffff80082bb37c: 6cf53294  bl #0xffffff8008f7892c // test_and_set_bit+0x0
ffffff80082bb380: 00feff34  cbz w0, #0xffffff80082bb340
ffffff80082bb384: 48010014  b #0xffffff80082bb8a4 // zs_page_migrate+0x684
ffffff80082bb388: e8031caa  mov x8, x28
ffffff80082bb38c: 080140f9  ldr x8, [x8]
ffffff80082bb390: c8fe0737  tbnz w8, #0, #0xffffff80082bb368
ffffff80082bb394: ebffff17  b #0xffffff80082bb340 // zs_page_migrate+0x120
ffffff80082bb398: fb031aaa  mov x27, x26
ffffff80082bb39c: 88e67ad3  lsl x8, x20, #6
ffffff80082bb3a0: 00655ab2  orr x0, x8, #0xffffffc000000000
ffffff80082bb3a4: e10315aa  mov x1, x21
ffffff80082bb3a8: 19f73294  bl #0xffffff8008f7900c // copy_page+0x0
ffffff80082bb3ac: a8021a8b  add x8, x21, x26
ffffff80082bb3b0: a9021b8b  add x9, x21, x27
ffffff80082bb3b4: 1f0109eb  cmp x8, x9
ffffff80082bb3b8: c2030054  b.hs #0xffffff80082bb430
ffffff80082bb3bc: 6a820091  add x10, x19, #0x20
ffffff80082bb3c0: 6b9b00b0  adrp x11, #0xffffff8009628000
ffffff80082bb3c4: 0c08e2d2  mov x12, #0x1040000000000000
ffffff80082bb3c8: 06000014  b #0xffffff80082bb3e0 // zs_page_migrate+0x1c0
ffffff80082bb3cc: 1f2003d5  nop
ffffff80082bb3d0: 2d4b80b9  ldrsw x13, [x25, #0x48]
ffffff80082bb3d4: 08010d8b  add x8, x8, x13
ffffff80082bb3d8: 1f0109eb  cmp x8, x9
ffffff80082bb3dc: a2020054  b.hs #0xffffff80082bb430
ffffff80082bb3e0: 6e0240f9  ldr x14, [x19]
ffffff80082bb3e4: ed0308aa  mov x13, x8
ffffff80082bb3e8: ce015037  tbnz w14, #0xa, #0xffffff80082bb420
ffffff80082bb3ec: ad0140f9  ldr x13, [x13]
ffffff80082bb3f0: 0dff0736  tbz w13, #0, #0xffffff80082bb3d0
ffffff80082bb3f4: adf97f92  and x13, x13, #0xfffffffffffffffe
ffffff80082bb3f8: ae0140f9  ldr x14, [x13]
ffffff80082bb3fc: 6e060036  tbz w14, #0, #0xffffff80082bb4c8
ffffff80082bb400: 6fad44f9  ldr x15, [x11, #0x958]
ffffff80082bb404: ce6d4092  and x14, x14, #0xfffffff
ffffff80082bb408: ef334fcb  neg x15, x15, lsr #12
ffffff80082bb40c: 8f1a0fcb  sub x15, x20, x15, lsl #6
ffffff80082bb410: 8f590f8b  add x15, x12, x15, lsl #22
ffffff80082bb414: ce010faa  orr x14, x14, x15
ffffff80082bb418: ae0100f9  str x14, [x13]
ffffff80082bb41c: edffff17  b #0xffffff80082bb3d0 // zs_page_migrate+0x1b0
ffffff80082bb420: ed030aaa  mov x13, x10
ffffff80082bb424: ad0140f9  ldr x13, [x13]
ffffff80082bb428: 6dfe0737  tbnz w13, #0, #0xffffff80082bb3f4
ffffff80082bb42c: e9ffff17  b #0xffffff80082bb3d0 // zs_page_migrate+0x1b0
ffffff80082bb430: e90a40f9  ldr x9, [x23, #0x10]
ffffff80082bb434: e8031f2a  mov w8, wzr
ffffff80082bb438: ea230091  add x10, sp, #8
ffffff80082bb43c: ffff01a9  stp xzr, xzr, [sp, #0x18]
ffffff80082bb440: ffff00a9  stp xzr, xzr, [sp, #8]
ffffff80082bb444: 3f0113eb  cmp x9, x19
ffffff80082bb448: 8b02899a  csel x11, x20, x9, eq
ffffff80082bb44c: 4bd928f8  str x11, [x10, w8, sxtw #3]
ffffff80082bb450: 2b0140f9  ldr x11, [x9]
ffffff80082bb454: 8b005037  tbnz w11, #0xa, #0xffffff80082bb464
ffffff80082bb458: 291140f9  ldr x9, [x9, #0x20]
ffffff80082bb45c: 08050011  add w8, w8, #1
ffffff80082bb460: 29ffffb5  cbnz x9, #0xffffff80082bb444
ffffff80082bb464: 3c5340b9  ldr w28, [x25, #0x50]
ffffff80082bb468: 9f070071  cmp w28, #1
ffffff80082bb46c: 6b080054  b.lt #0xffffff80082bb578
ffffff80082bb470: f60740f9  ldr x22, [sp, #8]
ffffff80082bb474: a0018052  mov w0, #0xd
ffffff80082bb478: e10316aa  mov x1, x22
ffffff80082bb47c: df5e02a9  stp xzr, x23, [x22, #0x20]
ffffff80082bb480: f60a00f9  str x22, [x23, #0x10]
ffffff80082bb484: 03f53294  bl #0xffffff8008f78890 // set_bit+0x0
ffffff80082bb488: 284f40b9  ldr w8, [x25, #0x4c]
ffffff80082bb48c: 1f050071  cmp w8, #1
ffffff80082bb490: 81000054  b.ne #0xffffff80082bb4a0
ffffff80082bb494: 285340b9  ldr w8, [x25, #0x50]
ffffff80082bb498: 1f050071  cmp w8, #1
ffffff80082bb49c: a0230054  b.eq #0xffffff80082bb910
ffffff80082bb4a0: 9f070071  cmp w28, #1
ffffff80082bb4a4: a0060054  b.eq #0xffffff80082bb578
ffffff80082bb4a8: 8a0700d1  sub x10, x28, #1
ffffff80082bb4ac: 890b00d1  sub x9, x28, #2
ffffff80082bb4b0: 48054092  and x8, x10, #3
ffffff80082bb4b4: 3f0d00f1  cmp x9, #3
ffffff80082bb4b8: e2000054  b.hs #0xffffff80082bb4d4
ffffff80082bb4bc: 29008052  mov w9, #1
ffffff80082bb4c0: a80300b5  cbnz x8, #0xffffff80082bb534
ffffff80082bb4c4: 2d000014  b #0xffffff80082bb578 // zs_page_migrate+0x358
ffffff80082bb4c8: 000021d4  brk #0x800
ffffff80082bb4cc: 1f2003d5  nop
ffffff80082bb4d0: 00000014  b #0xffffff80082bb4d0 // zs_page_migrate+0x2b0
ffffff80082bb4d4: eb230091  add x11, sp, #8
ffffff80082bb4d8: 4cf57e92  and x12, x10, #0xfffffffffffffffc
ffffff80082bb4dc: e9031faa  mov x9, xzr
ffffff80082bb4e0: 6a410091  add x10, x11, #0x10
ffffff80082bb4e4: eb030ccb  neg x11, x12
ffffff80082bb4e8: 1f2003d5  nop
ffffff80082bb4ec: 1f2003d5  nop
ffffff80082bb4f0: 4cb57fa9  ldp x12, x13, [x10, #-8]
ffffff80082bb4f4: 291100d1  sub x9, x9, #4
ffffff80082bb4f8: 7f0109eb  cmp x11, x9
ffffff80082bb4fc: 9f5d02a9  stp xzr, x23, [x12, #0x20]
ffffff80082bb500: cc1200f9  str x12, [x22, #0x20]
ffffff80082bb504: 4ed940a9  ldp x14, x22, [x10, #8]
ffffff80082bb508: 4a810091  add x10, x10, #0x20
ffffff80082bb50c: bf5d02a9  stp xzr, x23, [x13, #0x20]
ffffff80082bb510: 8d1100f9  str x13, [x12, #0x20]
ffffff80082bb514: df5d02a9  stp xzr, x23, [x14, #0x20]
ffffff80082bb518: ae1100f9  str x14, [x13, #0x20]
ffffff80082bb51c: df5e02a9  stp xzr, x23, [x22, #0x20]
ffffff80082bb520: d61100f9  str x22, [x14, #0x20]
ffffff80082bb524: 61feff54  b.ne #0xffffff80082bb4f0
ffffff80082bb528: 2a008052  mov w10, #1
ffffff80082bb52c: 490109cb  sub x9, x10, x9
ffffff80082bb530: 480200b4  cbz x8, #0xffffff80082bb578
ffffff80082bb534: eb230091  add x11, sp, #8
ffffff80082bb538: 1f0500f1  cmp x8, #1
ffffff80082bb53c: 6a7969f8  ldr x10, [x11, x9, lsl #3]
ffffff80082bb540: 5f5d02a9  stp xzr, x23, [x10, #0x20]
ffffff80082bb544: ca1200f9  str x10, [x22, #0x20]
ffffff80082bb548: 80010054  b.eq #0xffffff80082bb578
ffffff80082bb54c: 6b0d098b  add x11, x11, x9, lsl #3
ffffff80082bb550: 1f0900f1  cmp x8, #2
ffffff80082bb554: 6b0540f9  ldr x11, [x11, #8]
ffffff80082bb558: 7f5d02a9  stp xzr, x23, [x11, #0x20]
ffffff80082bb55c: 4b1100f9  str x11, [x10, #0x20]
ffffff80082bb560: c0000054  b.eq #0xffffff80082bb578
ffffff80082bb564: e8230091  add x8, sp, #8
ffffff80082bb568: 080d098b  add x8, x8, x9, lsl #3
ffffff80082bb56c: 080940f9  ldr x8, [x8, #0x10]
ffffff80082bb570: 1f5d02a9  stp xzr, x23, [x8, #0x20]
ffffff80082bb574: 681100f9  str x8, [x11, #0x20]
ffffff80082bb578: 683240b9  ldr w8, [x19, #0x30]
ffffff80082bb57c: 883200b9  str w8, [x20, #0x30]
ffffff80082bb580: 680240f9  ldr x8, [x19]
ffffff80082bb584: 081b5037  tbnz w8, #0xa, #0xffffff80082bb8e4
ffffff80082bb588: e00313aa  mov x0, x19
ffffff80082bb58c: d1b4fe97  bl #0xffffff80082688d0 // page_mapping+0x0
ffffff80082bb590: e10300aa  mov x1, x0
ffffff80082bb594: e00314aa  mov x0, x20
ffffff80082bb598: 6ef0fe97  bl #0xffffff8008277750 // __SetPageMovable+0x0
ffffff80082bb59c: 890640f9  ldr x9, [x20, #8]
ffffff80082bb5a0: e80314aa  mov x8, x20
ffffff80082bb5a4: 691a0037  tbnz w9, #0, #0xffffff80082bb8f0
ffffff80082bb5a8: 08d10091  add x8, x8, #0x34
ffffff80082bb5ac: 110180f9  prfm pstl1strm, [x8]
ffffff80082bb5b0: 097d5f88  ldxr w9, [x8]
ffffff80082bb5b4: 29050011  add w9, w9, #1
ffffff80082bb5b8: 097d0a88  stxr w10, w9, [x8]
ffffff80082bb5bc: aaffff35  cbnz w10, #0xffffff80082bb5b0
ffffff80082bb5c0: e80240b9  ldr w8, [x23]
ffffff80082bb5c4: 09008752  mov w9, #0x3800
ffffff80082bb5c8: 0901090b  add w9, w8, w9
ffffff80082bb5cc: 08711212  and w8, w8, #0xffffc7ff
ffffff80082bb5d0: 29091572  ands w9, w9, #0x3800
ffffff80082bb5d4: 2801082a  orr w8, w9, w8
ffffff80082bb5d8: e80200b9  str w8, [x23]
ffffff80082bb5dc: 01090054  b.ne #0xffffff80082bb6fc
ffffff80082bb5e0: e80640b9  ldr w8, [x23, #4]
ffffff80082bb5e4: a8010034  cbz w8, #0xffffff80082bb618
ffffff80082bb5e8: 294f40b9  ldr w9, [x25, #0x4c]
ffffff80082bb5ec: 1f01096b  cmp w8, w9
ffffff80082bb5f0: 61000054  b.ne #0xffffff80082bb5fc
ffffff80082bb5f4: 68008052  mov w8, #3
ffffff80082bb5f8: 08000014  b #0xffffff80082bb618 // zs_page_migrate+0x3f8
ffffff80082bb5fc: 2905090b  add w9, w9, w9, lsl #1
ffffff80082bb600: 2a0d0011  add w10, w9, #3
ffffff80082bb604: 3f010071  cmp w9, #0
ffffff80082bb608: 49b1891a  csel w9, w10, w9, lt
ffffff80082bb60c: 1f09896b  cmp w8, w9, asr #2
ffffff80082bb610: 28008052  mov w8, #1
ffffff80082bb614: 08d5881a  cinc w8, w8, gt
ffffff80082bb618: 294f288b  add x9, x25, w8, uxtw #3
ffffff80082bb61c: 2a2d40f9  ldr x10, [x9, #0x58]
ffffff80082bb620: 4b050091  add x11, x10, #1
ffffff80082bb624: 2a53288b  add x10, x25, w8, uxtw #4
ffffff80082bb628: 2b2d00f9  str x11, [x9, #0x58]
ffffff80082bb62c: 498d40f8  ldr x9, [x10, #8]!
ffffff80082bb630: 3f010aeb  cmp x9, x10
ffffff80082bb634: a0010054  b.eq #0xffffff80082bb668
ffffff80082bb638: 2b6100d1  sub x11, x9, #0x18
ffffff80082bb63c: 6b0100b4  cbz x11, #0xffffff80082bb668
ffffff80082bb640: eb0640b9  ldr w11, [x23, #4]
ffffff80082bb644: 2cc15eb8  ldur w12, [x9, #-0x14]
ffffff80082bb648: 7f010c6b  cmp w11, w12
ffffff80082bb64c: ea000054  b.ge #0xffffff80082bb668
ffffff80082bb650: 2a0140f9  ldr x10, [x9]
ffffff80082bb654: eb620091  add x11, x23, #0x18
ffffff80082bb658: 4b0500f9  str x11, [x10, #8]
ffffff80082bb65c: eaa601a9  stp x10, x9, [x23, #0x18]
ffffff80082bb660: 2b0100f9  str x11, [x9]
ffffff80082bb664: 05000014  b #0xffffff80082bb678 // zs_page_migrate+0x458
ffffff80082bb668: eb620091  add x11, x23, #0x18
ffffff80082bb66c: 2b0500f9  str x11, [x9, #8]
ffffff80082bb670: e9aa01a9  stp x9, x10, [x23, #0x18]
ffffff80082bb674: 4b0100f9  str x11, [x10]
ffffff80082bb678: e90240b9  ldr w9, [x23]
ffffff80082bb67c: 2a5740b9  ldr w10, [x25, #0x54]
ffffff80082bb680: 29511512  and w9, w9, #0xfffff800
ffffff80082bb684: 49211e33  bfi w9, w10, #2, #9
ffffff80082bb688: 2901082a  orr w9, w9, w8
ffffff80082bb68c: e90200b9  str w9, [x23]
ffffff80082bb690: e8000035  cbnz w8, #0xffffff80082bb6ac
ffffff80082bb694: 880701d0  adrp x8, #0xffffff800a3ad000
ffffff80082bb698: 00018052  mov w0, #8
ffffff80082bb69c: 01b547f9  ldr x1, [x8, #0xf68]
ffffff80082bb6a0: e80340f9  ldr x8, [sp]
ffffff80082bb6a4: 02c12191  add x2, x8, #0x870
ffffff80082bb6a8: 0a75f897  bl #0xffffff80080d8ad0 // queue_work_on+0x0
ffffff80082bb6ac: ec0340f9  ldr x12, [sp]
ffffff80082bb6b0: 29008052  mov w9, #1
ffffff80082bb6b4: 88a12291  add x8, x12, #0x8a8
ffffff80082bb6b8: 110180f9  prfm pstl1strm, [x8]
ffffff80082bb6bc: 0a7d5fc8  ldxr x10, [x8]
ffffff80082bb6c0: 4a0109cb  sub x10, x10, x9
ffffff80082bb6c4: 0a7d0bc8  stxr w11, x10, [x8]
ffffff80082bb6c8: abffff35  cbnz w11, #0xffffff80082bb6bc
ffffff80082bb6cc: bf3b03d5  dmb ish
ffffff80082bb6d0: 885544f9  ldr x8, [x12, #0x8a8]
ffffff80082bb6d4: 480100b5  cbnz x8, #0xffffff80082bb6fc
ffffff80082bb6d8: e80340f9  ldr x8, [sp]
ffffff80082bb6dc: 08c16239  ldrb w8, [x8, #0x8b0]
ffffff80082bb6e0: e8000034  cbz w8, #0xffffff80082bb6fc
ffffff80082bb6e4: e80340f9  ldr x8, [sp]
ffffff80082bb6e8: 61008052  mov w1, #3
ffffff80082bb6ec: e2031f2a  mov w2, wzr
ffffff80082bb6f0: e3031faa  mov x3, xzr
ffffff80082bb6f4: 00412291  add x0, x8, #0x890
ffffff80082bb6f8: 7e6bf997  bl #0xffffff80081164f0 // __wake_up+0x0
ffffff80082bb6fc: 880240f9  ldr x8, [x20]
ffffff80082bb700: 690240f9  ldr x9, [x19]
ffffff80082bb704: 280108ca  eor x8, x9, x8
ffffff80082bb708: e800f8b6  tbz x8, #0x3f, #0xffffff80082bb724
ffffff80082bb70c: e00313aa  mov x0, x19
ffffff80082bb710: 61018052  mov w1, #0xb
ffffff80082bb714: 23bafe97  bl #0xffffff8008269fa0 // dec_zone_page_state+0x0
ffffff80082bb718: e00314aa  mov x0, x20
ffffff80082bb71c: 61018052  mov w1, #0xb
ffffff80082bb720: b4b9fe97  bl #0xffffff8008269df0 // inc_zone_page_state+0x0
ffffff80082bb724: e00313aa  mov x0, x19
ffffff80082bb728: 0ef0fe97  bl #0xffffff8008277760 // __ClearPageMovable+0x0
ffffff80082bb72c: a0018052  mov w0, #0xd
ffffff80082bb730: e10313aa  mov x1, x19
ffffff80082bb734: 4cf43294  bl #0xffffff8008f78864 // clear_bit+0x0
ffffff80082bb738: 08008012  mov w8, #-1
ffffff80082bb73c: 40018052  mov w0, #0xa
ffffff80082bb740: e10313aa  mov x1, x19
ffffff80082bb744: 7f1600f9  str xzr, [x19, #0x28]
ffffff80082bb748: 683200b9  str w8, [x19, #0x30]
ffffff80082bb74c: 46f43294  bl #0xffffff8008f78864 // clear_bit+0x0
ffffff80082bb750: 7f1200f9  str xzr, [x19, #0x20]
ffffff80082bb754: 680640f9  ldr x8, [x19, #8]
ffffff80082bb758: 080d0037  tbnz w8, #0, #0xffffff80082bb8f8
ffffff80082bb75c: 68d20091  add x8, x19, #0x34
ffffff80082bb760: 29008052  mov w9, #1
ffffff80082bb764: 110180f9  prfm pstl1strm, [x8]
ffffff80082bb768: 0a7d5f88  ldxr w10, [x8]
ffffff80082bb76c: 4a01094b  sub w10, w10, w9
ffffff80082bb770: 0afd0b88  stlxr w11, w10, [x8]
ffffff80082bb774: abffff35  cbnz w11, #0xffffff80082bb768
ffffff80082bb778: bf3b03d5  dmb ish
ffffff80082bb77c: 6a000035  cbnz w10, #0xffffff80082bb788
ffffff80082bb780: e00313aa  mov x0, x19
ffffff80082bb784: 2f3dfe97  bl #0xffffff800824ac40 // __put_page+0x0
ffffff80082bb788: f6031f2a  mov w22, wzr
ffffff80082bb78c: f30314aa  mov x19, x20
ffffff80082bb790: b4021a8b  add x20, x21, x26
ffffff80082bb794: b5021b8b  add x21, x21, x27
ffffff80082bb798: 9f0215eb  cmp x20, x21
ffffff80082bb79c: 02040054  b.hs #0xffffff80082bb81c
ffffff80082bb7a0: 7a820091  add x26, x19, #0x20
ffffff80082bb7a4: 07000014  b #0xffffff80082bb7c0 // zs_page_migrate+0x5a0
ffffff80082bb7a8: 1f2003d5  nop
ffffff80082bb7ac: 1f2003d5  nop
ffffff80082bb7b0: 284b80b9  ldrsw x8, [x25, #0x48]
ffffff80082bb7b4: 9402088b  add x20, x20, x8
ffffff80082bb7b8: 9f0215eb  cmp x20, x21
ffffff80082bb7bc: 02030054  b.hs #0xffffff80082bb81c
ffffff80082bb7c0: 690240f9  ldr x9, [x19]
ffffff80082bb7c4: e80314aa  mov x8, x20
ffffff80082bb7c8: 29025037  tbnz w9, #0xa, #0xffffff80082bb80c
ffffff80082bb7cc: 080140f9  ldr x8, [x8]
ffffff80082bb7d0: 08ff0736  tbz w8, #0, #0xffffff80082bb7b0
ffffff80082bb7d4: 01f97f92  and x1, x8, #0xfffffffffffffffe
ffffff80082bb7d8: 280040f9  ldr x8, [x1]
ffffff80082bb7dc: e8050036  tbz w8, #0, #0xffffff80082bb898
ffffff80082bb7e0: e0031f2a  mov w0, wzr
ffffff80082bb7e4: bf3b03d5  dmb ish
ffffff80082bb7e8: 1ff43294  bl #0xffffff8008f78864 // clear_bit+0x0
ffffff80082bb7ec: 081b40b9  ldr w8, [x24, #0x18]
ffffff80082bb7f0: 08050071  subs w8, w8, #1
ffffff80082bb7f4: 081b00b9  str w8, [x24, #0x18]
ffffff80082bb7f8: c1fdff54  b.ne #0xffffff80082bb7b0
ffffff80082bb7fc: 080340f9  ldr x8, [x24]
ffffff80082bb800: 88fd0f36  tbz w8, #1, #0xffffff80082bb7b0
ffffff80082bb804: 635d3394  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff80082bb808: eaffff17  b #0xffffff80082bb7b0 // zs_page_migrate+0x590
ffffff80082bb80c: e8031aaa  mov x8, x26
ffffff80082bb810: 080140f9  ldr x8, [x8]
ffffff80082bb814: 08fe0737  tbnz w8, #0, #0xffffff80082bb7d4
ffffff80082bb818: e6ffff17  b #0xffffff80082bb7b0 // zs_page_migrate+0x590
ffffff80082bb81c: 28034079  ldrh w8, [x25]
ffffff80082bb820: 08050011  add w8, w8, #1
ffffff80082bb824: 28ff9f48  stlrh w8, [x25]
ffffff80082bb828: 081b40b9  ldr w8, [x24, #0x18]
ffffff80082bb82c: 08050071  subs w8, w8, #1
ffffff80082bb830: 081b00b9  str w8, [x24, #0x18]
ffffff80082bb834: 61000054  b.ne #0xffffff80082bb840
ffffff80082bb838: 080340f9  ldr x8, [x24]
ffffff80082bb83c: 28060837  tbnz w8, #1, #0xffffff80082bb900
ffffff80082bb840: e8a20091  add x8, x23, #0x28
ffffff80082bb844: 1ffd9f88  stlr wzr, [x8]
ffffff80082bb848: 081b40b9  ldr w8, [x24, #0x18]
ffffff80082bb84c: 08050071  subs w8, w8, #1
ffffff80082bb850: 081b00b9  str w8, [x24, #0x18]
ffffff80082bb854: 61000054  b.ne #0xffffff80082bb860
ffffff80082bb858: 080340f9  ldr x8, [x24]
ffffff80082bb85c: 68050837  tbnz w8, #1, #0xffffff80082bb908
ffffff80082bb860: 699b00b0  adrp x9, #0xffffff8009628000
ffffff80082bb864: a8835ff8  ldur x8, [x29, #-8]
ffffff80082bb868: 295144f9  ldr x9, [x9, #0x8a0]
ffffff80082bb86c: 3f0108eb  cmp x9, x8
ffffff80082bb870: 21060054  b.ne #0xffffff80082bb934
ffffff80082bb874: e003162a  mov w0, w22
ffffff80082bb878: f44f48a9  ldp x20, x19, [sp, #0x80]
ffffff80082bb87c: f65747a9  ldp x22, x21, [sp, #0x70]
ffffff80082bb880: f85f46a9  ldp x24, x23, [sp, #0x60]
ffffff80082bb884: fa6745a9  ldp x26, x25, [sp, #0x50]
ffffff80082bb888: fc6f44a9  ldp x28, x27, [sp, #0x40]
ffffff80082bb88c: fd7b43a9  ldp x29, x30, [sp, #0x30]
ffffff80082bb890: ff430291  add sp, sp, #0x90
ffffff80082bb894: c0035fd6  ret
ffffff80082bb898: 000021d4  brk #0x800
ffffff80082bb89c: 1f2003d5  nop
ffffff80082bb8a0: 00000014  b #0xffffff80082bb8a0 // zs_page_migrate+0x680
ffffff80082bb8a4: 081b40b9  ldr w8, [x24, #0x18]
ffffff80082bb8a8: 08050071  subs w8, w8, #1
ffffff80082bb8ac: 081b00b9  str w8, [x24, #0x18]
ffffff80082bb8b0: 61000054  b.ne #0xffffff80082bb8bc
ffffff80082bb8b4: 080340f9  ldr x8, [x24]
ffffff80082bb8b8: 88030837  tbnz w8, #1, #0xffffff80082bb928
ffffff80082bb8bc: 56018012  mov w22, #-0xb
ffffff80082bb8c0: b4ffff17  b #0xffffff80082bb790 // zs_page_migrate+0x570
ffffff80082bb8c4: 000021d4  brk #0x800
ffffff80082bb8c8: 1f2003d5  nop
ffffff80082bb8cc: 1f2003d5  nop
ffffff80082bb8d0: 00000014  b #0xffffff80082bb8d0 // zs_page_migrate+0x6b0
ffffff80082bb8d4: 000021d4  brk #0x800
ffffff80082bb8d8: 1f2003d5  nop
ffffff80082bb8dc: 1f2003d5  nop
ffffff80082bb8e0: 00000014  b #0xffffff80082bb8e0 // zs_page_migrate+0x6c0
ffffff80082bb8e4: 681240f9  ldr x8, [x19, #0x20]
ffffff80082bb8e8: 881200f9  str x8, [x20, #0x20]
ffffff80082bb8ec: 27ffff17  b #0xffffff80082bb588 // zs_page_migrate+0x368
ffffff80082bb8f0: 280500d1  sub x8, x9, #1
ffffff80082bb8f4: 2dffff17  b #0xffffff80082bb5a8 // zs_page_migrate+0x388
ffffff80082bb8f8: 130500d1  sub x19, x8, #1
ffffff80082bb8fc: 98ffff17  b #0xffffff80082bb75c // zs_page_migrate+0x53c
ffffff80082bb900: 245d3394  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff80082bb904: cfffff17  b #0xffffff80082bb840 // zs_page_migrate+0x620
ffffff80082bb908: 225d3394  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff80082bb90c: d5ffff17  b #0xffffff80082bb860 // zs_page_migrate+0x640
ffffff80082bb910: 40018052  mov w0, #0xa
ffffff80082bb914: e10316aa  mov x1, x22
ffffff80082bb918: def33294  bl #0xffffff8008f78890 // set_bit+0x0
ffffff80082bb91c: 9f070071  cmp w28, #1
ffffff80082bb920: 41dcff54  b.ne #0xffffff80082bb4a8
ffffff80082bb924: 15ffff17  b #0xffffff80082bb578 // zs_page_migrate+0x358
ffffff80082bb928: 1a5d3394  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff80082bb92c: 56018012  mov w22, #-0xb
ffffff80082bb930: 98ffff17  b #0xffffff80082bb790 // zs_page_migrate+0x570
ffffff80082bb934: ebe6f797  bl #0xffffff80080b54e0 // __stack_chk_fail+0x0
ffffff80082bb938: 1f2003d5  nop
ffffff80082bb93c: 1f2003d5  nop
