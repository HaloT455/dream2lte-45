#!/usr/bin/env python3
"""Run actual NG03 RBIN mode/expiry C functions with mocked kernel primitives.

This validates policy state transitions, lock scope and a reentrant wake path;
it is not a device memory stress test.
"""
from pathlib import Path
import re
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parents[1]
source=(ROOT/"mm/vmscan.c").read_text()
names=("set_rbin_alloc_policy_locked","wake_rbin_alloc_policy",
       "test_and_set_mem_boost_timeout","mem_boost_mode_store")
def function(name):
    m=re.search(r"^(?:static )?[^\n]*\b"+name+r"\(",source,re.M)
    if not m:
        raise ValueError(name)
    return source[m.start():source.index("\n}",m.start())+2]

preamble=r'''
#include <stdbool.h>
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <sys/types.h>
#define CONFIG_ION_RBIN_HEAP 1
#define HZ 100UL
#define MEM_BOOST_MAX_TIME (5 * HZ)
#define GFP_KERNEL 0
#define gfp_zone(gfp) (gfp)
enum mem_boost { NO_BOOST, BOOST_MID=1, BOOST_HIGH=2 };
enum rbin_alloc_policy { RBIN_ALLOW, RBIN_DENY };
static int mem_boost_mode=NO_BOOST, mem_boost_lock;
static unsigned long last_mode_change, jiffies;
static int shrink_calls, reclaim_calls, kswapd_calls;
static int cancel_during_prereclaim;
struct zone { int rbin_alloc; };
struct kobject {};
struct kobj_attribute {};
static struct zone zones[2];
#define for_each_populated_zone(z) for ((z)=zones;(z)<zones+2;(z)++)
#define READ_ONCE(a) (a)
#define WRITE_ONCE(a,b) ((a)=(b))
#define time_after(a,b) ((long)((b)-(a))<0)
#define spin_lock_irqsave(lock,flags) do { (flags)=0; assert(!*(lock)); *(lock)=1; } while(0)
#define spin_unlock_irqrestore(lock,flags) do { (void)(flags); assert(*(lock)); *(lock)=0; } while(0)
#define trace_printk(...) do {} while(0)
static void atomic_set(int *p,int v) { assert(mem_boost_lock); *p=v; }
static int kstrtoint(const char *s,int base,int *v) {
    char *end; long n=strtol(s,&end,base);
    if (*end || s==end || n<-1000 || n>1000) return -EINVAL;
    *v=(int)n; return 0;
}
void test_and_set_mem_boost_timeout(void);
static ssize_t mem_boost_mode_store(struct kobject *,struct kobj_attribute *,const char *,size_t);
static void wakeup_kswapd(struct zone *z,int order,int classzone) {
    assert(!mem_boost_lock); kswapd_calls++;
    test_and_set_mem_boost_timeout(); /* existing callback re-enters timeout */
}
static void wake_ion_rbin_heap_shrink(void) {
    assert(!mem_boost_lock); shrink_calls++;
}
static void wake_ion_rbin_heap_prereclaim(void) {
    assert(!mem_boost_lock); reclaim_calls++;
    if (cancel_during_prereclaim) {
        cancel_during_prereclaim=0;
        assert(mem_boost_mode_store(NULL,NULL,"0",1)==1);
    }
}
'''
tests=r'''
static void set(const char *v) {
    assert(mem_boost_mode_store(NULL,NULL,v,strlen(v))==(ssize_t)strlen(v));
    int expected=mem_boost_mode==BOOST_HIGH?RBIN_DENY:RBIN_ALLOW;
    assert(zones[0].rbin_alloc==expected && zones[1].rbin_alloc==expected);
    assert(!mem_boost_lock);
}
int main(void) {
    jiffies=10; set("2"); assert(reclaim_calls==1 && kswapd_calls==2);
    jiffies=11; set("0"); assert(shrink_calls==1);
    jiffies+=MEM_BOOST_MAX_TIME+1; test_and_set_mem_boost_timeout();
    assert(shrink_calls==1); /* no delayed retry needed to release RBIN */
    set("2"); set("1"); assert(shrink_calls==2);
    set("0"); assert(shrink_calls==2); /* redundant cancellation stays quiet */
    set("2"); jiffies+=MEM_BOOST_MAX_TIME;
    test_and_set_mem_boost_timeout();
    assert(mem_boost_mode==BOOST_HIGH && zones[0].rbin_alloc==RBIN_DENY);
    jiffies++; test_and_set_mem_boost_timeout();
    assert(mem_boost_mode==NO_BOOST && zones[0].rbin_alloc==RBIN_ALLOW);
    assert(shrink_calls==3);
    set("2"); jiffies+=MEM_BOOST_MAX_TIME-1; set("2"); jiffies+=2;
    test_and_set_mem_boost_timeout();
    assert(mem_boost_mode==BOOST_HIGH && zones[0].rbin_alloc==RBIN_DENY);
    assert(mem_boost_mode_store(NULL,NULL,"3",1)==-EINVAL);
    set("0");
    cancel_during_prereclaim=1; set("2");
    assert(mem_boost_mode==NO_BOOST && zones[1].rbin_alloc==RBIN_ALLOW);
    puts("PASS: explicit HIGH cancellation/downgrade, timeout, refresh and reentrant ION wake");
    return 0;
}
'''
with tempfile.TemporaryDirectory() as tmp:
    p=Path(tmp)/"test.c"; out=Path(tmp)/"test"
    p.write_text(preamble+"\n"+"\n".join(map(function,names))+"\n"+tests)
    subprocess.run(["cc","-std=gnu11","-Wall","-Wextra","-Werror","-Wno-unused-parameter",
                    "-fsanitize=undefined","-fno-sanitize-recover=all",str(p),"-o",str(out)],check=True)
    subprocess.run([str(out)],check=True)
