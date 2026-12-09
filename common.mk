#
# Copyright (C) 2013 The CyanogenMod Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

LOCAL_PATH := device/samsung/smdk4412-qcom-common

# GPS
PRODUCT_PACKAGES += \
    gps.default \
    libgps.utils \
    libloc_core \
    libloc_eng

PRODUCT_PROPERTY_OVERRIDES += \
    ro.gps.agps_provider=1 \
    ro.qc.sdk.izat.premium_enabled=0 \
    ro.qc.sdk.izat.service_mask=0x0 \
    persist.gps.qc_nlp_in_use=0

ifeq ($(TARGET_VOICE_TECH), cdma)
    GPS_CONF := $(LOCAL_PATH)/gps/etc/gps-cdma.conf
else
    GPS_CONF := $(LOCAL_PATH)/gps/etc/gps.conf
endif

PRODUCT_COPY_FILES += \
    $(GPS_CONF):/system/etc/gps.conf \
    $(LOCAL_PATH)/gps/etc/sap.conf:/system/etc/sap.conf

# Import the single definition of the Qualcomm LTE service pair.
ifneq ($(filter lineage_i9305 lineage_n5120 lineage_n8020 lineage_t0lte,$(TARGET_PRODUCT)),)
PRODUCT_COPY_FILES += $(LOCAL_PATH)/qcks/exynos4-qcks-services.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/exynos4-qcks-services.rc
endif

# Devices with a labeled staging directory import the system_ext fragment.
ifneq ($(filter lineage_i9305 lineage_n5120 lineage_n8020 lineage_t0lte,$(TARGET_PRODUCT)),)
PRODUCT_COPY_FILES += $(LOCAL_PATH)/qcks/exynos4-qcks-staging.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/hw/exynos4-qcks-staging.rc
endif

# Products using named mounts do not need the legacy helper.
ifeq ($(filter lineage_n5120 lineage_i9305 lineage_t0lte,$(TARGET_PRODUCT)),)
PRODUCT_COPY_FILES += \
	$(LOCAL_PATH)/qcks/qcks.sh:vendor/bin/qcks.sh \
	$(LOCAL_PATH)/qcks/qcks.rc:vendor/etc/init/qcks.rc
endif

# First-stage EFS checks run before the runtime APEX linker is available.
PRODUCT_PACKAGES += e2fsck_early_system

# RIL
PRODUCT_PACKAGES += libshim_ril

# Telephony reads this platform property from the system partition.
PRODUCT_SYSTEM_PROPERTIES += \
    ro.telephony.ril.config=fakeiccid,legacypollstate,pollcardonradioon,recoverradioonrilreconnect

# Art
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    dalvik.vm.dex2oat-threads=1 \
    dalvik.vm.image-dex2oat-threads=1

# Vendor properties
-include $(LOCAL_PATH)/vendor_prop.mk

# LTE modem transport and APN readiness use one service on all four products.
ifneq ($(filter lineage_i9305 lineage_n5120 lineage_n8020 lineage_t0lte,$(TARGET_PRODUCT)),)
PRODUCT_PACKAGES += exynos4-rild-gate exynos4-modem-observer
PRODUCT_COPY_FILES += $(LOCAL_PATH)/ril-compat/exynos4-apn-staging.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/exynos4-apn-staging.rc
endif
