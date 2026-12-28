/* SPDX-License-Identifier: GPL-2.0 */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include "../crypto/lzokd_rle.h"
extern int old_encode(void*,const u8*,u8*,unsigned*);
static uint32_t seed=4554;
static uint32_t next(void){seed^=seed<<13;seed^=seed>>17;seed^=seed<<5;return seed;}
static uint64_t now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (uint64_t)t.tv_sec*1000000000+t.tv_nsec;}
int main(void){
 enum { N=512, R=60 };
 unsigned char *in=malloc(N*4096),*out=malloc(8192),*old=malloc(8192);
 void *w=malloc(8192);volatile uint64_t guard=0;double means[2]={0};
 for(int t=0;t<7;t++){
  for(int i=0;i<N*4096;i++){unsigned r=next();in[i]=t==0?r:t==1?(i%128<80?0:r):t==2?(i%128<16?0:r):t==3?i%53:t==4?(i%128<48?0:i%17+1):t==5?(i/32)%7:(i%37<5?0:r%5);}
  uint64_t ns[2]={0};
  for(int rep=0;rep<R;rep++)for(int j=0;j<2;j++){int v=(rep+j)%2;uint64_t a=now();
   for(int i=0;i<N;i++){unsigned n=8192;int rc=v?alice_lzokd_encode(w,in+4096*i,out,&n):old_encode(w,in+4096*i,out,&n);
    if(rc)abort();guard+=out[n-1];}
   ns[v]+=now()-a;
  }
  for(int i=0;i<N;i++){unsigned a=8192,b=8192;if(old_encode(w,in+4096*i,old,&a)||alice_lzokd_encode(w,in+4096*i,out,&b)||a!=b||memcmp(out,old,a))abort();}
  printf("class %d v2=%.3f fast=%.3f us\n",t,(double)ns[0]/N/R/1e3,(double)ns[1]/N/R/1e3);
  for(int v=0;v<2;v++)means[v]+=(double)ns[v]/N/R/1e3/7;
 }
 printf("means v2 %.3f fast %.3f us; guard=%llu\n",means[0],means[1],(unsigned long long)guard);
}
