# SCX30G and SCX35 select these module names. Bind them to the J3 ramdisk.
LOCAL_PATH := device/samsung

define j3-root-file
include $$(CLEAR_VARS)
LOCAL_MODULE := $(notdir $(1))
LOCAL_MODULE_CLASS := ETC
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_PATH := $$(TARGET_ROOT_OUT)
LOCAL_SRC_FILES := $(1)
include $$(BUILD_PREBUILT)
endef

$(foreach file, \
    j3xnlte/rootdir/fstab.sc8830 \
    j3xnlte/rootdir/init.sc8830.rc \
    j3xnlte/rootdir/init.board.rc \
    j3xnlte/rootdir/init.wifi.rc \
    j3xnlte/hardware/rootdir/etc/ueventd.sc8830.rc \
    scx35-common/rootdir/init.sc8830.usb.rc, \
    $(eval $(call j3-root-file,$(file))))
