#!/system/bin/sh

# This stage runs again after KernelSU has stopped Android and activated module
# updates. It also handles upgrading from a version without the pre-stop hook.
MODDIR="${0%/*}"
exec sh "$MODDIR/emulated-soft-reboot.sh"
