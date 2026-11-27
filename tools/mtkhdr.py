#!/usr/bin/env python3
"""Prepend the 512-byte MediaTek image header (magic 0x58881688) to a kernel or ramdisk.
   mtkhdr.py KERNEL in out   |   mtkhdr.py ROOTFS in out
UNVERIFIED layout (from memory of MTK mkimage): u32 magic, u32 size, char name[32], rest 0xFF.
Compare against `xxd -l 64` of the kernel/ramdisk inside your stock boot.img before trusting it."""
import struct, sys
name, i, o = sys.argv[1:4]
data = open(i, "rb").read()
hdr = struct.pack("<II32s", 0x58881688, len(data), name.encode()).ljust(512, b"\xff")
open(o, "wb").write(hdr + data)
