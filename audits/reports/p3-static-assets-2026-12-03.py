"""Read package files as data. Never load a shared library or launch an asset."""
from collections import Counter
from hashlib import file_digest
import os
from pathlib import Path
import re
import struct
import sys
from xml.etree import ElementTree as ET

root = Path(sys.argv[1])
kinds = Counter()
flags = Counter()
samples = {}

def note(label, path):
    flags[label] += 1
    if len(samples.setdefault(label, [])) < 8:
        samples[label].append(str(path.relative_to(root)))

for path in sorted(root.rglob('*')):
    if path.is_symlink():
        kinds['symlink'] += 1
        try:
            target = path.resolve(strict=True)
            if not target.is_relative_to(root):
                note('symlink outside output', path)
        except (OSError, RuntimeError):
            note('unresolved symlink', path)
        continue
    if not path.is_file():
        continue
    with path.open('rb') as stream:
        head = stream.read(16)
        stream.seek(0)
        kinds[path.suffix.lower() or '(no suffix)'] += 1
        mode = path.stat().st_mode
        if mode & 0o111 or head.startswith((b'\x7fELF', b'#!')):
            note('executable or native module', path)
        if head[:4] in (b'\x00\x01\x00\x00', b'OTTO', b'ttcf') and path.suffix.lower() in ('.otf','.ttf'):
            print('font sha256', path.relative_to(root), file_digest(stream, 'sha256').hexdigest())
            try:
                from fontTools import version
                from fontTools.ttLib import TTFont
                with TTFont(path, checkChecksums=2, lazy=False) as font:
                    font.ensureDecompiled()
                    print('FontTools', version, 'tables', len(font.keys())-1, 'glyphs', len(font.getGlyphOrder()))
            except Exception as exc:
                note('font parser error', path)
                print(type(exc).__name__, str(exc)[:200])
        elif head[:4] == b'Xcur':
            kinds['Xcursor-formatted'] += 1
            data = stream.read()
            try:
                header, _version, count = struct.unpack_from('<III', data, 4)
                assert header >= 16 and header + count * 12 <= len(data)
                for idx in range(count):
                    kind, subtype, offset = struct.unpack_from('<III', data, header + idx * 12)
                    hlen, chunk_kind, chunk_subtype, _chunk_version = struct.unpack_from('<IIII', data, offset)
                    assert offset >= header + count * 12 and hlen >= 16 and offset + hlen <= len(data)
                    assert kind == chunk_kind and subtype == chunk_subtype
                    if kind == 0xfffd0002:
                        width, height, xhot, yhot, _delay = struct.unpack_from('<IIIII', data, offset + 16)
                        assert hlen >= 36 and 0 < width <= 32767 and 0 < height <= 32767
                        assert xhot <= width and yhot <= height and offset + hlen + 4 * width * height <= len(data)
            except (AssertionError, struct.error):
                note('invalid Xcursor bounds', path)
        elif path.suffix.lower() == '.svg':
            data = stream.read()
            if re.search(br'<!ENTITY\b|<!DOCTYPE\b', data, re.I):
                note('SVG document type or entity', path)
                continue
            try:
                doc = ET.fromstring(data)
            except ET.ParseError:
                note('SVG XML parse error', path)
                continue
            for node in doc.iter():
                if node.tag.split('}')[-1].lower() in ('script','foreignobject'):
                    note('SVG active element', path)
                for attribute, value in node.attrib.items():
                    name = attribute.split('}')[-1].lower()
                    if name.startswith('on') or 'javascript:' in value.lower():
                        note('SVG active attribute', path)
                    if name in ('href','src') and node.tag.split('}')[-1] not in ('license','License','Work','Agent') and not value.startswith(('#','data:image/png;','data:image/jpeg;')):
                        note('SVG nonfragment reference', path)
                    if re.search(r'url\(\s*["\x27]?(?:https?://|file:|//)', value, re.I):
                        note('SVG remote CSS reference', path)
        elif path.suffix.lower() in ('.css','.scss','.theme','.desktop'):
            data = stream.read()
            if re.search(br'(?im)^\s*Exec\s*=|javascript:|(?:url\(|@import\s+)\s*["\x27]?(?:https?://|file:|//)', data):
                note('CSS or desktop external load/exec candidate', path)
print('types', dict(kinds))
print('flags', dict(flags))
print('samples', samples)
