// sugov_update_shared VA=0xffffff800811eee0 Image offset=0x9eee0
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff800811eee0: ff0302d1  sub sp, sp, #0x80
ffffff800811eee4: 48a800d0  adrp x8, #0xffffff8009628000
ffffff800811eee8: fd7b02a9  stp x29, x30, [sp, #0x20]
ffffff800811eeec: fd830091  add x29, sp, #0x20
ffffff800811eef0: fc6f03a9  stp x28, x27, [sp, #0x30]
ffffff800811eef4: fa6704a9  stp x26, x25, [sp, #0x40]
ffffff800811eef8: 090001b0  adrp x9, #0xffffff800a11f000
ffffff800811eefc: 29610491  add x9, x9, #0x118
ffffff800811ef00: 085144f9  ldr x8, [x8, #0x8a0]
ffffff800811ef04: f85f05a9  stp x24, x23, [sp, #0x50]
ffffff800811ef08: 97140190  adrp x23, #0xffffff800a3ae000
ffffff800811ef0c: f7021a91  add x23, x23, #0x680
ffffff800811ef10: f65706a9  stp x22, x21, [sp, #0x60]
ffffff800811ef14: f44f07a9  stp x20, x19, [sp, #0x70]
ffffff800811ef18: f40300aa  mov x20, x0
ffffff800811ef1c: a8831ff8  stur x8, [x29, #-8]
ffffff800811ef20: 161080b9  ldrsw x22, [x0, #0x10]
ffffff800811ef24: f503022a  mov w21, w2
ffffff800811ef28: 180440f9  ldr x24, [x0, #8]
ffffff800811ef2c: f30301aa  mov x19, x1
ffffff800811ef30: d9f27dd3  lsl x25, x22, #3
ffffff800811ef34: e003162a  mov w0, w22
ffffff800811ef38: e86a79f8  ldr x8, [x23, x25]
ffffff800811ef3c: 1a6969f8  ldr x26, [x8, x9]
ffffff800811ef40: f47dff97  bl #0xffffff80080fe710 // sched_get_rt_rq_util+0x0
ffffff800811ef44: e10300aa  mov x1, x0
ffffff800811ef48: e003162a  mov w0, w22
ffffff800811ef4c: 5185ff97  bl #0xffffff8008100490 // boosted_cpu_util+0x0
ffffff800811ef50: e86a79f8  ldr x8, [x23, x25]
ffffff800811ef54: 090001d0  adrp x9, #0xffffff800a120000
ffffff800811ef58: 29011c91  add x9, x9, #0x700
ffffff800811ef5c: 1b4138d5  mrs x27, sp_el0
ffffff800811ef60: 1f001aeb  cmp x0, x26
ffffff800811ef64: 0b309a9a  csel x11, x0, x26, lo
ffffff800811ef68: 0801098b  add x8, x8, x9
ffffff800811ef6c: 099142b9  ldr w9, [x8, #0x290]
ffffff800811ef70: 089542b9  ldr w8, [x8, #0x294]
ffffff800811ef74: 6a1b40b9  ldr w10, [x27, #0x18]
ffffff800811ef78: 3f010b6b  cmp w9, w11
ffffff800811ef7c: 29818b1a  csel w9, w9, w11, hi
ffffff800811ef80: 0b830091  add x11, x24, #0x20
ffffff800811ef84: 4a050011  add w10, w10, #1
ffffff800811ef88: 3f01086b  cmp w9, w8
ffffff800811ef8c: 2831881a  csel w8, w9, w8, lo
ffffff800811ef90: 5f0308eb  cmp x26, x8
ffffff800811ef94: 6a1b00b9  str w10, [x27, #0x18]
ffffff800811ef98: 4933889a  csel x9, x26, x8, lo
ffffff800811ef9c: 710180f9  prfm pstl1strm, [x11]
ffffff800811efa0: 68fd5f88  ldaxr w8, [x11]
ffffff800811efa4: 0a414011  add w10, w8, #0x10, lsl #12
ffffff800811efa8: 6a7d0c88  stxr w12, w10, [x11]
ffffff800811efac: acffff35  cbnz w12, #0xffffff800811efa0
ffffff800811efb0: 0a41c84a  eor w10, w8, w8, ror #16
ffffff800811efb4: ca000034  cbz w10, #0xffffff800811efcc
ffffff800811efb8: bf2003d5  sevl
ffffff800811efbc: 5f2003d5  wfe
ffffff800811efc0: 6cfd5f48  ldaxrh w12, [x11]
ffffff800811efc4: 8a41484a  eor w10, w12, w8, lsr #16
ffffff800811efc8: aaffff35  cbnz w10, #0xffffff800811efbc
ffffff800811efcc: 953a00b9  str w21, [x20, #0x38]
ffffff800811efd0: 880640f9  ldr x8, [x20, #8]
ffffff800811efd4: 89ea02a9  stp x9, x26, [x20, #0x28]
ffffff800811efd8: 090540f9  ldr x9, [x8, #8]
ffffff800811efdc: 29014239  ldrb w9, [x9, #0x80]
ffffff800811efe0: 49030034  cbz w9, #0xffffff800811f048
ffffff800811efe4: 891a40b9  ldr w9, [x20, #0x18]
ffffff800811efe8: 49010034  cbz w9, #0xffffff800811f010
ffffff800811efec: 8a1240f9  ldr x10, [x20, #0x20]
ffffff800811eff0: 0b208152  mov w11, #0x900
ffffff800811eff4: ab07a072  movk w11, #0x3d, lsl #16
ffffff800811eff8: 6a020acb  sub x10, x19, x10
ffffff800811effc: 5f010beb  cmp x10, x11
ffffff800811f000: 8d000054  b.le #0xffffff800811f010
ffffff800811f004: e9031f2a  mov w9, wzr
ffffff800811f008: 9f1a00b9  str wzr, [x20, #0x18]
ffffff800811f00c: 9f520039  strb wzr, [x20, #0x14]
ffffff800811f010: d5011036  tbz w21, #2, #0xffffff800811f048
ffffff800811f014: 8a524039  ldrb w10, [x20, #0x14]
ffffff800811f018: 8a010037  tbnz w10, #0, #0xffffff800811f048
ffffff800811f01c: 2a008052  mov w10, #1
ffffff800811f020: 8a520039  strb w10, [x20, #0x14]
ffffff800811f024: c9000034  cbz w9, #0xffffff800811f03c
ffffff800811f028: 881e40b9  ldr w8, [x20, #0x1c]
ffffff800811f02c: 29791f53  lsl w9, w9, #1
ffffff800811f030: 3f01086b  cmp w9, w8
ffffff800811f034: 2831881a  csel w8, w9, w8, lo
ffffff800811f038: 03000014  b #0xffffff800811f044 // sugov_update_shared+0x164
ffffff800811f03c: 080140f9  ldr x8, [x8]
ffffff800811f040: 083540b9  ldr w8, [x8, #0x34]
ffffff800811f044: 881a00b9  str w8, [x20, #0x18]
ffffff800811f048: 931200f9  str x19, [x20, #0x20]
ffffff800811f04c: 080340f9  ldr x8, [x24]
ffffff800811f050: 09054539  ldrb w9, [x8, #0x141]
ffffff800811f054: c9010034  cbz w9, #0xffffff800811f08c
ffffff800811f058: 09254539  ldrb w9, [x8, #0x149]
ffffff800811f05c: 89010037  tbnz w9, #0, #0xffffff800811f08c
ffffff800811f060: 89d038d5  mrs x9, tpidr_el1
ffffff800811f064: aaff00b0  adrp x10, #0xffffff800a114000
ffffff800811f068: 4aa10091  add x10, x10, #0x28
ffffff800811f06c: 29696ab8  ldr w9, [x9, x10]
ffffff800811f070: 2afd0011  add w10, w9, #0x3f
ffffff800811f074: 3f010071  cmp w9, #0
ffffff800811f078: 4ab1891a  csel w10, w10, w9, lt
ffffff800811f07c: 4a7d0613  asr w10, w10, #6
ffffff800811f080: 0ad96af8  ldr x10, [x8, w10, sxtw #3]
ffffff800811f084: 4925c99a  lsr x9, x10, x9
ffffff800811f088: 89120036  tbz w9, #0, #0xffffff800811f2d8
ffffff800811f08c: 09c74339  ldrb w9, [x24, #0xf1]
ffffff800811f090: 49110035  cbnz w9, #0xffffff800811f2b8
ffffff800811f094: 09c34339  ldrb w9, [x24, #0xf0]
ffffff800811f098: a9000037  tbnz w9, #0, #0xffffff800811f0ac
ffffff800811f09c: 09ab42a9  ldp x9, x10, [x24, #0x28]
ffffff800811f0a0: 690209cb  sub x9, x19, x9
ffffff800811f0a4: 3f010aeb  cmp x9, x10
ffffff800811f0a8: 8b110054  b.lt #0xffffff800811f2d8
ffffff800811f0ac: f5100837  tbnz w21, #1, #0xffffff800811f2c8
ffffff800811f0b0: 880640f9  ldr x8, [x20, #8]
ffffff800811f0b4: 621401d0  adrp x2, #0xffffff800a3ad000
ffffff800811f0b8: 42003d91  add x2, x2, #0xf40
ffffff800811f0bc: 00008012  mov w0, #-1
ffffff800811f0c0: e86f00a9  stp x8, x27, [sp]
ffffff800811f0c4: 1b0140f9  ldr x27, [x8]
ffffff800811f0c8: 61230091  add x1, x27, #8
ffffff800811f0cc: 896f3994  bl #0xffffff8008f7aef0 // cpumask_next_and+0x0
ffffff800811f0d0: 7c1401f0  adrp x28, #0xffffff800a3ae000
ffffff800811f0d4: 887b40b9  ldr w8, [x28, #0x78]
ffffff800811f0d8: 1f00086b  cmp w0, w8
ffffff800811f0dc: 02070054  b.hs #0xffffff800811f1bc
ffffff800811f0e0: 19208152  mov w25, #0x900
ffffff800811f0e4: f4031faa  mov x20, xzr
ffffff800811f0e8: b907a072  movk w25, #0x3d, lsl #16
ffffff800811f0ec: 35008052  mov w21, #1
ffffff800811f0f0: 761401d0  adrp x22, #0xffffff800a3ad000
ffffff800811f0f4: d6023d91  add x22, x22, #0xf40
ffffff800811f0f8: baff00d0  adrp x26, #0xffffff800a115000
ffffff800811f0fc: 5ae33591  add x26, x26, #0xd78
ffffff800811f100: 09000014  b #0xffffff800811f124 // sugov_update_shared+0x244
ffffff800811f104: 1f1900b9  str wzr, [x8, #0x18]
ffffff800811f108: 1f510039  strb wzr, [x8, #0x14]
ffffff800811f10c: 61230091  add x1, x27, #8
ffffff800811f110: e20316aa  mov x2, x22
ffffff800811f114: 776f3994  bl #0xffffff8008f7aef0 // cpumask_next_and+0x0
ffffff800811f118: 887b40b9  ldr w8, [x28, #0x78]
ffffff800811f11c: 1f00086b  cmp w0, w8
ffffff800811f120: 22050054  b.hs #0xffffff800811f1c4
ffffff800811f124: e85a60f8  ldr x8, [x23, w0, uxtw #3]
ffffff800811f128: 08011a8b  add x8, x8, x26
ffffff800811f12c: 091140f9  ldr x9, [x8, #0x20]
ffffff800811f130: 690209cb  sub x9, x19, x9
ffffff800811f134: 3f0119eb  cmp x9, x25
ffffff800811f138: 6cfeff54  b.gt #0xffffff800811f104
ffffff800811f13c: 09e14039  ldrb w9, [x8, #0x38]
ffffff800811f140: 690b0837  tbnz w9, #1, #0xffffff800811f2ac
ffffff800811f144: 0aad42a9  ldp x10, x11, [x8, #0x28]
ffffff800811f148: 091940b9  ldr w9, [x8, #0x18]
ffffff800811f14c: 4c7d159b  mul x12, x10, x21
ffffff800811f150: 6d7d149b  mul x13, x11, x20
ffffff800811f154: 9f010deb  cmp x12, x13
ffffff800811f158: 5481949a  csel x20, x10, x20, hi
ffffff800811f15c: 7581959a  csel x21, x11, x21, hi
ffffff800811f160: 69fdff34  cbz w9, #0xffffff800811f10c
ffffff800811f164: 0a514039  ldrb w10, [x8, #0x14]
ffffff800811f168: 6a000034  cbz w10, #0xffffff800811f174
ffffff800811f16c: 1f510039  strb wzr, [x8, #0x14]
ffffff800811f170: 0c000014  b #0xffffff800811f1a0 // sugov_update_shared+0x2c0
ffffff800811f174: 0a0540f9  ldr x10, [x8, #8]
ffffff800811f178: 29fd41d3  lsr x9, x9, #1
ffffff800811f17c: 091900b9  str w9, [x8, #0x18]
ffffff800811f180: 4a0140f9  ldr x10, [x10]
ffffff800811f184: 4a3540b9  ldr w10, [x10, #0x34]
ffffff800811f188: 3f010aeb  cmp x9, x10
ffffff800811f18c: a2000054  b.hs #0xffffff800811f1a0
ffffff800811f190: 1f1900b9  str wzr, [x8, #0x18]
ffffff800811f194: deffff17  b #0xffffff800811f10c // sugov_update_shared+0x22c
ffffff800811f198: 1f2003d5  nop
ffffff800811f19c: 1f2003d5  nop
ffffff800811f1a0: 081d40b9  ldr w8, [x8, #0x1c]
ffffff800811f1a4: ab7e099b  mul x11, x21, x9
ffffff800811f1a8: 8a7e089b  mul x10, x20, x8
ffffff800811f1ac: 5f010beb  cmp x10, x11
ffffff800811f1b0: 3431949a  csel x20, x9, x20, lo
ffffff800811f1b4: 1531959a  csel x21, x8, x21, lo
ffffff800811f1b8: d5ffff17  b #0xffffff800811f10c // sugov_update_shared+0x22c
ffffff800811f1bc: f4031faa  mov x20, xzr
ffffff800811f1c0: 35008052  mov w21, #1
ffffff800811f1c4: ea6f40a9  ldp x10, x27, [sp]
ffffff800811f1c8: 570140f9  ldr x23, [x10]
ffffff800811f1cc: 494d40b9  ldr w9, [x10, #0x4c]
ffffff800811f1d0: e83a40b9  ldr w8, [x23, #0x38]
ffffff800811f1d4: 0809480b  add w8, w8, w8, lsr #2
ffffff800811f1d8: 887e089b  mul x8, x20, x8
ffffff800811f1dc: 0109d59a  udiv x1, x8, x21
ffffff800811f1e0: 3f01016b  cmp w9, w1
ffffff800811f1e4: 81000054  b.ne #0xffffff800811f1f4
ffffff800811f1e8: 564940b9  ldr w22, [x10, #0x48]
ffffff800811f1ec: df060031  cmn w22, #1
ffffff800811f1f0: e1060054  b.ne #0xffffff800811f2cc
ffffff800811f1f4: e00317aa  mov x0, x23
ffffff800811f1f8: 414d00b9  str w1, [x10, #0x4c]
ffffff800811f1fc: b58d2994  bl #0xffffff8008b828d0 // cpufreq_driver_resolve_freq+0x0
ffffff800811f200: 482201f0  adrp x8, #0xffffff800a56a000
ffffff800811f204: f71e40b9  ldr w23, [x23, #0x1c]
ffffff800811f208: f603002a  mov w22, w0
ffffff800811f20c: 08194eb9  ldr w8, [x8, #0xe18]
ffffff800811f210: 1f050071  cmp w8, #1
ffffff800811f214: cb050054  b.lt #0xffffff800811f2cc
ffffff800811f218: 88d038d5  mrs x8, tpidr_el1
ffffff800811f21c: a9ff00b0  adrp x9, #0xffffff800a114000
ffffff800811f220: 29a10091  add x9, x9, #0x28
ffffff800811f224: 6a1401d0  adrp x10, #0xffffff800a3ad000
ffffff800811f228: 4a013d91  add x10, x10, #0xf40
ffffff800811f22c: 086969b8  ldr w8, [x8, x9]
ffffff800811f230: 09fd0011  add w9, w8, #0x3f
ffffff800811f234: 1f010071  cmp w8, #0
ffffff800811f238: 29b1881a  csel w9, w9, w8, lt
ffffff800811f23c: 297d0613  asr w9, w9, #6
ffffff800811f240: 49d969f8  ldr x9, [x10, w9, sxtw #3]
ffffff800811f244: 2825c89a  lsr x8, x9, x8
ffffff800811f248: 28040036  tbz w8, #0, #0xffffff800811f2cc
ffffff800811f24c: 681b40b9  ldr w8, [x27, #0x18]
ffffff800811f250: 492201f0  adrp x9, #0xffffff800a56a000
ffffff800811f254: 08050011  add w8, w8, #1
ffffff800811f258: 681b00b9  str w8, [x27, #0x18]
ffffff800811f25c: 391947f9  ldr x25, [x9, #0xe30]
ffffff800811f260: 790100b4  cbz x25, #0xffffff800811f28c
ffffff800811f264: 288741f8  ldr x8, [x25], #0x18
ffffff800811f268: f503162a  mov w21, w22
ffffff800811f26c: 1f2003d5  nop
ffffff800811f270: 20035ff8  ldur x0, [x25, #-0x10]
ffffff800811f274: e103142a  mov w1, w20
ffffff800811f278: e20315aa  mov x2, x21
ffffff800811f27c: e303172a  mov w3, w23
ffffff800811f280: 00013fd6  blr x8
ffffff800811f284: 288741f8  ldr x8, [x25], #0x18
ffffff800811f288: 48ffffb5  cbnz x8, #0xffffff800811f270
ffffff800811f28c: 681b40b9  ldr w8, [x27, #0x18]
ffffff800811f290: 08050071  subs w8, w8, #1
ffffff800811f294: 681b00b9  str w8, [x27, #0x18]
ffffff800811f298: a1010054  b.ne #0xffffff800811f2cc
ffffff800811f29c: 680340f9  ldr x8, [x27]
ffffff800811f2a0: 68010836  tbz w8, #1, #0xffffff800811f2cc
ffffff800811f2a4: 97d13994  bl #0xffffff8008f93900 // preempt_schedule_notrace+0x0
ffffff800811f2a8: 09000014  b #0xffffff800811f2cc // sugov_update_shared+0x3ec
ffffff800811f2ac: 762b40b9  ldr w22, [x27, #0x28]
ffffff800811f2b0: fb0740f9  ldr x27, [sp, #8]
ffffff800811f2b4: 06000014  b #0xffffff800811f2cc // sugov_update_shared+0x3ec
ffffff800811f2b8: 09008012  mov w9, #-1
ffffff800811f2bc: 1fc70339  strb wzr, [x24, #0xf1]
ffffff800811f2c0: 094b00b9  str w9, [x24, #0x48]
ffffff800811f2c4: 75ef0f36  tbz w21, #1, #0xffffff800811f0b0
ffffff800811f2c8: 162940b9  ldr w22, [x8, #0x28]
ffffff800811f2cc: 084b40b9  ldr w8, [x24, #0x48]
ffffff800811f2d0: 1f01166b  cmp w8, w22
ffffff800811f2d4: 01030054  b.ne #0xffffff800811f334
ffffff800811f2d8: 08830091  add x8, x24, #0x20
ffffff800811f2dc: 09014079  ldrh w9, [x8]
ffffff800811f2e0: 29050011  add w9, w9, #1
ffffff800811f2e4: 09fd9f48  stlrh w9, [x8]
ffffff800811f2e8: 681b40b9  ldr w8, [x27, #0x18]
ffffff800811f2ec: 08050071  subs w8, w8, #1
ffffff800811f2f0: 681b00b9  str w8, [x27, #0x18]
ffffff800811f2f4: 61000054  b.ne #0xffffff800811f300
ffffff800811f2f8: 680340f9  ldr x8, [x27]
ffffff800811f2fc: 28090837  tbnz w8, #1, #0xffffff800811f420
ffffff800811f300: 49a800b0  adrp x9, #0xffffff8009628000
ffffff800811f304: a8835ff8  ldur x8, [x29, #-8]
ffffff800811f308: 295144f9  ldr x9, [x9, #0x8a0]
ffffff800811f30c: 3f0108eb  cmp x9, x8
ffffff800811f310: 61090054  b.ne #0xffffff800811f43c
ffffff800811f314: f44f47a9  ldp x20, x19, [sp, #0x70]
ffffff800811f318: f65746a9  ldp x22, x21, [sp, #0x60]
ffffff800811f31c: f85f45a9  ldp x24, x23, [sp, #0x50]
ffffff800811f320: fa6744a9  ldp x26, x25, [sp, #0x40]
ffffff800811f324: fc6f43a9  ldp x28, x27, [sp, #0x30]
ffffff800811f328: fd7b42a9  ldp x29, x30, [sp, #0x20]
ffffff800811f32c: ff030291  add sp, sp, #0x80
ffffff800811f330: c0035fd6  ret
ffffff800811f334: 091740f9  ldr x9, [x24, #0x28]
ffffff800811f338: 1f01166b  cmp w8, w22
ffffff800811f33c: 140340f9  ldr x20, [x24]
ffffff800811f340: 690209cb  sub x9, x19, x9
ffffff800811f344: 82000054  b.hs #0xffffff800811f354
ffffff800811f348: 0a1f40f9  ldr x10, [x24, #0x38]
ffffff800811f34c: 3f010aeb  cmp x9, x10
ffffff800811f350: 4bfcff54  b.lt #0xffffff800811f2d8
ffffff800811f354: 1f01166b  cmp w8, w22
ffffff800811f358: 89000054  b.ls #0xffffff800811f368
ffffff800811f35c: 082340f9  ldr x8, [x24, #0x40]
ffffff800811f360: 3f0108eb  cmp x9, x8
ffffff800811f364: abfbff54  b.lt #0xffffff800811f2d8
ffffff800811f368: 164b00b9  str w22, [x24, #0x48]
ffffff800811f36c: 131700f9  str x19, [x24, #0x28]
ffffff800811f370: 88064539  ldrb w8, [x20, #0x141]
ffffff800811f374: e8000034  cbz w8, #0xffffff800811f390
ffffff800811f378: e00314aa  mov x0, x20
ffffff800811f37c: e103162a  mov w1, w22
ffffff800811f380: 10922994  bl #0xffffff8008b83bc0 // cpufreq_driver_fast_switch+0x0
ffffff800811f384: a0faff34  cbz w0, #0xffffff800811f2d8
ffffff800811f388: 803e00b9  str w0, [x20, #0x3c]
ffffff800811f38c: d3ffff17  b #0xffffff800811f2d8 // sugov_update_shared+0x3f8
ffffff800811f390: e0031f2a  mov w0, wzr
ffffff800811f394: bbf71494  bl #0xffffff800865d280 // cpu_coregroup_mask+0x0
ffffff800811f398: 681401d0  adrp x8, #0xffffff800a3ad000
ffffff800811f39c: 090040b9  ldr w9, [x0]
ffffff800811f3a0: 13008012  mov w19, #-1
ffffff800811f3a4: 741401f0  adrp x20, #0xffffff800a3ae000
ffffff800811f3a8: 08414fb9  ldr w8, [x8, #0xf40]
ffffff800811f3ac: 2801080a  and w8, w9, w8
ffffff800811f3b0: 081d4092  and x8, x8, #0xff
ffffff800811f3b4: e80b00f9  str x8, [sp, #0x10]
ffffff800811f3b8: 1f2003d5  nop
ffffff800811f3bc: 1f2003d5  nop
ffffff800811f3c0: e1430091  add x1, sp, #0x10
ffffff800811f3c4: e003132a  mov w0, w19
ffffff800811f3c8: be6e3994  bl #0xffffff8008f7aec0 // cpumask_next+0x0
ffffff800811f3cc: 887a40b9  ldr w8, [x20, #0x78]
ffffff800811f3d0: 1f00086b  cmp w0, w8
ffffff800811f3d4: a2000054  b.hs #0xffffff800811f3e8
ffffff800811f3d8: f303002a  mov w19, w0
ffffff800811f3dc: 6145ff97  bl #0xffffff80080f0960 // idle_cpu+0x0
ffffff800811f3e0: 00ffff34  cbz w0, #0xffffff800811f3c0
ffffff800811f3e4: 08000014  b #0xffffff800811f404 // sugov_update_shared+0x524
ffffff800811f3e8: e0434039  ldrb w0, [sp, #0x10]
ffffff800811f3ec: 81de1194  bl #0xffffff8008596df0 // __sw_hweight64+0x0
ffffff800811f3f0: c0010034  cbz w0, #0xffffff800811f428
ffffff800811f3f4: e0430091  add x0, sp, #0x10
ffffff800811f3f8: 01018052  mov w1, #8
ffffff800811f3fc: 55ba1194  bl #0xffffff800858dd50 // find_first_bit+0x0
ffffff800811f400: f30300aa  mov x19, x0
ffffff800811f404: b3f6ff37  tbnz w19, #0x1f, #0xffffff800811f2d8
ffffff800811f408: 28008052  mov w8, #1
ffffff800811f40c: 00430191  add x0, x24, #0x50
ffffff800811f410: e103132a  mov w1, w19
ffffff800811f414: 08c30339  strb w8, [x24, #0xf0]
ffffff800811f418: e2ac0294  bl #0xffffff80081ca7a0 // irq_work_queue_on+0x0
ffffff800811f41c: afffff17  b #0xffffff800811f2d8 // sugov_update_shared+0x3f8
ffffff800811f420: 5cce3994  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff800811f424: b7ffff17  b #0xffffff800811f300 // sugov_update_shared+0x420
ffffff800811f428: 28150190  adrp x8, #0xffffff800a3c3000
ffffff800811f42c: 13cd48b9  ldr w19, [x8, #0x8cc]
ffffff800811f430: 7f060031  cmn w19, #1
ffffff800811f434: 81feff54  b.ne #0xffffff800811f404
ffffff800811f438: efffff17  b #0xffffff800811f3f4 // sugov_update_shared+0x514
ffffff800811f43c: 2958fe97  bl #0xffffff80080b54e0 // __stack_chk_fail+0x0
