# Modifications and source availability

Modification author: matti157. Driver adaptations developed 2026-12-10 through 2026-12-12; publication preparation 2026-12-12/13.

## Original versions

- OpenIntelWireless itlwm: commit `4ac4c79bc7e34f8764038fc382630a29eb46213d`.
- Voodoo80211: commit `1c21ee558d25f56e273064b1b6fa881fc2517d0e`, Snow Leopard IO80211 declarations retaining Apple notices.

## Adapted files and changes

- `compat/apple80211/IO80211Controller.h`: Snow Leopard x86_64 controller opaque layout, exact object size and corrected method signatures/vtable compatibility.
- `compat/apple80211/IO80211Interface.h`: Snow Leopard x86_64 interface opaque layout and exact object size.
- `compat/apple80211/apple80211_var.h`: historical scan-result IE length/pointer layout and station/authentication structure declarations needed by IO80211Family 320.1.
- `compat/apple80211/apple80211_ioctl.h`: retained historical request definitions used by the Snow Leopard dispatcher; copied into the compatibility include tree. Original notices preserved.
- `compat/Apple80211.h` and `compat/Airport/Apple80211.h`: include wrappers selecting the historical declarations, not modern AirportItlwm ABI.
- `compat/sl106compat.cpp`: missing kernel-interface substitutions.
- `compat/dv5hpwmi.cpp`: HP WLAN software state initialization/restoration.
- `compat/airport_selection.h`: clears volatile selected network/derived key on disconnect/radio-off.
- `src/AirportItlwm/AirportItlwm.cpp`, `.hpp`, `AirportItlwmInterface.cpp`, `.hpp`, `AirportSTAIOCTL.cpp`: Snow Leopard station subset, timer/power-management guards and lifecycle ordering, correct capability sizes, historical IOCTL dispatch, WPA2 Personal interpretation and selection handling. Modern AWDL/P2P/WPA3 paths are not part of the tested port.
- `src/itlwm/hal_iwn/ItlIwn.cpp`: platform-specific GPIO24 output/color synchronization and stopping stale running state before rapid-toggle reinitialization.
- `src/itlwm/itlwm.cpp`: corresponding Ethernet fallback adaptation retained as upstream context, not compiled for the AirPort release.
- `src/itl80211/openbsd/net80211/ieee80211_input.c` and `ieee80211_node.c`: research traces removed from the release source (they were compile-disabled in the stable build).
- `bundle/info.c` and `bundle/Info.plist`: Snow Leopard kmod/bundle metadata, dependencies and tested PCI match 8086:4237.
- `scripts/`: standalone compilation and historical Mac link control; only two unmodified firmware payloads are embedded. Build and source-provenance documentation added.

Release 1.0.1 removes direct experimental logging and disables upstream verbose XYLog, including sensitive key diagnostics, while retaining explicit failure IOLog messages. The cleaned source was compiled, linked and hardware-tested on the original laptop. Its metadata and hash are recorded in the release notes. No bit-for-bit reproducibility claim is made.

## Covered source availability

The adapted Apple-noticed header source is available under its applicable APSL terms, and the implementation source under its applicable notices, at:

https://github.com/matti157/hp-dv5-osx-intel-wifi-airport-with-touch-button

Select tag `v1.0.1` for release source. Retain the individual source notices, `LICENSE`, `licenses/`, and this modification record when redistributing. No claim of relicensing all files under a single blanket license is made.
