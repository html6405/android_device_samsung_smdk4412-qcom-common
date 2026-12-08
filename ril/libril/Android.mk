# Copyright 2006 The Android Open Source Project
# Copyright 2018 The LineageOS Project

ifeq ($(BOARD_PROVIDES_LIBRIL),true)

LOCAL_PATH:= $(call my-dir)
include $(CLEAR_VARS)

LOCAL_VENDOR_MODULE := true

LOCAL_SRC_FILES:= \
    ril.cpp \
    ril_event.cpp\
    RilSapSocket.cpp \
    ril_service.cpp \
    sap_service.cpp

LOCAL_SHARED_LIBRARIES := \
    liblog \
    libutils \
    libcutils \
    libhardware_legacy \
    librilutils \
    android.hardware.radio@1.0 \
    android.hardware.radio@1.1 \
    android.hardware.radio.deprecated@1.0 \
    libhidlbase

LOCAL_STATIC_LIBRARIES := \
    libprotobuf-c-nano-enable_malloc-32bit \

LOCAL_CFLAGS += -Wall -Wextra -Wno-unused-parameter -Werror
LOCAL_CFLAGS += -DPB_FIELD_32BIT

# Preserve the IMS APN class across the seven-string legacy setup request.
# Other Exynos4 LTE products require independent multi-context validation.
ifeq ($(TARGET_PRODUCT),lineage_i9305)
    LOCAL_CFLAGS += -DEXYNOS_QCOM_LEGACY_IMS_PROFILE
endif

ifneq ($(filter lineage_n8020 lineage_n5120 lineage_t0lte lineage_i9305,$(TARGET_PRODUCT)),)
    LOCAL_CFLAGS += -DEXYNOS_QCOM_RIL_STARTUP_TRACE
endif

ifneq ($(filter lineage_n8020 lineage_n5120 lineage_t0lte lineage_i9305,$(TARGET_PRODUCT)),)
    LOCAL_CFLAGS += -DEXYNOS_QCOM_DEFER_INITIAL_RIL_STATE -DEXYNOS_QCOM_WAIT_FOR_VENDOR_INIT
endif

ifeq ($(SIM_COUNT), 2)
    LOCAL_CFLAGS += -DANDROID_MULTI_SIM -DDSDA_RILD1
    LOCAL_CFLAGS += -DANDROID_SIM_COUNT_2
endif

ifneq ($(DISABLE_RILD_OEM_HOOK),)
    LOCAL_CFLAGS += -DOEM_HOOK_DISABLED
endif

LOCAL_C_INCLUDES += external/nanopb-c

LOCAL_MODULE:= libril
LOCAL_SANITIZE := integer

include $(BUILD_SHARED_LIBRARY)

endif # BOARD_PROVIDES_LIBRIL
