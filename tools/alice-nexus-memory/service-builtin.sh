#!/system/bin/sh
# Fixed, embedded, late-boot helper for the kernel-learned scalar ONLY.
# No user script, network, swap, block I/O, alarms, or SELinux edits.
set -f
umask 077
PATH=/system/bin
export PATH
DIR=/data/adb/alice-nexus-memory
FILE="$DIR/profile"
LEGACY=/data/adb/modules/alice_nexus_memory
# The NX48 module may already be installed. Do not run two writers.
if [ -f "$LEGACY/service.sh" ] && [ ! -e "$LEGACY/disable" ] &&
   [ ! -e "$LEGACY/remove" ]; then
    exit 0
fi
# Only use the existing root-owned KernelSU data directory.
[ -d /data/adb ] && [ ! -L /data/adb ] || exit 0
case "$(stat -c '%u:%a' /data/adb)" in
    0:700|0:710|0:711|0:750|0:751|0:755) ;;
    *) exit 0 ;;
esac
if [ -e "$DIR" ] || [ -L "$DIR" ]; then
    [ -d "$DIR" ] && [ ! -L "$DIR" ] || exit 0
    [ "$(stat -c '%u:%a' "$DIR")" = 0:700 ] || exit 0
fi
set +f
PRIOR=
AUTO=
for p in /sys/module/*/parameters/nexus_gpu_prior; do
    [ -w "$p" ] || continue
    a="${p%/*}/nexus_gpu_auto_memory"
    [ -r "$a" ] || continue
    PRIOR="$p"
    AUTO="$a"
    break
done
set -f
[ -n "$PRIOR" ] || exit 0
enabled() {
    case "$(cat "$AUTO")" in Y|y|1) return 0 ;; *) return 1 ;; esac
}
enabled || exit 0
saved=0
if [ -e "$FILE" ] || [ -L "$FILE" ]; then
    [ -f "$FILE" ] && [ ! -L "$FILE" ] || exit 0
    [ "$(stat -c '%u:%a:%s' "$FILE")" = 0:600:5 ] || exit 0
    IFS= read -r record < "$FILE" || exit 0
    case "$record" in
        'v1 0') saved=0 ;;
        'v1 1') saved=1 ;;
        'v1 2') saved=2 ;;
        *) exit 0 ;;
    esac
    printf '%s\n' "$saved" > "$PRIOR" || exit 0
fi
# No new wake alarm. Save after 35 minutes, then at most once per six
# awake-clock hours, only when the kernel's bounded prior changed.
delay=2100
while sleep "$delay"; do
    delay=21600
    enabled || exit 0
    IFS= read -r learned < "$PRIOR" || exit 0
    case "$learned" in 0|1|2) ;; *) exit 0 ;; esac
    [ "$learned" != "$saved" ] || continue
    [ ! -L "$DIR" ] && [ ! -L "$FILE" ] || exit 0
    if [ ! -d "$DIR" ]; then mkdir -m 700 "$DIR" || exit 0; fi
    [ "$(stat -c '%u:%a' "$DIR")" = 0:700 ] || exit 0
    if [ -e "$FILE" ]; then
        [ -f "$FILE" ] && [ "$(stat -c '%u:%a:%s' "$FILE")" = 0:600:5 ] || exit 0
    fi
    tmp=$(mktemp "$DIR/.profile.XXXXXX") || exit 0
    if printf 'v1 %s\n' "$learned" > "$tmp" && chmod 600 "$tmp" &&
        mv -f "$tmp" "$FILE"; then
        saved="$learned"
    else
        rm -f "$tmp"
        exit 0
    fi
done
