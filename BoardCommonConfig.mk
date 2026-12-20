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

TARGET_SPECIFIC_HEADER_PATH := device/samsung/smdk4412-qcom-common/include

# GPS
TARGET_NO_RPC := true

# Radio
BOARD_GLOBAL_CFLAGS += -DDISABLE_ASHMEM_TRACKING

TARGET_PROCESS_SDK_VERSION_OVERRIDE += \
    /vendor/bin/smdexe=19 \
    /vendor/bin/qcks=19 \
    /vendor/bin/ks=19 \
    /vendor/bin/qmiproxy=19 \
    /vendor/bin/qmuxd=19 \
    /vendor/lib/libcsd-client.so=19

# Releasetools
TARGET_RELEASETOOLS_EXTENSIONS := $(LOCAL_PATH)/releasetools

TARGET_LD_SHIM_LIBS += \
    /vendor/lib/libsec-ril.so|libshim_ril.so

DEXPREOPT_GENERATE_APEX_IMAGE := false
DEXPREOPT_USE_APEX_IMAGE := false

# QMI policy shared by Qualcomm LTE variants.
BOARD_VENDOR_SEPOLICY_DIRS += device/samsung/smdk4412-qcom-common/selinux/vendor

# Shared named-mount LTE startup policy.
ifneq ($(filter lineage_n5120 lineage_n8020,$(TARGET_PRODUCT)),)
BOARD_VENDOR_SEPOLICY_DIRS += \
    device/samsung/smdk4412-qcom-common/selinux/qcks-services/vendor \
    device/samsung/smdk4412-qcom-common/selinux/qcks-staging/vendor \
    device/samsung/smdk4412-qcom-common/selinux/modem-transport/vendor
SYSTEM_EXT_PUBLIC_SEPOLICY_DIRS += device/samsung/smdk4412-qcom-common/selinux/modem-transport/public
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += \
    device/samsung/smdk4412-qcom-common/selinux/modem-transport/private \
    device/samsung/smdk4412-qcom-common/selinux/telephony-config/private \
    device/samsung/smdk4412-qcom-common/selinux/private
endif
