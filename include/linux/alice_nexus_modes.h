/* SPDX-License-Identifier: GPL-2.0 */
/* Event-driven policy shared by NEXUS EGO and system sleep accounting.
 * No periodic timer, no forced suspend, and no new frequency or voltage table.
 */
#ifndef ALICE_NEXUS_MODES_H
#define ALICE_NEXUS_MODES_H

enum nexus_mode {
	NEXUS_DEEP_SLEEP,
	NEXUS_ECO,
	NEXUS_BALANCED,
	NEXUS_ENERGY_AWARE,
	NEXUS_PERFORMANCE_BURST,
	NEXUS_MODE_COUNT,
};

struct nexus_modes {
	enum nexus_mode mode;
	bool low_tracking;
	u64 low_since;
	u64 scans[NEXUS_MODE_COUNT];
	u64 transitions;
};

static inline const char *nexus_mode_name(enum nexus_mode mode)
{
	switch (mode) {
	case NEXUS_DEEP_SLEEP: return "deep_sleep";
	case NEXUS_ECO: return "eco";
	case NEXUS_BALANCED: return "balanced";
	case NEXUS_ENERGY_AWARE: return "energy_aware";
	case NEXUS_PERFORMANCE_BURST: return "performance_burst";
	default: return "unknown";
	}
}

static inline void nexus_mode_set(struct nexus_modes *m, enum nexus_mode mode)
{
	if (m->mode != mode)
		m->transitions++;
	m->mode = mode;
}

/* Do not classify a stopped/hotplugged CPU as a sleeping system. */
static inline void nexus_mode_restart(struct nexus_modes *m)
{
	m->low_tracking = false;
	m->low_since = 0;
	nexus_mode_set(m, NEXUS_BALANCED);
}

/* The deep sleep state is entered only by the existing system PM path.
 * A positive CLOCK_BOOTTIME offset delta is accounted sleep, not a hardware
 * power-domain residency proof.
 */
static inline bool nexus_sleep_accounted(u64 duration_ns)
{
	return duration_ns > 0;
}

/* Ascend immediately. Descend into Eco only after 12 ms of observed low
 * demand. Peak is normalized to the actual native cluster capacity, not OC.
 * An existing bounded OC lease (not I/O demand) is required for Burst.
 */
static inline void nexus_mode_sample(struct nexus_modes *m, u64 now,
		unsigned int raw, unsigned int effective, unsigned int native,
		bool oc_active)
{
	enum nexus_mode next = NEXUS_BALANCED;
	u64 pct = (u64)raw * 100;
	bool io = effective > raw;

	if (oc_active) {
		next = NEXUS_PERFORMANCE_BURST;
		m->low_tracking = false;
	} else if (native && (io || pct >= (u64)native * 60 ||
		   (m->mode == NEXUS_ENERGY_AWARE &&
		    pct >= (u64)native * 50))) {
		next = NEXUS_ENERGY_AWARE;
		m->low_tracking = false;
	} else if (native && pct <= (u64)native * 25) {
		if (!m->low_tracking || now < m->low_since) {
			m->low_tracking = true;
			m->low_since = now;
		}
		if (now - m->low_since >= 12000000ULL)
			next = NEXUS_ECO;
	} else {
		m->low_tracking = false;
	}
	nexus_mode_set(m, next);
	m->scans[next]++;
}

/* On lease expiry the next actual model scan chooses the ordinary mode.
 * Never leave the observable state in Burst without a valid lease.
 */
static inline void nexus_mode_revoke_burst(struct nexus_modes *m)
{
	if (m->mode == NEXUS_PERFORMANCE_BURST)
		nexus_mode_restart(m);
}

static inline unsigned int nexus_mode_margin(enum nexus_mode mode,
		bool high_raw)
{
	switch (mode) {
	case NEXUS_ECO: return 12;
	case NEXUS_ENERGY_AWARE: return 20;
	case NEXUS_PERFORMANCE_BURST: return high_raw ? 35 : 12;
	default: return 12;
	}
}

static inline u64 nexus_mode_scan_ns(enum nexus_mode mode)
{
	switch (mode) {
	case NEXUS_ECO: return 4000000ULL;
	case NEXUS_BALANCED: return 3000000ULL;
	case NEXUS_ENERGY_AWARE: return 2000000ULL;
	default: return 2000000ULL;
	}
}
#endif
