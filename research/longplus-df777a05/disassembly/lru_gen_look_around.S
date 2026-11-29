// lru_gen_look_around VA=0xffffff8008254d40 Image offset=0x1d4d40
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff8008254d40: ff4303d1  sub sp, sp, #0xd0
ffffff8008254d44: a89e0090  adrp x8, #0xffffff8009628000
ffffff8008254d48: fd7b07a9  stp x29, x30, [sp, #0x70]
ffffff8008254d4c: fdc30191  add x29, sp, #0x70
ffffff8008254d50: fc6f08a9  stp x28, x27, [sp, #0x80]
ffffff8008254d54: fa6709a9  stp x26, x25, [sp, #0x90]
ffffff8008254d58: 290c01b0  adrp x9, #0xffffff800a3d9000
ffffff8008254d5c: 085144f9  ldr x8, [x8, #0x8a0]
ffffff8008254d60: f85f0aa9  stp x24, x23, [sp, #0xa0]
ffffff8008254d64: f6570ba9  stp x22, x21, [sp, #0xb0]
ffffff8008254d68: f44f0ca9  stp x20, x19, [sp, #0xc0]
ffffff8008254d6c: f40300aa  mov x20, x0
ffffff8008254d70: a8831ff8  stur x8, [x29, #-8]
ffffff8008254d74: 080040f9  ldr x8, [x0]
ffffff8008254d78: bf031ff8  stur xzr, [x29, #-0x10]
ffffff8008254d7c: 171d40f9  ldr x23, [x8, #0x38]
ffffff8008254d80: 28a94cb9  ldr w8, [x9, #0xca8]
ffffff8008254d84: 1f050071  cmp w8, #1
ffffff8008254d88: cb000054  b.lt #0xffffff8008254da0
ffffff8008254d8c: 68180190  adrp x8, #0xffffff800a560000
ffffff8008254d90: 08d18fb9  ldrsw x8, [x8, #0xfd0]
ffffff8008254d94: e80e088b  add x8, x23, x8, lsl #3
ffffff8008254d98: 0ead43f9  ldr x14, [x8, #0x758]
ffffff8008254d9c: 03000014  b #0xffffff8008254da8 // lru_gen_look_around+0x68
ffffff8008254da0: 6e1801b0  adrp x14, #0xffffff800a561000
ffffff8008254da4: ce210291  add x14, x14, #0x88
ffffff8008254da8: c9f541f9  ldr x9, [x14, #0x3e8]
ffffff8008254dac: 68180190  adrp x8, #0xffffff800a560000
ffffff8008254db0: 08010a91  add x8, x8, #0x280
ffffff8008254db4: 3f0108eb  cmp x9, x8
ffffff8008254db8: a1410054  b.ne #0xffffff80082555ec
ffffff8008254dbc: cf4140f9  ldr x15, [x14, #0x80]
ffffff8008254dc0: 881640f9  ldr x8, [x20, #0x28]
ffffff8008254dc4: 09014079  ldrh w9, [x8]
ffffff8008254dc8: a9831e78  sturh w9, [x29, #-0x18]
ffffff8008254dcc: 08054079  ldrh w8, [x8, #2]
ffffff8008254dd0: 0901094b  sub w9, w8, w9
ffffff8008254dd4: a8431e78  sturh w8, [x29, #-0x1c]
ffffff8008254dd8: 3f050071  cmp w9, #1
ffffff8008254ddc: ac2c0054  b.gt #0xffffff8008255370
ffffff8008254de0: 89a240a9  ldp x9, x8, [x20, #8]
ffffff8008254de4: ae831df8  stur x14, [x29, #-0x28]
ffffff8008254de8: 2a2540a9  ldp x10, x9, [x9]
ffffff8008254dec: 0ba96b92  and x11, x8, #0xffffffffffe00000
ffffff8008254df0: 0c5140b2  orr x12, x8, #0x1fffff
ffffff8008254df4: 7f010aeb  cmp x11, x10
ffffff8008254df8: 2d0500d1  sub x13, x9, #1
ffffff8008254dfc: 7c818a9a  csel x28, x11, x10, hi
ffffff8008254e00: 6a014891  add x10, x11, #0x200, lsl #12
ffffff8008254e04: 9f010deb  cmp x12, x13
ffffff8008254e08: 5b31899a  csel x27, x10, x9, lo
ffffff8008254e0c: 69031ccb  sub x9, x27, x28
ffffff8008254e10: 3f0141f1  cmp x9, #0x40, lsl #12
ffffff8008254e14: a9010054  b.ls #0xffffff8008254e48
ffffff8008254e18: 09011ccb  sub x9, x8, x28
ffffff8008254e1c: 29fd51d3  lsr x9, x9, #0x11
ffffff8008254e20: 690000b5  cbnz x9, #0xffffff8008254e2c
ffffff8008254e24: 9b034191  add x27, x28, #0x40, lsl #12
ffffff8008254e28: 08000014  b #0xffffff8008254e48 // lru_gen_look_around+0x108
ffffff8008254e2c: 690308cb  sub x9, x27, x8
ffffff8008254e30: 29fd51d3  lsr x9, x9, #0x11
ffffff8008254e34: 690000b5  cbnz x9, #0xffffff8008254e40
ffffff8008254e38: 7c0341d1  sub x28, x27, #0x40, lsl #12
ffffff8008254e3c: 03000014  b #0xffffff8008254e48 // lru_gen_look_around+0x108
ffffff8008254e40: 1c8140d1  sub x28, x8, #0x20, lsl #12
ffffff8008254e44: 1b814091  add x27, x8, #0x20, lsl #12
ffffff8008254e48: 891240f9  ldr x9, [x20, #0x20]
ffffff8008254e4c: ea050012  and w10, w15, #3
ffffff8008254e50: 08011ccb  sub x8, x8, x28
ffffff8008254e54: af031df8  stur x15, [x29, #-0x30]
ffffff8008254e58: 08fd4cd3  lsr x8, x8, #0xc
ffffff8008254e5c: aa031eb8  stur w10, [x29, #-0x20]
ffffff8008254e60: 380d08cb  sub x24, x9, x8, lsl #3
ffffff8008254e64: 2bcbfb97  bl #0xffffff8008147b10 // __rcu_read_lock+0x0
ffffff8008254e68: 9f031beb  cmp x28, x27
ffffff8008254e6c: c10a0054  b.ne #0xffffff8008254fc4
ffffff8008254e70: ed031f2a  mov w13, wzr
ffffff8008254e74: f3031f2a  mov w19, wzr
ffffff8008254e78: f5030d2a  mov w21, w13
ffffff8008254e7c: 2dcbfb97  bl #0xffffff8008147b30 // __rcu_read_unlock+0x0
ffffff8008254e80: e9018052  mov w9, #0xf
ffffff8008254e84: 28003bd5  mrs x8, ctr_el0
ffffff8008254e88: 2a61486a  ands w10, w9, w8, lsr #24
ffffff8008254e8c: 8b008052  mov w11, #4
ffffff8008254e90: 6a21ca1a  lsl w10, w11, w10
ffffff8008254e94: 4b008052  mov w11, #2
ffffff8008254e98: 4a7d0353  lsr w10, w10, #3
ffffff8008254e9c: 5f090071  cmp w10, #2
ffffff8008254ea0: 4a818b1a  csel w10, w10, w11, hi
ffffff8008254ea4: 0b018052  mov w11, #8
ffffff8008254ea8: 5f210071  cmp w10, #8
ffffff8008254eac: 4a318b1a  csel w10, w10, w11, lo
ffffff8008254eb0: 3f61486a  tst w9, w8, lsr #24
ffffff8008254eb4: 68018a1a  csel w8, w11, w10, eq
ffffff8008254eb8: 087d151b  mul w8, w8, w21
ffffff8008254ebc: 1f01136b  cmp w8, w19
ffffff8008254ec0: ab030054  b.lt #0xffffff8008254f34
ffffff8008254ec4: a8277da9  ldp x8, x9, [x29, #-0x30]
ffffff8008254ec8: 08014092  and x8, x8, #1
ffffff8008254ecc: 290d088b  add x9, x9, x8, lsl #3
ffffff8008254ed0: 880e40f9  ldr x8, [x20, #0x18]
ffffff8008254ed4: 34d141f9  ldr x20, [x9, #0x3a0]
ffffff8008254ed8: f40200b4  cbz x20, #0xffffff8008254f34
ffffff8008254edc: 697d90d2  mov x9, #0x83eb
ffffff8008254ee0: a916b0f2  movk x9, #0x80b5, lsl #16
ffffff8008254ee4: c9c8d0f2  movk x9, #0x8646, lsl #32
ffffff8008254ee8: 0939ecf2  movk x9, #0x61c8, lsl #48
ffffff8008254eec: 157d099b  mul x21, x8, x9
ffffff8008254ef0: b3fe62d3  lsr x19, x21, #0x22
ffffff8008254ef4: 683a0653  ubfx w8, w19, #6, #9
ffffff8008254ef8: 885a68f8  ldr x8, [x20, w8, uxtw #3]
ffffff8008254efc: 0825d39a  lsr x8, x8, x19
ffffff8008254f00: 88000037  tbnz w8, #0, #0xffffff8008254f10
ffffff8008254f04: e10314aa  mov x1, x20
ffffff8008254f08: a0c262d3  ubfx x0, x21, #0x22, #0xf
ffffff8008254f0c: 618e3494  bl #0xffffff8008f78890 // set_bit+0x0
ffffff8008254f10: a8fe74d3  lsr x8, x21, #0x34
ffffff8008254f14: 697e0f53  lsr w9, w19, #0xf
ffffff8008254f18: 08217d92  and x8, x8, #0xff8
ffffff8008254f1c: 886a68f8  ldr x8, [x20, x8]
ffffff8008254f20: 0825c99a  lsr x8, x8, x9
ffffff8008254f24: 88000037  tbnz w8, #0, #0xffffff8008254f34
ffffff8008254f28: e10314aa  mov x1, x20
ffffff8008254f2c: 607e4fd3  ubfx x0, x19, #0xf, #0x11
ffffff8008254f30: 588e3494  bl #0xffffff8008f78890 // set_bit+0x0
ffffff8008254f34: 134138d5  mrs x19, sp_el0
ffffff8008254f38: 68ca44f9  ldr x8, [x19, #0x990]
ffffff8008254f3c: a80000b4  cbz x8, #0xffffff8008254f50
ffffff8008254f40: 1b0540f9  ldr x27, [x8, #8]
ffffff8008254f44: 7b0000b4  cbz x27, #0xffffff8008254f50
ffffff8008254f48: fc031f2a  mov w28, wzr
ffffff8008254f4c: 30000014  b #0xffffff800825500c // lru_gen_look_around+0x2cc
ffffff8008254f50: a0035ff8  ldur x0, [x29, #-0x10]
ffffff8008254f54: a7070d94  bl #0xffffff8008596df0 // __sw_hweight64+0x0
ffffff8008254f58: 1f340071  cmp w0, #0xd
ffffff8008254f5c: 4c050054  b.gt #0xffffff8008255004
ffffff8008254f60: a04300d1  sub x0, x29, #0x10
ffffff8008254f64: 01088052  mov w1, #0x40
ffffff8008254f68: 7ae30c94  bl #0xffffff800858dd50 // find_first_bit+0x0
ffffff8008254f6c: f30300aa  mov x19, x0
ffffff8008254f70: 7ffe0071  cmp w19, #0x3f
ffffff8008254f74: ec1f0054  b.gt #0xffffff8008255370
ffffff8008254f78: f4f7dfd2  mov x20, #0xffbf00000000
ffffff8008254f7c: b59e0090  adrp x21, #0xffffff8009628000
ffffff8008254f80: f4fffff2  movk x20, #0xffff, lsl #48
ffffff8008254f84: a8ae44f9  ldr x8, [x21, #0x958]
ffffff8008254f88: 09db73f8  ldr x9, [x24, w19, sxtw #3]
ffffff8008254f8c: 08fd4c93  asr x8, x8, #0xc
ffffff8008254f90: 881a08cb  sub x8, x20, x8, lsl #6
ffffff8008254f94: 29bd4cd3  ubfx x9, x9, #0xc, #0x24
ffffff8008254f98: 0019098b  add x0, x8, x9, lsl #6
ffffff8008254f9c: 25d8ff97  bl #0xffffff800824b030 // activate_page+0x0
ffffff8008254fa0: 68060011  add w8, w19, #1
ffffff8008254fa4: a04300d1  sub x0, x29, #0x10
ffffff8008254fa8: 01088052  mov w1, #0x40
ffffff8008254fac: 027d4093  sxtw x2, w8
ffffff8008254fb0: 30e30c94  bl #0xffffff800858dc70 // find_next_bit+0x0
ffffff8008254fb4: f30300aa  mov x19, x0
ffffff8008254fb8: 7f020171  cmp w19, #0x40
ffffff8008254fbc: 4bfeff54  b.lt #0xffffff8008254f84
ffffff8008254fc0: ec000014  b #0xffffff8008255370 // lru_gen_look_around+0x630
ffffff8008254fc4: eef7dfd2  mov x14, #0xffbf00000000
ffffff8008254fc8: 390080d2  mov x25, #1
ffffff8008254fcc: 121080d2  mov x18, #0x80
ffffff8008254fd0: f3031f2a  mov w19, wzr
ffffff8008254fd4: ed031f2a  mov w13, wzr
ffffff8008254fd8: eefffff2  movk x14, #0xffff, lsl #48
ffffff8008254fdc: 1980e0f2  movk x25, #0x400, lsl #48
ffffff8008254fe0: d60a01d0  adrp x22, #0xffffff800a3ae000
ffffff8008254fe4: 7a180190  adrp x26, #0xffffff800a560000
ffffff8008254fe8: 6f180190  adrp x15, #0xffffff800a560000
ffffff8008254fec: b09e0090  adrp x16, #0xffffff8009628000
ffffff8008254ff0: 71180190  adrp x17, #0xffffff800a560000
ffffff8008254ff4: 1201e0f2  movk x18, #8, lsl #48
ffffff8008254ff8: 20008052  mov w0, #1
ffffff8008254ffc: 0101e0d2  mov x1, #0x8000000000000
ffffff8008255000: f0000014  b #0xffffff80082553c0 // lru_gen_look_around+0x680
ffffff8008255004: fb031faa  mov x27, xzr
ffffff8008255008: 3c008052  mov w28, #1
ffffff800825500c: c1cafb97  bl #0xffffff8008147b10 // __rcu_read_lock+0x0
ffffff8008255010: 280c0190  adrp x8, #0xffffff800a3d9000
ffffff8008255014: 08a94cb9  ldr w8, [x8, #0xca8]
ffffff8008255018: 1f050071  cmp w8, #1
ffffff800825501c: 6b000054  b.lt #0xffffff8008255028
ffffff8008255020: e80243b9  ldr w8, [x23, #0x300]
ffffff8008255024: 481a0035  cbnz w8, #0xffffff800825536c
ffffff8008255028: fc020034  cbz w28, #0xffffff8008255084
ffffff800825502c: df4203d5  msr daifset, #2
ffffff8008255030: 681a40b9  ldr w8, [x19, #0x18]
ffffff8008255034: 08050011  add w8, w8, #1
ffffff8008255038: 681a00b9  str w8, [x19, #0x18]
ffffff800825503c: 68180190  adrp x8, #0xffffff800a561000
ffffff8008255040: 08010291  add x8, x8, #0x80
ffffff8008255044: 110180f9  prfm pstl1strm, [x8]
ffffff8008255048: 09fd5f88  ldaxr w9, [x8]
ffffff800825504c: 2a414011  add w10, w9, #0x10, lsl #12
ffffff8008255050: 0a7d0b88  stxr w11, w10, [x8]
ffffff8008255054: abffff35  cbnz w11, #0xffffff8008255048
ffffff8008255058: 2a41c94a  eor w10, w9, w9, ror #16
ffffff800825505c: ca000034  cbz w10, #0xffffff8008255074
ffffff8008255060: bf2003d5  sevl
ffffff8008255064: 5f2003d5  wfe
ffffff8008255068: 0bfd5f48  ldaxrh w11, [x8]
ffffff800825506c: 6a41494a  eor w10, w11, w9, lsr #16
ffffff8008255070: aaffff35  cbnz w10, #0xffffff8008255064
ffffff8008255074: a8835df8  ldur x8, [x29, #-0x28]
ffffff8008255078: 088140b9  ldr w8, [x8, #0x80]
ffffff800825507c: 08050012  and w8, w8, #3
ffffff8008255080: a8031eb8  stur w8, [x29, #-0x20]
ffffff8008255084: a04300d1  sub x0, x29, #0x10
ffffff8008255088: 01088052  mov w1, #0x40
ffffff800825508c: b3031df8  stur x19, [x29, #-0x30]
ffffff8008255090: 30e30c94  bl #0xffffff800858dd50 // find_first_bit+0x0
ffffff8008255094: 1ffc0071  cmp w0, #0x3f
ffffff8008255098: ec140054  b.gt #0xffffff8008255334
ffffff800825509c: 69830091  add x9, x27, #0x20
ffffff80082550a0: a8035eb8  ldur w8, [x29, #-0x20]
ffffff80082550a4: f9f7dfd2  mov x25, #0xffbf00000000
ffffff80082550a8: 5a088092  mov x26, #-0x43
ffffff80082550ac: f9fffff2  movk x25, #0xffff, lsl #48
ffffff80082550b0: 939e00f0  adrp x19, #0xffffff8009628000
ffffff80082550b4: e91b00f9  str x9, [sp, #0x30]
ffffff80082550b8: fa7ff0f2  movk x26, #0x83ff, lsl #48
ffffff80082550bc: a9835df8  ldur x9, [x29, #-0x28]
ffffff80082550c0: ea03082a  mov w10, w8
ffffff80082550c4: 0800e2d2  mov x8, #0x1000000000000000
ffffff80082550c8: 3600c0d2  mov x22, #0x100000000
ffffff80082550cc: 15f10a8b  add x21, x8, x10, lsl #60
ffffff80082550d0: ea1f00f9  str x10, [sp, #0x38]
ffffff80082550d4: 29e10691  add x9, x9, #0x1b8
ffffff80082550d8: 28150a8b  add x8, x9, x10, lsl #5
ffffff80082550dc: e82702a9  stp x8, x9, [sp, #0x20]
ffffff80082550e0: 20000014  b #0xffffff8008255160 // lru_gen_look_around+0x420
ffffff80082550e4: 4a0140f9  ldr x10, [x10]
ffffff80082550e8: 0c008012  mov w12, #-1
ffffff80082550ec: 6b7b40b9  ldr w11, [x27, #0x78]
ffffff80082550f0: 080140f9  ldr x8, [x8]
ffffff80082550f4: ed1b40f9  ldr x13, [sp, #0x30]
ffffff80082550f8: 8a4d4a4a  eor w10, w12, w10, lsr #19
ffffff80082550fc: ec1f40f9  ldr x12, [sp, #0x38]
ffffff8008255100: 6b050011  add w11, w11, #1
ffffff8008255104: 4a014092  and x10, x10, #1
ffffff8008255108: 08fd7dd3  lsr x8, x8, #0x3d
ffffff800825510c: 4af17dd3  lsl x10, x10, #3
ffffff8008255110: a951298b  add x9, x13, w9, uxtw #4
ffffff8008255114: 08017e92  and x8, x8, #4
ffffff8008255118: 29010a8b  add x9, x9, x10
ffffff800825511c: 6b7b00b9  str w11, [x27, #0x78]
ffffff8008255120: ac110c8b  add x12, x13, x12, lsl #4
ffffff8008255124: 8a010a8b  add x10, x12, x10
ffffff8008255128: 2b6968b8  ldr w11, [x9, x8]
ffffff800825512c: 6b050051  sub w11, w11, #1
ffffff8008255130: 2b6928b8  str w11, [x9, x8]
ffffff8008255134: 496968b8  ldr w9, [x10, x8]
ffffff8008255138: 29050011  add w9, w9, #1
ffffff800825513c: 496928b8  str w9, [x10, x8]
ffffff8008255140: 087c60d3  lsl x8, x0, #0x20
ffffff8008255144: a04300d1  sub x0, x29, #0x10
ffffff8008255148: 0801168b  add x8, x8, x22
ffffff800825514c: 01088052  mov w1, #0x40
ffffff8008255150: 02fd6093  asr x2, x8, #0x20
ffffff8008255154: c7e20c94  bl #0xffffff800858dc70 // find_next_bit+0x0
ffffff8008255158: 1f000171  cmp w0, #0x40
ffffff800825515c: ca0e0054  b.ge #0xffffff8008255334
ffffff8008255160: 68ae44f9  ldr x8, [x19, #0x958]
ffffff8008255164: 09db60f8  ldr x9, [x24, w0, sxtw #3]
ffffff8008255168: 08fd4c93  asr x8, x8, #0xc
ffffff800825516c: 281b08cb  sub x8, x25, x8, lsl #6
ffffff8008255170: 29bd4cd3  ubfx x9, x9, #0xc, #0x24
ffffff8008255174: 0819098b  add x8, x8, x9, lsl #6
ffffff8008255178: 090540f9  ldr x9, [x8, #8]
ffffff800825517c: 890d0037  tbnz w9, #0, #0xffffff800825532c
ffffff8008255180: 091d40f9  ldr x9, [x8, #0x38]
ffffff8008255184: 3f0117eb  cmp x9, x23
ffffff8008255188: c1fdff54  b.ne #0xffffff8008255140
ffffff800825518c: 1f2003d5  nop
ffffff8008255190: 0a0140f9  ldr x10, [x8]
ffffff8008255194: 4b011a8a  and x11, x10, x26
ffffff8008255198: 490944f2  ands x9, x10, #0x7000000000000000
ffffff800825519c: 6b0115aa  orr x11, x11, x21
ffffff80082551a0: 4c017fb2  orr x12, x10, #2
ffffff80082551a4: 8b018b9a  csel x11, x12, x11, eq
ffffff80082551a8: 7f010aeb  cmp x11, x10
ffffff80082551ac: 40010054  b.eq #0xffffff80082551d4
ffffff80082551b0: 110180f9  prfm pstl1strm, [x8]
ffffff80082551b4: 0d7d5fc8  ldxr x13, [x8]
ffffff80082551b8: ac010aca  eor x12, x13, x10
ffffff80082551bc: 8c0000b5  cbnz x12, #0xffffff80082551cc
ffffff80082551c0: 0bfd0cc8  stlxr w12, x11, [x8]
ffffff80082551c4: 8cffff35  cbnz w12, #0xffffff80082551b4
ffffff80082551c8: bf3b03d5  dmb ish
ffffff80082551cc: bf010aeb  cmp x13, x10
ffffff80082551d0: 01feff54  b.ne #0xffffff8008255190
ffffff80082551d4: 2afd7cd3  lsr x10, x9, #0x3c
ffffff80082551d8: 49050051  sub w9, w10, #1
ffffff80082551dc: 5f010071  cmp w10, #0
ffffff80082551e0: aa035eb8  ldur w10, [x29, #-0x20]
ffffff80082551e4: 24114a7a  ccmp w9, w10, #4, ne
ffffff80082551e8: c0faff54  b.eq #0xffffff8008255140
ffffff80082551ec: 0a0540f9  ldr x10, [x8, #8]
ffffff80082551f0: 4b0500d1  sub x11, x10, #1
ffffff80082551f4: 5f010072  tst w10, #1
ffffff80082551f8: 0a018b9a  csel x10, x8, x11, eq
ffffff80082551fc: 5cf70736  tbz w28, #0, #0xffffff80082550e4
ffffff8008255200: 4a0140f9  ldr x10, [x10]
ffffff8008255204: 0b0140f9  ldr x11, [x8]
ffffff8008255208: 28008052  mov w8, #1
ffffff800825520c: 084d6a0a  bic w8, w8, w10, lsr #19
ffffff8008255210: ee2b42a9  ldp x14, x10, [sp, #0x20]
ffffff8008255214: 0c7d7cd3  ubfiz x12, x8, #4, #0x20
ffffff8008255218: 74fd7fd3  lsr x20, x11, #0x3f
ffffff800825521c: 8bf27dd3  lsl x11, x20, #3
ffffff8008255220: 4a15098b  add x10, x10, x9, lsl #5
ffffff8008255224: 4a010c8b  add x10, x10, x12
ffffff8008255228: cc010c8b  add x12, x14, x12
ffffff800825522c: 4d696bf8  ldr x13, [x10, x11]
ffffff8008255230: ad0500d1  sub x13, x13, #1
ffffff8008255234: 4d692bf8  str x13, [x10, x11]
ffffff8008255238: 8a696bf8  ldr x10, [x12, x11]
ffffff800825523c: 4a050091  add x10, x10, #1
ffffff8008255240: 8a692bf8  str x10, [x12, x11]
ffffff8008255244: aa835df8  ldur x10, [x29, #-0x28]
ffffff8008255248: 4b8140b9  ldr w11, [x10, #0x80]
ffffff800825524c: 6a050012  and w10, w11, #3
ffffff8008255250: 5f01096b  cmp w10, w9
ffffff8008255254: 60f7ff54  b.eq #0xffffff8008255140
ffffff8008255258: 6b050051  sub w11, w11, #1
ffffff800825525c: 6b050012  and w11, w11, #3
ffffff8008255260: 7f01096b  cmp w11, w9
ffffff8008255264: e0f6ff54  b.eq #0xffffff8008255140
ffffff8008255268: a9035eb8  ldur w9, [x29, #-0x20]
ffffff800825526c: 5f01096b  cmp w10, w9
ffffff8008255270: 80000054  b.eq #0xffffff8008255280
ffffff8008255274: a9035eb8  ldur w9, [x29, #-0x20]
ffffff8008255278: 7f01096b  cmp w11, w9
ffffff800825527c: 21f6ff54  b.ne #0xffffff8008255140
ffffff8008255280: a9835df8  ldur x9, [x29, #-0x28]
ffffff8008255284: 02008092  mov x2, #-1
ffffff8008255288: fc0f00b9  str w28, [sp, #0xc]
ffffff800825528c: 1c791f53  lsl w28, w8, #1
ffffff8008255290: e00b00f9  str x0, [sp, #0x10]
ffffff8008255294: e1031c2a  mov w1, w28
ffffff8008255298: fc1f00b9  str w28, [sp, #0x1c]
ffffff800825529c: 29f541f9  ldr x9, [x9, #0x3e8]
ffffff80082552a0: e00309aa  mov x0, x9
ffffff80082552a4: e90300f9  str x9, [sp]
ffffff80082552a8: ea500094  bl #0xffffff8008269650 // __mod_node_page_state+0x0
ffffff80082552ac: e90340f9  ldr x9, [sp]
ffffff80082552b0: 08d08052  mov w8, #0x680
ffffff80082552b4: 81030032  orr w1, w28, #1
ffffff80082552b8: 02008092  mov x2, #-1
ffffff80082552bc: 8026a89b  umaddl x0, w20, w8, x9
ffffff80082552c0: c0500094  bl #0xffffff80082695c0 // __mod_zone_page_state+0x0
ffffff80082552c4: bc835df8  ldur x28, [x29, #-0x28]
ffffff80082552c8: e203142a  mov w2, w20
ffffff80082552cc: e11f40b9  ldr w1, [sp, #0x1c]
ffffff80082552d0: 03008012  mov w3, #-1
ffffff80082552d4: e0031caa  mov x0, x28
ffffff80082552d8: e65e0194  bl #0xffffff80082ace70 // mem_cgroup_update_lru_size+0x0
ffffff80082552dc: 80f741f9  ldr x0, [x28, #0x3e8]
ffffff80082552e0: 22008052  mov w2, #1
ffffff80082552e4: fc1f40b9  ldr w28, [sp, #0x1c]
ffffff80082552e8: e00300f9  str x0, [sp]
ffffff80082552ec: 81030032  orr w1, w28, #1
ffffff80082552f0: d8500094  bl #0xffffff8008269650 // __mod_node_page_state+0x0
ffffff80082552f4: e90340f9  ldr x9, [sp]
ffffff80082552f8: 08d08052  mov w8, #0x680
ffffff80082552fc: 810b0011  add w1, w28, #2
ffffff8008255300: 22008052  mov w2, #1
ffffff8008255304: 8026a89b  umaddl x0, w20, w8, x9
ffffff8008255308: ae500094  bl #0xffffff80082695c0 // __mod_zone_page_state+0x0
ffffff800825530c: a0835df8  ldur x0, [x29, #-0x28]
ffffff8008255310: 81030032  orr w1, w28, #1
ffffff8008255314: fc0f40b9  ldr w28, [sp, #0xc]
ffffff8008255318: e203142a  mov w2, w20
ffffff800825531c: 23008052  mov w3, #1
ffffff8008255320: d45e0194  bl #0xffffff80082ace70 // mem_cgroup_update_lru_size+0x0
ffffff8008255324: e00b40f9  ldr x0, [sp, #0x10]
ffffff8008255328: 86ffff17  b #0xffffff8008255140 // lru_gen_look_around+0x400
ffffff800825532c: 280500d1  sub x8, x9, #1
ffffff8008255330: 94ffff17  b #0xffffff8008255180 // lru_gen_look_around+0x440
ffffff8008255334: aa035df8  ldur x10, [x29, #-0x30]
ffffff8008255338: bc010034  cbz w28, #0xffffff800825536c
ffffff800825533c: 68180190  adrp x8, #0xffffff800a561000
ffffff8008255340: 08010291  add x8, x8, #0x80
ffffff8008255344: 09014079  ldrh w9, [x8]
ffffff8008255348: 29050011  add w9, w9, #1
ffffff800825534c: 09fd9f48  stlrh w9, [x8]
ffffff8008255350: ff4203d5  msr daifclr, #2
ffffff8008255354: 481940b9  ldr w8, [x10, #0x18]
ffffff8008255358: 08050071  subs w8, w8, #1
ffffff800825535c: 481900b9  str w8, [x10, #0x18]
ffffff8008255360: 61000054  b.ne #0xffffff800825536c
ffffff8008255364: 480140f9  ldr x8, [x10]
ffffff8008255368: 68140837  tbnz w8, #1, #0xffffff80082555f4
ffffff800825536c: f1c9fb97  bl #0xffffff8008147b30 // __rcu_read_unlock+0x0
ffffff8008255370: 899e00f0  adrp x9, #0xffffff8009628000
ffffff8008255374: a8835ff8  ldur x8, [x29, #-8]
ffffff8008255378: 295144f9  ldr x9, [x9, #0x8a0]
ffffff800825537c: 3f0108eb  cmp x9, x8
ffffff8008255380: e1130054  b.ne #0xffffff80082555fc
ffffff8008255384: f44f4ca9  ldp x20, x19, [sp, #0xc0]
ffffff8008255388: f6574ba9  ldp x22, x21, [sp, #0xb0]
ffffff800825538c: f85f4aa9  ldp x24, x23, [sp, #0xa0]
ffffff8008255390: fa6749a9  ldp x26, x25, [sp, #0x90]
ffffff8008255394: fc6f48a9  ldp x28, x27, [sp, #0x80]
ffffff8008255398: fd7b47a9  ldp x29, x30, [sp, #0x70]
ffffff800825539c: ff430391  add sp, sp, #0xd0
ffffff80082553a0: c0035fd6  ret
ffffff80082553a4: 000021d4  brk #0x800
ffffff80082553a8: 1f2003d5  nop
ffffff80082553ac: 1f2003d5  nop
ffffff80082553b0: 73060011  add w19, w19, #1
ffffff80082553b4: 9c074091  add x28, x28, #1, lsl #12
ffffff80082553b8: 9f031beb  cmp x28, x27
ffffff80082553bc: e0d5ff54  b.eq #0xffffff8008254e78
ffffff80082553c0: 09db73f8  ldr x9, [x24, w19, sxtw #3]
ffffff80082553c4: 737e4093  sxtw x19, w19
ffffff80082553c8: ca6e43f9  ldr x10, [x22, #0x6d8]
ffffff80082553cc: 2801198a  and x8, x9, x25
ffffff80082553d0: 1f0100f1  cmp x8, #0
ffffff80082553d4: 28bd4cd3  ubfx x8, x9, #0xc, #0x24
ffffff80082553d8: 441148fa  ccmp x10, x8, #4, ne
ffffff80082553dc: a0feff54  b.eq #0xffffff80082553b0
ffffff80082553e0: 29fec7b7  tbnz x9, #0x38, #0xffffff80082553a4
ffffff80082553e4: 69fe5736  tbz w9, #0xa, #0xffffff80082553b0
ffffff80082553e8: 49df47f9  ldr x9, [x26, #0xfb8]
ffffff80082553ec: 1f0109eb  cmp x8, x9
ffffff80082553f0: 03feff54  b.lo #0xffffff80082553b0
ffffff80082553f4: eae547f9  ldr x10, [x15, #0xfc8]
ffffff80082553f8: 4901098b  add x9, x10, x9
ffffff80082553fc: 1f0109eb  cmp x8, x9
ffffff8008255400: 82fdff54  b.hs #0xffffff80082553b0
ffffff8008255404: 09ae44f9  ldr x9, [x16, #0x958]
ffffff8008255408: 29fd4c93  asr x9, x9, #0xc
ffffff800825540c: c91909cb  sub x9, x14, x9, lsl #6
ffffff8008255410: 3519088b  add x21, x9, x8, lsl #6
ffffff8008255414: a80640f9  ldr x8, [x21, #8]
ffffff8008255418: 080b0037  tbnz w8, #0, #0xffffff8008255578
ffffff800825541c: 28d24fb9  ldr w8, [x17, #0xfd0]
ffffff8008255420: 88fcff35  cbnz w8, #0xffffff80082553b0
ffffff8008255424: a81e40f9  ldr x8, [x21, #0x38]
ffffff8008255428: 1f0117eb  cmp x8, x23
ffffff800825542c: 21fcff54  b.ne #0xffffff80082553b0
ffffff8008255430: 097b73f8  ldr x9, [x24, x19, lsl #3]
ffffff8008255434: 080f138b  add x8, x24, x19, lsl #3
ffffff8008255438: a9831ef8  stur x9, [x29, #-0x18]
ffffff800825543c: 1f2003d5  nop
ffffff8008255440: ea0309aa  mov x10, x9
ffffff8008255444: 2bf97592  and x11, x9, #0xfffffffffffffbff
ffffff8008255448: 110180f9  prfm pstl1strm, [x8]
ffffff800825544c: 097d5fc8  ldxr x9, [x8]
ffffff8008255450: 2c010aca  eor x12, x9, x10
ffffff8008255454: 6c0000b5  cbnz x12, #0xffffff8008255460
ffffff8008255458: 0b7d0cc8  stxr w12, x11, [x8]
ffffff800825545c: 8cffff35  cbnz w12, #0xffffff800825544c
ffffff8008255460: 3f010aeb  cmp x9, x10
ffffff8008255464: e1feff54  b.ne #0xffffff8008255440
ffffff8008255468: 4afa5736  tbz w10, #0xa, #0xffffff80082553b0
ffffff800825546c: 087b73f8  ldr x8, [x24, x19, lsl #3]
ffffff8008255470: 8800b8b7  tbnz x8, #0x37, #0xffffff8008255480
ffffff8008255474: 0801128a  and x8, x8, x18
ffffff8008255478: 1f0101eb  cmp x8, x1
ffffff800825547c: a1030054  b.ne #0xffffff80082554f0
ffffff8008255480: a90640f9  ldr x9, [x21, #8]
ffffff8008255484: e80315aa  mov x8, x21
ffffff8008255488: 09080037  tbnz w9, #0, #0xffffff8008255588
ffffff800825548c: 080140f9  ldr x8, [x8]
ffffff8008255490: 08031837  tbnz w8, #3, #0xffffff80082554f0
ffffff8008255494: a90640f9  ldr x9, [x21, #8]
ffffff8008255498: e80315aa  mov x8, x21
ffffff800825549c: 29080037  tbnz w9, #0, #0xffffff80082555a0
ffffff80082554a0: 08614039  ldrb w8, [x8, #0x18]
ffffff80082554a4: c8000036  tbz w8, #0, #0xffffff80082554bc
ffffff80082554a8: a90640f9  ldr x9, [x21, #8]
ffffff80082554ac: e80315aa  mov x8, x21
ffffff80082554b0: 09080037  tbnz w9, #0, #0xffffff80082555b0
ffffff80082554b4: 080140f9  ldr x8, [x8]
ffffff80082554b8: 28089837  tbnz w8, #0x13, #0xffffff80082555bc
ffffff80082554bc: e00315aa  mov x0, x21
ffffff80082554c0: ed3b00b9  str w13, [sp, #0x38]
ffffff80082554c4: 77cdff97  bl #0xffffff8008248aa0 // set_page_dirty+0x0
ffffff80082554c8: 121080d2  mov x18, #0x80
ffffff80082554cc: eef7dfd2  mov x14, #0xffbf00000000
ffffff80082554d0: ed3b40b9  ldr w13, [sp, #0x38]
ffffff80082554d4: 0101e0d2  mov x1, #0x8000000000000
ffffff80082554d8: 20008052  mov w0, #1
ffffff80082554dc: 1201e0f2  movk x18, #8, lsl #48
ffffff80082554e0: 511801f0  adrp x17, #0xffffff800a560000
ffffff80082554e4: 909e00f0  adrp x16, #0xffffff8009628000
ffffff80082554e8: 4f1801f0  adrp x15, #0xffffff800a560000
ffffff80082554ec: eefffff2  movk x14, #0xffff, lsl #48
ffffff80082554f0: a80240f9  ldr x8, [x21]
ffffff80082554f4: ad050011  add w13, w13, #1
ffffff80082554f8: 08f97cd3  ubfx x8, x8, #0x3c, #3
ffffff80082554fc: c8010034  cbz w8, #0xffffff8008255534
ffffff8008255500: a9035eb8  ldur w9, [x29, #-0x20]
ffffff8008255504: 08050051  sub w8, w8, #1
ffffff8008255508: 1f01096b  cmp w8, w9
ffffff800825550c: 20f5ff54  b.eq #0xffffff80082553b0
ffffff8008255510: e803136b  negs w8, w19
ffffff8008255514: 69160012  and w9, w19, #0x3f
ffffff8008255518: 08150012  and w8, w8, #0x3f
ffffff800825551c: aa035ff8  ldur x10, [x29, #-0x10]
ffffff8008255520: 2845885a  csneg w8, w9, w8, mi
ffffff8008255524: 0820c89a  lsl x8, x0, x8
ffffff8008255528: 480108aa  orr x8, x10, x8
ffffff800825552c: a8031ff8  stur x8, [x29, #-0x10]
ffffff8008255530: a0ffff17  b #0xffffff80082553b0 // lru_gen_look_around+0x670
ffffff8008255534: ed3b00b9  str w13, [sp, #0x38]
ffffff8008255538: a80640f9  ldr x8, [x21, #8]
ffffff800825553c: e8020037  tbnz w8, #0, #0xffffff8008255598
ffffff8008255540: 20008052  mov w0, #1
ffffff8008255544: e10315aa  mov x1, x21
ffffff8008255548: d28c3494  bl #0xffffff8008f78890 // set_bit+0x0
ffffff800825554c: ed3b40b9  ldr w13, [sp, #0x38]
ffffff8008255550: eef7dfd2  mov x14, #0xffbf00000000
ffffff8008255554: 121080d2  mov x18, #0x80
ffffff8008255558: eefffff2  movk x14, #0xffff, lsl #48
ffffff800825555c: 4f1801f0  adrp x15, #0xffffff800a560000
ffffff8008255560: 909e00f0  adrp x16, #0xffffff8009628000
ffffff8008255564: 511801f0  adrp x17, #0xffffff800a560000
ffffff8008255568: 1201e0f2  movk x18, #8, lsl #48
ffffff800825556c: 20008052  mov w0, #1
ffffff8008255570: 0101e0d2  mov x1, #0x8000000000000
ffffff8008255574: 8fffff17  b #0xffffff80082553b0 // lru_gen_look_around+0x670
ffffff8008255578: 150500d1  sub x21, x8, #1
ffffff800825557c: 28d24fb9  ldr w8, [x17, #0xfd0]
ffffff8008255580: 88f1ff35  cbnz w8, #0xffffff80082553b0
ffffff8008255584: a8ffff17  b #0xffffff8008255424 // lru_gen_look_around+0x6e4
ffffff8008255588: 280500d1  sub x8, x9, #1
ffffff800825558c: 080140f9  ldr x8, [x8]
ffffff8008255590: 28f81f36  tbz w8, #3, #0xffffff8008255494
ffffff8008255594: d7ffff17  b #0xffffff80082554f0 // lru_gen_look_around+0x7b0
ffffff8008255598: 150500d1  sub x21, x8, #1
ffffff800825559c: e9ffff17  b #0xffffff8008255540 // lru_gen_look_around+0x800
ffffff80082555a0: 280500d1  sub x8, x9, #1
ffffff80082555a4: 08614039  ldrb w8, [x8, #0x18]
ffffff80082555a8: 08f80737  tbnz w8, #0, #0xffffff80082554a8
ffffff80082555ac: c4ffff17  b #0xffffff80082554bc // lru_gen_look_around+0x77c
ffffff80082555b0: 280500d1  sub x8, x9, #1
ffffff80082555b4: 080140f9  ldr x8, [x8]
ffffff80082555b8: 28f89f36  tbz w8, #0x13, #0xffffff80082554bc
ffffff80082555bc: a90640f9  ldr x9, [x21, #8]
ffffff80082555c0: e80315aa  mov x8, x21
ffffff80082555c4: c9000037  tbnz w9, #0, #0xffffff80082555dc
ffffff80082555c8: 080140f9  ldr x8, [x8]
ffffff80082555cc: 28f99f36  tbz w8, #0x13, #0xffffff80082554f0
ffffff80082555d0: a80240f9  ldr x8, [x21]
ffffff80082555d4: 48f75737  tbnz w8, #0xa, #0xffffff80082554bc
ffffff80082555d8: c6ffff17  b #0xffffff80082554f0 // lru_gen_look_around+0x7b0
ffffff80082555dc: 280500d1  sub x8, x9, #1
ffffff80082555e0: 080140f9  ldr x8, [x8]
ffffff80082555e4: 68f89f36  tbz w8, #0x13, #0xffffff80082554f0
ffffff80082555e8: faffff17  b #0xffffff80082555d0 // lru_gen_look_around+0x890
ffffff80082555ec: c8f501f9  str x8, [x14, #0x3e8]
ffffff80082555f0: f3fdff17  b #0xffffff8008254dbc // lru_gen_look_around+0x7c
ffffff80082555f4: e7f53494  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff80082555f8: 5dffff17  b #0xffffff800825536c // lru_gen_look_around+0x62c
ffffff80082555fc: b97ff997  bl #0xffffff80080b54e0 // __stack_chk_fail+0x0
