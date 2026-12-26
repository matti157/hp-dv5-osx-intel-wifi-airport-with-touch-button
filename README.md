# HP DV5 OSX Kext for integrated Intel WiFi 5XXX and integrated WiFi touch button

`WiFiHpDV5Intel5XXXWithButton` makes the Intel Wi-Fi 5100 in an HP Pavilion dv5 work as a normal AirPort card on Snow Leopard and Lion. The laptop's wireless touch button works too, with its blue (on) and amber (off) light.

![AirPort in Snow Leopard Network Preferences](docs/images/Network.png)

## Compatibility

Tested hardware: HP Pavilion dv5-1170el with its original Intel 5100 AGN (PCI `8086:4237`), 64-bit kernel only.

| System | Build folder | Status of 2.0.0 |
| --- | --- | --- |
| Mac OS X Snow Leopard 10.6.8 | `dist/SnowLeopard-10.6.8/` | ✅ Tested: connection, reconnection, touch button and light, sleep and wake. |
| OS X Lion 10.7.5 | `dist/Lion-10.7.5/` | ✅ Tested: WPA2 on 5 GHz, reconnection after a restart, touch button and light, sleep and wake. |

The `dist/` folders are in the release zip. A source checkout gets them when you build.

## Install

⚠️ Read [before you start](docs/INSTALL.md#before-you-start) first.

1. Download `WiFiHpDV5Intel5XXXWithButton-2.0.0.zip` from the [2.0.0 release](https://github.com/matti157/hp-dv5-osx-intel-wifi-airport-with-touch-button/releases/tag/v2.0.0) and unzip it.
2. On the Mac, open Terminal in the unzipped folder and run the installer. It picks the build that matches your system:
   ```bash
   sh scripts/install.sh
   ```
3. Restart, then pick your network from the AirPort (Wi-Fi) menu.

You can also [build the kext from source](docs/BUILD.md) and then run the same installer.

## Go back

```bash
sudo mv /System/Library/Extensions/WiFiHpDV5Intel5XXXWithButton.kext ~/
sudo touch /System/Library/Extensions
```

Rebuild the kernel cache with the line for your system, then the other caches:

```bash
sudo kextcache -system-mkext               # Snow Leopard 10.6.8
```
```bash
sudo kextcache -system-prelinked-kernel    # Lion 10.7.5
```
```bash
sudo kextcache -system-caches
```

Restart. To restore an earlier driver, see [rollback](docs/INSTALL.md#rollback).

## What works

| Feature | Tested on |
| --- | --- |
| WPA2 Personal, DHCP, real traffic | 10.6.8 and 10.7.5 |
| Loading at boot | 10.6.8 and 10.7.5 |
| Touch button and its light | 10.6.8 and 10.7.5 |
| Reconnection after turning the radio off and on | 10.6.8 |
| Wi-Fi after sleep and wake | 10.6.8 and 10.7.5 |
| Network Preferences, menu bar, System Profiler | 10.6.8 |
| 5 GHz, reconnection after restart | 10.7.5 |

All results were confirmed with 2.0.0 by the owner of the laptop, except Network Preferences and System Profiler on 10.6.8, which were checked with 1.0.1.

Sleep works on this laptop only with a correction for [an error in the HP BIOS](https://github.com/matti157/osx-snow-leopard-on-hp-DV5/blob/main/docs/HP-BIOS-USB-SLEEP-BUG.md). It is already included in the [Snow Leopard](https://github.com/matti157/osx-snow-leopard-on-hp-DV5) and [Lion](https://github.com/matti157/osx-lion-on-hp-DV5) sticks.

Known limits:

- Only PCI `8086:4237` is matched. Other Intel 5XXX cards are untested. Do not add their IDs to a plist without validating them.
- No WPA3, no AWDL/AirDrop, no 32-bit kernel, no other OS X versions.
- Unloading the driver without a restart is not tested.
- On Lion, hidden networks are not searched.

## The touch button

On the dv5, the laptop itself switches the radio when you touch the button. The driver notices this and sets the light: blue means the radio is on, not that you are connected. ⚠️ The light uses fixed hardware addresses, so do not use this kext on other laptops without [checking them](docs/ARCHITECTURE.md#touch-button).

## Documentation

- [Install and recovery](docs/INSTALL.md)
- [Build from source](docs/BUILD.md)
- [Architecture and touch button](docs/ARCHITECTURE.md)
- [Lion porting notes](docs/PORTING-LION.md)
- [Contributing and bug reports](CONTRIBUTING.md)
- [Changelog](CHANGELOG.md), [modifications](MODIFICATIONS.md), [third-party code and firmware](docs/THIRD_PARTY.md)

## Credits

This is an adaptation, not a driver written from scratch.

- [OpenIntelWireless / itlwm](https://github.com/OpenIntelWireless/itlwm), especially zxystd and pigworlds: the IO80211 (AirPort) front end, compatibility layer and Intel driver port.
- [OpenBSD](https://github.com/openbsd/src): `iwn`, net80211 and cryptography, with authors credited in the sources.
- [Voodoo80211](https://github.com/mercurysquad/Voodoo80211) by Prashant Vaibhav: base of the IO80211 headers, with Apple notices retained.
- [MacKernelSDK](https://github.com/acidanthera/MacKernelSDK) (Acidanthera): kernel headers.
- [Intel](https://www.intel.com/content/www/us/en/support/articles/000005511/wireless.html): hardware and firmware.
- [Apple Open Source](https://opensource.apple.com/): Darwin/XNU interfaces.
- [Linux hp-wmi](https://github.com/torvalds/linux/blob/master/drivers/platform/x86/hp/hp-wmi.c): reference for HP wireless terms.
- Mattia (`matti157`): integration, testing on the dv5 and release, developed with AI coding tools.

## License and legal

A free, amateur, non-profit project, supplied as is, without warranty. Intel, Apple, HP and other named companies are not involved and do not sponsor or endorse it. Their names only identify hardware and software.

Source files keep their own licenses and copyright notices; see [LICENSE](LICENSE) and [third-party code](docs/THIRD_PARTY.md). The included Intel firmware is Intel's copyright and may be redistributed only unmodified, under [Intel's terms](licenses/Intel-firmware.txt).

Obtain OS X and other paid software legally and follow their license terms, including hardware restrictions. This project supplies no Apple software and grants no permission to run it on prohibited hardware.
