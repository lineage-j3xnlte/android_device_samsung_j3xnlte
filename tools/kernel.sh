#!/usr/bin/env bash
# From the Android root, or a partial checkout with only kernel, vendor/sprd and device.
set -euo pipefail
export ARCH=arm
export CROSS_COMPILE=${CROSS_COMPILE:-$PWD/prebuilts/gcc/linux-x86/arm/arm-eabi-4.8/bin/arm-eabi-}
out=$(realpath -m "${1:-out/j3-kernel-test}")
obj="$out/obj"
tree=device/samsung/j3xnlte
kernel=kernel/samsung/sharkls
mkdir -p "$obj" "$out/host"
args=(-C "$kernel" O="$obj" HOSTCFLAGS="-O2 -fcommon" -j"${JOBS:-3}")
make "${args[@]}" j3xnlte_defconfig
make "${args[@]}" zImage dtbs
make "${args[@]}" modules
make -f "$tree/common/modules.mk" SPRD_MODULES KERNEL_OUT="$obj" \
    HOSTCFLAGS="-O2 -fcommon" KERNEL_MODULES_OUT="$out/root/lib/modules" \
    PRODUCT_OUT="$out" KERNEL_TOOLCHAIN_PATH="$CROSS_COMPILE" TARGET_BUILD_VARIANT=userdebug
cc -o "$out/host/dtbToolSprd" vendor/sprd/open-source/tools/dtbtool/dtbtool.c
make -f "$tree/common/bootimg.mk" "$out/dt.img" PRODUCT_OUT="$out" \
    TARGET_CUSTOM_DTBTOOL=dtbToolSprd HOST_OUT_EXECUTABLES="$out/host" \
    KERNEL_OUT="$obj" KERNEL_ARCH=arm BOARD_KERNEL_PAGESIZE=2048 \
    INSTALLED_KERNEL_TARGET="$obj/arch/arm/boot/zImage" INSTALLED_RECOVERYIMAGE_TARGET="$out/recovery.img"
cp "$obj/arch/arm/boot/zImage" "$out/"
test -s "$out/dt.img"
for m in mali sprdwl; do test -s "$out/root/lib/modules/$m.ko"; done
