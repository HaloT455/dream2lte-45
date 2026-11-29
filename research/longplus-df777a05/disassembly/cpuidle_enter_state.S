// cpuidle_enter_state VA=0xffffff8008b8b350 Image offset=0xb0b350
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff8008b8b350: fd7bbaa9  stp x29, x30, [sp, #-0x60]!
ffffff8008b8b354: 080c8052  mov w8, #0x60
ffffff8008b8b358: f85f03a9  stp x24, x23, [sp, #0x30]
ffffff8008b8b35c: 38600091  add x24, x1, #0x18
ffffff8008b8b360: f65704a9  stp x22, x21, [sp, #0x40]
ffffff8008b8b364: 5660289b  smaddl x22, w2, w8, x24
ffffff8008b8b368: f44f05a9  stp x20, x19, [sp, #0x50]
ffffff8008b8b36c: f503022a  mov w21, w2
ffffff8008b8b370: f40301aa  mov x20, x1
ffffff8008b8b374: f30300aa  mov x19, x0
ffffff8008b8b378: fc6f01a9  stp x28, x27, [sp, #0x10]
ffffff8008b8b37c: fa6702a9  stp x26, x25, [sp, #0x20]
ffffff8008b8b380: fd030091  mov x29, sp
ffffff8008b8b384: c8c24039  ldrb w8, [x22, #0x30]
ffffff8008b8b388: 88091036  tbz w8, #2, #0xffffff8008b8b4b8
ffffff8008b8b38c: 20008052  mov w0, #1
ffffff8008b8b390: 39008052  mov w25, #1
ffffff8008b8b394: 2b7ed797  bl #0xffffff800816ac40 // tick_broadcast_oneshot_control+0x0
ffffff8008b8b398: 20090034  cbz w0, #0xffffff8008b8b4bc
ffffff8008b8b39c: 89da43b9  ldr w9, [x20, #0x3d8]
ffffff8008b8b3a0: 3f090071  cmp w9, #2
ffffff8008b8b3a4: 4b080054  b.lt #0xffffff8008b8b4ac
ffffff8008b8b3a8: c83640b9  ldr w8, [x22, #0x34]
ffffff8008b8b3ac: 2b0500d1  sub x11, x9, #1
ffffff8008b8b3b0: 6a054092  and x10, x11, #3
ffffff8008b8b3b4: 290900d1  sub x9, x9, #2
ffffff8008b8b3b8: 3f0d00f1  cmp x9, #3
ffffff8008b8b3bc: 221b0054  b.hs #0xffffff8008b8b720
ffffff8008b8b3c0: e9031f2a  mov w9, wzr
ffffff8008b8b3c4: f5031f2a  mov w21, wzr
ffffff8008b8b3c8: 2b008052  mov w11, #1
ffffff8008b8b3cc: 8a0600b4  cbz x10, #0xffffff8008b8b49c
ffffff8008b8b3d0: 0c038052  mov w12, #0x18
ffffff8008b8b3d4: 6d7d0c9b  mul x13, x11, x12
ffffff8008b8b3d8: 6c420091  add x12, x19, #0x10
ffffff8008b8b3dc: 8d696df8  ldr x13, [x12, x13]
ffffff8008b8b3e0: 8d0100b5  cbnz x13, #0xffffff8008b8b410
ffffff8008b8b3e4: 0d0c8052  mov w13, #0x60
ffffff8008b8b3e8: 6e610d9b  madd x14, x11, x13, x24
ffffff8008b8b3ec: cd3540b9  ldr w13, [x14, #0x34]
ffffff8008b8b3f0: bf01096b  cmp w13, w9
ffffff8008b8b3f4: e9000054  b.ls #0xffffff8008b8b410
ffffff8008b8b3f8: bf01086b  cmp w13, w8
ffffff8008b8b3fc: a8000054  b.hi #0xffffff8008b8b410
ffffff8008b8b400: ce3140b9  ldr w14, [x14, #0x30]
ffffff8008b8b404: df011e72  tst w14, #4
ffffff8008b8b408: 7501951a  csel w21, w11, w21, eq
ffffff8008b8b40c: a901891a  csel w9, w13, w9, eq
ffffff8008b8b410: 5f0500f1  cmp x10, #1
ffffff8008b8b414: 40040054  b.eq #0xffffff8008b8b49c
ffffff8008b8b418: 6d050091  add x13, x11, #1
ffffff8008b8b41c: 0e038052  mov w14, #0x18
ffffff8008b8b420: ae7d0e9b  mul x14, x13, x14
ffffff8008b8b424: 8e696ef8  ldr x14, [x12, x14]
ffffff8008b8b428: 8e0100b5  cbnz x14, #0xffffff8008b8b458
ffffff8008b8b42c: 0e0c8052  mov w14, #0x60
ffffff8008b8b430: af610e9b  madd x15, x13, x14, x24
ffffff8008b8b434: ee3540b9  ldr w14, [x15, #0x34]
ffffff8008b8b438: df01096b  cmp w14, w9
ffffff8008b8b43c: e9000054  b.ls #0xffffff8008b8b458
ffffff8008b8b440: df01086b  cmp w14, w8
ffffff8008b8b444: a8000054  b.hi #0xffffff8008b8b458
ffffff8008b8b448: ef3140b9  ldr w15, [x15, #0x30]
ffffff8008b8b44c: ff011e72  tst w15, #4
ffffff8008b8b450: b501951a  csel w21, w13, w21, eq
ffffff8008b8b454: c901891a  csel w9, w14, w9, eq
ffffff8008b8b458: 5f0900f1  cmp x10, #2
ffffff8008b8b45c: 00020054  b.eq #0xffffff8008b8b49c
ffffff8008b8b460: 6a090091  add x10, x11, #2
ffffff8008b8b464: 0b038052  mov w11, #0x18
ffffff8008b8b468: 4b7d0b9b  mul x11, x10, x11
ffffff8008b8b46c: 8b696bf8  ldr x11, [x12, x11]
ffffff8008b8b470: 6b0100b5  cbnz x11, #0xffffff8008b8b49c
ffffff8008b8b474: 0b0c8052  mov w11, #0x60
ffffff8008b8b478: 4b610b9b  madd x11, x10, x11, x24
ffffff8008b8b47c: 6c3540b9  ldr w12, [x11, #0x34]
ffffff8008b8b480: 9f01096b  cmp w12, w9
ffffff8008b8b484: c9000054  b.ls #0xffffff8008b8b49c
ffffff8008b8b488: 9f01086b  cmp w12, w8
ffffff8008b8b48c: 88000054  b.hi #0xffffff8008b8b49c
ffffff8008b8b490: 68c14039  ldrb w8, [x11, #0x30]
ffffff8008b8b494: 1f011e72  tst w8, #4
ffffff8008b8b498: 5501951a  csel w21, w10, w21, eq
ffffff8008b8b49c: b500f836  tbz w21, #0x1f, #0xffffff8008b8b4b0
ffffff8008b8b4a0: 88361094  bl #0xffffff8008f98ec0 // default_idle_call+0x0
ffffff8008b8b4a4: f4018012  mov w20, #-0x10
ffffff8008b8b4a8: 96000014  b #0xffffff8008b8b700 // cpuidle_enter_state+0x3b0
ffffff8008b8b4ac: f5031f2a  mov w21, wzr
ffffff8008b8b4b0: 080c8052  mov w8, #0x60
ffffff8008b8b4b4: b662a89b  umaddl x22, w21, w8, x24
ffffff8008b8b4b8: f9031f2a  mov w25, wzr
ffffff8008b8b4bc: e00316aa  mov x0, x22
ffffff8008b8b4c0: e103152a  mov w1, w21
ffffff8008b8b4c4: 0732d697  bl #0xffffff8008117ce0 // sched_idle_set_state+0x0
ffffff8008b8b4c8: fcce00f0  adrp x28, #0xffffff800a56a000
ffffff8008b8b4cc: 770640b9  ldr w23, [x19, #4]
ffffff8008b8b4d0: 5bac00b0  adrp x27, #0xffffff800a114000
ffffff8008b8b4d4: 7ba30091  add x27, x27, #0x28
ffffff8008b8b4d8: 1ac100d0  adrp x26, #0xffffff800a3ad000
ffffff8008b8b4dc: 5a033d91  add x26, x26, #0xf40
ffffff8008b8b4e0: 88034db9  ldr w8, [x28, #0xd00]
ffffff8008b8b4e4: 1f050071  cmp w8, #1
ffffff8008b8b4e8: cb050054  b.lt #0xffffff8008b8b5a0
ffffff8008b8b4ec: e8031baa  mov x8, x27
ffffff8008b8b4f0: 89d038d5  mrs x9, tpidr_el1
ffffff8008b8b4f4: 286968b8  ldr w8, [x9, x8]
ffffff8008b8b4f8: 09fd0011  add w9, w8, #0x3f
ffffff8008b8b4fc: 1f010071  cmp w8, #0
ffffff8008b8b500: 29b1881a  csel w9, w9, w8, lt
ffffff8008b8b504: 297d0613  asr w9, w9, #6
ffffff8008b8b508: 49db69f8  ldr x9, [x26, w9, sxtw #3]
ffffff8008b8b50c: 2825c89a  lsr x8, x9, x8
ffffff8008b8b510: 88040036  tbz w8, #0, #0xffffff8008b8b5a0
ffffff8008b8b514: 77ffd697  bl #0xffffff800814b2f0 // rcu_irq_enter_disabled+0x0
ffffff8008b8b518: 40180037  tbnz w0, #0, #0xffffff8008b8b820
ffffff8008b8b51c: fc0313aa  mov x28, x19
ffffff8008b8b520: f303192a  mov w19, w25
ffffff8008b8b524: f90318aa  mov x25, x24
ffffff8008b8b528: f80314aa  mov x24, x20
ffffff8008b8b52c: 8503d797  bl #0xffffff800814c340 // rcu_irq_enter_irqson+0x0
ffffff8008b8b530: 1a4138d5  mrs x26, sp_el0
ffffff8008b8b534: 481b40b9  ldr w8, [x26, #0x18]
ffffff8008b8b538: e9ce00f0  adrp x9, #0xffffff800a56a000
ffffff8008b8b53c: 08050011  add w8, w8, #1
ffffff8008b8b540: 481b00b9  str w8, [x26, #0x18]
ffffff8008b8b544: 348d46f9  ldr x20, [x9, #0xd18]
ffffff8008b8b548: 140100b4  cbz x20, #0xffffff8008b8b568
ffffff8008b8b54c: 888641f8  ldr x8, [x20], #0x18
ffffff8008b8b550: 80025ff8  ldur x0, [x20, #-0x10]
ffffff8008b8b554: e103152a  mov w1, w21
ffffff8008b8b558: e203172a  mov w2, w23
ffffff8008b8b55c: 00013fd6  blr x8
ffffff8008b8b560: 888641f8  ldr x8, [x20], #0x18
ffffff8008b8b564: 68ffffb5  cbnz x8, #0xffffff8008b8b550
ffffff8008b8b568: f40318aa  mov x20, x24
ffffff8008b8b56c: 481b40b9  ldr w8, [x26, #0x18]
ffffff8008b8b570: 08050071  subs w8, w8, #1
ffffff8008b8b574: 481b00b9  str w8, [x26, #0x18]
ffffff8008b8b578: 61000054  b.ne #0xffffff8008b8b584
ffffff8008b8b57c: 480340f9  ldr x8, [x26]
ffffff8008b8b580: 88150837  tbnz w8, #1, #0xffffff8008b8b830
ffffff8008b8b584: 0b03d797  bl #0xffffff800814c1b0 // rcu_irq_exit_irqson+0x0
ffffff8008b8b588: f80319aa  mov x24, x25
ffffff8008b8b58c: f903132a  mov w25, w19
ffffff8008b8b590: f3031caa  mov x19, x28
ffffff8008b8b594: 1ac100d0  adrp x26, #0xffffff800a3ad000
ffffff8008b8b598: 5a033d91  add x26, x26, #0xf40
ffffff8008b8b59c: fcce00f0  adrp x28, #0xffffff800a56a000
ffffff8008b8b5a0: 080c8052  mov w8, #0x60
ffffff8008b8b5a4: e103152a  mov w1, w21
ffffff8008b8b5a8: e2031f2a  mov w2, wzr
ffffff8008b8b5ac: 23008052  mov w3, #1
ffffff8008b8b5b0: b762289b  smaddl x23, w21, w8, x24
ffffff8008b8b5b4: e0420091  add x0, x23, #0x10
ffffff8008b8b5b8: 7ef0e897  bl #0xffffff80085c77b0 // dbg_snapshot_cpuidle+0x0
ffffff8008b8b5bc: 2d85d797  bl #0xffffff800816ca70 // sched_clock+0x0
ffffff8008b8b5c0: c82640f9  ldr x8, [x22, #0x48]
ffffff8008b8b5c4: f60300aa  mov x22, x0
ffffff8008b8b5c8: e00313aa  mov x0, x19
ffffff8008b8b5cc: e10314aa  mov x1, x20
ffffff8008b8b5d0: e203152a  mov w2, w21
ffffff8008b8b5d4: 00013fd6  blr x8
ffffff8008b8b5d8: f403002a  mov w20, w0
ffffff8008b8b5dc: 2585d797  bl #0xffffff800816ca70 // sched_clock+0x0
ffffff8008b8b5e0: e8f99ed2  mov x8, #0xf7cf
ffffff8008b8b5e4: 090016cb  sub x9, x0, x22
ffffff8008b8b5e8: 686abcf2  movk x8, #0xe353, lsl #16
ffffff8008b8b5ec: e0420091  add x0, x23, #0x10
ffffff8008b8b5f0: a874d3f2  movk x8, #0x9ba5, lsl #32
ffffff8008b8b5f4: e103142a  mov w1, w20
ffffff8008b8b5f8: 8818e4f2  movk x8, #0x20c4, lsl #48
ffffff8008b8b5fc: 63008052  mov w3, #3
ffffff8008b8b600: 287d489b  smulh x8, x9, x8
ffffff8008b8b604: 09fd4793  asr x9, x8, #7
ffffff8008b8b608: 35fd488b  add x21, x9, x8, lsr #63
ffffff8008b8b60c: e203152a  mov w2, w21
ffffff8008b8b610: 68f0e897  bl #0xffffff80085c77b0 // dbg_snapshot_cpuidle+0x0
ffffff8008b8b614: 760640b9  ldr w22, [x19, #4]
ffffff8008b8b618: 88034db9  ldr w8, [x28, #0xd00]
ffffff8008b8b61c: 1f050071  cmp w8, #1
ffffff8008b8b620: 4b040054  b.lt #0xffffff8008b8b6a8
ffffff8008b8b624: 88d038d5  mrs x8, tpidr_el1
ffffff8008b8b628: 08697bb8  ldr w8, [x8, x27]
ffffff8008b8b62c: 09fd0011  add w9, w8, #0x3f
ffffff8008b8b630: 1f010071  cmp w8, #0
ffffff8008b8b634: 29b1881a  csel w9, w9, w8, lt
ffffff8008b8b638: 297d0613  asr w9, w9, #6
ffffff8008b8b63c: 49db69f8  ldr x9, [x26, w9, sxtw #3]
ffffff8008b8b640: 2825c89a  lsr x8, x9, x8
ffffff8008b8b644: 28030036  tbz w8, #0, #0xffffff8008b8b6a8
ffffff8008b8b648: 2affd697  bl #0xffffff800814b2f0 // rcu_irq_enter_disabled+0x0
ffffff8008b8b64c: e00e0037  tbnz w0, #0, #0xffffff8008b8b828
ffffff8008b8b650: 3c03d797  bl #0xffffff800814c340 // rcu_irq_enter_irqson+0x0
ffffff8008b8b654: 174138d5  mrs x23, sp_el0
ffffff8008b8b658: e81a40b9  ldr w8, [x23, #0x18]
ffffff8008b8b65c: e9ce00f0  adrp x9, #0xffffff800a56a000
ffffff8008b8b660: 08050011  add w8, w8, #1
ffffff8008b8b664: e81a00b9  str w8, [x23, #0x18]
ffffff8008b8b668: 388d46f9  ldr x24, [x9, #0xd18]
ffffff8008b8b66c: 180100b4  cbz x24, #0xffffff8008b8b68c
ffffff8008b8b670: 088741f8  ldr x8, [x24], #0x18
ffffff8008b8b674: 00035ff8  ldur x0, [x24, #-0x10]
ffffff8008b8b678: 01008012  mov w1, #-1
ffffff8008b8b67c: e203162a  mov w2, w22
ffffff8008b8b680: 00013fd6  blr x8
ffffff8008b8b684: 088741f8  ldr x8, [x24], #0x18
ffffff8008b8b688: 68ffffb5  cbnz x8, #0xffffff8008b8b674
ffffff8008b8b68c: e81a40b9  ldr w8, [x23, #0x18]
ffffff8008b8b690: 08050071  subs w8, w8, #1
ffffff8008b8b694: e81a00b9  str w8, [x23, #0x18]
ffffff8008b8b698: 61000054  b.ne #0xffffff8008b8b6a4
ffffff8008b8b69c: e80240f9  ldr x8, [x23]
ffffff8008b8b6a0: c80c0837  tbnz w8, #1, #0xffffff8008b8b838
ffffff8008b8b6a4: c302d797  bl #0xffffff800814c1b0 // rcu_irq_exit_irqson+0x0
ffffff8008b8b6a8: e0031faa  mov x0, xzr
ffffff8008b8b6ac: 01008012  mov w1, #-1
ffffff8008b8b6b0: 8c31d697  bl #0xffffff8008117ce0 // sched_idle_set_state+0x0
ffffff8008b8b6b4: b9000034  cbz w25, #0xffffff8008b8b6c8
ffffff8008b8b6b8: 28423bd5  mrs x8, daif
ffffff8008b8b6bc: c80a3836  tbz w8, #7, #0xffffff8008b8b814
ffffff8008b8b6c0: e0031f2a  mov w0, wzr
ffffff8008b8b6c4: 5f7dd797  bl #0xffffff800816ac40 // tick_broadcast_oneshot_control+0x0
ffffff8008b8b6c8: ff4203d5  msr daifclr, #2
ffffff8008b8b6cc: 9401f837  tbnz w20, #0x1f, #0xffffff8008b8b6fc
ffffff8008b8b6d0: 08038052  mov w8, #0x18
ffffff8008b8b6d4: 0900b012  mov w9, #0x7fffffff
ffffff8008b8b6d8: bf0209eb  cmp x21, x9
ffffff8008b8b6dc: 884ea89b  umaddl x8, w20, w8, x19
ffffff8008b8b6e0: a9b2899a  csel x9, x21, x9, lt
ffffff8008b8b6e4: 690e00b9  str w9, [x19, #0xc]
ffffff8008b8b6e8: 0ba941a9  ldp x11, x10, [x8, #0x18]
ffffff8008b8b6ec: 4ac1298b  add x10, x10, w9, sxtw
ffffff8008b8b6f0: 6b050091  add x11, x11, #1
ffffff8008b8b6f4: 0ba901a9  stp x11, x10, [x8, #0x18]
ffffff8008b8b6f8: 02000014  b #0xffffff8008b8b700 // cpuidle_enter_state+0x3b0
ffffff8008b8b6fc: 7f0e00b9  str wzr, [x19, #0xc]
ffffff8008b8b700: e003142a  mov w0, w20
ffffff8008b8b704: f44f45a9  ldp x20, x19, [sp, #0x50]
ffffff8008b8b708: f65744a9  ldp x22, x21, [sp, #0x40]
ffffff8008b8b70c: f85f43a9  ldp x24, x23, [sp, #0x30]
ffffff8008b8b710: fa6742a9  ldp x26, x25, [sp, #0x20]
ffffff8008b8b714: fc6f41a9  ldp x28, x27, [sp, #0x10]
ffffff8008b8b718: fd7bc6a8  ldp x29, x30, [sp], #0x60
ffffff8008b8b71c: c0035fd6  ret
ffffff8008b8b720: 6bf57e92  and x11, x11, #0xfffffffffffffffc
ffffff8008b8b724: e9031f2a  mov w9, wzr
ffffff8008b8b728: f5031f2a  mov w21, wzr
ffffff8008b8b72c: ec030bcb  neg x12, x11
ffffff8008b8b730: 8d220491  add x13, x20, #0x108
ffffff8008b8b734: 6e020191  add x14, x19, #0x40
ffffff8008b8b738: 2b008052  mov w11, #1
ffffff8008b8b73c: 07000014  b #0xffffff8008b8b758 // cpuidle_enter_state+0x408
ffffff8008b8b740: 6b110091  add x11, x11, #4
ffffff8008b8b744: ad010691  add x13, x13, #0x180
ffffff8008b8b748: ce810191  add x14, x14, #0x60
ffffff8008b8b74c: 8f010b8b  add x15, x12, x11
ffffff8008b8b750: ff0500f1  cmp x15, #1
ffffff8008b8b754: c0e3ff54  b.eq #0xffffff8008b8b3cc
ffffff8008b8b758: cf815ef8  ldur x15, [x14, #-0x18]
ffffff8008b8b75c: 4f0100b5  cbnz x15, #0xffffff8008b8b784
ffffff8008b8b760: af415ab8  ldur w15, [x13, #-0x5c]
ffffff8008b8b764: ff01096b  cmp w15, w9
ffffff8008b8b768: e9000054  b.ls #0xffffff8008b8b784
ffffff8008b8b76c: ff01086b  cmp w15, w8
ffffff8008b8b770: a8000054  b.hi #0xffffff8008b8b784
ffffff8008b8b774: b0015ab8  ldur w16, [x13, #-0x60]
ffffff8008b8b778: 1f021e72  tst w16, #4
ffffff8008b8b77c: 7501951a  csel w21, w11, w21, eq
ffffff8008b8b780: e901891a  csel w9, w15, w9, eq
ffffff8008b8b784: cf0140f9  ldr x15, [x14]
ffffff8008b8b788: 4f0100b5  cbnz x15, #0xffffff8008b8b7b0
ffffff8008b8b78c: af0540b9  ldr w15, [x13, #4]
ffffff8008b8b790: ff01096b  cmp w15, w9
ffffff8008b8b794: e9000054  b.ls #0xffffff8008b8b7b0
ffffff8008b8b798: ff01086b  cmp w15, w8
ffffff8008b8b79c: a8000054  b.hi #0xffffff8008b8b7b0
ffffff8008b8b7a0: b00140b9  ldr w16, [x13]
ffffff8008b8b7a4: 1f021e72  tst w16, #4
ffffff8008b8b7a8: b5168b1a  csinc w21, w21, w11, ne
ffffff8008b8b7ac: e901891a  csel w9, w15, w9, eq
ffffff8008b8b7b0: cf0d40f9  ldr x15, [x14, #0x18]
ffffff8008b8b7b4: 6f0100b5  cbnz x15, #0xffffff8008b8b7e0
ffffff8008b8b7b8: af6540b9  ldr w15, [x13, #0x64]
ffffff8008b8b7bc: ff01096b  cmp w15, w9
ffffff8008b8b7c0: 09010054  b.ls #0xffffff8008b8b7e0
ffffff8008b8b7c4: ff01086b  cmp w15, w8
ffffff8008b8b7c8: c8000054  b.hi #0xffffff8008b8b7e0
ffffff8008b8b7cc: b06140b9  ldr w16, [x13, #0x60]
ffffff8008b8b7d0: 71090011  add w17, w11, #2
ffffff8008b8b7d4: 1f021e72  tst w16, #4
ffffff8008b8b7d8: 3502951a  csel w21, w17, w21, eq
ffffff8008b8b7dc: e901891a  csel w9, w15, w9, eq
ffffff8008b8b7e0: cf1940f9  ldr x15, [x14, #0x30]
ffffff8008b8b7e4: effaffb5  cbnz x15, #0xffffff8008b8b740
ffffff8008b8b7e8: afc540b9  ldr w15, [x13, #0xc4]
ffffff8008b8b7ec: ff01096b  cmp w15, w9
ffffff8008b8b7f0: 89faff54  b.ls #0xffffff8008b8b740
ffffff8008b8b7f4: ff01086b  cmp w15, w8
ffffff8008b8b7f8: 48faff54  b.hi #0xffffff8008b8b740
ffffff8008b8b7fc: b0c140b9  ldr w16, [x13, #0xc0]
ffffff8008b8b800: 710d0011  add w17, w11, #3
ffffff8008b8b804: 1f021e72  tst w16, #4
ffffff8008b8b808: 3502951a  csel w21, w17, w21, eq
ffffff8008b8b80c: e901891a  csel w9, w15, w9, eq
ffffff8008b8b810: ccffff17  b #0xffffff8008b8b740 // cpuidle_enter_state+0x3f0
ffffff8008b8b814: 000021d4  brk #0x800
ffffff8008b8b818: df4203d5  msr daifset, #2
ffffff8008b8b81c: a9ffff17  b #0xffffff8008b8b6c0 // cpuidle_enter_state+0x370
ffffff8008b8b820: 000021d4  brk #0x800
ffffff8008b8b824: 5fffff17  b #0xffffff8008b8b5a0 // cpuidle_enter_state+0x250
ffffff8008b8b828: 000021d4  brk #0x800
ffffff8008b8b82c: 9fffff17  b #0xffffff8008b8b6a8 // cpuidle_enter_state+0x358
ffffff8008b8b830: 34201094  bl #0xffffff8008f93900 // preempt_schedule_notrace+0x0
ffffff8008b8b834: 54ffff17  b #0xffffff8008b8b584 // cpuidle_enter_state+0x234
ffffff8008b8b838: 32201094  bl #0xffffff8008f93900 // preempt_schedule_notrace+0x0
ffffff8008b8b83c: 9affff17  b #0xffffff8008b8b6a4 // cpuidle_enter_state+0x354
