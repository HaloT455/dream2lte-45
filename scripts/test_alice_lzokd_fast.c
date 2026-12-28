/* SPDX-License-Identifier: GPL-2.0 */
/* Differential test against the exact published NX45 v2 decoder. */
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../crypto/lzokd_rle.h"
int old_decode(const u8 *, unsigned int, u8 *, unsigned int *);
int old_encode(void *, const u8 *, u8 *, unsigned int *);
static uint32_t state=4554;
static uint32_t rnd(void)
{
    state^=state<<13; state^=state>>17; state^=state<<5;
    return state;
}
static void compare(const u8 *p, unsigned int n, unsigned int out_cap,
                    u8 *a, u8 *b)
{
    unsigned int x=out_cap,y=out_cap;
    memset(a,0xa5,4096);
    memset(b,0x5a,4096);
    int r=old_decode(p,n,a,&x);
    int s=alice_lzokd_decode(p,n,b,&y);
    assert(r==s);
    if(!r)
        assert(x==4096&&y==4096&&!memcmp(a,b,4096));
}
int main(void)
{
    u8 *page=malloc(4096),*enc=malloc(8192),*original=malloc(8192),*a=malloc(4096),*b=malloc(4096);
    void *work=malloc(alice_lzokd_workspace());
    assert(page&&enc&&original&&a&&b&&work);
    unsigned int count=0;
    for(unsigned int k=0;k<24000;k++){
        for(unsigned int i=0;i<4096;i++){
            unsigned int r=rnd(),m=4+k%251;
            switch(k%6){
            case 0:page[i]=r;break;
            case 1:page[i]=i%m?0:r;break;
            case 2:page[i]=(i%m<k%29)?0:r;break;
            case 3:page[i]=i%m;break;
            case 4:page[i]=i%m<k%11?0:r%7;break;
            default:page[i]=(i/m)%13;break;
            }
        }
        unsigned int n=8192, m=8192;
        assert(!alice_lzokd_encode(work,page,enc,&n));
        assert(!old_encode(work,page,original,&m));
        assert(m==n&&!memcmp(enc,original,n));
        u8 *exact=malloc(n);
        assert(exact);
        memcpy(exact,enc,n);
        compare(exact,n,4096,a,b);count++;
        assert(!memcmp(page,a,4096));
        compare(exact,n,4095,a,b);count++;
        if(n<4096){
            for(unsigned int j=0;j<4;j++){
                unsigned int off=rnd()%n; u8 v=exact[off];
                exact[off]^=1U<<(rnd()%8);
                compare(exact,n,4096,a,b);count++;
                exact[off]=v;
            }
            compare(exact,n-1,4096,a,b);count++;
            u8 *extra=malloc(n+1); assert(extra);
            memcpy(extra,exact,n);extra[n]=rnd();
            compare(extra,n+1,4096,a,b);count++;
            free(extra);
        }
        free(exact);
    }
    /* Exact input allocation: catch overreads at any boundary. */
    for(unsigned int k=0;k<20000;k++){
        unsigned int n=1+rnd()%4095;
        u8 *p=malloc(n);
        assert(p);
        for(unsigned int i=0;i<n;i++)p[i]=rnd();
        p[0]=ALICE_LZOKD_HEADER;
        compare(p,n,4096,a,b);count++;
        free(p);
    }
    printf("PASS: %u differential decoder cases, identical return codes and successful output\n",count);
    puts("PASS: 24000 bit-identical encodes against published v2");
    free(work);free(page);free(enc);free(original);free(a);free(b);
}
