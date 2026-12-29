/* SPDX-License-Identifier: GPL-2.0 */
/* NX52: tiny fixed-point battery learner. Only cached, already sampled inputs.
 * Time is boottime seconds (includes sleep). SOC-derived rate is an estimate,
 * not coulomb-meter accuracy. Caller serializes the state.
 */
#ifndef ALICE_NEXUS_POWER_MODEL_H
#define ALICE_NEXUS_POWER_MODEL_H
#define NEXUS_POWER_MIN_WINDOW 1200U
#define NEXUS_POWER_MAX_WINDOW 7200U
#define NEXUS_POWER_HORIZON 10080U
#define NEXUS_POWER_FRESH_NS 600000000000ULL

struct nexus_power_model {
	u64 anchor_s, last_s, samples, windows;
	unsigned int anchor_soc, soc, drain_permille_h, mw, remaining_min;
	bool valid, rate_valid, conserve;
};

static inline void nexus_power_clear(struct nexus_power_model *p)
{
	*p = (struct nexus_power_model){ 0 };
}

static inline void nexus_power_note(struct nexus_power_model *p, u64 now,
		bool unplugged, int soc, int mv, int ma)
{
	unsigned int rate, drop;
	u64 elapsed;

	/* Samsung's interface here is explicitly mA/mV, negative on discharge.
	 * Reject implausible readings and charging, rather than invent energy.
	 */
	if (!unplugged || soc < 0 || soc > 100 ||
	    mv < 2500 || mv > 5000 || ma > 0 || ma < -5000) {
		nexus_power_clear(p);
		return;
	}
	if (!p->valid || now < p->last_s || now - p->last_s > NEXUS_POWER_MAX_WINDOW ||
	    (unsigned int)soc > p->soc) {
		nexus_power_clear(p);
		p->valid = true;
		p->anchor_s = now;
		p->anchor_soc = soc;
	}
	p->last_s = now;
	p->soc = soc;
	p->samples++;
	p->mw = ((unsigned int)(-ma) * (unsigned int)mv) / 1000U;
	elapsed = now - p->anchor_s;
	drop = p->anchor_soc - p->soc;
	if (elapsed >= NEXUS_POWER_MIN_WINDOW &&
	    (drop || elapsed >= NEXUS_POWER_MAX_WINDOW)) {
		/* elapsed bounded above before the cast, including sparse samples. */
		if (elapsed <= NEXUS_POWER_MAX_WINDOW && drop) {
			rate = drop * 36000U / (unsigned int)elapsed;
			if (rate && rate <= 1000U) {
				p->drain_permille_h = p->rate_valid ?
					(p->drain_permille_h * 3U + rate + 2U) / 4U : rate;
				p->rate_valid = true;
				p->windows++;
			} else {
				p->rate_valid = false;
			}
		} else {
			p->rate_valid = false;
		}
		p->anchor_s = now;
		p->anchor_soc = soc;
	}
	/* No claim of infinity when a quantized SOC has not moved. */
	p->remaining_min = p->rate_valid ?
		p->soc * 600U / p->drain_permille_h : 0;
	if (p->remaining_min > NEXUS_POWER_HORIZON)
		p->remaining_min = NEXUS_POWER_HORIZON;
	/* Hysteresis. Restrict optional OC only, not native QoS/thermal. */
	p->conserve = p->soc <= 20U ||
		(p->rate_valid && p->drain_permille_h >= 150U) ||
		(p->conserve && (p->soc <= 25U ||
		 (p->rate_valid && p->drain_permille_h >= 100U)));
}

static inline bool nexus_power_fresh(u64 stamp, u64 now)
{
	return stamp && now >= stamp && now - stamp <= NEXUS_POWER_FRESH_NS;
}
#endif
