# Samsung Galaxy J3 (2016) SM-J320FN · LineageOS 15.1

Experimental Android 8.1 source port for **j3xnlte**. No OTA, boot image or recovery has been tested. Do not flash the individual kernel files. A complete build still needs a compatible Android build host and device testing.

## Build from a fresh workspace

Use a dedicated Linux checkout with the Oreo build dependencies, Git, repo, Python 3 for the checks, the legacy Python environment required by Oreo scripts, GNU Make, bc and enough space for a full Android tree and its output. Start in an empty directory. If you have already extracted the source archive at device/samsung/j3xnlte, skip the git clone command.

```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-15.1
git clone -b lineage-15.1 https://github.com/lineage-j3xnlte/android_device_samsung_j3xnlte.git device/samsung/j3xnlte
tree=device/samsung/j3xnlte
mkdir -p .repo/local_manifests
cp "$tree/j3xnlte.xml" .repo/local_manifests/
repo sync -j4
"$tree/tools/patches.sh" --check
"$tree/tools/patches.sh" --apply
python3 "$tree/tools/check.py"
source build/envsetup.sh
lunch lineage_j3xnlte-userdebug
mka bacon
```

The patch command changes shared Android projects in place. It checks every patch before applying any, recognizes already applied changes and stops on conflicts. Use a separate checkout for other targets. The default check mode reports Ready or Present. Expect a successful build to put its ZIP under out/target/product/j3xnlte/. This procedure has only been exercised through the product and kernel checks.

## Source choices

- The gtel3g device branch named lineage-15.1 describes core33g. This port uses lineage-15.1-gtel3 for the device and lineage-15.1-gtel3g for SCX30G. The adapted SPRD, SCX35 and SCX30G product files live under common/. The gtel3g graphics, GNSS callback and suspend patches are included. The ADB authorization changes are omitted.
- The J3 uses SC9830I with Android platform name sc8830, a 720 × 1280 display and a different partition layout. The phone uses the SharkLS kernel, J3 fstab, init, LTE RIL, Marlin connectivity, camera settings, overlays and NFC configuration. The tablet kernel and vendor payloads are excluded. The common SharkLS repository supplies files and module definitions. Its original product and board makefiles are not inherited.
- The device uses j3xnlte_defconfig, stock Lineage recovery rules with Samsung image packaging, and ext4 cache matching the recovery fstab. The runtime fstab also lists F2FS. Check actual partition sizes, filesystem types and bootloader compatibility against the handset before testing. The OTA allowlist covers only j3xnlte and j3xnltexx.
- The vendor/sprd revision is 0fb371c47c9ce9634c5f3db2e3822b849e7a3c82. A local revert of 18921edb5313bc8fa9220f90f96dd53d6889ecec produced the same tree. Do not revert it a second time.
- The supplied cm-14.1 j3xlte files are a provisional source of proprietary binaries. Their ABI and behavior on Oreo still need testing. For authorized SM-J320FN stock files, add system/vendor/firmware/libpn548ad_fw.so as vendor/samsung/j3xnlte/proprietary/firmware/libpn548ad_fw.so and system/bin/calibration_init as vendor/samsung/j3xnlte/proprietary/bin/calibration_init before building. Both are detected automatically. The firmware and calibration tool were absent during validation.

## Standalone kernel check

From the same source root run `device/samsung/j3xnlte/tools/kernel.sh`. The test uses ARM GCC 4.8, the kernel DTC and dtbToolSprd. It writes under out/j3-kernel-test by default. Override CROSS_COMPILE with an absolute prefix ending in arm-eabi- if needed. Use a clean output directory. With a modern host compiler the script passes -fcommon to the old kernel host tools.

The separate kernel archive includes matching source tarballs. For a minimal rebuild, extract the device source archive, then the nested sharkls.tar.gz and sprd-drivers.tar.gz into the same empty root, supply the toolchain and run the standalone script. The Git suffix of the kernel release can differ in an exported source tree. Build the kernel and its modules together.

## Verification limits

The GNU Make test uses the real Oreo product importer with selected environment variables. It checks product identity, required package names in the product list, recovery and kernel paths, and selected copy sources. It does not resolve every Android module or run Soong, the linker, SELinux policy compilation or OTA packaging. The checks do not establish bootability. Validate a full build, backup and recovery path before any handset testing. Prioritize storage mounts, SELinux denials, display, calls and mobile data, Wi-Fi, Bluetooth, audio, sensors, cameras, GPS and NFC.
