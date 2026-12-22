# Third-party provenance and licensing

## Source provenance

- OpenIntelWireless itlwm: https://github.com/OpenIntelWireless/itlwm — base commit `4ac4c79bc7e34f8764038fc382630a29eb46213d`. The root upstream LICENSE is GPLv2. The `WiFiHpDV5Intel5XXXWithButton` sources derive from the IO80211 (AirPort) front end of itlwm 2.3.0. Several source files retain their own GPLv2-or-later, BSD or ISC notices. Do not replace those notices with a new blanket MIT license.
- Voodoo80211 Snow Leopard IO80211 headers: https://github.com/mercurysquad/Voodoo80211 — base commit `1c21ee558d25f56e273064b1b6fa881fc2517d0e`. The project BSD notice is preserved in `licenses/Voodoo80211.txt`; some header files separately carry **Apple Public Source License 1.1** notices. These headers were adapted for IO80211Family 320.1 (`compat/apple80211-sl/`) and 420.3 (`compat/apple80211-lion/`) x86_64 layouts. Their license is not automatically replaced by the repository root GPL license.
- MacKernelSDK: https://github.com/acidanthera/MacKernelSDK — tested commit `3f750085caa17ec3a7880f11c11bf4f48cd6a164`. Download separately; not vendored here.
- Apple SDK/Xcode and Apple system kexts: not distributed. Users supply their own entitled official developer tools and operating system.

## Intel firmware

These exact, unmodified firmware binary files originate from the upstream `itlwm/firmware/` directory at the itlwm commit above:

| File | Purpose | SHA-256 |
| --- | --- | --- |
| iwn-5000 | Intel 5100 / 5300 / 5350 firmware family | `1978e225e29e3fa3a628ec965ce180c04580a75792224711f18d809df9283df6` |
| iwn-5150 | Intel 5150 firmware family, not hardware-tested here | `590d631088ad606a59318ba123dc744a02366d9dad84196ee5b078ca286ba749` |

Exact source links:

- https://github.com/OpenIntelWireless/itlwm/blob/4ac4c79bc7e34f8764038fc382630a29eb46213d/itlwm/firmware/iwn-5000
- https://github.com/OpenIntelWireless/itlwm/blob/4ac4c79bc7e34f8764038fc382630a29eb46213d/itlwm/firmware/iwn-5150
- https://github.com/OpenIntelWireless/itlwm/blob/4ac4c79bc7e34f8764038fc382630a29eb46213d/iwlwifi-firmware-license

The upstream copy is the distribution provenance, not a claim that Intel digitally signed these copies. The checksums record the included bytes. The build compresses firmware for embedding and the driver decompresses the original payload; no firmware reverse engineering or patches are supplied. Intel remains the copyright holder.

Redistribution permission is conditional. Read `licenses/Intel-firmware.txt` in full: unmodified binary redistribution requires retention of copyright/disclaimer, prohibits endorsement using Intel/supplier names without permission and prohibits reverse engineering. Its limited patent license is scoped to specified use/combinations and must not be paraphrased as an unconditional patent grant for OS X. This documentation is not legal advice.

## Distribution and retained notices

The project owner reports that counsel reviewed the GPL/APSL components, Intel firmware and public distribution of the source and kernel extension before authorizing this release. This statement is not an independent legal opinion, permission from Apple/Intel or a waiver of any license condition. Hobby status, non-profit use and the term “abandonware” do not remove copyright or license obligations.

The original notices are retained. The complete Apple APSL 1.1 text is included in `licenses/APSL-1.1.txt`; the original source is Apple's `Security-176/APPLE_LICENSE` at https://github.com/apple-oss-distributions/Security. SHA-256 of that license copy: `359a21ed59e82096455398ea10c5bc8c3ff28e7acf7935b77751d70e3630fc95`. Header modification provenance is recorded in `MODIFICATIONS.md`. Individual notices govern the corresponding files; the root GPL does not relicense Intel firmware or APSL headers.

Source corresponding to the distributed GPL binary, including build-control scripts, is published with the release and must remain available. The project does not redistribute Apple proprietary SDKs, kexts or disk images. Obtain paid software legally and comply with its actual licensing restrictions.

## Images

`Network.png` and `Details.png` are screenshots provided by the project owner, showing AirPort recognition rather than a live network connection. A supplied third-party HP laptop product illustration is intentionally not included pending identification of its source and redistribution permission. HP trademarks and product photos must not be presented as project-owned artwork.
