/* SPDX-License-Identifier: GPL-2.0 */
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "../crypto/lzokd_rle.h"
#include "lz4kd.h"
static uint32_t rng=4554;
static uint32_t rand32(void){rng^=rng<<13;rng^=rng>>17;rng^=rng<<5;return rng;}
static void input(unsigned char *p,unsigned type,unsigned k)
{
	unsigned i;
	for(i=0;i<4096;i++){
		unsigned r=rand32();
		switch(type){
		case 0:p[i]=r;break;
		case 1:p[i]=(i%128<80)?0:r;break;
		case 2:p[i]=(i%128<16)?0:r;break;
		case 3:p[i]=i%53;break;
		case 4:p[i]=0;break;
		case 5:p[i]=(i/32)%7;break;
		case 6:p[i]=(i%(13+k%200)<k%13)?0:(r%5);break;
		default:p[i]=r%256;break;
		}
	}
}
static unsigned ext(const unsigned char **p, unsigned v)
{
    if (v != 63) return v;
    unsigned x = *(*p)++;
    if (x & 128) x = (x & 127) | (unsigned)*(*p)++ << 7;
    return v+x;
}
static void instructions(const unsigned char *p, unsigned n, unsigned *kd, unsigned *rle)
{
    const unsigned char *end = p+n;
    assert(*p++ == ALICE_LZOKD_HEADER);
    while(p<end){
        assert(end-p>=3);
        unsigned tag=p[0]|p[1]<<8|p[2]<<16, off=tag&4095;
        p+=3;
        unsigned lit=ext(&p,tag>>18);
        p+=lit;
        (void)ext(&p,(tag>>12)&63);
        assert(p<=end);
        if(off==ALICE_LZOKD_ZERO) (*rle)++;
        else if(off) (*kd)++;
    }
}
int main(void)
{
	unsigned char *in=malloc(4096),*out=malloc(8192),*decoded=malloc(4096);
	unsigned char *old=malloc(8192);
	void *work=malloc(alice_lzokd_workspace());
	unsigned k,types[3]={0}, used[8]={0}, mixed=0;
	uint64_t a[8]={0},b[8]={0};
	assert(in&&out&&decoded&&work&&old);
	for(k=0;k<24000;k++){
		unsigned t=k%8, n=8192,d=4096,kd=0,rle=0;
		input(in,t,k);
		assert(alice_lzokd_encode(work,in,out,&n)==0&&n>0&&n<=4096);
		if(n==4096) types[2]++;
        else {
            instructions(out,n,&kd,&rle);
            types[0]+=!!kd; types[1]+=!!rle; mixed+=!!kd && !!rle;
        }
        used[t]++;
		assert(!alice_lzokd_decode(out,n,decoded,&d)&&d==4096&&!memcmp(in,decoded,4096));
		int baseline=lz4kd_encode(work,in,old,4096,8192,4096);
		assert(baseline>=0);
		a[t]+=n;b[t]+=baseline>0&&baseline<4096?baseline:4096;
		/* Bad tag and output capacity are rejected without decoding. */
		if(n<4096){unsigned char tag=out[0];out[0]=0;
			d=4096;assert(alice_lzokd_decode(out,n,decoded,&d)<0);out[0]=tag;}
		d=4095;assert(alice_lzokd_decode(out,n,decoded,&d)<0);
	}
	assert(types[0]&&types[1]&&types[2]&&mixed);
	printf("PASS: 24000 exact round trips (dictionary=%u zero-run=%u raw=%u mixed=%u)\n",types[0],types[1],types[2],mixed);
	for(k=0;k<8;k++)printf("synthetic class %u bytes/page hybrid %.1f LZ4KD %.1f\n",k,(double)a[k]/used[k],(double)b[k]/used[k]);
	for(k=0;k<20000;k++){
		unsigned n=2+rand32()%4093,d=4096;
		unsigned char *bad=malloc(n);
		assert(bad);
		for(unsigned j=0;j<n;j++)bad[j]=rand32();
		bad[0]=ALICE_LZOKD_HEADER;
		int rc=alice_lzokd_decode(bad,n,decoded,&d);
		assert(rc<0 || d==4096);
		free(bad);
	}
	puts("PASS: 20000 malformed inputs checked under sanitizers");
	/* Boundary-run lengths and lengths near the end of a page. */
    for(unsigned z=4;z<=4096;z++){
        unsigned n=8192,d=4096;
        input(in,0,z); memset(in+4096-z,0,z);
        assert(!alice_lzokd_encode(work,in,out,&n));
        assert(!alice_lzokd_decode(out,n,decoded,&d)&&!memcmp(in,decoded,4096));
        if(n<4096){d=4096; assert(alice_lzokd_decode(out,n-1,decoded,&d)<0);}
    }
    puts("PASS: 4093 zero-run length and truncation cases");
    free(work);free(old);free(decoded);free(out);free(in);
}
