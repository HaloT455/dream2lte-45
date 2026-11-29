// ksu_handle_execveat VA=0xffffff8008ca0b60 Image offset=0xc20b60
// Static disassembly; next-symbol boundary, not DWARF extent.
ffffff8008ca0b60: fd7bbca9  stp x29, x30, [sp, #-0x40]!
ffffff8008ca0b64: f70b00f9  str x23, [sp, #0x10]
ffffff8008ca0b68: fd030091  mov x29, sp
ffffff8008ca0b6c: f65702a9  stp x22, x21, [sp, #0x20]
ffffff8008ca0b70: f50302aa  mov x21, x2
ffffff8008ca0b74: f44f03a9  stp x20, x19, [sp, #0x30]
ffffff8008ca0b78: f30304aa  mov x19, x4
ffffff8008ca0b7c: f40303aa  mov x20, x3
ffffff8008ca0b80: f60301aa  mov x22, x1
ffffff8008ca0b84: f70300aa  mov x23, x0
ffffff8008ca0b88: ae190094  bl #0xffffff8008ca7240 // ksu_handle_execveat_ksud+0x0
ffffff8008ca0b8c: d60000b4  cbz x22, #0xffffff8008ca0ba4
ffffff8008ca0b90: c00240f9  ldr x0, [x22]
ffffff8008ca0b94: 1f0440b1  cmn x0, #1, lsl #12
ffffff8008ca0b98: 68000054  b.hi #0xffffff8008ca0ba4
ffffff8008ca0b9c: e10314aa  mov x1, x20
ffffff8008ca0ba0: ac3a0094  bl #0xffffff8008caf650 // ksu_adb_root_handle_execve_filename+0x0
ffffff8008ca0ba4: e00317aa  mov x0, x23
ffffff8008ca0ba8: e10316aa  mov x1, x22
ffffff8008ca0bac: e20315aa  mov x2, x21
ffffff8008ca0bb0: e30314aa  mov x3, x20
ffffff8008ca0bb4: e40313aa  mov x4, x19
ffffff8008ca0bb8: 5e020094  bl #0xffffff8008ca1530 // ksu_handle_execveat_sucompat+0x0
ffffff8008ca0bbc: f44f43a9  ldp x20, x19, [sp, #0x30]
ffffff8008ca0bc0: f65742a9  ldp x22, x21, [sp, #0x20]
ffffff8008ca0bc4: f70b40f9  ldr x23, [sp, #0x10]
ffffff8008ca0bc8: fd7bc4a8  ldp x29, x30, [sp], #0x40
ffffff8008ca0bcc: c0035fd6  ret
