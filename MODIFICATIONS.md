# Modifications and source availability

Modification author: matti157. Driver adaptations developed 2026-12-10 through 2026-12-12; publication preparation 2026-12-12/13.

## Original versions

- OpenIntelWireless itlwm: commit `4ac4c79bc7e34f8764038fc382630a29eb46213d`.
- Voodoo80211: commit `1c21ee558d25f56e273064b1b6fa881fc2517d0e`, Snow Leopard IO80211 declarations retaining Apple notices.

## Adapted files and changes

- `compat/apple80211-sl/IO80211Controller.h`: Snow Leopard x86_64 controller opaque layout, exact object size and corrected method signatures/vtable compatibility.
- `compat/apple80211-sl/IO80211Interface.h`: Snow Leopard x86_64 interface opaque layout and exact object size.
- `compat/apple80211/apple80211_var.h`: historical scan-result IE length/pointer layout and station/authentication structure declarations needed by IO80211Family 320.1.
- `compat/apple80211/apple80211_ioctl.h`: retained historical request definitions used by the Snow Leopard dispatcher; copied into the compatibility include tree. Original notices preserved.
- `compat/Apple80211.h` and `compat/Airport/Apple80211.h`: include wrappers selecting the historical declarations, not the modern macOS IO80211 ABI of upstream.
- `compat/sl106compat.cpp`: missing kernel-interface substitutions.
- `compat/dv5hpwmi.cpp`: HP WLAN software state initialization/restoration.
- `compat/airport_selection.h`: clears volatile selected network/derived key on disconnect/radio-off.
- `src/WiFiHpDV5Intel5XXXWithButton/WiFiHpDV5Intel5XXXWithButton.cpp`, `.hpp`, `WiFiHpDV5Intel5XXXWithButtonInterface.cpp`, `.hpp`, `AirportSTAIOCTL.cpp`: Snow Leopard station subset, timer/power-management guards and lifecycle ordering, correct capability sizes, historical IOCTL dispatch, WPA2 Personal interpretation and selection handling. Modern AWDL/P2P/WPA3 paths are not part of the tested port.
- `src/itlwm/hal_iwn/ItlIwn.cpp`: platform-specific GPIO24 output/color synchronization and stopping stale running state before rapid-toggle reinitialization.
- `src/itlwm/itlwm.cpp`: corresponding Ethernet fallback adaptation retained as upstream context, not compiled for the AirPort release.
- `src/itl80211/openbsd/net80211/ieee80211_input.c` and `ieee80211_node.c`: research traces removed from the release source (they were compile-disabled in the stable build).
- `bundle/info.c` and `bundle/Info-SnowLeopard.plist`: Snow Leopard kmod/bundle metadata, dependencies and tested PCI match 8086:4237.
- `scripts/`: standalone compilation and historical Mac link control; only two unmodified firmware payloads are embedded. Build and source-provenance documentation added.

Release 1.0.1 removes direct experimental logging and disables upstream verbose XYLog, including sensitive key diagnostics, while retaining explicit failure IOLog messages. The cleaned source was compiled, linked and hardware-tested on the original laptop. Its metadata and hash are recorded in the release notes. No bit-for-bit reproducibility claim is made.

## Release 2.0.0: files renamed and modified on 2026-12-22

Modified by matti157 on 2026-12-22. The product is now called `WiFiHpDV5Intel5XXXWithButton` (bundle identifier `com.dv5.WiFiHpDV5Intel5XXXWithButton`). It originates from the IO80211 (AirPort) front end of OpenIntelWireless itlwm 2.3.0. Copyright, author and license notices are unchanged.

- Renamed, including their C++ classes: the controller and interface sources moved to `src/WiFiHpDV5Intel5XXXWithButton/WiFiHpDV5Intel5XXXWithButton.cpp`, `.hpp`, `WiFiHpDV5Intel5XXXWithButtonInterface.cpp` and `.hpp`; `AirportSTAIOCTL.cpp` moved to the same folder. Headings that named the upstream product now carry the new name. Two log messages changed accordingly.
- OS X Lion 10.7.5 port merged into the same tree, every difference selected by `DV5_LION` or by include path: `compat/apple80211-lion/`, `compat/lion_prefix.h`, `bundle/Info-Lion.plist`, additions to the controller and ioctl sources, `compat/apple80211/apple80211_ioctl.h`, `src/itl80211/openbsd/sys/_if_ether.h`, and interrupt-source removal in `src/itlwm/hal_iwn/ItlIwn.cpp`. `compat/sl106compat.cpp` is not linked on Lion.
- Build scripts renamed and added: `scripts/build-snowleopard.sh`, `scripts/link-snowleopard.sh`, `scripts/build-lion.sh`, `scripts/install.sh`.
- Removed upstream files that no build compiles or includes and that target modern macOS (V2, Skywalk, Ethernet-interface, virtual-interface and AWDL front-end sources, their plists, the PCI device wrapper and `src/include/Airport/`).

## Covered source availability

The adapted Apple-noticed header source is available under its applicable APSL terms, and the implementation source under its applicable notices, at:

https://github.com/matti157/hp-dv5-osx-intel-wifi-airport-with-touch-button

Select the tag matching the binary (`v1.0.1` for release 1.0.1). Retain the individual source notices, `LICENSE`, `licenses/`, and this modification record when redistributing. No claim of relicensing all files under a single blanket license is made.
