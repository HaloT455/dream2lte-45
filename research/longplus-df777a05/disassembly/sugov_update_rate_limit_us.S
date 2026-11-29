// sugov_update_rate_limit_us VA=0xffffff800811dce0 Image offset=0x9dce0
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff800811dce0: fd7bbea9  stp x29, x30, [sp, #-0x20]!
ffffff800811dce4: f44f01a9  stp x20, x19, [sp, #0x10]
ffffff800811dce8: fd030091  mov x29, sp
ffffff800811dcec: 142c40f9  ldr x20, [x0, #0x58]
ffffff800811dcf0: d40200b4  cbz x20, #0xffffff800811dd48
ffffff800811dcf4: 880640f9  ldr x8, [x20, #8]
ffffff800811dcf8: 880200b4  cbz x8, #0xffffff800811dd48
ffffff800811dcfc: 0a488852  mov w10, #0x4240
ffffff800811dd00: 097d8052  mov w9, #0x3e8
ffffff800811dd04: ea01a072  movk w10, #0xf, lsl #16
ffffff800811dd08: b3150190  adrp x19, #0xffffff800a3d1000
ffffff800811dd0c: 73621391  add x19, x19, #0x4d8
ffffff800811dd10: 2b7c091b  mul w11, w1, w9
ffffff800811dd14: 497c091b  mul w9, w2, w9
ffffff800811dd18: e00313aa  mov x0, x19
ffffff800811dd1c: 2c7c2a9b  smull x12, w1, w10
ffffff800811dd20: 4a7c2a9b  smull x10, w2, w10
ffffff800811dd24: 0b250f29  stp w11, w9, [x8, #0x78]
ffffff800811dd28: 8caa03a9  stp x12, x10, [x20, #0x38]
ffffff800811dd2c: f1db3994  bl #0xffffff8008f94cf0 // mutex_lock+0x0
ffffff800811dd30: 88a643a9  ldp x8, x9, [x20, #0x38]
ffffff800811dd34: e00313aa  mov x0, x19
ffffff800811dd38: 1f0109eb  cmp x8, x9
ffffff800811dd3c: 08b1899a  csel x8, x8, x9, lt
ffffff800811dd40: 881a00f9  str x8, [x20, #0x30]
ffffff800811dd44: 03dc3994  bl #0xffffff8008f94d50 // mutex_unlock+0x0
ffffff800811dd48: f44f41a9  ldp x20, x19, [sp, #0x10]
ffffff800811dd4c: fd7bc2a8  ldp x29, x30, [sp], #0x20
ffffff800811dd50: c0035fd6  ret
ffffff800811dd54: 1f2003d5  nop
ffffff800811dd58: 1f2003d5  nop
ffffff800811dd5c: 1f2003d5  nop
