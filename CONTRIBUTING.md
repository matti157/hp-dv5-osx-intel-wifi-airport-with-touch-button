# Contributing

Thank you for helping a hobby project. Open an issue before proposing a major change. Keep pull requests focused and preserve all upstream notices. Contributions must be compatible with the existing applicable licenses; do not introduce proprietary SDK files, firmware patches without permission, or credentials.

For a bug report include: laptop model, Intel PCI ID/subsystem, exact OS X version/build, `uname -m`, driver bundle/release version, temporary load or boot load, menu or Network Preferences, and reproducible steps. Distinguish physical LED color, radio power, association, DHCP and actual Wi-Fi traffic. Do not imply other 5XXX support from a compiled binary alone.

Do not attach complete logs or dumps. Earlier DEBUGLOG builds can contain key fragments. Remove SSIDs/BSSIDs, MAC/IP addresses, usernames and personal details from every attachment. Never supply a Wi-Fi password, token, disk image or Apple system bundle. Share only minimal diagnostics relevant to your report.

Run `for f in scripts/*.sh; do sh -n "$f"; done` and both full driver builds when changing compiled code. Keep Lion-only code under `DV5_LION`. On a safely recoverable test machine, validate linkage, actual startup, WPA2/DHCP/traffic, radio off/on and quick-toggle recovery before claiming hardware compatibility. Keep a known-working binary and boot method. Never test fixed HP GPIO writes on an unrelated platform without verifying the wiring and address base.

There is no promise of commercial support or a fix deadline. Snow Leopard and Lion have different IO80211 ABIs: test each build on its own system.
