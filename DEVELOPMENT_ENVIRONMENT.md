# Development Environment: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Status:** CONFIGURED — Base environment verified

---

## Host Machine Specification

| Component | Value | Notes |
|-----------|-------|-------|
| Machine | MacBook Air (Apple M1) | ARM64 native |
| OS | macOS 27.2.1 (Build 26B131) | Darwin 27.2.0 |
| Kernel | Darwin Kernel Version 27.2.0 | RELEASE_ARM64_T8103 |
| Xcode | /usr/bin/xcodebuild | Version TBD |
| Architecture | arm64 | Native build target |

---

## Installed Toolchain

| Tool | Path | Version | Status |
|------|------|---------|--------|
| git | /opt/homebrew/bin/git | 2.x | ✅ VERIFIED |
| python3 | /opt/homebrew/bin/python3 | 3.x | ✅ VERIFIED |
| clang | /usr/bin/clang | Apple clang | ✅ VERIFIED |
| ld | /usr/bin/ld | ld64 | ✅ VERIFIED |
| make | /usr/bin/make | GNU Make | ✅ VERIFIED |
| cmake | /opt/homebrew/bin/cmake | 4.5.1 | ✅ VERIFIED |
| xcodebuild | /usr/bin/xcodebuild | Xcode CLI | ✅ VERIFIED |

### Missing / To Install
- [x] **dtc** (Device Tree Compiler) — `brew install dtc` ✅ INSTALLED
- [ ] **img4tool** — For kernelcache manipulation
- [ ] **kmodsign** — Kernel module signing (Xcode)
- [ ] **ldid** — Link identity editor (for entitlements)
- [ ] **tsschecker** — SHSH blob checking
- [ ] **irecovery** — iBoot interaction
- [ ] **ipwndfu** — checkm8 exploitation
- [ ] **pongoOS** — Bootloader payload
- [x] **qemu-system-aarch64** — Emulation testing ✅ INSTALLED (v11.1.4)
- [ ] **XNU build dependencies** — Requires full Xcode + iOS SDK + KDK (see below)

---

## XNU Build Environment Setup

### Required Packages (Homebrew)
```bash
# Core build tools
brew install dtc cmake ninja python3

# XNU-specific
brew install openssl@3  # For cryptographic operations
# Note: img4tool, kmodsign typically built from source or Xcode
```

### XNU Source Preparation
```bash
# Clone XNU (iPadOS 16 = xnu-8796)
git clone https://github.com/apple-oss-distributions/xnu.git /research/xnu
cd /research/xnu
git checkout xnu-8796  # Tag for iPadOS 16 kernel

# Build dependencies (from XNU source)
# See BUILD.md in XNU root
```

### Xcode / SDK Requirements (CRITICAL)

| Component | Required Version | Status | Notes |
|-----------|-----------------|--------|-------|
| **Xcode** | 15.x (iOS 17 SDK era) | ✅ INSTALLED | Xcode 27.3 (Build 27C47) |
| **iOS SDK** | iphoneos SDK | ✅ INSTALLED | iPhoneOS27.3.sdk available |
| **KDK (Kernel Development Kit)** | Matching Xcode version | ❌ MISSING | Required for KEXT development |
| **macOS SDK** | macosx SDK | ✅ PRESENT | From Xcode installation |

**XNU 8796 Build Requirements (Verified from Build Failures):**
- `migcom` — Mach Interface Generator compiler (from Xcode) ✅
- `iig` — Interface Generator (from Xcode) ✅  
- `availability.pl` — Availability property list (from iOS SDK) ✅ (included in ios-sweet)
- `$(SDKROOT)/usr/include` — iOS SDK headers ✅
- `$(SDKROOT)/System/Library/Frameworks/Kernel.framework` — KDK ❌ (using macOS SDK Kernel.framework as fallback)

**Build Command Status (IN PROGRESS):**
```bash
make SDKROOT=iphoneos ARCH_CONFIGS=ARM64 KERNEL_CONFIGS=RELEASE MACHINE_CONFIGS=T7001
# Current status: Build fails due to missing Kernel.framework in iOS SDK
# Using macOS SDK Kernel.framework as fallback
# Need to populate iOS SDK with Kernel.framework or use cached SDK
```

**ios-sweet Patches Applied (Partial Relief):**
- Patch 0001: Cross-platform build fixes
- Patch 0002: Missing header workarounds
- Patch 0009: ARM64 compilation fixes
- **Result:** Can compile source files, but iOS SDK missing Kernel.framework blocks linking

**Current Build Blockers:**
1. Missing `$(SDKROOT)/System/Library/Frameworks/Kernel.framework/Versions/A/PrivateHeaders/platform` — iOS SDK lacks Kernel.framework PrivateHeaders
2. Missing `$(SDKROOT)/usr/local/include/kernel` — iOS SDK lacks kernel headers in usr/local/include
3. Missing `$(OBJROOT)/EXPORT_HDRS/libsa` — Build system expects EXPORT_HDRS/libsa directory
4. Missing version number in '-mmacosx-version-min=' — SDKROOT detection issue when using local SDK overlay

### ARM64 Cross-Compilation Configuration

**Target:** `arm64-apple-darwin` (iOS/iPadOS kernel)

```bash
# Environment variables for XNU build
export SDKROOT=$(xcrun --sdk iphoneos --show-sdk-path)
export ARCH_CONFIGS="ARM64"
export KERNEL_CONFIGS="RELEASE"
export BUILD_DST=$(pwd)/build
export BUILD_ITERATION=1
```

### Build Command (XNU 8796)
```bash
cd /research/xnu
make SDKROOT=iphoneos ARCH_CONFIGS=ARM64 KERNEL_CONFIGS=RELEASE
# Or use xcodebuild:
xcodebuild -project xnu.xcodeproj -scheme "Kernel" -sdk iphoneos -configuration Release
```

---

## Research Repository Structure

```
/Users/khushcodes/Documents/IPAD/
├── .git/
├── README.md
├── PROJECT_ROADMAP.md
├── TASK_QUEUE.md
├── HARDWARE_RECONNAISSANCE.md
├── DEVELOPMENT_ENVIRONMENT.md
├── ENGINEERING_LOG.md
├── TEST_RESULTS.md
├── RISKS_AND_BLOCKERS.md
├── BOOT_CHAIN_RESEARCH.md
├── KERNEL_COMPATIBILITY.md
├── DRIVER_COMPATIBILITY.md
├── FIRMWARE_RESEARCH.md
└── research/
    ├── palera1n/          # git clone https://github.com/palera1n/palera1n
    ├── ipad-nixos/        # git clone https://github.com/mattonik/ipad-nixos
    ├── omarchy-a/         # git clone https://github.com/OrchardLinux/omarchy-a
    ├── xnu/               # git clone https://github.com/apple-oss-distributions/xnu
    ├── ios-sweet/         # git clone https://github.com/dipa-studio/ios-sweet
    └── ipadlinux-docs/    # Downloaded from ipadlinux.org
```

---

## IPSW Acquisition (For Device Tree & Firmware Extraction)

### Required IPSW Files
| iOS Version | Device | Build | Purpose |
|-------------|--------|-------|---------|
| iPadOS 15.8.6 | iPad5,3 (J81) | 19H342 | Reference device tree, firmware |
| iPadOS 16.x | iPad5,3 (J81) | N/A | **Likely does not exist** — iPad Air 2 max iPadOS 15 |

### Download Sources (Official)
- Apple Developer Portal (requires account)
- ipsw.me (community index)
- `tsschecker` for SHSH verification

### Extraction Tools
```bash
# Unzip IPSW
unzip iPadOS_15.8.6_iPad5,3_Restore.ipsw -d /tmp/ipsw_15_8_6/

# Extract kernelcache
# kernelcache.release.j81 → use img4tool/jtool2 to decompress

# Extract device tree
# From kernelcache or separate Firmware/device_tree.j81.img4
```

---

## QEMU Emulation Setup (For Kernel Testing)

```bash
# Install QEMU with ARM64 support
brew install qemu

# Test ARM64 machine
qemu-system-aarch64 -M virt -cpu cortex-a72 -nographic -kernel /path/to/kernel
```

**Note:** QEMU `virt` machine ≠ J81 hardware. Useful for early kernel bring-up only.

---

## USB/DFU Toolchain (For Device Interaction)

```bash
# ipwndfu (checkm8 exploit)
git clone https://github.com/axi0mX/ipwndfu
cd ipwndfu && make

# irecovery (iBoot interaction)
brew install irecovery

# pongoOS (built from palera1n or standalone)
# See palera1n submodule
```

---

## Safety: Device Protection

**NEVER RUN ON PHYSICAL DEVICE WITHOUT EXPLICIT APPROVAL**

| Protection | Implementation |
|------------|----------------|
| No restore/erase | No `idevicerestore` or `futurerestore` without approval |
| No repartition | No `dd` or partition tools on /dev/disk* |
| No firmware flash | No `irecovery -f` for boot components |
| No bootloader replace | No LLB/iBoot/SEP modifications |
| No security disable | No `csrutil disable` equivalent on device |
| Jailbreak preserved | Dopamine + Sileo/Zebra untouched |

---

## Environment Validation Checklist

- [x] Git repository initialized
- [x] Base documentation created
- [x] Homebrew package manager functional
- [x] cmake installed (4.5.1)
- [x] Xcode command line tools present
- [x] clang/ld/make available
- [x] python3 available
- [ ] dtc installed
- [ ] img4tool built/installed
- [ ] XNU source cloned (xnu-8796 tag)
- [ ] Research repos cloned
- [ ] Test ARM64 kernel build succeeds
- [ ] QEMU ARM64 boots minimal kernel

---

## Next Actions

1. Install `dtc` via Homebrew
2. Clone all research repositories to `/research/`
3. Clone XNU at xnu-8796 tag
4. Attempt test build of XNU 8796 for ARM64
5. Document build output and any missing dependencies

---

*Update this file as environment evolves.*