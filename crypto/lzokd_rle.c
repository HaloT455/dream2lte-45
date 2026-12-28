// SPDX-License-Identifier: GPL-2.0
/*
 * ALICE LZOKD-RLE: one page, one selected codec, one trailing format tag.
 * A full size result is raw (ZRAM already understands this convention).
 * No per-page allocation, recompression worker, timer or storage I/O.
 */
#ifdef __KERNEL__
#include <linux/crypto.h>
#include <linux/init.h>
#include <linux/module.h>
#include <linux/mm.h>
#include <linux/vmalloc.h>
#include <linux/lz4kd.h>
#else
#include <errno.h>
#include "lz4kd.h"
#endif
#include "lzokd_rle_defs.h"
#include "lzokd_rle.h"

unsigned int alice_lzokd_workspace(void)
{
	return max_t(unsigned int, lz4kd_encode_state_bytes_min(),
		     LZO1X_1_MEM_COMPRESS);
}

/* 32 evenly spaced, 16-byte samples. RLE is selected only when 8 samples
 * consist of zero runs. Bounded work independent of compressibility.
 * This is a heuristic, not a claim of optimal compression for every page.
 */
static bool prefer_rle(const u8 *src)
{
	unsigned int i, zeros = 0;

	for (i = 0; i < ALICE_LZOKD_PAGE; i += 128) {
		if (!(get_unaligned((const u64 *)(src + i)) |
		      get_unaligned((const u64 *)(src + i + 8)))) {
			if (++zeros == 8)
				return true;
		}
	}
	return false;
}

int alice_lzokd_encode(void *work, const u8 *src, u8 *dst, unsigned int *len)
{
	unsigned int cap = *len;
	int n;
	u8 tag;

	/* Both legacy encoders may use extra output scratch bytes.
	 * The normal ZRAM buffer is two full pages, and the tag is appended.
	 */
	if (cap < 2 * ALICE_LZOKD_PAGE)
		return -ENOSPC;
	if (prefer_rle(src)) {
		size_t size = cap - 1;

		n = alice_lzorle_compress(src, ALICE_LZOKD_PAGE, dst, &size, work);
		if (n != LZO_E_OK || size > cap - 1)
			return -EINVAL;
		n = size;
		tag = ALICE_LZOKD_RLE;
	} else {
		n = lz4kd_encode(work, src, dst, ALICE_LZOKD_PAGE,
				cap - 1, ALICE_LZOKD_PAGE - 1);
		if (n < 0)
			return -EINVAL;
		tag = ALICE_LZOKD_KD;
	}
	if (!n || n >= ALICE_LZOKD_PAGE - 1) {
		memcpy(dst, src, ALICE_LZOKD_PAGE);
		*len = ALICE_LZOKD_PAGE;
		return 0;
	}
	dst[n] = tag;
	*len = n + 1;
	return 0;
}

int alice_lzokd_decode(const u8 *src, unsigned int len, u8 *dst,
			unsigned int *out_len)
{
	int n;

	if (*out_len < ALICE_LZOKD_PAGE)
		return -ENOSPC;
	if (len == ALICE_LZOKD_PAGE) {
		memcpy(dst, src, len);
	} else {
		if (len < 2 || len >= ALICE_LZOKD_PAGE)
			return -EINVAL;
		switch (src[len - 1]) {
		case ALICE_LZOKD_KD:
			n = lz4kd_decode(src, dst, len - 1, ALICE_LZOKD_PAGE);
			if (n != ALICE_LZOKD_PAGE)
				return -EINVAL;
			break;
		case ALICE_LZOKD_RLE: {
			size_t out = ALICE_LZOKD_PAGE;

			/* Only the version-one RLE format is emitted here. */
			if (len < 6 || src[0] != 17 || src[1] != 1)
				return -EINVAL;
			n = alice_lzorle_decompress(src, len - 1, dst, &out);
			if (n != LZO_E_OK || out != ALICE_LZOKD_PAGE)
				return -EINVAL;
			break;
		}
		default:
			return -EINVAL;
		}
	}
	*out_len = ALICE_LZOKD_PAGE;
	return 0;
}

#ifdef __KERNEL__
static int lzokd_init(struct crypto_tfm *tfm)
{
	void **work = crypto_tfm_ctx(tfm);

	BUILD_BUG_ON(PAGE_SIZE != ALICE_LZOKD_PAGE);
	*work = vmalloc(alice_lzokd_workspace());
	return *work ? 0 : -ENOMEM;
}

static void lzokd_exit(struct crypto_tfm *tfm)
{
	void **work = crypto_tfm_ctx(tfm);
	vfree(*work);
}

static int lzokd_compress(struct crypto_tfm *tfm, const u8 *src,
			  unsigned int slen, u8 *dst, unsigned int *dlen)
{
	void **work = crypto_tfm_ctx(tfm);

	if (slen != PAGE_SIZE)
		return -EINVAL;
	return alice_lzokd_encode(*work, src, dst, dlen);
}

static int lzokd_decompress(struct crypto_tfm *tfm, const u8 *src,
			    unsigned int slen, u8 *dst, unsigned int *dlen)
{
	return alice_lzokd_decode(src, slen, dst, dlen);
}

static struct crypto_alg lzokd_alg = {
	.cra_name = "lzokd-rle",
	.cra_driver_name = "lzokd-rle-generic",
	.cra_flags = CRYPTO_ALG_TYPE_COMPRESS,
	.cra_ctxsize = sizeof(void *),
	.cra_module = THIS_MODULE,
	.cra_init = lzokd_init,
	.cra_exit = lzokd_exit,
	.cra_u.compress = {
		.coa_compress = lzokd_compress,
		.coa_decompress = lzokd_decompress,
	},
};

static int __init lzokd_mod_init(void)
{
	return crypto_register_alg(&lzokd_alg);
}

static void __exit lzokd_mod_fini(void)
{
	crypto_unregister_alg(&lzokd_alg);
}
module_init(lzokd_mod_init);
module_exit(lzokd_mod_fini);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("ALICE adaptive LZ4KD/LZO-RLE RAM page compressor");
MODULE_ALIAS_CRYPTO("lzokd-rle");
#endif
