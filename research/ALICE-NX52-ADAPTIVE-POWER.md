# NX52 Mini ALICE: battery estimator and optional adaptive OC budget

Parent NX51 4b2f8ee2155d0c46750e2796dc3ca5134a98c52c, user reports NX51 is
still fairly power hungry. Kernel build logs prove the Samsung battery_v2
driver and VPU/SCore/IVA drivers are already built. Cached battery driver
data are in mV and mA (SEC_BATTERY_CURRENT_MA); negative current is discharge.

- One observation from the existing full Samsung battery monitor, plus
  reset on its existing cable work. No new polling, I2C transactions,
  alarms, wake locks, VPU jobs or background daemon.
- Estimate instantaneous pack power in mW from cached average current
  and voltage; estimate discharge rate from SOC changes over >=20 min,
  including elapsed suspended time; smooth via fixed-point EWMA.
  SOC is quantized, not a calibrated coulomb meter. No estimate until
  a valid positive SOC drop; reset on charging, upward SOC, invalid
  readings or long gaps. Report validity and age, not guaranteed hours.
- Optional auto OC refill divisor increases from 8 to 16 only while a
  fresh validated observation is in conservation mode (SOC <=20% or
  learned rate >=15%/h, hysteresis). Native clocks, QoS, thermal,
  explicit OC mode and the 12–48ms grant length are untouched.
  Ideal sustained permission cap ~11.1% to ~5.9% while conserving;
  not a measured energy savings result. Missing signal falls back to NX51
  after ten awake-clock minutes; no extra scheduler timer.
- Read policy*/alice_nexus/power_stats; battery_aware parameter permits
  root A/B disabling. State is RAM-only; the matched NX50 GPU prior helper
  and its existing tiny /data persistence are unchanged.
- Private CI audits the exact NX51 vendor for Dolby/Sony effect and VPU/
  vision filenames, configuration and ELF dependencies. System/APEX
  dependencies cannot be resolved from vendor alone. No unverified
  proprietary library, audio route, VPU task, display mode, charging
  control or SELinux change. Speaker Dolby needs actual effect UUID,
  registered library, route and runtime compatibility evidence.
- Rollback: exact NX51 boot; identical vendor. No automatic flashing.
