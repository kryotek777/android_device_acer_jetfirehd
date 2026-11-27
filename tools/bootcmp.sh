#!/bin/sh
# Compare two boot images: kernel hash, cmdline, ramdisk file list, default.prop. Needs unpackbootimg.
# usage: bootcmp.sh good-boot.img bad-boot.img
for i in "$1" "$2"; do d=/tmp/bootcmp.$(basename "$i"); rm -rf $d; mkdir -p $d/rd; unpackbootimg -i "$i" -o $d/x >/dev/null
  k=$(ls $d/x*kernel $d/x*zImage 2>/dev/null | head -1); echo "== $i"; sha256sum $k | cut -c1-16; ls -l $k | awk '{print "kernel bytes:",$5}'
  cat $d/x*cmdline; echo; (cd $d/rd && gzip -dc ../x*ramdisk.gz | cpio -id 2>/dev/null; find . -type f | sort > ../files.txt; cp default.prop ../default.prop 2>/dev/null); done
echo "== ramdisk file list diff"; diff /tmp/bootcmp.$(basename "$1")/files.txt /tmp/bootcmp.$(basename "$2")/files.txt && echo same
echo "== default.prop diff"; diff /tmp/bootcmp.$(basename "$1")/default.prop /tmp/bootcmp.$(basename "$2")/default.prop && echo same
