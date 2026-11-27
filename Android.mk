LOCAL_PATH := $(call my-dir)
ifeq ($(TARGET_DEVICE),jetfirehd)
include $(call all-makefiles-under,$(LOCAL_PATH))
endif
