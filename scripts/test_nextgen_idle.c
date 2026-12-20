/* SPDX-License-Identifier: GPL-2.0 */
#include <assert.h>
#include <stdio.h>
#include "../kernel/sched/energy_aware_idle.h"

int main(void)
{
    struct ego_idle_history h = {0};
    const unsigned long long p = EGO_IDLE_PERIOD_NS;
    ego_idle_update(&h, 0, EGO_IDLE_CLKOFF);
    ego_idle_update(&h, p / 2, EGO_IDLE_PWROFF);
    ego_idle_update(&h, p, EGO_IDLE_RUNNING);
    assert(h.clkoff_sum == p / 2);
    assert(h.pwroff_sum == p / 2);
    assert(ego_idle_clkoff_ratio(&h) == 512);
    ego_idle_update(&h, p - 1, EGO_IDLE_CLKOFF);
    assert(h.last_update == p && h.state == EGO_IDLE_RUNNING);
    ego_idle_update(&h, 100 * p, EGO_IDLE_PWROFF);
    assert(h.clkoff_sum == 0 && h.pwroff_sum == 0);
    assert(ego_idle_clkoff_ratio(&h) == 1024);
    ego_idle_update(&h, 200 * p, EGO_IDLE_RUNNING);
    assert(h.clkoff_sum == 0 && h.pwroff_sum == 7 * p);
    assert(ego_idle_clkoff_ratio(&h) == 0);
    ego_idle_update(&h, 300 * p, EGO_IDLE_RUNNING);
    assert(h.clkoff_sum == 0 && h.pwroff_sum == 0);
    puts("Aware idle boundary regression PASS");
    return 0;
}
