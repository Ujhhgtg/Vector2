#!/system/bin/sh

# Run in the namespace being cleaned. Soft reboot can leave the old wrapper
# bind mounted after its daemon exits. Remove only Vector's compiler mounts,
# before the next daemon opens and caches the original APEX executables.
targets=$(awk '
    $4 ~ /\/adb\/modules[^ ]*\/zygisk_vector\/bin\/dex2oat(32|64)$/ &&
    $5 ~ /^\/apex\/[^\/]+\/bin\/dex2oat(d)?(32|64)?$/ { print $5 }
' /proc/self/mountinfo) || exit 1

for target in $targets; do
    # A daemon may have restarted more than once, stacking identical bind mounts.
    while awk -v target="$target" '
        $5 == target && $4 ~ /\/adb\/modules[^ ]*\/zygisk_vector\/bin\/dex2oat(32|64)$/ { found=1 }
        END { exit !found }
    ' /proc/self/mountinfo; do
        umount "$target" || exit 1
    done
done
