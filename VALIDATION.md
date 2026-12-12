# Port validation

The checks used a partial Android checkout. The frameworks/base patch was checked against the affected AudioSystem.java source. No full Android build or device test was possible.

## gtel3g branch checks

The test root had no device/samsung/sharkls-common directory. The hardware importer fetched the pinned commit directly. The Oreo product importer resolved all three gtel3g parent products and board makefiles. A separate GNU Make harness checked local module declarations and the existence of their sources. It does not compile C++ or run Soong.

The Android repo tool merged j3xnlte.xml with the LineageOS 15.1 manifest. The test synced the ten dependencies with a depth of one. The three common projects passed without local patches. The SPRD tree after the revert matched Git tree `4a2feac342e1d594d44910fe9472d9957ca4de28`. A second pass recognized all 15 patches. Three inherited patches generated whitespace warnings. The device .te file compiled together with public, private and vendor policy from LineageOS system/sepolicy e1729c3760a75945d7c6706633529326964f1aff using m4 and checkpolicy 3.8.1 in MLS mode with policy version 30. Android split policy generation, file contexts and runtime access checks remain untested.

~~~
Verified 83 J3 hardware files
Missing FN extra: bin/calibration_init
Missing FN extra: firmware/libpn548ad_fw.so
Present gtel-frameworks_native.patch
Present gtel-hardware_interfaces.patch
Present gtel-hardware_libhardware.patch
Present gtel-system_core.patch
Present bootable_recovery.diff
Present external_tinyalsa.diff
Present frameworks_av.diff
Present frameworks_base.diff
Present frameworks_native.diff
Present hardware_ril.diff
Present hardware_samsung.diff
Present system_bt.diff
Present system_core.diff
Present system_media.diff
Present vendor_sprd.diff
Checked 10 dependencies, init files, XML, recovery mapping and blob inventory
Imported product and checked 191 copy sources for lineage_j3xnlte
Resolved 13 local module declarations and their input files
~~~

## Revisions used in testing

- los 5b74c7aac0aac13fcc11908d767aa4c1455947d5
- build/make 6f55816a6c1e1bc79a27c616601d6dcac69376dc
- vendor/lineage 921feb7d99058da0ef17a5c2361fa91a6b87b488
- bootable/recovery e943962053b46d2621b1a471dc6a9cbfe8acae60
- external/tinyalsa cd8f1bb6db7aa8b58fd25470c9a66a4c351da5e5
- frameworks/av a7fa27a170d299fd177a30d2fe970295d68ed706
- frameworks/native c6d109f4e3cdb41d6a6601b825c420e2731af59a
- hardware/interfaces 5f14a29297db529a6f82527d8444af8ff0f65476
- hardware/libhardware 9ca5339a0caafa214333bde3c4feec0f6e02e78a
- hardware/ril e73eafff8695ab28201acbc03a362d5b177047aa
- hardware/samsung 66790eac14548304f400261bdd4fa9659b141a9c
- system/bt e0cf87b0d66c6aa60e13c88e375e055a8d604b8d
- system/core 5ccd82cbd981f1e871a7badae7125e6262c7d536
- system/media cab97b8deff12dbd7d04c48d1aab529f6efb10c0
- gcc 26e93f6af47f7bd3a9beb5c102a5f45e19bfa38a

## Earlier standalone kernel test

The kernel and module inputs are unchanged from the first branch. The results below are from that build. They do not test the new ramdisk.

The 32-bit ARM build used GCC 4.8 and j3xnlte_defconfig. The legacy kernel emits compiler warnings, and DTC reports address and size cell warnings on /sdios. Verify all images on hardware before relying on them.

~~~
3.10.100-g048746da
CONFIG_MACH_J3XNLTE=y
CONFIG_CMDLINE="androidboot.hardware=sc8830"
CONFIG_ANDROID_BINDER_DEVICES="binder,hwbinder,vndbinder"
CONFIG_SECURITY_SELINUX=y
kernel-test/zImage:                       Linux kernel ARM boot executable zImage (kernel <v3.17) (little-endian)
kernel-test/root/lib/modules/autotst.ko:  ELF 32-bit LSB relocatable, ARM, EABI5 version 1 (SYSV), BuildID[sha1]=44cd3d70bfb752aaf2a647ea51f36c28aa98866c, not stripped
kernel-test/root/lib/modules/mali.ko:     ELF 32-bit LSB relocatable, ARM, EABI5 version 1 (SYSV), BuildID[sha1]=90f388ff16465b54a85943c9b96bf22232cce75b, not stripped
kernel-test/root/lib/modules/mmc_test.ko: ELF 32-bit LSB relocatable, ARM, EABI5 version 1 (SYSV), BuildID[sha1]=e29258302abc4dc2a7847856a158505aa5b53508, not stripped
kernel-test/root/lib/modules/sprdwl.ko:   ELF 32-bit LSB relocatable, ARM, EABI5 version 1 (SYSV), BuildID[sha1]=c9b6c8dba595baa168d89e9ceb858f689cedda74, not stripped
Found file: sprd-scx35l_sharkls_j3xnlte_rev05.dtb ... chipset: 9830, platform: 5, rev: 131072
Found file: sprd-scx35l_sharkls_j3xnlte_rev01.dtb ... chipset: 9830, platform: 1, rev: 131072
Found file: sprd-scx35l_sharkls_j3xnlte_rev04.dtb ... chipset: 9830, platform: 4, rev: 131072
Found file: sprd-scx35l_sharkls_j3xnlte_rev03.dtb ... chipset: 9830, platform: 3, rev: 131072
Found file: sprd-scx35l_sharkls_j3xnlte_rev00.dtb ... chipset: 9830, platform: 0, rev: 131072
Found file: sprd-scx35l_sharkls_j3xnlte_rev02.dtb ... chipset: 9830, platform: 2, rev: 131072
=> Found 6 unique DTB(s)
Generating master DTB... completed
5277800 kernel-test/zImage
 505856 kernel-test/dt.img
5783656 total
~~~
