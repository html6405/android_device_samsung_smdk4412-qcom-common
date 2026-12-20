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
    $(GPS_CONF):$(TARGET_COPY_OUT_SYSTEM)/etc/gps.conf \
    $(GPS_CONF):$(TARGET_COPY_OUT_VENDOR)/etc/gps.conf \
    $(LOCAL_PATH)/gps/etc/sap.conf:$(TARGET_COPY_OUT_VENDOR)/etc/sap.conf

# Devices with named mounts use shared QCKS staging.
ifeq ($(filter lineage_n8020 lineage_n5120,$(TARGET_PRODUCT)),)
PRODUCT_COPY_FILES += \
	$(LOCAL_PATH)/qcks/qcks.sh:vendor/bin/qcks.sh \
	$(LOCAL_PATH)/qcks/qcks.rc:vendor/etc/init/qcks.rc
endif

# Dependencies of the Samsung RIL used by the Qualcomm LTE variants.
PRODUCT_PACKAGES += \
    libshim_ril \
    libnetutils.vendor \
    libsqlite.vendor

ifneq ($(filter lineage_n5120 lineage_n8020,$(TARGET_PRODUCT)),)
PRODUCT_SYSTEM_PROPERTIES += \
    ro.telephony.ril.config=fakeiccid,legacypollstate,pollcardonradioon,recoverradioonrilreconnect
else
PRODUCT_PROPERTY_OVERRIDES += \
    ro.telephony.ril.config=fakeiccid,legacypollstate,pollcardonradioon
endif

# Legacy radio recovery for devices that still depend on it.
ifeq ($(filter lineage_n8020 lineage_n5120,$(TARGET_PRODUCT)),)
PRODUCT_PACKAGES += radioreset.rc
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/radioreset/restart_rild.sh:vendor/bin/restart_rild.sh
endif

# Art
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    dalvik.vm.dex2oat-threads=1 \
    dalvik.vm.image-dex2oat-threads=1

# Vendor properties
-include $(LOCAL_PATH)/vendor_prop.mk

# Shared named-mount Qualcomm startup and DE APN gate.
ifneq ($(filter lineage_n5120 lineage_n8020,$(TARGET_PRODUCT)),)
PRODUCT_PACKAGES += \
    exynos4-rild-gate \
    exynos4-modem-observer \
    android.hardware.radio@1.4-service.legacy
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/qcks/exynos4-qcks-services.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/exynos4-qcks-services.rc \
    $(LOCAL_PATH)/qcks/exynos4-qcks-staging.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/hw/exynos4-qcks-staging.rc \
    $(LOCAL_PATH)/ril-compat/exynos4-apn-staging.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/exynos4-apn-staging.rc
endif
