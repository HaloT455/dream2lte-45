// sugov_pm_notifier VA=0xffffff800811dfb0 Image offset=0x9dfb0
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff800811dfb0: fd7bbba9  stp x29, x30, [sp, #-0x50]!
ffffff800811dfb4: fa6701a9  stp x26, x25, [sp, #0x10]
ffffff800811dfb8: 9a1401b0  adrp x26, #0xffffff800a3ae000
ffffff800811dfbc: 5a031a91  add x26, x26, #0x680
ffffff800811dfc0: f85f02a9  stp x24, x23, [sp, #0x20]
ffffff800811dfc4: f65703a9  stp x22, x21, [sp, #0x30]
ffffff800811dfc8: b6ff00f0  adrp x22, #0xffffff800a114000
ffffff800811dfcc: d6a20091  add x22, x22, #0x28
ffffff800811dfd0: f44f04a9  stp x20, x19, [sp, #0x40]
ffffff800811dfd4: 88d038d5  mrs x8, tpidr_el1
ffffff800811dfd8: 136976b8  ldr w19, [x8, x22]
ffffff800811dfdc: d9ff0090  adrp x25, #0xffffff800a115000
ffffff800811dfe0: 39a33491  add x25, x25, #0xd28
ffffff800811dfe4: fd030091  mov x29, sp
ffffff800811dfe8: 577b73f8  ldr x23, [x26, x19, lsl #3]
ffffff800811dfec: f502198b  add x21, x23, x25
ffffff800811dff0: a8324039  ldrb w8, [x21, #0xc]
ffffff800811dff4: 48180034  cbz w8, #0xffffff800811e2fc
ffffff800811dff8: d8ff0090  adrp x24, #0xffffff800a115000
ffffff800811dffc: 18e33591  add x24, x24, #0xd78
ffffff800811e000: 1403178b  add x20, x24, x23
ffffff800811e004: 3f1000f1  cmp x1, #4
ffffff800811e008: 00090054  b.eq #0xffffff800811e128
ffffff800811e00c: 3f0400f1  cmp x1, #1
ffffff800811e010: 20010054  b.eq #0xffffff800811e034
ffffff800811e014: 411700b5  cbnz x1, #0xffffff800811e2fc
ffffff800811e018: a81240f9  ldr x8, [x21, #0x20]
ffffff800811e01c: e80d00b4  cbz x8, #0xffffff800811e1d8
ffffff800811e020: a0620091  add x0, x21, #0x18
ffffff800811e024: f3e50094  bl #0xffffff80081577f0 // del_timer_sync+0x0
ffffff800811e028: 577b73f8  ldr x23, [x26, x19, lsl #3]
ffffff800811e02c: f902198b  add x25, x23, x25
ffffff800811e030: 6b000014  b #0xffffff800811e1dc // sugov_pm_notifier+0x22c
ffffff800811e034: a81240f9  ldr x8, [x21, #0x20]
ffffff800811e038: 281600b4  cbz x8, #0xffffff800811e2fc
ffffff800811e03c: e003132a  mov w0, w19
ffffff800811e040: fcf6ff97  bl #0xffffff800811bc30 // schedtune_cpu_boost+0x0
ffffff800811e044: 80020035  cbnz w0, #0xffffff800811e094
ffffff800811e048: 881640f9  ldr x8, [x20, #0x28]
ffffff800811e04c: a90240f9  ldr x9, [x21]
ffffff800811e050: 1f0109eb  cmp x8, x9
ffffff800811e054: 09020054  b.ls #0xffffff800811e094
ffffff800811e058: e003132a  mov w0, w19
ffffff800811e05c: c53b0194  bl #0xffffff800816cf70 // get_next_event_cpu+0x0
ffffff800811e060: 170040f9  ldr x23, [x0]
ffffff800811e064: 4bf50094  bl #0xffffff800815b590 // ktime_get+0x0
ffffff800811e068: 689b86d2  mov x8, #0x34db
ffffff800811e06c: e90200cb  sub x9, x23, x0
ffffff800811e070: c8f6baf2  movk x8, #0xd7b6, lsl #16
ffffff800811e074: 48d0dbf2  movk x8, #0xde82, lsl #32
ffffff800811e078: 6863e8f2  movk x8, #0x431b, lsl #48
ffffff800811e07c: 287d489b  smulh x8, x9, x8
ffffff800811e080: a91280b9  ldrsw x9, [x21, #0x10]
ffffff800811e084: 0afd5293  asr x10, x8, #0x12
ffffff800811e088: 48fd488b  add x8, x10, x8, lsr #63
ffffff800811e08c: 1f0109eb  cmp x8, x9
ffffff800811e090: 6c130054  b.gt #0xffffff800811e2fc
ffffff800811e094: a0620091  add x0, x21, #0x18
ffffff800811e098: d6e50094  bl #0xffffff80081577f0 // del_timer_sync+0x0
ffffff800811e09c: 68220190  adrp x8, #0xffffff800a56a000
ffffff800811e0a0: 941640f9  ldr x20, [x20, #0x28]
ffffff800811e0a4: b50240f9  ldr x21, [x21]
ffffff800811e0a8: 08514db9  ldr w8, [x8, #0xd50]
ffffff800811e0ac: 1f050071  cmp w8, #1
ffffff800811e0b0: 6b120054  b.lt #0xffffff800811e2fc
ffffff800811e0b4: 88d038d5  mrs x8, tpidr_el1
ffffff800811e0b8: 6a1401f0  adrp x10, #0xffffff800a3ad000
ffffff800811e0bc: 4a013d91  add x10, x10, #0xf40
ffffff800811e0c0: 086976b8  ldr w8, [x8, x22]
ffffff800811e0c4: 09fd0011  add w9, w8, #0x3f
ffffff800811e0c8: 1f010071  cmp w8, #0
ffffff800811e0cc: 29b1881a  csel w9, w9, w8, lt
ffffff800811e0d0: 297d0613  asr w9, w9, #6
ffffff800811e0d4: 49d969f8  ldr x9, [x10, w9, sxtw #3]
ffffff800811e0d8: 2825c89a  lsr x8, x9, x8
ffffff800811e0dc: 08110036  tbz w8, #0, #0xffffff800811e2fc
ffffff800811e0e0: 164138d5  mrs x22, sp_el0
ffffff800811e0e4: c81a40b9  ldr w8, [x22, #0x18]
ffffff800811e0e8: 69220190  adrp x9, #0xffffff800a56a000
ffffff800811e0ec: 08050011  add w8, w8, #1
ffffff800811e0f0: c81a00b9  str w8, [x22, #0x18]
ffffff800811e0f4: 37b546f9  ldr x23, [x9, #0xd68]
ffffff800811e0f8: 770100b4  cbz x23, #0xffffff800811e124
ffffff800811e0fc: e88641f8  ldr x8, [x23], #0x18
ffffff800811e100: e0025ff8  ldur x0, [x23, #-0x10]
ffffff800811e104: e103132a  mov w1, w19
ffffff800811e108: e20314aa  mov x2, x20
ffffff800811e10c: e30315aa  mov x3, x21
ffffff800811e110: 24008052  mov w4, #1
ffffff800811e114: 05008012  mov w5, #-1
ffffff800811e118: 00013fd6  blr x8
ffffff800811e11c: e88641f8  ldr x8, [x23], #0x18
ffffff800811e120: 08ffffb5  cbnz x8, #0xffffff800811e100
ffffff800811e124: 70000014  b #0xffffff800811e2e4 // sugov_pm_notifier+0x334
ffffff800811e128: a81240f9  ldr x8, [x21, #0x20]
ffffff800811e12c: 880e00b4  cbz x8, #0xffffff800811e2fc
ffffff800811e130: 48140190  adrp x8, #0xffffff800a3a6000
ffffff800811e134: 084145f9  ldr x8, [x8, #0xa80]
ffffff800811e138: a91640f9  ldr x9, [x21, #0x28]
ffffff800811e13c: 1f0109eb  cmp x8, x9
ffffff800811e140: e50d0054  b.pl #0xffffff800811e2fc
ffffff800811e144: a0620091  add x0, x21, #0x18
ffffff800811e148: aae50094  bl #0xffffff80081577f0 // del_timer_sync+0x0
ffffff800811e14c: 68220190  adrp x8, #0xffffff800a56a000
ffffff800811e150: 941640f9  ldr x20, [x20, #0x28]
ffffff800811e154: b50240f9  ldr x21, [x21]
ffffff800811e158: 08514db9  ldr w8, [x8, #0xd50]
ffffff800811e15c: 1f050071  cmp w8, #1
ffffff800811e160: eb0c0054  b.lt #0xffffff800811e2fc
ffffff800811e164: 88d038d5  mrs x8, tpidr_el1
ffffff800811e168: 6a1401f0  adrp x10, #0xffffff800a3ad000
ffffff800811e16c: 4a013d91  add x10, x10, #0xf40
ffffff800811e170: 086976b8  ldr w8, [x8, x22]
ffffff800811e174: 09fd0011  add w9, w8, #0x3f
ffffff800811e178: 1f010071  cmp w8, #0
ffffff800811e17c: 29b1881a  csel w9, w9, w8, lt
ffffff800811e180: 297d0613  asr w9, w9, #6
ffffff800811e184: 49d969f8  ldr x9, [x10, w9, sxtw #3]
ffffff800811e188: 2825c89a  lsr x8, x9, x8
ffffff800811e18c: 880b0036  tbz w8, #0, #0xffffff800811e2fc
ffffff800811e190: 164138d5  mrs x22, sp_el0
ffffff800811e194: c81a40b9  ldr w8, [x22, #0x18]
ffffff800811e198: 69220190  adrp x9, #0xffffff800a56a000
ffffff800811e19c: 08050011  add w8, w8, #1
ffffff800811e1a0: c81a00b9  str w8, [x22, #0x18]
ffffff800811e1a4: 37b546f9  ldr x23, [x9, #0xd68]
ffffff800811e1a8: 770100b4  cbz x23, #0xffffff800811e1d4
ffffff800811e1ac: e88641f8  ldr x8, [x23], #0x18
ffffff800811e1b0: e0025ff8  ldur x0, [x23, #-0x10]
ffffff800811e1b4: e103132a  mov w1, w19
ffffff800811e1b8: e20314aa  mov x2, x20
ffffff800811e1bc: e30315aa  mov x3, x21
ffffff800811e1c0: 84008052  mov w4, #4
ffffff800811e1c4: 05008012  mov w5, #-1
ffffff800811e1c8: 00013fd6  blr x8
ffffff800811e1cc: e88641f8  ldr x8, [x23], #0x18
ffffff800811e1d0: 08ffffb5  cbnz x8, #0xffffff800811e1b0
ffffff800811e1d4: 44000014  b #0xffffff800811e2e4 // sugov_pm_notifier+0x334
ffffff800811e1d8: f90315aa  mov x25, x21
ffffff800811e1dc: e003132a  mov w0, w19
ffffff800811e1e0: 94f6ff97  bl #0xffffff800811bc30 // schedtune_cpu_boost+0x0
ffffff800811e1e4: c0080035  cbnz w0, #0xffffff800811e2fc
ffffff800811e1e8: e802188b  add x8, x23, x24
ffffff800811e1ec: 290340f9  ldr x9, [x25]
ffffff800811e1f0: 081540f9  ldr x8, [x8, #0x28]
ffffff800811e1f4: 1f0109eb  cmp x8, x9
ffffff800811e1f8: 29080054  b.ls #0xffffff800811e2fc
ffffff800811e1fc: e003132a  mov w0, w19
ffffff800811e200: 5c3b0194  bl #0xffffff800816cf70 // get_next_event_cpu+0x0
ffffff800811e204: 170040f9  ldr x23, [x0]
ffffff800811e208: e2f40094  bl #0xffffff800815b590 // ktime_get+0x0
ffffff800811e20c: 689b86d2  mov x8, #0x34db
ffffff800811e210: e90200cb  sub x9, x23, x0
ffffff800811e214: c8f6baf2  movk x8, #0xd7b6, lsl #16
ffffff800811e218: 48d0dbf2  movk x8, #0xde82, lsl #32
ffffff800811e21c: 6863e8f2  movk x8, #0x431b, lsl #48
ffffff800811e220: 287d489b  smulh x8, x9, x8
ffffff800811e224: 291380b9  ldrsw x9, [x25, #0x10]
ffffff800811e228: 0afd5293  asr x10, x8, #0x12
ffffff800811e22c: 48fd488b  add x8, x10, x8, lsr #63
ffffff800811e230: 1f0109eb  cmp x8, x9
ffffff800811e234: 4d060054  b.le #0xffffff800811e2fc
ffffff800811e238: 48140190  adrp x8, #0xffffff800a3a6000
ffffff800811e23c: 174145f9  ldr x23, [x8, #0xa80]
ffffff800811e240: a01240b9  ldr w0, [x21, #0x10]
ffffff800811e244: 9bd80094  bl #0xffffff80081544b0 // __msecs_to_jiffies+0x0
ffffff800811e248: 0800178b  add x8, x0, x23
ffffff800811e24c: a0620091  add x0, x21, #0x18
ffffff800811e250: e103132a  mov w1, w19
ffffff800811e254: a81600f9  str x8, [x21, #0x28]
ffffff800811e258: 8ee30094  bl #0xffffff8008157090 // add_timer_on+0x0
ffffff800811e25c: 68220190  adrp x8, #0xffffff800a56a000
ffffff800811e260: 941640f9  ldr x20, [x20, #0x28]
ffffff800811e264: b50240f9  ldr x21, [x21]
ffffff800811e268: 08514db9  ldr w8, [x8, #0xd50]
ffffff800811e26c: 1f050071  cmp w8, #1
ffffff800811e270: 6b040054  b.lt #0xffffff800811e2fc
ffffff800811e274: 88d038d5  mrs x8, tpidr_el1
ffffff800811e278: 6a1401f0  adrp x10, #0xffffff800a3ad000
ffffff800811e27c: 4a013d91  add x10, x10, #0xf40
ffffff800811e280: 086976b8  ldr w8, [x8, x22]
ffffff800811e284: 09fd0011  add w9, w8, #0x3f
ffffff800811e288: 1f010071  cmp w8, #0
ffffff800811e28c: 29b1881a  csel w9, w9, w8, lt
ffffff800811e290: 297d0613  asr w9, w9, #6
ffffff800811e294: 49d969f8  ldr x9, [x10, w9, sxtw #3]
ffffff800811e298: 2825c89a  lsr x8, x9, x8
ffffff800811e29c: 08030036  tbz w8, #0, #0xffffff800811e2fc
ffffff800811e2a0: 164138d5  mrs x22, sp_el0
ffffff800811e2a4: c81a40b9  ldr w8, [x22, #0x18]
ffffff800811e2a8: 69220190  adrp x9, #0xffffff800a56a000
ffffff800811e2ac: 08050011  add w8, w8, #1
ffffff800811e2b0: c81a00b9  str w8, [x22, #0x18]
ffffff800811e2b4: 37b546f9  ldr x23, [x9, #0xd68]
ffffff800811e2b8: 770100b4  cbz x23, #0xffffff800811e2e4
ffffff800811e2bc: e88641f8  ldr x8, [x23], #0x18
ffffff800811e2c0: e0025ff8  ldur x0, [x23, #-0x10]
ffffff800811e2c4: e103132a  mov w1, w19
ffffff800811e2c8: e20314aa  mov x2, x20
ffffff800811e2cc: e30315aa  mov x3, x21
ffffff800811e2d0: e4031faa  mov x4, xzr
ffffff800811e2d4: 25008052  mov w5, #1
ffffff800811e2d8: 00013fd6  blr x8
ffffff800811e2dc: e88641f8  ldr x8, [x23], #0x18
ffffff800811e2e0: 08ffffb5  cbnz x8, #0xffffff800811e2c0
ffffff800811e2e4: c81a40b9  ldr w8, [x22, #0x18]
ffffff800811e2e8: 08050071  subs w8, w8, #1
ffffff800811e2ec: c81a00b9  str w8, [x22, #0x18]
ffffff800811e2f0: 61000054  b.ne #0xffffff800811e2fc
ffffff800811e2f4: c80240f9  ldr x8, [x22]
ffffff800811e2f8: 08010837  tbnz w8, #1, #0xffffff800811e318
ffffff800811e2fc: f44f44a9  ldp x20, x19, [sp, #0x40]
ffffff800811e300: 20008052  mov w0, #1
ffffff800811e304: f65743a9  ldp x22, x21, [sp, #0x30]
ffffff800811e308: f85f42a9  ldp x24, x23, [sp, #0x20]
ffffff800811e30c: fa6741a9  ldp x26, x25, [sp, #0x10]
ffffff800811e310: fd7bc5a8  ldp x29, x30, [sp], #0x50
ffffff800811e314: c0035fd6  ret
ffffff800811e318: 7ad53994  bl #0xffffff8008f93900 // preempt_schedule_notrace+0x0
ffffff800811e31c: f8ffff17  b #0xffffff800811e2fc // sugov_pm_notifier+0x34c
