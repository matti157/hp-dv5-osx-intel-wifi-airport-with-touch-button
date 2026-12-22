# Modifications and source availability

Modified by matti157. The base code and its exact commits are listed in [third-party code](docs/THIRD_PARTY.md). Original copyright, author and license notices are unchanged.

## 2026-12-22 — release 2.0.0

The product is now `WiFiHpDV5Intel5XXXWithButton` (bundle identifier `com.dv5.WiFiHpDV5Intel5XXXWithButton`). It originates from the IO80211 (AirPort) front end of OpenIntelWireless itlwm 2.3.0.

- The controller and interface sources were renamed and modified, with their C++ classes. They are in `src/WiFiHpDV5Intel5XXXWithButton/`, together with `AirportSTAIOCTL.cpp`. Headings that named the upstream product carry the new name. Two log messages changed.
- The Lion 10.7.5 port was merged under `DV5_LION`: `compat/apple80211-lion/`, `compat/lion_prefix.h`, `bundle/Info-Lion.plist`, and changes to the controller and request sources, `compat/apple80211/apple80211_ioctl.h`, `src/itl80211/openbsd/sys/_if_ether.h` and `src/itlwm/hal_iwn/ItlIwn.cpp`.
- Build scripts were renamed and added in `scripts/`.
- Upstream files that no build uses and that target modern macOS were removed: the V2, Skywalk, Ethernet-interface, virtual-interface and AWDL sources, their plists, the PCI device wrapper and `src/include/Airport/`.

## 2026-12-10 to 2026-12-13 — releases 1.0.0 and 1.0.1

- `compat/apple80211-sl/` and `compat/apple80211/`: Snow Leopard x86_64 layouts, object sizes, method signatures, request and scan-result structures for IO80211Family 320.1.
- `compat/Apple80211.h`, `compat/Airport/Apple80211.h`: wrappers that select these declarations.
- `compat/sl106compat.cpp`: substitutes for missing kernel functions.
- `compat/dv5hpwmi.cpp`: HP WLAN software state.
- `compat/airport_selection.h`: clears the selected network and derived key.
- Controller, interface and request sources: station-only subset, timer and power guards, startup and shutdown order, capability sizes, Snow Leopard requests and WPA2 Personal handling.
- `src/itlwm/hal_iwn/ItlIwn.cpp`: GPIO24 light and the quick-touch race.
- `src/itlwm/itlwm.cpp`: matching change in the Ethernet front end, which is not compiled.
- `ieee80211_input.c`, `ieee80211_node.c`: research traces removed.
- `bundle/`, `scripts/`: kext metadata and build scripts; only two unmodified firmware files are embedded.
- Release 1.0.1: experimental and verbose logs removed.

## Source availability

The source of the adapted Apple-noticed headers (under APSL) and of the implementation (under its own notices) is available at:

https://github.com/matti157/hp-dv5-osx-intel-wifi-airport-with-touch-button

When you redistribute, keep the source notices, `LICENSE`, `licenses/` and this file. Nothing is relicensed under a single license.
