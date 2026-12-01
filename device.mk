LOCAL_PATH := device/acer/jetfirehd

# ---- Kernel (prebuilt, Image.gz-dtb renamed to "kernel")
ifeq ($(TARGET_PREBUILT_KERNEL),)
LOCAL_KERNEL := device/acer/jetfirehd-kernel/kernel
else
LOCAL_KERNEL := $(TARGET_PREBUILT_KERNEL)
endif

# NOTE: use += everywhere. The old ":=" here wiped every PRODUCT_COPY_FILES
# entry inherited from core_64_bit.mk/full_base.mk (media codecs, permissions...).
PRODUCT_COPY_FILES += $(LOCAL_KERNEL):kernel

# ---- Ramdisk files (stock MTK ones; init.rc/init.environ.rc/zygote rc come from AOSP)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/fstab.mt8163:root/fstab.mt8163 \
    $(LOCAL_PATH)/rootdir/init.mt8163.rc:root/init.mt8163.rc \
    $(LOCAL_PATH)/rootdir/init.mt8163.usb.rc:root/init.mt8163.usb.rc \
    $(LOCAL_PATH)/rootdir/init.project.rc:root/init.project.rc \
    $(LOCAL_PATH)/rootdir/init.aee.rc:root/init.aee.rc \
    $(LOCAL_PATH)/rootdir/init.xlog.rc:root/init.xlog.rc \
    $(LOCAL_PATH)/rootdir/init.modem.rc:root/init.modem.rc \
    $(LOCAL_PATH)/rootdir/ueventd.mt8163.rc:root/ueventd.mt8163.rc \
    $(LOCAL_PATH)/rootdir/init.recovery.mt8163.rc:root/init.recovery.mt8163.rc

# ---- Properties. Ramdisk default.prop (replaces the hand-written default.prop)
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.mtk_key_manager_kb_path=1 \
    ro.mount.fs=EXT4 \
    persist.service.acm.enable=0 \
    camera.disable_zsl_mode=1 \
    debug.atrace.tags.enableflags=0 \
    dalvik.vm.image-dex2oat-Xms=64m \
    dalvik.vm.image-dex2oat-Xmx=64m \
    dalvik.vm.dex2oat-Xms=64m \
    dalvik.vm.dex2oat-Xmx=512m

# Debug access (only takes effect meaningfully on eng/userdebug)
ADDITIONAL_DEFAULT_PROPERTIES += ro.secure=0 ro.adb.secure=0
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += persist.sys.usb.config=mtp,adb

# ---- system/build.prop: diff the STOCK build.prop against out/.../system/build.prop
# and port the ro.* lines that matter here. Likely candidates:
# PRODUCT_PROPERTY_OVERRIDES += ro.hardware.egl=mali   # Mali loader tag; check stock build.prop
# PRODUCT_PROPERTY_OVERRIDES += ro.mediatek.platform=MT8163

PRODUCT_PACKAGES += wpa_supplicant wpa_cli hostapd

PRODUCT_PACKAGES += audio.a2dp.default audio.usb.default audio.r_submix.default

PRODUCT_PACKAGES += Launcher3
# ---- Blobs: generated, see tools/gen_vendor.py
$(call inherit-product-if-exists, vendor/acer/jetfirehd/device-vendor.mk)
# Uncomment after the core set boots:
$(call inherit-product-if-exists, vendor/acer/jetfirehd/device-vendor-extra.mk)

$(call inherit-product, device/acer/jetfirehd/lowmem/lowmem.mk)

PRODUCT_PROPERTY_OVERRIDES += \
    wifi.interface=wlan0 \
    qemu.hw.mainkeys=0 \
    dalvik.vm.heapgrowthlimit=96m \
    dalvik.vm.heapsize=256m \
    ro.sf.lcd_density=160 \
    persist.logd.density=160 \
    ro.opengles.version=196608 \
    debug.hwui.render_dirty_regions=false \
    ro.sf.hwrotation=0 \
    ro.com.android.mobiledata=false
