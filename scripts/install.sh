#!/bin/sh
# Install the kext matching the running OS X (10.6.8 or 10.7.5). Run on the Mac, as an administrator:
#   sh scripts/install.sh [path/to/WiFiHpDV5Intel5XXXWithButton.kext]
# Every other kext in /System/Library/Extensions that matches PCI 8086:4237 is moved to a
# backup folder in your home directory. A restart is needed afterwards.
set -eu
PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH
N=WiFiHpDV5Intel5XXXWithButton
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
EXT=/System/Library/Extensions
DEST=$EXT/$N.kext
CACHES=/System/Library/Caches/com.apple.kext.caches/Startup

die() { echo "ERROR: $*" >&2; exit 1; }

VER=$(sw_vers -productVersion)
case $VER in
    10.6.8) FLAVOR=SnowLeopard-10.6.8; CACHEOPT='-local-root -system-mkext' ;;
    10.7.5) FLAVOR=Lion-10.7.5; CACHEOPT=-system-prelinked-kernel ;;
    *) die "unsupported OS X version $VER (only 10.6.8 and 10.7.5)" ;;
esac
test "$(uname -m)" = x86_64 || die 'a 64-bit (x86_64) kernel is required'

SRC=${1:-$ROOT/dist/$FLAVOR/$N.kext}
test -f "$SRC/Contents/Info.plist" || die "kext not found: $SRC"
test -f "$SRC/Contents/MacOS/$N" || die "executable missing in $SRC"
# Refuse a kext built for the other system.
case $FLAVOR in
    Lion-*) grep -q '<string>420.3</string>' "$SRC/Contents/Info.plist" || die 'this is not the Lion build' ;;
    *) if grep -q '<string>420.3</string>' "$SRC/Contents/Info.plist"; then die 'this is the Lion build'; fi ;;
esac

if test "$(id -u)" = 0; then SUDO=; else SUDO=sudo; fi
STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP=$HOME/wifi-kext-backup-$STAMP
STAGE=/tmp/$N-stage.$$

# Validate a root-owned copy first, so that nothing changes if the kext is not loadable.
$SUDO mkdir "$STAGE"
$SUDO ditto "$SRC" "$STAGE/$N.kext"
$SUDO chown -R root:wheel "$STAGE/$N.kext"
$SUDO find "$STAGE/$N.kext" -type d -exec chmod 755 {} +
$SUDO find "$STAGE/$N.kext" -type f -exec chmod 644 {} +
$SUDO chmod 755 "$STAGE/$N.kext/Contents/MacOS/$N"
$SUDO kextutil -n -t "$STAGE/$N.kext" || { $SUDO rm -rf "$STAGE"; die 'kextutil rejected the kext; nothing was changed'; }

mkdir "$BACKUP"
for f in "$CACHES/kernelcache" "$CACHES/Extensions.mkext" \
    /Library/Preferences/SystemConfiguration/preferences.plist \
    /Library/Preferences/SystemConfiguration/NetworkInterfaces.plist; do
    if test -f "$f"; then $SUDO cp -p "$f" "$BACKUP/"; fi
done

# Move away every kext that matches the card, including an earlier copy of this one.
LIST=$BACKUP/moved.txt
: > "$LIST"
find "$EXT" -name Info.plist -path '*.kext/Contents/Info.plist' | while IFS= read -r plist; do
    if plutil -convert xml1 -o - "$plist" 2>/dev/null | grep -qi '0x42378086'; then
        echo "${plist%/Contents/Info.plist}" >> "$LIST"
    fi
done
i=0
while IFS= read -r kext; do
    test -d "$kext" || continue
    i=$((i + 1))
    mkdir "$BACKUP/$i"
    echo "Moving $kext to $BACKUP/$i/"
    $SUDO mv "$kext" "$BACKUP/$i/"
done < "$LIST"

$SUDO mv "$STAGE/$N.kext" "$DEST"
$SUDO rmdir "$STAGE"

$SUDO touch "$EXT"
rc=0
$SUDO kextcache $CACHEOPT || rc=1
$SUDO kextcache -system-caches || rc=1
sync

if test -d /Extra/Extensions; then
    echo 'NOTE: /Extra/Extensions exists. Check that it does not inject another driver for this card.'
fi
echo 'NOTE: also check the kexts injected by your boot loader; this script does not touch them.'
echo "Installed $DEST"
echo "Backup: $BACKUP (moved kexts are listed in moved.txt)"
test $rc = 0 || die 'a cache update failed: check the messages above before restarting'
echo 'Restart the Mac to use the new driver.'
