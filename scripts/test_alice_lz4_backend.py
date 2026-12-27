#!/usr/bin/env python3
"""Compile actual ZRAM backend functions with alloc/crypto stubs and real codec."""
from pathlib import Path
import re, subprocess, tempfile
root = Path(__file__).resolve().parents[1]
s = (root/'drivers/block/zram/zcomp.c').read_text()
d = (root/'drivers/block/zram/zram_drv.c').read_text()

def fn(name):
    m = re.search(r'^([^\n]*\b'+name+r'\([^;]*?\n\{)', s, re.M)
    assert m, name
    return s[m.start():s.index('\n}',m.start())+2]

pre = r'''
#include <assert.h>
#include <errno.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include "lz4kd.h"
#define PAGE_SIZE 4096UL
#define GFP_KERNEL 0
#define __GFP_ZERO 0
#define CONFIG_ZRAM_DEF_COMP_LZ4KD 1
#define IS_ENABLED(x) (x)
#define IS_ERR_OR_NULL(x) (!(x))
#define min(a,b) ((a)<(b)?(a):(b))
struct crypto_comp { unsigned marker; };
struct zcomp_strm { void *buffer; struct crypto_comp *tfm; void *alice_workspace; unsigned int buffer_order; };
struct zcomp { const char *name; };
static int live, op, fail_op, order, legacy_compress, legacy_decompress;
static void *alloc(size_t n) { if (++op==fail_op) return NULL; void *p=calloc(1,n); if(p)live++; return p; }
static void unalloc(void *p) { if(p) {live--;free(p);} }
static void *kzalloc(size_t n,int f) {return alloc(n);}
static void kfree(void *p) {unalloc(p);}
static void *vmalloc(size_t n) {return alloc(n);}
static void vfree(void *p) {unalloc(p);}
static unsigned long __get_free_pages(int f,unsigned o) {order=o;return (unsigned long)alloc(PAGE_SIZE<<o);}
static unsigned long __get_free_page(int f) {return __get_free_pages(f,0);}
static void free_pages(unsigned long p,unsigned o) {assert(o==order);unalloc((void*)p);}
static struct crypto_comp *crypto_alloc_comp(const char *n,int a,int b) {return alloc(sizeof(struct crypto_comp));}
static void crypto_free_comp(struct crypto_comp *p) {unalloc(p);}
static int crypto_comp_compress(struct crypto_comp *t,const void *src,unsigned len,void *dst,unsigned *out) {
    assert(t && *out==2*PAGE_SIZE && len==PAGE_SIZE);legacy_compress++;*out=256;return 0;
}
static int crypto_comp_decompress(struct crypto_comp *t,const void *src,unsigned len,void *dst,unsigned *out) {
    assert(t && *out==PAGE_SIZE);legacy_decompress++;return 0;
}
'''
test = r'''
int main(void) {
    struct zcomp a={"alice_lz4"}, l={"lz4kd"};
    unsigned char *p=malloc(PAGE_SIZE), *out=malloc(PAGE_SIZE);
    assert(p && out);
    for(int i=1;i<=3;i++) {
        op=0;fail_op=i;assert(zcomp_strm_alloc(&a)==NULL);assert(live==0);
    }
    for(int i=1;i<=3;i++) {
        op=0;fail_op=i;assert(zcomp_strm_alloc(&l)==NULL);assert(live==0);
    }
    op=0;fail_op=0;
    struct zcomp_strm *c=zcomp_strm_alloc(&a);
    assert(c && c->alice_workspace && !c->tfm && c->buffer_order==0);
    for(unsigned i=0;i<PAGE_SIZE;i++)p[i]=(unsigned char)(i%31);
    unsigned len;
    assert(!zcomp_compress(c,p,&len,3257) && len<3257);
    assert(!zcomp_decompress(c,c->buffer,len,out));
    assert(!memcmp(p,out,PAGE_SIZE));
    assert(zcomp_decompress(c,c->buffer,1,out)==-EINVAL);
    uint32_t r=0x4554;
    for(unsigned i=0;i<PAGE_SIZE;i++){r^=r<<13;r^=r>>17;r^=r<<5;p[i]=(unsigned char)r;}
    assert(!zcomp_compress(c,p,&len,3257)&&len==PAGE_SIZE);
    /* Raw sentinel does not mean that the output buffer contains the page. */
    assert(memcmp(c->buffer,p,PAGE_SIZE)!=0);
    assert(legacy_compress==0&&legacy_decompress==0);
    zcomp_strm_free(c);assert(live==0);
    c=zcomp_strm_alloc(&l);
    assert(c && c->tfm && !c->alice_workspace && c->buffer_order==1);
    assert(!zcomp_compress(c,p,&len,3257)&&len==256);
    assert(!zcomp_decompress(c,c->buffer,len,out));
    assert(legacy_compress==1&&legacy_decompress==1);
    zcomp_strm_free(c);assert(live==0);
    free(p);free(out);
    puts("PASS: AliceLz4 stream alloc/free/failures, 4K output, raw sentinel, real roundtrip and legacy fallback");
}
'''
assert 'zcomp_compress(zstrm, src, &comp_len, huge_class_size)' in d
assert re.search(r'if \(comp_len == PAGE_SIZE\)\s*src = kmap_atomic\(page\);\s*else if \(relay_slot >= 0\)\s*src = page_address\(zram->relay_pages\[relay_slot\]\);\s*else\s*src = zstrm->buffer;\s*memcpy\(dst, src, comp_len\);',d)
assert '"alice_lz4" : "lz4"' in d
with tempfile.TemporaryDirectory() as tmp:
    path=Path(tmp)/'test.c'
    path.write_text(pre+'\n'+'\n'.join(fn(n) for n in ('zcomp_strm_free','zcomp_strm_alloc','zcomp_compress','zcomp_decompress'))+'\n'+test)
    binary=Path(tmp)/'test'
    subprocess.run(['cc','-std=gnu11','-O2','-fsanitize=address,undefined','-fno-sanitize-recover=all','-iquote'+str(root/'include/linux'),str(path),str(root/'lib/lz4kd/lz4kd_encode.c'),str(root/'lib/lz4kd/lz4kd_decode.c'),'-o',str(binary)],check=True)
    import os
    subprocess.run([str(binary)], check=True,env=dict(os.environ,ASAN_OPTIONS='detect_leaks=0'))
