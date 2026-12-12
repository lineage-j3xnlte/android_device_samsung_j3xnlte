ifneq ($(filter $(LOCAL_MODULE),$(local_modules)),)
$(error Repeated module $(LOCAL_MODULE))
endif
local_modules += $(LOCAL_MODULE)
$(foreach file,$(LOCAL_SRC_FILES) $(LOCAL_INIT_RC),$(if $(wildcard $(LOCAL_PATH)/$(file)),,$(error Missing $(LOCAL_PATH)/$(file))))
