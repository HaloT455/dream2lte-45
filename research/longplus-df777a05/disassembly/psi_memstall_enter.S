// psi_memstall_enter VA=0xffffff800812c240 Image offset=0xac240
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff800812c240: a82301d0  adrp x8, #0xffffff800a5a2000
ffffff800812c244: 088d4db9  ldr w8, [x8, #0xd8c]
ffffff800812c248: 1f010071  cmp w8, #0
ffffff800812c24c: 4d000054  b.le #0xffffff800812c254
ffffff800812c250: c0035fd6  ret
ffffff800812c254: fd7bbea9  stp x29, x30, [sp, #-0x20]!
ffffff800812c258: f44f01a9  stp x20, x19, [sp, #0x10]
ffffff800812c25c: 134138d5  mrs x19, sp_el0
ffffff800812c260: 6862da39  ldrsb w8, [x19, #0x698]
ffffff800812c264: fd030091  mov x29, sp
ffffff800812c268: 091d47d3  ubfx x9, x8, #7, #1
ffffff800812c26c: 090000f9  str x9, [x0]
ffffff800812c270: c804f837  tbnz w8, #0x1f, #0xffffff800812c308
ffffff800812c274: df4203d5  msr daifset, #2
ffffff800812c278: aaff0090  adrp x10, #0xffffff800a120000
ffffff800812c27c: 4a011c91  add x10, x10, #0x700
ffffff800812c280: 88d038d5  mrs x8, tpidr_el1
ffffff800812c284: 691a40b9  ldr w9, [x19, #0x18]
ffffff800812c288: 14010a8b  add x20, x8, x10
ffffff800812c28c: e00313aa  mov x0, x19
ffffff800812c290: e1031f2a  mov w1, wzr
ffffff800812c294: 42028052  mov w2, #0x12
ffffff800812c298: 29050011  add w9, w9, #1
ffffff800812c29c: 691a00b9  str w9, [x19, #0x18]
ffffff800812c2a0: 910280f9  prfm pstl1strm, [x20]
ffffff800812c2a4: 88fe5f88  ldaxr w8, [x20]
ffffff800812c2a8: 09414011  add w9, w8, #0x10, lsl #12
ffffff800812c2ac: 897e0a88  stxr w10, w9, [x20]
ffffff800812c2b0: aaffff35  cbnz w10, #0xffffff800812c2a4
ffffff800812c2b4: 0941c84a  eor w9, w8, w8, ror #16
ffffff800812c2b8: c9000034  cbz w9, #0xffffff800812c2d0
ffffff800812c2bc: bf2003d5  sevl
ffffff800812c2c0: 5f2003d5  wfe
ffffff800812c2c4: 8afe5f48  ldaxrh w10, [x20]
ffffff800812c2c8: 4941484a  eor w9, w10, w8, lsr #16
ffffff800812c2cc: a9ffff35  cbnz w9, #0xffffff800812c2c0
ffffff800812c2d0: 68625a39  ldrb w8, [x19, #0x698]
ffffff800812c2d4: 08011932  orr w8, w8, #0x80
ffffff800812c2d8: 68621a39  strb w8, [x19, #0x698]
ffffff800812c2dc: b5fdff97  bl #0xffffff800812b9b0 // psi_task_change+0x0
ffffff800812c2e0: 88024079  ldrh w8, [x20]
ffffff800812c2e4: 08050011  add w8, w8, #1
ffffff800812c2e8: 88fe9f48  stlrh w8, [x20]
ffffff800812c2ec: ff4203d5  msr daifclr, #2
ffffff800812c2f0: 681a40b9  ldr w8, [x19, #0x18]
ffffff800812c2f4: 08050071  subs w8, w8, #1
ffffff800812c2f8: 681a00b9  str w8, [x19, #0x18]
ffffff800812c2fc: 61000054  b.ne #0xffffff800812c308
ffffff800812c300: 680240f9  ldr x8, [x19]
ffffff800812c304: 88000837  tbnz w8, #1, #0xffffff800812c314
ffffff800812c308: f44f41a9  ldp x20, x19, [sp, #0x10]
ffffff800812c30c: fd7bc2a8  ldp x29, x30, [sp], #0x20
ffffff800812c310: c0035fd6  ret
ffffff800812c314: 9f9a3994  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff800812c318: fcffff17  b #0xffffff800812c308 // psi_memstall_enter+0xc8
ffffff800812c31c: 1f2003d5  nop
