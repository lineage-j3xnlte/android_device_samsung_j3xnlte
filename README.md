# LineageOS 15.1 for Galaxy J3 (2016) SM-J320FN

Experimental gtel3g-based branch for **j3xnlte**. This branch has passed source checks. A full OTA build and a successful boot remain unverified.

## What supplies the platform

Both the product and board configurations use gtel3g's **SCX30G → SCX35 → SPRD** inheritance chain. The three projects are pinned in [j3xnlte.xml](j3xnlte.xml). The patches in this repository adjust their product selection for the J3 in a dedicated Android checkout. The tablet repositories on GitHub remain unchanged.

| Area | Source |
|---|---|
| CPU, boot layout defaults, common telephony and audio packages | gtel3g SPRD and SCX35 |
| Power service, HIDL packages, codecs, seccomp, USB init and common overlays | gtel3g SCX35 |
| Mount table and main init script | Adapted locally from SCX30G and SCX35 for the J3 block devices and LTE modem |
| Panel, camera parameters, LTE, NFC, Marlin Wi-Fi and Bluetooth | J3 board settings and selected hardware files |
| Kernel and external modules | SharkLS with j3xnlte_defconfig, Mali Utgard and sprdwl |

There is no device/samsung/sharkls-common checkout. The [hardware inventory](hardware-files.sha256) lists the only files the importer takes from that repository. They include RIL source and binaries, GNSS, calibration, firmware, key layouts, headers, the power profile and device services. The importer verifies each hash before installing files into the ignored hardware directory. It excludes donor makefiles, board configuration, product configuration, policy, main init script and fstab. Use files only where authorized.

## Build in a dedicated Android root

Use a Linux host prepared for Android 8.1 builds with repo, Git, the Oreo toolchain and Python 3 for the helper scripts. Start from an empty directory to avoid conflicting module definitions and stale manifests from the earlier branch.

```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-15.1
tree=device/samsung/j3xnlte
git clone -b lineage-15.1-gtel3g https://github.com/lineage-j3xnlte/android_device_samsung_j3xnlte.git "$tree"
mkdir -p .repo/local_manifests
cp "$tree/j3xnlte.xml" .repo/local_manifests/
repo sync -j4
python3 "$tree/tools/import-hardware.py"
"$tree/tools/patches.sh" --check
"$tree/tools/patches.sh" --apply
python3 "$tree/tools/check.py"
source build/envsetup.sh
lunch lineage_j3xnlte-userdebug
mka bacon
```

The importer fetches a pinned Git revision into temporary storage. To reuse an existing donor clone outside the Android tree, pass `--from-git /path/to/clone`. Existing imports are verified in place. The patch helper modifies the local common, hardware and platform projects. It checks all patches before applying them and recognizes changes already present. The SPRD revision already excludes commit `18921edb5313bc8fa9220f90f96dd53d6889ecec`.

## What remains

- The j3xlte cm-14.1 binaries need validation on the FN. The optional stock files `firmware/libpn548ad_fw.so` and `bin/calibration_init` were missing. The build looks under `vendor/samsung/j3xnlte/proprietary/` for those relative paths.
- The SCX30G-derived fstab assumes ext4 data and cache. Check the real device partition map and filesystem types. Do not flash standalone kernel outputs.
- The new SELinux rules are preliminary. Check boot logs and denials, LTE calls and data, Wi-Fi, Bluetooth, audio routing, graphics, cameras, GNSS, sensors and NFC on hardware.
- For a kernel-only test, run `device/samsung/j3xnlte/tools/kernel.sh` from the source root. It needs bc, GNU Make, a host C compiler and ARM GCC 4.8.

See [validation details](VALIDATION.md) and [source revisions](SOURCES.md).
