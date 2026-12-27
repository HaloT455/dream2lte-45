#!/usr/bin/env python3
"""Compile actual ION system heap shrink loop, exercise count vs scan semantics."""
from pathlib import Path
import re, subprocess, tempfile
root=Path(__file__).resolve().parents[1]
s=(root/'drivers/staging/android/ion/ion_system_heap.c').read_text()
m=re.search(r'^static int ion_system_heap_shrink\([^;]+?\n\{',s,re.M)
assert m
fn=s[m.start():s.index('\n}',m.start())+2]
pre=r'''
#include <assert.h>
#include <stddef.h>
#include <stdio.h>
#include <stdint.h>
typedef unsigned gfp_t;
struct ion_heap {int unused;};
struct ion_page_pool {int units,order;};
struct ion_system_heap {struct ion_heap heap; struct ion_page_pool **pools;};
#define container_of(p,t,m) ((t*)((char*)(p)-offsetof(t,m)))
static const int num_orders=3;
static int actual_freed,count_calls,scan_calls;
static int ion_page_pool_shrink(struct ion_page_pool *p,gfp_t mask,int n){
    if(n==0){count_calls++;return p->units<<p->order;}
    assert(n>0);scan_calls++;
    int freed=0;
    while(p->units&&freed<n){p->units--;freed+=1<<p->order;}
    actual_freed+=freed;return freed;
}
'''
test=r'''
int main(void){
    struct ion_page_pool p[6],*pointers[6];
    struct ion_system_heap h={{0},pointers};
    unsigned state=4554;
    for(int i=0;i<6;i++){pointers[i]=&p[i];p[i].order=(i%3==0)?8:(i%3==1)?4:0;}
    for(int c=0;c<200000;c++){
        int total=0;
        for(int i=0;i<6;i++){state=1664525u*state+1013904223u;p[i].units=(state>>16)%11;total+=p[i].units<<p[i].order;}
        int request=c%3==0?0:c%3==1?256:1+(state%2500);
        actual_freed=count_calls=scan_calls=0;
        int got=ion_system_heap_shrink(&h.heap,0,request);
        if(!request){assert(got==total&&count_calls==6&&!actual_freed&&!scan_calls);}
        else{
            assert(!count_calls&&got==actual_freed&&got<=total);
            assert(got>=request||got==total);
            assert(got-request<=255);
            int left=0;for(int i=0;i<6;i++)left+=p[i].units<<p[i].order;
            assert(got==total-left);
        }
    }
    puts("PASS: PoolBudget 200000 count/scan cases; no false reclaim credit");
}
'''
with tempfile.TemporaryDirectory() as d:
    p=Path(d)/'test.c'; e=Path(d)/'test'
    p.write_text(pre+'\n'+fn+'\n'+test)
    subprocess.run(['cc','-std=c99','-O2','-g','-fsanitize=undefined','-fno-sanitize-recover=all',str(p),'-o',str(e)],check=True)
    subprocess.run([str(e)],check=True)
