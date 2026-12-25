// SPDX-License-Identifier: GPL-2.0
/*
 * Copyright (C) 2020 Adithya R <gh0strider.2k18.reborn@gmail.com>.
 * ALICE: independent manual and primary-display policy inputs.
 */
#ifndef _LINUX_BATTERY_SAVER_H
#define _LINUX_BATTERY_SAVER_H

#include <linux/types.h>

#ifdef CONFIG_BATTERY_SAVER
bool is_battery_saver_on(void);
void update_battery_saver(bool status);
void battery_saver_set_screen_off(bool status);
#else
static inline bool is_battery_saver_on(void) { return false; }
static inline void update_battery_saver(bool status) { }
static inline void battery_saver_set_screen_off(bool status) { }
#endif

#endif
