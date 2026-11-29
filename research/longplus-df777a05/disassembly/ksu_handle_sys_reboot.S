// ksu_handle_sys_reboot VA=0xffffff8008caed50 Image offset=0xc2ed50
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff8008caed50: ffc303d1  sub sp, sp, #0xf0
ffffff8008caed54: c84b00d0  adrp x8, #0xffffff8009628000
ffffff8008caed58: fd7b0ba9  stp x29, x30, [sp, #0xb0]
ffffff8008caed5c: fdc30291  add x29, sp, #0xb0
ffffff8008caed60: e9dd9752  mov w9, #0xbeef
ffffff8008caed64: a9d5bb72  movk w9, #0xdead, lsl #16
ffffff8008caed68: f76300f9  str x23, [sp, #0xc0]
ffffff8008caed6c: 085144f9  ldr x8, [x8, #0x8a0]
ffffff8008caed70: 1f00096b  cmp w0, w9
ffffff8008caed74: f6570da9  stp x22, x21, [sp, #0xd0]
ffffff8008caed78: f44f0ea9  stp x20, x19, [sp, #0xe0]
ffffff8008caed7c: a8831ff8  stur x8, [x29, #-8]
ffffff8008caed80: 41080054  b.ne #0xffffff8008caee88
ffffff8008caed84: c8579752  mov w8, #0xbabe
ffffff8008caed88: c85fb972  movk w8, #0xcafe, lsl #16
ffffff8008caed8c: 3f00086b  cmp w1, w8
ffffff8008caed90: 00040054  b.eq #0xffffff8008caee10
ffffff8008caed94: 485f9f52  mov w8, #0xfafa
ffffff8008caed98: 485fbf72  movk w8, #0xfafa, lsl #16
ffffff8008caed9c: 3f00086b  cmp w1, w8
ffffff8008caeda0: c1080054  b.ne #0xffffff8008caeeb8
ffffff8008caeda4: 084138d5  mrs x8, sp_el0
ffffff8008caeda8: 084544f9  ldr x8, [x8, #0x888]
ffffff8008caedac: 080540b9  ldr w8, [x8, #4]
ffffff8008caedb0: c8060035  cbnz w8, #0xffffff8008caee88
ffffff8008caedb4: e8b38a52  mov w8, #0x559f
ffffff8008caedb8: a800a072  movk w8, #5, lsl #16
ffffff8008caedbc: 5f00086b  cmp w2, w8
ffffff8008caedc0: ec290054  b.gt #0xffffff8008caf2fc
ffffff8008caedc4: 08ae8a52  mov w8, #0x5570
ffffff8008caedc8: a800a072  movk w8, #5, lsl #16
ffffff8008caedcc: 5f00086b  cmp w2, w8
ffffff8008caedd0: cc2b0054  b.gt #0xffffff8008caf348
ffffff8008caedd4: 08ac8a52  mov w8, #0x5560
ffffff8008caedd8: a800a072  movk w8, #5, lsl #16
ffffff8008caeddc: 5f00086b  cmp w2, w8
ffffff8008caede0: 6c2e0054  b.gt #0xffffff8008caf3ac
ffffff8008caede4: 08aa8a52  mov w8, #0x5550
ffffff8008caede8: a800a072  movk w8, #5, lsl #16
ffffff8008caedec: 5f00086b  cmp w2, w8
ffffff8008caedf0: 60330054  b.eq #0xffffff8008caf45c
ffffff8008caedf4: 68aa8a52  mov w8, #0x5553
ffffff8008caedf8: a800a072  movk w8, #5, lsl #16
ffffff8008caedfc: 5f00086b  cmp w2, w8
ffffff8008caee00: 41040054  b.ne #0xffffff8008caee88
ffffff8008caee04: e00303aa  mov x0, x3
ffffff8008caee08: fa8ed997  bl #0xffffff80083129f0 // susfs_add_sus_path_loop+0x0
ffffff8008caee0c: 1f000014  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caee10: e0031faa  mov x0, xzr
ffffff8008caee14: f30303aa  mov x19, x3
ffffff8008caee18: 7effff97  bl #0xffffff8008caec10 // ksu_install_fd_with_permissions+0x0
ffffff8008caee1c: 680240f9  ldr x8, [x19]
ffffff8008caee20: 134138d5  mrs x19, sp_el0
ffffff8008caee24: 6a0640f9  ldr x10, [x19, #8]
ffffff8008caee28: a0031bb8  stur w0, [x29, #-0x50]
ffffff8008caee2c: 09dd78d3  lsl x9, x8, #8
ffffff8008caee30: 0921898a  and x9, x8, x9, asr #8
ffffff8008caee34: eb0309aa  mov x11, x9
ffffff8008caee38: 6b1100b1  adds x11, x11, #4
ffffff8008caee3c: ea838a9a  csel x10, xzr, x10, hi
ffffff8008caee40: 6b319fda  csinv x11, x11, xzr, lo
ffffff8008caee44: 7f010afa  sbcs xzr, x11, x10
ffffff8008caee48: eb879f9a  cset x11, ls
ffffff8008caee4c: 2b0100b4  cbz x11, #0xffffff8008caee70
ffffff8008caee50: a14301d1  sub x1, x29, #0x50
ffffff8008caee54: 82008052  mov w2, #4
ffffff8008caee58: 6a0640f9  ldr x10, [x19, #8]
ffffff8008caee5c: 3f012aea  bics xzr, x9, x10
ffffff8008caee60: 00019f9a  csel x0, x8, xzr, eq
ffffff8008caee64: 9f2203d5  csdb
ffffff8008caee68: a6280b94  bl #0xffffff8008f79100 // __arch_copy_to_user+0x0
ffffff8008caee6c: e00000b4  cbz x0, #0xffffff8008caee88
ffffff8008caee70: c04800f0  adrp x0, #0xffffff80095c9000
ffffff8008caee74: 00241391  add x0, x0, #0x4c9
ffffff8008caee78: aa1ed297  bl #0xffffff8008136920 // printk+0x0
ffffff8008caee7c: 605a44f9  ldr x0, [x19, #0x8b0]
ffffff8008caee80: a1035bb8  ldur w1, [x29, #-0x50]
ffffff8008caee84: d709d997  bl #0xffffff80082f15e0 // __close_fd+0x0
ffffff8008caee88: c94b00d0  adrp x9, #0xffffff8009628000
ffffff8008caee8c: a8835ff8  ldur x8, [x29, #-8]
ffffff8008caee90: 295144f9  ldr x9, [x9, #0x8a0]
ffffff8008caee94: 3f0108eb  cmp x9, x8
ffffff8008caee98: 21310054  b.ne #0xffffff8008caf4bc
ffffff8008caee9c: f44f4ea9  ldp x20, x19, [sp, #0xe0]
ffffff8008caeea0: e0031f2a  mov w0, wzr
ffffff8008caeea4: f6574da9  ldp x22, x21, [sp, #0xd0]
ffffff8008caeea8: f76340f9  ldr x23, [sp, #0xc0]
ffffff8008caeeac: fd7b4ba9  ldp x29, x30, [sp, #0xb0]
ffffff8008caeeb0: ffc30391  add sp, sp, #0xf0
ffffff8008caeeb4: c0035fd6  ret
ffffff8008caeeb8: 600040f9  ldr x0, [x3]
ffffff8008caeebc: 48e38452  mov w8, #0x271a
ffffff8008caeec0: 3f00086b  cmp w1, w8
ffffff8008caeec4: e00b00f9  str x0, [sp, #0x10]
ffffff8008caeec8: ec030054  b.gt #0xffffff8008caef44
ffffff8008caeecc: c8e28452  mov w8, #0x2716
ffffff8008caeed0: 3f00086b  cmp w1, w8
ffffff8008caeed4: 00190054  b.eq #0xffffff8008caf1f4
ffffff8008caeed8: 48e38452  mov w8, #0x271a
ffffff8008caeedc: 3f00086b  cmp w1, w8
ffffff8008caeee0: 41fdff54  b.ne #0xffffff8008caee88
ffffff8008caeee4: 134138d5  mrs x19, sp_el0
ffffff8008caeee8: 684644f9  ldr x8, [x19, #0x888]
ffffff8008caeeec: 080540b9  ldr w8, [x8, #4]
ffffff8008caeef0: c8fcff35  cbnz w8, #0xffffff8008caee88
ffffff8008caeef4: f40303aa  mov x20, x3
ffffff8008caeef8: 3accff97  bl #0xffffff8008ca1fe0 // send_sulog_dump+0x0
ffffff8008caeefc: 60fcff35  cbnz w0, #0xffffff8008caee88
ffffff8008caef00: e80314aa  mov x8, x20
ffffff8008caef04: 6a0640f9  ldr x10, [x19, #8]
ffffff8008caef08: 880240f9  ldr x8, [x20]
ffffff8008caef0c: 09dd78d3  lsl x9, x8, #8
ffffff8008caef10: 0921898a  and x9, x8, x9, asr #8
ffffff8008caef14: eb0309aa  mov x11, x9
ffffff8008caef18: 6b2100b1  adds x11, x11, #8
ffffff8008caef1c: ea838a9a  csel x10, xzr, x10, hi
ffffff8008caef20: 6b319fda  csinv x11, x11, xzr, lo
ffffff8008caef24: 7f010afa  sbcs xzr, x11, x10
ffffff8008caef28: eb879f9a  cset x11, ls
ffffff8008caef2c: ebfaffb4  cbz x11, #0xffffff8008caee88
ffffff8008caef30: 6a0640f9  ldr x10, [x19, #8]
ffffff8008caef34: 3f012aea  bics xzr, x9, x10
ffffff8008caef38: 00019f9a  csel x0, x8, xzr, eq
ffffff8008caef3c: 9f2203d5  csdb
ffffff8008caef40: eb000014  b #0xffffff8008caf2ec // ksu_handle_sys_reboot+0x59c
ffffff8008caef44: 68e38452  mov w8, #0x271b
ffffff8008caef48: 3f00086b  cmp w1, w8
ffffff8008caef4c: a0190054  b.eq #0xffffff8008caf280
ffffff8008caef50: 88e38452  mov w8, #0x271c
ffffff8008caef54: 3f00086b  cmp w1, w8
ffffff8008caef58: 81f9ff54  b.ne #0xffffff8008caee88
ffffff8008caef5c: 154138d5  mrs x21, sp_el0
ffffff8008caef60: a84644f9  ldr x8, [x21, #0x888]
ffffff8008caef64: 080540b9  ldr w8, [x8, #4]
ffffff8008caef68: 08f9ff35  cbnz w8, #0xffffff8008caee88
ffffff8008caef6c: c04500f0  adrp x0, #0xffffff8009569000
ffffff8008caef70: 00783491  add x0, x0, #0xd1e
ffffff8008caef74: e10303aa  mov x1, x3
ffffff8008caef78: ff7f00a9  stp xzr, xzr, [sp]
ffffff8008caef7c: f30303aa  mov x19, x3
ffffff8008caef80: 681ed297  bl #0xffffff8008136920 // printk+0x0
ffffff8008caef84: 680240f9  ldr x8, [x19]
ffffff8008caef88: aa0640f9  ldr x10, [x21, #8]
ffffff8008caef8c: 09dd78d3  lsl x9, x8, #8
ffffff8008caef90: 0921898a  and x9, x8, x9, asr #8
ffffff8008caef94: eb0309aa  mov x11, x9
ffffff8008caef98: 6b2100b1  adds x11, x11, #8
ffffff8008caef9c: ea838a9a  csel x10, xzr, x10, hi
ffffff8008caefa0: 6b319fda  csinv x11, x11, xzr, lo
ffffff8008caefa4: 7f010afa  sbcs xzr, x11, x10
ffffff8008caefa8: eb879f9a  cset x11, ls
ffffff8008caefac: ebf6ffb4  cbz x11, #0xffffff8008caee88
ffffff8008caefb0: e0230091  add x0, sp, #8
ffffff8008caefb4: 02018052  mov w2, #8
ffffff8008caefb8: aa0640f9  ldr x10, [x21, #8]
ffffff8008caefbc: 3f012aea  bics xzr, x9, x10
ffffff8008caefc0: 01019f9a  csel x1, x8, xzr, eq
ffffff8008caefc4: 9f2203d5  csdb
ffffff8008caefc8: f60313aa  mov x22, x19
ffffff8008caefcc: ad260b94  bl #0xffffff8008f78a80 // __arch_copy_from_user+0x0
ffffff8008caefd0: c0f5ffb5  cbnz x0, #0xffffff8008caee88
ffffff8008caefd4: e10740f9  ldr x1, [sp, #8]
ffffff8008caefd8: 004a00d0  adrp x0, #0xffffff80095f0000
ffffff8008caefdc: 00683291  add x0, x0, #0xc9a
ffffff8008caefe0: 501ed297  bl #0xffffff8008136920 // printk+0x0
ffffff8008caefe4: e80740f9  ldr x8, [sp, #8]
ffffff8008caefe8: aa0640f9  ldr x10, [x21, #8]
ffffff8008caefec: 09dd78d3  lsl x9, x8, #8
ffffff8008caeff0: 0921898a  and x9, x8, x9, asr #8
ffffff8008caeff4: eb0309aa  mov x11, x9
ffffff8008caeff8: 6b2100b1  adds x11, x11, #8
ffffff8008caeffc: ea838a9a  csel x10, xzr, x10, hi
ffffff8008caf000: 6b319fda  csinv x11, x11, xzr, lo
ffffff8008caf004: 7f010afa  sbcs xzr, x11, x10
ffffff8008caf008: eb879f9a  cset x11, ls
ffffff8008caf00c: ebf3ffb4  cbz x11, #0xffffff8008caee88
ffffff8008caf010: e0030091  mov x0, sp
ffffff8008caf014: 02018052  mov w2, #8
ffffff8008caf018: aa0640f9  ldr x10, [x21, #8]
ffffff8008caf01c: 3f012aea  bics xzr, x9, x10
ffffff8008caf020: 01019f9a  csel x1, x8, xzr, eq
ffffff8008caf024: 9f2203d5  csdb
ffffff8008caf028: 96260b94  bl #0xffffff8008f78a80 // __arch_copy_from_user+0x0
ffffff8008caf02c: e0f2ffb5  cbnz x0, #0xffffff8008caee88
ffffff8008caf030: e10340f9  ldr x1, [sp]
ffffff8008caf034: 603f00b0  adrp x0, #0xffffff800949c000
ffffff8008caf038: 00e02291  add x0, x0, #0x8b8
ffffff8008caf03c: 391ed297  bl #0xffffff8008136920 // printk+0x0
ffffff8008caf040: e10340f9  ldr x1, [sp]
ffffff8008caf044: a04301d1  sub x0, x29, #0x50
ffffff8008caf048: 22088052  mov w2, #0x41
ffffff8008caf04c: 4552e497  bl #0xffffff80085c3960 // strncpy_from_user+0x0
ffffff8008caf050: c0f1ffb7  tbnz x0, #0x3f, #0xffffff8008caee88
ffffff8008caf054: f30340f9  ldr x19, [sp]
ffffff8008caf058: a04301d1  sub x0, x29, #0x50
ffffff8008caf05c: bf031f38  sturb wzr, [x29, #-0x10]
ffffff8008caf060: 582b0b94  bl #0xffffff8008f79dc0 // __pi_strlen+0x0
ffffff8008caf064: 6802008b  add x8, x19, x0
ffffff8008caf068: e0630091  add x0, sp, #0x18
ffffff8008caf06c: 01050091  add x1, x8, #1
ffffff8008caf070: 22088052  mov w2, #0x41
ffffff8008caf074: 3b52e497  bl #0xffffff80085c3960 // strncpy_from_user+0x0
ffffff8008caf078: 80f0ffb7  tbnz x0, #0x3f, #0xffffff8008caee88
ffffff8008caf07c: 881801d0  adrp x8, #0xffffff800afc1000
ffffff8008caf080: ff630139  strb wzr, [sp, #0x58]
ffffff8008caf084: 08a14839  ldrb w8, [x8, #0x228]
ffffff8008caf088: 88020035  cbnz w8, #0xffffff8008caf0d8
ffffff8008caf08c: a85e44f9  ldr x8, [x21, #0x8b8]
ffffff8008caf090: 931801d0  adrp x19, #0xffffff800afc1000
ffffff8008caf094: 73a20891  add x19, x19, #0x228
ffffff8008caf098: 22088052  mov w2, #0x41
ffffff8008caf09c: e00313aa  mov x0, x19
ffffff8008caf0a0: 170540f9  ldr x23, [x8, #8]
ffffff8008caf0a4: e11a0291  add x1, x23, #0x86
ffffff8008caf0a8: 2e6c0b94  bl #0xffffff8008f8a160 // strscpy+0x0
ffffff8008caf0ac: 941801d0  adrp x20, #0xffffff800afc1000
ffffff8008caf0b0: 94a60991  add x20, x20, #0x269
ffffff8008caf0b4: e11e0391  add x1, x23, #0xc7
ffffff8008caf0b8: e00314aa  mov x0, x20
ffffff8008caf0bc: 22088052  mov w2, #0x41
ffffff8008caf0c0: 286c0b94  bl #0xffffff8008f8a160 // strscpy+0x0
ffffff8008caf0c4: a04600d0  adrp x0, #0xffffff8009585000
ffffff8008caf0c8: 00543091  add x0, x0, #0xc15
ffffff8008caf0cc: e10313aa  mov x1, x19
ffffff8008caf0d0: e20314aa  mov x2, x20
ffffff8008caf0d4: 131ed297  bl #0xffffff8008136920 // printk+0x0
ffffff8008caf0d8: 88ac8cd2  mov x8, #0x6564
ffffff8008caf0dc: a9035bf8  ldur x9, [x29, #-0x50]
ffffff8008caf0e0: c82cacf2  movk x8, #0x6166, lsl #16
ffffff8008caf0e4: a88ecdf2  movk x8, #0x6c75, lsl #32
ffffff8008caf0e8: 880ee0f2  movk x8, #0x74, lsl #48
ffffff8008caf0ec: 3f0108eb  cmp x9, x8
ffffff8008caf0f0: 80000054  b.eq #0xffffff8008caf100
ffffff8008caf0f4: e90f40f9  ldr x9, [sp, #0x18]
ffffff8008caf0f8: 3f0108eb  cmp x9, x8
ffffff8008caf0fc: 21030054  b.ne #0xffffff8008caf160
ffffff8008caf100: 881801d0  adrp x8, #0xffffff800afc1000
ffffff8008caf104: 08a10891  add x8, x8, #0x228
ffffff8008caf108: 092943a9  ldp x9, x10, [x8, #0x30]
ffffff8008caf10c: 0b014139  ldrb w11, [x8, #0x40]
ffffff8008caf110: 0c3541a9  ldp x12, x13, [x8, #0x10]
ffffff8008caf114: a92b3ea9  stp x9, x10, [x29, #-0x20]
ffffff8008caf118: ab031f38  sturb w11, [x29, #-0x10]
ffffff8008caf11c: 0a2542a9  ldp x10, x9, [x8, #0x20]
ffffff8008caf120: 082d40a9  ldp x8, x11, [x8]
ffffff8008caf124: aa273da9  stp x10, x9, [x29, #-0x30]
ffffff8008caf128: ac373ca9  stp x12, x13, [x29, #-0x40]
ffffff8008caf12c: a82f3ba9  stp x8, x11, [x29, #-0x50]
ffffff8008caf130: 881801d0  adrp x8, #0xffffff800afc1000
ffffff8008caf134: 08a50991  add x8, x8, #0x269
ffffff8008caf138: 092943a9  ldp x9, x10, [x8, #0x30]
ffffff8008caf13c: 0b014139  ldrb w11, [x8, #0x40]
ffffff8008caf140: 0c3541a9  ldp x12, x13, [x8, #0x10]
ffffff8008caf144: e9ab04a9  stp x9, x10, [sp, #0x48]
ffffff8008caf148: eb630139  strb w11, [sp, #0x58]
ffffff8008caf14c: 0a2542a9  ldp x10, x9, [x8, #0x20]
ffffff8008caf150: 082d40a9  ldp x8, x11, [x8]
ffffff8008caf154: ecb702a9  stp x12, x13, [sp, #0x28]
ffffff8008caf158: eaa703a9  stp x10, x9, [sp, #0x38]
ffffff8008caf15c: e8af01a9  stp x8, x11, [sp, #0x18]
ffffff8008caf160: 204900f0  adrp x0, #0xffffff80095d6000
ffffff8008caf164: 00881891  add x0, x0, #0x622
ffffff8008caf168: a14301d1  sub x1, x29, #0x50
ffffff8008caf16c: e2630091  add x2, sp, #0x18
ffffff8008caf170: ec1dd297  bl #0xffffff8008136920 // printk+0x0
ffffff8008caf174: a85e44f9  ldr x8, [x21, #0x8b8]
ffffff8008caf178: d3b800f0  adrp x19, #0xffffff800a3ca000
ffffff8008caf17c: 73820091  add x19, x19, #0x20
ffffff8008caf180: e00313aa  mov x0, x19
ffffff8008caf184: 140540f9  ldr x20, [x8, #8]
ffffff8008caf188: 5e9d0b94  bl #0xffffff8008f96700 // down_write+0x0
ffffff8008caf18c: 801a0291  add x0, x20, #0x86
ffffff8008caf190: a14301d1  sub x1, x29, #0x50
ffffff8008caf194: 22088052  mov w2, #0x41
ffffff8008caf198: f26b0b94  bl #0xffffff8008f8a160 // strscpy+0x0
ffffff8008caf19c: 801e0391  add x0, x20, #0xc7
ffffff8008caf1a0: e1630091  add x1, sp, #0x18
ffffff8008caf1a4: 22088052  mov w2, #0x41
ffffff8008caf1a8: ee6b0b94  bl #0xffffff8008f8a160 // strscpy+0x0
ffffff8008caf1ac: e00313aa  mov x0, x19
ffffff8008caf1b0: 8cfbd197  bl #0xffffff800812dfe0 // up_write+0x0
ffffff8008caf1b4: c80240f9  ldr x8, [x22]
ffffff8008caf1b8: aa0640f9  ldr x10, [x21, #8]
ffffff8008caf1bc: 09dd78d3  lsl x9, x8, #8
ffffff8008caf1c0: 0921898a  and x9, x8, x9, asr #8
ffffff8008caf1c4: eb0309aa  mov x11, x9
ffffff8008caf1c8: 6b2100b1  adds x11, x11, #8
ffffff8008caf1cc: ea838a9a  csel x10, xzr, x10, hi
ffffff8008caf1d0: 6b319fda  csinv x11, x11, xzr, lo
ffffff8008caf1d4: 7f010afa  sbcs xzr, x11, x10
ffffff8008caf1d8: eb879f9a  cset x11, ls
ffffff8008caf1dc: 6be5ffb4  cbz x11, #0xffffff8008caee88
ffffff8008caf1e0: aa0640f9  ldr x10, [x21, #8]
ffffff8008caf1e4: 3f012aea  bics xzr, x9, x10
ffffff8008caf1e8: 00019f9a  csel x0, x8, xzr, eq
ffffff8008caf1ec: 9f2203d5  csdb
ffffff8008caf1f0: 3f000014  b #0xffffff8008caf2ec // ksu_handle_sys_reboot+0x59c
ffffff8008caf1f4: 134138d5  mrs x19, sp_el0
ffffff8008caf1f8: 684644f9  ldr x8, [x19, #0x888]
ffffff8008caf1fc: 080540b9  ldr w8, [x8, #4]
ffffff8008caf200: 48e4ff35  cbnz w8, #0xffffff8008caee88
ffffff8008caf204: c04200f0  adrp x0, #0xffffff800950a000
ffffff8008caf208: 00001b91  add x0, x0, #0x6c0
ffffff8008caf20c: e103022a  mov w1, w2
ffffff8008caf210: f40303aa  mov x20, x3
ffffff8008caf214: f503022a  mov w21, w2
ffffff8008caf218: c21dd297  bl #0xffffff8008136920 // printk+0x0
ffffff8008caf21c: 08c40090  adrp x8, #0xffffff800a52f000
ffffff8008caf220: 6a0640f9  ldr x10, [x19, #8]
ffffff8008caf224: 156900b9  str w21, [x8, #0x68]
ffffff8008caf228: 880240f9  ldr x8, [x20]
ffffff8008caf22c: 09dd78d3  lsl x9, x8, #8
ffffff8008caf230: 0921898a  and x9, x8, x9, asr #8
ffffff8008caf234: eb0309aa  mov x11, x9
ffffff8008caf238: 6b2100b1  adds x11, x11, #8
ffffff8008caf23c: ea838a9a  csel x10, xzr, x10, hi
ffffff8008caf240: 6b319fda  csinv x11, x11, xzr, lo
ffffff8008caf244: 7f010afa  sbcs xzr, x11, x10
ffffff8008caf248: eb879f9a  cset x11, ls
ffffff8008caf24c: 2b0100b4  cbz x11, #0xffffff8008caf270
ffffff8008caf250: e1430091  add x1, sp, #0x10
ffffff8008caf254: 02018052  mov w2, #8
ffffff8008caf258: 6a0640f9  ldr x10, [x19, #8]
ffffff8008caf25c: 3f012aea  bics xzr, x9, x10
ffffff8008caf260: 00019f9a  csel x0, x8, xzr, eq
ffffff8008caf264: 9f2203d5  csdb
ffffff8008caf268: a6270b94  bl #0xffffff8008f79100 // __arch_copy_to_user+0x0
ffffff8008caf26c: e0e0ffb4  cbz x0, #0xffffff8008caee88
ffffff8008caf270: 003f0090  adrp x0, #0xffffff800948f000
ffffff8008caf274: 00f80a91  add x0, x0, #0x2be
ffffff8008caf278: aa1dd297  bl #0xffffff8008136920 // printk+0x0
ffffff8008caf27c: 03ffff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf280: 134138d5  mrs x19, sp_el0
ffffff8008caf284: 684644f9  ldr x8, [x19, #0x888]
ffffff8008caf288: 080540b9  ldr w8, [x8, #4]
ffffff8008caf28c: e8dfff35  cbnz w8, #0xffffff8008caee88
ffffff8008caf290: e04100f0  adrp x0, #0xffffff80094ee000
ffffff8008caf294: 00280691  add x0, x0, #0x18a
ffffff8008caf298: e103022a  mov w1, w2
ffffff8008caf29c: f40303aa  mov x20, x3
ffffff8008caf2a0: f503022a  mov w21, w2
ffffff8008caf2a4: 9f1dd297  bl #0xffffff8008136920 // printk+0x0
ffffff8008caf2a8: 880240f9  ldr x8, [x20]
ffffff8008caf2ac: 8b1801d0  adrp x11, #0xffffff800afc1000
ffffff8008caf2b0: 6a0640f9  ldr x10, [x19, #8]
ffffff8008caf2b4: 752502b9  str w21, [x11, #0x224]
ffffff8008caf2b8: 09dd78d3  lsl x9, x8, #8
ffffff8008caf2bc: 0921898a  and x9, x8, x9, asr #8
ffffff8008caf2c0: ec0309aa  mov x12, x9
ffffff8008caf2c4: 8c2100b1  adds x12, x12, #8
ffffff8008caf2c8: ea838a9a  csel x10, xzr, x10, hi
ffffff8008caf2cc: 8c319fda  csinv x12, x12, xzr, lo
ffffff8008caf2d0: 9f010afa  sbcs xzr, x12, x10
ffffff8008caf2d4: ec879f9a  cset x12, ls
ffffff8008caf2d8: 8cddffb4  cbz x12, #0xffffff8008caee88
ffffff8008caf2dc: 6a0640f9  ldr x10, [x19, #8]
ffffff8008caf2e0: 3f012aea  bics xzr, x9, x10
ffffff8008caf2e4: 00019f9a  csel x0, x8, xzr, eq
ffffff8008caf2e8: 9f2203d5  csdb
ffffff8008caf2ec: e1430091  add x1, sp, #0x10
ffffff8008caf2f0: 02018052  mov w2, #8
ffffff8008caf2f4: 83270b94  bl #0xffffff8008f79100 // __arch_copy_to_user+0x0
ffffff8008caf2f8: e4feff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf2fc: 28bc8a52  mov w8, #0x55e1
ffffff8008caf300: a800a072  movk w8, #5, lsl #16
ffffff8008caf304: 5f00086b  cmp w2, w8
ffffff8008caf308: 4c030054  b.gt #0xffffff8008caf370
ffffff8008caf30c: e8b78a52  mov w8, #0x55bf
ffffff8008caf310: a800a072  movk w8, #5, lsl #16
ffffff8008caf314: 5f00086b  cmp w2, w8
ffffff8008caf318: 0c060054  b.gt #0xffffff8008caf3d8
ffffff8008caf31c: 08b48a52  mov w8, #0x55a0
ffffff8008caf320: a800a072  movk w8, #5, lsl #16
ffffff8008caf324: 5f00086b  cmp w2, w8
ffffff8008caf328: 000a0054  b.eq #0xffffff8008caf468
ffffff8008caf32c: 08b68a52  mov w8, #0x55b0
ffffff8008caf330: a800a072  movk w8, #5, lsl #16
ffffff8008caf334: 5f00086b  cmp w2, w8
ffffff8008caf338: 81daff54  b.ne #0xffffff8008caee88
ffffff8008caf33c: e00303aa  mov x0, x3
ffffff8008caf340: fc94d997  bl #0xffffff8008314730 // susfs_set_cmdline_or_bootconfig+0x0
ffffff8008caf344: d1feff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf348: e8af8a52  mov w8, #0x557f
ffffff8008caf34c: a800a072  movk w8, #5, lsl #16
ffffff8008caf350: 5f00086b  cmp w2, w8
ffffff8008caf354: 8c050054  b.gt #0xffffff8008caf404
ffffff8008caf358: 28ae8a52  mov w8, #0x5571
ffffff8008caf35c: a800a072  movk w8, #5, lsl #16
ffffff8008caf360: 5f00086b  cmp w2, w8
ffffff8008caf364: 80080054  b.eq #0xffffff8008caf474
ffffff8008caf368: 48ae8a52  mov w8, #0x5572
ffffff8008caf36c: 15000014  b #0xffffff8008caf3c0 // ksu_handle_sys_reboot+0x670
ffffff8008caf370: e8018052  mov w8, #0xf
ffffff8008caf374: c800a072  movk w8, #6, lsl #16
ffffff8008caf378: 5f00086b  cmp w2, w8
ffffff8008caf37c: ac050054  b.gt #0xffffff8008caf430
ffffff8008caf380: 48bc8a52  mov w8, #0x55e2
ffffff8008caf384: a800a072  movk w8, #5, lsl #16
ffffff8008caf388: 5f00086b  cmp w2, w8
ffffff8008caf38c: a0070054  b.eq #0xffffff8008caf480
ffffff8008caf390: 68bc8a52  mov w8, #0x55e3
ffffff8008caf394: a800a072  movk w8, #5, lsl #16
ffffff8008caf398: 5f00086b  cmp w2, w8
ffffff8008caf39c: 61d7ff54  b.ne #0xffffff8008caee88
ffffff8008caf3a0: e00303aa  mov x0, x3
ffffff8008caf3a4: 739bd997  bl #0xffffff8008316170 // susfs_show_variant+0x0
ffffff8008caf3a8: b8feff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf3ac: 28ac8a52  mov w8, #0x5561
ffffff8008caf3b0: a800a072  movk w8, #5, lsl #16
ffffff8008caf3b4: 5f00086b  cmp w2, w8
ffffff8008caf3b8: a0060054  b.eq #0xffffff8008caf48c
ffffff8008caf3bc: 08ae8a52  mov w8, #0x5570
ffffff8008caf3c0: a800a072  movk w8, #5, lsl #16
ffffff8008caf3c4: 5f00086b  cmp w2, w8
ffffff8008caf3c8: 01d6ff54  b.ne #0xffffff8008caee88
ffffff8008caf3cc: e00303aa  mov x0, x3
ffffff8008caf3d0: ec8ed997  bl #0xffffff8008312f80 // susfs_add_sus_kstat+0x0
ffffff8008caf3d4: adfeff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf3d8: 08b88a52  mov w8, #0x55c0
ffffff8008caf3dc: a800a072  movk w8, #5, lsl #16
ffffff8008caf3e0: 5f00086b  cmp w2, w8
ffffff8008caf3e4: a0050054  b.eq #0xffffff8008caf498
ffffff8008caf3e8: 28bc8a52  mov w8, #0x55e1
ffffff8008caf3ec: a800a072  movk w8, #5, lsl #16
ffffff8008caf3f0: 5f00086b  cmp w2, w8
ffffff8008caf3f4: a1d4ff54  b.ne #0xffffff8008caee88
ffffff8008caf3f8: e00303aa  mov x0, x3
ffffff8008caf3fc: b99bd997  bl #0xffffff80083162e0 // susfs_show_version+0x0
ffffff8008caf400: a2feff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf404: 08b08a52  mov w8, #0x5580
ffffff8008caf408: a800a072  movk w8, #5, lsl #16
ffffff8008caf40c: 5f00086b  cmp w2, w8
ffffff8008caf410: a0040054  b.eq #0xffffff8008caf4a4
ffffff8008caf414: 08b28a52  mov w8, #0x5590
ffffff8008caf418: a800a072  movk w8, #5, lsl #16
ffffff8008caf41c: 5f00086b  cmp w2, w8
ffffff8008caf420: 41d3ff54  b.ne #0xffffff8008caee88
ffffff8008caf424: e00303aa  mov x0, x3
ffffff8008caf428: b293d997  bl #0xffffff80083142f0 // susfs_set_uname+0x0
ffffff8008caf42c: 97feff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf430: 08028052  mov w8, #0x10
ffffff8008caf434: c800a072  movk w8, #6, lsl #16
ffffff8008caf438: 5f00086b  cmp w2, w8
ffffff8008caf43c: a0030054  b.eq #0xffffff8008caf4b0
ffffff8008caf440: 08048052  mov w8, #0x20
ffffff8008caf444: c800a072  movk w8, #6, lsl #16
ffffff8008caf448: 5f00086b  cmp w2, w8
ffffff8008caf44c: e1d1ff54  b.ne #0xffffff8008caee88
ffffff8008caf450: e00303aa  mov x0, x3
ffffff8008caf454: 4f99d997  bl #0xffffff8008315990 // susfs_add_sus_map+0x0
ffffff8008caf458: 8cfeff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf45c: e00303aa  mov x0, x3
ffffff8008caf460: b88cd997  bl #0xffffff8008312740 // susfs_add_sus_path+0x0
ffffff8008caf464: 89feff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf468: e00303aa  mov x0, x3
ffffff8008caf46c: 4d94d997  bl #0xffffff80083145a0 // susfs_enable_log+0x0
ffffff8008caf470: 86feff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf474: e00303aa  mov x0, x3
ffffff8008caf478: b290d997  bl #0xffffff8008313740 // susfs_update_sus_kstat+0x0
ffffff8008caf47c: 83feff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf480: e00303aa  mov x0, x3
ffffff8008caf484: 3b9ad997  bl #0xffffff8008315d70 // susfs_get_enabled_features+0x0
ffffff8008caf488: 80feff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf48c: e00303aa  mov x0, x3
ffffff8008caf490: 2c8ed997  bl #0xffffff8008312d40 // susfs_set_hide_sus_mnts_for_non_su_procs+0x0
ffffff8008caf494: 7dfeff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf498: e00303aa  mov x0, x3
ffffff8008caf49c: a195d997  bl #0xffffff8008314b20 // susfs_add_open_redirect+0x0
ffffff8008caf4a0: 7afeff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf4a4: e00303aa  mov x0, x3
ffffff8008caf4a8: ce92d997  bl #0xffffff8008313fe0 // susfs_add_try_umount+0x0
ffffff8008caf4ac: 77feff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf4b0: e00303aa  mov x0, x3
ffffff8008caf4b4: c799d997  bl #0xffffff8008315bd0 // susfs_set_avc_log_spoofing+0x0
ffffff8008caf4b8: 74feff17  b #0xffffff8008caee88 // ksu_handle_sys_reboot+0x138
ffffff8008caf4bc: 0918d097  bl #0xffffff80080b54e0 // __stack_chk_fail+0x0
