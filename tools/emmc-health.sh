#!/bin/sh
# Reads the eMMC wear indicators (EXT_CSD bytes 267-269) through debugfs. Needs adb root; works only on eMMC 5.0+ that reports them.
adb shell 'mount | grep -q debugfs || mount -t debugfs none /sys/kernel/debug' >/dev/null 2>&1
F=$(adb shell 'ls /sys/kernel/debug/mmc0/*/ext_csd 2>/dev/null' | tr -d '\r' | head -1)
[ -n "$F" ] || { echo "no ext_csd under /sys/kernel/debug/mmc0 (kernel without mmc debugfs?)"; exit 1; }
HEX=$(adb shell "cat $F" | tr -d '\r\n ')
byte() { echo "$HEX" | cut -c$((2*$1+1))-$((2*$1+2)); }
REV=$(byte 192); EOL=$(byte 267); A=$(byte 268); B=$(byte 269)
echo "EXT_CSD_REV=0x$REV (life-time fields are valid from 0x07 = eMMC 5.0)"
echo "PRE_EOL_INFO=0x$EOL  (01 normal, 02 warning: 80% of spare blocks used, 03 urgent)"
for p in "A (SLC/system area) $A" "B (MLC/user area) $B"; do set -- $p
  v=$(( 0x$(echo $p | awk '{print $NF}') )); [ $v -ge 1 ] && [ $v -le 10 ] && r="$(( (v-1)*10 ))-$(( v*10 ))% of life used" || { [ $v -eq 11 ] && r="exceeded 100%" || r="not reported"; }
  echo "DEVICE_LIFE_TIME_EST_TYP_$(echo $p | cut -d' ' -f1): 0x$(echo $p | awk '{print $NF}') -> $r"; done
