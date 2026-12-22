#!/bin/sh
# Build x86_64 Mach-O objects for Snow Leopard 10.6.8 on Linux.
# Linking is a separate step on OS X: scripts/link-snowleopard.sh.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
: "${CLANG:=clang}"
: "${KERNEL_SDK:=$ROOT/dependencies/MacKernelSDK}"
test -f "$KERNEL_SDK/Headers/IOKit/IOService.h" || { echo 'Set KERNEL_SDK to a MacKernelSDK checkout.' >&2; exit 1; }
command -v "$CLANG" >/dev/null || { echo 'Set CLANG to the full path of LLVM clang.' >&2; exit 1; }
mkdir -p build/gen build/obj
rm -f build/obj/*.o
(cd src/itlwm/firmware && sha256sum -c SHA256SUMS)
# Exclude SHA256SUMS from the binary firmware table; the upstream generator reads every file.
python3 - <<'PY'
from pathlib import Path
import shutil
import subprocess
p = Path('build/firmware')
p.mkdir(exist_ok=True)
for name in ('iwn-5000', 'iwn-5150'):
    shutil.copyfile(Path('src/itlwm/firmware') / name, p / name)
subprocess.run(['python3', 'scripts/zlib_compress_fw.py', 'build/gen/FwBinary.cpp', str(p)], check=True)
PY
while IFS= read -r source; do
    object="build/obj/$(basename "$source" | sed 's/\.[^.]*$/.o/')"
    "$CLANG" -target x86_64-apple-macos10.6 -x c++ -std=gnu++14 -O1 -g0 \
        -mkernel -fapple-kext -nostdinc -nostdlib -fno-builtin -fno-common \
        -fno-exceptions -fno-rtti -fno-asynchronous-unwind-tables -fno-unwind-tables \
        -fno-stack-protector -fno-strict-return -fno-use-cxa-atexit \
        -mllvm -disable-atexit-based-global-dtor-lowering \
        -Wno-stdlibcxx-not-found -Wno-deprecated-register -Wno-everything \
        -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT \
        -DIEEE80211_STA_ONLY -DAIRPORT '-DITLWM_VERSION="2.3.0-sl"' '-DGIT_COMMIT=""' \
        -I compat -I compat/apple80211-sl -I compat/apple80211 \
        -isystem src/itl80211/openbsd -isystem src/itl80211 -isystem src/include \
        -I src/itlwm -I build/gen -I src/WiFiHpDV5Intel5XXXWithButton \
        -iquote src/itl80211/linux -iquote src/itlwm/hal_iwm \
        -iquote src/itlwm/hal_iwn -iquote src/itlwm/hal_iwx \
        -isystem "$KERNEL_SDK/Headers" -c "$source" -o "$object"
done < scripts/sources.txt
cp bundle/info.c bundle/Info-SnowLeopard.plist build/
printf 'Compiled %s source files. Copy the repository, including build/, to OS X and run scripts/link-snowleopard.sh.\n' "$(wc -l < scripts/sources.txt)"
