# HP DV5 OSX Kext for integrated Intel WiFi 5XXX and integrated WiFi touch button

A free, amateur, non-profit kext, **WiFiHpDV5Intel5XXXWithButton**, for Mac OS X Snow Leopard and Lion. It is derived from the IO80211 (AirPort) front end of OpenIntelWireless itlwm 2.3.0 and OpenBSD wireless code. It lets the original HP Intel Wi-Fi Link 5100 AGN appear in OS X as an **AirPort interface**, and supports the HP dv5's original wireless touch button with **blue (radio on) / red–amber (radio off)** indication.

> Release **2.0.0**, x86_64 only: **Mac OS X 10.6.8** and **OS X 10.7.5**, one source tree, one build per system. Hardware: **HP Pavilion dv5-1170el** with its original HP Intel 5100 AGN (PCI `8086:4237`). This is not a universal Wi-Fi driver. Read the compatibility and safety sections before installation.

![AirPort in Snow Leopard Network Preferences](docs/images/Network.png)

*User-provided screenshot: OS X recognizes the interface as AirPort. It is intentionally shown on but not associated.*

![Intel Wi-Fi reported by System Profiler](docs/images/Details.png)

*User-provided screenshot: AirPort Extreme interface, Intel firmware iwn-5000 and 802.11 a/b/g/n capabilities. Reported capabilities are not a certification of every channel or feature.*

## What has worked on the tested machine

Observed with release 1.0.1 on 10.6.8 and, for the items listed in the compatibility table, with the Lion code on 10.7.5. See the table for what has not been retested.

- AirPort recognition in Network Preferences, the menu bar and System Profiler; no HeliPort required.
- WPA2 Personal association, DHCP and real traffic over the wireless interface.
- Loading at boot from `/System/Library/Extensions` through the system's extension cache.
- Physical touch-button radio off/on and blue ↔ red/amber indication.
- Rapid physical radio toggles: the driver stops the old running state before scheduling reinitialization.
- Explicit disconnect or software radio off clears the driver's volatile network selection and derived WPA key. OS X may still reconnect using its own saved network settings.

## Compatibility — please read this first

| Target | Build | Status |
| --- | --- | --- |
| HP Pavilion dv5-1170el + Intel 5100 (8086:4237), **OS X 10.7.5** x86_64 | `dist/Lion-10.7.5/` | The Lion code was hardware-tested **before the rename to 2.0.0**: WPA2, 5 GHz, loading at boot, touch button and LED, reconnection after restart. The renamed 2.0.0 binary has not been retested. |
| Same laptop, **Mac OS X 10.6.8** x86_64 | `dist/SnowLeopard-10.6.8/` | The 1.0.1 code was hardware-tested. 2.0.0 is that code with new names; it has **not been retested on 10.6.8**. |
| Other Intel 5XXX adapters | — | **HYPOTHESIS / experimental expansion target**, not tested or enabled by the supplied plists |
| Other HP dv5 models or HP laptops with a similar touch button | — | Not tested; visually similar buttons do not prove identical GPIO wiring |
| 32-bit kernel, other OS X versions, WPA3, AWDL/AirDrop | — | Not supported or not tested |

Each build is for its own system only: use `scripts/install.sh`, which picks by OS version. Do not install the Snow Leopard build on Lion or the reverse.

The upstream `iwn` backend and the included `iwn-5000` / `iwn-5150` firmware provide a basis for investigating the Intel 5XXX family. **The current release only matches PCI 8086:4237.** Adding other PCI IDs requires validation, not simply editing a plist. In particular, the HP GPIO code uses fixed platform I/O addresses and must not be assumed safe on unrelated machines.

## Download, build and install

There is no published 2.0.0 binary at the time of writing: [build it](docs/BUILD.md), then read [Installation and recovery](docs/INSTALL.md) in full before changing the system. A kernel extension runs inside the kernel: incorrect ABI, hardware assumptions or conflicts can cause a kernel panic. Keep a working recovery/boot method and an Ethernet connection available. Only one driver may match the card.

Snow Leopard objects are compiled with LLVM clang on Linux and linked on OS X with Apple's tools. The Lion kext is built entirely on a Mac with Xcode 4.6.3. No proprietary Apple SDK, operating-system image, Apple kext or password is included.

See also [Lion porting notes](docs/PORTING-LION.md).

## How the HP wireless touch button works

The touch button is not an ordinary keyboard key and its color is **not simply the Intel card's activity LED**. On the tested dv5, HP's embedded controller / BIOS toggles the physical wireless-disable state. Intel reports the change through the `RF_TOGGLED` interrupt and the RF-kill bit in `GP_CNTRL`.

The panel's bicolor indicator needs an additional HP-platform action: **GPIO24 must be configured as GPIO output**, rather than left in its native/input configuration. The port saves the original GPIO registers and performs read-modify-write operations at I/O ports `0x500`, `0x504`, and `0x50c`, changing only bit 24 during normal radio control. The output follows the physical RF state, giving blue when enabled and red/amber when disabled. Saved registers are restored when the driver stops.

Rapid touches exposed a second problem: reinitialization could run while the previous interface still had `IFF_RUNNING`, so it would skip the final radio-on initialization. The fix stops that active state first and then schedules init when the final RF state is on. A blue light therefore means **radio enabled**, not necessarily associated or connected to the Internet.

HP WMI `GWLS` is used to inspect the WLAN software state; `SWLS(0x0101)` can restore software enable when necessary. This is distinct from driving the panel color. The driver does **not** use `GBBS/NQLB`, an SMI experiment, or the Intel LED register `0x94` to implement color changes.

This information may help owners of other HP laptops with similar panels, but **the GPIO number, base address and wiring must be verified on each platform**. Do not run this GPIO code on an arbitrary HP laptop just because the button looks the same. Further details: [Architecture and port notes](docs/ARCHITECTURE.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Reports from other 5XXX devices are welcome, but must include PCI ID, exact OS version, kernel architecture and whether the device was actually loaded. Never attach passwords, unredacted kernel logs, network profiles or operating-system images.

## Legal and project status

This is an independent hobby project supplied **as is, without warranty**. Intel, Apple, HP and other named companies are **not involved, do not sponsor it, and do not endorse it**. Their names and trademarks identify hardware, software and compatibility targets only.

Obtain OS X, and all paid software legally, purchasing licenses where required, and follow their applicable license terms and hardware restrictions. This project does not supply Apple software or grant permission to use it on hardware prohibited by its license. A purchased copy does not by itself remove those restrictions.

Upstream source licenses and copyright notices are retained. Intel firmware is copyright Intel, not project-authored open-source code: redistribution of the **unmodified binary** is subject to [Intel's full terms](licenses/Intel-firmware.txt), including notice, no endorsement and no reverse engineering conditions, and a limited patent grant. Do not describe it as public-domain or unrestricted. See [third-party provenance](docs/THIRD_PARTY.md).

## Acknowledgements and sources

- [OpenIntelWireless / itlwm](https://github.com/OpenIntelWireless/itlwm), especially zxystd and pigworlds: the original IO80211 (AirPort) front end, compatibility framework and Intel driver port. This project is a Snow Leopard/Lion/HP adaptation, not a driver written from scratch.
- [OpenBSD](https://github.com/openbsd/src): `iwn`, net80211, cryptographic code and the original wireless stack, with individual authors credited in source notices.
- [Acidanthera / MacKernelSDK](https://github.com/acidanthera/MacKernelSDK): kernel headers used for compilation.
- [Prashant Vaibhav / Voodoo80211](https://github.com/mercurysquad/Voodoo80211): Snow Leopard IO80211 header foundation, with Apple and Voodoo80211 notices retained.
- [Intel](https://www.intel.com/content/www/us/en/support/articles/000005511/wireless.html): wireless hardware and firmware. Firmware copies originate from the pinned OpenIntelWireless source tree; checksums and exact paths are documented.
- [Apple Open Source](https://opensource.apple.com/): Darwin/XNU and the OS X kernel interface foundation; proprietary OS X and SDK files are not redistributed.
- [Linux hp-wmi](https://github.com/torvalds/linux/blob/master/drivers/platform/x86/hp/hp-wmi.c): a reference for understanding HP wireless state terminology. The final panel-color mechanism was established by hardware observation, not by a claim of generic Linux-driver compatibility.
- Mattia (`matti157`): project integration, original dv5 hardware testing and community release; development assisted by AI coding tools.
