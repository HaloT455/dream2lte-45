// sugov_init VA=0xffffff800811e320 Image offset=0x9e320
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff800811e320: ff4301d1  sub sp, sp, #0x50
ffffff800811e324: 48a800d0  adrp x8, #0xffffff8009628000
ffffff800811e328: fd7b01a9  stp x29, x30, [sp, #0x10]
ffffff800811e32c: f71300f9  str x23, [sp, #0x20]
ffffff800811e330: fd430091  add x29, sp, #0x10
ffffff800811e334: f65703a9  stp x22, x21, [sp, #0x30]
ffffff800811e338: 085144f9  ldr x8, [x8, #0x8a0]
ffffff800811e33c: f44f04a9  stp x20, x19, [sp, #0x40]
ffffff800811e340: e80700f9  str x8, [sp, #8]
ffffff800811e344: 082c40f9  ldr x8, [x0, #0x58]
ffffff800811e348: 680000b4  cbz x8, #0xffffff800811e354
ffffff800811e34c: f5018012  mov w21, #-0x10
ffffff800811e350: ac000014  b #0xffffff800811e600 // sugov_init+0x2e0
ffffff800811e354: f30300aa  mov x19, x0
ffffff800811e358: 16912994  bl #0xffffff8008b827b0 // cpufreq_enable_fast_switch+0x0
ffffff800811e35c: 881501f0  adrp x8, #0xffffff800a3d1000
ffffff800811e360: 08811791  add x8, x8, #0x5e0
ffffff800811e364: f40308aa  mov x20, x8
ffffff800811e368: 1f2003d5  nop
ffffff800811e36c: 1f2003d5  nop
ffffff800811e370: 940240f9  ldr x20, [x20]
ffffff800811e374: 9f0208eb  cmp x20, x8
ffffff800811e378: 20020054  b.eq #0xffffff800811e3bc
ffffff800811e37c: 611e40b9  ldr w1, [x19, #0x1c]
ffffff800811e380: 29fc0011  add w9, w1, #0x3f
ffffff800811e384: 3f000071  cmp w1, #0
ffffff800811e388: 29b1811a  csel w9, w9, w1, lt
ffffff800811e38c: 297d0613  asr w9, w9, #6
ffffff800811e390: 89ce298b  add x9, x20, w9, sxtw #3
ffffff800811e394: 290d40f9  ldr x9, [x9, #0x18]
ffffff800811e398: 2925c19a  lsr x9, x9, x1
ffffff800811e39c: a9fe0736  tbz w9, #0, #0xffffff800811e370
ffffff800811e3a0: f40000b4  cbz x20, #0xffffff800811e3bc
ffffff800811e3a4: 821a40b9  ldr w2, [x20, #0x18]
ffffff800811e3a8: a09d00d0  adrp x0, #0xffffff80094d4000
ffffff800811e3ac: 00243691  add x0, x0, #0xd89
ffffff800811e3b0: 5c610094  bl #0xffffff8008136920 // printk+0x0
ffffff800811e3b4: 940a40f9  ldr x20, [x20, #0x10]
ffffff800811e3b8: f40100b5  cbnz x20, #0xffffff800811e3f4
ffffff800811e3bc: 48a800d0  adrp x8, #0xffffff8009628000
ffffff800811e3c0: 01189052  mov w1, #0x80c0
ffffff800811e3c4: 0128a072  movk w1, #0x140, lsl #16
ffffff800811e3c8: 021f8052  mov w2, #0xf8
ffffff800811e3cc: 006545f9  ldr x0, [x8, #0xac8]
ffffff800811e3d0: 641a0694  bl #0xffffff80082a4d60 // kmem_cache_alloc_trace+0x0
ffffff800811e3d4: 400300b4  cbz x0, #0xffffff800811e43c
ffffff800811e3d8: 68064539  ldrb w8, [x19, #0x141]
ffffff800811e3dc: f40300aa  mov x20, x0
ffffff800811e3e0: 690c8052  mov w9, #0x63
ffffff800811e3e4: 130000f9  str x19, [x0]
ffffff800811e3e8: 1f2000b9  str wzr, [x0, #0x20]
ffffff800811e3ec: e90700b9  str w9, [sp, #4]
ffffff800811e3f0: 08080036  tbz w8, #0, #0xffffff800811e4f0
ffffff800811e3f4: 801501f0  adrp x0, #0xffffff800a3d1000
ffffff800811e3f8: 00401691  add x0, x0, #0x590
ffffff800811e3fc: 3dda3994  bl #0xffffff8008f94cf0 // mutex_lock+0x0
ffffff800811e400: 37240190  adrp x23, #0xffffff800a5a2000
ffffff800811e404: e8ea45f9  ldr x8, [x23, #0xbd0]
ffffff800811e408: e80100b4  cbz x8, #0xffffff800811e444
ffffff800811e40c: 118f2994  bl #0xffffff8008b82050 // have_governor_per_policy+0x0
ffffff800811e410: a0130037  tbnz w0, #0, #0xffffff800811e684
ffffff800811e414: e0ea45f9  ldr x0, [x23, #0xbd0]
ffffff800811e418: 81420091  add x1, x20, #0x10
ffffff800811e41c: 742e00f9  str x20, [x19, #0x58]
ffffff800811e420: 800600f9  str x0, [x20, #8]
ffffff800811e424: 03a92994  bl #0xffffff8008b88830 // gov_attr_set_get+0x0
ffffff800811e428: 801501f0  adrp x0, #0xffffff800a3d1000
ffffff800811e42c: 00401691  add x0, x0, #0x590
ffffff800811e430: 48da3994  bl #0xffffff8008f94d50 // mutex_unlock+0x0
ffffff800811e434: f5031f2a  mov w21, wzr
ffffff800811e438: 72000014  b #0xffffff800811e600 // sugov_init+0x2e0
ffffff800811e43c: 75018012  mov w21, #-0xc
ffffff800811e440: 6a000014  b #0xffffff800811e5e8 // sugov_init+0x2c8
ffffff800811e444: 48a800d0  adrp x8, #0xffffff8009628000
ffffff800811e448: 01189052  mov w1, #0x80c0
ffffff800811e44c: 0128a072  movk w1, #0x140, lsl #16
ffffff800811e450: 02118052  mov w2, #0x88
ffffff800811e454: 006545f9  ldr x0, [x8, #0xac8]
ffffff800811e458: 421a0694  bl #0xffffff80082a4d60 // kmem_cache_alloc_trace+0x0
ffffff800811e45c: 800a00b4  cbz x0, #0xffffff800811e5ac
ffffff800811e460: 81420091  add x1, x20, #0x10
ffffff800811e464: f60300aa  mov x22, x0
ffffff800811e468: d6a82994  bl #0xffffff8008b887c0 // gov_attr_set_init+0x0
ffffff800811e46c: f98e2994  bl #0xffffff8008b82050 // have_governor_per_policy+0x0
ffffff800811e470: 40000037  tbnz w0, #0, #0xffffff800811e478
ffffff800811e474: f6ea05f9  str x22, [x23, #0xbd0]
ffffff800811e478: e00313aa  mov x0, x19
ffffff800811e47c: 69912994  bl #0xffffff8008b82a20 // cpufreq_policy_transition_delay_us+0x0
ffffff800811e480: c07a00b9  str w0, [x22, #0x78]
ffffff800811e484: e00313aa  mov x0, x19
ffffff800811e488: 66912994  bl #0xffffff8008b82a20 // cpufreq_policy_transition_delay_us+0x0
ffffff800811e48c: 68224539  ldrb w8, [x19, #0x148]
ffffff800811e490: c07e00b9  str w0, [x22, #0x7c]
ffffff800811e494: e00313aa  mov x0, x19
ffffff800811e498: 742e00f9  str x20, [x19, #0x58]
ffffff800811e49c: c8020239  strb w8, [x22, #0x80]
ffffff800811e4a0: 960600f9  str x22, [x20, #8]
ffffff800811e4a4: f38e2994  bl #0xffffff8008b82070 // get_governor_parent_kobj+0x0
ffffff800811e4a8: e20300aa  mov x2, x0
ffffff800811e4ac: 811501f0  adrp x1, #0xffffff800a3d1000
ffffff800811e4b0: 21c01691  add x1, x1, #0x5b0
ffffff800811e4b4: 43a00090  adrp x3, #0xffffff8009526000
ffffff800811e4b8: 63f43691  add x3, x3, #0xdbd
ffffff800811e4bc: 841501f0  adrp x4, #0xffffff800a3d1000
ffffff800811e4c0: 84e01391  add x4, x4, #0x4f8
ffffff800811e4c4: e00316aa  mov x0, x22
ffffff800811e4c8: 1a8d3994  bl #0xffffff8008f81930 // kobject_init_and_add+0x0
ffffff800811e4cc: e0faff34  cbz w0, #0xffffff800811e428
ffffff800811e4d0: f503002a  mov w21, w0
ffffff800811e4d4: e00316aa  mov x0, x22
ffffff800811e4d8: fa8d3994  bl #0xffffff8008f81cc0 // kobject_put+0x0
ffffff800811e4dc: 7f2e00f9  str xzr, [x19, #0x58]
ffffff800811e4e0: dc8e2994  bl #0xffffff8008b82050 // have_governor_per_policy+0x0
ffffff800811e4e4: 60060037  tbnz w0, #0, #0xffffff800811e5b0
ffffff800811e4e8: ffea05f9  str xzr, [x23, #0xbd0]
ffffff800811e4ec: 31000014  b #0xffffff800811e5b0 // sugov_init+0x290
ffffff800811e4f0: 88a20191  add x8, x20, #0x68
ffffff800811e4f4: 09000090  adrp x9, #0xffffff800811e000
ffffff800811e4f8: 29c12d91  add x9, x9, #0xb70
ffffff800811e4fc: c19c00d0  adrp x1, #0xffffff80094b8000
ffffff800811e500: 21b83d91  add x1, x1, #0xf6e
ffffff800811e504: 22240190  adrp x2, #0xffffff800a5a2000
ffffff800811e508: 42602f91  add x2, x2, #0xbd8
ffffff800811e50c: 80c20291  add x0, x20, #0xb0
ffffff800811e510: 9f7e08a9  stp xzr, xzr, [x20, #0x80]
ffffff800811e514: 883600f9  str x8, [x20, #0x68]
ffffff800811e518: 882607a9  stp x8, x9, [x20, #0x70]
ffffff800811e51c: 7116ff97  bl #0xffffff80080e3ee0 // __kthread_init_worker+0x0
ffffff800811e520: 60220091  add x0, x19, #8
ffffff800811e524: 01018052  mov w1, #8
ffffff800811e528: 0abe1194  bl #0xffffff800858dd50 // find_first_bit+0x0
ffffff800811e52c: e40300aa  mov x4, x0
ffffff800811e530: 1f2003d5  nop
ffffff800811e534: e0cee210  adr x0, #0xffffff80080e3f10
ffffff800811e538: 439d0090  adrp x3, #0xffffff80094c6000
ffffff800811e53c: 63983191  add x3, x3, #0xc66
ffffff800811e540: 81c20291  add x1, x20, #0xb0
ffffff800811e544: 02008012  mov w2, #-1
ffffff800811e548: aa13ff97  bl #0xffffff80080e33f0 // kthread_create_on_node+0x0
ffffff800811e54c: f50300aa  mov x21, x0
ffffff800811e550: 1f0440b1  cmn x0, #1, lsl #12
ffffff800811e554: e9000054  b.ls #0xffffff800811e570
ffffff800811e558: a09d00d0  adrp x0, #0xffffff80094d4000
ffffff800811e55c: 00283791  add x0, x0, #0xdca
ffffff800811e560: e10315aa  mov x1, x21
ffffff800811e564: ef600094  bl #0xffffff8008136920 // printk+0x0
ffffff800811e568: 35030035  cbnz w21, #0xffffff800811e5cc
ffffff800811e56c: a2ffff17  b #0xffffff800811e3f4 // sugov_init+0xd4
ffffff800811e570: e2130091  add x2, sp, #4
ffffff800811e574: e00315aa  mov x0, x21
ffffff800811e578: 21008052  mov w1, #1
ffffff800811e57c: c553ff97  bl #0xffffff80080f3490 // sched_setscheduler_nocheck+0x0
ffffff800811e580: 80050034  cbz w0, #0xffffff800811e630
ffffff800811e584: f603002a  mov w22, w0
ffffff800811e588: e00315aa  mov x0, x21
ffffff800811e58c: 2115ff97  bl #0xffffff80080e3a10 // kthread_stop+0x0
ffffff800811e590: c09f00d0  adrp x0, #0xffffff8009518000
ffffff800811e594: 00b03691  add x0, x0, #0xdac
ffffff800811e598: c1a200d0  adrp x1, #0xffffff8009578000
ffffff800811e59c: 21043f91  add x1, x1, #0xfc1
ffffff800811e5a0: e0600094  bl #0xffffff8008136920 // printk+0x0
ffffff800811e5a4: f503162a  mov w21, w22
ffffff800811e5a8: 09000014  b #0xffffff800811e5cc // sugov_init+0x2ac
ffffff800811e5ac: 75018012  mov w21, #-0xc
ffffff800811e5b0: 880240f9  ldr x8, [x20]
ffffff800811e5b4: 08054539  ldrb w8, [x8, #0x141]
ffffff800811e5b8: a8000037  tbnz w8, #0, #0xffffff800811e5cc
ffffff800811e5bc: 80c20291  add x0, x20, #0xb0
ffffff800811e5c0: c01aff97  bl #0xffffff80080e50c0 // kthread_flush_worker+0x0
ffffff800811e5c4: 807640f9  ldr x0, [x20, #0xe8]
ffffff800811e5c8: 1215ff97  bl #0xffffff80080e3a10 // kthread_stop+0x0
ffffff800811e5cc: 801501f0  adrp x0, #0xffffff800a3d1000
ffffff800811e5d0: 00401691  add x0, x0, #0x590
ffffff800811e5d4: dfd93994  bl #0xffffff8008f94d50 // mutex_unlock+0x0
ffffff800811e5d8: 80420191  add x0, x20, #0x50
ffffff800811e5dc: c9b10294  bl #0xffffff80081cad00 // irq_work_sync+0x0
ffffff800811e5e0: e00314aa  mov x0, x20
ffffff800811e5e4: 27200694  bl #0xffffff80082a6680 // kfree+0x0
ffffff800811e5e8: e00313aa  mov x0, x19
ffffff800811e5ec: a1902994  bl #0xffffff8008b82870 // cpufreq_disable_fast_switch+0x0
ffffff800811e5f0: 60a200b0  adrp x0, #0xffffff800956b000
ffffff800811e5f4: 008c0e91  add x0, x0, #0x3a3
ffffff800811e5f8: e103152a  mov w1, w21
ffffff800811e5fc: c9600094  bl #0xffffff8008136920 // printk+0x0
ffffff800811e600: 49a800d0  adrp x9, #0xffffff8009628000
ffffff800811e604: e80740f9  ldr x8, [sp, #8]
ffffff800811e608: 295144f9  ldr x9, [x9, #0x8a0]
ffffff800811e60c: 3f0108eb  cmp x9, x8
ffffff800811e610: 01040054  b.ne #0xffffff800811e690
ffffff800811e614: e003152a  mov w0, w21
ffffff800811e618: f71340f9  ldr x23, [sp, #0x20]
ffffff800811e61c: f44f44a9  ldp x20, x19, [sp, #0x40]
ffffff800811e620: f65743a9  ldp x22, x21, [sp, #0x30]
ffffff800811e624: fd7b41a9  ldp x29, x30, [sp, #0x10]
ffffff800811e628: ff430191  add sp, sp, #0x50
ffffff800811e62c: c0035fd6  ret
ffffff800811e630: 68264539  ldrb w8, [x19, #0x149]
ffffff800811e634: 957600f9  str x21, [x20, #0xe8]
ffffff800811e638: c8000037  tbnz w8, #0, #0xffffff800811e650
ffffff800811e63c: e0031f2a  mov w0, wzr
ffffff800811e640: 10fb1494  bl #0xffffff800865d280 // cpu_coregroup_mask+0x0
ffffff800811e644: e10300aa  mov x1, x0
ffffff800811e648: e00315aa  mov x0, x21
ffffff800811e64c: fd13ff97  bl #0xffffff80080e3640 // kthread_bind_mask+0x0
ffffff800811e650: 08000090  adrp x8, #0xffffff800811e000
ffffff800811e654: 08412f91  add x8, x8, #0xbd0
ffffff800811e658: 01a400f0  adrp x1, #0xffffff80095a1000
ffffff800811e65c: 21402991  add x1, x1, #0xa50
ffffff800811e660: 22240190  adrp x2, #0xffffff800a5a2000
ffffff800811e664: 42642f91  add x2, x2, #0xbd9
ffffff800811e668: 80420291  add x0, x20, #0x90
ffffff800811e66c: 9f5200b9  str wzr, [x20, #0x50]
ffffff800811e670: 883200f9  str x8, [x20, #0x60]
ffffff800811e674: 7b3c0094  bl #0xffffff800812d860 // __mutex_init+0x0
ffffff800811e678: e00315aa  mov x0, x21
ffffff800811e67c: a954ff97  bl #0xffffff80080f3920 // wake_up_process+0x0
ffffff800811e680: 5dffff17  b #0xffffff800811e3f4 // sugov_init+0xd4
ffffff800811e684: b5028012  mov w21, #-0x16
ffffff800811e688: 000021d4  brk #0x800
ffffff800811e68c: c9ffff17  b #0xffffff800811e5b0 // sugov_init+0x290
ffffff800811e690: 945bfe97  bl #0xffffff80080b54e0 // __stack_chk_fail+0x0
ffffff800811e694: 1f2003d5  nop
ffffff800811e698: 1f2003d5  nop
ffffff800811e69c: 1f2003d5  nop
