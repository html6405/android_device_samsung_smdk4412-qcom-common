ifneq ($(filter lineage_n5120 lineage_n8020 lineage_i9305 lineage_t0lte,$(TARGET_PRODUCT)),)
# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0

LOCAL_PATH := $(call my-dir)
include $(CLEAR_VARS)
LOCAL_MODULE := exynos_qcom_libsec_ril_compat
LOCAL_MODULE_STEM := libsec-ril
LOCAL_MODULE_SUFFIX := .so
LOCAL_MODULE_CLASS := SHARED_LIBRARIES
LOCAL_VENDOR_MODULE := true
LOCAL_MODULE_TARGET_ARCH := arm
LOCAL_CHECK_ELF_FILES := false
LOCAL_STRIP_MODULE := false
LOCAL_SHARED_LIBRARIES := smdk4412_libcutils_compat

_qcom_ril_device := $(patsubst lineage_%,%,$(TARGET_PRODUCT))
_qcom_ril_input := vendor/samsung/$(_qcom_ril_device)/proprietary/lib/libsec-ril.so
_qcom_ril_apn_fixup := $(LOCAL_PATH)/apn_fixup.py
_qcom_ril_patchelf := prebuilts/extract-tools/linux-x86/bin/patchelf-0_17_2
_qcom_ril_output := $(call intermediates-dir-for,SHARED_LIBRARIES,$(LOCAL_MODULE))/fixed/libsec-ril.so
$(_qcom_ril_output): PRIVATE_PATCHELF := $(_qcom_ril_patchelf)
$(_qcom_ril_output): PRIVATE_APN_FIXUP := $(_qcom_ril_apn_fixup)
$(_qcom_ril_output): PRIVATE_RIL_DEVICE := $(_qcom_ril_device)
$(_qcom_ril_output): $(_qcom_ril_input) $(_qcom_ril_patchelf) $(_qcom_ril_apn_fixup)
	@mkdir -p $(dir $@)
	cp $< $@
	$(PRIVATE_PATCHELF) --replace-needed libcutils-v29.so smdk4412_libcutils_compat.so $@
	python3 "$(PRIVATE_APN_FIXUP)" "$@" "$(PRIVATE_RIL_DEVICE)"

LOCAL_PREBUILT_MODULE_FILE := $(_qcom_ril_output)
include $(BUILD_PREBUILT)

endif
