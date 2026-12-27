/* SPDX-License-Identifier: GPL-2.0 */
/* Host correctness/latency test, no device assumptions or private pages. */
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "lz4kd.h"

enum { PAGE = 4096, N = 4096, TYPES = 6 };
static uint32_t rng = 0xace4554u;
static uint32_t rnd(void)
{
    rng ^= rng << 13; rng ^= rng >> 17; rng ^= rng << 5;
    return rng;
}
static void make_page(unsigned char *p, unsigned n)
{
    unsigned i, tail = rnd() % PAGE, period = 1 + rnd() % 256;
    for (i = 0; i < PAGE; ++i) p[i] = (unsigned char)rnd();
    switch (n % TYPES) {
    case 0: /* random, encrypted/media-like */
        break;
    case 1: /* gradually varying compressibility */
        memset(p + tail, (unsigned char)n, PAGE - tail); break;
    case 2: /* repeated structure */
        for (i = period; i < PAGE; i++) p[i] = p[i-period];
        for (i = 0; i < 32; ++i) p[rnd() % PAGE] ^= (unsigned char)rnd();
        break;
    case 3: /* sparse words */
        for (i = 0; i < PAGE; ++i) if (i % 64 > (n % 48)) p[i] = 0;
        break;
    case 4: /* mixed runs and noise */
        for (i = 0; i + 64 <= PAGE; i += 64) if (rnd() & 1) memset(p+i, (unsigned char)i, 64);
        break;
    case 5: /* code/data like short repeated tokens */
        for (i = 0; i < PAGE; ++i) if (rnd() % 4) p[i] = (unsigned char)(i % 31);
        break;
    }
}
static uint64_t ns(void)
{
    struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t);
    return (uint64_t)t.tv_sec * 1000000000ull + t.tv_nsec;
}
static volatile unsigned sink;
static double bench(const unsigned char *data, unsigned int limit,
                    void *ws, unsigned char *oldout, unsigned char *newout,
                    int alice, unsigned loops, unsigned type)
{
    uint64_t start = ns();
    unsigned k, i, count = 0;
    for (k = 0; k < loops; ++k)
        for (i = type; i < N; i += TYPES) {
            const unsigned char *p = data + (size_t)i * PAGE;
            int len = alice ? alice_lz4_encode_page(ws, p, newout, limit) :
                      lz4kd_encode(ws, p, oldout, PAGE, 2 * PAGE, PAGE);
            assert(len >= 0);
            if (!alice && (!len || len >= PAGE)) {
                /* Default legacy crypto adapter copies the entire page
                 * even though zram will separately copy from the source. */
                memcpy(oldout, p, PAGE);
                len = PAGE;
            }
            sink += (unsigned)len + (alice ? newout[0] : oldout[0]);
            count++;
        }
    return (double)(ns() - start) / count;
}
int main(int argc, char **argv)
{
    unsigned int limits[] = { 512, 1024, 2048, 3072, 3257, 3584, 4000, PAGE };
    unsigned char *p = malloc(PAGE), *base = malloc(2 * PAGE),
        *alice = malloc(PAGE), *decoded = malloc(PAGE);
    void *ws = malloc(lz4kd_encode_state_bytes_min());
    unsigned i, k, raw = 0, compressed = 0, cases = 0;
    assert(p && base && alice && decoded && ws);
    for (i = 0; i < 20000; ++i) {
        make_page(p, i);
        int old = lz4kd_encode(ws, p, base, PAGE, 2 * PAGE, PAGE);
        assert(old >= 0);
        for (k = 0; k < sizeof(limits)/sizeof(limits[0]); ++k) {
            unsigned lim = limits[k];
            memset(ws, 0xa5, lz4kd_encode_state_bytes_min());
            memset(alice, 0x99, PAGE);
            int len = alice_lz4_encode_page(ws, p, alice, lim);
            assert(len >= 0);
            if (!old || (unsigned)old >= lim) {
                assert(len == 0); raw++;
            } else {
                /* Stored bytes must be identical to the legacy stream.
                 * Decoder receives precisely the compressed length. */
                assert(len == old && !memcmp(alice, base, (size_t)len));
                unsigned char *exact = malloc((size_t)len);
                assert(exact);
                memcpy(exact, alice, (size_t)len);
                memset(decoded, 0x55, PAGE);
                assert(lz4kd_decode(exact, decoded, (unsigned)len, PAGE) == PAGE);
                assert(memcmp(decoded, p, PAGE) == 0);
                free(exact); compressed++;
            }
            cases++;
        }
    }
    assert(alice_lz4_encode_page(ws,p,alice,0) < 0);
    assert(alice_lz4_encode_page(ws,p,alice,PAGE+1) < 0);
    assert(alice_lz4_encode_page(NULL,p,alice,PAGE) < 0);
    /* Corrupted streams: exercise actual decoder with exact-sized input.
     * No checksum promise; decoder may accept some syntactically valid data. */
    for (i=0; i<20000; ++i) {
        unsigned len=5 + rnd() % (PAGE-5);
        unsigned char *bad=malloc(len);
        assert(bad);
        for (k=0; k<len; ++k) bad[k]=(unsigned char)rnd();
        bad[0]=0;
        int ret=lz4kd_decode(bad,decoded,len,PAGE);
        assert(ret<=PAGE);
        free(bad);
    }
    printf("PASS: %u exact parity cases, stored=%u raw=%u, 20000 malformed streams\n",cases,compressed,raw);
    if (argc > 1 && !strcmp(argv[1],"--bench")) {
        unsigned char *data = malloc((size_t)N*PAGE);
        const char *names[]={"random","mixed-tail","structure","sparse","mixed-runs","tokens"};
        assert(data);
        for (i=0;i<N;i++) make_page(data+(size_t)i*PAGE,i);
        puts("Host synthetic benchmark only; ns/page, median of 3 alternating trials, threshold=3257");
        for(i=0;i<TYPES;i++) {
            double a[3],b[3],t;
            for(k=0;k<3;k++) {
                if(k&1) { b[k]=bench(data,3257,ws,base,alice,1,28,i); a[k]=bench(data,3257,ws,base,alice,0,28,i); }
                else { a[k]=bench(data,3257,ws,base,alice,0,28,i); b[k]=bench(data,3257,ws,base,alice,1,28,i); }
            }
            for(unsigned x=0;x<3;x++) for(unsigned y=x+1;y<3;y++) {
                if(a[y]<a[x]) {t=a[y];a[y]=a[x];a[x]=t;}
                if(b[y]<b[x]) {t=b[y];b[y]=b[x];b[x]=t;}
            }
            printf("%-12s legacy %.0f Alice %.0f ns/page (%+.1f%% time)\n",names[i],a[1],b[1],100.0*(b[1]/a[1]-1));
        }
        free(data);
    }
    free(p); free(base); free(alice); free(decoded); free(ws);
    return 0;
}
