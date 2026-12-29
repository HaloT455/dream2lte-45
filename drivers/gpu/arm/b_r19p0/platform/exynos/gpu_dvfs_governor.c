/* drivers/gpu/arm/.../platform/gpu_dvfs_governor.c
 *
 * Copyright 2011 by S.LSI. Samsung Electronics Inc.
 * San#24, Nongseo-Dong, Giheung-Gu, Yongin, Korea
 *
 * Samsung SoC Mali-T Series DVFS driver
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License version 2 as
 * published by the Free Software FoundatIon.
 */

/**
 * @file gpu_dvfs_governor.c
 * DVFS
 */

#include <mali_kbase.h>
#include <linux/moduleparam.h>
#include <linux/timekeeping.h>
#include <linux/atomic.h>

#include "mali_kbase_platform.h"
#include "gpu_dvfs_handler.h"
#include "gpu_dvfs_governor.h"
#ifdef CONFIG_CPU_THERMAL_IPA
#include "gpu_ipa.h"
#endif /* CONFIG_CPU_THERMAL_IPA */

#ifdef CONFIG_MALI_DVFS
typedef int (*GET_NEXT_LEVEL)(struct exynos_context *platform, int utilization);
GET_NEXT_LEVEL gpu_dvfs_get_next_level;

static int gpu_dvfs_governor_default(struct exynos_context *platform, int utilization);
static int gpu_dvfs_governor_interactive(struct exynos_context *platform, int utilization);
static int gpu_dvfs_governor_static(struct exynos_context *platform, int utilization);
static int gpu_dvfs_governor_booster(struct exynos_context *platform, int utilization);
static int gpu_dvfs_governor_dynamic(struct exynos_context *platform, int utilization);

static gpu_dvfs_governor_info governor_info[G3D_MAX_GOVERNOR_NUM] = {
	{
		G3D_DVFS_GOVERNOR_DEFAULT,
		"Default",
		gpu_dvfs_governor_default,
		NULL
	},
	{
		G3D_DVFS_GOVERNOR_INTERACTIVE,
		"Interactive",
		gpu_dvfs_governor_interactive,
		NULL
	},
	{
		G3D_DVFS_GOVERNOR_STATIC,
		"Static",
		gpu_dvfs_governor_static,
		NULL
	},
	{
		G3D_DVFS_GOVERNOR_BOOSTER,
		"Booster",
		gpu_dvfs_governor_booster,
		NULL
	},
	{
		G3D_DVFS_GOVERNOR_DYNAMIC,
		"Dynamic",
		gpu_dvfs_governor_dynamic,
		NULL
	},
};

void gpu_dvfs_update_start_clk(int governor_type, int clk)
{
	governor_info[governor_type].start_clk = clk;
}

void gpu_dvfs_update_table(int governor_type, gpu_dvfs_info *table)
{
	governor_info[governor_type].table = table;
}

void gpu_dvfs_update_table_size(int governor_type, int size)
{
	governor_info[governor_type].table_size = size;
}

void *gpu_dvfs_get_governor_info(void)
{
	return &governor_info;
}

static int gpu_dvfs_governor_default(struct exynos_context *platform, int utilization)
{
	DVFS_ASSERT(platform);

	if ((platform->step > gpu_dvfs_get_level(platform->gpu_max_clock)) &&
			(utilization > platform->table[platform->step].max_threshold)) {
		platform->step--;
		if (platform->table[platform->step].clock > platform->gpu_max_clock_limit)
			platform->step = gpu_dvfs_get_level(platform->gpu_max_clock_limit);
		platform->down_requirement = platform->table[platform->step].down_staycount;
	} else if ((platform->step < gpu_dvfs_get_level(platform->gpu_min_clock)) && (utilization < platform->table[platform->step].min_threshold)) {
		platform->down_requirement--;
		if (platform->down_requirement == 0) {
			platform->step++;
			platform->down_requirement = platform->table[platform->step].down_staycount;
		}
	} else {
		platform->down_requirement = platform->table[platform->step].down_staycount;
	}
	DVFS_ASSERT((platform->step >= gpu_dvfs_get_level(platform->gpu_max_clock))
					&& (platform->step <= gpu_dvfs_get_level(platform->gpu_min_clock)));

	return 0;
}

static int gpu_dvfs_governor_interactive(struct exynos_context *platform, int utilization)
{
	DVFS_ASSERT(platform);

	if ((platform->step > gpu_dvfs_get_level(platform->gpu_max_clock) ||
	    (platform->using_max_limit_clock && platform->step > gpu_dvfs_get_level(platform->gpu_max_clock_limit)))
			&& (utilization > platform->table[platform->step].max_threshold)) {
		int highspeed_level = gpu_dvfs_get_level(platform->interactive.highspeed_clock);
		if ((highspeed_level > 0) && (platform->step > highspeed_level)
				&& (utilization > platform->interactive.highspeed_load)) {
			if (platform->interactive.delay_count == platform->interactive.highspeed_delay) {
				platform->step = highspeed_level;
				platform->interactive.delay_count = 0;
			} else {
				platform->interactive.delay_count++;
			}
		} else {
			platform->step--;
			platform->interactive.delay_count = 0;
		}
		if (platform->table[platform->step].clock > platform->gpu_max_clock_limit)
			platform->step = gpu_dvfs_get_level(platform->gpu_max_clock_limit);
		platform->down_requirement = platform->table[platform->step].down_staycount;
	} else if ((platform->step < gpu_dvfs_get_level(platform->gpu_min_clock))
			&& (utilization < platform->table[platform->step].min_threshold)) {
		platform->interactive.delay_count = 0;
		platform->down_requirement--;
		if (platform->down_requirement == 0) {
			platform->step++;
			platform->down_requirement = platform->table[platform->step].down_staycount;
		}
	} else {
		platform->interactive.delay_count = 0;
		platform->down_requirement = platform->table[platform->step].down_staycount;
	}

	DVFS_ASSERT(((platform->using_max_limit_clock && (platform->step >= gpu_dvfs_get_level(platform->gpu_max_clock_limit))) ||
			((!platform->using_max_limit_clock && (platform->step >= gpu_dvfs_get_level(platform->gpu_max_clock)))))
			&& (platform->step <= gpu_dvfs_get_level(platform->gpu_min_clock)));

	return 0;
}

#define G3D_GOVERNOR_STATIC_PERIOD		10
static int gpu_dvfs_governor_static(struct exynos_context *platform, int utilization)
{
	static bool step_down = true;
	static int count;

	DVFS_ASSERT(platform);

	if (count == G3D_GOVERNOR_STATIC_PERIOD) {
		if (step_down) {
			if (platform->step > gpu_dvfs_get_level(platform->gpu_max_clock))
				platform->step--;
			if (((platform->max_lock > 0) && (platform->table[platform->step].clock == platform->max_lock))
					|| (platform->step == gpu_dvfs_get_level(platform->gpu_max_clock)))
				step_down = false;
		} else {
			if (platform->step < gpu_dvfs_get_level(platform->gpu_min_clock))
				platform->step++;
			if (((platform->min_lock > 0) && (platform->table[platform->step].clock == platform->min_lock))
					|| (platform->step == gpu_dvfs_get_level(platform->gpu_min_clock)))
				step_down = true;
		}

		count = 0;
	} else {
		count++;
	}

	return 0;
}

static int gpu_dvfs_governor_booster(struct exynos_context *platform, int utilization)
{
	static int weight;
	int cur_weight, booster_threshold, dvfs_table_lock;

	DVFS_ASSERT(platform);

	cur_weight = platform->cur_clock*utilization;
	/* booster_threshold = current clock * set the percentage of utilization */
	booster_threshold = platform->cur_clock * 50;

	dvfs_table_lock = gpu_dvfs_get_level(platform->gpu_max_clock);

	if ((platform->step >= dvfs_table_lock+2) &&
			((cur_weight - weight) > booster_threshold)) {
		platform->step -= 2;
		platform->down_requirement = platform->table[platform->step].down_staycount;
		GPU_LOG(DVFS_WARNING, DUMMY, 0u, 0u, "Booster Governor: G3D level 2 step\n");
	} else if ((platform->step > gpu_dvfs_get_level(platform->gpu_max_clock)) &&
			(utilization > platform->table[platform->step].max_threshold)) {
		platform->step--;
		platform->down_requirement = platform->table[platform->step].down_staycount;
	} else if ((platform->step < gpu_dvfs_get_level(platform->gpu_min_clock)) &&
			(utilization < platform->table[platform->step].min_threshold)) {
		platform->down_requirement--;
		if (platform->down_requirement == 0) {
			platform->step++;
			platform->down_requirement = platform->table[platform->step].down_staycount;
		}
	} else {
		platform->down_requirement = platform->table[platform->step].down_staycount;
	}

	DVFS_ASSERT((platform->step >= gpu_dvfs_get_level(platform->gpu_max_clock))
					&& (platform->step <= gpu_dvfs_get_level(platform->gpu_min_clock)));

	weight = cur_weight;

	return 0;
}

static int gpu_dvfs_governor_dynamic(struct exynos_context *platform, int utilization)
{
	int max_clock_lev = gpu_dvfs_get_level(platform->gpu_max_clock);
	int min_clock_lev = gpu_dvfs_get_level(platform->gpu_min_clock);

	DVFS_ASSERT(platform);

	if ((platform->step > max_clock_lev) && (utilization > platform->table[platform->step].max_threshold)) {
		if (platform->table[platform->step].clock * utilization >
				platform->table[platform->step - 1].clock * platform->table[platform->step - 1].max_threshold) {
			platform->step -= 2;
			if (platform->step < max_clock_lev) {
				platform->step = max_clock_lev;
			}
		} else {
			platform->step--;
		}

		if (platform->table[platform->step].clock > platform->gpu_max_clock_limit)
			platform->step = gpu_dvfs_get_level(platform->gpu_max_clock_limit);

		platform->down_requirement = platform->table[platform->step].down_staycount;
	} else if ((platform->step < min_clock_lev) && (utilization < platform->table[platform->step].min_threshold)) {
		platform->down_requirement--;
		if (platform->down_requirement == 0)
		{
			if (platform->table[platform->step].clock * utilization <
					platform->table[platform->step + 1].clock * platform->table[platform->step + 1].min_threshold) {
				platform->step += 2;
				if (platform->step > min_clock_lev) {
					platform->step = min_clock_lev;
				}
			} else {
				platform->step++;
			}
			platform->down_requirement = platform->table[platform->step].down_staycount;
		}
	} else {
		platform->down_requirement = platform->table[platform->step].down_staycount;
	}

	DVFS_ASSERT(((platform->using_max_limit_clock && (platform->step >= gpu_dvfs_get_level(platform->gpu_max_clock_limit))) ||
			((!platform->using_max_limit_clock && (platform->step >= gpu_dvfs_get_level(platform->gpu_max_clock)))))
			&& (platform->step <= gpu_dvfs_get_level(platform->gpu_min_clock)));

	return 0;
}

static int gpu_dvfs_decide_next_governor(struct exynos_context *platform)
{
	return 0;
}

/* Mini ALICE: opt-out without changing the vendor governor enum.
 * Static/booster, explicit min/max locks, DVS, and CL boost stay native.
 */
static bool nexus_adaptive_gpu = true;
module_param_named(nexus_adaptive_gpu, nexus_adaptive_gpu, bool, 0644);
MODULE_PARM_DESC(nexus_adaptive_gpu, "Bounded learned GPU downclock hysteresis");
static atomic_t nexus_gpu_holds = ATOMIC_INIT(0);
static atomic_t nexus_gpu_samples = ATOMIC_INIT(0);
static atomic_t nexus_gpu_rebounds = ATOMIC_INIT(0);
/* One reason counter per rejected observation; no timer or clock change. */
static atomic_t nexus_gpu_block_mode = ATOMIC_INIT(0);
static atomic_t nexus_gpu_block_power = ATOMIC_INIT(0);
static atomic_t nexus_gpu_block_lock = ATOMIC_INIT(0);
static atomic_t nexus_gpu_block_clock = ATOMIC_INIT(0);
static atomic_t nexus_gpu_no_display = ATOMIC_INIT(0);
static atomic_t nexus_gpu_bad_util = ATOMIC_INIT(0);
static unsigned int nexus_gpu_prior;
static bool nexus_gpu_auto_memory = true;
module_param_named(nexus_gpu_auto_memory, nexus_gpu_auto_memory, bool, 0600);
MODULE_PARM_DESC(nexus_gpu_auto_memory, "Learn and save a bounded GPU profile automatically");


static int nexus_gpu_prior_set(const char *value, const struct kernel_param *kp)
{
	unsigned int prior;
	int ret = kstrtouint(value, 0, &prior);

	(void)kp;

	if (ret || prior > 2)
		return -EINVAL;
	WRITE_ONCE(nexus_gpu_prior, prior);
	return 0;
}
static const struct kernel_param_ops nexus_gpu_prior_ops = {
	.set = nexus_gpu_prior_set,
	.get = param_get_uint,
};
module_param_cb(nexus_gpu_prior, &nexus_gpu_prior_ops, &nexus_gpu_prior, 0600);

static int nexus_gpu_stats_get(char *buffer, const struct kernel_param *kp)
{
	(void)kp;
	return scnprintf(buffer, PAGE_SIZE,
			 "samples=%u holds=%u rebounds=%u prior=%u "
			 "blocked_mode=%u blocked_power=%u blocked_lock=%u "
			 "blocked_clock=%u no_display=%u bad_util=%u\n",
			 (unsigned int)atomic_read(&nexus_gpu_samples),
			 (unsigned int)atomic_read(&nexus_gpu_holds),
			 (unsigned int)atomic_read(&nexus_gpu_rebounds),
			 READ_ONCE(nexus_gpu_prior),
			 (unsigned int)atomic_read(&nexus_gpu_block_mode),
			 (unsigned int)atomic_read(&nexus_gpu_block_power),
			 (unsigned int)atomic_read(&nexus_gpu_block_lock),
			 (unsigned int)atomic_read(&nexus_gpu_block_clock),
			 (unsigned int)atomic_read(&nexus_gpu_no_display),
			 (unsigned int)atomic_read(&nexus_gpu_bad_util));
}
static const struct kernel_param_ops nexus_gpu_stats_ops = {
	.get = nexus_gpu_stats_get,
};
module_param_cb(nexus_gpu_stats, &nexus_gpu_stats_ops, NULL, 0444);

static void nexus_gpu_coordinate(struct exynos_context *p, int old,
				 int utilization)
{
	struct nexus_display_sample display;
	u64 now;
	int action;

	if (!READ_ONCE(nexus_adaptive_gpu))
		goto reset;
	if (p->governor_type != G3D_DVFS_GOVERNOR_DEFAULT &&
	    p->governor_type != G3D_DVFS_GOVERNOR_INTERACTIVE &&
	    p->governor_type != G3D_DVFS_GOVERNOR_DYNAMIC) {
		atomic_inc(&nexus_gpu_block_mode);
		goto reset;
	}
	if (!p->dvfs_status || !p->power_status || p->dvs_is_enabled) {
		atomic_inc(&nexus_gpu_block_power);
		goto reset;
	}
	if (p->min_lock > 0 || p->max_lock > 0) {
		atomic_inc(&nexus_gpu_block_lock);
		goto reset;
	}
	if (p->cur_clock > p->gpu_max_clock_limit ||
	    p->cur_clock > p->gpu_max_clock ||
	    old < 0 || old >= p->table_size ||
	    p->cur_clock != p->table[old].clock) {
		atomic_inc(&nexus_gpu_block_clock);
		goto reset;
	}
	now = ktime_get_ns();
	alice_nexus_display_read(now, &display);
	if (!display.hz)
		atomic_inc(&nexus_gpu_no_display);
	else if (utilization < 0 || utilization > 100)
		atomic_inc(&nexus_gpu_bad_util);
	else
		atomic_inc(&nexus_gpu_samples);
	action = nexus_gpu_learn(&p->nexus_learner, now, p->cur_clock,
			utilization, p->table[old].min_threshold,
			p->table[old].max_threshold, p->step > old,
			alice_nexus_cpu_pressure(now), READ_ONCE(nexus_gpu_prior),
			&display);
	if (action & NEXUS_GPU_REBOUND)
		atomic_inc(&nexus_gpu_rebounds);
	if (READ_ONCE(nexus_gpu_auto_memory) && display.hz &&
	    utilization >= 0 && utilization <= 100) {
		unsigned int old_prior = READ_ONCE(nexus_gpu_prior);
		unsigned int prior = nexus_profile_observe(&p->nexus_profile,
						 now, action, old_prior);

		if (prior != old_prior)
			WRITE_ONCE(nexus_gpu_prior, prior);
	} else if (!READ_ONCE(nexus_gpu_auto_memory)) {
		p->nexus_profile = (struct nexus_gpu_profile){ 0 };
	}

	if (action & NEXUS_GPU_HOLD) {
		p->step = old;
		/* Next eligible decrease must be allowed; native lock clamp
		 * and thermal/voltage selection still execute afterwards. */
		p->down_requirement = 1;
		atomic_inc(&nexus_gpu_holds);
	}
	return;

reset:
	p->nexus_learner = (struct nexus_gpu_learner){ 0 };
}

void ipa_mali_dvfs_requested(unsigned int freq);
int gpu_dvfs_decide_next_freq(struct kbase_device *kbdev, int utilization)
{
	unsigned long flags;
	int old;
	struct exynos_context *platform = (struct exynos_context *) kbdev->platform_context;
	DVFS_ASSERT(platform);

	spin_lock_irqsave(&platform->gpu_dvfs_spinlock, flags);
	gpu_dvfs_decide_next_governor(platform);
	old = platform->step;
	gpu_dvfs_get_next_level(platform, utilization);
	nexus_gpu_coordinate(platform, old, utilization);
	spin_unlock_irqrestore(&platform->gpu_dvfs_spinlock, flags);

#ifdef CONFIG_MALI_SEC_CL_BOOST
	if (kbdev->pm.backend.metrics.is_full_compute_util && platform->cl_boost_disable == false)
		platform->step = gpu_dvfs_get_level(platform->gpu_max_clock);
#endif

#ifdef CONFIG_CPU_THERMAL_IPA
	ipa_mali_dvfs_requested(platform->table[platform->step].clock);
#endif /* CONFIG_CPU_THERMAL_IPA */

	return platform->table[platform->step].clock;
}

int gpu_dvfs_governor_setting(struct exynos_context *platform, int governor_type)
{
#ifdef CONFIG_MALI_DVFS
	int i;
#endif /* CONFIG_MALI_DVFS */
	unsigned long flags;

	DVFS_ASSERT(platform);

	if ((governor_type < 0) || (governor_type >= G3D_MAX_GOVERNOR_NUM)) {
		GPU_LOG(DVFS_WARNING, DUMMY, 0u, 0u, "%s: invalid governor type (%d)\n", __func__, governor_type);
		return -1;
	}

	spin_lock_irqsave(&platform->gpu_dvfs_spinlock, flags);
#ifdef CONFIG_MALI_DVFS
	platform->table = governor_info[governor_type].table;
	platform->table_size = governor_info[governor_type].table_size;
	platform->step = gpu_dvfs_get_level(governor_info[governor_type].start_clk);
	gpu_dvfs_get_next_level = (GET_NEXT_LEVEL)(governor_info[governor_type].governor);

	platform->env_data.utilization = 80;
	platform->max_lock = 0;
	platform->min_lock = 0;

	for (i = 0; i < NUMBER_LOCK; i++) {
		platform->user_max_lock[i] = 0;
		platform->user_min_lock[i] = 0;
	}

	platform->down_requirement = 1;
	platform->governor_type = governor_type;
	platform->nexus_learner = (struct nexus_gpu_learner){ 0 };
	platform->nexus_profile = (struct nexus_gpu_profile){ 0 };

	gpu_dvfs_init_time_in_state();
#else /* CONFIG_MALI_DVFS */
	platform->table = (gpu_dvfs_info *)gpu_get_attrib_data(platform->attrib, GPU_GOVERNOR_TABLE_DEFAULT);
	platform->table_size = (u32)gpu_get_attrib_data(platform->attrib, GPU_GOVERNOR_TABLE_SIZE_DEFAULT);
	platform->step = gpu_dvfs_get_level(platform->gpu_dvfs_start_clock);
#endif /* CONFIG_MALI_DVFS */
	platform->cur_clock = platform->table[platform->step].clock;

	spin_unlock_irqrestore(&platform->gpu_dvfs_spinlock, flags);

	return 0;
}

int gpu_dvfs_governor_init(struct kbase_device *kbdev)
{
	int governor_type = G3D_DVFS_GOVERNOR_DEFAULT;
	struct exynos_context *platform = (struct exynos_context *) kbdev->platform_context;

	DVFS_ASSERT(platform);

#ifdef CONFIG_MALI_DVFS
	governor_type = platform->governor_type;
#endif /* CONFIG_MALI_DVFS */
	if (gpu_dvfs_governor_setting(platform, governor_type) < 0) {
		GPU_LOG(DVFS_WARNING, DUMMY, 0u, 0u, "%s: fail to initialize governor\n", __func__);
		return -1;
	}

	/* share table_size among governors, as every single governor has same table_size. */
	platform->save_cpu_max_freq = kmalloc(sizeof(int) * platform->table_size, GFP_KERNEL);
#if defined(CONFIG_MALI_DVFS) && defined(CONFIG_CPU_THERMAL_IPA)
	gpu_ipa_dvfs_calc_norm_utilisation(kbdev);
#endif /* CONFIG_MALI_DVFS && CONFIG_CPU_THERMAL_IPA */

	return 0;
}

#endif /* CONFIG_MALI_DVFS */
