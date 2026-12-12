# The Lineage kernel task builds the in-tree modules before SPRD_MODULES.
J3_GPU := vendor/sprd/modules/libgpu/gpu/utgard
J3_WLAN := vendor/sprd/wcn/wifi/sc2331/6.0
J3_DRIVER_ARGS = ARCH=arm BUILD=$(if $(filter eng,$(TARGET_BUILD_VARIANT)),debug,release) KDIR=$(abspath $(KERNEL_OUT)) CROSS_COMPILE=$(KERNEL_TOOLCHAIN_PATH)

.PHONY: SPRD_MODULES
SPRD_MODULES:
	$(MAKE) $(MAKE_FLAGS) -C $(J3_GPU) MALI_PLATFORM=sc8830 $(J3_DRIVER_ARGS)
	$(MAKE) $(MAKE_FLAGS) -C $(J3_WLAN) SPRDWL_PLATFORM=sc8830 USING_PP_CORE=2 $(J3_DRIVER_ARGS)
	mkdir -p $(KERNEL_MODULES_OUT) $(PRODUCT_OUT)/system/lib/modules
	set -e; for src in $(J3_GPU)/mali.ko $(J3_WLAN)/sprdwl.ko $$(sed 's|^kernel/|$(abspath $(KERNEL_OUT))/|' $(KERNEL_OUT)/modules.order); do \
	    name=$${src##*/}; \
	    $(KERNEL_TOOLCHAIN_PATH)strip --strip-unneeded -o $(KERNEL_MODULES_OUT)/$$name $$src; \
	    ln -sf /lib/modules/$$name $(PRODUCT_OUT)/system/lib/modules/$$name; \
	done
