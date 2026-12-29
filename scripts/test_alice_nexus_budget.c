/* SPDX-License-Identifier: GPL-2.0 */
#include <assert.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
typedef uint64_t u64;
#include "../kernel/sched/alice_nexus_budget.h"

static bool step(struct nexus_budget *b, u64 ms, bool eligible,
		 bool fresh, unsigned int peak)
{
	return nexus_budget_step(b, ms * NEXUS_MS, eligible, fresh, peak, 100);
}

int main(void)
{
	struct nexus_budget b = {0};
	u64 ms, total = 0, grant;
	unsigned int entries = 0;

	nexus_budget_reset(&b, NEXUS_MS);
	assert(!step(&b, 2, true, true, 100));
	assert(!step(&b, 4, true, true, 100)); /* no credit yet */
	assert(!b.active);
	assert(!step(&b, 385, true, false, 100)); /* idle fills; stale cannot arm */
	assert(b.credit == NEXUS_MAX_NS);
	assert(!step(&b, 386, true, true, 80));
	assert(step(&b, 388, true, true, 80));
	assert(b.deadline == 400 * NEXUS_MS);
	assert(b.credit == 36 * NEXUS_MS);
	assert(!step(&b, 389, true, true, 60)); /* early exit; no refund */
	assert(!b.active && b.credit == 36 * NEXUS_MS);
	assert(!step(&b, 390, false, true, 100)); /* QoS denied: discard credit */
	assert(!b.credit && !b.active && !b.demanding);
	assert(!step(&b, 391, true, true, 100));
	assert(!step(&b, 393, true, true, 100));
	assert(!step(&b, 780, true, false, 100));
	assert(!step(&b, 781, true, true, 100));
	assert(step(&b, 783, true, true, 100));
	assert(b.deadline == 831 * NEXUS_MS && !b.credit);
	assert(!nexus_budget_expire(&b, 830 * NEXUS_MS));
	assert(nexus_budget_expire(&b, 831 * NEXUS_MS));
	assert(!b.active);
	assert(!step(&b, 800, true, true, 100)); /* monotonic regression */
	assert(!b.credit && !b.active && !b.demanding);

	/* Continuous 1ms callbacks for 10 seconds. Grant duty ratio is bounded
	 * by 1/8 off-time recharge, starting with a zero budget. */
	nexus_budget_reset(&b, 0);
	for (ms = 1; ms <= 10000; ms++) {
		if (step(&b, ms, true, true, 100)) {
			grant = b.deadline - ms * NEXUS_MS;
			assert(grant >= NEXUS_MIN_NS && grant <= NEXUS_MAX_NS);
			total += grant;
			entries++;
		}
		assert(b.credit <= NEXUS_MAX_NS);
	}
	assert(entries > 10);
	assert(total <= (10000 * NEXUS_MS / (NEXUS_REFILL_DIV + 1)) + NEXUS_MAX_NS);

	/* No auto permission from idle or disabled mode. */
	nexus_budget_reset(&b, 0);
	for (ms = 1; ms < 500; ms++)
		assert(!step(&b, ms, true, true, 79));
	assert(!b.active && !b.demanding);
	assert(!step(&b, 501, false, true, 100) && !b.credit);
	printf("PASS: NEXUS budget, deadline, reset, duty ceiling; %u grants / %llu ms reserved\n",
	       entries, (unsigned long long)(total / NEXUS_MS));
	return 0;
}
