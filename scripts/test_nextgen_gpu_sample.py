#!/usr/bin/env python3
"""Execute the real Samsung Mali sample function with deterministic IRQ interleavings.
This is a host regression, not an on-device DVFS or thermal benchmark.
"""
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
P = ROOT / "drivers/gpu/arm/b_r19p0/platform/exynos/gpu_integration_callbacks.c"
source = Path(sys.argv[1]).read_text() if len(sys.argv) > 1 else P.read_text()
match = re.search(r"^int gpu_pm_get_dvfs_utilisation\(", source, re.M)
assert match
func = source[match.start():source.index("\n}", match.start()) + 2]

preamble = r'''
#include <assert.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef uint32_t u32;
typedef uint64_t u64;
typedef int64_t ktime_t;
#define KBASE_PM_TIME_SHIFT 8
#define KBASE_DEBUG_ASSERT(x) assert(x)
struct kbasep_pm_metrics {
    u32 time_busy, time_idle, busy_cl[2], busy_gl;
};
struct kbasep_pm_metrics_state {
    struct kbasep_pm_metrics values;
    ktime_t time_period_start;
    int lock, active_cl_ctx[2];
    bool gpu_active, is_full_compute_util;
    int time_compute_jobs, time_vertex_jobs, time_fragment_jobs;
};
struct kbase_device {
    struct {struct {struct kbasep_pm_metrics_state metrics;} backend;} pm;
};
static struct kbase_device device;
#define M device.pm.backend.metrics
static ktime_t now_ns;
static bool advance_before_lock, inject_after_unlock;
static unsigned lock_count, unlock_count;
static ktime_t ktime_get(void) { return now_ns; }
static ktime_t ktime_sub(ktime_t a, ktime_t b) { return a-b; }
static int64_t ktime_to_ns(ktime_t t) { return t; }
static __attribute__((unused)) u64 div64_u64(u64 x, u64 y) { return x/y; }
static void lock(int *l) {
    assert(!*l);
    if (advance_before_lock) {
        advance_before_lock=false;
        /* Job completion has accounted 3 units and advanced timestamp. */
        now_ns=8*256;
        M.time_period_start=8*256;
        M.values.time_busy+=3;
    }
    *l=1; lock_count++;
}
static void unlock(int *l) {
    assert(*l); *l=0; unlock_count++;
    if (inject_after_unlock) {
        inject_after_unlock=false;
        /* An IRQ after the current sample is released owns next window. */
        M.values.time_busy+=7;
        M.values.busy_gl+=7;
        M.time_compute_jobs+=7;
    }
}
#define spin_lock_irqsave(l,f) do { (f)=0; lock(l); } while(0)
#define spin_unlock_irqrestore(l,f) do { (void)(f); unlock(l); } while(0)
static __attribute__((unused)) int atomic_read(int *p) {return *p;}
static __attribute__((unused)) void atomic_set(int *p,int v) {*p=v;}
static __attribute__((unused)) int atomic_xchg(int *p,int new) {assert(M.lock); int old=*p; *p=new; return old;}
'''
tests = r'''
static void reset(void) {
    memset(&device,0,sizeof(device));
    now_ns=0; advance_before_lock=inject_after_unlock=false;
    lock_count=unlock_count=0;
}
static void check_common(void) {
    int gl=-99,cl[2]={-99,-99};
    reset(); M.values.time_busy=3; M.values.time_idle=7;
    M.values.busy_gl=2; M.values.busy_cl[0]=1;
    M.time_compute_jobs=90; M.time_vertex_jobs=10;
    assert(gpu_pm_get_dvfs_utilisation(&device,&gl,cl)==30);
#ifndef CONFIG_MALI_SEC_CL_BOOST
    assert(gl==66 && cl[0]==33 && cl[1]==0);
#else
    assert(!M.is_full_compute_util);
#endif
    assert(!M.values.time_busy && !M.values.time_idle);
    assert(!M.lock && lock_count==unlock_count);
    assert(gpu_pm_get_dvfs_utilisation(&device,&gl,cl)==-1);
#ifndef CONFIG_MALI_SEC_CL_BOOST
    assert(gl==-1 && cl[0]==-1 && cl[1]==-1);
#endif
}
static void check_timestamp(void) {
    reset(); now_ns=5*256; M.time_period_start=5*256;
    M.gpu_active=false; advance_before_lock=true;
    assert(gpu_pm_get_dvfs_utilisation(&device,NULL,NULL)==100);
    assert(M.time_period_start==8*256);
    reset(); now_ns=5*256; M.time_period_start=8*256;
    M.values.time_busy=3; M.values.time_idle=7;
    assert(gpu_pm_get_dvfs_utilisation(&device,NULL,NULL)==30);
    assert(M.time_period_start==8*256);
}
static void check_producer(void) {
    reset(); M.values.time_busy=3; M.values.time_idle=7;
    M.time_compute_jobs=3; inject_after_unlock=true;
    assert(gpu_pm_get_dvfs_utilisation(&device,NULL,NULL)==30);
    assert(M.values.time_busy==7 && !M.values.time_idle);
#ifdef CONFIG_MALI_SEC_CL_BOOST
    assert(M.time_compute_jobs==7 && M.is_full_compute_util);
#endif
    assert(gpu_pm_get_dvfs_utilisation(&device,NULL,NULL)==100);
}
static void check_wide(void) {
    reset(); M.values.time_busy=60000000; M.values.time_idle=40000000;
    assert(gpu_pm_get_dvfs_utilisation(&device,NULL,NULL)==60);
    reset(); M.values.time_busy=3000000000U; M.values.time_idle=3000000000U;
    M.values.busy_gl=3000000000U; M.values.busy_cl[0]=3000000000U;
    int gl=-99,cl[2]={-99,-99};
    assert(gpu_pm_get_dvfs_utilisation(&device,&gl,cl)==50);
#ifndef CONFIG_MALI_SEC_CL_BOOST
    assert(gl==50 && cl[0]==50 && cl[1]==0);
#endif
}
int main(int argc,char **argv) {
    if(argc!=2) return 2;
    if(!strcmp(argv[1],"common")) check_common();
    else if(!strcmp(argv[1],"timestamp")) check_timestamp();
    else if(!strcmp(argv[1],"producer")) check_producer();
    else if(!strcmp(argv[1],"wide")) check_wide();
    else return 2;
    puts(argv[1]); return 0;
}
'''
with tempfile.TemporaryDirectory() as temp:
    temp = Path(temp)
    c = temp / "probe.c"
    c.write_text(preamble + func + "\n" + tests)
    failed = []
    for cl in (False, True):
        binary = temp / ("cl" if cl else "normal")
        cmd = ["cc", "-std=gnu99", "-Wall", "-Wextra", "-Werror",
               "-Wno-unused-parameter", "-fsanitize=undefined",
               "-fno-sanitize-recover=all"]
        if cl:
            cmd += ["-DCONFIG_MALI_SEC_CL_BOOST"]
        subprocess.run(cmd + [str(c), "-o", str(binary)], check=True)
        for case in ("common", "timestamp", "producer", "wide"):
            r = subprocess.run([str(binary),case],capture_output=True,text=True)
            print(f"CL={int(cl)} {case}: {'PASS' if r.returncode==0 else 'FAIL'}")
            if r.returncode:
                failed.append((cl,case))
                print(r.stderr.strip())
    if failed:
        raise SystemExit(1)
