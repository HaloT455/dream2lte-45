/* SPDX-License-Identifier: GPL-2.0 */
#include <stdbool.h>
#include <stdint.h>
#include <assert.h>
#include <stdio.h>
typedef uint64_t u64;
#include "../kernel/sched/alice_nexus_power.h"
#include "../kernel/sched/alice_nexus_budget.h"
int main(void)
{
	struct nexus_power_model p = {0};
	struct nexus_budget b = {0};
	u64 i, total = 0;
	nexus_power_note(&p, 1, true, 90, 4000, -200);
	assert(p.valid && !p.rate_valid && p.mw == 800 && !p.conserve);
	nexus_power_note(&p, 601, true, 88, 3900, -300);
	assert(!p.rate_valid);
	nexus_power_note(&p, 1201, true, 85, 3900, -300);
	assert(p.rate_valid && p.drain_permille_h == 150 && p.remaining_min == 340 && p.conserve);
	nexus_power_note(&p, 2401, true, 84, 3900, -60);
	assert(p.drain_permille_h == 120 && p.conserve);
	nexus_power_note(&p, 3601, true, 83, 3900, -60);
	assert(p.drain_permille_h == 98 && !p.conserve);
	nexus_power_note(&p, 4000, false, 83, 3900, 200);
	assert(!p.valid && !p.conserve && !p.rate_valid);
	nexus_power_note(&p, 4100, true, 20, 3600, -120);
	assert(p.valid && p.conserve && !p.rate_valid);
	nexus_power_note(&p, 4200, true, 21, 3600, -120); /* upward resets */
	assert(!p.conserve && !p.rate_valid);
	nexus_power_note(&p, 4300, true, 21, 36000, -120);
	assert(!p.valid);
	nexus_power_note(&p, 4400, true, 71, 3900, -120);
	nexus_power_note(&p, 11600, true, 71, 3900, -120);
	assert(!p.rate_valid && !p.remaining_min);
	nexus_power_note(&p, 11601, true, 70, 3900, 5);
	assert(!p.valid);
	assert(!nexus_power_fresh(0, 10));
	assert(!nexus_power_fresh(10, 9));
	assert(nexus_power_fresh(10, 10 + NEXUS_POWER_FRESH_NS));
	assert(!nexus_power_fresh(10, 11 + NEXUS_POWER_FRESH_NS));
	nexus_budget_reset(&b, 0);
	for (i = 1; i <= 10000; i++)
		if (nexus_budget_step_policy(&b, i*NEXUS_MS, true, true, 100, 100, true))
			total += b.deadline - i*NEXUS_MS;
	assert(total > 100*NEXUS_MS);
	assert(total <= (10000*NEXUS_MS/17) + NEXUS_MAX_NS);
	printf("PASS NX52 battery estimates, invalid/charging reset, hysteresis, and adaptive OC ceiling (%llu ms / 10s)\n", (unsigned long long)(total/NEXUS_MS));
	return 0;
}
