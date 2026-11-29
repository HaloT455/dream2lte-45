// try_to_free_pages VA=0xffffff80082557b0 Image offset=0x1d57b0
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff80082557b0: ff8303d1  sub sp, sp, #0xe0
ffffff80082557b4: 889e00f0  adrp x8, #0xffffff8009628000
ffffff80082557b8: fd7b08a9  stp x29, x30, [sp, #0x80]
ffffff80082557bc: fd030291  add x29, sp, #0x80
ffffff80082557c0: fb4b00f9  str x27, [sp, #0x90]
ffffff80082557c4: fa670aa9  stp x26, x25, [sp, #0xa0]
ffffff80082557c8: 09048052  mov w9, #0x20
ffffff80082557cc: 085144f9  ldr x8, [x8, #0x8a0]
ffffff80082557d0: f85f0ba9  stp x24, x23, [sp, #0xb0]
ffffff80082557d4: 174138d5  mrs x23, sp_el0
ffffff80082557d8: f6570ca9  stp x22, x21, [sp, #0xc0]
ffffff80082557dc: f44f0da9  stp x20, x19, [sp, #0xd0]
ffffff80082557e0: f303012a  mov w19, w1
ffffff80082557e4: a8831ff8  stur x8, [x29, #-8]
ffffff80082557e8: e83640b9  ldr w8, [x23, #0x34]
ffffff80082557ec: e90300f9  str x9, [sp]
ffffff80082557f0: e8239837  tbnz w8, #0x13, #0xffffff8008255c6c
ffffff80082557f4: fa03022a  mov w26, w2
ffffff80082557f8: e8239037  tbnz w8, #0x12, #0xffffff8008255c74
ffffff80082557fc: c92a01d0  adrp x9, #0xffffff800a7af000
ffffff8008255800: 4a0c0012  and w10, w2, #0xf
ffffff8008255804: 5f290071  cmp w10, #0xa
ffffff8008255808: 8b018052  mov w11, #0xc
ffffff800825580c: ea179f1a  cset w10, eq
ffffff8008255810: fa0b00b9  str w26, [sp, #8]
ffffff8008255814: 292146b9  ldr w9, [x9, #0x620]
ffffff8008255818: ff330039  strb wzr, [sp, #0xc]
ffffff800825581c: f31300b9  str w19, [sp, #0x10]
ffffff8008255820: e3ff01a9  stp x3, xzr, [sp, #0x18]
ffffff8008255824: 3f010071  cmp w9, #0
ffffff8008255828: 49008052  mov w9, #2
ffffff800825582c: 2915891a  cinc w9, w9, eq
ffffff8008255830: ffff03a9  stp xzr, xzr, [sp, #0x38]
ffffff8008255834: eb2b0529  stp w11, w10, [sp, #0x28]
ffffff8008255838: ff2700f9  str xzr, [sp, #0x48]
ffffff800825583c: e9630079  strh w9, [sp, #0x30]
ffffff8008255840: 8815a837  tbnz w8, #0x15, #0xffffff8008255af0
ffffff8008255844: e80240f9  ldr x8, [x23]
ffffff8008255848: 68000036  tbz w8, #0, #0xffffff8008255854
ffffff800825584c: e8e66339  ldrb w8, [x23, #0x8f9]
ffffff8008255850: 08150037  tbnz w8, #0, #0xffffff8008255af0
ffffff8008255854: 480f0012  and w8, w26, #0xf
ffffff8008255858: 1f290071  cmp w8, #0xa
ffffff800825585c: f5179f1a  cset w21, eq
ffffff8008255860: e32000b5  cbnz x3, #0xffffff8008255c7c
ffffff8008255864: 090840b9  ldr w9, [x0, #8]
ffffff8008255868: e80300aa  mov x8, x0
ffffff800825586c: 3f01156b  cmp w9, w21
ffffff8008255870: 68200054  b.hi #0xffffff8008255c7c
ffffff8008255874: 160140f9  ldr x22, [x8]
ffffff8008255878: d61300b4  cbz x22, #0xffffff8008255af0
ffffff800825587c: 1f2003d5  nop
ffffff8008255880: d41a40f9  ldr x20, [x22, #0x30]
ffffff8008255884: c90214cb  sub x9, x22, x20
ffffff8008255888: 3f0100f1  cmp x9, #0
ffffff800825588c: 8d020054  b.le #0xffffff80082558dc
ffffff8008255890: 09410091  add x9, x8, #0x10
ffffff8008255894: 030100b5  cbnz x3, #0xffffff80082558b4
ffffff8008255898: 081940b9  ldr w8, [x8, #0x18]
ffffff800825589c: 1f01156b  cmp w8, w21
ffffff80082558a0: a8000054  b.hi #0xffffff80082558b4
ffffff80082558a4: 360140f9  ldr x22, [x9]
ffffff80082558a8: e80309aa  mov x8, x9
ffffff80082558ac: b6feffb5  cbnz x22, #0xffffff8008255880
ffffff80082558b0: 90000014  b #0xffffff8008255af0 // try_to_free_pages+0x340
ffffff80082558b4: f40300aa  mov x20, x0
ffffff80082558b8: e00309aa  mov x0, x9
ffffff80082558bc: e103152a  mov w1, w21
ffffff80082558c0: e20303aa  mov x2, x3
ffffff80082558c4: f60303aa  mov x22, x3
ffffff80082558c8: 324d0094  bl #0xffffff8008268d90 // __next_zones_zonelist+0x0
ffffff80082558cc: e30316aa  mov x3, x22
ffffff80082558d0: e90300aa  mov x9, x0
ffffff80082558d4: e00314aa  mov x0, x20
ffffff80082558d8: f3ffff17  b #0xffffff80082558a4 // try_to_free_pages+0xf4
ffffff80082558dc: 889a4db9  ldr w8, [x20, #0xd98]
ffffff80082558e0: 1f3d0071  cmp w8, #0xf
ffffff80082558e4: 6c100054  b.gt #0xffffff8008255af0
ffffff80082558e8: 882640f9  ldr x8, [x20, #0x48]
ffffff80082558ec: 281000b4  cbz x8, #0xffffff8008255af0
ffffff80082558f0: f80300aa  mov x24, x0
ffffff80082558f4: e00314aa  mov x0, x20
ffffff80082558f8: 36f1ff97  bl #0xffffff8008251dd0 // zone_reclaimable_pages+0x0
ffffff80082558fc: e80300aa  mov x8, x0
ffffff8008255900: e00318aa  mov x0, x24
ffffff8008255904: 680f00b4  cbz x8, #0xffffff8008255af0
ffffff8008255908: 880240f9  ldr x8, [x20]
ffffff800825590c: 890243f9  ldr x9, [x20, #0x600]
ffffff8008255910: 080f00b4  cbz x8, #0xffffff8008255af0
ffffff8008255914: 08fd41d3  lsr x8, x8, #1
ffffff8008255918: 3f0108eb  cmp x9, x8
ffffff800825591c: ac0e0054  b.gt #0xffffff8008255af0
ffffff8008255920: 88b246f9  ldr x8, [x20, #0xd60]
ffffff8008255924: 99823591  add x25, x20, #0xd60
ffffff8008255928: 1f0119eb  cmp x8, x25
ffffff800825592c: 40010054  b.eq #0xffffff8008255954
ffffff8008255930: 88964db9  ldr w8, [x20, #0xd94]
ffffff8008255934: 48000034  cbz w8, #0xffffff800825593c
ffffff8008255938: 9f960db9  str wzr, [x20, #0xd94]
ffffff800825593c: 80623591  add x0, x20, #0xd58
ffffff8008255940: 21008052  mov w1, #1
ffffff8008255944: 22008052  mov w2, #1
ffffff8008255948: e3031faa  mov x3, xzr
ffffff800825594c: e902fb97  bl #0xffffff80081164f0 // __wake_up+0x0
ffffff8008255950: e00318aa  mov x0, x24
ffffff8008255954: f40c00b4  cbz x20, #0xffffff8008255af0
ffffff8008255958: e81a40b9  ldr w8, [x23, #0x18]
ffffff800825595c: 49f600b0  adrp x9, #0xffffff800a11e000
ffffff8008255960: 29e10191  add x9, x9, #0x78
ffffff8008255964: 08050011  add w8, w8, #1
ffffff8008255968: e81a00b9  str w8, [x23, #0x18]
ffffff800825596c: 88d038d5  mrs x8, tpidr_el1
ffffff8008255970: 0801098b  add x8, x8, x9
ffffff8008255974: 0a7d5fc8  ldxr x10, [x8]
ffffff8008255978: 4a050091  add x10, x10, #1
ffffff800825597c: 0a7d09c8  stxr w9, x10, [x8]
ffffff8008255980: a9ffff35  cbnz w9, #0xffffff8008255974
ffffff8008255984: e81a40b9  ldr w8, [x23, #0x18]
ffffff8008255988: 08050071  subs w8, w8, #1
ffffff800825598c: e81a00b9  str w8, [x23, #0x18]
ffffff8008255990: 61000054  b.ne #0xffffff800825599c
ffffff8008255994: e80240f9  ldr x8, [x23]
ffffff8008255998: 48220837  tbnz w8, #1, #0xffffff8008255de0
ffffff800825599c: 889a4db9  ldr w8, [x20, #0xd98]
ffffff80082559a0: 1f3d0071  cmp w8, #0xf
ffffff80082559a4: da043837  tbnz w26, #7, #0xffffff8008255a3c
ffffff80082559a8: cc090054  b.gt #0xffffff8008255ae0
ffffff80082559ac: 882640f9  ldr x8, [x20, #0x48]
ffffff80082559b0: 880900b4  cbz x8, #0xffffff8008255ae0
ffffff80082559b4: e00314aa  mov x0, x20
ffffff80082559b8: 06f1ff97  bl #0xffffff8008251dd0 // zone_reclaimable_pages+0x0
ffffff80082559bc: e80300aa  mov x8, x0
ffffff80082559c0: e00318aa  mov x0, x24
ffffff80082559c4: e80800b4  cbz x8, #0xffffff8008255ae0
ffffff80082559c8: 880240f9  ldr x8, [x20]
ffffff80082559cc: 890243f9  ldr x9, [x20, #0x600]
ffffff80082559d0: 880800b4  cbz x8, #0xffffff8008255ae0
ffffff80082559d4: 08fd41d3  lsr x8, x8, #1
ffffff80082559d8: 3f0108eb  cmp x9, x8
ffffff80082559dc: 2c080054  b.gt #0xffffff8008255ae0
ffffff80082559e0: 280340f9  ldr x8, [x25]
ffffff80082559e4: 1f0119eb  cmp x8, x25
ffffff80082559e8: 20010054  b.eq #0xffffff8008255a0c
ffffff80082559ec: 88964db9  ldr w8, [x20, #0xd94]
ffffff80082559f0: 48000034  cbz w8, #0xffffff80082559f8
ffffff80082559f4: 9f960db9  str wzr, [x20, #0xd94]
ffffff80082559f8: 80623591  add x0, x20, #0xd58
ffffff80082559fc: 21008052  mov w1, #1
ffffff8008255a00: 22008052  mov w2, #1
ffffff8008255a04: e3031faa  mov x3, xzr
ffffff8008255a08: ba02fb97  bl #0xffffff80081164f0 // __wake_up+0x0
ffffff8008255a0c: a0c300d1  sub x0, x29, #0x30
ffffff8008255a10: e1031f2a  mov w1, wzr
ffffff8008255a14: 9b04fb97  bl #0xffffff8008116c80 // init_wait_entry+0x0
ffffff8008255a18: 80c23591  add x0, x20, #0xd70
ffffff8008255a1c: a1c300d1  sub x1, x29, #0x30
ffffff8008255a20: 22008052  mov w2, #1
ffffff8008255a24: b304fb97  bl #0xffffff8008116cf0 // prepare_to_wait_event+0x0
ffffff8008255a28: 889a4db9  ldr w8, [x20, #0xd98]
ffffff8008255a2c: 1f3d0071  cmp w8, #0xf
ffffff8008255a30: 6d140054  b.le #0xffffff8008255cbc
ffffff8008255a34: 80c23591  add x0, x20, #0xd70
ffffff8008255a38: 27000014  b #0xffffff8008255ad4 // try_to_free_pages+0x324
ffffff8008255a3c: 2c050054  b.gt #0xffffff8008255ae0
ffffff8008255a40: 882640f9  ldr x8, [x20, #0x48]
ffffff8008255a44: e80400b4  cbz x8, #0xffffff8008255ae0
ffffff8008255a48: e00314aa  mov x0, x20
ffffff8008255a4c: e1f0ff97  bl #0xffffff8008251dd0 // zone_reclaimable_pages+0x0
ffffff8008255a50: e80300aa  mov x8, x0
ffffff8008255a54: e00318aa  mov x0, x24
ffffff8008255a58: 480400b4  cbz x8, #0xffffff8008255ae0
ffffff8008255a5c: 880240f9  ldr x8, [x20]
ffffff8008255a60: 890243f9  ldr x9, [x20, #0x600]
ffffff8008255a64: e80300b4  cbz x8, #0xffffff8008255ae0
ffffff8008255a68: 08fd41d3  lsr x8, x8, #1
ffffff8008255a6c: 3f0108eb  cmp x9, x8
ffffff8008255a70: 8c030054  b.gt #0xffffff8008255ae0
ffffff8008255a74: 280340f9  ldr x8, [x25]
ffffff8008255a78: 1f0119eb  cmp x8, x25
ffffff8008255a7c: 20010054  b.eq #0xffffff8008255aa0
ffffff8008255a80: 88964db9  ldr w8, [x20, #0xd94]
ffffff8008255a84: 48000034  cbz w8, #0xffffff8008255a8c
ffffff8008255a88: 9f960db9  str wzr, [x20, #0xd94]
ffffff8008255a8c: 80623591  add x0, x20, #0xd58
ffffff8008255a90: 21008052  mov w1, #1
ffffff8008255a94: 22008052  mov w2, #1
ffffff8008255a98: e3031faa  mov x3, xzr
ffffff8008255a9c: 9502fb97  bl #0xffffff80081164f0 // __wake_up+0x0
ffffff8008255aa0: a0c300d1  sub x0, x29, #0x30
ffffff8008255aa4: e1031f2a  mov w1, wzr
ffffff8008255aa8: 7604fb97  bl #0xffffff8008116c80 // init_wait_entry+0x0
ffffff8008255aac: c81a40f9  ldr x8, [x22, #0x30]
ffffff8008255ab0: a1c300d1  sub x1, x29, #0x30
ffffff8008255ab4: 42208052  mov w2, #0x102
ffffff8008255ab8: 00c13591  add x0, x8, #0xd70
ffffff8008255abc: 8d04fb97  bl #0xffffff8008116cf0 // prepare_to_wait_event+0x0
ffffff8008255ac0: 889a4db9  ldr w8, [x20, #0xd98]
ffffff8008255ac4: 1f3d0071  cmp w8, #0xf
ffffff8008255ac8: 6d140054  b.le #0xffffff8008255d54
ffffff8008255acc: c81a40f9  ldr x8, [x22, #0x30]
ffffff8008255ad0: 00c13591  add x0, x8, #0xd70
ffffff8008255ad4: a1c300d1  sub x1, x29, #0x30
ffffff8008255ad8: 3e05fb97  bl #0xffffff8008116fd0 // finish_wait+0x0
ffffff8008255adc: e00318aa  mov x0, x24
ffffff8008255ae0: e80240f9  ldr x8, [x23]
ffffff8008255ae4: 68000036  tbz w8, #0, #0xffffff8008255af0
ffffff8008255ae8: e8e66339  ldrb w8, [x23, #0x8f9]
ffffff8008255aec: c80b0037  tbnz w8, #0, #0xffffff8008255c64
ffffff8008255af0: a81801d0  adrp x8, #0xffffff800a56b000
ffffff8008255af4: f9634079  ldrh w25, [sp, #0x30]
ffffff8008255af8: f40b40b9  ldr w20, [sp, #8]
ffffff8008255afc: f8f500f0  adrp x24, #0xffffff800a114000
ffffff8008255b00: 18a30091  add x24, x24, #0x28
ffffff8008255b04: f52f40b9  ldr w21, [sp, #0x2c]
ffffff8008255b08: 08c947b9  ldr w8, [x8, #0x7c8]
ffffff8008255b0c: d60a0190  adrp x22, #0xffffff800a3ad000
ffffff8008255b10: d6023d91  add x22, x22, #0xf40
ffffff8008255b14: 1f050071  cmp w8, #1
ffffff8008255b18: 4b040054  b.lt #0xffffff8008255ba0
ffffff8008255b1c: e80318aa  mov x8, x24
ffffff8008255b20: 89d038d5  mrs x9, tpidr_el1
ffffff8008255b24: 286968b8  ldr w8, [x9, x8]
ffffff8008255b28: 09fd0011  add w9, w8, #0x3f
ffffff8008255b2c: 1f010071  cmp w8, #0
ffffff8008255b30: 29b1881a  csel w9, w9, w8, lt
ffffff8008255b34: 297d0613  asr w9, w9, #6
ffffff8008255b38: c9da69f8  ldr x9, [x22, w9, sxtw #3]
ffffff8008255b3c: 2825c89a  lsr x8, x9, x8
ffffff8008255b40: 08030036  tbz w8, #0, #0xffffff8008255ba0
ffffff8008255b44: e81a40b9  ldr w8, [x23, #0x18]
ffffff8008255b48: a91801d0  adrp x9, #0xffffff800a56b000
ffffff8008255b4c: fa0300aa  mov x26, x0
ffffff8008255b50: 08050011  add w8, w8, #1
ffffff8008255b54: e81a00b9  str w8, [x23, #0x18]
ffffff8008255b58: 3bf143f9  ldr x27, [x9, #0x7e0]
ffffff8008255b5c: 5b0100b4  cbz x27, #0xffffff8008255b84
ffffff8008255b60: 688741f8  ldr x8, [x27], #0x18
ffffff8008255b64: 60035ff8  ldur x0, [x27, #-0x10]
ffffff8008255b68: 22030012  and w2, w25, #1
ffffff8008255b6c: e103132a  mov w1, w19
ffffff8008255b70: e303142a  mov w3, w20
ffffff8008255b74: e403152a  mov w4, w21
ffffff8008255b78: 00013fd6  blr x8
ffffff8008255b7c: 688741f8  ldr x8, [x27], #0x18
ffffff8008255b80: 28ffffb5  cbnz x8, #0xffffff8008255b64
ffffff8008255b84: e0031aaa  mov x0, x26
ffffff8008255b88: e81a40b9  ldr w8, [x23, #0x18]
ffffff8008255b8c: 08050071  subs w8, w8, #1
ffffff8008255b90: e81a00b9  str w8, [x23, #0x18]
ffffff8008255b94: 61000054  b.ne #0xffffff8008255ba0
ffffff8008255b98: e80240f9  ldr x8, [x23]
ffffff8008255b9c: 68080837  tbnz w8, #1, #0xffffff8008255ca8
ffffff8008255ba0: e1030091  mov x1, sp
ffffff8008255ba4: 93000094  bl #0xffffff8008255df0 // do_try_to_free_pages+0x0
ffffff8008255ba8: a81801d0  adrp x8, #0xffffff800a56b000
ffffff8008255bac: f30300aa  mov x19, x0
ffffff8008255bb0: 084148b9  ldr w8, [x8, #0x840]
ffffff8008255bb4: 1f050071  cmp w8, #1
ffffff8008255bb8: ab030054  b.lt #0xffffff8008255c2c
ffffff8008255bbc: 88d038d5  mrs x8, tpidr_el1
ffffff8008255bc0: 086978b8  ldr w8, [x8, x24]
ffffff8008255bc4: 09fd0011  add w9, w8, #0x3f
ffffff8008255bc8: 1f010071  cmp w8, #0
ffffff8008255bcc: 29b1881a  csel w9, w9, w8, lt
ffffff8008255bd0: 297d0613  asr w9, w9, #6
ffffff8008255bd4: c9da69f8  ldr x9, [x22, w9, sxtw #3]
ffffff8008255bd8: 2825c89a  lsr x8, x9, x8
ffffff8008255bdc: 88020036  tbz w8, #0, #0xffffff8008255c2c
ffffff8008255be0: e81a40b9  ldr w8, [x23, #0x18]
ffffff8008255be4: a91801d0  adrp x9, #0xffffff800a56b000
ffffff8008255be8: 08050011  add w8, w8, #1
ffffff8008255bec: e81a00b9  str w8, [x23, #0x18]
ffffff8008255bf0: 342d44f9  ldr x20, [x9, #0x858]
ffffff8008255bf4: 140100b4  cbz x20, #0xffffff8008255c14
ffffff8008255bf8: 888641f8  ldr x8, [x20], #0x18
ffffff8008255bfc: 1f2003d5  nop
ffffff8008255c00: 80025ff8  ldur x0, [x20, #-0x10]
ffffff8008255c04: e10313aa  mov x1, x19
ffffff8008255c08: 00013fd6  blr x8
ffffff8008255c0c: 888641f8  ldr x8, [x20], #0x18
ffffff8008255c10: 88ffffb5  cbnz x8, #0xffffff8008255c00
ffffff8008255c14: e81a40b9  ldr w8, [x23, #0x18]
ffffff8008255c18: 08050071  subs w8, w8, #1
ffffff8008255c1c: e81a00b9  str w8, [x23, #0x18]
ffffff8008255c20: 61000054  b.ne #0xffffff8008255c2c
ffffff8008255c24: e80240f9  ldr x8, [x23]
ffffff8008255c28: 68040837  tbnz w8, #1, #0xffffff8008255cb4
ffffff8008255c2c: 899e00f0  adrp x9, #0xffffff8009628000
ffffff8008255c30: a8835ff8  ldur x8, [x29, #-8]
ffffff8008255c34: 295144f9  ldr x9, [x9, #0x8a0]
ffffff8008255c38: 3f0108eb  cmp x9, x8
ffffff8008255c3c: 810d0054  b.ne #0xffffff8008255dec
ffffff8008255c40: e00313aa  mov x0, x19
ffffff8008255c44: fb4b40f9  ldr x27, [sp, #0x90]
ffffff8008255c48: f44f4da9  ldp x20, x19, [sp, #0xd0]
ffffff8008255c4c: f6574ca9  ldp x22, x21, [sp, #0xc0]
ffffff8008255c50: f85f4ba9  ldp x24, x23, [sp, #0xb0]
ffffff8008255c54: fa674aa9  ldp x26, x25, [sp, #0xa0]
ffffff8008255c58: fd7b48a9  ldp x29, x30, [sp, #0x80]
ffffff8008255c5c: ff830391  add sp, sp, #0xe0
ffffff8008255c60: c0035fd6  ret
ffffff8008255c64: 33008052  mov w19, #1
ffffff8008255c68: f1ffff17  b #0xffffff8008255c2c // try_to_free_pages+0x47c
ffffff8008255c6c: 5a741812  and w26, w2, #0xffffff3f
ffffff8008255c70: e3feff17  b #0xffffff80082557fc // try_to_free_pages+0x4c
ffffff8008255c74: 5a781812  and w26, w2, #0xffffff7f
ffffff8008255c78: e1feff17  b #0xffffff80082557fc // try_to_free_pages+0x4c
ffffff8008255c7c: e103152a  mov w1, w21
ffffff8008255c80: e20303aa  mov x2, x3
ffffff8008255c84: f40300aa  mov x20, x0
ffffff8008255c88: f60303aa  mov x22, x3
ffffff8008255c8c: 414c0094  bl #0xffffff8008268d90 // __next_zones_zonelist+0x0
ffffff8008255c90: e30316aa  mov x3, x22
ffffff8008255c94: e80300aa  mov x8, x0
ffffff8008255c98: e00314aa  mov x0, x20
ffffff8008255c9c: 160140f9  ldr x22, [x8]
ffffff8008255ca0: 16dfffb5  cbnz x22, #0xffffff8008255880
ffffff8008255ca4: 93ffff17  b #0xffffff8008255af0 // try_to_free_pages+0x340
ffffff8008255ca8: 16f73494  bl #0xffffff8008f93900 // preempt_schedule_notrace+0x0
ffffff8008255cac: e0031aaa  mov x0, x26
ffffff8008255cb0: bcffff17  b #0xffffff8008255ba0 // try_to_free_pages+0x3f0
ffffff8008255cb4: 13f73494  bl #0xffffff8008f93900 // preempt_schedule_notrace+0x0
ffffff8008255cb8: ddffff17  b #0xffffff8008255c2c // try_to_free_pages+0x47c
ffffff8008255cbc: f60300aa  mov x22, x0
ffffff8008255cc0: 551f8052  mov w21, #0xfa
ffffff8008255cc4: 882640f9  ldr x8, [x20, #0x48]
ffffff8008255cc8: 68ebffb4  cbz x8, #0xffffff8008255a34
ffffff8008255ccc: e00314aa  mov x0, x20
ffffff8008255cd0: 40f0ff97  bl #0xffffff8008251dd0 // zone_reclaimable_pages+0x0
ffffff8008255cd4: 00ebffb4  cbz x0, #0xffffff8008255a34
ffffff8008255cd8: 880240f9  ldr x8, [x20]
ffffff8008255cdc: 890243f9  ldr x9, [x20, #0x600]
ffffff8008255ce0: a8eaffb4  cbz x8, #0xffffff8008255a34
ffffff8008255ce4: 08fd41d3  lsr x8, x8, #1
ffffff8008255ce8: 3f0108eb  cmp x9, x8
ffffff8008255cec: 4ceaff54  b.gt #0xffffff8008255a34
ffffff8008255cf0: 280340f9  ldr x8, [x25]
ffffff8008255cf4: 1f0119eb  cmp x8, x25
ffffff8008255cf8: 20010054  b.eq #0xffffff8008255d1c
ffffff8008255cfc: 88964db9  ldr w8, [x20, #0xd94]
ffffff8008255d00: 48000034  cbz w8, #0xffffff8008255d08
ffffff8008255d04: 9f960db9  str wzr, [x20, #0xd94]
ffffff8008255d08: 80623591  add x0, x20, #0xd58
ffffff8008255d0c: 21008052  mov w1, #1
ffffff8008255d10: 22008052  mov w2, #1
ffffff8008255d14: e3031faa  mov x3, xzr
ffffff8008255d18: f601fb97  bl #0xffffff80081164f0 // __wake_up+0x0
ffffff8008255d1c: d5e8ffb4  cbz x21, #0xffffff8008255a34
ffffff8008255d20: f6edffb5  cbnz x22, #0xffffff8008255adc
ffffff8008255d24: e00315aa  mov x0, x21
ffffff8008255d28: ae073594  bl #0xffffff8008f97be0 // schedule_timeout+0x0
ffffff8008255d2c: f50300aa  mov x21, x0
ffffff8008255d30: 80c23591  add x0, x20, #0xd70
ffffff8008255d34: a1c300d1  sub x1, x29, #0x30
ffffff8008255d38: 22008052  mov w2, #1
ffffff8008255d3c: ed03fb97  bl #0xffffff8008116cf0 // prepare_to_wait_event+0x0
ffffff8008255d40: 889a4db9  ldr w8, [x20, #0xd98]
ffffff8008255d44: f60300aa  mov x22, x0
ffffff8008255d48: 1f410071  cmp w8, #0x10
ffffff8008255d4c: cbfbff54  b.lt #0xffffff8008255cc4
ffffff8008255d50: 39ffff17  b #0xffffff8008255a34 // try_to_free_pages+0x284
ffffff8008255d54: f50300aa  mov x21, x0
ffffff8008255d58: 882640f9  ldr x8, [x20, #0x48]
ffffff8008255d5c: 88ebffb4  cbz x8, #0xffffff8008255acc
ffffff8008255d60: e00314aa  mov x0, x20
ffffff8008255d64: 1bf0ff97  bl #0xffffff8008251dd0 // zone_reclaimable_pages+0x0
ffffff8008255d68: 20ebffb4  cbz x0, #0xffffff8008255acc
ffffff8008255d6c: 880240f9  ldr x8, [x20]
ffffff8008255d70: 890243f9  ldr x9, [x20, #0x600]
ffffff8008255d74: c8eaffb4  cbz x8, #0xffffff8008255acc
ffffff8008255d78: 08fd41d3  lsr x8, x8, #1
ffffff8008255d7c: 3f0108eb  cmp x9, x8
ffffff8008255d80: 6ceaff54  b.gt #0xffffff8008255acc
ffffff8008255d84: 280340f9  ldr x8, [x25]
ffffff8008255d88: 1f0119eb  cmp x8, x25
ffffff8008255d8c: 20010054  b.eq #0xffffff8008255db0
ffffff8008255d90: 88964db9  ldr w8, [x20, #0xd94]
ffffff8008255d94: 48000034  cbz w8, #0xffffff8008255d9c
ffffff8008255d98: 9f960db9  str wzr, [x20, #0xd94]
ffffff8008255d9c: 80623591  add x0, x20, #0xd58
ffffff8008255da0: 21008052  mov w1, #1
ffffff8008255da4: 22008052  mov w2, #1
ffffff8008255da8: e3031faa  mov x3, xzr
ffffff8008255dac: d101fb97  bl #0xffffff80081164f0 // __wake_up+0x0
ffffff8008255db0: 75e9ffb5  cbnz x21, #0xffffff8008255adc
ffffff8008255db4: 57f63494  bl #0xffffff8008f93710 // schedule+0x0
ffffff8008255db8: c81a40f9  ldr x8, [x22, #0x30]
ffffff8008255dbc: a1c300d1  sub x1, x29, #0x30
ffffff8008255dc0: 42208052  mov w2, #0x102
ffffff8008255dc4: 00c13591  add x0, x8, #0xd70
ffffff8008255dc8: ca03fb97  bl #0xffffff8008116cf0 // prepare_to_wait_event+0x0
ffffff8008255dcc: 889a4db9  ldr w8, [x20, #0xd98]
ffffff8008255dd0: f50300aa  mov x21, x0
ffffff8008255dd4: 1f410071  cmp w8, #0x10
ffffff8008255dd8: 0bfcff54  b.lt #0xffffff8008255d58
ffffff8008255ddc: 3cffff17  b #0xffffff8008255acc // try_to_free_pages+0x31c
ffffff8008255de0: ecf33494  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff8008255de4: e00318aa  mov x0, x24
ffffff8008255de8: edfeff17  b #0xffffff800825599c // try_to_free_pages+0x1ec
ffffff8008255dec: bd7df997  bl #0xffffff80080b54e0 // __stack_chk_fail+0x0
