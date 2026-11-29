// sugov_nop_timer VA=0xffffff800811dda0 Image offset=0x9dda0
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff800811dda0: fd7bbda9  stp x29, x30, [sp, #-0x30]!
ffffff800811dda4: 6a2201b0  adrp x10, #0xffffff800a56a000
ffffff800811dda8: f50b00f9  str x21, [sp, #0x10]
ffffff800811ddac: f44f02a9  stp x20, x19, [sp, #0x20]
ffffff800811ddb0: a8ff00f0  adrp x8, #0xffffff800a114000
ffffff800811ddb4: 08a10091  add x8, x8, #0x28
ffffff800811ddb8: 89d038d5  mrs x9, tpidr_el1
ffffff800811ddbc: 336968b8  ldr w19, [x9, x8]
ffffff800811ddc0: 49294db9  ldr w9, [x10, #0xd28]
ffffff800811ddc4: fd030091  mov x29, sp
ffffff800811ddc8: 3f050071  cmp w9, #1
ffffff800811ddcc: 0b040054  b.lt #0xffffff800811de4c
ffffff800811ddd0: 89d038d5  mrs x9, tpidr_el1
ffffff800811ddd4: 286968b8  ldr w8, [x9, x8]
ffffff800811ddd8: 8a140190  adrp x10, #0xffffff800a3ad000
ffffff800811dddc: 4a013d91  add x10, x10, #0xf40
ffffff800811dde0: 09fd0011  add w9, w8, #0x3f
ffffff800811dde4: 1f010071  cmp w8, #0
ffffff800811dde8: 29b1881a  csel w9, w9, w8, lt
ffffff800811ddec: 297d0613  asr w9, w9, #6
ffffff800811ddf0: 49d969f8  ldr x9, [x10, w9, sxtw #3]
ffffff800811ddf4: 2825c89a  lsr x8, x9, x8
ffffff800811ddf8: a8020036  tbz w8, #0, #0xffffff800811de4c
ffffff800811ddfc: 144138d5  mrs x20, sp_el0
ffffff800811de00: 881a40b9  ldr w8, [x20, #0x18]
ffffff800811de04: 692201b0  adrp x9, #0xffffff800a56a000
ffffff800811de08: 08050011  add w8, w8, #1
ffffff800811de0c: 881a00b9  str w8, [x20, #0x18]
ffffff800811de10: 35a146f9  ldr x21, [x9, #0xd40]
ffffff800811de14: 150100b4  cbz x21, #0xffffff800811de34
ffffff800811de18: a88641f8  ldr x8, [x21], #0x18
ffffff800811de1c: 1f2003d5  nop
ffffff800811de20: a0025ff8  ldur x0, [x21, #-0x10]
ffffff800811de24: e103132a  mov w1, w19
ffffff800811de28: 00013fd6  blr x8
ffffff800811de2c: a88641f8  ldr x8, [x21], #0x18
ffffff800811de30: 88ffffb5  cbnz x8, #0xffffff800811de20
ffffff800811de34: 881a40b9  ldr w8, [x20, #0x18]
ffffff800811de38: 08050071  subs w8, w8, #1
ffffff800811de3c: 881a00b9  str w8, [x20, #0x18]
ffffff800811de40: 61000054  b.ne #0xffffff800811de4c
ffffff800811de44: 880240f9  ldr x8, [x20]
ffffff800811de48: a8000837  tbnz w8, #1, #0xffffff800811de5c
ffffff800811de4c: f44f42a9  ldp x20, x19, [sp, #0x20]
ffffff800811de50: f50b40f9  ldr x21, [sp, #0x10]
ffffff800811de54: fd7bc3a8  ldp x29, x30, [sp], #0x30
ffffff800811de58: c0035fd6  ret
ffffff800811de5c: a9d63994  bl #0xffffff8008f93900 // preempt_schedule_notrace+0x0
ffffff800811de60: fbffff17  b #0xffffff800811de4c // sugov_nop_timer+0xac
ffffff800811de64: 1f2003d5  nop
ffffff800811de68: 1f2003d5  nop
ffffff800811de6c: 1f2003d5  nop
