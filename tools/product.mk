# GNU Make smoke test against the Oreo product importer, from the platform root.
.DEFAULT_GOAL := check
PLATFORM_VERSION_CODENAME := REL
TARGET_CORE_JARS := core-oj core-libart conscrypt okhttp bouncycastle apache-xml
BUILD_SYSTEM := build/make/core
SRC_TARGET_DIR := build/target
TARGET_COPY_OUT_SYSTEM := system
TARGET_COPY_OUT_VENDOR := system/vendor
TARGET_BUILD_VARIANT := userdebug
TARGET_DEVICE := j3xnlte
TARGET_PRODUCT := lineage_j3xnlte
ANDROID_BUILD_TOP := $(CURDIR)
HOST_OS := linux
empty :=
space := $(empty) $(empty)
include $(BUILD_SYSTEM)/node_fns.mk
include $(BUILD_SYSTEM)/product.mk
tree := device/samsung/j3xnlte
entry := $(call get-product-makefiles,$(tree)/AndroidProducts.mk)
product := $(patsubst lineage_j3xnlte:%,%,$(strip $(entry)))
$(call import-products,$(product))
include $(tree)/BoardConfig.mk
prefix := PRODUCTS.$(product)
copies := $($(prefix).PRODUCT_COPY_FILES)
packages := $($(prefix).PRODUCT_PACKAGES)
sources := $(foreach pair,$(copies),$(firstword $(subst :, ,$(pair))))
local_sources := $(filter device/samsung/% vendor/samsung/% vendor/sprd/% frameworks/native/% frameworks/av/% device/common/%,$(sources))
missing := $(foreach src,$(local_sources),$(if $(wildcard $(src)),,$(src)))
destinations := $(foreach pair,$(copies),$(word 2,$(subst :, ,$(pair))))
required := fstab.sc8830 rild init.j3xnlte.rc hwcomposer.sc8830 camera.sc8830 NQNfcNci
check:
	@test "$(words $(destinations))" = "$(words $(sort $(destinations)))" || { echo "Duplicate copy destinations"; exit 1; }
	@test "$($(prefix).PRODUCT_CHARACTERISTICS)" = phone
	@test "$($(prefix).PRODUCT_NAME)" = lineage_j3xnlte
	@test "$($(prefix).PRODUCT_DEVICE)" = j3xnlte
	@test "$($(prefix).PRODUCT_MODEL)" = SM-J320FN
	@test -f $(TARGET_KERNEL_SOURCE)/arch/arm/configs/$(TARGET_KERNEL_CONFIG)
	@test -f $(TARGET_RECOVERY_FSTAB) && test -f $(DEVICE_MANIFEST_FILE)
	@test "$(TARGET_OTA_ASSERT_DEVICE)" = j3xnlte,j3xnltexx
	@test -z "$(strip $(filter-out $(packages),$(required)))" || { echo 'Missing packages $(filter-out $(packages),$(required))'; exit 1; }
	@test -z "$(strip $(missing))" || { echo 'Missing sources $(missing)'; exit 1; }
	@echo "Imported product and checked $(words $(local_sources)) copy sources for $($(prefix).PRODUCT_NAME)"
