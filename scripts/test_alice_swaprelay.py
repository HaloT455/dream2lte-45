#!/usr/bin/env python3
"""Exercise actual ZRAM write and relay functions against deterministic host stubs."""
from pathlib import Path
import re, subprocess, tempfile, os
root = Path(__file__).resolve().parents[1]
src = (root/'drivers/block/zram/zram_drv.c').read_text()
def fn(name):
    m = re.search(r'^static [^\n]*\b'+name+r'\([^;]*?\n\{',src,re.M)
    assert m,name
    return src[m.start():src.index('\n}',m.start())+2]
pre = r'''
#include <assert.h>
#include <stdbool.h>
#include <stdint.h>
#include <string.h>
#include <stdio.h>
#include <errno.h>
#define PAGE_SIZE 4096
#define ALICE_RELAY_SLOTS 2
#define __GFP_KSWAPD_RECLAIM 1
#define __GFP_NOWARN 2
#define __GFP_HIGHMEM 4
#define __GFP_MOVABLE 8
#define __GFP_CMA 16
#define GFP_NOIO 32
#define ZS_MM_WO 0
#define unlikely(x) (x)
#define pr_err(...) ((void)0)
#define spin_lock_irqsave(l,f) do { (f)=0; assert(!*(l)); *(l)=1; } while(0)
#define spin_unlock_irqrestore(l,f) do { (void)(f); assert(*(l)); *(l)=0; } while(0)
typedef uint32_t u32;
enum zram_pageflags {ZRAM_SAME=1,ZRAM_WB,ZRAM_HUGE};
struct page {unsigned char data[PAGE_SIZE];};
struct bio_vec {struct page *bv_page;};
struct bio {int unused;};
struct zcomp_strm {void *buffer;};
struct zram_stats {long same_pages, writestall, relay_fallback, relay_compressed_saved, relay_raw_saved, compr_data_size, huge_pages,pages_stored;};
struct zram {struct zram_stats stats; void *comp,*mem_pool; int relay_lock; unsigned long relay_busy,limit_pages; struct page *relay_pages[2];};
#define atomic64_inc(p) (++*(p))
#define atomic64_add(x,p) (*(p)+=(x))
static size_t huge_class_size=3257;
static int held, mapped, fast_fail, slow_fail, comp_error, comp_calls, alloc_calls, freed, same, raw, wb, wb_fail;
static unsigned stored_size, allocated_size;
static unsigned long stored_handle;
static unsigned char buffer[PAGE_SIZE], output[PAGE_SIZE];
static struct zcomp_strm stream={buffer};
static void *page_address(struct page *p) {assert(p);return p->data;}
static void *kmap_atomic(struct page *p) {mapped++;return p->data;}
static void kunmap_atomic(void *p){assert(mapped>0);mapped--;}
static bool page_same_filled(void *p,unsigned long *e){*e=5;return same;}
static struct zcomp_strm *zcomp_stream_get(void *p){assert(!held);held=1;return &stream;}
static void zcomp_stream_put(void *p){assert(held==1);held=0;memset(buffer,0xee,sizeof buffer);}
static int zcomp_compress(struct zcomp_strm *s,void *p,unsigned *len,size_t limit){
    assert(held&&mapped&&limit==huge_class_size);comp_calls++;
    if(comp_error==comp_calls)return -EINVAL;
    *len=raw?PAGE_SIZE:137;
    if(!raw)for(unsigned i=0;i<*len;i++)buffer[i]=(unsigned char)(((unsigned char*)p)[i]^0xaf);
    return 0;
}
static bool zram_wb_enabled(struct zram *z){return wb;}
static int write_to_bdev(struct zram *z,struct bio_vec *v,u32 i,struct bio *b,unsigned long *e){assert(!held);*e=8;return wb_fail?-ENOMEM:0;}
static unsigned long zs_malloc(void *p,unsigned len,int flags){
    alloc_calls++;
    if(flags&GFP_NOIO){assert(!held);if(slow_fail)return 0;}
    else{assert(held);if(fast_fail)return 0;}
    allocated_size=len;return 123;
}
static void zs_free(void *p,unsigned long handle){if(handle)freed++;}
static unsigned long zs_get_total_pages(void *p){return 3;}
static void update_used_max(struct zram *z,unsigned long n){}
static void *zs_map_object(void *p,unsigned long h,int flags){assert(h==123);return output;}
static void zs_unmap_object(void *p,unsigned long h){assert(h==123);}
static void zram_slot_lock(struct zram *z,u32 i){}
static void zram_slot_unlock(struct zram *z,u32 i){}
static void zram_free_page(struct zram *z,u32 i){}
static void zram_set_flag(struct zram *z,u32 i,enum zram_pageflags f){}
static void zram_set_element(struct zram *z,u32 i,unsigned long e){}
static void zram_set_handle(struct zram *z,u32 i,unsigned long h){stored_handle=h;}
static void zram_set_obj_size(struct zram *z,u32 i,unsigned n){stored_size=n;}
'''
test = r'''
static struct page input, scratch[2];
static struct bio_vec vec={&input};
static struct zram z;
static void reset(void) {
    memset(&z,0,sizeof z); z.relay_pages[0]=&scratch[0];z.relay_pages[1]=&scratch[1];
    held=mapped=fast_fail=slow_fail=comp_error=comp_calls=alloc_calls=freed=same=raw=wb=wb_fail=0;
    stored_size=allocated_size=stored_handle=0;
    memset(output,0,sizeof output);
    for(unsigned i=0;i<PAGE_SIZE;i++)input.data[i]=(unsigned char)(i*31+7);
}
static void check_success(int calls,int allocs,int cs,int rs,int fb,unsigned long busy){
    assert(__zram_bvec_write(&z,&vec,0,NULL)==0);
    assert(!held&&!mapped&&!z.relay_lock&&z.relay_busy==busy);
    assert(comp_calls==calls&&alloc_calls==allocs&&!freed);
    assert(z.stats.relay_compressed_saved==cs&&z.stats.relay_raw_saved==rs&&z.stats.relay_fallback==fb);
    assert(stored_handle==123&&stored_size==allocated_size);
    assert(stored_size==(raw?PAGE_SIZE:137));
    for(unsigned i=0;i<stored_size;i++)assert(output[i]==(raw?input.data[i]:(unsigned char)(input.data[i]^0xaf)));
}
int main(void){
    reset();check_success(1,1,0,0,0,0);
    reset();raw=1;check_success(1,1,0,0,0,0);
    reset();fast_fail=1;check_success(1,2,1,0,0,0);
    reset();fast_fail=raw=1;check_success(1,2,0,1,0,0);
    reset();fast_fail=1;z.relay_busy=3;check_success(2,2,0,0,1,3);
    reset();fast_fail=1;z.relay_pages[0]=NULL;z.relay_pages[1]=NULL;check_success(2,2,0,0,1,0);
    reset();fast_fail=1;z.relay_busy=1;check_success(1,2,1,0,0,1);
    reset();fast_fail=slow_fail=1;assert(__zram_bvec_write(&z,&vec,0,NULL)==-ENOMEM);assert(!held&&!mapped&&!z.relay_busy&&!freed);
    reset();fast_fail=1;z.limit_pages=1;assert(__zram_bvec_write(&z,&vec,0,NULL)==-ENOMEM);assert(!held&&!mapped&&!z.relay_busy&&freed==1);
    reset();fast_fail=raw=1;z.limit_pages=1;assert(__zram_bvec_write(&z,&vec,0,NULL)==-ENOMEM);assert(!held&&!mapped&&!z.relay_busy&&freed==1);
    reset();z.limit_pages=1;assert(__zram_bvec_write(&z,&vec,0,NULL)==-ENOMEM);assert(!held&&!mapped&&!z.relay_busy&&freed==1);
    reset();fast_fail=1;z.relay_busy=3;comp_error=2;assert(__zram_bvec_write(&z,&vec,0,NULL)==-EINVAL);assert(!held&&!mapped&&z.relay_busy==3&&freed==1);
    reset();comp_error=1;assert(__zram_bvec_write(&z,&vec,0,NULL)==-EINVAL);assert(!held&&!mapped&&!z.relay_busy&&!freed);
    reset();same=1;assert(__zram_bvec_write(&z,&vec,0,NULL)==0);assert(!held&&!mapped&&!comp_calls&&!alloc_calls);
    reset();raw=wb=1;assert(__zram_bvec_write(&z,&vec,0,NULL)==1);assert(!held&&!mapped&&comp_calls==1&&!alloc_calls);
    reset();raw=wb=wb_fail=fast_fail=1;check_success(2,2,0,1,0,0);
    reset();assert(alice_relay_try_get(&z)==0);assert(alice_relay_try_get(&z)==1);assert(alice_relay_try_get(&z)==-1);
    alice_relay_put(&z,0);assert(alice_relay_try_get(&z)==0);alice_relay_put(&z,0);alice_relay_put(&z,1);assert(!z.relay_busy);
    puts("PASS: SwapRelay 16 write paths + reserve exhaustion, release, data integrity");
}
'''
with tempfile.TemporaryDirectory() as tmp:
    p=Path(tmp)/'relay.c'; exe=Path(tmp)/'relay'
    p.write_text(pre+'\n'+'\n'.join(fn(n) for n in ('alice_relay_try_get','alice_relay_put','__zram_bvec_write'))+'\n'+test)
    subprocess.run(['cc','-std=gnu11','-O2','-g','-fsanitize=address,undefined','-fno-sanitize-recover=all','-no-pie',str(p),'-o',str(exe)],check=True)
    subprocess.run([str(exe)],check=True,env=dict(os.environ,ASAN_OPTIONS='detect_leaks=0'))
