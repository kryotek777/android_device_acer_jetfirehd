#!/bin/sh
# Appends the MTK AudioSystem stubs to frameworks/av/media/libmedia/AudioSystem.cpp (idempotent).
# Run from the AOSP root. Revert with: git -C frameworks/av checkout media/libmedia/AudioSystem.cpp
F=frameworks/av/media/libmedia/AudioSystem.cpp
INC=device/acer/jetfirehd/shim/audiosystem-mtk-stubs.inc
[ -f $F ] || { echo "not found: $F (run from the AOSP root)"; exit 1; }
if grep -q "BEGIN jetfirehd MTK AudioSystem stubs" $F; then echo "already applied"; exit 0; fi
cat $INC >> $F && echo "applied; now: (cd frameworks/av/media/libmedia && mm -B)"
