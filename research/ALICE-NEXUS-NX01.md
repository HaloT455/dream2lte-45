# ALICE NEXUS NX01 – experimental dream2lte governor

Base: NG05 e382db7c029ffb5dbf3310f9db6458db8f987afc.
Retain the NG03 RBIN and NG04 Mali sample fixes, native Samsung EGO
energy model, original OPP/ASV, DTBH, KernelSU, SELinux, memory config
and R42A camera-fixed vendor.

* NEXUS is a deterministic governor, not a trained ML model.
* One registered governor reports alice_nexus. Legacy requests to write
  energy_aware are accepted in strict energy-aware-only mode. Retain
  the existing energy_aware sysfs directory and boot module parameter
  namespace for vendor/ramdisk compatibility. Programs that compare
  the returned governor string literally must be tested on-device.
* auto_oc=1, allow_oc=0 for the experimental boot. Existing explicit
  manual override and externally imposed policy minima are unchanged;
  neither is part of the automatic lease guarantee.
* Per-cluster lease budget: start empty, refill at at most one nanosecond
  per three inactive nanoseconds, up to 60ms. Require 2ms confirmed
  demand and at least 12ms credit. Grant 12–60ms according to utilization
  relative to native capacity and available credit. Charge the entire
  grant immediately; no early-exit refund. No fixed 180ms cooldown.
  A policy/QoS ceiling at or below native maximum discards credit.
* The monotonic hrtimer revokes expired permission without requiring a
  scheduler sample. Worker rechecks the lease and current QoS before
  and after a driver transition. This limits permission, not guaranteed
  silicon residency: interrupt/worker delay, hardware transitions, driver
  failures and policy floors can affect actual applied frequency.
* Not a measured thermal/power model. QoS is a constraint, not a direct
  sensor. No changes to thermal, clock frequencies, voltage or ACME.
* Read-only telemetry lives at policy*/energy_aware/nexus_budget and
  existing oc_status. Watch actual frequency, temperature, frame pacing,
  battery, camera and suspend; compare with same vendor/NG05 boot.
* Public CI compiles Image/DTB only; private exact-config job verifies
  original R42A layout and preserves the vendor image. No auto flash.
* Roll back with the tested R42A pair. Do not install on any other model.
  Neither build nor host tests prove device boot or all-day battery life.
