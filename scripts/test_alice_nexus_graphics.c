/* SPDX-License-Identifier: GPL-2.0 */
#include <assert.h>
#include <stdio.h>
#include "../include/linux/alice_nexus_graphics.h"

#define MS 1000000ULL
static const struct nexus_display_sample panel = { 1440, 2960, 60 };
static const struct nexus_display_sample small = { 720, 1480, 60 };
static const struct nexus_display_sample absent = { 0, 0, 0 };

static void train(struct nexus_gpu_learner *s, const struct nexus_display_sample *mode)
{
	*s = (struct nexus_gpu_learner){ 0 };
	assert(!nexus_gpu_learn(s, 10*MS, 400, 30, 35, 80, 1, 80, 0, mode));
	assert(nexus_gpu_learn(s, 20*MS, 300, 90, 35, 80, 0, 80, 0, mode) == NEXUS_GPU_REBOUND);
	assert(s->rebound_score == 2);
}
static void test_profile(void)
{
	struct nexus_gpu_profile p = { 0 };
	unsigned int i, prior = 0;
	unsigned long long now = 1;

	for (i = 0; i < 128; i++)
		prior = nexus_profile_observe(&p, now++, NEXUS_GPU_REBOUND, prior);
	assert(prior == 0);
	prior = nexus_profile_observe(&p, now + NEXUS_PROFILE_FIRST_NS,
				      NEXUS_GPU_REBOUND, prior);
	assert(prior == 1 && p.evaluated);
	now = p.epoch_ns + 1;
	for (i = 0; i < 128; i++)
		prior = nexus_profile_observe(&p, now++, NEXUS_GPU_REBOUND, prior);
	assert(prior == 1);
	prior = nexus_profile_observe(&p, now + NEXUS_PROFILE_NEXT_NS,
				      NEXUS_GPU_REBOUND, prior);
	assert(prior == 2);
	now = p.epoch_ns + 1;
	for (i = 0; i < 128; i++)
		prior = nexus_profile_observe(&p, now++, 0, prior);
	prior = nexus_profile_observe(&p, now + NEXUS_PROFILE_NEXT_NS, 0, prior);
	assert(prior == 1);
	/* No large historical score can bypass a new real rebound or cap. */
	assert(nexus_profile_observe(&p, 1, 0, 999) == 2);
	assert(!p.evaluated && p.samples == 1);
	p.samples = NEXUS_PROFILE_MAX_SAMPLES;
	p.rebounds = NEXUS_PROFILE_MAX_SAMPLES;
	assert(nexus_profile_observe(&p, 2, NEXUS_GPU_REBOUND, 2) == 2);
	assert(p.samples == NEXUS_PROFILE_MAX_SAMPLES);
	puts("PASS: NX49 kernel profile learns slowly, decays on low rebound rate, bounded 0..2");
}
int main(void)
{
	struct nexus_gpu_learner s;
	unsigned int i;
	test_profile();
	train(&s, &panel);
	assert(nexus_gpu_learn(&s, 30*MS, 400, 32, 35, 80, 1, 80, 0, &panel));
	assert(!nexus_gpu_learn(&s, 40*MS, 400, 32, 35, 80, 1, 80, 0, &panel));
	train(&s, &small);
	assert(!nexus_gpu_learn(&s, 30*MS, 400, 32, 35, 80, 1, 30, 0, &small));
	train(&s, &panel);
	assert(!nexus_gpu_learn(&s, 30*MS, 400, 32, 35, 80, 1, 100, 0, &absent));
	train(&s, &panel);
	assert(!nexus_gpu_learn(&s, 30*MS, 400, 10, 35, 80, 1, 100, 0, &panel));
	train(&s, &panel);
	assert(!nexus_gpu_learn(&s, 30*MS, 400, 95, 35, 80, 0, 100, 0, &panel));
	train(&s, &panel);
	assert(!nexus_gpu_learn(&s, 60*MS, 400, 32, 35, 80, 1, 100, 0, &panel));
	train(&s, &panel);
	assert(!nexus_gpu_learn(&s, 300*MS, 400, 32, 35, 80, 1, 100, 0, &panel));
	assert(!s.rebound_score);
	train(&s, &panel);
	assert(!nexus_gpu_learn(&s, 30*MS, 400, -1, 35, 80, 1, 100, 0, &panel));
	assert(!s.last_ns);
	/* Fresh CPU pressure may help even a low-resolution panel, but
	 * CPU pressure alone must never hold a truly idle GPU. */
	train(&s, &small);
	assert(nexus_gpu_learn(&s, 30*MS, 400, 32, 35, 80, 1, 70, 0, &small) & NEXUS_GPU_HOLD);
	s = (struct nexus_gpu_learner){ 0 };
	assert(!nexus_gpu_learn(&s, 10*MS, 400, 32, 35, 80, 1, 100, 2, &panel));
	assert(!s.rebound_score);
	assert(nexus_gpu_learn(&s, 20*MS, 300, 90, 35, 80, 0, 100, 999, &panel) == NEXUS_GPU_REBOUND);
	assert(s.rebound_score == 4);
	assert(!nexus_gpu_learn(&s, 30*MS, 400, 32, 35, 80, 1, 100, 2, &small));
	assert(!s.rebound_score);
	for (i = 0; i < 10000; i++) {
		int clock = 300 + 100 * (i%2);
		int util = i%101;
		int down = i%3 == 0;
		int held = nexus_gpu_learn(&s, (100ULL+i*10)*MS,
				clock, util, 35, 80, down, 70, 0, &panel);
		assert(s.rebound_score <= 6);
		if (held & NEXUS_GPU_HOLD)
			assert(down && util >= 30 && util < 35);
	}
	puts("PASS: NX48 Mini ALICE bounded GPU learning; no CPU-only boost, no idle hold, no new timer");
	return 0;
}
