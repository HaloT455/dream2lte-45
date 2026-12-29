/* SPDX-License-Identifier: GPL-2.0 */
#ifndef _LINUX_ALICE_NEXUS_ZRAM_H
#define _LINUX_ALICE_NEXUS_ZRAM_H
#include <linux/types.h>
#include <linux/kconfig.h>

#if IS_REACHABLE(CONFIG_CPU_FREQ_GOV_ENERGYAWARE)
bool alice_nexus_zram_enabled(void);
/* Caller pins the CPU across the successful synchronous decode. */
void alice_nexus_zram_note_decode(u64 start_ns, u64 end_ns);
#else
static inline bool alice_nexus_zram_enabled(void) { return false; }
static inline void alice_nexus_zram_note_decode(u64 start_ns, u64 end_ns) {}
#endif
#endif
