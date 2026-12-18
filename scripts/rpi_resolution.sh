#!/vendor/bin/sh
# Display mode for drm_hwcomposer, read from resolution.txt on the boot
# partition: <width>x<height>[@<refresh>], e.g. 1280x720 or 1366x768@60.
# Empty or missing keeps the preferred mode the display reports.
mode=$(tr -d '\r\n\t ' < /boot/resolution.txt 2>/dev/null)
case "$mode" in
    [1-9]*x[1-9]*) setprop debug.drm.mode.force "$mode" ;;
esac
