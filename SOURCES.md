# Sources

The device configuration starts from the gtel3g product and the three upstream common trees. The first J3 port provided the camera, NFC, kernel packaging and radio settings. The hardware importer reads an explicit list of files from the pinned SharkLS common revision. The device manifest pins build dependencies.

The SCX35 power service, USB script, media codecs and overlays are used directly. The SCX30G fstab and SCX35 init script were adapted for the phone. The lineage-j3xnlte forks carry the J3 changes in each common.mk on lineage-15.1-gtel3g. The manifest lists the resulting revisions. The links below identify the original sources. The remaining platform patches are adapted from gtel3g and the earlier J3 hardware support work.

- https://github.com/gtel3g/android_device_samsung_gtel3g/tree/e2585c3fb2b78e55b07a1dfa2f7f094496ee3afc
- https://github.com/gtel3g/android_device_samsung_scx30g-common/tree/f2059efba5e04813a8d25d5cc09f644973963ec9
- https://github.com/gtel3g/android_device_samsung_scx35-common/tree/0aaf867562cd158cbc53300271dd297ae12724b3
- https://github.com/gtel3g/android_device_samsung_sprd-common/tree/fa52c58a146fdc74a8262d94686687ddb616939f
- https://github.com/djeman/android_device_samsung_j3xnlte/tree/b6a17068968c28e0dd249dcf9b11c5997d301cda
- https://github.com/djeman/android_device_samsung_sharkls-common/tree/43ac7d5b40d9c6f639846a02f4cebd452ab82972
- https://github.com/iamsj7/android_vendor_samsung_j3xlte/tree/469f48cbf10f6a6f1c698d5525ae05bcc32efa09
- https://github.com/djeman/android_vendor_samsung_common/tree/2ddd0f1db884790dfde75b5a0c03d0cbefaa0ea8
- https://github.com/djeman/android_kernel_samsung_sharkls/tree/048746da5c0c1a053e7bbcce2ef3303549303b28
- https://github.com/notnoelchannel2/android_vendor_sprd-2/tree/18921edb5313bc8fa9220f90f96dd53d6889ecec

Tablet vendor repositories reviewed for comparison only

- https://github.com/gtel3g/android_vendor_samsung_gtel3g/tree/7e3f9770713d5f6a79d1734ca60b389c5c352da4
- https://github.com/gtel3g/android_vendor_samsung_scx30g-common/tree/676d786f964400526be4f6c71b8ab24fa6aff5aa

Tablet kernel DTS list reviewed for comparison

- https://github.com/gtel3g/android_kernel_samsung_gtel3g/blob/628155b90d5b158a8bc75d84f47b8ec07d023d4b/arch/arm/boot/dts/Makefile

The vendor_sprd.diff patch reverts the commit linked above. The resulting Git tree matches the parent commit `0fb371c47c9ce9634c5f3db2e3822b849e7a3c82`. Retain the original copyright notices and licenses when redistributing. Obtain proprietary files only where authorized.
