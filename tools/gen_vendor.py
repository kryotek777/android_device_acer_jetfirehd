#!/usr/bin/env python3
"""Turn the old proprietary.mk (flat PRODUCT_COPY_FILES list) into:
   vendor/acer/jetfirehd/proprietary-files.txt   (the reviewable source of truth)
   vendor/acer/jetfirehd/device-vendor.mk        (core blobs, always installed)
   vendor/acer/jetfirehd/device-vendor-extra.mk  (camera/modem/etc, off by default)
Usage: gen_vendor.py proprietary.mk <aosp_root>
Blobs stay at device/acer/jetfirehd/proprietary/ -> move them to vendor/acer/jetfirehd/proprietary/.
"""
import re, sys, os
src, root = sys.argv[1], sys.argv[2]
out = os.path.join(root, "vendor/acer/jetfirehd"); os.makedirs(out, exist_ok=True)

# AOSP already builds these: copying the stock one too causes duplicate-target clashes
AOSP_OWNED = re.compile(r"/(libGLES_android\.so|audio\.(a2dp|r_submix|usb)\.default\.so|audio_policy\.stub\.so|"
                        r"dhcpcd|pppd|sdcard|dumpstate)$")
# Not needed for "browser + terminal"; keep them out of the first boot to shrink the problem
EXTRA = re.compile(r"(libcam|camera|mtkcam|hal3a|libcameracustom|libcamalgo|libcamdrv|"
                   r"voicecommand|pittpatt|OperaMax|operator|ccci|rild|mtkril|/etc/radvd|wide-dhcpv6|"
                   r"6620|mt6627|akmd|ami304|bmm|mpud|qmc|mc64|cmmb|hotknot|agps|gps|"
                   r"/bin/(aee|atci|emdlogger|mdlogger|dualmdlogger|extmdlogger|md_minilog|met_log))", re.I)

# Connectivity (Wi-Fi) needs these even though they match EXTRA patterns (6620_launcher downloads the WMT firmware)
CORE_FORCE = re.compile(r"(6620_launcher|6620_wmt|wmt_loader|WMT_SOC|WIFI_RAM|ROMv2|stp_dump)")

# Not installed: AOSP builds its own once WPA_SUPPLICANT_VERSION is set; Wi-Fi Direct needs MTK's patched HAL.
DROP = re.compile(r"/(android\.hardware\.wifi\.direct\.xml|bin/(wpa_supplicant|wpa_cli|hostapd|hostapd_cli)|lib(64)?/libwpa_client\.so)$")

# No modem on this tablet (Wi-Fi only): none of the telephony/IMS/video-telephony stack can ever work.
# The android.hardware.telephony.gsm permission is dropped too, so the framework stops reporting telephony.
TELEPHONY = re.compile(r"(bin/(ccci_\w+|mtkrild\w*|gsm0710muxd\w*|muxreport|md_ctrl|md_minilog_util|pppd_dt|init\.gprs-pppd|"
                       r"vtservice|atci_service|atcid|rild_dongle|emdlogger\w*|mdlogger|dualmdlogger|extmdlogger)"
                       r"|lib(64)?/(mtk-ril\w*|librilmtk\w*|libmal_(imsmngr|rilproxy|simmngr|datamngr|mdmngr|nwmngr)|libimsma\w*|volte_imsm|libmtk_vt_\w+|libvt_\w+|"
                       r"libem_modem_jni|libatciserv_jni)\.so"
                       r"|etc/permissions/android\.hardware\.telephony\.gsm\.xml|etc/virtual-spn-conf-by-imsi\.xml)$")

core, extra, skipped = [], [], []
for line in open(src):
    m = re.match(r"PRODUCT_COPY_FILES \+= \$\(PROPRIETARY_ROOT\)/(\S+?):(/\S+)", line.strip())
    if not m: continue
    rel, dest = m.groups(); dest = dest.lstrip("/")
    if DROP.search("/" + dest): skipped.append(dest); continue
    if TELEPHONY.search("/" + dest): skipped.append(dest); continue
    if AOSP_OWNED.search("/" + dest): skipped.append(dest); continue
    (extra if EXTRA.search(dest) and not CORE_FORCE.search(dest) else core).append((rel, dest))

def write_mk(path, items, header):
    with open(path, "w") as f:
        f.write("# {}\nV := vendor/acer/jetfirehd/proprietary\nPRODUCT_COPY_FILES += \\\n".format(header))
        f.write(" \\\n".join("    $(V)/{}:{}".format(r, d) for r, d in items) + "\n")
write_mk(os.path.join(out, "device-vendor.mk"), core, "core blobs (display, GPU, audio, wifi, nvram, thermal...)")
write_mk(os.path.join(out, "device-vendor-extra.mk"), extra, "extra blobs: camera/modem/sensors/gps/logging. Enable once boot works.")
with open(os.path.join(out, "proprietary-files.txt"), "w") as f:
    f.write("# core\n" + "\n".join(d for _, d in core) + "\n\n# extra\n" + "\n".join(d for _, d in extra) + "\n")
print("core={} extra={} skipped(AOSP-owned)={}".format(len(core), len(extra), len(skipped)))
for s in skipped: print("  skipped:", s)
