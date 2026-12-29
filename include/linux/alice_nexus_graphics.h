/* SPDX-License-Identifier: GPL-2.0 */
#ifndef _LINUX_ALICE_NEXUS_GRAPHICS_H
#define _LINUX_ALICE_NEXUS_GRAPHICS_H
/*
 * Portable Mini ALICE graphics policy. All state is transient and owned by
 * the GPU adapter. The native governor remains the only source of upclock
 * requests; the learner may defer one noncritical downclock.
 */
#define NEXUS_GRAPHICS_TICK_SHIFT 20
#define NEXUS_CPU_FRESH_TICKS 32U
#define NEXUS_DISPLAY_FRESH_TICKS 120U

struct nexus_display_sample {
	unsigned int width, height, hz;
};

struct nexus_gpu_learner {
	unsigned long long last_ns;
	int last_clock;
	unsigned int rebound_score;
	unsigned int held;
	unsigned int mode;
};

#define NEXUS_GPU_HOLD 1
#define NEXUS_GPU_REBOUND 2

/* Long-term profile learning runs on GPU samples, never a timer.
 * Start conservatively; adapt only after many actual samples, and more
 * slowly after the first evaluation. Low rebound rates favor battery.
 */
#define NEXUS_PROFILE_FIRST_NS 1800000000000ULL
#define NEXUS_PROFILE_NEXT_NS 21600000000000ULL
#define NEXUS_PROFILE_MIN_SAMPLES 128U
#define NEXUS_PROFILE_MAX_SAMPLES 1000000U

struct nexus_gpu_profile {
	unsigned long long epoch_ns;
	unsigned int samples;
	unsigned int rebounds;
	unsigned int evaluated;
};

static inline unsigned int nexus_profile_observe(struct nexus_gpu_profile *p,
		unsigned long long now, int action, unsigned int prior)
{
	unsigned long long interval;

	if (prior > 2)
		prior = 2;
	if (!p->epoch_ns || now < p->epoch_ns) {
		*p = (struct nexus_gpu_profile){ .epoch_ns = now };
	}
	if (p->samples < NEXUS_PROFILE_MAX_SAMPLES) {
		p->samples++;
		if (action & NEXUS_GPU_REBOUND)
			p->rebounds++;
	}
	interval = p->evaluated ? NEXUS_PROFILE_NEXT_NS :
				NEXUS_PROFILE_FIRST_NS;
	if (now - p->epoch_ns < interval ||
	    p->samples < NEXUS_PROFILE_MIN_SAMPLES)
		return prior;
	if (p->rebounds >= 4 && p->rebounds * 100 >= p->samples * 3) {
		if (prior < 2)
			prior++;
	} else if (p->rebounds * 100 < p->samples && prior) {
		prior--;
	}
	*p = (struct nexus_gpu_profile){ .epoch_ns = now, .evaluated = 1 };
	return prior;
}

static inline int nexus_gpu_learn(struct nexus_gpu_learner *s,
		unsigned long long now, int clock, int utilization,
		int min_load, int max_load, int down_candidate,
		int cpu_pressure, unsigned int prior,
		const struct nexus_display_sample *display)
{
	unsigned long long elapsed = now - s->last_ns;
	unsigned long long pixels_per_second;
	unsigned int hz, mode;
	int action = 0;

	if (utilization < 0 || utilization > 100 || min_load < 0 ||
	    max_load > 100 || min_load > max_load || clock <= 0) {
		*s = (struct nexus_gpu_learner){ 0 };
		return 0;
	}
	hz = display->hz;
	if (!display->width || display->width > 4095 ||
	    !display->height || display->height > 4095 || hz < 24 || hz > 240) {
		*s = (struct nexus_gpu_learner){ 0 };
		return 0;
	}
	mode = (display->width << 20) | (display->height << 8) | hz;
	if (!s->last_ns || now <= s->last_ns || elapsed > 120000000ULL ||
	    s->mode != mode) {
		*s = (struct nexus_gpu_learner){ .last_ns = now,
					      .last_clock = clock, .mode = mode };
		return 0;
	}
	/* Learn only when a real lower clock is followed by high GPU load. */
	if (clock < s->last_clock && utilization > max_load) {
		/* A persisted prior never acts until a real new rebound.
		 * No profile can increase the GPU frequency or hold duration. */
		s->rebound_score += 2 + (prior > 2 ? 2 : prior);
		action |= NEXUS_GPU_REBOUND;
		if (s->rebound_score > 6)
			s->rebound_score = 6;
	} else if (utilization + 10 < min_load && s->rebound_score) {
		s->rebound_score--;
	}

	pixels_per_second = (unsigned long long)display->width *
				display->height * hz;
	/*
	 * A recent primary panel update is necessary but not evidence of
	 * application FPS. Only defer a near-boundary decrease if learning
	 * observed a rebound, and the existing sampling gap is <= two panel
	 * periods (no new timer). Never hold for a low-load/background GPU.
	 */
	if (down_candidate && !s->held && s->rebound_score >= 2 &&
	    utilization >= 25 && utilization < min_load &&
	    utilization + 5 >= min_load && hz >= 24 && hz <= 240 &&
	    display->width && display->height &&
	    elapsed <= 40000000ULL && elapsed * hz <= 2000000000ULL &&
	    (cpu_pressure >= 60 || pixels_per_second >= 160000000ULL)) {
		action |= NEXUS_GPU_HOLD;
		s->held = 1;
		/* Consume the learned evidence; avoid repeated holds. */
		s->rebound_score--;
	} else {
		/* Every proposed decrease after a hold must be allowed through. */
		if (down_candidate || utilization >= min_load)
			s->held = 0;
	}
	s->last_ns = now;
	s->last_clock = clock;
	return action;
}

#ifdef __KERNEL__
#include <linux/types.h>
#include <linux/kconfig.h>
#if IS_REACHABLE(CONFIG_CPU_FREQ_GOV_ENERGYAWARE)
int alice_nexus_cpu_pressure(u64 now);
void alice_nexus_display_note(unsigned int width, unsigned int height,
			      unsigned int hz);
void alice_nexus_display_read(u64 now, struct nexus_display_sample *sample);
#else
static inline int alice_nexus_cpu_pressure(u64 now) { return -1; }
static inline void alice_nexus_display_note(unsigned int width,
		unsigned int height, unsigned int hz) {}
static inline void alice_nexus_display_read(u64 now,
		struct nexus_display_sample *sample)
{
	*sample = (struct nexus_display_sample){ 0 };
}
#endif
#endif
#endif
