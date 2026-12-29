/* SPDX-License-Identifier: GPL-2.0 */
/* Portable bounded memory-latency signal; no clock or device access. */
#ifndef ALICE_NEXUS_MEMORY_H
#define ALICE_NEXUS_MEMORY_H

struct nexus_memory_profile {
	u64 batch_ns, work_ns, sample_cap_ns, lease_ns, interval_ns;
	unsigned int min_pages, lead_div, min_demand_div;
};

struct nexus_memory_window {
	u64 start, last, work, deadline, next;
	unsigned int pages, samples, grants;
};

/* Only successful measured decodes are supplied by the adapter.
 * Wall time includes interrupts; clamp individual measurements and require
 * multiple pages. A hint is not a CPU-time or energy measurement.
 */
static inline void nexus_memory_note(const struct nexus_memory_profile *p,
		struct nexus_memory_window *w, u64 begin, u64 now)
{
	u64 elapsed;

	if (now < w->last)
		*w = (struct nexus_memory_window){0};
	w->last = now;
	if (now <= begin || now - begin > p->batch_ns)
		return;
	w->samples++;
	if (now < w->next)
		return;
	if (!w->pages || now - w->start >= p->batch_ns) {
		w->start = now;
		w->pages = 0;
		w->work = 0;
	}
	elapsed = now - begin;
	if (elapsed > p->sample_cap_ns)
		elapsed = p->sample_cap_ns;
	if (w->pages < p->min_pages)
		w->pages++;
	if (w->work < p->work_ns) {
		u64 remaining = p->work_ns - w->work;

		w->work += elapsed < remaining ? elapsed : remaining;
	}
	if (w->pages >= p->min_pages && w->work >= p->work_ns &&
	    now <= ~(u64)0 - p->interval_ns) {
		w->grants++;
		w->deadline = now + p->lease_ns;
		w->next = now + p->interval_ns;
		w->pages = 0;
		w->work = 0;
	}
}

static inline bool nexus_memory_live(const struct nexus_memory_profile *p,
		u64 now, u64 deadline)
{
	return deadline > now && deadline - now <= p->lease_ns;
}

/* Only supplement moderate observed demand. Do not add on top of WALT:
 * take max(WALT, baseline + bounded headroom), cap the extra signal to
 * 75% of native capacity. The EGO model and all limits still choose OPP.
 */
static inline unsigned int nexus_memory_demand(
		const struct nexus_memory_profile *p, unsigned int raw,
		unsigned int demand, unsigned int native)
{
	unsigned int limit = native - native / 4;
	unsigned int lead, threshold = native / p->min_demand_div;

	if (!native || raw < (threshold ? threshold : 1) || raw >= limit)
		return demand;
	lead = native / p->lead_div;
	if (lead > limit - raw)
		lead = limit - raw;
	return raw + lead > demand ? raw + lead : demand;
}
#endif
