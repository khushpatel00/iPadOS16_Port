# XNU 8796 T7001 Build Troubleshooting Guide

**Last Updated:** 2026-12-17  
**Status:** Build in progress - documenting issues and workarounds

---

## Current Build Status

**Environment:**
- Xcode 27.3 (Build 27C47) installed
- iPhoneOS27.3.sdk available
- KDK (Kernel Development Kit) **NOT** installed
- ios-sweet patches 0001, 0002, 0009 applied

**Build Command:**
```bash
make SDKROOT=iphoneos ARCH_CONFIGS=ARM64 KERNEL_CONFIGS=RELEASE MACHINE_CONFIGS=T7001
```

---

## Known Build Issues & Workarounds

### Issue 1: Missing Kernel.framework in iOS SDK
**Error:**
```
clang: error: no such include directory: '/Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.3.sdk//System/Library/Frameworks/Kernel.framework/Versions/A/PrivateHeaders/platform'
```

**Root Cause:** iPhoneOS SDK does not include Kernel.framework (only macOS SDK has it).

**Workarounds:**
1. **Cached SDK Approach:** Create a cached SDK in `BUILD/BuildTools/iPhoneOS27.3.sdk/` with Kernel.framework copied from macOS SDK
2. **Local SDK Overlay:** Create a local SDK overlay at `~/local_sdk/iPhoneOS27.3.sdk/` with Kernel.framework symlinked from macOS SDK
3. **INCFLAGS_SDK Override:** Use `INCFLAGS_SDK="-I/path/to/local/sdk/usr/local/include/kernel"` and `INCFLAGS_PLATFORM="-I/path/to/local/sdk/System/Library/Frameworks/Kernel.framework/Versions/A/PrivateHeaders/platform"`

**Status:** Partially working - source compiles but linking fails

---

### Issue 2: Missing libsa EXPORT_HDRS Directory
**Error:**
```
clang: error: no such include directory: '/Users/khushcodes/Documents/IPAD/research/xnu/BUILD/obj/EXPORT_HDRS/libsa'
```

**Root Cause:** Build system expects `EXPORT_HDRS/libsa` directory to exist for cross-component includes.

**Workaround:**
```bash
mkdir -p BUILD/obj/EXPORT_HDRS/libsa
```

**Status:** Fixed - directory created

---

### Issue 3: Missing version number in '-mmacosx-version-min='
**Error:**
```
clang: error: missing version number in '-mmacosx-version-min='
```

**Root Cause:** When using a local SDK overlay (`SDKROOT=/path/to/local/sdk`), the build system fails to detect SDK version properly.

**Workarounds:**
1. Use official iPhoneOS SDK as `SDKROOT=iphoneos` instead of local path
2. Ensure local SDK has proper `SDKSettings.plist` with Version field
3. Use cached SDK approach via `xcrun_cache.sh`

**Status:** Working when using `SDKROOT=iphoneos` with proper cached SDK

---

### Issue 4: Missing iOS SDK Directories
**Missing Directories:**
1. `$(SDKROOT)/usr/local/include/kernel`
2. `$(SDKROOT)/System/Library/Frameworks/Kernel.framework/Versions/A/PrivateHeaders/platform`
3. `$(SDKROOT)/usr/local/libexec/availability.pl`

**Workarounds:**
1. Create directories in local SDK overlay
2. Copy `availability.pl` from ios-sweet or XNU source
3. Symlink Kernel.framework from macOS SDK

**Status:** Created in local SDK overlay and cached SDK

---

### Issue 5: arm64e vs arm64 for T7001 (A8X)
**Issue:** A8X (Typhoon) does not support pointer authentication (PAC), so it should use `arm64` not `arm64e`.

**Fix Applied:**
- Added T7001 exception in `makedefs/MakeInc.def`:
```makefile
# T7001 (A8X) has no pointer authentication: stay plain arm64
ifneq ($(CURRENT_MACHINE_CONFIG),T7001)
export ARCH_STRING_FOR_CURRENT_MACHINE_CONFIG := arm64e
endif
```

**Status:** Fixed in `makedefs/MakeInc.def`

---

### Issue 6: T7001 Cache Line Definitions
**Fix Applied:**
- Added T7001 cache line definitions in `osfmk/arm64/proc_reg.h`:
```c
#elif defined (T7001)
/* I-Cache. Typhoon (A8X) - 64 byte cache line */
#define MMU_I_CLINE 6
/* D-Cache. */
#define MMU_CLINE   6
```

**Status:** Fixed in `osfmk/arm64/proc_reg.h`

---

## Build Process Summary

### Recommended Build Steps:

1. **Prepare Cached SDK:**
```bash
mkdir -p BUILD/BuildTools/iPhoneOS27.3.sdk/System/Library/Frameworks/Kernel.framework/Versions/A/PrivateHeaders/platform
mkdir -p BUILD/BuildTools/iPhoneOS27.3.sdk/System/Library/Frameworks/Kernel.framework/Versions/A/Headers
mkdir -p BUILD/BuildTools/iPhoneOS27.3.sdk/usr/local/include/kernel
mkdir -p BUILD/BuildTools/iPhoneOS27.3.sdk/usr/local/libexec

# Copy availability.pl
cp bsd/sys/availability.pl BUILD/BuildTools/iPhoneOS27.3.sdk/usr/local/libexec/
chmod +x BUILD/BuildTools/iPhoneOS27.3.sdk/usr/local/libexec/availability.pl

# Copy macOS Kernel.framework headers
rsync -aq /Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.3.sdk/System/Library/Frameworks/Kernel.framework/Versions/A/Headers/ BUILD/BuildTools/iPhoneOS27.3.sdk/System/Library/Frameworks/Kernel.framework/Versions/A/Headers/
rsync -aq /Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.3.sdk/System/Library/Frameworks/Kernel.framework/Versions/A/PrivateHeaders/ BUILD/BuildTools/iPhoneOS27.3.sdk/System/Library/Frameworks/Kernel.framework/Versions/A/PrivateHeaders/ 2>/dev/null || true

# Create SDKSettings.plist
cat > BUILD/BuildTools/iPhoneOS27.3.sdk/SDKSettings.plist << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Version</key>
    <string>27.3</string>
    <key>DefaultProperties</key>
    <dict>
        <key>CANONICAL_NAME</key>
        <string>iPhoneOS27.3.sdk</string>
    </dict>
</dict>
</plist>
EOF

# Create libsa directory
mkdir -p BUILD/obj/EXPORT_HDRS/libsa
```

2. **Run Build:**
```bash
export PATH="/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin:/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/libexec:$PATH"
export SDKROOT=/Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.3.sdk
export DRIVERKITROOT=/path/to/BUILD/BuildTools/iPhoneOS27.3.sdk
make SDKROOT=iphoneos ARCH_CONFIGS=ARM64 KERNEL_CONFIGS=RELEASE MACHINE_CONFIGS=T7001
```

---

## Current Blockers Summary

| Blocker | Severity | Status | Notes |
|---------|----------|--------|-------|
| Missing KDK | High | Unresolved | Required for KEXT development |
| Missing Kernel.framework PrivateHeaders in iOS SDK | High | Partial workaround | Using macOS SDK as fallback |
| Missing EXPORT_HDRS/libsa | Medium | Fixed | Directory created |
| SDK version detection for local SDK | Medium | Workaround exists | Use cached SDK or official SDKROOT |
| Missing KDK | High | Unresolved | Required for KEXT development |

---

## Next Steps

1. **Complete Kernel Build:** Resolve remaining Kernel.framework issues
2. **Obtain KDK:** Required for KEXT development (Apple Developer Program)
3. **Test QEMU Boot:** Once kernel builds, test with QEMU virt machine
4. **Apply ios-sweet patches 0004, 0007, 0008, 0016:** For platform expert and device tree support
5. **Continue Simulation-First Development:** QEMU testing, PMGR mock, driver stubs

---

## Useful Commands

```bash
# Clean build
rm -rf BUILD
make SDKROOT=iphoneos ARCH_CONFIGS=ARM64 KERNEL_CONFIGS=RELEASE MACHINE_CONFIGS=T7001 clean

# Build with verbose output
make SDKROOT=iphoneos ARCH_CONFIGS=ARM64 KERNEL_CONFIGS=RELEASE MACHINE_CONFIGS=T7001 VERBOSE=YES

# Check available machine configs
grep "SUPPORTED_ARM64_MACHINE_CONFIGS" makedefs/MakeInc.def

# Check T7001 config
grep -A 10 "T7001" makedefs/MakeInc.def
```