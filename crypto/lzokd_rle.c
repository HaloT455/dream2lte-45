// SPDX-License-Identifier: GPL-2.0
/* ALICE LZOKD-RLE v2: fused LZ/RLE codec crypto registration. */
#include <linux/crypto.h>
#include <linux/init.h>
#include <linux/module.h>
#include <linux/mm.h>
#include <linux/vmalloc.h>
#include "lzokd_rle.h"

static int lzokd_init(struct crypto_tfm *tfm)
{
	void **work = crypto_tfm_ctx(tfm);

	if (PAGE_SIZE != ALICE_LZOKD_PAGE)
		return -EINVAL;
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
MODULE_DESCRIPTION("ALICE fused LZ/RLE RAM page compressor v2");
MODULE_ALIAS_CRYPTO("lzokd-rle");
