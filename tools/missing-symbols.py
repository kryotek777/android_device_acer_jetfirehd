#!/usr/bin/env python3
"""Find the symbols a vendor ELF needs that the libraries it actually loads do not provide.
Walks the ELF's NEEDED libraries (transitively) inside the built system and reports undefined, non-weak symbols
that none of them defines. This is what makes dlopen(RTLD_NOW) fail with 'cannot locate symbol'.
usage: missing-symbols.py <system_dir> <elf> [<elf> ...]   e.g.  out/target/product/jetfirehd/system lib/hw/audio.primary.mt8163.so
Note: 32-bit libs are in lib/, 64-bit in lib64/. mediaserver is 32-bit on this device, so check the lib/ HALs.
Python 3.4 compatible."""
import os, subprocess, sys

ENV = dict(os.environ, LC_ALL='C')

def run(cmd):
    return subprocess.check_output(cmd, stderr=subprocess.DEVNULL, env=ENV).decode('utf-8', 'replace')

def elf_class(path):
    with open(path, 'rb') as f:
        h = f.read(5)
    if h[:4] != b'\x7fELF':
        return 0
    return 64 if h[4:5] == b'\x02' else 32

def needed(path):
    out = []
    for line in run(['readelf', '-d', path]).splitlines():
        if '(NEEDED)' in line and '[' in line:
            out.append(line.split('[', 1)[1].split(']', 1)[0])
    return out

def defined(path):
    s = set()
    for line in run(['nm', '-D', '--defined-only', path]).splitlines():
        p = line.split()
        if len(p) >= 2:
            s.add(p[-1].split('@')[0])
    return s

def undefined(path):
    out = set()
    for line in run(['nm', '-D', '--undefined-only', path]).splitlines():
        p = line.split()
        if len(p) == 2 and p[0] not in ('w', 'v'):
            out.add(p[1].split('@')[0])
    return out

def find(base, cls, name):
    d = 'lib64' if cls == 64 else 'lib'
    for sub in ('', 'hw', 'egl', 'drm', 'soundfx', 'mediadrm'):
        p = os.path.join(base, d, sub, name)
        if os.path.exists(p):
            return p
        p = os.path.join(base, 'vendor', d, sub, name)
        if os.path.exists(p):
            return p
    return None

def main():
    base = sys.argv[1]
    for rel in sys.argv[2:]:
        p = rel if os.path.exists(rel) else os.path.join(base, rel)
        cls = elf_class(p)
        seen, queue, syms, absent = set(), needed(p), set(), []
        while queue:
            n = queue.pop()
            if n in seen:
                continue
            seen.add(n)
            lp = find(base, cls, n)
            if lp is None:
                absent.append(n)
                continue
            syms |= defined(lp)
            queue.extend(needed(lp))
        missing = sorted(undefined(p) - syms)
        print('%s (%d-bit): %d missing symbol(s), %d library(ies) not found' % (rel, cls, len(missing), len(absent)))
        for n in sorted(absent):
            print('    NOT FOUND lib:', n)
        for s in missing[:80]:
            print('   ', s)

main()
