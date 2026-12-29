#!/system/bin/sh
# Remove only this module's small persistent profile.
rm -f /data/adb/alice-nexus-memory/profile
rmdir /data/adb/alice-nexus-memory 2>/dev/null || true
