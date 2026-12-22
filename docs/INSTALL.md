# Installation and recovery — 10.6.8 and 10.7.5

## Before changing anything

You need an already working OS X 10.6.8 or 10.7.5 installation booting an **x86_64 kernel**, the tested Intel 5100 PCI ID `8086:4237`, administrator access, a working wired connection and a recovery boot method you have actually tested. This guide does not install OS X or a bootloader. This kernel extension is not validated on other HP GPIO layouts. Back up your system.

```bash
sw_vers
uname -m
networksetup -listallhardwareports
kextstat | grep -i -e itlwm -e WiFiHpDV5Intel5XXXWithButton
```

Stop if the OS version or kernel architecture does not match, the card is not the tested ID, or you have no recovery access. Never put passwords into a script, an issue or a plist. A sudo password belongs only in the local system's password prompt.

Inspect the kexts injected by your bootloader (and `/Extra/Extensions`): the installer only handles `/System/Library/Extensions`, and two drivers must not match the same card.

## Install with the script

[Build](BUILD.md) the kext for your system, then from the repository folder:

```bash
sh scripts/install.sh
```

It can also take the path of a kext: `sh scripts/install.sh /path/to/WiFiHpDV5Intel5XXXWithButton.kext`. The script does not ask for confirmation (sudo asks for your password). It:

1. reads the OS version and picks the matching build;
2. checks a root-owned temporary copy with `kextutil -n -t`, and stops without changes if it fails;
3. creates `~/wifi-kext-backup-DATE/` with the current kernel cache and network preferences;
4. moves **every** kext in `/System/Library/Extensions` that matches `0x42378086` into that folder (listed in `moved.txt`);
5. installs the new kext as `root:wheel` and rebuilds the caches (`-system-mkext` on 10.6.8, `-system-prelinked-kernel` on 10.7.5, then `-system-caches`).

Restart afterwards. The script has been syntax-checked but **not yet run on a Mac**.

## Manual installation

If you prefer, after moving any conflicting kext out of the extension folders:

```bash
sudo cp -R WiFiHpDV5Intel5XXXWithButton.kext /System/Library/Extensions/
sudo chown -R root:wheel /System/Library/Extensions/WiFiHpDV5Intel5XXXWithButton.kext
sudo chmod -R 755 /System/Library/Extensions/WiFiHpDV5Intel5XXXWithButton.kext
sudo chmod 644 /System/Library/Extensions/WiFiHpDV5Intel5XXXWithButton.kext/Contents/Info.plist
sudo kextutil -n -t /System/Library/Extensions/WiFiHpDV5Intel5XXXWithButton.kext
```

Do not reboot if validation reports errors for this driver. Otherwise, on **10.6.8**:

```bash
sudo touch /System/Library/Extensions
sudo kextcache -system-mkext
sudo kextcache -system-caches
```

On **10.7.5** use `sudo kextcache -system-prelinked-kernel` in place of `-system-mkext`.

## Verify after restart

```bash
kextstat | grep com.dv5.WiFiHpDV5Intel5XXXWithButton
networksetup -listallhardwareports
```

Expect one `com.dv5.WiFiHpDV5Intel5XXXWithButton` and an AirPort (Wi-Fi) hardware port; the interface name may differ from en1. If no service exists, add it in System Preferences → Network with the `+` button. Select a WPA2 Personal network in the OS X UI. Confirm an IP address and test traffic over the wireless interface with Ethernet unplugged. Check physical off → red/amber and on → blue; blue means radio on, not necessarily connected. Sleep/wake, unloading and other security modes are not certified.

## Rollback

If OS X still boots, move the new bundle out of the extension folder and put back what the installer saved:

```bash
mkdir "$HOME/wifi-kext-removed"
sudo mv /System/Library/Extensions/WiFiHpDV5Intel5XXXWithButton.kext "$HOME/wifi-kext-removed/"
cat "$HOME"/wifi-kext-backup-*/moved.txt
```

Each entry of `moved.txt` was moved, in order, into the subfolder `1`, `2`, … of its backup folder; use `sudo mv` to return it to the listed path if you want it back. Then run `sudo touch /System/Library/Extensions` and the two `kextcache` commands for your system, and restart. If the system cannot boot, use your tested recovery method to move the new bundle out of the target volume. Never format or erase a volume for this.

Do not post full kernel logs: older experimental driver builds may have logged fragments of keys. Redact SSIDs, BSSIDs, MAC/IP addresses and account names from diagnostics and screenshots.
