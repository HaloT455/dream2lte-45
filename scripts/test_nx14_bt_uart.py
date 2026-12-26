#!/usr/bin/env python3
"""Execute real SICD flow-bit helper against synthetic UMCON values; no device claims."""
from pathlib import Path
import re, subprocess, tempfile
root=Path(__file__).resolve().parents[1]
s=(root/'drivers/tty/serial/samsung.c').read_text()
a=s.index('static unsigned int s3c24xx_bt_sicd_umcon(')
f=s[a:s.index('\n}',a)+2]
notifier=s[s.index('static int s3c24xx_serial_notifier('):s.index('static struct notifier_block s3c24xx_serial_notifier_block')]
for arg in ('true','false'):
    assert notifier.count('s3c24xx_bt_sicd_umcon(ourport, umcon, '+arg+')') == 1
    assert re.search(r'if \(port->line == BLUETOOTH_UART_PORT_LINE\)\s+umcon = s3c24xx_bt_sicd_umcon\(ourport, umcon, '+arg+r'\);\s+else',notifier)
assert 'umcon |= S3C2410_UMCOM_AFC;' in notifier
assert 'umcon &= ~(S3C2410_UMCOM_AFC | S3C2410_UMCOM_RTS_LOW);' in notifier
assert notifier.count('ourport->bt_sicd_flow_valid = false;')==2
startup=s[s.index('static int s3c64xx_serial_startup('):s.index('static void aud_uart_gpio_cfg(')]
assert 'ourport->bt_sicd_flow_valid = false;' in startup
pre='''#include <assert.h>
#include <stdbool.h>
#include <stdio.h>
#define S3C2410_UMCOM_AFC (1U << 4)
#define S3C2410_UMCOM_RTS_LOW (1U << 0)
struct s3c24xx_uart_port { unsigned int bt_sicd_flow; bool bt_sicd_flow_valid; };\n'''
post='''
int main(void) {
 const unsigned int mask=S3C2410_UMCOM_AFC|S3C2410_UMCOM_RTS_LOW;
 for (unsigned int val=0;val<256;val++) {
  struct s3c24xx_uart_port p={0};
  unsigned int during=s3c24xx_bt_sicd_umcon(&p,val,true);
  assert(during==(val&~mask) && p.bt_sicd_flow_valid);
  assert(s3c24xx_bt_sicd_umcon(&p,during,true)==during); /* repeat entry retains first snapshot */
  unsigned int live=during^0x80U;
  assert(s3c24xx_bt_sicd_umcon(&p,live,false)==((live&~mask)|(val&mask)));
  assert(!p.bt_sicd_flow_valid);
  assert(s3c24xx_bt_sicd_umcon(&p,0xA4U,false)==0xA4U); /* unmatched exit */
  (void)s3c24xx_bt_sicd_umcon(&p,val,true);
  p.bt_sicd_flow_valid=false; /* restart/off */
  assert(s3c24xx_bt_sicd_umcon(&p,0xA4U,false)==0xA4U);
 }
 puts("PASS: 256 UMCON values, preserve AFC/RTS, other bits, repeat enter, unmatched exit and restart");
 return 0;
}
'''
with tempfile.TemporaryDirectory() as d:
    c=Path(d)/'test.c'; exe=Path(d)/'test'; c.write_text(pre+f+post)
    subprocess.run(['cc','-std=gnu11','-Wall','-Wextra','-Werror','-fsanitize=undefined','-fno-sanitize-recover=all',str(c),'-o',str(exe)],check=True)
    subprocess.run([str(exe)],check=True)
