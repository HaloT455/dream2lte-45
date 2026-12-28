/* SPDX-License-Identifier: GPL-2.0 */
#ifndef ALICE_LZOKD_RLE_H
#define ALICE_LZOKD_RLE_H
#ifdef __KERNEL__
#include <linux/types.h>
#else
#include <stdint.h>
#include <stddef.h>
typedef uint8_t u8;
#endif
#define ALICE_LZOKD_PAGE 4096U
#define ALICE_LZOKD_KD 0x4b
#define ALICE_LZOKD_RLE 0x52
unsigned int alice_lzokd_workspace(void);
int alice_lzokd_encode(void *work, const u8 *src, u8 *dst, unsigned int *len);
int alice_lzokd_decode(const u8 *src, unsigned int len, u8 *dst, unsigned int *out_len);
#endif
