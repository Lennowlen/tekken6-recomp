# Builds the Android APK end to end on Windows.
#
# The chain is: rexglue SDK for the host, guest code generated from your own XEX,
# the Android native libraries through the NDK, then the APK through Gradle.
#
# Usage:
#   pwsh tools/build_android.ps1 -Iso D:\path\Tekken6.iso
#   pwsh tools/build_android.ps1 -SkipSdk -SkipCodegen -SkipNative   # just repackage
#
# Toolchain locations can be overridden with -ToolchainRoot, -Ndk, -JavaHome, -Gradle.

param(
    [string]$Iso,
    [string]$ToolchainRoot = "D:\rann\toolchains",
    [string]$Ndk = "",
    [string]$JavaHome = "",
    [string]$Gradle = "",
    [string]$LlvmMingwRoot = "",
    [switch]$SkipSdk,
    [switch]$SkipCodegen,
    [switch]$SkipNative
)

$ErrorActionPreference = "Stop"
$Repo = Split-Path -Parent $PSScriptRoot
Set-Location $Repo

function Fail($message) { Write-Host "ERROR: $message" -ForegroundColor Red; exit 1 }
function Step($message) { Write-Host "`n=== $message ===" -ForegroundColor Cyan }

if (-not $Ndk) {
    $Ndk = Get-ChildItem "$ToolchainRoot\android-ndk-*" -Directory -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $Ndk) {
    $candidate = Join-Path $env:ANDROID_HOME "ndk\28.2.13676358"
    if (Test-Path $candidate) { $Ndk = $candidate }
}
if (-not $Ndk) { Fail "no NDK 28.2 found; pass -Ndk or put one under $ToolchainRoot" }

$CMake = Join-Path $ToolchainRoot "cmake\bin\cmake.exe"
if (-not (Test-Path $CMake)) { $CMake = (Get-Command cmake -ErrorAction SilentlyContinue).Source }
$Ninja = Join-Path $ToolchainRoot "ninja\ninja.exe"
if (-not (Test-Path $Ninja)) { $Ninja = (Get-Command ninja -ErrorAction SilentlyContinue).Source }
if (-not $CMake) { Fail "cmake not found" }
if (-not $Ninja) { Fail "ninja not found" }
$env:PATH = "$(Split-Path $CMake);$(Split-Path $Ninja);$env:PATH"

if (-not $JavaHome) { $JavaHome = "C:\Program Files\Android\Android Studio\jbr" }
if (-not (Test-Path "$JavaHome\bin\java.exe")) { Fail "no JDK at $JavaHome; pass -JavaHome" }
$env:JAVA_HOME = $JavaHome
if (-not $Gradle) {
    $Gradle = Get-ChildItem "$env:USERPROFILE\.gradle\wrapper\dists\gradle-*\*\gradle-*\bin\gradle.bat" -ErrorAction SilentlyContinue |
        Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not (Test-Path $Gradle)) { Fail "Gradle not found; pass -Gradle" }

Write-Host "NDK:    $Ndk"
Write-Host "CMake:  $CMake"
Write-Host "Ninja:  $Ninja"
Write-Host "Java:   $JavaHome"
Write-Host "Gradle: $Gradle"

# ---------------------------------------------------------------- host SDK
if (-not $SkipSdk) {
    Step "applying the SDK patch"
    & python.exe tools/apply_rexglue_patches.py
    if ($LASTEXITCODE -ne 0) { Fail "the SDK patch did not apply" }

    Step "building the host rexglue tools"
    if (-not $LlvmMingwRoot) {
        $LlvmMingwRoot = Get-ChildItem "$ToolchainRoot\llvm-mingw" -Directory -ErrorAction SilentlyContinue |
            Select-Object -First 1 -ExpandProperty FullName
    }
    $sdkArgs = @(
        "-S", "third_party/rexglue-sdk", "-B", "build/sdk-native", "-G", "Ninja",
        "-DCMAKE_BUILD_TYPE=Release",
        "-DREXGLUE_ENABLE_TRACY=OFF", "-DREXGLUE_ENABLE_PERF_COUNTERS=OFF"
    )
    if ($LlvmMingwRoot) {
        $sdkArgs += @("-DCMAKE_TOOLCHAIN_FILE=$Repo/cmake/windows-clang.cmake", "-DLLVM_MINGW_ROOT=$LlvmMingwRoot")
    }
    & $CMake @sdkArgs
    if ($LASTEXITCODE -ne 0) { Fail "SDK configure failed" }
    & $CMake --build build/sdk-native --target rexglue --parallel 2
    if ($LASTEXITCODE -ne 0) { Fail "SDK build failed" }
}

# ---------------------------------------------------------------- guest code
if (-not $SkipCodegen) {
    if (-not $Iso -and -not (Test-Path "game")) {
        Fail "pass -Iso with your own Tekken 6 ISO (game data is never committed)"
    }
    Step "building the ISO extractor"
    # xdvdfs_tool has no dependencies beyond the standard library, so it is built
    # on its own instead of through the project configure.
    $extract = "build/host/xdvdfs_tool.exe"
    if (-not (Test-Path $extract)) {
        New-Item -ItemType Directory -Force build/host | Out-Null
        & clang++ --target=x86_64-w64-windows-gnu -std=c++20 -O2 `
            tools/xdvdfs/main.cpp tools/xdvdfs/memory_mapped_file.cpp -o $extract
        if ($LASTEXITCODE -ne 0) { Fail "could not build xdvdfs_tool" }
    }

    Step "extracting the ISO"
    if ($Iso) {
        if (Test-Path game) { Write-Host "game/ exists; skipping extraction" }
        else {
            New-Item -ItemType Directory -Force game | Out-Null
            & $extract extract-all $Iso game
            if ($LASTEXITCODE -ne 0) { Fail "ISO extraction failed" }
        }
    }

    Step "generating guest code"
    $codegen = "third_party/rexglue-sdk/out/win-amd64/rexglue.exe"
    foreach ($candidate in @(
        "third_party/rexglue-sdk/out/windows-amd64/rexglue.exe",
        "third_party/rexglue-sdk/out/linux-amd64/rexglue",
        "build/sdk-native/rexglue.exe",
        "build/sdk-native/rexglue", "third_party/rexglue-sdk/out/win-amd64/rexglue.exe"
    )) { if (Test-Path $candidate) { $codegen = $candidate; break } }
    if (-not (Test-Path $codegen)) { Fail "rexglue codegen not found" }
    & $codegen codegen tekken6_manifest.toml
    if ($LASTEXITCODE -ne 0) { Fail "codegen failed" }
}

# ---------------------------------------------------------------- native libs
if (-not $SkipNative) {
    Step "configuring the Android build"
    & $CMake -S . -B build/android-arm64 -G Ninja `
        "-DCMAKE_TOOLCHAIN_FILE=$Ndk/build/cmake/android.toolchain.cmake" `
        "-DANDROID_ABI=arm64-v8a" "-DANDROID_PLATFORM=android-26" `
        "-DCMAKE_BUILD_TYPE=Release" "-DTEKKEN6_USE_PREGENERATED_CODE=ON" `
        "-DREXGLUE_USE_D3D12=OFF" "-DREXGLUE_USE_VULKAN=ON" `
        "-DREXGLUE_ENABLE_TRACY=OFF" "-DREXGLUE_ENABLE_PERF_COUNTERS=OFF" `
        "-DREXGLUE_RECOMP_DEBUG_INFO=none" `
        "-DCMAKE_CXX_FLAGS=-include $Repo/cmake/windows-include/chrono_compat.hpp"
    if ($LASTEXITCODE -ne 0) { Fail "Android configure failed" }

    Step "building the Android libraries"
    & $CMake --build build/android-arm64 --target tekken6_main tekken6helper --parallel 2
    if ($LASTEXITCODE -ne 0) { Fail "Android native build failed" }
}

# ---------------------------------------------------------------- APK
Step "packaging the APK"
$jni = "android/app/src/main/jniLibs/arm64-v8a"
New-Item -ItemType Directory -Force $jni | Out-Null
# The SDK reports Android as linux-arm64, so its runtime lands there.
$libs = @(
    "build/android-arm64/libmain.so",
    "build/android-arm64/librexgpu-xenos.so",
    "build/android-arm64/libtekken6helper.so",
    "third_party/rexglue-sdk/out/linux-arm64/librexruntime.so"
)
foreach ($lib in $libs) {
    if (Test-Path $lib) { Copy-Item $lib $jni -Force; Write-Host "staged $(Split-Path -Leaf $lib)" }
    else { Write-Host "MISSING $lib (continuing; the APK will fail to load it)" -ForegroundColor Yellow }
}

Push-Location android
& $Gradle assembleDebug --no-daemon --console=plain
$code = $LASTEXITCODE
Pop-Location
if ($code -ne 0) { Fail "Gradle failed" }

$apk = "android/app/build/outputs/apk/debug/app-debug.apk"
if (-not (Test-Path $apk)) { Fail "no APK produced" }
$hash = (Get-FileHash $apk -Algorithm SHA256).Hash.ToLower()
Step "done"
Write-Host "APK:    $apk"
Write-Host "Size:   $([math]::Round((Get-Item $apk).Length/1MB,1)) MB"
Write-Host "SHA256: $hash"
