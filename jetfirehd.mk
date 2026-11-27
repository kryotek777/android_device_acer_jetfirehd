# Acer Iconia One 10 B3-A30 (MT8163), AOSP 6.0.1
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)
$(call inherit-product, device/acer/jetfirehd/device.mk)

PRODUCT_NAME := jetfirehd
PRODUCT_DEVICE := jetfirehd
PRODUCT_BRAND := acer
PRODUCT_MODEL := Iconia One 10 B3-A30
PRODUCT_MANUFACTURER := Acer
