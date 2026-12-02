# Android build — release notes

## v0.1 (first build of this fork)

The Android build of Tekken 6 Recomp, packaged for sideloading on an ARM64
phone or tablet.

### What it is

The Xbox 360 release of Tekken 6, statically recompiled to ARM64 and wrapped in
an APK with a touch gamepad. The game itself, the recompiled guest code and any
extracted data stay out of this repository and out of the release: you build or
run it from your own disc image.

### Status

- Experimental. The upstream Android port builds and packages; play on hardware
  has not been verified in this fork.
- Performance depends on the device. Snapdragon 8 Gen 1 / Adreno 710 class or
  better for full speed.
- No online multiplayer.

### To use it

See [SETUP.md](../SETUP.md). In short: install the APK, copy your own
`Tekken6.iso` to internal storage, tap **Import ISO** in the app, choose a 3D
resolution and press Play. Import needs about 16 GB free at its peak.

### Build notes for this fork

The Android branch of the recomp repository already carries the Android port:
the ARM64 build of the runtime, the `ANativeWindow` Vulkan surface, the
`libmain.so` / `libtekken6helper.so` split, the launcher activity and the
virtual gamepad. This fork adds packaging, documentation and a one-command
build driver on Windows (`tools/build_android.ps1`).

Two toolchain facts that cost the most time:

- The SDK submodule is pinned to the Android commit of the recomp SDK, so the
  repository patch in `patches/rexglue/` does not apply to it. The Android
  commit already contains those changes.
- The host tools need `std::jthread` and floating-point `std::from_chars`.
  LLVM-MinGW's libc++ provides neither, so the host build wants GCC
  (libstdc++) rather than clang with libc++ on Windows.

### Credits

See [CREDITS.md](../CREDITS.md). The port is Chizuui's work; this fork only
packages it.
