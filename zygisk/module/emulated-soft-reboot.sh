#!/system/bin/sh

# KernelSU runs this before stopping Android. Release the old daemon's preloaded
# DEX, Binder services and private mounts before activating an updated module.
# The open lockfile identifies our daemon even after app_process changes its name.
lock=/data/adb/lspd/lock
MODDIR="${0%/*}"
cleanup_mounts() {
    nsenter -t 1 -m -- /system/bin/sh "$MODDIR/dex2oat-mounts.sh"
}
[ -f "$lock" ] || { cleanup_mounts; exit $?; }
fuser -k -TERM "$lock" 2>/dev/null || { cleanup_mounts; exit $?; }

# Give ART's shutdown hooks time to release the lock. KernelSU gives this entire
# stage a shared five-second deadline, so do not wait indefinitely for a daemon.
attempt=0
while fuser -s "$lock" 2>/dev/null; do
    if [ "$attempt" -ge 20 ]; then
        fuser -k -KILL "$lock" 2>/dev/null
        cleanup_mounts
        exit $?
    fi
    sleep 0.1
    attempt=$((attempt + 1))
done
cleanup_mounts
