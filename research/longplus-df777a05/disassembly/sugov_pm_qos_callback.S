// sugov_pm_qos_callback VA=0xffffff800811de70 Image offset=0x9de70
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff800811de70: fd7bbba9  stp x29, x30, [sp, #-0x50]!
ffffff800811de74: f65703a9  stp x22, x21, [sp, #0x30]
ffffff800811de78: 00008012  mov w0, #-1
ffffff800811de7c: f44f04a9  stp x20, x19, [sp, #0x40]
ffffff800811de80: f30301aa  mov x19, x1
ffffff800811de84: 550040b9  ldr w21, [x2]
ffffff800811de88: 81140190  adrp x1, #0xffffff800a3ad000
ffffff800811de8c: 21403d91  add x1, x1, #0xf50
ffffff800811de90: f90b00f9  str x25, [sp, #0x10]
ffffff800811de94: f85f02a9  stp x24, x23, [sp, #0x20]
ffffff800811de98: fd030091  mov x29, sp
ffffff800811de9c: 09743994  bl #0xffffff8008f7aec0 // cpumask_next+0x0
ffffff800811dea0: 961401b0  adrp x22, #0xffffff800a3ae000
ffffff800811dea4: c87a40b9  ldr w8, [x22, #0x78]
ffffff800811dea8: 1f00086b  cmp w0, w8
ffffff800811deac: 62060054  b.hs #0xffffff800811df78
ffffff800811deb0: 971401b0  adrp x23, #0xffffff800a3ae000
ffffff800811deb4: f7021a91  add x23, x23, #0x680
ffffff800811deb8: 99140190  adrp x25, #0xffffff800a3ad000
ffffff800811debc: 39633d91  add x25, x25, #0xf58
ffffff800811dec0: 94140190  adrp x20, #0xffffff800a3ad000
ffffff800811dec4: 94423d91  add x20, x20, #0xf50
ffffff800811dec8: d8ff0090  adrp x24, #0xffffff800a115000
ffffff800811decc: 18a33491  add x24, x24, #0xd28
ffffff800811ded0: 06000014  b #0xffffff800811dee8 // sugov_pm_qos_callback+0x78
ffffff800811ded4: e10314aa  mov x1, x20
ffffff800811ded8: fa733994  bl #0xffffff8008f7aec0 // cpumask_next+0x0
ffffff800811dedc: c87a40b9  ldr w8, [x22, #0x78]
ffffff800811dee0: 1f00086b  cmp w0, w8
ffffff800811dee4: a2040054  b.hs #0xffffff800811df78
ffffff800811dee8: e8da60f8  ldr x8, [x23, w0, sxtw #3]
ffffff800811deec: 0801188b  add x8, x8, x24
ffffff800811def0: 084940b9  ldr w8, [x8, #0x48]
ffffff800811def4: 1f01156b  cmp w8, w21
ffffff800811def8: e1feff54  b.ne #0xffffff800811ded4
ffffff800811defc: 08fc0011  add w8, w0, #0x3f
ffffff800811df00: 1f000071  cmp w0, #0
ffffff800811df04: 08b1801a  csel w8, w8, w0, lt
ffffff800811df08: 087d0613  asr w8, w8, #6
ffffff800811df0c: 28db68f8  ldr x8, [x25, w8, sxtw #3]
ffffff800811df10: 0825c09a  lsr x8, x8, x0
ffffff800811df14: 08fe0736  tbz w8, #0, #0xffffff800811ded4
ffffff800811df18: 6003f837  tbnz w0, #0x1f, #0xffffff800811df84
ffffff800811df1c: e85a60f8  ldr x8, [x23, w0, uxtw #3]
ffffff800811df20: c9ff0090  adrp x9, #0xffffff800a115000
ffffff800811df24: 29e13591  add x9, x9, #0xd78
ffffff800811df28: 080109ab  adds x8, x8, x9
ffffff800811df2c: c0020054  b.eq #0xffffff800811df84
ffffff800811df30: 080540f9  ldr x8, [x8, #8]
ffffff800811df34: 880200b4  cbz x8, #0xffffff800811df84
ffffff800811df38: 090140f9  ldr x9, [x8]
ffffff800811df3c: 490200b4  cbz x9, #0xffffff800811df84
ffffff800811df40: 144940b9  ldr w20, [x8, #0x48]
ffffff800811df44: e7902994  bl #0xffffff8008b822e0 // cpufreq_cpu_get+0x0
ffffff800811df48: e00100b4  cbz x0, #0xffffff800811df84
ffffff800811df4c: 083c40b9  ldr w8, [x0, #0x3c]
ffffff800811df50: 1f0113eb  cmp x8, x19
ffffff800811df54: 69020054  b.ls #0xffffff800811dfa0
ffffff800811df58: e103142a  mov w1, w20
ffffff800811df5c: e2031f2a  mov w2, wzr
ffffff800811df60: f30300aa  mov x19, x0
ffffff800811df64: 2f972994  bl #0xffffff8008b83c20 // cpufreq_driver_target+0x0
ffffff800811df68: e00313aa  mov x0, x19
ffffff800811df6c: 25912994  bl #0xffffff8008b82400 // cpufreq_cpu_put+0x0
ffffff800811df70: 20008052  mov w0, #1
ffffff800811df74: 05000014  b #0xffffff800811df88 // sugov_pm_qos_callback+0x118
ffffff800811df78: 40a000d0  adrp x0, #0xffffff8009527000
ffffff800811df7c: 00040b91  add x0, x0, #0x2c1
ffffff800811df80: 68620094  bl #0xffffff8008136920 // printk+0x0
ffffff800811df84: 40009052  mov w0, #0x8002
ffffff800811df88: f44f44a9  ldp x20, x19, [sp, #0x40]
ffffff800811df8c: f65743a9  ldp x22, x21, [sp, #0x30]
ffffff800811df90: f85f42a9  ldp x24, x23, [sp, #0x20]
ffffff800811df94: f90b40f9  ldr x25, [sp, #0x10]
ffffff800811df98: fd7bc5a8  ldp x29, x30, [sp], #0x50
ffffff800811df9c: c0035fd6  ret
ffffff800811dfa0: 18912994  bl #0xffffff8008b82400 // cpufreq_cpu_put+0x0
ffffff800811dfa4: f8ffff17  b #0xffffff800811df84 // sugov_pm_qos_callback+0x114
ffffff800811dfa8: 1f2003d5  nop
ffffff800811dfac: 1f2003d5  nop
