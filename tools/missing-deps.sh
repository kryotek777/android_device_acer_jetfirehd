#!/bin/sh
# Run from the AOSP root after a build. Lists every ELF in the built /system whose NEEDED libraries are not present
# in the matching lib dir (32-bit -> lib, 64-bit -> lib64). Finds blobs that silently fail to load.
OUT=${1:-out/target/product/jetfirehd/system}
for f in $(find $OUT/lib $OUT/lib64 $OUT/bin $OUT/vendor -type f 2>/dev/null); do
  case $(readelf -h $f 2>/dev/null | sed -n 's/^ *Class: *//p') in
    ELF64) L=$OUT/lib64 ;; ELF32) L=$OUT/lib ;; *) continue ;;
  esac
  for n in $(readelf -d $f 2>/dev/null | sed -n 's/.*Shared library: \[\(.*\)\]/\1/p'); do
    [ -e $L/$n ] || [ -e $L/hw/$n ] || [ -e $OUT/vendor/$(basename $L)/$n ] || echo "${f#$OUT/}  needs  $n"
  done
done | sort
