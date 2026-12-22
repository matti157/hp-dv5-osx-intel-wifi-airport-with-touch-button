# Contributing

Thank you for helping a hobby project. There is no promised support or fix date.

## Bug reports

Open an issue with the bug report template.

Before you attach anything, remove SSIDs, BSSIDs, MAC and IP addresses, user names and other personal data. Do not attach passwords, keys, network profiles, full logs, disk images or Apple system files. Logs from old debug builds can contain fragments of keys.

## Pull requests

- Open an issue before a large change. Keep pull requests focused.
- Keep all copyright and license notices. Contributions must fit the existing licenses.
- Do not add proprietary SDK files or modified firmware.
- Keep Lion-only code under `DV5_LION`.
- Run `for f in scripts/*.sh; do sh -n "$f"; done` and [build](docs/BUILD.md) both systems.

Before you claim that hardware works, test it on a machine you can recover: loading, WPA2, DHCP, traffic, radio off and on, and quick touches. A successful build proves nothing about another card.
