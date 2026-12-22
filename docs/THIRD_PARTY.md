# Third-party code, firmware and licenses

## Source code

| Project | Base commit | License |
| --- | --- | --- |
| [OpenIntelWireless itlwm](https://github.com/OpenIntelWireless/itlwm) | `4ac4c79bc7e34f8764038fc382630a29eb46213d` | GPLv2 at the root; some files have GPLv2-or-later, BSD or ISC notices |
| [Voodoo80211](https://github.com/mercurysquad/Voodoo80211) | `1c21ee558d25f56e273064b1b6fa881fc2517d0e` | BSD ([notice](../licenses/Voodoo80211.txt)); some headers carry Apple Public Source License 1.1 |
| [MacKernelSDK](https://github.com/acidanthera/MacKernelSDK) | `3f750085caa17ec3a7880f11c11bf4f48cd6a164` | not included; download it to build |

The sources in `src/WiFiHpDV5Intel5XXXWithButton/` derive from the IO80211 (AirPort) front end of itlwm 2.3.0. The Voodoo80211 headers were adapted for IO80211Family 320.1 and 420.3.

Each file keeps its own notice. The root GPL does not relicense the APSL headers or the Intel firmware. The APSL 1.1 text is in [licenses/APSL-1.1.txt](../licenses/APSL-1.1.txt), copied from `Security-176/APPLE_LICENSE` in [Apple's Security repository](https://github.com/apple-oss-distributions/Security) (SHA-256 `359a21ed59e82096455398ea10c5bc8c3ff28e7acf7935b77751d70e3630fc95`).

No Apple SDK, system kext or disk image is distributed.

## Intel firmware

Both files are unmodified copies from `itlwm/firmware/` at the itlwm commit above. Intel is the copyright holder.

| File | Cards | SHA-256 |
| --- | --- | --- |
| [iwn-5000](https://github.com/OpenIntelWireless/itlwm/blob/4ac4c79bc7e34f8764038fc382630a29eb46213d/itlwm/firmware/iwn-5000) | 5100 / 5300 / 5350 | `1978e225e29e3fa3a628ec965ce180c04580a75792224711f18d809df9283df6` |
| [iwn-5150](https://github.com/OpenIntelWireless/itlwm/blob/4ac4c79bc7e34f8764038fc382630a29eb46213d/itlwm/firmware/iwn-5150) | 5150, not hardware-tested here | `590d631088ad606a59318ba123dc744a02366d9dad84196ee5b078ca286ba749` |

Redistribution is conditional; read [Intel's terms](../licenses/Intel-firmware.txt) in full ([upstream copy](https://github.com/OpenIntelWireless/itlwm/blob/4ac4c79bc7e34f8764038fc382630a29eb46213d/iwlwifi-firmware-license)). Only unmodified binaries may be redistributed, with the copyright notice and disclaimer. Intel's and suppliers' names may not be used for endorsement without permission, reverse engineering is forbidden, and the patent license is limited to the uses it names.

The checksums identify the included bytes; they are not an Intel signature. The build compresses the files and the driver decompresses them to the original content.

## Distribution

The project owner reports that counsel reviewed the GPL/APSL components, the Intel firmware and the public distribution of source and kext before authorizing the release. This is not an independent legal opinion, permission from Apple or Intel, or a waiver of any license condition. Free or hobby status does not remove copyright or license duties.

The source of any distributed binary, with its build scripts, is published with the release and must stay available.

## Images

`docs/images/Network.png` and `Details.png` are screenshots by the project owner on Snow Leopard. They show that OS X recognizes the AirPort interface, not a live connection. HP names and product pictures are not project artwork.
