#!/bin/sh
# Run from the copied repository on OS X with Xcode 4.2 and the 10.6 SDK.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
: "${OSX_SDK:=/Developer/SDKs/MacOSX10.6.sdk}"
: "${MAC_CC:=/Developer/usr/bin/clang}"
: "${MAC_LD:=/Developer/usr/bin/ld}"
test -f "$OSX_SDK/usr/lib/libkmod.a" || { echo 'Missing Xcode 4.2 / Mac OS X 10.6 SDK.' >&2; exit 1; }
test -f build/info.c || { echo 'Copy the Linux build/ directory first.' >&2; exit 1; }
B=dist/AirportItlwm.kext
test ! -e "$B" || { echo 'Output already exists: move dist/ aside before rebuilding.' >&2; exit 1; }
mkdir -p "$B/Contents/MacOS"
"$MAC_CC" -arch x86_64 -mkernel -nostdinc -isysroot "$OSX_SDK" \
    -I"$OSX_SDK/System/Library/Frameworks/Kernel.framework/Headers" \
    -DKERNEL -DKERNEL_PRIVATE -mmacosx-version-min=10.6 \
    -c build/info.c -o build/airport-info.o
"$MAC_LD" -kext -arch x86_64 -macosx_version_min 10.6 \
    -o "$B/Contents/MacOS/AirportItlwm" build/airport-info.o build/obj/*.o \
    "$OSX_SDK/usr/lib/libkmod.a"
cp build/Info.plist "$B/Contents/Info.plist"
chmod -R 755 "$B"
chmod 644 "$B/Contents/Info.plist"
echo "Built $B. This script does not install or load it."
