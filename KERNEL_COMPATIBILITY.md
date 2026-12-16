# Kernel Compatibility: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Status:** INITIAL — Awaiting XNU 8796 source analysis

---

## XNU Version Mapping

| iOS/iPadOS Version | XNU Version | Darwin Version | J81 Support |
|--------------------|-------------|----------------|-------------|
| iPadOS 15.8.6 | xnu-8580 | 21.6.0 | YES (Official) |
| iPadOS 16.0 | xnu-8796 | 22.0.0 | NO (Never released) |
| iPadOS 16.x | xnu-8796.x | 22.x.x | NO |

---

## A8X Platform Code in XNU

### Key Files (XNU 8580 Reference)

| File | Purpose | Status in 8796 |
|------|---------|----------------|
| `osfmk/arm64/apple_a8x.c` | A8X platform initialization | UNKNOWN |
| `osfmk/arm/arm_procs.h` | CPU definitions (Typhoon) | UNKNOWN |
| `osfmk/arm64/pmap.c` | Page map / MMU setup | UNKNOWN |
| `osfmk/mach/a8x_machdep.c` | Machine-dependent functions | UNKNOWN |
| `osfmk/kern/clock.c` | Clock/Timer initialization | UNKNOWN |
| `osfmk/arm64/pmap_el1.c` | EL1 page tables | UNKNOWN |
| `iokit/IOPlatformExpert.cpp` | Platform expert matching | UNKNOWN |
| `iokit/IOPlatformExpertARM64.cpp` | ARM64 platform expert | UNKNOWN |

### A8X CPU Definition (Expected)
```c
// From osfmk/arm/arm_procs.h (reference)
#define CPU_TYPE_ARM_A8X    0x80000000  // Example
#define CPU_SUBTYPE_ARM_A8X 0x00000001  // Example
```

---

## Platform Expert Matching (IOPlatformExpert)

### J81 Board Identification
```cpp
// Expected compatible strings for J81
"Apple,J81"
"Apple,J81AP"
"arm64"
```

### Platform Match Logic
1. Device tree `compatible` property matched against `IOPlatformExpert` subclasses
2. `IOPlatformExpertARM64` → `AppleARMPlatformExpert` → J81-specific subclass
3. Platform expert initializes: clocks, power, interrupts, timers, consoles

---

## Kernel Configuration for J81

### Required Kconfig Options (XNU 8796)
```makefile
# ARM64 architecture
ARM64=y
ARM64_APPLE=y

# A8X specific
CPU_A8X=y
SOC_A8X=y
BOARD_J81=y

# Memory
PHYS_MEMORY_START=0x00000000
PHYS_MEMORY_SIZE=0x80000000  # 2GB

# Boot
BOOTARGS_DEFAULT="-v"
```

---

## KEXT Dependencies for J81 Boot

### Core KEXTs (Must Load)
| KEXT | Bundle ID | Purpose | Source |
|------|-----------|---------|--------|
| Kernel | com.apple.kernel | Core kernel | XNU build |
| IOKit | com.apple.iokit.IOKit | Driver framework | XNU build |
| Libkern | com.apple.kernel.libkern | Kernel library | XNU build |
| BSD | com.apple.kernel.bsd | BSD subsystem | XNU build |
| Mach | com.apple.kernel.mach | Mach subsystem | XNU build |

### Platform KEXTs (J81 Specific)
| KEXT | Bundle ID | Purpose | Status |
|------|-----------|---------|--------|
| AppleARMPlatform | com.apple.driver.AppleARMPlatform | ARM platform support | UNKNOWN |
| AppleA8XPlatform | com.apple.driver.AppleA8XPlatform | A8X SoC support | UNKNOWN |
| AppleJ81Platform | com.apple.driver.AppleJ81Platform | J81 board support | UNKNOWN |
| ApplePMIC | com.apple.driver.ApplePMIC | Power management | UNKNOWN |
| AppleDisplay | com.apple.driver.AppleDisplay | Display controller | UNKNOWN |
| AppleTouch | com.apple.driver.AppleTouch | Touch controller | UNKNOWN |
| AppleStorage | com.apple.driver.AppleStorage | Storage controller | UNKNOWN |
| AppleSEP | com.apple.driver.AppleSEP | Secure Enclave | UNKNOWN |
| AppleGPU | com.apple.driver.AppleGPU | GPU driver | UNKNOWN |
| AppleWiFi | com.apple.driver.AppleWiFi | WiFi/BT | UNKNOWN |

### IOKit Families (Required)
| Family | Purpose |
|--------|---------|
| IOService | Base service |
| IOResources | Resource management |
| IOMemoryDescriptor | Memory mapping |
| IOInterruptController | Interrupt handling |
| IOTimer | Timer services |
| IOPowerManagement | Power management |
| IOGraphics | Graphics framework |
| IOUSBHost | USB host |
| IONetwork | Network stack |
| IOAudio | Audio framework |
| IOStorage | Storage framework |

---

## Kernel API Changes: 8580 → 8796

*Pending diff analysis — key areas to check:*

| Area | 8580 API | 8796 API | Impact |
|------|----------|----------|--------|
| Platform Expert | | | HIGH |
| Device Tree Parsing | | | HIGH |
| Power Management | | | HIGH |
| Clock/Timer | | | MEDIUM |
| Interrupt Controller | | | HIGH |
| IOKit Matching | | | MEDIUM |
| KEXT Loading | | | LOW |
| Memory Management | | | MEDIUM |
| SMP/Bootstrap | | | HIGH |
| Security/AMFI | | | MEDIUM |

---

## Build Configuration

### Target: ARM64 iPadOS 16 (Simulated)
```bash
# Build command (from XNU source)
make SDKROOT=iphoneos \
     ARCH_CONFIGS=ARM64 \
     KERNEL_CONFIGS=RELEASE \
     BUILD_DST=/build/j81 \
     BUILD_ITERATION=1 \
     TARGET_CONFIGS="J81"
```

### Custom Board Config (Needed)
Create `osfmk/conf/J81.plist` or equivalent:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Platform</key>
    <string>J81</string>
    <key>Architecture</key>
    <string>ARM64</string>
    <key>SoC</key>
    <string>A8X</string>
    <key>MemorySize</key>
    <integer>2147483648</integer>
    <key>BootArgs</key>
    <string>-v</string>
</dict>
</plist>
```

---

## Compatibility Matrix

| Component | iPadOS 15 (8580) | iPadOS 16 (8796) | Compatibility | Action |
|-----------|------------------|------------------|---------------|--------|
| XNU Core | ✅ | ✅ | SAME | Rebuild |
| A8X Platform Code | ✅ | ? | UNKNOWN | Backport if removed |
| J81 Board Code | ✅ | ? | UNKNOWN | Implement |
| PMIC Driver | ✅ | ? | UNKNOWN | Adapt |
| Display Driver | ✅ | ? | UNKNOWN | Adapt |
| Touch Driver | ✅ | ? | UNKNOWN | Adapt |
| Storage Driver | ✅ | ? | UNKNOWN | Adapt |
| SEP Driver | ✅ | ? | UNKNOWN | Test |
| GPU Driver | ✅ | ? | UNKNOWN | Major work |
| WiFi/BT Driver | ✅ | ? | UNKNOWN | Adapt |
| IOKit Framework | ✅ | ✅ | SAME | Rebuild |
| KEXT Loading | ✅ | ✅ | SAME | Rebuild |
| Code Signing | ✅ | ✅ | SAME | Use dev certs |
| AMFI | ✅ | ✅ | SAME | Bypass for dev |

---

## Next Steps

1. Clone XNU at xnu-8796 tag
2. Search for A8X/J81 references in 8796 source
3. Diff 8580 vs 8796 for platform code
4. Document missing pieces
5. Plan backport/implementation strategy

---

*Update after XNU 8796 source analysis.*