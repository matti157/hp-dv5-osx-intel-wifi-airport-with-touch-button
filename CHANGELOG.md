# Changelog

## 1.0.1 — 2026-12-13

- Recompiled stable release with experimental direct logs removed and upstream verbose/key diagnostics disabled.
- Verified actual loading, WPA2 AirPort connection, 5/5 wireless ping and original HP touch-button off/on/color operation on the dv5-1170el.
- Installed as the default boot driver with previous bundle preserved for rollback.
- Source and binary now both correspond to the cleaned release.


## 1.0.0 — 2026-12-13

- Snow Leopard 10.6.8 x86_64 port of AirportItlwm for the original Intel 5100 AGN in HP Pavilion dv5-1170el.
- AirPort interface recognition and WPA2 Personal connectivity.
- HP original wireless touch button, GPIO24 blue/red–amber indicator and rapid RF-toggle reinitialization handling.
- Snow Leopard Apple80211 ABI, power-management and volatile association-state adaptations.
- Standalone Linux compile / Xcode 4.2 OS X link scripts and English installation, recovery, architecture and provenance guides.
- Firmware iwn-5000 and iwn-5150 with checksums and original Intel terms.

Other 5XXX IDs and other HP GPIO platforms are not enabled/tested. Lion 10.7.x is planned, not included.

The prebuilt release retains the hardware-tested upstream bundle metadata `2.3.0` / `2.3.0-sl`; `1.0.0` identifies this project's release. Source and upstream notices accompany the binary.
