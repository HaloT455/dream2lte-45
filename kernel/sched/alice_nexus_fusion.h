/* SPDX-License-Identifier: GPL-2.0 */
/*
 * ALICE Nexus unified demand fusion. No SoC frequencies, voltage tables,
 * kernel scheduler internals or clock access in this decision layer.
 *
 * WALT: completed and current runnable windows, plus bounded queue lead.
 * schedutil: event-driven update pacing rather than periodic polling.
 * Energy Aware: fused demand feeds one energy/capacity selector.
 */
#ifndef ALICE_NEXUS_FUSION_H
#define ALICE_NEXUS_FUSION_H

struct nexus_fusion_profile {
	unsigned int lead_div;
	unsigned int rise_div;
	unsigned int eco_div;
	u64 prediction_ns;
	u64 eco_scan_ns;
};

/* All demand inputs must use the same frequency-invariant capacity scale.
 * Never extrapolate a partially filled WALT window to instantaneous load.
 * Queue demand is a small lead, not an independent boost or OC request.
 */
static inline unsigned int nexus_walt_demand(
		const struct nexus_fusion_profile *p,
		unsigned int base, unsigned int observed,
		unsigned int queued_util, unsigned int native,
		unsigned int runnable)
{
	unsigned int demand, lead, threshold;

	if (!native || !runnable || base >= native)
		return base;
	if (observed > native)
		observed = native;
	demand = observed > base ? observed : base;
	threshold = native / p->rise_div;
	if (runnable < 2 || observed < base ||
	    observed < (threshold ? threshold : 1) ||
	    queued_util <= demand)
		return demand;
	lead = native / p->lead_div;
	if (lead > queued_util - demand)
		lead = queued_util - demand;
	if (lead > native - demand)
		lead = native - demand;
	return demand + lead;
}

static inline bool nexus_prediction_fresh(
		const struct nexus_fusion_profile *p, s64 age)
{
	return age >= -(s64)p->prediction_ns && age <= (s64)p->prediction_ns;
}

static inline bool nexus_demand_rise(const struct nexus_fusion_profile *p,
		unsigned int previous, unsigned int demand,
		unsigned int native, unsigned int target_capacity)
{
	unsigned int step = native / p->rise_div;

	return demand > previous &&
		(demand - previous >= (step ? step : 1) ||
		 (previous <= target_capacity && demand > target_capacity));
}
#endif
