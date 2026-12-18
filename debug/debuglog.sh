#!/system/bin/sh
# Writes dmesg, logcat, properties and processes of each boot to
# /boot/logs/bootN (N = 1..9, rotating), syncing every second so the files
# survive a sudden reboot, plus memory and GPU buffer use every 5 seconds
# in mem.txt. Started by init.debuglog.rc.
# /boot is mounted read-only in first stage (android-sdcard overlay).
M=/boot
mount -o remount,rw $M || exit 1
mkdir -p $M/logs
n=$(cat $M/logs/last 2>/dev/null)
n=$(( ${n:-0} % 9 + 1 ))
echo $n > $M/logs/last
D=$M/logs/boot$n
rm -rf $D
mkdir -p $D
cat /proc/cmdline > $D/cmdline.txt
dmesg -w > $D/kernel.txt 2>&1 &
( until logcat -b all -v threadtime > $D/logcat.txt 2>&1; do sleep 1; done ) &
i=0
while true; do
    if [ $((i % 5)) -eq 0 ]; then
        { echo "== $(cut -d" " -f1 /proc/uptime)"
          grep -E "MemAvailable|SwapFree|CmaTotal|CmaFree" /proc/meminfo
          cat /sys/kernel/debug/dri/0/bo_stats 2>/dev/null; } >> $D/mem.txt
    fi
    i=$((i + 1))
    getprop > $D/props.txt
    ps -A > $D/ps.txt
    sync
    sleep 1
done
