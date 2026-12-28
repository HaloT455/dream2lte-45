/* SPDX-License-Identifier: GPL-2.0 */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include "../crypto/lzokd_rle.h"
#include "lz4kd.h"
extern int old_decode(const u8*,unsigned,u8*,unsigned*);
static uint32_t seed=4554;
static uint32_t next(void){seed^=seed<<13;seed^=seed>>17;seed^=seed<<5;return seed;}
static uint64_t now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (uint64_t)t.tv_sec*1000000000+t.tv_nsec;}
int main(void){
 enum { N=512, R=60 };
 unsigned char *in=malloc(N*4096),*c=malloc(N*8192),*kd=malloc(N*8192),*out=malloc(4096);
 unsigned n[N], kn[N];void *w=malloc(65536); volatile uint64_t guard=0;
 double means[3]={0};
 for(int t=0;t<7;t++){
  for(int i=0;i<N*4096;i++){unsigned r=next();in[i]=t==0?r:t==1?(i%128<80?0:r):t==2?(i%128<16?0:r):t==3?i%53:t==4?(i%128<48?0:i%17+1):t==5?(i/32)%7:(i%37<5?0:r%5);}
  size_t bytes=0;
  for(int i=0;i<N;i++){
   n[i]=8192; if(alice_lzokd_encode(w,in+4096*i,c+8192*i,&n[i]))abort();bytes+=n[i];
   int z=lz4kd_encode(w,in+4096*i,kd+8192*i,4096,8192,4096);
   if(z<0)abort();kn[i]=z&&z<4096?z:4096;if(kn[i]==4096)memcpy(kd+8192*i,in+4096*i,4096);
  }
  uint64_t ns[3]={0};
  for(int rep=0;rep<R;rep++)for(int j=0;j<3;j++){int v=(rep+j)%3;
   uint64_t a=now();
   for(int i=0;i<N;i++){
    unsigned d=4096;
    if(v==0){if(old_decode(c+8192*i,n[i],out,&d))abort();}
    else if(v==1){if(alice_lzokd_decode(c+8192*i,n[i],out,&d))abort();}
    else if(kn[i]==4096)memcpy(out,kd+8192*i,4096);
    else if(lz4kd_decode(kd+8192*i,out,kn[i],4096)!=4096)abort();
    guard+=out[(rep+i)&4095];
   }
   ns[v]+=now()-a;
  }
  for(int i=0;i<N;i++){unsigned d=4096;if(alice_lzokd_decode(c+8192*i,n[i],out,&d)||memcmp(out,in+4096*i,4096))abort();}
  printf("class %d bytes=%.1f v2=%.3f fast=%.3f KD=%.3f us\n",t,(double)bytes/N,(double)ns[0]/N/R/1e3,(double)ns[1]/N/R/1e3,(double)ns[2]/N/R/1e3);
  for(int v=0;v<3;v++)means[v]+=(double)ns[v]/N/R/1e3/7;
 }
 printf("means v2 %.3f fast %.3f KD %.3f us; guard=%llu\n",means[0],means[1],means[2],(unsigned long long)guard);
}
