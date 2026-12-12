# J320FN hardware additions to the gtel3g common products.
J3_HW := device/samsung/j3xnlte/hardware
J3_VENDOR := $(TARGET_COPY_OUT_VENDOR)
DEVICE_PACKAGE_OVERLAYS += $(J3_HW)/overlay

$(call inherit-product, vendor/sprd/proprietaries/proprietaries-scx35l.mk)
$(call inherit-product, device/common/gps/gps_eu_supl.mk)

# Keep the SCX35 HIDL service set and its native power implementation.
PRODUCT_PACKAGES += \
    android.hardware.configstore@1.0-service \
    android.hardware.graphics.allocator@2.0-impl \
    android.hardware.graphics.allocator@2.0-service \
    android.hardware.drm@1.0-impl \
    android.hardware.nfc@1.0-impl \
    android.hardware.renderscript@1.0-impl

PRODUCT_PACKAGES += \
    gralloc.sc8830 hwcomposer.sc8830 sprd_gsp.sc8830 libGLES_mali.so \
    libGLES_android libion libmemoryheapion libefuse libbm AdvancedDisplay \
    libcamoem libexif libexifa libjpega liboemcrypto libboringssl-compat \
    libstagefright_sprd_soft_h264dec libstagefright_sprd_soft_mpeg4dec

# Audio calibration and camera profiles come from the handset.
PRODUCT_PACKAGES += audio.primary.sc8830 libvbpga libvbeffect
PRODUCT_COPY_FILES += \
    $(foreach f,audio_hw.xml audio_para audio_policy.conf codec_pga.xml tiny_hw.xml,\
        $(J3_HW)/configs/audio/$(f):$(J3_VENDOR)/etc/$(f)) \
    device/samsung/scx35-common/configs/media/media_codecs.xml:$(J3_VENDOR)/etc/media_codecs.xml \
    $(J3_HW)/configs/media/media_profiles.xml:$(J3_VENDOR)/etc/media_profiles.xml

# LTE RIL, modem services and GNSS.
PRODUCT_PACKAGES += \
    libril librilutils rild libsecril-client libsecnativefeature libatchannel \
    modem_control refnotify cp_diskserver libnvexchange libdumpdata \
    libgpsshim libprotobufshim
PRODUCT_PROPERTY_OVERRIDES += \
    ro.telephony.ril_class=SlteRIL \
    ro.sdcardfs.enable=true \
    wifi.interface=wlan0
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    rild.libpath=/vendor/lib/libsec-ril.so \
    rild.libpath2=/vendor/lib/libsec-ril-dsds.so
PRODUCT_COPY_FILES += \
    $(foreach f,libsec-ril.so libsec-ril-dsds.so,$(J3_HW)/ril/vendor/$(f):$(J3_VENDOR)/lib/$(f)) \
    $(J3_HW)/gps/gps.default.so:$(J3_VENDOR)/lib/hw/gps.default.so \
    $(J3_HW)/gps/gps.xml:$(J3_VENDOR)/etc/gps.xml \
    $(J3_HW)/gps/gpsd:$(J3_VENDOR)/bin/gpsd \
    $(J3_HW)/gps/gps.cer:$(J3_VENDOR)/bin/gps.cer \
    $(J3_HW)/gps/libwrappergps.so:$(J3_VENDOR)/lib/libwrappergps.so

# SC2331 connectivity. Use one supplicant configuration per destination.
PRODUCT_PACKAGES += download wcnd wcnd_cli wificond wifilogd libwpa_client
PRODUCT_COPY_FILES += \
    $(foreach f,connectivity_calibration.ini connectivity_configure.ini,\
        $(J3_HW)/configs/wcn/$(f):$(J3_VENDOR)/etc/$(f)) \
    $(foreach f,sc2331_fdl.bin sc2331_fw.bin,$(J3_HW)/configs/wcn/$(f):$(J3_VENDOR)/firmware/$(f)) \
    $(foreach f,iop_bt.db iop_device_list.conf,$(J3_HW)/configs/bluetooth/$(f):$(J3_VENDOR)/etc/bluetooth/$(f)) \
    $(foreach f,mcs.ini wpa_supplicant.conf wpa_supplicant_overlay.conf p2p_supplicant_overlay.conf,\
        $(J3_HW)/configs/wpa_supplicant/$(f):$(J3_VENDOR)/etc/wifi/$(f))

J3_SERVICES := cp_diskserver data download gpsd hostapd kill_phone macloader \
    modem_control modemd p2p_supplicant refnotify smd_symlink wcnd wpa_supplicant
PRODUCT_COPY_FILES += $(foreach f,$(J3_SERVICES),$(J3_HW)/init/init_rc/$(f).rc:$(J3_VENDOR)/etc/init/$(f).rc)
J3_KEYS := gpio-keys headset-keyboard sci-keypad sec_touchkey sprd-eic-keys sprd-gpio-keys
PRODUCT_COPY_FILES += $(foreach f,$(J3_KEYS),$(J3_HW)/keylayout/$(f).kl:$(J3_VENDOR)/usr/keylayout/$(f).kl)
J3_FEATURES := android.hardware.bluetooth android.hardware.usb.host android.hardware.faketouch \
    android.hardware.touchscreen.multitouch.distinct android.hardware.touchscreen.multitouch.jazzhand
PRODUCT_COPY_FILES += $(foreach f,$(J3_FEATURES),frameworks/native/data/etc/$(f).xml:system/etc/permissions/$(f).xml)
