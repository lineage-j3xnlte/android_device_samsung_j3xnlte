# Copyright (C) 2017 The Lineage Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

include device/samsung/scx30g-common/BoardConfigCommon.mk
# SCX35's optional healthd library is absent on SharkLS.
BOARD_HAL_STATIC_LIBRARIES := $(filter-out libhealthd.sc8830,$(BOARD_HAL_STATIC_LIBRARIES))
WITHOUT_CHECK_API :=

TARGET_OTA_ASSERT_DEVICE := j3xnlte,j3xnltexx
TARGET_KERNEL_CONFIG := j3xnlte_defconfig
TARGET_INIT_VENDOR_LIB := libinit_j3xnlte
TARGET_RECOVERY_DEVICE_MODULES := libinit_j3xnlte
BOARD_NFC_CHIPSET := pn548
TARGET_USES_NQ_NFC := true
TARGET_HAS_LEGACY_CAMERA_HAL1 := true

J3_PATH := device/samsung/j3xnlte
J3_HW := $(J3_PATH)/hardware

TARGET_NO_RADIOIMAGE := true
TARGET_CPU_SMP := true
ARCH_ARM_HAVE_TLS_REGISTER := true

BOARD_NEEDS_MEMORYHEAPION_SPRD := true
BOARD_USE_EMMC := true

DEVICE_RESOLUTION := 720x1280

TARGET_BOOTLOADER_BOARD_NAME := SC9830I

# Include path
TARGET_SPECIFIC_HEADER_PATH := $(J3_HW)/include

TARGET_KERNEL_SOURCE := kernel/samsung/sharkls
TARGET_KERNEL_HAVE_EXFAT := true
TARGET_KERNEL_HAVE_NTFS := true
NEED_KERNEL_MODULE_ROOT := true

# include SPRD_MODULES
include device/samsung/j3xnlte/common/modules.mk

TARGET_KERNEL_MODULES := SPRD_MODULES
TARGET_IGNORE_RO_BOOT_REVISION := true

BOARD_KERNEL_TAGS_OFFSET := 0x00000100
BOARD_KERNEL_CMDLINE := console=ttyS1,115200n8
BOARD_MKBOOTIMG_ARGS := --kernel_offset 0x00008000 --ramdisk_offset $(BOARD_RAMDISK_OFFSET) --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)

BOARD_CUSTOM_BOOTIMG := true
BOARD_CUSTOM_BOOTIMG_MK := device/samsung/j3xnlte/common/bootimg.mk

TARGET_CUSTOM_DTBTOOL := dtbToolSprd

BOARD_BOOTIMAGE_PARTITION_SIZE := 20971520
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 20971520
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2147483648
# Reserve space for data encryption (5272240128-16384)
BOARD_USERDATAIMAGE_PARTITION_SIZE := 5272223744
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200
BOARD_PERSISTIMAGE_PARTITION_SIZE := 10485760
BOARD_FLASH_BLOCK_SIZE := 131072

BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_SUPPRESS_SECURE_ERASE := true
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# lineagehw
BOARD_HARDWARE_CLASS := hardware/samsung/lineagehw/


# Boot animation
TARGET_SCREEN_HEIGHT := 1280
TARGET_SCREEN_WIDTH := 720
TARGET_BOOTANIMATION_PRELOAD := true
TARGET_BOOTANIMATION_TEXTURE_CACHE := true

# telephony
BOARD_PROVIDES_RILD := true
USE_BOOT_AT_DIAG := true
BOARD_RIL_CLASS := ../../../$(J3_HW)/ril/java/

# lights
TARGET_PROVIDES_LIBLIGHT := true

# Graphics
TARGET_GPU_PLATFORM := utgard
USE_OVERLAY_COMPOSER_GPU := true
NUM_FRAMEBUFFER_SURFACE_BUFFERS := 3

MAX_VIRTUAL_DISPLAY_DIMENSION := 2048
MAX_EGL_CACHE_SIZE := 2048*1024
MAX_EGL_CACHE_KEY_SIZE := 12*1024

# Storage
TARGET_USE_CUSTOM_LUN_FILE_PATH := "/sys/devices/20200000.usb/gadget/lun%d/file"

include $(J3_PATH)/camera.mk

# Audio
BOARD_USES_GENERIC_AUDIO := true
BOARD_USES_ALSA_AUDIO := false
BUILD_WITH_ALSA_UTILS := false
BOARD_AUDIO_OLD_MODEM := false

# Charger
BOARD_CHARGER_DISABLE_INIT_BLANK := true
HAVE_KEYBOARD_BACKLIGHT := false

# zygote whitelist
PATH_WHITELIST_EXTRA_H := "/sys/devices/sec-battery.4/power_supply/battery/batt_lp_charging"

# Replace the common tree’s Broadcom configuration with Marlin.
BOARD_HAVE_BLUETOOTH_BCM := false
USE_BLUETOOTH_BCM4343 := false
BOARD_CUSTOM_BT_CONFIG := $(J3_HW)/configs/bluetooth/libbt_vndcfg.txt
SPRD_WCNBT_CHISET := marlin
BOARD_SPRD_WCNBT_MARLIN := true

BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := $(J3_HW)/configs/bluetooth
BOARD_BLUEDROID_VENDOR_CONF := $(J3_HW)/configs/bluetooth/libbt_vndcfg.txt

# WIFI configs
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
WPA_SUPPLICANT_VERSION      := VER_2_1_DEVEL
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_sprdwl
BOARD_HOSTAPD_DRIVER        := NL80211
BOARD_HOSTAPD_PRIVATE_LIB   := lib_driver_cmd_sprdwl
BOARD_WLAN_DEVICE           := sc2341
WIFI_DRIVER_FW_PATH_PARAM   := "/data/misc/wifi/fwpath"
WIFI_DRIVER_FW_PATH_STA     := "sta_mode"
WIFI_DRIVER_FW_PATH_P2P     := "p2p_mode"
WIFI_DRIVER_FW_PATH_AP      := "ap_mode"
WIFI_DRIVER_MODULE_PATH     := "/system/lib/modules/sprdwl.ko"
WIFI_DRIVER_MODULE_NAME     := "sprdwl"

# DRM
BOARD_WIDEVINE_OEMCRYPTO_LEVEL := 3

# SHIMS
TARGET_LD_SHIM_LIBS := \
    /system/vendor/bin/gpsd|/system/vendor/lib/libgpsshim.so \
    /system/vendor/lib/libsec-ril.so|/system/vendor/lib/libprotobufshim.so \
    /system/vendor/lib/libsec-ril-dsds.so|/system/vendor/lib/libprotobufshim.so

BOARD_SEPOLICY_DIRS += $(J3_PATH)/sepolicy
TARGET_SYSTEM_PROP := $(J3_PATH)/system.prop
TARGET_RECOVERY_FSTAB := $(J3_PATH)/rootdir/fstab.sc8830
DEVICE_MANIFEST_FILE := $(J3_PATH)/manifest.xml
TARGET_RECOVERY_PIXEL_FORMAT := "ABGR_8888"
RECOVERY_GRAPHICS_FORCE_SINGLE_BUFFER := true
