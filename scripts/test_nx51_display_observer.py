#!/usr/bin/env python3
"""Check actual driver status convention and trace the observation guard."""
from pathlib import Path
import re
import subprocess
import tempfile
ROOT = Path(__file__).resolve().parents[1]
s = (ROOT/'drivers/video/fbdev/exynos/dpu/decon_core.c').read_text()
fn = s[s.index('int decon_wait_for_vstatus('):]
fn = fn[:fn.index('\n}')]
assert 'return decon_do_sw_recovery(decon, regs);' in fn
assert re.search(r'DPU_EVENT_LOG\(DPU_EVT_DECON_FRAMESTART.*?\n\s*return 1;',fn,re.S)
m = re.search(r'if \((!decon->id && chk_err == 1 && !decon->timeout_irq &&.*?)\)\s*alice_nexus_display_note',s,re.S)
assert m, "observer must execute on normal frame-start path"
expr = m.group(1)
c = '''
#include <assert.h>
#define READ_ONCE(x) (x)
struct d { int id, timeout_irq, frame_cnt, frame_cnt_target, lcd_info; };
static int observe(struct d *decon,int chk_err,int video_emul) {return '''+expr+''';}
int main(void) {
struct d d = {0,0,42,42,1};
assert(observe(&d,1,0));
assert(!observe(&d,0,0));
assert(!observe(&d,-1,0));
assert(!observe(&d,1,1));
d.frame_cnt=41; assert(!observe(&d,1,0)); d.frame_cnt=42;
d.timeout_irq=1; assert(!observe(&d,1,0)); d.timeout_irq=0;
d.id=1; assert(!observe(&d,1,0)); d.id=0;
d.lcd_info=0; assert(!observe(&d,1,0));
}
'''
with tempfile.TemporaryDirectory() as tmp:
    p=Path(tmp)
    (p/'check.c').write_text(c)
    subprocess.run(['cc','-std=c99','-Wall','-Wextra','-Werror',str(p/'check.c'),'-o',str(p/'check')],check=True)
    subprocess.run([str(p/'check')],check=True)
print('PASS: NX51 normal DECON completion observed; failed/recovered/stale/emulated frames rejected')
