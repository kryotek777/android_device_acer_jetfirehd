# Low-memory tuning. Inherit from device.mk:  $(call inherit-product, device/acer/jetfirehd/lowmem/lowmem.mk)
PRODUCT_COPY_FILES += \
    device/acer/jetfirehd/lowmem/zram.sh:system/etc/zram.sh \
    device/acer/jetfirehd/lowmem/init.lowmem.rc:root/init.lowmem.rc
# Marks the device as low-RAM: fewer cached processes, lighter UI, and Chromium/WebView switch to their low-end mode.
PRODUCT_PROPERTY_OVERRIDES += ro.config.low_ram=true
