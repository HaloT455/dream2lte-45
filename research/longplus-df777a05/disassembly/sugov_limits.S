// sugov_limits VA=0xffffff800811ea30 Image offset=0x9ea30
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff800811ea30: fd7bbba9  stp x29, x30, [sp, #-0x50]!
ffffff800811ea34: f44f04a9  stp x20, x19, [sp, #0x40]
ffffff800811ea38: f30300aa  mov x19, x0
ffffff800811ea3c: 142c40f9  ldr x20, [x0, #0x58]
ffffff800811ea40: 801501f0  adrp x0, #0xffffff800a3d1000
ffffff800811ea44: 00401691  add x0, x0, #0x590
ffffff800811ea48: f90b00f9  str x25, [sp, #0x10]
ffffff800811ea4c: f85f02a9  stp x24, x23, [sp, #0x20]
ffffff800811ea50: fd030091  mov x29, sp
ffffff800811ea54: f65703a9  stp x22, x21, [sp, #0x30]
ffffff800811ea58: a6d83994  bl #0xffffff8008f94cf0 // mutex_lock+0x0
ffffff800811ea5c: 540700b4  cbz x20, #0xffffff800811eb44
ffffff800811ea60: 68064539  ldrb w8, [x19, #0x141]
ffffff800811ea64: 28020037  tbnz w8, #0, #0xffffff800811eaa8
ffffff800811ea68: 80420291  add x0, x20, #0x90
ffffff800811ea6c: a1d83994  bl #0xffffff8008f94cf0 // mutex_lock+0x0
ffffff800811ea70: 61224729  ldp w1, w8, [x19, #0x38]
ffffff800811ea74: 3f00086b  cmp w1, w8
ffffff800811ea78: 82000054  b.hs #0xffffff800811ea88
ffffff800811ea7c: e00313aa  mov x0, x19
ffffff800811ea80: 22008052  mov w2, #1
ffffff800811ea84: 06000014  b #0xffffff800811ea9c // sugov_limits+0x6c
ffffff800811ea88: 613640b9  ldr w1, [x19, #0x34]
ffffff800811ea8c: 3f00086b  cmp w1, w8
ffffff800811ea90: 89000054  b.ls #0xffffff800811eaa0
ffffff800811ea94: e00313aa  mov x0, x19
ffffff800811ea98: e2031f2a  mov w2, wzr
ffffff800811ea9c: e5912994  bl #0xffffff8008b83230 // __cpufreq_driver_target+0x0
ffffff800811eaa0: 80420291  add x0, x20, #0x90
ffffff800811eaa4: abd83994  bl #0xffffff8008f94d50 // mutex_unlock+0x0
ffffff800811eaa8: 681e80b9  ldrsw x8, [x19, #0x1c]
ffffff800811eaac: 95140190  adrp x21, #0xffffff800a3ae000
ffffff800811eab0: b5021a91  add x21, x21, #0x680
ffffff800811eab4: 090001b0  adrp x9, #0xffffff800a11f000
ffffff800811eab8: 29610491  add x9, x9, #0x118
ffffff800811eabc: 00008012  mov w0, #-1
ffffff800811eac0: e10313aa  mov x1, x19
ffffff800811eac4: a87a68f8  ldr x8, [x21, x8, lsl #3]
ffffff800811eac8: 78e64629  ldp w24, w25, [x19, #0x34]
ffffff800811eacc: 176969f8  ldr x23, [x8, x9]
ffffff800811ead0: fc703994  bl #0xffffff8008f7aec0 // cpumask_next+0x0
ffffff800811ead4: 96140190  adrp x22, #0xffffff800a3ae000
ffffff800811ead8: c87a40b9  ldr w8, [x22, #0x78]
ffffff800811eadc: 1f00086b  cmp w0, w8
ffffff800811eae0: e2020054  b.hs #0xffffff800811eb3c
ffffff800811eae4: 087f171b  mul w8, w24, w23
ffffff800811eae8: e9cc8c52  mov w9, #0x6667
ffffff800811eaec: c9ccac72  movk w9, #0x6666, lsl #16
ffffff800811eaf0: b7ff00f0  adrp x23, #0xffffff800a115000
ffffff800811eaf4: f7a23491  add x23, x23, #0xd28
ffffff800811eaf8: 0809d91a  udiv w8, w8, w25
ffffff800811eafc: 08751e53  lsl w8, w8, #2
ffffff800811eb00: 087d299b  smull x8, w8, w9
ffffff800811eb04: 09fd7fd3  lsr x9, x8, #0x3f
ffffff800811eb08: 08fd6193  asr x8, x8, #0x21
ffffff800811eb0c: 0801090b  add w8, w8, w9
ffffff800811eb10: 08050011  add w8, w8, #1
ffffff800811eb14: 187d4093  sxtw x24, w8
ffffff800811eb18: 1f2003d5  nop
ffffff800811eb1c: 1f2003d5  nop
ffffff800811eb20: a8da60f8  ldr x8, [x21, w0, sxtw #3]
ffffff800811eb24: e10313aa  mov x1, x19
ffffff800811eb28: 186937f8  str x24, [x8, x23]
ffffff800811eb2c: e5703994  bl #0xffffff8008f7aec0 // cpumask_next+0x0
ffffff800811eb30: c87a40b9  ldr w8, [x22, #0x78]
ffffff800811eb34: 1f00086b  cmp w0, w8
ffffff800811eb38: 43ffff54  b.lo #0xffffff800811eb20
ffffff800811eb3c: 28008052  mov w8, #1
ffffff800811eb40: 88c60339  strb w8, [x20, #0xf1]
ffffff800811eb44: 801501f0  adrp x0, #0xffffff800a3d1000
ffffff800811eb48: 00401691  add x0, x0, #0x590
ffffff800811eb4c: 81d83994  bl #0xffffff8008f94d50 // mutex_unlock+0x0
ffffff800811eb50: f44f44a9  ldp x20, x19, [sp, #0x40]
ffffff800811eb54: f65743a9  ldp x22, x21, [sp, #0x30]
ffffff800811eb58: f85f42a9  ldp x24, x23, [sp, #0x20]
ffffff800811eb5c: f90b40f9  ldr x25, [sp, #0x10]
ffffff800811eb60: fd7bc5a8  ldp x29, x30, [sp], #0x50
ffffff800811eb64: c0035fd6  ret
ffffff800811eb68: 1f2003d5  nop
ffffff800811eb6c: 1f2003d5  nop
