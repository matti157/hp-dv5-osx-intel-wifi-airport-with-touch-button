# Install and recovery

The short version is in the [README](../README.md#install). This page covers what to check, what the installer does and how to recover.

## Before you start

⚠️ A kernel extension runs inside the kernel. A wrong one can cause a kernel panic. Before you install:

- back up your system;
- have a recovery boot method that you have actually tested;
- keep a working wired connection and an administrator account;
- check that no boot loader or `/Extra/Extensions` folder injects another driver for this card. The installer does not look there.

Then check your machine against the [compatibility table](../README.md#compatibility):

```bash
sw_vers
uname -m
networksetup -listallhardwareports
kextstat | grep -i -e itlwm -e WiFiHpDV5
```

## What the installer does

`sh scripts/install.sh` uses the kext in `dist/`. You can also pass the path of a kext:

```bash
sh scripts/install.sh /path/to/WiFiHpDV5Intel5XXXWithButton.kext
```

It asks for no confirmation, only for your sudo password. It:

1. picks the build for your OS version;
2. checks a temporary copy with `kextutil -n -t` and stops without changes if the check fails;
3. creates `~/wifi-kext-backup-DATE/` and copies the kernel cache and network settings there;
4. moves every kext in `/System/Library/Extensions` that matches this card into that folder;
5. installs the new kext and rebuilds the caches.

The script has been run on 10.7.5. It has not been run on 10.6.8.

## Manual install

Move any conflicting driver out of the extension folders first. ⚠️ Use the build for your system. On Lion, `kextutil` rejects the Snow Leopard kext because some symbols are defined twice. Then:

```bash
sudo cp -R WiFiHpDV5Intel5XXXWithButton.kext /System/Library/Extensions/
cd /System/Library/Extensions
sudo chown -R root:wheel WiFiHpDV5Intel5XXXWithButton.kext
sudo chmod -R 755 WiFiHpDV5Intel5XXXWithButton.kext
sudo chmod 644 WiFiHpDV5Intel5XXXWithButton.kext/Contents/Info.plist
sudo kextutil -n -t WiFiHpDV5Intel5XXXWithButton.kext
```

If the check reports errors for this kext, do not restart. Otherwise rebuild the caches and restart. On 10.6.8:

```bash
sudo touch /System/Library/Extensions
sudo kextcache -local-root -system-mkext
sudo kextcache -system-caches
```

On 10.7.5, use `-system-prelinked-kernel` instead of `-local-root -system-mkext`.

## Check that it works

```bash
kextstat | grep com.dv5.WiFiHpDV5Intel5XXXWithButton
networksetup -listallhardwareports
```

You should see the kext and an AirPort (Wi-Fi) port. Its name (`en1` or other) can differ. If there is no service for it, add one in System Preferences → Network with the `+` button. Join your network, unplug Ethernet and test the connection.

## Rollback

First remove the new kext with the commands in [Go back](../README.md#go-back).

To restore an earlier driver, open the newest `~/wifi-kext-backup-DATE/` folder. `moved.txt` lists the original paths. The first one is in subfolder `1`, the second in `2`, and so on. Move each back with `sudo mv`, then rebuild the caches again.

If the system does not boot, use your recovery method to move the new kext out of `/System/Library/Extensions` on that volume. You do not need to format or erase anything.
