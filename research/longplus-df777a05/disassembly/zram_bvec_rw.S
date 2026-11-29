// zram_bvec_rw VA=0xffffff8008756080 Image offset=0x6d6080
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff8008756080: fd7bbaa9  stp x29, x30, [sp, #-0x60]!
ffffff8008756084: fc6f01a9  stp x28, x27, [sp, #0x10]
ffffff8008756088: fd030091  mov x29, sp
ffffff800875608c: fa6702a9  stp x26, x25, [sp, #0x20]
ffffff8008756090: f85f03a9  stp x24, x23, [sp, #0x30]
ffffff8008756094: f65704a9  stp x22, x21, [sp, #0x40]
ffffff8008756098: f44f05a9  stp x20, x19, [sp, #0x50]
ffffff800875609c: ffc308d1  sub sp, sp, #0x230
ffffff80087560a0: 887600d0  adrp x8, #0xffffff8009628000
ffffff80087560a4: 89e20090  adrp x9, #0xffffff800a3a6000
ffffff80087560a8: f303032a  mov w19, w3
ffffff80087560ac: f80301aa  mov x24, x1
ffffff80087560b0: f40300aa  mov x20, x0
ffffff80087560b4: fb03022a  mov w27, w2
ffffff80087560b8: 085144f9  ldr x8, [x8, #0x8a0]
ffffff80087560bc: a8031ff8  stur x8, [x29, #-0x10]
ffffff80087560c0: 3c4145f9  ldr x28, [x9, #0xa80]
ffffff80087560c4: 080c40f9  ldr x8, [x0, #0x18]
ffffff80087560c8: 290840b9  ldr w9, [x1, #8]
ffffff80087560cc: e103132a  mov w1, w19
ffffff80087560d0: 1ae141f9  ldr x26, [x8, #0x3c0]
ffffff80087560d4: 03210191  add x3, x8, #0x48
ffffff80087560d8: 22fd49d3  lsr x2, x9, #9
ffffff80087560dc: e0031aaa  mov x0, x26
ffffff80087560e0: 14d0f797  bl #0xffffff800854a130 // generic_start_io_acct+0x0
ffffff80087560e4: 53040037  tbnz w19, #0, #0xffffff800875616c
ffffff80087560e8: 88620191  add x8, x20, #0x58
ffffff80087560ec: 110180f9  prfm pstl1strm, [x8]
ffffff80087560f0: 097d5fc8  ldxr x9, [x8]
ffffff80087560f4: 29050091  add x9, x9, #1
ffffff80087560f8: 097d0ac8  stxr w10, x9, [x8]
ffffff80087560fc: aaffff35  cbnz w10, #0xffffff80087560f0
ffffff8008756100: 170340f9  ldr x23, [x24]
ffffff8008756104: 164138d5  mrs x22, sp_el0
ffffff8008756108: 880240f9  ldr x8, [x20]
ffffff800875610c: f5031b2a  mov w21, w27
ffffff8008756110: c91a40b9  ldr w9, [x22, #0x18]
ffffff8008756114: 19513b8b  add x25, x8, w27, uxtw #4
ffffff8008756118: 29050011  add w9, w9, #1
ffffff800875611c: c91a00b9  str w9, [x22, #0x18]
ffffff8008756120: 21230091  add x1, x25, #8
ffffff8008756124: 00038052  mov w0, #0x18
ffffff8008756128: 018a2094  bl #0xffffff8008f7892c // test_and_set_bit+0x0
ffffff800875612c: c0140034  cbz w0, #0xffffff80087563c4
ffffff8008756130: c81a40b9  ldr w8, [x22, #0x18]
ffffff8008756134: 08050071  subs w8, w8, #1
ffffff8008756138: c81a00b9  str w8, [x22, #0x18]
ffffff800875613c: 61000054  b.ne #0xffffff8008756148
ffffff8008756140: c80240f9  ldr x8, [x22]
ffffff8008756144: 08010837  tbnz w8, #1, #0xffffff8008756164
ffffff8008756148: 3f2003d5  yield
ffffff800875614c: 288340f8  ldur x8, [x25, #8]
ffffff8008756150: c8ffc737  tbnz w8, #0x18, #0xffffff8008756148
ffffff8008756154: c81a40b9  ldr w8, [x22, #0x18]
ffffff8008756158: 08050011  add w8, w8, #1
ffffff800875615c: c81a00b9  str w8, [x22, #0x18]
ffffff8008756160: f0ffff17  b #0xffffff8008756120 // zram_bvec_rw+0xa0
ffffff8008756164: 0bf32094  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff8008756168: f8ffff17  b #0xffffff8008756148 // zram_bvec_rw+0xc8
ffffff800875616c: 88820191  add x8, x20, #0x60
ffffff8008756170: 110180f9  prfm pstl1strm, [x8]
ffffff8008756174: 097d5fc8  ldxr x9, [x8]
ffffff8008756178: 29050091  add x9, x9, #1
ffffff800875617c: 097d0ac8  stxr w10, x9, [x8]
ffffff8008756180: aaffff35  cbnz w10, #0xffffff8008756174
ffffff8008756184: 080340f9  ldr x8, [x24]
ffffff8008756188: ff1f00b9  str wzr, [sp, #0x1c]
ffffff800875618c: fa0b00f9  str x26, [sp, #0x10]
ffffff8008756190: 08e57ad3  lsl x8, x8, #6
ffffff8008756194: 18655ab2  orr x24, x8, #0xffffffc000000000
ffffff8008756198: 150340f9  ldr x21, [x24]
ffffff800875619c: 08ff47f9  ldr x8, [x24, #0xff8]
ffffff80087561a0: bf0208eb  cmp x21, x8
ffffff80087561a4: 01140054  b.ne #0xffffff8008756424
ffffff80087561a8: e8031faa  mov x8, xzr
ffffff80087561ac: 09230291  add x9, x24, #0x88
ffffff80087561b0: 2a01088b  add x10, x9, x8
ffffff80087561b4: 4b0158f8  ldur x11, [x10, #-0x80]
ffffff80087561b8: bf020beb  cmp x21, x11
ffffff80087561bc: 41130054  b.ne #0xffffff8008756424
ffffff80087561c0: 4a8158f8  ldur x10, [x10, #-0x78]
ffffff80087561c4: bf020aeb  cmp x21, x10
ffffff80087561c8: e1120054  b.ne #0xffffff8008756424
ffffff80087561cc: 2a01088b  add x10, x9, x8
ffffff80087561d0: 4b0159f8  ldur x11, [x10, #-0x70]
ffffff80087561d4: bf020beb  cmp x21, x11
ffffff80087561d8: 61120054  b.ne #0xffffff8008756424
ffffff80087561dc: 4a8159f8  ldur x10, [x10, #-0x68]
ffffff80087561e0: bf020aeb  cmp x21, x10
ffffff80087561e4: 01120054  b.ne #0xffffff8008756424
ffffff80087561e8: 2a01088b  add x10, x9, x8
ffffff80087561ec: 4b015af8  ldur x11, [x10, #-0x60]
ffffff80087561f0: bf020beb  cmp x21, x11
ffffff80087561f4: 81110054  b.ne #0xffffff8008756424
ffffff80087561f8: 4a815af8  ldur x10, [x10, #-0x58]
ffffff80087561fc: bf020aeb  cmp x21, x10
ffffff8008756200: 21110054  b.ne #0xffffff8008756424
ffffff8008756204: 2a01088b  add x10, x9, x8
ffffff8008756208: 4b015bf8  ldur x11, [x10, #-0x50]
ffffff800875620c: bf020beb  cmp x21, x11
ffffff8008756210: a1100054  b.ne #0xffffff8008756424
ffffff8008756214: 4a815bf8  ldur x10, [x10, #-0x48]
ffffff8008756218: bf020aeb  cmp x21, x10
ffffff800875621c: 41100054  b.ne #0xffffff8008756424
ffffff8008756220: 2a01088b  add x10, x9, x8
ffffff8008756224: 4b015cf8  ldur x11, [x10, #-0x40]
ffffff8008756228: bf020beb  cmp x21, x11
ffffff800875622c: c10f0054  b.ne #0xffffff8008756424
ffffff8008756230: 4a815cf8  ldur x10, [x10, #-0x38]
ffffff8008756234: bf020aeb  cmp x21, x10
ffffff8008756238: 610f0054  b.ne #0xffffff8008756424
ffffff800875623c: 2a01088b  add x10, x9, x8
ffffff8008756240: 4b015df8  ldur x11, [x10, #-0x30]
ffffff8008756244: bf020beb  cmp x21, x11
ffffff8008756248: e10e0054  b.ne #0xffffff8008756424
ffffff800875624c: 4a815df8  ldur x10, [x10, #-0x28]
ffffff8008756250: bf020aeb  cmp x21, x10
ffffff8008756254: 810e0054  b.ne #0xffffff8008756424
ffffff8008756258: 2a01088b  add x10, x9, x8
ffffff800875625c: 4b015ef8  ldur x11, [x10, #-0x20]
ffffff8008756260: bf020beb  cmp x21, x11
ffffff8008756264: 010e0054  b.ne #0xffffff8008756424
ffffff8008756268: 4a815ef8  ldur x10, [x10, #-0x18]
ffffff800875626c: bf020aeb  cmp x21, x10
ffffff8008756270: a10d0054  b.ne #0xffffff8008756424
ffffff8008756274: 2a01088b  add x10, x9, x8
ffffff8008756278: 4b015ff8  ldur x11, [x10, #-0x10]
ffffff800875627c: bf020beb  cmp x21, x11
ffffff8008756280: 210d0054  b.ne #0xffffff8008756424
ffffff8008756284: 4a815ff8  ldur x10, [x10, #-8]
ffffff8008756288: bf020aeb  cmp x21, x10
ffffff800875628c: c10c0054  b.ne #0xffffff8008756424
ffffff8008756290: 2a6968f8  ldr x10, [x9, x8]
ffffff8008756294: bf020aeb  cmp x21, x10
ffffff8008756298: 610c0054  b.ne #0xffffff8008756424
ffffff800875629c: 2a01088b  add x10, x9, x8
ffffff80087562a0: 4b0540f9  ldr x11, [x10, #8]
ffffff80087562a4: bf020beb  cmp x21, x11
ffffff80087562a8: e10b0054  b.ne #0xffffff8008756424
ffffff80087562ac: 4a0940f9  ldr x10, [x10, #0x10]
ffffff80087562b0: bf020aeb  cmp x21, x10
ffffff80087562b4: 810b0054  b.ne #0xffffff8008756424
ffffff80087562b8: 2a01088b  add x10, x9, x8
ffffff80087562bc: 4b0d40f9  ldr x11, [x10, #0x18]
ffffff80087562c0: bf020beb  cmp x21, x11
ffffff80087562c4: 010b0054  b.ne #0xffffff8008756424
ffffff80087562c8: 4a1140f9  ldr x10, [x10, #0x20]
ffffff80087562cc: bf020aeb  cmp x21, x10
ffffff80087562d0: a10a0054  b.ne #0xffffff8008756424
ffffff80087562d4: 2a01088b  add x10, x9, x8
ffffff80087562d8: 4b1540f9  ldr x11, [x10, #0x28]
ffffff80087562dc: bf020beb  cmp x21, x11
ffffff80087562e0: 210a0054  b.ne #0xffffff8008756424
ffffff80087562e4: 4a1940f9  ldr x10, [x10, #0x30]
ffffff80087562e8: bf020aeb  cmp x21, x10
ffffff80087562ec: c1090054  b.ne #0xffffff8008756424
ffffff80087562f0: 2a01088b  add x10, x9, x8
ffffff80087562f4: 4b1d40f9  ldr x11, [x10, #0x38]
ffffff80087562f8: bf020beb  cmp x21, x11
ffffff80087562fc: 41090054  b.ne #0xffffff8008756424
ffffff8008756300: 4a2140f9  ldr x10, [x10, #0x40]
ffffff8008756304: bf020aeb  cmp x21, x10
ffffff8008756308: e1080054  b.ne #0xffffff8008756424
ffffff800875630c: 2a01088b  add x10, x9, x8
ffffff8008756310: 4b2540f9  ldr x11, [x10, #0x48]
ffffff8008756314: bf020beb  cmp x21, x11
ffffff8008756318: 61080054  b.ne #0xffffff8008756424
ffffff800875631c: 4a2940f9  ldr x10, [x10, #0x50]
ffffff8008756320: bf020aeb  cmp x21, x10
ffffff8008756324: 01080054  b.ne #0xffffff8008756424
ffffff8008756328: 2a01088b  add x10, x9, x8
ffffff800875632c: 4b2d40f9  ldr x11, [x10, #0x58]
ffffff8008756330: bf020beb  cmp x21, x11
ffffff8008756334: 81070054  b.ne #0xffffff8008756424
ffffff8008756338: 4a3140f9  ldr x10, [x10, #0x60]
ffffff800875633c: bf020aeb  cmp x21, x10
ffffff8008756340: 21070054  b.ne #0xffffff8008756424
ffffff8008756344: 2a01088b  add x10, x9, x8
ffffff8008756348: 4b3540f9  ldr x11, [x10, #0x68]
ffffff800875634c: bf020beb  cmp x21, x11
ffffff8008756350: a1060054  b.ne #0xffffff8008756424
ffffff8008756354: 4a3940f9  ldr x10, [x10, #0x70]
ffffff8008756358: bf020aeb  cmp x21, x10
ffffff800875635c: 41060054  b.ne #0xffffff8008756424
ffffff8008756360: 2a01088b  add x10, x9, x8
ffffff8008756364: 4b3d40f9  ldr x11, [x10, #0x78]
ffffff8008756368: bf020beb  cmp x21, x11
ffffff800875636c: c1050054  b.ne #0xffffff8008756424
ffffff8008756370: 4a4140f9  ldr x10, [x10, #0x80]
ffffff8008756374: bf020aeb  cmp x21, x10
ffffff8008756378: 61050054  b.ne #0xffffff8008756424
ffffff800875637c: 2a01088b  add x10, x9, x8
ffffff8008756380: 4a4540f9  ldr x10, [x10, #0x88]
ffffff8008756384: bf020aeb  cmp x21, x10
ffffff8008756388: e1040054  b.ne #0xffffff8008756424
ffffff800875638c: 08410491  add x8, x8, #0x110
ffffff8008756390: 1fc13ff1  cmp x8, #0xff0
ffffff8008756394: e1f0ff54  b.ne #0xffffff80087561b0
ffffff8008756398: 88220291  add x8, x20, #0x88
ffffff800875639c: 110180f9  prfm pstl1strm, [x8]
ffffff80087563a0: 097d5fc8  ldxr x9, [x8]
ffffff80087563a4: 29050091  add x9, x9, #1
ffffff80087563a8: 097d0ac8  stxr w10, x9, [x8]
ffffff80087563ac: aaffff35  cbnz w10, #0xffffff80087563a0
ffffff80087563b0: 28038052  mov w8, #0x19
ffffff80087563b4: f9031faa  mov x25, xzr
ffffff80087563b8: 3a008052  mov w26, #1
ffffff80087563bc: e80300f9  str x8, [sp]
ffffff80087563c0: cb010014  b #0xffffff8008756aec // zram_bvec_rw+0xa6c
ffffff80087563c4: 890240f9  ldr x9, [x20]
ffffff80087563c8: 2111158b  add x1, x9, x21, lsl #4
ffffff80087563cc: 288c40f8  ldr x8, [x1, #8]!
ffffff80087563d0: 8830d037  tbnz w8, #0x1a, #0xffffff80087569e0
ffffff80087563d4: aaee7cd3  lsl x10, x21, #4
ffffff80087563d8: 39696af8  ldr x25, [x9, x10]
ffffff80087563dc: c83fc837  tbnz w8, #0x19, #0xffffff8008756bd4
ffffff80087563e0: b93f00b4  cbz x25, #0xffffff8008756bd4
ffffff80087563e4: 800640f9  ldr x0, [x20, #8]
ffffff80087563e8: e10319aa  mov x1, x25
ffffff80087563ec: 22008052  mov w2, #1
ffffff80087563f0: fb1b00b9  str w27, [sp, #0x18]
ffffff80087563f4: f30b00b9  str w19, [sp, #8]
ffffff80087563f8: f3031aaa  mov x19, x26
ffffff80087563fc: 1a5d4092  and x26, x8, #0xffffff
ffffff8008756400: 688eed97  bl #0xffffff80082b9da0 // zs_map_object+0x0
ffffff8008756404: fb0300aa  mov x27, x0
ffffff8008756408: 5f0740f1  cmp x26, #1, lsl #12
ffffff800875640c: e1440054  b.ne #0xffffff8008756ca8
ffffff8008756410: e8e67ad3  lsl x8, x23, #6
ffffff8008756414: 00655ab2  orr x0, x8, #0xffffffc000000000
ffffff8008756418: e1031baa  mov x1, x27
ffffff800875641c: fc8a2094  bl #0xffffff8008f7900c // copy_page+0x0
ffffff8008756420: 2e020014  b #0xffffff8008756cd8 // zram_bvec_rw+0xc58
ffffff8008756424: fb1b00b9  str w27, [sp, #0x18]
ffffff8008756428: f9031faa  mov x25, xzr
ffffff800875642c: fc0700f9  str x28, [sp, #8]
ffffff8008756430: fb830091  add x27, sp, #0x20
ffffff8008756434: dce200b0  adrp x28, #0xffffff800a3af000
ffffff8008756438: 15008252  mov w21, #0x1000
ffffff800875643c: 96110190  adrp x22, #0xffffff800a986000
ffffff8008756440: 17068052  mov w23, #0x30
ffffff8008756444: 800a40f9  ldr x0, [x20, #0x10]
ffffff8008756448: a6fcff97  bl #0xffffff80087556e0 // zcomp_stream_get+0x0
ffffff800875644c: fa0300aa  mov x26, x0
ffffff8008756450: e0830091  add x0, sp, #0x20
ffffff8008756454: e1031f2a  mov w1, wzr
ffffff8008756458: 02408052  mov w2, #0x200
ffffff800875645c: 898d2094  bl #0xffffff8008f79a80 // __memset+0x0
ffffff8008756460: e8031faa  mov x8, xzr
ffffff8008756464: 0903088b  add x9, x24, x8
ffffff8008756468: 08810091  add x8, x8, #0x20
ffffff800875646c: 1f0540f1  cmp x8, #1, lsl #12
ffffff8008756470: 2a014039  ldrb w10, [x9]
ffffff8008756474: 4af97fd3  lsl x10, x10, #1
ffffff8008756478: 6b6b6a78  ldrh w11, [x27, x10]
ffffff800875647c: 6b050011  add w11, w11, #1
ffffff8008756480: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756484: 2a054039  ldrb w10, [x9, #1]
ffffff8008756488: 4af97fd3  lsl x10, x10, #1
ffffff800875648c: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756490: 6b050011  add w11, w11, #1
ffffff8008756494: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756498: 2a094039  ldrb w10, [x9, #2]
ffffff800875649c: 4af97fd3  lsl x10, x10, #1
ffffff80087564a0: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087564a4: 6b050011  add w11, w11, #1
ffffff80087564a8: 6b6b2a78  strh w11, [x27, x10]
ffffff80087564ac: 2a0d4039  ldrb w10, [x9, #3]
ffffff80087564b0: 4af97fd3  lsl x10, x10, #1
ffffff80087564b4: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087564b8: 6b050011  add w11, w11, #1
ffffff80087564bc: 6b6b2a78  strh w11, [x27, x10]
ffffff80087564c0: 2a114039  ldrb w10, [x9, #4]
ffffff80087564c4: 4af97fd3  lsl x10, x10, #1
ffffff80087564c8: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087564cc: 6b050011  add w11, w11, #1
ffffff80087564d0: 6b6b2a78  strh w11, [x27, x10]
ffffff80087564d4: 2a154039  ldrb w10, [x9, #5]
ffffff80087564d8: 4af97fd3  lsl x10, x10, #1
ffffff80087564dc: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087564e0: 6b050011  add w11, w11, #1
ffffff80087564e4: 6b6b2a78  strh w11, [x27, x10]
ffffff80087564e8: 2a194039  ldrb w10, [x9, #6]
ffffff80087564ec: 4af97fd3  lsl x10, x10, #1
ffffff80087564f0: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087564f4: 6b050011  add w11, w11, #1
ffffff80087564f8: 6b6b2a78  strh w11, [x27, x10]
ffffff80087564fc: 2a1d4039  ldrb w10, [x9, #7]
ffffff8008756500: 4af97fd3  lsl x10, x10, #1
ffffff8008756504: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756508: 6b050011  add w11, w11, #1
ffffff800875650c: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756510: 2a214039  ldrb w10, [x9, #8]
ffffff8008756514: 4af97fd3  lsl x10, x10, #1
ffffff8008756518: 6b6b6a78  ldrh w11, [x27, x10]
ffffff800875651c: 6b050011  add w11, w11, #1
ffffff8008756520: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756524: 2a254039  ldrb w10, [x9, #9]
ffffff8008756528: 4af97fd3  lsl x10, x10, #1
ffffff800875652c: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756530: 6b050011  add w11, w11, #1
ffffff8008756534: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756538: 2a294039  ldrb w10, [x9, #0xa]
ffffff800875653c: 4af97fd3  lsl x10, x10, #1
ffffff8008756540: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756544: 6b050011  add w11, w11, #1
ffffff8008756548: 6b6b2a78  strh w11, [x27, x10]
ffffff800875654c: 2a2d4039  ldrb w10, [x9, #0xb]
ffffff8008756550: 4af97fd3  lsl x10, x10, #1
ffffff8008756554: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756558: 6b050011  add w11, w11, #1
ffffff800875655c: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756560: 2a314039  ldrb w10, [x9, #0xc]
ffffff8008756564: 4af97fd3  lsl x10, x10, #1
ffffff8008756568: 6b6b6a78  ldrh w11, [x27, x10]
ffffff800875656c: 6b050011  add w11, w11, #1
ffffff8008756570: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756574: 2a354039  ldrb w10, [x9, #0xd]
ffffff8008756578: 4af97fd3  lsl x10, x10, #1
ffffff800875657c: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756580: 6b050011  add w11, w11, #1
ffffff8008756584: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756588: 2a394039  ldrb w10, [x9, #0xe]
ffffff800875658c: 4af97fd3  lsl x10, x10, #1
ffffff8008756590: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756594: 6b050011  add w11, w11, #1
ffffff8008756598: 6b6b2a78  strh w11, [x27, x10]
ffffff800875659c: 2a3d4039  ldrb w10, [x9, #0xf]
ffffff80087565a0: 4af97fd3  lsl x10, x10, #1
ffffff80087565a4: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087565a8: 6b050011  add w11, w11, #1
ffffff80087565ac: 6b6b2a78  strh w11, [x27, x10]
ffffff80087565b0: 2a414039  ldrb w10, [x9, #0x10]
ffffff80087565b4: 4af97fd3  lsl x10, x10, #1
ffffff80087565b8: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087565bc: 6b050011  add w11, w11, #1
ffffff80087565c0: 6b6b2a78  strh w11, [x27, x10]
ffffff80087565c4: 2a454039  ldrb w10, [x9, #0x11]
ffffff80087565c8: 4af97fd3  lsl x10, x10, #1
ffffff80087565cc: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087565d0: 6b050011  add w11, w11, #1
ffffff80087565d4: 6b6b2a78  strh w11, [x27, x10]
ffffff80087565d8: 2a494039  ldrb w10, [x9, #0x12]
ffffff80087565dc: 4af97fd3  lsl x10, x10, #1
ffffff80087565e0: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087565e4: 6b050011  add w11, w11, #1
ffffff80087565e8: 6b6b2a78  strh w11, [x27, x10]
ffffff80087565ec: 2a4d4039  ldrb w10, [x9, #0x13]
ffffff80087565f0: 4af97fd3  lsl x10, x10, #1
ffffff80087565f4: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087565f8: 6b050011  add w11, w11, #1
ffffff80087565fc: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756600: 2a514039  ldrb w10, [x9, #0x14]
ffffff8008756604: 4af97fd3  lsl x10, x10, #1
ffffff8008756608: 6b6b6a78  ldrh w11, [x27, x10]
ffffff800875660c: 6b050011  add w11, w11, #1
ffffff8008756610: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756614: 2a554039  ldrb w10, [x9, #0x15]
ffffff8008756618: 4af97fd3  lsl x10, x10, #1
ffffff800875661c: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756620: 6b050011  add w11, w11, #1
ffffff8008756624: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756628: 2a594039  ldrb w10, [x9, #0x16]
ffffff800875662c: 4af97fd3  lsl x10, x10, #1
ffffff8008756630: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756634: 6b050011  add w11, w11, #1
ffffff8008756638: 6b6b2a78  strh w11, [x27, x10]
ffffff800875663c: 2a5d4039  ldrb w10, [x9, #0x17]
ffffff8008756640: 4af97fd3  lsl x10, x10, #1
ffffff8008756644: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756648: 6b050011  add w11, w11, #1
ffffff800875664c: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756650: 2a614039  ldrb w10, [x9, #0x18]
ffffff8008756654: 4af97fd3  lsl x10, x10, #1
ffffff8008756658: 6b6b6a78  ldrh w11, [x27, x10]
ffffff800875665c: 6b050011  add w11, w11, #1
ffffff8008756660: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756664: 2a654039  ldrb w10, [x9, #0x19]
ffffff8008756668: 4af97fd3  lsl x10, x10, #1
ffffff800875666c: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756670: 6b050011  add w11, w11, #1
ffffff8008756674: 6b6b2a78  strh w11, [x27, x10]
ffffff8008756678: 2a694039  ldrb w10, [x9, #0x1a]
ffffff800875667c: 4af97fd3  lsl x10, x10, #1
ffffff8008756680: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756684: 6b050011  add w11, w11, #1
ffffff8008756688: 6b6b2a78  strh w11, [x27, x10]
ffffff800875668c: 2a6d4039  ldrb w10, [x9, #0x1b]
ffffff8008756690: 4af97fd3  lsl x10, x10, #1
ffffff8008756694: 6b6b6a78  ldrh w11, [x27, x10]
ffffff8008756698: 6b050011  add w11, w11, #1
ffffff800875669c: 6b6b2a78  strh w11, [x27, x10]
ffffff80087566a0: 2a714039  ldrb w10, [x9, #0x1c]
ffffff80087566a4: 4af97fd3  lsl x10, x10, #1
ffffff80087566a8: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087566ac: 6b050011  add w11, w11, #1
ffffff80087566b0: 6b6b2a78  strh w11, [x27, x10]
ffffff80087566b4: 2a754039  ldrb w10, [x9, #0x1d]
ffffff80087566b8: 4af97fd3  lsl x10, x10, #1
ffffff80087566bc: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087566c0: 6b050011  add w11, w11, #1
ffffff80087566c4: 6b6b2a78  strh w11, [x27, x10]
ffffff80087566c8: 2a794039  ldrb w10, [x9, #0x1e]
ffffff80087566cc: 4af97fd3  lsl x10, x10, #1
ffffff80087566d0: 6b6b6a78  ldrh w11, [x27, x10]
ffffff80087566d4: 6b050011  add w11, w11, #1
ffffff80087566d8: 6b6b2a78  strh w11, [x27, x10]
ffffff80087566dc: 297d4039  ldrb w9, [x9, #0x1f]
ffffff80087566e0: 29f97fd3  lsl x9, x9, #1
ffffff80087566e4: 6a6b6978  ldrh w10, [x27, x9]
ffffff80087566e8: 4a050011  add w10, w10, #1
ffffff80087566ec: 6a6b2978  strh w10, [x27, x9]
ffffff80087566f0: a1ebff54  b.ne #0xffffff8008756464
ffffff80087566f4: e9031faa  mov x9, xzr
ffffff80087566f8: e8031f2a  mov w8, wzr
ffffff80087566fc: 04000014  b #0xffffff800875670c // zram_bvec_rw+0x68c
ffffff8008756700: 29810091  add x9, x9, #0x20
ffffff8008756704: 3f0108f1  cmp x9, #0x200
ffffff8008756708: 40110054  b.eq #0xffffff8008756930
ffffff800875670c: 6a6b6978  ldrh w10, [x27, x9]
ffffff8008756710: ea000034  cbz w10, #0xffffff800875672c
ffffff8008756714: 4b7daa9b  umull x11, w10, w10
ffffff8008756718: 6b7dab9b  umull x11, w11, w11
ffffff800875671c: 6b11c0da  clz x11, x11
ffffff8008756720: 6b150052  eor w11, w11, #0x3f
ffffff8008756724: eb020b4b  sub w11, w23, w11
ffffff8008756728: 68210a1b  madd w8, w11, w10, w8
ffffff800875672c: 6a03098b  add x10, x27, x9
ffffff8008756730: 4b054079  ldrh w11, [x10, #2]
ffffff8008756734: eb000034  cbz w11, #0xffffff8008756750
ffffff8008756738: 6c7dab9b  umull x12, w11, w11
ffffff800875673c: 8c7dac9b  umull x12, w12, w12
ffffff8008756740: 8c11c0da  clz x12, x12
ffffff8008756744: 8c150052  eor w12, w12, #0x3f
ffffff8008756748: ec020c4b  sub w12, w23, w12
ffffff800875674c: 88210b1b  madd w8, w12, w11, w8
ffffff8008756750: 4a094079  ldrh w10, [x10, #4]
ffffff8008756754: ea000034  cbz w10, #0xffffff8008756770
ffffff8008756758: 4b7daa9b  umull x11, w10, w10
ffffff800875675c: 6b7dab9b  umull x11, w11, w11
ffffff8008756760: 6b11c0da  clz x11, x11
ffffff8008756764: 6b150052  eor w11, w11, #0x3f
ffffff8008756768: eb020b4b  sub w11, w23, w11
ffffff800875676c: 68210a1b  madd w8, w11, w10, w8
ffffff8008756770: 6a03098b  add x10, x27, x9
ffffff8008756774: 4b0d4079  ldrh w11, [x10, #6]
ffffff8008756778: eb000034  cbz w11, #0xffffff8008756794
ffffff800875677c: 6c7dab9b  umull x12, w11, w11
ffffff8008756780: 8c7dac9b  umull x12, w12, w12
ffffff8008756784: 8c11c0da  clz x12, x12
ffffff8008756788: 8c150052  eor w12, w12, #0x3f
ffffff800875678c: ec020c4b  sub w12, w23, w12
ffffff8008756790: 88210b1b  madd w8, w12, w11, w8
ffffff8008756794: 4a114079  ldrh w10, [x10, #8]
ffffff8008756798: ea000034  cbz w10, #0xffffff80087567b4
ffffff800875679c: 4b7daa9b  umull x11, w10, w10
ffffff80087567a0: 6b7dab9b  umull x11, w11, w11
ffffff80087567a4: 6b11c0da  clz x11, x11
ffffff80087567a8: 6b150052  eor w11, w11, #0x3f
ffffff80087567ac: eb020b4b  sub w11, w23, w11
ffffff80087567b0: 68210a1b  madd w8, w11, w10, w8
ffffff80087567b4: 6a03098b  add x10, x27, x9
ffffff80087567b8: 4b154079  ldrh w11, [x10, #0xa]
ffffff80087567bc: eb000034  cbz w11, #0xffffff80087567d8
ffffff80087567c0: 6c7dab9b  umull x12, w11, w11
ffffff80087567c4: 8c7dac9b  umull x12, w12, w12
ffffff80087567c8: 8c11c0da  clz x12, x12
ffffff80087567cc: 8c150052  eor w12, w12, #0x3f
ffffff80087567d0: ec020c4b  sub w12, w23, w12
ffffff80087567d4: 88210b1b  madd w8, w12, w11, w8
ffffff80087567d8: 4a194079  ldrh w10, [x10, #0xc]
ffffff80087567dc: ea000034  cbz w10, #0xffffff80087567f8
ffffff80087567e0: 4b7daa9b  umull x11, w10, w10
ffffff80087567e4: 6b7dab9b  umull x11, w11, w11
ffffff80087567e8: 6b11c0da  clz x11, x11
ffffff80087567ec: 6b150052  eor w11, w11, #0x3f
ffffff80087567f0: eb020b4b  sub w11, w23, w11
ffffff80087567f4: 68210a1b  madd w8, w11, w10, w8
ffffff80087567f8: 6a03098b  add x10, x27, x9
ffffff80087567fc: 4b1d4079  ldrh w11, [x10, #0xe]
ffffff8008756800: eb000034  cbz w11, #0xffffff800875681c
ffffff8008756804: 6c7dab9b  umull x12, w11, w11
ffffff8008756808: 8c7dac9b  umull x12, w12, w12
ffffff800875680c: 8c11c0da  clz x12, x12
ffffff8008756810: 8c150052  eor w12, w12, #0x3f
ffffff8008756814: ec020c4b  sub w12, w23, w12
ffffff8008756818: 88210b1b  madd w8, w12, w11, w8
ffffff800875681c: 4a214079  ldrh w10, [x10, #0x10]
ffffff8008756820: ea000034  cbz w10, #0xffffff800875683c
ffffff8008756824: 4b7daa9b  umull x11, w10, w10
ffffff8008756828: 6b7dab9b  umull x11, w11, w11
ffffff800875682c: 6b11c0da  clz x11, x11
ffffff8008756830: 6b150052  eor w11, w11, #0x3f
ffffff8008756834: eb020b4b  sub w11, w23, w11
ffffff8008756838: 68210a1b  madd w8, w11, w10, w8
ffffff800875683c: 6a03098b  add x10, x27, x9
ffffff8008756840: 4b254079  ldrh w11, [x10, #0x12]
ffffff8008756844: eb000034  cbz w11, #0xffffff8008756860
ffffff8008756848: 6c7dab9b  umull x12, w11, w11
ffffff800875684c: 8c7dac9b  umull x12, w12, w12
ffffff8008756850: 8c11c0da  clz x12, x12
ffffff8008756854: 8c150052  eor w12, w12, #0x3f
ffffff8008756858: ec020c4b  sub w12, w23, w12
ffffff800875685c: 88210b1b  madd w8, w12, w11, w8
ffffff8008756860: 4a294079  ldrh w10, [x10, #0x14]
ffffff8008756864: ea000034  cbz w10, #0xffffff8008756880
ffffff8008756868: 4b7daa9b  umull x11, w10, w10
ffffff800875686c: 6b7dab9b  umull x11, w11, w11
ffffff8008756870: 6b11c0da  clz x11, x11
ffffff8008756874: 6b150052  eor w11, w11, #0x3f
ffffff8008756878: eb020b4b  sub w11, w23, w11
ffffff800875687c: 68210a1b  madd w8, w11, w10, w8
ffffff8008756880: 6a03098b  add x10, x27, x9
ffffff8008756884: 4b2d4079  ldrh w11, [x10, #0x16]
ffffff8008756888: eb000034  cbz w11, #0xffffff80087568a4
ffffff800875688c: 6c7dab9b  umull x12, w11, w11
ffffff8008756890: 8c7dac9b  umull x12, w12, w12
ffffff8008756894: 8c11c0da  clz x12, x12
ffffff8008756898: 8c150052  eor w12, w12, #0x3f
ffffff800875689c: ec020c4b  sub w12, w23, w12
ffffff80087568a0: 88210b1b  madd w8, w12, w11, w8
ffffff80087568a4: 4a314079  ldrh w10, [x10, #0x18]
ffffff80087568a8: ea000034  cbz w10, #0xffffff80087568c4
ffffff80087568ac: 4b7daa9b  umull x11, w10, w10
ffffff80087568b0: 6b7dab9b  umull x11, w11, w11
ffffff80087568b4: 6b11c0da  clz x11, x11
ffffff80087568b8: 6b150052  eor w11, w11, #0x3f
ffffff80087568bc: eb020b4b  sub w11, w23, w11
ffffff80087568c0: 68210a1b  madd w8, w11, w10, w8
ffffff80087568c4: 6a03098b  add x10, x27, x9
ffffff80087568c8: 4b354079  ldrh w11, [x10, #0x1a]
ffffff80087568cc: eb000034  cbz w11, #0xffffff80087568e8
ffffff80087568d0: 6c7dab9b  umull x12, w11, w11
ffffff80087568d4: 8c7dac9b  umull x12, w12, w12
ffffff80087568d8: 8c11c0da  clz x12, x12
ffffff80087568dc: 8c150052  eor w12, w12, #0x3f
ffffff80087568e0: ec020c4b  sub w12, w23, w12
ffffff80087568e4: 88210b1b  madd w8, w12, w11, w8
ffffff80087568e8: 4a394079  ldrh w10, [x10, #0x1c]
ffffff80087568ec: ea000034  cbz w10, #0xffffff8008756908
ffffff80087568f0: 4b7daa9b  umull x11, w10, w10
ffffff80087568f4: 6b7dab9b  umull x11, w11, w11
ffffff80087568f8: 6b11c0da  clz x11, x11
ffffff80087568fc: 6b150052  eor w11, w11, #0x3f
ffffff8008756900: eb020b4b  sub w11, w23, w11
ffffff8008756904: 68210a1b  madd w8, w11, w10, w8
ffffff8008756908: 6a03098b  add x10, x27, x9
ffffff800875690c: 4a3d4079  ldrh w10, [x10, #0x1e]
ffffff8008756910: 8aefff34  cbz w10, #0xffffff8008756700
ffffff8008756914: 4b7daa9b  umull x11, w10, w10
ffffff8008756918: 6b7dab9b  umull x11, w11, w11
ffffff800875691c: 6b11c0da  clz x11, x11
ffffff8008756920: 6b150052  eor w11, w11, #0x3f
ffffff8008756924: eb020b4b  sub w11, w23, w11
ffffff8008756928: 68210a1b  madd w8, w11, w10, w8
ffffff800875692c: 75ffff17  b #0xffffff8008756700 // zram_bvec_rw+0x680
ffffff8008756930: 894f43f9  ldr x9, [x28, #0x698]
ffffff8008756934: 3fc128eb  cmp x9, w8, sxtw
ffffff8008756938: c2000054  b.hs #0xffffff8008756950
ffffff800875693c: 01008252  mov w1, #0x1000
ffffff8008756940: f51f00b9  str w21, [sp, #0x1c]
ffffff8008756944: 09000014  b #0xffffff8008756968 // zram_bvec_rw+0x8e8
ffffff8008756948: 1f2003d5  nop
ffffff800875694c: 1f2003d5  nop
ffffff8008756950: e2730091  add x2, sp, #0x1c
ffffff8008756954: e0031aaa  mov x0, x26
ffffff8008756958: e10318aa  mov x1, x24
ffffff800875695c: 79fbff97  bl #0xffffff8008755740 // zcomp_compress+0x0
ffffff8008756960: e0260035  cbnz w0, #0xffffff8008756e3c
ffffff8008756964: e11f40b9  ldr w1, [sp, #0x1c]
ffffff8008756968: c8fa44f9  ldr x8, [x22, #0x9f0]
ffffff800875696c: 1f0101eb  cmp x8, x1
ffffff8008756970: 68000054  b.hi #0xffffff800875697c
ffffff8008756974: 01008252  mov w1, #0x1000
ffffff8008756978: f51f00b9  str w21, [sp, #0x1c]
ffffff800875697c: 790400b5  cbnz x25, #0xffffff8008756a08
ffffff8008756980: 800640f9  ldr x0, [x20, #8]
ffffff8008756984: 42418052  mov w2, #0x20a
ffffff8008756988: 0220a072  movk w2, #0x100, lsl #16
ffffff800875698c: 0d8eed97  bl #0xffffff80082ba1c0 // zs_malloc+0x0
ffffff8008756990: a00300b5  cbnz x0, #0xffffff8008756a04
ffffff8008756994: 800a40f9  ldr x0, [x20, #0x10]
ffffff8008756998: 5afbff97  bl #0xffffff8008755700 // zcomp_stream_put+0x0
ffffff800875699c: 88a20291  add x8, x20, #0xa8
ffffff80087569a0: 110180f9  prfm pstl1strm, [x8]
ffffff80087569a4: 097d5fc8  ldxr x9, [x8]
ffffff80087569a8: 29050091  add x9, x9, #1
ffffff80087569ac: 097d0ac8  stxr w10, x9, [x8]
ffffff80087569b0: aaffff35  cbnz w10, #0xffffff80087569a4
ffffff80087569b4: 800640f9  ldr x0, [x20, #8]
ffffff80087569b8: 42018052  mov w2, #0xa
ffffff80087569bc: e11f40b9  ldr w1, [sp, #0x1c]
ffffff80087569c0: 0228a072  movk w2, #0x140, lsl #16
ffffff80087569c4: ff8ded97  bl #0xffffff80082ba1c0 // zs_malloc+0x0
ffffff80087569c8: f90300aa  mov x25, x0
ffffff80087569cc: c0d3ffb5  cbnz x0, #0xffffff8008756444
ffffff80087569d0: 77018012  mov w23, #-0xc
ffffff80087569d4: fceb40a9  ldp x28, x26, [sp, #8]
ffffff80087569d8: fb1b40b9  ldr w27, [sp, #0x18]
ffffff80087569dc: b1000014  b #0xffffff8008756ca0 // zram_bvec_rw+0xc20
ffffff80087569e0: 00038052  mov w0, #0x18
ffffff80087569e4: bf3b03d5  dmb ish
ffffff80087569e8: 9f872094  bl #0xffffff8008f78864 // clear_bit+0x0
ffffff80087569ec: c81a40b9  ldr w8, [x22, #0x18]
ffffff80087569f0: 08050071  subs w8, w8, #1
ffffff80087569f4: c81a00b9  str w8, [x22, #0x18]
ffffff80087569f8: 00110054  b.eq #0xffffff8008756c18
ffffff80087569fc: 97008012  mov w23, #-5
ffffff8008756a00: cd000014  b #0xffffff8008756d34 // zram_bvec_rw+0xcb4
ffffff8008756a04: f90300aa  mov x25, x0
ffffff8008756a08: 800640f9  ldr x0, [x20, #8]
ffffff8008756a0c: e18ced97  bl #0xffffff80082b9d90 // zs_get_total_pages+0x0
ffffff8008756a10: 88110190  adrp x8, #0xffffff800a986000
ffffff8008756a14: 09cc74d3  lsl x9, x0, #0xc
ffffff8008756a18: 09fd04f9  str x9, [x8, #0x9f8]
ffffff8008756a1c: 885240f9  ldr x8, [x20, #0xa0]
ffffff8008756a20: 1f0100eb  cmp x8, x0
ffffff8008756a24: 82010054  b.hs #0xffffff8008756a54
ffffff8008756a28: 89820291  add x9, x20, #0xa0
ffffff8008756a2c: 310180f9  prfm pstl1strm, [x9]
ffffff8008756a30: 2a7d5fc8  ldxr x10, [x9]
ffffff8008756a34: 4b0108ca  eor x11, x10, x8
ffffff8008756a38: 8b0000b5  cbnz x11, #0xffffff8008756a48
ffffff8008756a3c: 20fd0bc8  stlxr w11, x0, [x9]
ffffff8008756a40: 8bffff35  cbnz w11, #0xffffff8008756a30
ffffff8008756a44: bf3b03d5  dmb ish
ffffff8008756a48: 5f0108eb  cmp x10, x8
ffffff8008756a4c: e8030aaa  mov x8, x10
ffffff8008756a50: 81feff54  b.ne #0xffffff8008756a20
ffffff8008756a54: 882640f9  ldr x8, [x20, #0x48]
ffffff8008756a58: fc0740f9  ldr x28, [sp, #8]
ffffff8008756a5c: fb1b40b9  ldr w27, [sp, #0x18]
ffffff8008756a60: 680100b4  cbz x8, #0xffffff8008756a8c
ffffff8008756a64: 1f0008eb  cmp x0, x8
ffffff8008756a68: 29010054  b.ls #0xffffff8008756a8c
ffffff8008756a6c: 800a40f9  ldr x0, [x20, #0x10]
ffffff8008756a70: 24fbff97  bl #0xffffff8008755700 // zcomp_stream_put+0x0
ffffff8008756a74: 800640f9  ldr x0, [x20, #8]
ffffff8008756a78: e10319aa  mov x1, x25
ffffff8008756a7c: 8590ed97  bl #0xffffff80082bac90 // zs_free+0x0
ffffff8008756a80: fa0b40f9  ldr x26, [sp, #0x10]
ffffff8008756a84: 77018012  mov w23, #-0xc
ffffff8008756a88: 86000014  b #0xffffff8008756ca0 // zram_bvec_rw+0xc20
ffffff8008756a8c: 800640f9  ldr x0, [x20, #8]
ffffff8008756a90: e10319aa  mov x1, x25
ffffff8008756a94: 42008052  mov w2, #2
ffffff8008756a98: c28ced97  bl #0xffffff80082b9da0 // zs_map_object+0x0
ffffff8008756a9c: e21f40b9  ldr w2, [sp, #0x1c]
ffffff8008756aa0: 480340f9  ldr x8, [x26]
ffffff8008756aa4: 5f0440f1  cmp x2, #1, lsl #12
ffffff8008756aa8: 0103889a  csel x1, x24, x8, eq
ffffff8008756aac: 358b2094  bl #0xffffff8008f79780 // __memcpy+0x0
ffffff8008756ab0: 800a40f9  ldr x0, [x20, #0x10]
ffffff8008756ab4: 13fbff97  bl #0xffffff8008755700 // zcomp_stream_put+0x0
ffffff8008756ab8: 800640f9  ldr x0, [x20, #8]
ffffff8008756abc: e10319aa  mov x1, x25
ffffff8008756ac0: 488ded97  bl #0xffffff80082b9fe0 // zs_unmap_object+0x0
ffffff8008756ac4: fa031f2a  mov w26, wzr
ffffff8008756ac8: f5031faa  mov x21, xzr
ffffff8008756acc: ff0300f9  str xzr, [sp]
ffffff8008756ad0: 89420191  add x9, x20, #0x50
ffffff8008756ad4: e81f40b9  ldr w8, [sp, #0x1c]
ffffff8008756ad8: 310180f9  prfm pstl1strm, [x9]
ffffff8008756adc: 2a7d5fc8  ldxr x10, [x9]
ffffff8008756ae0: 4a01088b  add x10, x10, x8
ffffff8008756ae4: 2a7d0bc8  stxr w11, x10, [x9]
ffffff8008756ae8: abffff35  cbnz w11, #0xffffff8008756adc
ffffff8008756aec: 880240f9  ldr x8, [x20]
ffffff8008756af0: 164138d5  mrs x22, sp_el0
ffffff8008756af4: c91a40b9  ldr w9, [x22, #0x18]
ffffff8008756af8: f8031b2a  mov w24, w27
ffffff8008756afc: f7031b2a  mov w23, w27
ffffff8008756b00: 1b513b8b  add x27, x8, w27, uxtw #4
ffffff8008756b04: 29050011  add w9, w9, #1
ffffff8008756b08: c91a00b9  str w9, [x22, #0x18]
ffffff8008756b0c: 61230091  add x1, x27, #8
ffffff8008756b10: 00038052  mov w0, #0x18
ffffff8008756b14: 86872094  bl #0xffffff8008f7892c // test_and_set_bit+0x0
ffffff8008756b18: 00020034  cbz w0, #0xffffff8008756b58
ffffff8008756b1c: c81a40b9  ldr w8, [x22, #0x18]
ffffff8008756b20: 08050071  subs w8, w8, #1
ffffff8008756b24: c81a00b9  str w8, [x22, #0x18]
ffffff8008756b28: 61000054  b.ne #0xffffff8008756b34
ffffff8008756b2c: c80240f9  ldr x8, [x22]
ffffff8008756b30: 08010837  tbnz w8, #1, #0xffffff8008756b50
ffffff8008756b34: 3f2003d5  yield
ffffff8008756b38: 688340f8  ldur x8, [x27, #8]
ffffff8008756b3c: c8ffc737  tbnz w8, #0x18, #0xffffff8008756b34
ffffff8008756b40: c81a40b9  ldr w8, [x22, #0x18]
ffffff8008756b44: 08050011  add w8, w8, #1
ffffff8008756b48: c81a00b9  str w8, [x22, #0x18]
ffffff8008756b4c: f0ffff17  b #0xffffff8008756b0c // zram_bvec_rw+0xa8c
ffffff8008756b50: 90f02094  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff8008756b54: f8ffff17  b #0xffffff8008756b34 // zram_bvec_rw+0xab4
ffffff8008756b58: e00314aa  mov x0, x20
ffffff8008756b5c: e10318aa  mov x1, x24
ffffff8008756b60: e4000094  bl #0xffffff8008756ef0 // zram_free_page+0x0
ffffff8008756b64: e81f40b9  ldr w8, [sp, #0x1c]
ffffff8008756b68: 1f054071  cmp w8, #1, lsl #12
ffffff8008756b6c: 81010054  b.ne #0xffffff8008756b9c
ffffff8008756b70: e80314aa  mov x8, x20
ffffff8008756b74: 090549f8  ldr x9, [x8], #0x90
ffffff8008756b78: 2911188b  add x9, x9, x24, lsl #4
ffffff8008756b7c: 2a0540f9  ldr x10, [x9, #8]
ffffff8008756b80: 4a0164b2  orr x10, x10, #0x10000000
ffffff8008756b84: 2a0500f9  str x10, [x9, #8]
ffffff8008756b88: 110180f9  prfm pstl1strm, [x8]
ffffff8008756b8c: 097d5fc8  ldxr x9, [x8]
ffffff8008756b90: 29050091  add x9, x9, #1
ffffff8008756b94: 097d0ac8  stxr w10, x9, [x8]
ffffff8008756b98: aaffff35  cbnz w10, #0xffffff8008756b8c
ffffff8008756b9c: fb03172a  mov w27, w23
ffffff8008756ba0: 5a040034  cbz w26, #0xffffff8008756c28
ffffff8008756ba4: 880240f9  ldr x8, [x20]
ffffff8008756ba8: 09ef7cd3  lsl x9, x24, #4
ffffff8008756bac: ec0340f9  ldr x12, [sp]
ffffff8008756bb0: 2b008052  mov w11, #1
ffffff8008756bb4: 0801098b  add x8, x8, x9
ffffff8008756bb8: 6b21cc9a  lsl x11, x11, x12
ffffff8008756bbc: 0a0540f9  ldr x10, [x8, #8]
ffffff8008756bc0: 4a010baa  orr x10, x10, x11
ffffff8008756bc4: 0a0500f9  str x10, [x8, #8]
ffffff8008756bc8: 880240f9  ldr x8, [x20]
ffffff8008756bcc: 156929f8  str x21, [x8, x9]
ffffff8008756bd0: 20000014  b #0xffffff8008756c50 // zram_bvec_rw+0xbd0
ffffff8008756bd4: e8e67ad3  lsl x8, x23, #6
ffffff8008756bd8: 00655ab2  orr x0, x8, #0xffffffc000000000
ffffff8008756bdc: e10319aa  mov x1, x25
ffffff8008756be0: 02408052  mov w2, #0x200
ffffff8008756be4: 83cf2094  bl #0xffffff8008f8a9f0 // memset64+0x0
ffffff8008756be8: 880240f9  ldr x8, [x20]
ffffff8008756bec: 00038052  mov w0, #0x18
ffffff8008756bf0: bf3b03d5  dmb ish
ffffff8008756bf4: 0811158b  add x8, x8, x21, lsl #4
ffffff8008756bf8: 01210091  add x1, x8, #8
ffffff8008756bfc: 1a872094  bl #0xffffff8008f78864 // clear_bit+0x0
ffffff8008756c00: c81a40b9  ldr w8, [x22, #0x18]
ffffff8008756c04: 08050071  subs w8, w8, #1
ffffff8008756c08: c81a00b9  str w8, [x22, #0x18]
ffffff8008756c0c: e0080054  b.eq #0xffffff8008756d28
ffffff8008756c10: f7031f2a  mov w23, wzr
ffffff8008756c14: 48000014  b #0xffffff8008756d34 // zram_bvec_rw+0xcb4
ffffff8008756c18: c80240f9  ldr x8, [x22]
ffffff8008756c1c: 97008012  mov w23, #-5
ffffff8008756c20: a8080836  tbz w8, #1, #0xffffff8008756d34
ffffff8008756c24: 3f000014  b #0xffffff8008756d20 // zram_bvec_rw+0xca0
ffffff8008756c28: 880240f9  ldr x8, [x20]
ffffff8008756c2c: 09ef7cd3  lsl x9, x24, #4
ffffff8008756c30: ea1f40b9  ldr w10, [sp, #0x1c]
ffffff8008756c34: 196929f8  str x25, [x8, x9]
ffffff8008756c38: 880240f9  ldr x8, [x20]
ffffff8008756c3c: 0801098b  add x8, x8, x9
ffffff8008756c40: 090540f9  ldr x9, [x8, #8]
ffffff8008756c44: 299d6892  and x9, x9, #0xffffffffff000000
ffffff8008756c48: 29010aaa  orr x9, x9, x10
ffffff8008756c4c: 090500f9  str x9, [x8, #8]
ffffff8008756c50: 880240f9  ldr x8, [x20]
ffffff8008756c54: 00038052  mov w0, #0x18
ffffff8008756c58: bf3b03d5  dmb ish
ffffff8008756c5c: 0811188b  add x8, x8, x24, lsl #4
ffffff8008756c60: 01210091  add x1, x8, #8
ffffff8008756c64: 00872094  bl #0xffffff8008f78864 // clear_bit+0x0
ffffff8008756c68: c81a40b9  ldr w8, [x22, #0x18]
ffffff8008756c6c: 08050071  subs w8, w8, #1
ffffff8008756c70: c81a00b9  str w8, [x22, #0x18]
ffffff8008756c74: fa0b40f9  ldr x26, [sp, #0x10]
ffffff8008756c78: 61000054  b.ne #0xffffff8008756c84
ffffff8008756c7c: c80240f9  ldr x8, [x22]
ffffff8008756c80: c8110837  tbnz w8, #1, #0xffffff8008756eb8
ffffff8008756c84: f7031f2a  mov w23, wzr
ffffff8008756c88: 88620291  add x8, x20, #0x98
ffffff8008756c8c: 110180f9  prfm pstl1strm, [x8]
ffffff8008756c90: 097d5fc8  ldxr x9, [x8]
ffffff8008756c94: 29050091  add x9, x9, #1
ffffff8008756c98: 097d0ac8  stxr w10, x9, [x8]
ffffff8008756c9c: aaffff35  cbnz w10, #0xffffff8008756c90
ffffff8008756ca0: f5031b2a  mov w21, w27
ffffff8008756ca4: 26000014  b #0xffffff8008756d3c // zram_bvec_rw+0xcbc
ffffff8008756ca8: 800a40f9  ldr x0, [x20, #0x10]
ffffff8008756cac: 8dfaff97  bl #0xffffff80087556e0 // zcomp_stream_get+0x0
ffffff8008756cb0: e8e67ad3  lsl x8, x23, #6
ffffff8008756cb4: 03655ab2  orr x3, x8, #0xffffffc000000000
ffffff8008756cb8: e1031baa  mov x1, x27
ffffff8008756cbc: e2031a2a  mov w2, w26
ffffff8008756cc0: acfaff97  bl #0xffffff8008755770 // zcomp_decompress+0x0
ffffff8008756cc4: 880a40f9  ldr x8, [x20, #0x10]
ffffff8008756cc8: fa03002a  mov w26, w0
ffffff8008756ccc: e00308aa  mov x0, x8
ffffff8008756cd0: 8cfaff97  bl #0xffffff8008755700 // zcomp_stream_put+0x0
ffffff8008756cd4: 7a0f0035  cbnz w26, #0xffffff8008756ec0
ffffff8008756cd8: f7031f2a  mov w23, wzr
ffffff8008756cdc: 800640f9  ldr x0, [x20, #8]
ffffff8008756ce0: e10319aa  mov x1, x25
ffffff8008756ce4: fa0313aa  mov x26, x19
ffffff8008756ce8: be8ced97  bl #0xffffff80082b9fe0 // zs_unmap_object+0x0
ffffff8008756cec: 880240f9  ldr x8, [x20]
ffffff8008756cf0: 00038052  mov w0, #0x18
ffffff8008756cf4: bf3b03d5  dmb ish
ffffff8008756cf8: 0811158b  add x8, x8, x21, lsl #4
ffffff8008756cfc: 01210091  add x1, x8, #8
ffffff8008756d00: d9862094  bl #0xffffff8008f78864 // clear_bit+0x0
ffffff8008756d04: c81a40b9  ldr w8, [x22, #0x18]
ffffff8008756d08: 08050071  subs w8, w8, #1
ffffff8008756d0c: c81a00b9  str w8, [x22, #0x18]
ffffff8008756d10: f30b40b9  ldr w19, [sp, #8]
ffffff8008756d14: 01010054  b.ne #0xffffff8008756d34
ffffff8008756d18: c80240f9  ldr x8, [x22]
ffffff8008756d1c: c8000836  tbz w8, #1, #0xffffff8008756d34
ffffff8008756d20: 1cf02094  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff8008756d24: 04000014  b #0xffffff8008756d34 // zram_bvec_rw+0xcb4
ffffff8008756d28: c80240f9  ldr x8, [x22]
ffffff8008756d2c: f7031f2a  mov w23, wzr
ffffff8008756d30: 88ff0f37  tbnz w8, #1, #0xffffff8008756d20
ffffff8008756d34: 000340f9  ldr x0, [x24]
ffffff8008756d38: b63be597  bl #0xffffff80080a5c10 // flush_dcache_page+0x0
ffffff8008756d3c: 880e40f9  ldr x8, [x20, #0x18]
ffffff8008756d40: e0031aaa  mov x0, x26
ffffff8008756d44: e103132a  mov w1, w19
ffffff8008756d48: e3031caa  mov x3, x28
ffffff8008756d4c: 02210191  add x2, x8, #0x48
ffffff8008756d50: 4ccdf797  bl #0xffffff800854a280 // generic_end_io_acct+0x0
ffffff8008756d54: 880240f9  ldr x8, [x20]
ffffff8008756d58: 164138d5  mrs x22, sp_el0
ffffff8008756d5c: c91a40b9  ldr w9, [x22, #0x18]
ffffff8008756d60: 1811158b  add x24, x8, x21, lsl #4
ffffff8008756d64: 29050011  add w9, w9, #1
ffffff8008756d68: c91a00b9  str w9, [x22, #0x18]
ffffff8008756d6c: 01230091  add x1, x24, #8
ffffff8008756d70: 00038052  mov w0, #0x18
ffffff8008756d74: ee862094  bl #0xffffff8008f7892c // test_and_set_bit+0x0
ffffff8008756d78: 00020034  cbz w0, #0xffffff8008756db8
ffffff8008756d7c: c81a40b9  ldr w8, [x22, #0x18]
ffffff8008756d80: 08050071  subs w8, w8, #1
ffffff8008756d84: c81a00b9  str w8, [x22, #0x18]
ffffff8008756d88: 61000054  b.ne #0xffffff8008756d94
ffffff8008756d8c: c80240f9  ldr x8, [x22]
ffffff8008756d90: 08010837  tbnz w8, #1, #0xffffff8008756db0
ffffff8008756d94: 3f2003d5  yield
ffffff8008756d98: 088340f8  ldur x8, [x24, #8]
ffffff8008756d9c: c8ffc737  tbnz w8, #0x18, #0xffffff8008756d94
ffffff8008756da0: c81a40b9  ldr w8, [x22, #0x18]
ffffff8008756da4: 08050011  add w8, w8, #1
ffffff8008756da8: c81a00b9  str w8, [x22, #0x18]
ffffff8008756dac: f0ffff17  b #0xffffff8008756d6c // zram_bvec_rw+0xcec
ffffff8008756db0: f8ef2094  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff8008756db4: f8ffff17  b #0xffffff8008756d94 // zram_bvec_rw+0xd14
ffffff8008756db8: 880240f9  ldr x8, [x20]
ffffff8008756dbc: a9ee7cd3  lsl x9, x21, #4
ffffff8008756dc0: 00038052  mov w0, #0x18
ffffff8008756dc4: 0801098b  add x8, x8, x9
ffffff8008756dc8: 0a0540f9  ldr x10, [x8, #8]
ffffff8008756dcc: 4af96292  and x10, x10, #0xffffffffdfffffff
ffffff8008756dd0: 0a0500f9  str x10, [x8, #8]
ffffff8008756dd4: 880240f9  ldr x8, [x20]
ffffff8008756dd8: bf3b03d5  dmb ish
ffffff8008756ddc: 0801098b  add x8, x8, x9
ffffff8008756de0: 01210091  add x1, x8, #8
ffffff8008756de4: a0862094  bl #0xffffff8008f78864 // clear_bit+0x0
ffffff8008756de8: c81a40b9  ldr w8, [x22, #0x18]
ffffff8008756dec: 08050071  subs w8, w8, #1
ffffff8008756df0: c81a00b9  str w8, [x22, #0x18]
ffffff8008756df4: 61000054  b.ne #0xffffff8008756e00
ffffff8008756df8: c80240f9  ldr x8, [x22]
ffffff8008756dfc: a8030837  tbnz w8, #1, #0xffffff8008756e70
ffffff8008756e00: e003172a  mov w0, w23
ffffff8008756e04: d703f837  tbnz w23, #0x1f, #0xffffff8008756e7c
ffffff8008756e08: 897600d0  adrp x9, #0xffffff8009628000
ffffff8008756e0c: a8035ff8  ldur x8, [x29, #-0x10]
ffffff8008756e10: 295144f9  ldr x9, [x9, #0x8a0]
ffffff8008756e14: 3f0108eb  cmp x9, x8
ffffff8008756e18: 41060054  b.ne #0xffffff8008756ee0
ffffff8008756e1c: ffc30891  add sp, sp, #0x230
ffffff8008756e20: f44f45a9  ldp x20, x19, [sp, #0x50]
ffffff8008756e24: f65744a9  ldp x22, x21, [sp, #0x40]
ffffff8008756e28: f85f43a9  ldp x24, x23, [sp, #0x30]
ffffff8008756e2c: fa6742a9  ldp x26, x25, [sp, #0x20]
ffffff8008756e30: fc6f41a9  ldp x28, x27, [sp, #0x10]
ffffff8008756e34: fd7bc6a8  ldp x29, x30, [sp], #0x60
ffffff8008756e38: c0035fd6  ret
ffffff8008756e3c: 880a40f9  ldr x8, [x20, #0x10]
ffffff8008756e40: f803002a  mov w24, w0
ffffff8008756e44: e00308aa  mov x0, x8
ffffff8008756e48: 2efaff97  bl #0xffffff8008755700 // zcomp_stream_put+0x0
ffffff8008756e4c: a06b00b0  adrp x0, #0xffffff80094cb000
ffffff8008756e50: 00400e91  add x0, x0, #0x390
ffffff8008756e54: e103182a  mov w1, w24
ffffff8008756e58: b27ee797  bl #0xffffff8008136920 // printk+0x0
ffffff8008756e5c: 800640f9  ldr x0, [x20, #8]
ffffff8008756e60: e10319aa  mov x1, x25
ffffff8008756e64: 8b8fed97  bl #0xffffff80082bac90 // zs_free+0x0
ffffff8008756e68: f703182a  mov w23, w24
ffffff8008756e6c: dafeff17  b #0xffffff80087569d4 // zram_bvec_rw+0x954
ffffff8008756e70: c8ef2094  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff8008756e74: e003172a  mov w0, w23
ffffff8008756e78: 97fcff36  tbz w23, #0x1f, #0xffffff8008756e08
ffffff8008756e7c: 13010037  tbnz w19, #0, #0xffffff8008756e9c
ffffff8008756e80: 88a20191  add x8, x20, #0x68
ffffff8008756e84: 110180f9  prfm pstl1strm, [x8]
ffffff8008756e88: 097d5fc8  ldxr x9, [x8]
ffffff8008756e8c: 29050091  add x9, x9, #1
ffffff8008756e90: 097d0ac8  stxr w10, x9, [x8]
ffffff8008756e94: aaffff35  cbnz w10, #0xffffff8008756e88
ffffff8008756e98: dcffff17  b #0xffffff8008756e08 // zram_bvec_rw+0xd88
ffffff8008756e9c: 88c20191  add x8, x20, #0x70
ffffff8008756ea0: 110180f9  prfm pstl1strm, [x8]
ffffff8008756ea4: 097d5fc8  ldxr x9, [x8]
ffffff8008756ea8: 29050091  add x9, x9, #1
ffffff8008756eac: 097d0ac8  stxr w10, x9, [x8]
ffffff8008756eb0: aaffff35  cbnz w10, #0xffffff8008756ea4
ffffff8008756eb4: d5ffff17  b #0xffffff8008756e08 // zram_bvec_rw+0xd88
ffffff8008756eb8: b6ef2094  bl #0xffffff8008f92d90 // preempt_schedule+0x0
ffffff8008756ebc: 72ffff17  b #0xffffff8008756c84 // zram_bvec_rw+0xc04
ffffff8008756ec0: 000021d4  brk #0x800
ffffff8008756ec4: e21b40b9  ldr w2, [sp, #0x18]
ffffff8008756ec8: e07200d0  adrp x0, #0xffffff80095b4000
ffffff8008756ecc: 00081c91  add x0, x0, #0x702
ffffff8008756ed0: e1031a2a  mov w1, w26
ffffff8008756ed4: f7031a2a  mov w23, w26
ffffff8008756ed8: 927ee797  bl #0xffffff8008136920 // printk+0x0
ffffff8008756edc: 80ffff17  b #0xffffff8008756cdc // zram_bvec_rw+0xc5c
ffffff8008756ee0: 8079e597  bl #0xffffff80080b54e0 // __stack_chk_fail+0x0
ffffff8008756ee4: 1f2003d5  nop
ffffff8008756ee8: 1f2003d5  nop
ffffff8008756eec: 1f2003d5  nop
