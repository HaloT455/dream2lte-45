#!/usr/bin/env bash
set -euo pipefail
[[ $# == 2 && ( "$1" == before || "$1" == after ) ]] || { echo "Usage: $0 before|after REPORT_DIR"; exit 2; }
[[ $(adb get-state) == device && $(adb shell getprop sys.boot_completed | tr -d '\r') == 1 ]] || { echo "Android must be booted"; exit 1; }
out="$2/$1"
mkdir -p "$out"
adb shell 'su -c sh' > "$out/power-cpu.txt" <<'DEVICE'
date
cat /proc/uptime
getenforce
for p in /sys/devices/system/cpu/cpufreq/policy*; do
    echo "===== $p ====="
    for f in scaling_governor scaling_cur_freq scaling_min_freq scaling_max_freq stats/time_in_state alice_nexus/oc_status alice_nexus/nexus_mode alice_nexus/nexus_budget; do
        echo "--- $f"
        cat "$p/$f" 2>/dev/null || echo unavailable
    done
done
cat /sys/power/nexus_sleep_stats
for f in capacity temp voltage_now current_now charge_counter; do
    echo "--- battery/$f"
    cat "/sys/class/power_supply/battery/$f" 2>/dev/null || echo unavailable
done
cat /proc/swaps
DEVICE
adb shell cat /proc/meminfo > "$out/meminfo.txt"
adb shell cat /proc/vmstat > "$out/vmstat.txt"
adb shell cat /proc/pressure/memory > "$out/psi.txt"
adb shell dumpsys cpuinfo > "$out/cpu.txt"
adb shell dumpsys thermalservice > "$out/thermal.txt"
adb shell dumpsys gfxinfo com.sec.android.app.launcher | grep -E 'Graphics info for pid|Total frames rendered:|Janky frames:|percentile:|Slow UI thread|Missed Vsync' > "$out/launcher.txt" || true
adb shell dumpsys SurfaceFlinger | grep -Ei '(Total|HWC|GPU) missed frame count' > "$out/surfaceflinger.txt" || true
echo "Saved $out (no raw logcat, no screenshots). Review before sharing."
