#!/usr/bin/env python3
"""Add a 'disabled' line to the given init services so they no longer start at boot (they can still be started by hand).
usage: disable-services.py rootdir/init.mt8163.rc ccci_fsd ccci2_fsd ...   (edits the file in place, prints what it changed)"""
import re, sys
path, names = sys.argv[1], set(sys.argv[2:])
lines = open(path).read().split('\n'); out = []; i = 0; changed = []
while i < len(lines):
    out.append(lines[i])
    m = re.match(r'^service (\S+) ', lines[i])
    if m and m.group(1) in names:
        j = i + 1; block = []
        while j < len(lines) and lines[j].startswith((' ', '\t')):
            block.append(lines[j]); j += 1
        if not any(b.strip() == 'disabled' for b in block):
            out.append('    disabled'); changed.append(m.group(1))
    i += 1
open(path, 'w').write('\n'.join(out))
print('disabled:', ', '.join(changed) or 'nothing (already disabled or not found)')
