#!/usr/bin/env python3
"""Run the exact platform entry and suspend counter functions in a host harness."""
from pathlib import Path
import subprocess, tempfile, os, shlex, re
root = Path(__file__).resolve().parents[1]
pm = (root/'drivers/soc/samsung/exynos-pm.c').read_text()
suspend = (root/'kernel/power/suspend.c').read_text()
def function(source, name):
    match = re.search(r'^static [^\n]*\b' + name + r'\(', source, re.M)
    assert match, name
    return source[match.start():source.index('\n}', match.start())+2]
code = r'''
#include <assert.h>
#include <stdbool.h>
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
typedef uint64_t u64;
#include "linux/alice_nexus_modes.h"
typedef int suspend_state_t;
typedef int64_t atomic64_t;
static atomic64_t nexus_mem_buckets[4], nexus_mem_sleep_ns, nexus_mem_fail, nexus_deep_sleep_entries;
#define atomic64_add(n,p) (*(p) += (n))
#define atomic64_inc(p) (++*(p))
#define pr_info(...) ((void)0)
#define EXYNOS_PM_PREFIX "[PM]"
#define SLEEP_VTS_ON 9
static struct { bool is_early_wakeup, is_cp_call; unsigned int cp_call_mode_idx,
    suspend_mode_idx, cp_call_psci_idx, suspend_psci_idx; } info, *pm_info = &info;
static struct { bool test_cp_call, test_early_wakeup; } dbg, *pm_dbg = &dbg;
static int psci_ret, abort_logged;
static bool cp_status = true, cp_call, vts;
static unsigned int prepared, psci_seen;
static bool exynos_check_cp_status(void) { return cp_status; }
static bool abox_is_on(void) { return cp_call; }
static bool vts_is_on(void) { return vts; }
static void exynos_prepare_sys_powerdown(unsigned int mode) { prepared = mode; }
static void arch_send_call_function_single_ipi(int cpu) { (void)cpu; }
static int arm_cpuidle_suspend(unsigned int index) { psci_seen = index; return psci_ret; }
static void log_suspend_abort_reason(const char *fmt, int ret) { (void)fmt; abort_logged = ret; }
'''
code += '\n'.join(function(pm,n) for n in ('exynos_pm_syscore_suspend','exynos_pm_enter'))
code += '\n'+'\n'.join(function(suspend,n) for n in ('nexus_sleep_bucket','nexus_record_mem'))
code += r'''
int main(void) {
    info.suspend_mode_idx=3; info.suspend_psci_idx=5;
    info.cp_call_mode_idx=4; info.cp_call_psci_idx=6;
    assert(exynos_pm_syscore_suspend()==0 && info.is_early_wakeup && prepared==3);
    psci_ret=0; assert(exynos_pm_enter(0)==0 && !info.is_early_wakeup && psci_seen==5);
    assert(exynos_pm_syscore_suspend()==0 && info.is_early_wakeup); /* skipped entry */
    psci_ret=1; assert(exynos_pm_enter(0)==-EAGAIN && info.is_early_wakeup && abort_logged==1);
    psci_ret=-EIO; assert(exynos_pm_enter(0)==-EIO && info.is_early_wakeup && abort_logged==-EIO);
    cp_call=true; assert(exynos_pm_syscore_suspend()==0 && prepared==4);
    psci_ret=0; assert(exynos_pm_enter(0)==0 && psci_seen==6 && !info.is_early_wakeup);
    cp_call=false; vts=true; assert(exynos_pm_syscore_suspend()==0 && prepared==9);
    cp_status=false; assert(exynos_pm_syscore_suspend()==-EINVAL);
    nexus_record_mem(100,100,0); nexus_record_mem(100,10000100,0);
    nexus_record_mem(100,100000100,0); nexus_record_mem(100,1000000100,0);
    nexus_record_mem(100,99,0); nexus_record_mem(100,110,-EIO);
    assert(nexus_mem_buckets[0]==2 && nexus_mem_buckets[1]==1 &&
      nexus_mem_buckets[2]==1 && nexus_mem_buckets[3]==1);
    assert(nexus_mem_fail==1 && nexus_mem_sleep_ns==1110000010);
    assert(nexus_deep_sleep_entries==4);
    puts("PASS: Exynos PSCI 0/positive/errno, skipped entry, CP/VTS, residency buckets");
}
'''
with tempfile.TemporaryDirectory() as tmp:
    f=Path(tmp)/'test.c'; f.write_text(code)
    b=Path(tmp)/'test'
    subprocess.run(shlex.split(os.environ.get('HOSTCC','cc'))+['-std=gnu11','-Wall','-Wextra','-Werror','-Wno-unused-parameter','-fsanitize=undefined','-fno-sanitize-recover=all','-iquote'+str(root/'include'),str(f),'-o',str(b)],check=True)
    subprocess.run([str(b)],check=True)
