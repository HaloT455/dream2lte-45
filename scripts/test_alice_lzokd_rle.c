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
int main(void)
{
	unsigned char *in=malloc(4096),*out=malloc(8192),*decoded=malloc(4096);
	unsigned char *old=malloc(8192);
	void *work=malloc(alice_lzokd_workspace());
	unsigned k,types[3]={0}, used[8]={0};
	uint64_t a[8]={0},b[8]={0};
	assert(in&&out&&decoded&&work&&old);
	for(k=0;k<24000;k++){
		unsigned t=k%8, n=8192,d=4096,kind;
		input(in,t,k);
		assert(alice_lzokd_encode(work,in,out,&n)==0&&n>0&&n<=4096);
		kind=n==4096?2:out[n-1]==ALICE_LZOKD_KD?0:1;
		assert(n==4096 || out[n-1]==ALICE_LZOKD_KD || out[n-1]==ALICE_LZOKD_RLE);
		types[kind]++;used[t]++;
		assert(!alice_lzokd_decode(out,n,decoded,&d)&&d==4096&&!memcmp(in,decoded,4096));
		int baseline=lz4kd_encode(work,in,old,4096,8192,4096);
		assert(baseline>=0);
		a[t]+=n;b[t]+=baseline>0&&baseline<4096?baseline:4096;
		/* Bad tag and output capacity are rejected without decoding. */
		if(n<4096){unsigned char tag=out[n-1];out[n-1]=0;
			d=4096;assert(alice_lzokd_decode(out,n,decoded,&d)<0);out[n-1]=tag;}
		d=4095;assert(alice_lzokd_decode(out,n,decoded,&d)<0);
	}
	assert(types[0]&&types[1]&&types[2]);
	printf("PASS: 24000 exact round trips (KD=%u RLE=%u raw=%u)\n",types[0],types[1],types[2]);
	for(k=0;k<8;k++)printf("synthetic class %u bytes/page hybrid %.1f LZ4KD %.1f\n",k,(double)a[k]/used[k],(double)b[k]/used[k]);
	for(k=0;k<20000;k++){
		unsigned n=2+rand32()%4093,d=4096;
		unsigned char *bad=malloc(n);
		assert(bad);
		for(unsigned j=0;j<n;j++)bad[j]=rand32();
		bad[n-1]=k%2?ALICE_LZOKD_KD:ALICE_LZOKD_RLE;
		if(k%2==0&&n>=6){bad[0]=17;bad[1]=1;}
		int rc=alice_lzokd_decode(bad,n,decoded,&d);
		assert(rc<0 || d==4096);
		free(bad);
	}
	puts("PASS: 20000 malformed inputs checked under sanitizers");
	free(work);free(old);free(decoded);free(out);free(in);
}
