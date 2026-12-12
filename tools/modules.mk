# GNU Make only. Capture the local module declarations without invoking Soong.
TARGET_DEVICE := j3xnlte
TARGET_BOARD_PLATFORM := sc8830
my-dir = $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
all-makefiles-under = $(wildcard $(1)/*/Android.mk)
harness := $(dir $(lastword $(MAKEFILE_LIST)))
CLEAR_VARS := $(harness)clear.inc
BUILD_PREBUILT := $(harness)capture.inc
BUILD_SHARED_LIBRARY := $(BUILD_PREBUILT)
BUILD_STATIC_LIBRARY := $(BUILD_PREBUILT)
BUILD_EXECUTABLE := $(BUILD_PREBUILT)
local_modules :=
include device/samsung/j3xnlte/Android.mk

expected := libinit_j3xnlte libsecril-client libsecnativefeature libril rild \
    libgpsshim libprotobufshim fstab.sc8830 init.board.rc init.sc8830.rc \
    init.sc8830.usb.rc init.wifi.rc ueventd.sc8830.rc
check:
	@test -z "$(filter-out $(local_modules),$(expected))"
	@echo "Resolved $(words $(local_modules)) local module declarations and their input files"
