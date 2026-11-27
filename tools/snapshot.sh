#!/bin/sh
# Run from the AOSP root right after a build that BOOTS. Freezes everything needed to reproduce it.
# usage: device/acer/jetfirehd/tools/snapshot.sh <label>
L=${1:-known-good}; D=snapshots/$L-$(date +%Y%m%d-%H%M); OUT=out/target/product/jetfirehd
mkdir -p $D
tar czf $D/device-tree.tgz device/acer/jetfirehd device/acer/jetfirehd-kernel vendor/acer/jetfirehd/*.mk vendor/acer/jetfirehd/proprietary-files.txt
cp $OUT/boot.img $OUT/system.img $OUT/recovery.img $OUT/system/build.prop $D/ 2>/dev/null
( sha256sum device/acer/jetfirehd-kernel/kernel $OUT/boot.img $OUT/system.img $OUT/recovery.img; ls -l device/acer/jetfirehd-kernel ) > $D/SHA256SUMS
( cd vendor/acer/jetfirehd/proprietary && find . -type f | sort | xargs sha256sum | sha256sum ) > $D/blobs.sha256
echo "lunch: $TARGET_PRODUCT-$TARGET_BUILD_VARIANT" > $D/NOTES; (repo manifest -r > $D/manifest.xml) 2>/dev/null
echo "snapshot in $D"
