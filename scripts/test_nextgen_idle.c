/* SPDX-License-Identifier: GPL-2.0 */
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "../kernel/sched/energy_aware_idle.h"

/*
 * Reference: advance a history one period or less at a time, so the
 * long-gap shortcut never runs. Compare every live bucket in ring order.
 */
static void check_same(const struct ego_idle_history *a,
                       const struct ego_idle_history *b)
{
    unsigned int i;
    unsigned long long cs = 0, ps = 0;

    assert(a->last_update == b->last_update);
    assert(a->period_start == b->period_start);
    assert(a->state == b->state);
    assert(a->clkoff_sum == b->clkoff_sum);
    assert(a->pwroff_sum == b->pwroff_sum);
    assert(ego_idle_clkoff_ratio(a) == ego_idle_clkoff_ratio(b));
    for (i = 0; i < EGO_IDLE_PERIOD_COUNT; i++) {
        unsigned int ai = (a->index + i) % EGO_IDLE_PERIOD_COUNT;
        unsigned int bi = (b->index + i) % EGO_IDLE_PERIOD_COUNT;
        assert(a->clkoff[ai] == b->clkoff[bi]);
        assert(a->pwroff[ai] == b->pwroff[bi]);
        assert(a->clkoff[ai] + a->pwroff[ai] <= EGO_IDLE_PERIOD_NS);
        cs += a->clkoff[ai];
        ps += a->pwroff[ai];
    }
    assert(cs == a->clkoff_sum && ps == a->pwroff_sum);
    assert(cs + ps <= EGO_IDLE_PERIOD_COUNT * EGO_IDLE_PERIOD_NS);
}

static uint32_t rng = 0x4554;
static uint32_t random32(void)
{
    rng ^= rng << 13;
    rng ^= rng >> 17;
    rng ^= rng << 5;
    return rng;
}

int main(void)
{
    struct ego_idle_history h = {0}, reference = {0};
    const unsigned long long p = EGO_IDLE_PERIOD_NS;
    unsigned long long now = 0;
    unsigned int i;

    ego_idle_update(&h, 0, EGO_IDLE_CLKOFF);
    ego_idle_update(&h, p / 2, EGO_IDLE_PWROFF);
    ego_idle_update(&h, p, EGO_IDLE_RUNNING);
    assert(h.clkoff_sum == p / 2);
    assert(h.pwroff_sum == p / 2);
    assert(ego_idle_clkoff_ratio(&h) == 512);

    /* A new clock epoch must not retain old idle time or lose the event. */
    ego_idle_update(&h, p - 1, EGO_IDLE_CLKOFF);
    assert(h.last_update == p - 1 && h.state == EGO_IDLE_CLKOFF);
    assert(h.clkoff_sum == 0 && h.pwroff_sum == 0);
    assert(ego_idle_clkoff_ratio(&h) == 1024);
    ego_idle_update(&h, p + 1, EGO_IDLE_PWROFF);
    assert(h.clkoff_sum == 2 && h.pwroff_sum == 0);
    ego_idle_update(&h, 100 * p, EGO_IDLE_RUNNING);
    assert(h.clkoff_sum == 0 && h.pwroff_sum == 7 * p);
    assert(ego_idle_clkoff_ratio(&h) == 0);
    ego_idle_update(&h, 200 * p + p / 3, EGO_IDLE_RUNNING);
    assert(h.clkoff_sum == 0 && h.pwroff_sum == 0);
    assert(ego_idle_clkoff_ratio(&h) == 1024);

    memset(&h, 0, sizeof(h));
    ego_idle_update(&h, now, EGO_IDLE_RUNNING);
    ego_idle_update(&reference, now, EGO_IDLE_RUNNING);
    for (i = 0; i < 50000; i++) {
        unsigned long long gap;
        int state = (int)(random32() % 3) - 1;

        switch (i % 7) {
        case 0: gap = 0; break;
        case 1: gap = p; break;
        case 2: gap = 8 * p - 1; break;
        case 3: gap = 8 * p; break;
        case 4: gap = 8 * p + 1; break;
        case 5: gap = random32() % p; break;
        default: gap = random32() % (64 * p); break;
        }
        now += gap;
        ego_idle_update(&h, now, state);
        while (now - reference.last_update > p)
            ego_idle_update(&reference, reference.last_update + p,
                            reference.state);
        ego_idle_update(&reference, now, state);
        check_same(&h, &reference);
    }
    puts("PASS: 50000 Aware idle updates, ring equivalence and clock rebase");
    return 0;
}
