# Building from source

## 1. Understand the build environment

This is a historical OS X kernel-extension build, not a modern `xcodebuild` project. The tested workflow uses two machines:

1. A Linux x86_64 machine with Python 3, Git and LLVM **23.1.7** clang. The modern compiler is required for the upstream C++14 code.
2. An OS X machine with **Xcode 4.2**, the **MacOSX10.6.sdk**, and Apple's **ld64-127.2** linker. The tested link machine runs Snow Leopard 10.6.8. Obtain Xcode/SDK from Apple's official developer downloads using an account entitled to those downloads; do not download repackaged SDKs from third-party sites.

This repository does not include those Apple tools. Linux `ld`, LLVM `ld64.lld`, and modern Xcode are not validated replacements for `ld -kext`.

## 2. Get the source on Linux

Install Git and Python 3 using your distribution's official package manager. Open a terminal in a writable folder. Do not use sudo for compilation.

```bash
git clone https://github.com/matti157/hp-dv5-osx-intel-wifi-airport-with-touch-button.git
cd hp-dv5-osx-intel-wifi-airport-with-touch-button
```

For a release build, select its published tag when it exists, rather than an unrelated development revision. The firmware needed for this release is already included and checked by the build script; no Wi-Fi password belongs in the source or plist.

## 3. Obtain the kernel headers

Use the official MacKernelSDK repository, pinned to the tested commit:

```bash
mkdir -p dependencies
git clone https://github.com/acidanthera/MacKernelSDK.git dependencies/MacKernelSDK
git -C dependencies/MacKernelSDK checkout --detach 3f750085caa17ec3a7880f11c11bf4f48cd6a164
git -C dependencies/MacKernelSDK rev-parse HEAD
```

The last line must print the exact commit above. Retain that repository's license. A commit pin checks source identity; it is not a claim that the commit has a verified maintainer signature. Git uses integrity checks during object transfer.

Obtain LLVM 23.1.7 from [the official LLVM releases](https://github.com/llvm/llvm-project/releases). Use the Linux x86_64 distribution matching your host. Compare its published checksum where provided and verify its detached signature against the official LLVM release key before extracting it. Do not trust a key found only beside an untrusted download. The build has not been validated with arbitrary distro clang versions; record the output of `clang --version` when reporting failures.

## 4. Compile the driver objects on Linux

Set `CLANG` to the actual compiler binary from your LLVM installation. The following path is an example and must be replaced with your own:

```bash
export CLANG="$HOME/tools/LLVM-23.1.7-Linux-X64/bin/clang"
sh scripts/build.sh
```

If your kernel SDK is elsewhere, also set `KERNEL_SDK` to its root directory, not its Headers subdirectory. Output goes into `build/`. The script checks the two firmware hashes, generates the compressed firmware table and compiles **73 source files**. The `AIRPORT` definition is used for the entire stack, not only the controller: it changes layouts in common net80211 structures. Compiling part of the stack without it can cause a kernel panic.

`-fno-strict-return` is intentional: a legacy compatibility function has a non-void signature without a return value. Without this flag the modern compiler can insert a trap. Other flags prevent use of runtime APIs unavailable in the Snow Leopard kernel. Do not remove flags to silence warnings without understanding the ABI consequences.

## 5. Transfer the repository and build output to OS X

Copy the repository folder, including the freshly created `build/` directory, to a normal writable folder on the Mac. Use an external drive or your own authenticated file-transfer method. The public repository does not require SSH, any particular IP address, a passwordless sudo configuration or the development machine's private scripts.

## 6. Link on OS X

Install the entitled Xcode 4.2 tools and 10.6 SDK first. Open Terminal on OS X and change into the copied repository folder:

```bash
cd "$HOME/hp-dv5-osx-intel-wifi-airport-with-touch-button"
sh scripts/link-mac.sh
```

Defaults are `/Developer/usr/bin/clang`, `/Developer/usr/bin/ld` and `/Developer/SDKs/MacOSX10.6.sdk`. If yours differ, set `MAC_CC`, `MAC_LD` and `OSX_SDK` to the actual paths. The script refuses to overwrite an existing `dist/AirportItlwm.kext`; move the old output aside before a deliberate rebuild.

The output is `dist/AirportItlwm.kext`. Nothing has been installed or loaded. Read [installation and recovery](INSTALL.md) next. `kextutil -n -t` checks dependencies/linkage, not successful startup, radio operation or absence of runtime panics.

## Release provenance

Release 1.0.1 is compiled from the cleaned source: experimental startup, association, transition, radio and GPIO register logs are removed, and upstream verbose XYLog is disabled. Explicit IOLog failures remain available. The executable MD5 is `cca06d26e584ecb00be15f9568a6c3c1`; SHA-256 of the release ZIP is the download-integrity check.

All 73 translation units compiled on Linux, the Xcode 4.2 OS X link and kextutil validation succeeded, and the cleaned bundle was actually loaded on the original dv5. AirPort/WPA2 traffic and the owner's touch-button off/on/color test passed. Bundle metadata remains upstream `2.3.0` / `2.3.0-sl`; `1.0.1` is the project release number. No bitwise reproducible-build guarantee is made.
