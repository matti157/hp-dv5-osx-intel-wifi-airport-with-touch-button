#!/bin/sh
# Build the release zip from dist/, which must hold both builds. Needs python3.
#   sh scripts/package.sh [output-directory]     (default: build/release)
# It packages only; it builds and installs nothing.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OUT=${1:-$ROOT/build/release}
mkdir -p "$OUT"
python3 -I - "$ROOT" "$OUT" <<'EOF'
import hashlib, os, posixpath, re, sys, zipfile

root, out = sys.argv[1], sys.argv[2]
name = 'WiFiHpDV5Intel5XXXWithButton'
version = '2.0.1'  # release number; the kexts keep their own version
top = name + '-' + version
repo = 'https://github.com/matti157/hp-dv5-osx-intel-wifi-airport-with-touch-button'

files = []

def add(path):
    full = os.path.join(root, path)
    if os.path.isdir(full):
        for entry in sorted(os.listdir(full)):
            if entry == '.DS_Store' or entry.startswith('._'):
                continue
            add(path + '/' + entry)
    elif os.path.isfile(full):
        files.append(path)
    else:
        sys.exit('ERROR: missing ' + path)

for system in ('Lion-10.7.5', 'SnowLeopard-10.6.8'):
    kext = 'dist/%s/%s.kext' % (system, name)
    for needed in ('/Contents/Info.plist', '/Contents/MacOS/' + name):
        if not os.path.isfile(os.path.join(root, kext + needed)):
            sys.exit('ERROR: missing ' + kext + needed)
    add(kext)
for path in ('scripts/install.sh', 'README.md', 'docs/INSTALL.md', 'CHANGELOG.md',
             'LICENSE', 'licenses', 'docs/THIRD_PARTY.md', 'MODIFICATIONS.md', 'docs/images'):
    add(path)

def inside(target):
    return target in files or any(f.startswith(target + '/') for f in files)

def relink(path, text):
    """Point relative links to files that are not in the zip at GitHub."""
    def fix(match):
        link = match.group(1)
        if re.match(r'[a-z]+:|#', link):
            return match.group(0)
        target, mark, anchor = link.partition('#')
        target = posixpath.normpath(posixpath.join(posixpath.dirname(path), target))
        if inside(target):
            return match.group(0)
        if not os.path.exists(os.path.join(root, target)):
            sys.exit('ERROR: broken link %s in %s' % (link, path))
        return '](%s/blob/v%s/%s%s%s)' % (repo, version, target, mark, anchor)
    return re.sub(r'\]\(([^)\s]+)\)', fix, text)

archive = os.path.join(out, top + '.zip')
with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED) as z:
    dirs = set()
    for path in files:
        parts = (top + '/' + path).split('/')
        for i in range(1, len(parts)):
            d = '/'.join(parts[:i]) + '/'
            if d not in dirs:
                dirs.add(d)
                info = zipfile.ZipInfo(d, (2026, 12, 26, 0, 0, 0))
                info.create_system = 3
                info.external_attr = (0o40755 << 16) | 0x10
                z.writestr(info, b'')
        with open(os.path.join(root, path), 'rb') as f:
            data = f.read()
        if path.endswith('.md'):
            data = relink(path, data.decode('utf-8')).encode('utf-8')
        info = zipfile.ZipInfo(top + '/' + path, (2026, 12, 26, 0, 0, 0))
        info.create_system = 3
        mode = 0o755 if '/Contents/MacOS/' in path or path.endswith('.sh') else 0o644
        info.external_attr = (0o100000 | mode) << 16
        info.compress_type = zipfile.ZIP_DEFLATED
        z.writestr(info, data)

with open(archive, 'rb') as f:
    digest = hashlib.sha256(f.read()).hexdigest()
with open(os.path.join(out, 'SHA256SUMS'), 'w') as f:
    f.write('%s  %s.zip\n' % (digest, top))
print('%s  %s' % (digest, archive))
EOF
