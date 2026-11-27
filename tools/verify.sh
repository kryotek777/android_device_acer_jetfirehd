#!/bin/sh
# Run on the PC after flashing and booting, with the tablet connected. Send back verify.txt.
{
adb root >/dev/null; sleep 2
echo "== build"; adb shell getprop | grep -E 'ro.build.(type|characteristics|date)\]|wifi.interface|heapgrowthlimit|heapsize|ro.opengles|lcd_density'
echo "== memory"; adb shell grep -E 'MemTotal\|MemFree' /proc/meminfo
echo "== wifi pieces"; adb shell ls -l /dev/wmtWifi /dev/stpwmt; adb shell ps | grep -E 'wmt|6620|conn|wpa'
adb shell wpa_supplicant -v 2>&1 | head -1
adb shell ls -l /system/lib/libwpa_client.so /system/lib64/libwpa_client.so /system/lib/libhardware_legacy.so /system/lib64/libhardware_legacy.so
echo "== system_server ids"; adb shell 'pid=$(ps | grep system_server | head -1 | tr -s " " | cut -d" " -f2); grep -E "Uid|Groups" /proc/$pid/status'
echo "== toggle Wi-Fi on now, wait 15 s, then press Enter"; read x
adb shell getprop wlan.driver.status; adb shell ip link | grep -E 'wlan|p2p'
adb shell dumpsys wifi | grep -E 'curState|Supplicant state|mNetworkInfo|rec\[' | tail -25
adb logcat -b all -d -v threadtime | grep -aE 'WifiHW|WifiMonitor|WifiStateMachine' | tail -30
echo "== audio"; adb shell ps | grep -E 'mediaserver|audioserver'; adb shell cat /proc/asound/cards; adb shell ls /dev/snd
adb logcat -b all -d | grep -aE 'AudioFlinger|AudioPolicy|audio_hw|audio.primary' | tail -30
echo "== services crash-looping"; adb shell dmesg | grep -E "init: Service .* exited" | awk '{print $NF, $0}' | cut -c1-120 | tail -8
} 2>&1 | tee verify.txt
echo "written verify.txt"
