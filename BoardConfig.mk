LOCAL_PATH := device/acer/jetfirehd

# ---- Architecture (kernel is arm64, userspace is 64/32 like stock: ro.zygote=zygote64_32)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a53

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_2ND_CPU_ABI := armeabi-v7a
# try cortex-a53 here if the tree accepts it
TARGET_2ND_CPU_VARIANT := cortex-a15

TARGET_BOARD_PLATFORM := mt8163
TARGET_BOOTLOADER_BOARD_NAME := mt8163
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# ---- Kernel / boot image (values taken from the stock boot.img)
BOARD_KERNEL_BASE := 0x40078000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x03f88000
BOARD_KERNEL_TAGS_OFFSET := 0x0df88000
BOARD_MKBOOTIMG_ARGS := --kernel_offset $(BOARD_KERNEL_OFFSET) \
                        --ramdisk_offset $(BOARD_RAMDISK_OFFSET) \
                        --tags_offset $(BOARD_KERNEL_TAGS_OFFSET) \
                        --board 1495762508
# NOTE: stock MTK boot images wrap kernel+ramdisk in 512-byte headers, see tools/mtkhdr.py

# androidboot.selinux=permissive is ONLY honoured by eng/userdebug init (ALLOW_PERMISSIVE_SELINUX)
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2 androidboot.hardware=mt8163 androidboot.selinux=permissive

# ---- Binder: must match the kernel. Check CONFIG_ANDROID_BINDER_IPC_32BIT in your .config
TARGET_USES_64_BIT_BINDER := true

# ---- Partitions. system size MUST be <= the real partition (see README: blockdev --getsize64)
TARGET_USERIMAGES_USE_EXT4 := true
BOARD_FLASH_BLOCK_SIZE := 4096
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
# 4 GiB, the value from your original tree (you confirmed it matches the device)
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 4294967296
BOARD_USERDATAIMAGE_PARTITION_SIZE := 838860800
BOARD_CACHEIMAGE_PARTITION_SIZE := 536870912
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_USERIMAGES_SPARSE_EXT_DISABLED := false

# ---- Graphics
USE_OPENGL_RENDERER := true
VSYNC_EVENT_PHASE_OFFSET_NS := 0
# BUILD_EMULATOR_OPENGL removed: it is an emulator-only option and builds goldfish GL libs

# ---- Misc
# re-enable Bluetooth once the MTK combo-chip path is understood
BOARD_HAVE_BLUETOOTH := false
USE_CAMERA_STUB := true
# stock ships audio.primary.mt8163
BOARD_USES_GENERIC_AUDIO := false

# ---- SELinux: put only the MTK *additions* here (see README)
BOARD_SEPOLICY_DIRS += $(LOCAL_PATH)/sepolicy

TARGET_RECOVERY_FSTAB := $(LOCAL_PATH)/rootdir/fstab.mt8163

WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_HOSTAPD_DRIVER := NL80211
WIFI_DRIVER_FW_PATH_PARAM := /dev/wmtWifi
WIFI_DRIVER_FW_PATH_STA := STA
WIFI_DRIVER_FW_PATH_AP := AP
WIFI_DRIVER_FW_PATH_P2P := P2P
WIFI_DRIVER_STATE_CTRL_PARAM := /dev/wmtWifi
WIFI_DRIVER_STATE_ON := 1
WIFI_DRIVER_STATE_OFF := 0

