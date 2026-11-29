// sugov_start VA=0xffffff800811e7e0 Image offset=0x9e7e0
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff800811e7e0: fd7bbaa9  stp x29, x30, [sp, #-0x60]!
ffffff800811e7e4: f65704a9  stp x22, x21, [sp, #0x40]
ffffff800811e7e8: 0a7d8052  mov w10, #0x3e8
ffffff800811e7ec: 152c40f9  ldr x21, [x0, #0x58]
ffffff800811e7f0: fd030091  mov x29, sp
ffffff800811e7f4: f44f05a9  stp x20, x19, [sp, #0x50]
ffffff800811e7f8: 941501f0  adrp x20, #0xffffff800a3d1000
ffffff800811e7fc: 94621391  add x20, x20, #0x4d8
ffffff800811e800: f30300aa  mov x19, x0
ffffff800811e804: e00314aa  mov x0, x20
ffffff800811e808: fb0b00f9  str x27, [sp, #0x10]
ffffff800811e80c: a80640f9  ldr x8, [x21, #8]
ffffff800811e810: fa6702a9  stp x26, x25, [sp, #0x20]
ffffff800811e814: f85f03a9  stp x24, x23, [sp, #0x30]
ffffff800811e818: 097940b9  ldr w9, [x8, #0x78]
ffffff800811e81c: 297daa9b  umull x9, w9, w10
ffffff800811e820: a91e00f9  str x9, [x21, #0x38]
ffffff800811e824: 087d40b9  ldr w8, [x8, #0x7c]
ffffff800811e828: 087daa9b  umull x8, w8, w10
ffffff800811e82c: a82200f9  str x8, [x21, #0x40]
ffffff800811e830: 30d93994  bl #0xffffff8008f94cf0 // mutex_lock+0x0
ffffff800811e834: a8a643a9  ldp x8, x9, [x21, #0x38]
ffffff800811e838: e00314aa  mov x0, x20
ffffff800811e83c: 1f0109eb  cmp x8, x9
ffffff800811e840: 08b1899a  csel x8, x8, x9, lt
ffffff800811e844: a81a00f9  str x8, [x21, #0x30]
ffffff800811e848: 42d93994  bl #0xffffff8008f94d50 // mutex_unlock+0x0
ffffff800811e84c: 08008012  mov w8, #-1
ffffff800811e850: 00008012  mov w0, #-1
ffffff800811e854: e10313aa  mov x1, x19
ffffff800811e858: bf1600f9  str xzr, [x21, #0x28]
ffffff800811e85c: bfe20179  strh wzr, [x21, #0xf0]
ffffff800811e860: a82600f9  str x8, [x21, #0x48]
ffffff800811e864: 97713994  bl #0xffffff8008f7aec0 // cpumask_next+0x0
ffffff800811e868: 96140190  adrp x22, #0xffffff800a3ae000
ffffff800811e86c: b7ff00f0  adrp x23, #0xffffff800a115000
ffffff800811e870: f7e23591  add x23, x23, #0xd78
ffffff800811e874: 98140190  adrp x24, #0xffffff800a3ae000
ffffff800811e878: 18031a91  add x24, x24, #0x680
ffffff800811e87c: c87a40b9  ldr w8, [x22, #0x78]
ffffff800811e880: 1f00086b  cmp w0, w8
ffffff800811e884: a2030054  b.hs #0xffffff800811e8f8
ffffff800811e888: 19008092  mov x25, #-1
ffffff800811e88c: 3a008052  mov w26, #1
ffffff800811e890: f40317aa  mov x20, x23
ffffff800811e894: bbff00f0  adrp x27, #0xffffff800a115000
ffffff800811e898: 7ba33491  add x27, x27, #0xd28
ffffff800811e89c: 08000014  b #0xffffff800811e8bc // sugov_start+0xdc
ffffff800811e8a0: 692a40b9  ldr w9, [x19, #0x28]
ffffff800811e8a4: e10313aa  mov x1, x19
ffffff800811e8a8: 091d00b9  str w9, [x8, #0x1c]
ffffff800811e8ac: 85713994  bl #0xffffff8008f7aec0 // cpumask_next+0x0
ffffff800811e8b0: c87a40b9  ldr w8, [x22, #0x78]
ffffff800811e8b4: 1f00086b  cmp w0, w8
ffffff800811e8b8: 02020054  b.hs #0xffffff800811e8f8
ffffff800811e8bc: 085b60f8  ldr x8, [x24, w0, uxtw #3]
ffffff800811e8c0: 0801148b  add x8, x8, x20
ffffff800811e8c4: 1ffd03a9  stp xzr, xzr, [x8, #0x38]
ffffff800811e8c8: 1ffd02a9  stp xzr, xzr, [x8, #0x28]
ffffff800811e8cc: 1ffd01a9  stp xzr, xzr, [x8, #0x18]
ffffff800811e8d0: 15fd00a9  stp x21, xzr, [x8, #8]
ffffff800811e8d4: 001100b9  str w0, [x8, #0x10]
ffffff800811e8d8: 1f0100f9  str xzr, [x8]
ffffff800811e8dc: 09db60f8  ldr x9, [x24, w0, sxtw #3]
ffffff800811e8e0: 29011b8b  add x9, x9, x27
ffffff800811e8e4: 2a0940b9  ldr w10, [x9, #8]
ffffff800811e8e8: cafdff34  cbz w10, #0xffffff800811e8a0
ffffff800811e8ec: 390100f9  str x25, [x9]
ffffff800811e8f0: 3a310039  strb w26, [x9, #0xc]
ffffff800811e8f4: ebffff17  b #0xffffff800811e8a0 // sugov_start+0xc0
ffffff800811e8f8: 00008012  mov w0, #-1
ffffff800811e8fc: e10313aa  mov x1, x19
ffffff800811e900: 70713994  bl #0xffffff8008f7aec0 // cpumask_next+0x0
ffffff800811e904: c87a40b9  ldr w8, [x22, #0x78]
ffffff800811e908: 1f00086b  cmp w0, w8
ffffff800811e90c: 02020054  b.hs #0xffffff800811e94c
ffffff800811e910: 14000090  adrp x20, #0xffffff800811e000
ffffff800811e914: 94823b91  add x20, x20, #0xee0
ffffff800811e918: 1f2003d5  nop
ffffff800811e91c: 1f2003d5  nop
ffffff800811e920: 085b60f8  ldr x8, [x24, w0, uxtw #3]
ffffff800811e924: e20314aa  mov x2, x20
ffffff800811e928: f503002a  mov w21, w0
ffffff800811e92c: 0101178b  add x1, x8, x23
ffffff800811e930: d0fcff97  bl #0xffffff800811dc70 // cpufreq_add_update_util_hook+0x0
ffffff800811e934: e003152a  mov w0, w21
ffffff800811e938: e10313aa  mov x1, x19
ffffff800811e93c: 61713994  bl #0xffffff8008f7aec0 // cpumask_next+0x0
ffffff800811e940: c87a40b9  ldr w8, [x22, #0x78]
ffffff800811e944: 1f00086b  cmp w0, w8
ffffff800811e948: c3feff54  b.lo #0xffffff800811e920
ffffff800811e94c: f44f45a9  ldp x20, x19, [sp, #0x50]
ffffff800811e950: e0031f2a  mov w0, wzr
ffffff800811e954: f65744a9  ldp x22, x21, [sp, #0x40]
ffffff800811e958: f85f43a9  ldp x24, x23, [sp, #0x30]
ffffff800811e95c: fa6742a9  ldp x26, x25, [sp, #0x20]
ffffff800811e960: fb0b40f9  ldr x27, [sp, #0x10]
ffffff800811e964: fd7bc6a8  ldp x29, x30, [sp], #0x60
ffffff800811e968: c0035fd6  ret
ffffff800811e96c: 1f2003d5  nop
