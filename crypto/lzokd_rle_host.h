/* SPDX-License-Identifier: GPL-2.0 */
/* Host-only definitions for exercising the real codec under sanitizers. */
#ifndef ALICE_LZOKD_HOST_H
#define ALICE_LZOKD_HOST_H
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>
typedef uint8_t u8;
typedef uint16_t u16;
typedef uint32_t u32;
typedef uint64_t u64;
#undef __BIG_ENDIAN
#undef __LITTLE_ENDIAN
#define __LITTLE_ENDIAN 1
#define CONFIG_ARM64 1
#define CONFIG_HAVE_EFFICIENT_UNALIGNED_ACCESS 1
#ifndef likely
#define likely(x) __builtin_expect(!!(x), 1)
#define unlikely(x) __builtin_expect(!!(x), 0)
#endif
#define noinline __attribute__((noinline))
#define min(a,b) ((a)<(b)?(a):(b))
#define min_t(t,a,b) min((t)(a),(t)(b))
#define max_t(t,a,b) ((t)(a)>(t)(b)?(t)(a):(t)(b))
#define BUILD_BUG_ON(x) _Static_assert(!(x), "BUILD_BUG_ON")
static inline u64 host_load(const void *p, size_t n)
{
	u64 v = 0;
	memcpy(&v, p, n);
	return v;
}
#define get_unaligned(p) ((__typeof__((*(p))+0))host_load((p),sizeof(*(p))))
#define put_unaligned(v,p) do { __typeof__(*(p)) value=(v); memcpy((p),&value,sizeof(value)); } while(0)
#define get_unaligned_le16(p) get_unaligned((const u16 *)(p))
#define get_unaligned_le32(p) get_unaligned((const u32 *)(p))
#define put_unaligned_le32(v,p) put_unaligned((v),(u32 *)(p))
#define LZO1X_1_MEM_COMPRESS (8192 * sizeof(unsigned short))
#define LZO_E_OK 0
#define LZO_E_ERROR -1
#define LZO_E_INPUT_OVERRUN -4
#define LZO_E_OUTPUT_OVERRUN -5
#define LZO_E_LOOKBEHIND_OVERRUN -6
#define LZO_E_INPUT_NOT_CONSUMED -8
#endif
