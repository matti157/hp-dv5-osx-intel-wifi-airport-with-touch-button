# Changelog

Test status is in the [README](README.md#compatibility).

## 2.0.1 — 2026-12-26

- Snow Leopard: `install.sh` and the manual steps now build the startup cache with `-local-root`. Without it the cache held every installed kext, about 47 MB instead of 10. The kexts are the same files as in 2.0.0 and still report version 2.0.0.

## 2.0.0 — 2026-12-22

- Renamed to `WiFiHpDV5Intel5XXXWithButton`: kext, bundle identifier, classes and files.
- Added OS X Lion 10.7.5, from the same source tree as Snow Leopard.
- New scripts: `build-snowleopard.sh`, `link-snowleopard.sh`, `build-lion.sh`, `install.sh`.
- Removed unused upstream sources for modern macOS.
- The version now counts this project's releases.
- Upgrading: remove the earlier driver first. `install.sh` moves it to a backup folder.
- Update, 2026-12-26: tested on Snow Leopard 10.6.8 too, sleep and wake included. The files have not changed.

## 1.0.1 — 2026-12-13

- Removed experimental logs and disabled verbose upstream logs, including ones that could show key material.
- Verified on the dv5-1170el: loading, WPA2, wireless ping and the touch button.

## 1.0.0 — 2026-12-13

- First Snow Leopard 10.6.8 x86_64 release for the dv5-1170el: AirPort interface, WPA2 Personal, touch button and light.
- Included `iwn-5000` and `iwn-5150` firmware.
