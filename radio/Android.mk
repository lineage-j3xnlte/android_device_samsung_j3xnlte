# Copyright 2006 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0
# Device-local build rules for the SC9830I radio ABI.
LOCAL_PATH := device/samsung/j3xnlte/hardware/ril/libril
include $(CLEAR_VARS)
LOCAL_MODULE := libril
LOCAL_SRC_FILES := ril.cpp ril_event.cpp RilSocket.cpp RilSapSocket.cpp
LOCAL_C_INCLUDES := $(LOCAL_PATH)/include $(LOCAL_PATH)/../include external/nanopb-c
LOCAL_EXPORT_C_INCLUDE_DIRS := $(LOCAL_PATH)/../include
LOCAL_SHARED_LIBRARIES := liblog libutils libbinder libcutils libhardware_legacy librilutils
LOCAL_STATIC_LIBRARIES := libprotobuf-c-nano-enable_malloc
LOCAL_SANITIZE := integer
LOCAL_PROPRIETARY_MODULE := true
include $(BUILD_SHARED_LIBRARY)

LOCAL_PATH := device/samsung/j3xnlte/hardware/ril/rild
include $(CLEAR_VARS)
LOCAL_MODULE := rild
LOCAL_SRC_FILES := rild.c
LOCAL_INIT_RC := rild.rc
LOCAL_SHARED_LIBRARIES := liblog libcutils libril libdl
LOCAL_WHOLE_STATIC_LIBRARIES := librilutils_static
LOCAL_C_INCLUDES := $(TARGET_OUT_HEADERS)/libril
LOCAL_PROPRIETARY_MODULE := true
include $(BUILD_EXECUTABLE)

LOCAL_PATH := device/samsung/j3xnlte/hardware/ril/libsecril-client
include $(CLEAR_VARS)
LOCAL_MODULE := libsecril-client
LOCAL_SRC_FILES := secril-client.cpp
LOCAL_SHARED_LIBRARIES := liblog libutils libbinder libcutils libhardware_legacy
LOCAL_PROPRIETARY_MODULE := true
include $(BUILD_SHARED_LIBRARY)

LOCAL_PATH := device/samsung/j3xnlte/hardware/ril/libsecnativefeature
include $(CLEAR_VARS)
LOCAL_MODULE := libsecnativefeature
LOCAL_SRC_FILES := SecNativeFeatureCIf.cpp SecNativeFeatureCppIf.cpp
LOCAL_C_INCLUDES := external/expat/lib
LOCAL_SHARED_LIBRARIES := liblog libexpat libcutils
LOCAL_PROPRIETARY_MODULE := true
include $(BUILD_SHARED_LIBRARY)

LOCAL_PATH := device/samsung/j3xnlte/hardware/libshims
include $(CLEAR_VARS)
LOCAL_MODULE := libprotobufshim
LOCAL_SRC_FILES := libprotobufshim.cpp
LOCAL_SHARED_LIBRARIES := libprotobuf-cpp-full
LOCAL_PROPRIETARY_MODULE := true
include $(BUILD_SHARED_LIBRARY)

include $(CLEAR_VARS)
LOCAL_MODULE := libgpsshim
LOCAL_SRC_FILES := libgpsshim.cpp
LOCAL_SHARED_LIBRARIES := libsensor
LOCAL_PROPRIETARY_MODULE := true
include $(BUILD_SHARED_LIBRARY)
