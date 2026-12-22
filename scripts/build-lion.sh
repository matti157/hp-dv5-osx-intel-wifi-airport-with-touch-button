#!/bin/sh
# Build the OS X Lion 10.7.5 kext (IO80211Family 420.3, x86_64) entirely on a Mac
# with Xcode 4.6.3 and the 10.7 SDK. It only builds: nothing is installed or loaded.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
N=WiFiHpDV5Intel5XXXWithButton
OUT=build/lion
B=dist/Lion-10.7.5/$N.kext
test ! -e "$B" || { echo "Output already exists: move $B aside before rebuilding." >&2; exit 1; }
SDK=$(xcodebuild -version -sdk macosx10.7 Path)
CC=$(xcrun -sdk macosx10.7 -find clang)
CXX=$(xcrun -sdk macosx10.7 -find clang++)
KF=$SDK/System/Library/Frameworks/Kernel.framework
mkdir -p "$OUT/obj" "$OUT/gen" "$OUT/firmware"
(cd src/itlwm/firmware && shasum -a 256 -c SHA256SUMS)
cp src/itlwm/firmware/iwn-5000 src/itlwm/firmware/iwn-5150 "$OUT/firmware/"
python scripts/zlib_compress_fw.py "$OUT/gen/FwBinary.cpp" "$OUT/firmware"

set --
while IFS= read -r f; do
    case $f in build/gen/*) f=$OUT/gen/${f#build/gen/} ;; esac
    # 10.6-only KPI substitutes: Lion exports these, redefining them makes kxld fail.
    test "$f" = compat/sl106compat.cpp && continue
    b=${f##*/}
    o=$OUT/obj/${b%.*}.o
    "$CXX" -arch x86_64 -mmacosx-version-min=10.7 -isysroot "$SDK" \
        -x c++ -std=gnu++11 -O1 -g0 -mkernel -fapple-kext -nostdinc -fno-builtin -fno-common \
        -fno-exceptions -fno-rtti -fno-asynchronous-unwind-tables -fno-unwind-tables \
        -fno-stack-protector -w \
        -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT \
        -DIEEE80211_STA_ONLY -DAIRPORT -DDV5_LION \
        '-DITLWM_VERSION="2.3.0-lion"' '-DGIT_COMMIT=""' \
        -include compat/lion_prefix.h -I compat -I compat/apple80211-lion -I compat/apple80211 \
        -isystem src/itl80211/openbsd -isystem src/itl80211 -isystem src/include \
        -I src/itlwm -I "$OUT/gen" -I src/WiFiHpDV5Intel5XXXWithButton \
        -iquote src/itl80211/linux -iquote src/itlwm/hal_iwm \
        -iquote src/itlwm/hal_iwn -iquote src/itlwm/hal_iwx \
        -isystem "$KF/Headers" -c "$f" -o "$o"
    set -- "$@" "$o"
done < scripts/sources.txt
"$CC" -arch x86_64 -mmacosx-version-min=10.7 -isysroot "$SDK" -mkernel -nostdinc -I "$KF/Headers" \
    -DKERNEL -DKERNEL_PRIVATE -Os -c bundle/info.c -o "$OUT/obj/kmod-info.o"
mkdir -p "$B/Contents/MacOS"
"$CXX" -arch x86_64 -mmacosx-version-min=10.7 -isysroot "$SDK" -nostdlib \
    -Xlinker -kext -Xlinker -no_uuid "$@" "$OUT/obj/kmod-info.o" \
    -lkmodc++ -lkmod -lcc_kext -o "$B/Contents/MacOS/$N"
cp bundle/Info-Lion.plist "$B/Contents/Info.plist"
chmod -R 755 "$B"
chmod 644 "$B/Contents/Info.plist"
shasum -a 256 "$B/Contents/MacOS/$N" "$B/Contents/Info.plist"
echo "Built $B. This script does not install or load it."
