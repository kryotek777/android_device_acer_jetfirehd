#!/bin/sh
# One-file memory snapshot of the tablet. Run when idle after boot, and again right after Firefox crashes.
{
echo "== meminfo"; adb shell cat /proc/meminfo
echo "== swaps / zram"; adb shell cat /proc/swaps; adb shell 'for f in disksize orig_data_size compr_data_size mem_used_total; do echo $f: $(cat /sys/block/zram0/$f 2>/dev/null); done'
echo "== lowmemorykiller"; adb shell 'cat /sys/module/lowmemorykiller/parameters/minfree /sys/module/lowmemorykiller/parameters/adj; cat /proc/sys/vm/swappiness'
echo "== props"; adb shell getprop | grep -E 'low_ram|heapgrowth|heapsize|ro.build.type'
echo "== procrank"; adb shell procrank 2>&1 | head -40
echo "== dumpsys meminfo (summary)"; adb shell dumpsys meminfo | head -60
echo "== kernel OOM / lmk kills"; adb shell dmesg | grep -iE 'lowmemorykiller|Out of memory|oom-killer|Killed process' | tail -20
echo "== logcat kills"; adb logcat -b all -d | grep -iE 'lowmemorykiller|am_kill|Out of memory|OutOfMemory' | tail -20
} > memreport.txt 2>&1
echo "written memreport.txt"
