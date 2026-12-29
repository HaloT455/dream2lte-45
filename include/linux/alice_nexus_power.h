/* SPDX-License-Identifier: GPL-2.0 */
#ifndef _LINUX_ALICE_NEXUS_POWER_H
#define _LINUX_ALICE_NEXUS_POWER_H
#include <linux/types.h>
#include <linux/kconfig.h>
#if IS_REACHABLE(CONFIG_CPU_FREQ_GOV_ENERGYAWARE)
void alice_nexus_power_note(bool unplugged, int soc, int mv, int ma);
void alice_nexus_power_reset(void);
#else
static inline void alice_nexus_power_note(bool unplugged, int soc, int mv, int ma) {}
static inline void alice_nexus_power_reset(void) {}
#endif
#endif
