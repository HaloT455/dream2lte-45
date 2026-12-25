// SPDX-License-Identifier: GPL-2.0
/*
 * Copyright (C) 2020 Adithya R <gh0strider.2k18.reborn@gmail.com>.
 * ALICE: preserve manual policy across screen transitions.
 */
#include <linux/module.h>
#include <linux/moduleparam.h>
#include <linux/compiler.h>
#include <linux/battery_saver.h>

static bool battery_saver_enabled;
static bool battery_saver_screen_off;
static bool battery_saver_auto_screen = true;

module_param_named(enabled, battery_saver_enabled, bool, 0644);
MODULE_PARM_DESC(enabled, "Manual battery saver request");
module_param_named(auto_screen, battery_saver_auto_screen, bool, 0644);
MODULE_PARM_DESC(auto_screen, "Enable automatic saver for primary panel off or doze");
module_param_named(screen_off, battery_saver_screen_off, bool, 0444);

bool is_battery_saver_on(void)
{
	return READ_ONCE(battery_saver_enabled) ||
		(READ_ONCE(battery_saver_auto_screen) &&
		 READ_ONCE(battery_saver_screen_off));
}
EXPORT_SYMBOL(is_battery_saver_on);

void update_battery_saver(bool status)
{
	WRITE_ONCE(battery_saver_enabled, status);
}
EXPORT_SYMBOL(update_battery_saver);

void battery_saver_set_screen_off(bool status)
{
	WRITE_ONCE(battery_saver_screen_off, status);
}
EXPORT_SYMBOL(battery_saver_set_screen_off);

static int battery_saver_effective_get(char *buf, const struct kernel_param *kp)
{
	return sprintf(buf, "%u\n", is_battery_saver_on() ? 1 : 0);
}

static const struct kernel_param_ops battery_saver_effective_ops = {
	.get = battery_saver_effective_get,
};
module_param_cb(effective, &battery_saver_effective_ops, NULL, 0444);
MODULE_LICENSE("GPL");
