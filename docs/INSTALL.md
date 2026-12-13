# Installation and recovery — Snow Leopard 10.6.8 only

## Before changing anything

You need an already working OS X 10.6.8 installation booting an **x86_64 kernel**, the tested Intel 5100 PCI ID `8086:4237`, administrator access, a working wired connection and a recovery boot method you have actually tested. This guide does not install OS X or a bootloader. This kernel extension is not validated on other HP GPIO layouts.

Back up your system. Download the release archive and its SHA256SUMS from this repository's releases. In Terminal, change into the download folder. Check the SHA-256 using Snow Leopard's `shasum -a 256` and compare it exactly with the published value. A checksum verifies matching bytes, not publisher identity or kernel safety. Extract the archive only after comparison; the result should contain `AirportItlwm.kext/Contents/Info.plist` and `Contents/MacOS/AirportItlwm`.

The supplied screenshots show an interface named en1; **your interface name may differ**. Do not assume en1 before checking `networksetup -listallhardwareports`.

Check your environment:

```bash
sw_vers
uname -m
networksetup -listallhardwareports
kextstat | grep -i itlwm
```

Stop if the OS version is not 10.6.8, the kernel is not x86_64, the card is not the tested ID, or you do not have recovery access. Never paste passwords into this repository, an issue, a script or the kext's plist. A sudo password belongs only in the local system's password prompt.

## Resolve conflicts without deleting drivers

Only one itlwm/AirportItlwm implementation may control the card. Inspect your bootloader's injected kexts as well as `/System/Library/Extensions`. Keep a backup of each existing driver **outside active extension directories**. Do not assume a bootloader's automatic injection-detection option prevents duplicate loading. Do not delete original drivers or edit the EFI/boot sectors to install this release.

The commands below assume no previous AirportItlwm bundle already occupies the destination. If one exists, stop and preserve it in your backup first; do not merge bundles or overwrite it blindly.

## Install deliberately

Run from the folder containing the extracted bundle. These commands modify the system and require administrator authorization:

```bash
sudo cp -R AirportItlwm.kext /System/Library/Extensions/AirportItlwm.kext
sudo chown -R root:wheel /System/Library/Extensions/AirportItlwm.kext
sudo chmod -R 755 /System/Library/Extensions/AirportItlwm.kext
sudo chmod 644 /System/Library/Extensions/AirportItlwm.kext/Contents/Info.plist
sudo kextutil -n -t /System/Library/Extensions/AirportItlwm.kext
```

Do not reboot blindly if validation reports errors for this driver. Preserve the error text after redacting personal information and use the rollback section. Unrelated existing-kext warnings are not proof that this kext failed; check command exit status and the specific bundle named.

If validation passes, rebuild Snow Leopard's caches:

```bash
sudo touch /System/Library/Extensions
sudo kextcache -system-mkext
sudo kextcache -system-caches
```

Wait for both commands to finish. Keep recovery available, then restart normally. This project does not require a new EFI patch, OS installation or disk formatting.

## Verify after restart

```bash
kextstat | grep com.dv5.AirportItlwm
networksetup -listallhardwareports
```

Expect one `com.dv5.AirportItlwm` and an AirPort hardware port. Open System Preferences → Network. If no AirPort service exists, add a service using the `+` button, choose the AirPort interface and apply. Preserve existing Ethernet services. Select a WPA2 Personal network using OS X's UI and enter its password there, never in the kext.

Confirm an IP address is assigned and test traffic through the actual wireless interface. A successful browser request while Ethernet is attached alone does not prove Wi-Fi works. Where available, use `ping -b INTERFACE` with your verified interface name and a reachable address on your own network. Check physical off → red/amber and on → blue; blue means radio on, not necessarily connected. Sleep/wake and other security modes are not certified.

If association times out and the password dialog returns, see the README's known limitation. Do not repeatedly change a correct password merely because this dialog appeared.

## Rollback without deleting anything

If OS X still boots, use Terminal. Preserve the installed bundle outside `/System/Library/Extensions` and all bootloader injection directories. Choose a new, empty backup directory so no existing backup is overwritten. For example:

```bash
mkdir "$HOME/AirportItlwm-recovery-1"
sudo mv /System/Library/Extensions/AirportItlwm.kext "$HOME/AirportItlwm-recovery-1/"
```

Restore your previous working driver from your own backup if applicable, with its original permissions. Rebuild both caches as above and restart. Do not install both drivers together. If your system cannot boot, use your previously tested recovery boot method to move the new bundle out of the target volume's active extension directory and restore the previous configuration. Target volume names vary: do not copy commands naming an arbitrary disk/partition, and never format or erase a volume for this rollback.

Do not post full kernel logs: older experimental driver builds may have logged fragments of keys. Redact SSIDs, BSSIDs, MAC/IP addresses and account names from diagnostics and screenshots.
