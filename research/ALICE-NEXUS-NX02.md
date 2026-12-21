# ALICE NEXUS NX02 — idle power investigation
Baseline: tested NX01 e584ef3c3716ed7d233399a38ddecd1e882b82fc, exact
private pair nexus-nx01-exact-50658880244. User reports Camera fast and
device working, but 93% to 52% over 10 hours with little use. Previous
diagnostic analysis: 11h33m battery interval, 11h14m awake; screen-off
11h16m36s and awake screen-off 10h57m39s. Only ~19min suspend. Screen-off
1568mAh estimate (~139mA). Recent kernel log had frequent WLAN OOB
runtime-resume events (median ~5.07s in a short sample); causality
not established. Missing SEM interface retries also observed, but
provider/framework compatibility is not yet resolved.

Changes:
- Cancel unnecessary adaptive OC expiry timers when a grant is revoked
  early; stale callbacks cannot touch a replacement grant. Original 12–60ms
  budget, native states, QoS and thermal ceilings are unchanged.
- Root-readable /sys/power/nexus_sleep_stats with optimistic, nonblocking
  wake-count readiness, handshake observations and suspend failure counters.
  Observational only; existing blocking wakeup_count and validity checks
  unchanged. Use wakeup_srcu for lifetime of active source names; best-effort
  field snapshot, not a wakeup-policy input. SELinux remains enforcing.
- BCM4361 DHD_EXPORT_CNTL_FILE path initializes logtrace_val to 1; change
  the diagnostic firmware TRACE event subscription default to 0. Existing
  sysfs opt-in remains. Does not suppress other events, change wake IRQs,
  Wi-Fi powersave timers, clocks, voltage, thermal, TEE, or workload policy.
  Possible benefit remains speculative until device A/B.
- Keep tested vendor byte-identical; source dump does not reproduce it.
  No security HAL stub or disabling security services.
- No hardware changes, DTB, RAM policy, GPU, camera, OC permission budget,
  SELinux or KernelSU changes.

Test: host regressions plus full source and exact-config Image/DTB builds,
compare original DTBH and ramdisk, preserve original footer and command line
except established auto_oc=1. Keep baseline pair for rollback. Use read-only
before/after collector; no raw user logs in source. Confirm normal Wi-Fi,
SIM, camera/flash/video, sleep/wake, charging, notifications, temperature,
UI and battery. Cannot claim one-day battery life before device testing.
