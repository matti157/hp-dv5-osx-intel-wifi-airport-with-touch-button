# Build from source

One source tree gives two builds. Start from a copy of this repository.

| System | Where you build | Output |
| --- | --- | --- |
| Lion 10.7.5 | on a Mac | `dist/Lion-10.7.5/` |
| Snow Leopard 10.6.8 | compile on Linux, link on a Mac | `dist/SnowLeopard-10.6.8/` |

Get Xcode and Apple's SDKs from Apple's official developer downloads. This repository includes no Apple tools. Both scripts only build; they install nothing.

## Lion 10.7.5

You need Xcode 4.6.3 with the 10.7 SDK, selected with `xcode-select`.

```bash
sh scripts/build-lion.sh
```

## Snow Leopard 10.6.8

### You need

- Linux x86_64 with Python 3, Git and LLVM 23.1.7 clang. The source needs a modern C++14 compiler.
- A Mac with Xcode 4.2, the 10.6 SDK and its linker (ld64-127.2). Other linkers, including LLVM's `ld64.lld`, are not validated.

Download LLVM from the [official releases](https://github.com/llvm/llvm-project/releases) and verify its checksum or signature.

### Compile on Linux

Get the kernel headers at the tested commit:

```bash
git clone https://github.com/acidanthera/MacKernelSDK.git dependencies/MacKernelSDK
git -C dependencies/MacKernelSDK checkout --detach 3f750085caa17ec3a7880f11c11bf4f48cd6a164
```

Set `CLANG` to your compiler and build:

```bash
export CLANG="$HOME/tools/LLVM-23.1.7-Linux-X64/bin/clang"
sh scripts/build-snowleopard.sh
```

Use `KERNEL_SDK` if the headers are elsewhere. It must point to the SDK root, not to `Headers`. The script checks the firmware and compiles the objects into `build/`.

### Link on the Mac

Copy the whole folder, including `build/`, to the Mac. Then:

```bash
sh scripts/link-snowleopard.sh
```

The defaults are the Xcode 4.2 paths under `/Developer`. Override them with `MAC_CC`, `MAC_LD` and `OSX_SDK`.

You can also link on Lion with Xcode 4.6.3. Without a 10.6 SDK, the script falls back to the 10.7 SDK and warns you. The 2.0.0 release binary was linked this way. It has not been tried on 10.6.8.

On Lion, `kextutil -n -t` rejects any Snow Leopard build, including the tested 1.0.1: Lion already has some of the functions in `compat/sl106compat.cpp`. Check this build on 10.6.8.

## Notes

- Keep the compiler flags. For example, `-fno-strict-return` stops the modern compiler from adding a trap to an old compatibility function.
- Compile every file with the same defines. See [why](ARCHITECTURE.md#abi-and-lifecycle).
- A successful build or `kextutil -n -t` does not prove that the driver works on hardware.
- No bit-for-bit reproducible build is promised.

## Release zip

With both builds in `dist/`, this writes the zip and its `SHA256SUMS` to `build/release/`:

```bash
sh scripts/package.sh
```

Next: [install](INSTALL.md).
