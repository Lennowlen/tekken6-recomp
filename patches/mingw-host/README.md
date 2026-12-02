# Host toolchain patches (Windows)

Two small changes let the SDK's host tools build with LLVM-MinGW's libc++, which
is the only clang available here without MSVC headers. Neither changes behaviour
on platforms that have libstdc++ or MSVC.

## `numeric.h`

Floating-point `std::from_chars` is missing from libc++ (it is also missing on
some Apple SDKs, which is what the existing `portable_float_from_chars` helper is
for). The guard that selects that helper covered macOS and Android only; it now
also covers any libc++ (`defined(_LIBCPP_VERSION)`), so the portable parser is
used instead of a missing overload.

## `timer_queue.cpp`

`std::jthread` and `std::stop_token` are not implemented in libc++ at all. The
dispatch thread becomes a plain `std::thread` with an atomic stop flag, and the
destructor joins it explicitly, which is what `jthread` did implicitly.

Apply with:

```sh
git -C third_party/rexglue-sdk apply ../../patches/mingw-host/host-toolchain.patch
```

The superproject also ships `cmake/mingw-include/endian.h`, because MinGW has no
POSIX endian header and the SDK's SHA-256 code includes one.
