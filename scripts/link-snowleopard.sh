#!/bin/sh
# Link the Snow Leopard 10.6.8 kext. Run on OS X after scripts/build-snowleopard.sh.
# Tested toolchain: Xcode 4.2 with the 10.6 SDK.
# Xcode 4.6.3 on Lion (untested for this link): set OSX_SDK, MAC_CC and MAC_LD if the defaults do not fit.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
DEV=/Developer
if test ! -x "$DEV/usr/bin/clang"; then
    DEV=$(xcode-select -print-path)
fi
if test -z "${OSX_SDK:-}"; then
    for sdk in "$DEV/SDKs/MacOSX10.6.sdk" \
        "$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX10.6.sdk" \
        "$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX10.7.sdk"; do
        if test -f "$sdk/usr/lib/libkmod.a"; then OSX_SDK=$sdk; break; fi
    done
fi
if test -z "${OSX_SDK:-}" || test ! -f "$OSX_SDK/usr/lib/libkmod.a"; then
    echo 'No usable SDK found: set OSX_SDK to a Mac OS X SDK that contains usr/lib/libkmod.a.' >&2
    exit 1
fi
case $OSX_SDK in
    *10.6*) ;;
    *) echo "WARNING: linking with $OSX_SDK instead of the 10.6 SDK; this combination is untested." >&2 ;;
esac
if test -x "$DEV/usr/bin/clang"; then
    : "${MAC_CC:=$DEV/usr/bin/clang}"
else
    : "${MAC_CC:=$(xcrun -find clang)}"
fi
if test -x "$DEV/usr/bin/ld"; then
    : "${MAC_LD:=$DEV/usr/bin/ld}"
else
    : "${MAC_LD:=$(xcrun -find ld)}"
fi
test -f build/info.c || { echo 'Copy the Linux build/ directory first.' >&2; exit 1; }
N=WiFiHpDV5Intel5XXXWithButton
B=dist/SnowLeopard-10.6.8/$N.kext
test ! -e "$B" || { echo "Output already exists: move $B aside before rebuilding." >&2; exit 1; }
mkdir -p "$B/Contents/MacOS"
"$MAC_CC" -arch x86_64 -mkernel -nostdinc -isysroot "$OSX_SDK" \
    -I"$OSX_SDK/System/Library/Frameworks/Kernel.framework/Headers" \
    -DKERNEL -DKERNEL_PRIVATE -mmacosx-version-min=10.6 \
    -c build/info.c -o build/kmod-info.o
# Keep the link order of the tested release: controller, interface, ioctl, then the rest.
LC_ALL=C
export LC_ALL
set -- "build/obj/$N.o" "build/obj/${N}Interface.o" build/obj/AirportSTAIOCTL.o
for o in build/obj/*.o; do
    case $o in
        build/obj/$N.o|build/obj/${N}Interface.o|build/obj/AirportSTAIOCTL.o) ;;
        *) set -- "$@" "$o" ;;
    esac
done
"$MAC_LD" -kext -arch x86_64 -macosx_version_min 10.6 \
    -o "$B/Contents/MacOS/$N" build/kmod-info.o "$@" \
    "$OSX_SDK/usr/lib/libkmod.a"
cp build/Info-SnowLeopard.plist "$B/Contents/Info.plist"
chmod -R 755 "$B"
chmod 644 "$B/Contents/Info.plist"
echo "Built $B. This script does not install or load it."
