/* SPDX-License-Identifier: GPL-2.0 */
/*
 * NEXUS adaptive OC permission budget. Charge a whole granted interval
 * up front, refill only while inactive at <= 1/8 wall time. This models
 * residency, NOT measured power or temperature. Caller serializes state.
 */
#ifndef ALICE_NEXUS_BUDGET_H
#define ALICE_NEXUS_BUDGET_H

#define NEXUS_MS 1000000ULL
#define NEXUS_MAX_NS (48 * NEXUS_MS)
#define NEXUS_MIN_NS (12 * NEXUS_MS)
#define NEXUS_DEMAND_NS (2 * NEXUS_MS)
#define NEXUS_REFILL_DIV 8U
#define NEXUS_REFILL_NS (NEXUS_REFILL_DIV * NEXUS_MAX_NS)

struct nexus_budget {
	u64 credit, accounted, deadline, demand;
	bool initialized, active, demanding;
};

static inline void nexus_budget_reset(struct nexus_budget *b, u64 now)
{
	*b = (struct nexus_budget){ .accounted = now, .initialized = true };
}

/* No refund on early cancellation. No refill over an active interval. */
static inline void nexus_budget_revoke(struct nexus_budget *b, u64 now)
{
	b->active = false;
	b->demanding = false;
	b->deadline = 0;
	b->accounted = now;
}

static inline bool nexus_budget_expire(struct nexus_budget *b, u64 now)
{
	if (!b->active)
		return false;
	if (now < b->accounted) {
		nexus_budget_reset(b, now);
		return true;
	}
	if (now >= b->deadline) {
		nexus_budget_revoke(b, now);
		return true;
	}
	return false;
}

static inline bool nexus_budget_step_policy(struct nexus_budget *b, u64 now,
		bool eligible, bool fresh, unsigned int peak, unsigned int capacity,
		bool conserve)
{
	u64 elapsed, refill, grant, pressure;

	if (!b->initialized || now < b->accounted) {
		nexus_budget_reset(b, now);
		return false;
	}
	if (!eligible || !capacity) {
		nexus_budget_reset(b, now);
		return false;
	}
	elapsed = now - b->accounted;
	if (!b->active) {
		/* Round down each interval; never over-credit. */
		if (conserve)
			refill = (elapsed > 2 * NEXUS_REFILL_NS ?
				2 * NEXUS_REFILL_NS : elapsed) / (2 * NEXUS_REFILL_DIV);
		else
			refill = (elapsed > NEXUS_REFILL_NS ? NEXUS_REFILL_NS :
				elapsed) / NEXUS_REFILL_DIV;
		b->credit += refill;
		if (b->credit > NEXUS_MAX_NS)
			b->credit = NEXUS_MAX_NS;
	}
	b->accounted = now;
	if (b->active && (!fresh || now >= b->deadline ||
	    (u64)peak * 100 < (u64)capacity * 70)) {
		nexus_budget_revoke(b, now);
		return false;
	}
	if (b->active)
		return false;
	if (!fresh || (u64)peak * 100 < (u64)capacity * 80) {
		b->demanding = false;
		return false;
	}
	if (!b->demanding) {
		b->demand = now;
		b->demanding = true;
		return false;
	}
	if (now - b->demand < NEXUS_DEMAND_NS || b->credit < NEXUS_MIN_NS)
		return false;

	/* 80% native capacity gives 12ms; >=100% gives at most 48ms. */
	pressure = (u64)peak * 100 / capacity;
	if (pressure > 100)
		pressure = 100;
	grant = NEXUS_MIN_NS + (NEXUS_MAX_NS - NEXUS_MIN_NS) *
		(pressure - 80) / 20;
	if (grant > b->credit)
		grant = b->credit;
	/* Fail closed at impossible deadline overflow. */
	if (now > ~(u64)0 - grant) {
		nexus_budget_reset(b, now);
		return false;
	}
	b->credit -= grant;
	b->deadline = now + grant;
	b->active = true;
	b->demanding = false;
	return true;
}
/* Original policy for callers without a validated power observation. */
static inline bool nexus_budget_step(struct nexus_budget *b, u64 now,
		bool eligible, bool fresh, unsigned int peak, unsigned int capacity)
{
	return nexus_budget_step_policy(b, now, eligible, fresh, peak, capacity, false);
}
#endif
