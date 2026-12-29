#!/system/bin/sh
# KernelSU late_start service. No alarms, wake locks, swap or block writes.
# Only persist one bounded scalar; no per-app/usage history.
set -f
umask 077
DIR=/data/adb/alice-nexus-memory
FILE="$DIR/profile"
PRIOR=
STATS=
# Wait once for the kernel parameter, then stop if this kernel lacks it.
for attempt in 1 2 3 4 5 6; do
    set +f
    for p in /sys/module/*/parameters/nexus_gpu_prior; do
        [ -w "$p" ] || continue
        s="${p%/*}/nexus_gpu_stats"
        [ -r "$s" ] || continue
        PRIOR="$p"
        STATS="$s"
        break
    done
    set -f
    [ -n "$PRIOR" ] && break
    sleep 10
done
[ -n "$PRIOR" ] || exit 0

# Validate plain text; never source the file or interpret user strings.
prior=0
if [ -f "$FILE" ] && [ ! -L "$FILE" ]; then
    IFS= read -r record < "$FILE"
    case "$record" in
        'v1 0') prior=0 ;;
        'v1 1') prior=1 ;;
        'v1 2') prior=2 ;;
    esac
fi
printf '%s\n' "$prior" > "$PRIOR" || exit 0

# Ordinary relative sleep: no alarm to wake a suspended phone.
# One write maximum per six awake-clock hours, and only on change.
last_samples=0
last_rebounds=0
while sleep 21600; do
    IFS=' ' read -r a b c d < "$STATS" || exit 0
    case "$a $b $c" in samples=*' holds='*' rebounds='*) ;; *) exit 0 ;; esac
    samples="${a#samples=}"
    rebounds="${c#rebounds=}"
    case "$samples:$rebounds" in *[!0-9:]*|:*|*:) exit 0 ;; esac
    [ "${#samples}" -le 10 ] && [ "${#rebounds}" -le 10 ] || exit 0
    [ "$samples" -ge "$last_samples" ] &&
        [ "$rebounds" -ge "$last_rebounds" ] || {
            last_samples="$samples"
            last_rebounds="$rebounds"
            continue
        }
    ds=$((samples-last_samples))
    dr=$((rebounds-last_rebounds))
    [ "$ds" -ge 128 ] || continue
    last_samples="$samples"
    last_rebounds="$rebounds"
    next="$prior"
    if [ "$dr" -ge 4 ] && [ "$((dr*100))" -ge "$ds" ] && [ "$prior" -lt 2 ]; then
        next=$((prior+1))
    elif [ "$((dr*200))" -lt "$ds" ] && [ "$prior" -gt 0 ]; then
        next=$((prior-1))
    fi
    [ "$next" != "$prior" ] || continue
    [ ! -L "$DIR" ] || exit 0
    mkdir -p "$DIR" || exit 0
    chmod 700 "$DIR" || exit 0
    tmp=$(mktemp "$DIR/.profile.XXXXXX") || exit 0
    if printf 'v1 %s\n' "$next" > "$tmp" && chmod 600 "$tmp" &&
        mv -f "$tmp" "$FILE"; then
        printf '%s\n' "$next" > "$PRIOR" || exit 0
        prior="$next"
    else
        rm -f "$tmp"
        exit 0
    fi
done
