# Kernel Compatibility: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Status:** UPDATED — XNU 8796 analyzed, A8X/T7001 support REMOVED

---

## XNU Version Mapping

| iOS/iPadOS Version | XNU Version | Darwin Version | J81 Support |
|--------------------|-------------|----------------|-------------|
| iPadOS 15.8.6 | xnu-8580 | 21.6.0 | YES (Official) |
| iPadOS 16.0 | xnu-8796 | 22.0.0 | NO (Never released) |
| iPadOS 16.x | xnu-8796.x | 22.x.x | NO |

---

## CRITICAL FINDING: XNU 8796 Has NO A8X/T7001 Board Config

### XNU 8796 Supported ARM64 Machine Configs (from MakeInc.def)
```
SUPPORTED_ARM64_MACHINE_CONFIGS = BCM2837 T6000 T8101 T8103 VMAPPLE
```

| Config | SoC | Device |
|--------|-----|--------|
| BCM2837 | Broadcom | Raspberry Pi 3 |
| T6000 | A14 | iPhone 12 / iPad Air 4 |
| T8101 | A14 | iPhone 12 Pro |
| T8103 | M1 | Mac |
| VMAPPLE | Virtual | Apple Silicon VM |

**T7001 (A8X) is NOT in the list!** This means XNU 8796 has NO native support for iPad Air 2.

### XNU 8580 (iPadOS 15) Had A8X Support
- `osfmk/arm64/apple_a8x.c` — A8X platform initialization
- `osfmk/arm/arm_procs.h` — Typhoon CPU definition
- `osfmk/arm64/sleh.c` — `#define CPU_NAME "Typhoon"`
- Board config would have been `ARM64_BOARD_CONFIG_T7000` or similar

---

## A8X Platform Code in XNU 8580 (Must Backport)

### Key Files to Backport from XNU 8580

| File | Purpose | Action |
|------|---------|--------|
| `osfmk/arm64/apple_a8x.c` | A8X platform initialization | BACKPORT REQUIRED |
| `osfmk/arm/arm_procs.h` | CPU definitions (Typhoon) | BACKPORT REQUIRED |
| `osfmk/arm64/sleh.c` | Typhoon CPU name, interrupt handling | BACKPORT REQUIRED |
| `osfmk/arm64/pmap.c` | Page map / MMU setup | Likely compatible |
| `osfmk/mach/a8x_machdep.c` | Machine-dependent functions | BACKPORT REQUIRED |
| `osfmk/kern/clock.c` | Clock/Timer initialization | Check compatibility |
| `pexpert/pexpert/arm64/board_config.h` | T7001 board config | CREATE NEW |

### A8X CPU Definition (from XNU 8580 `osfmk/arm/arm_procs.h`)
```c
// Typhoon CPU (A8X)
#define CPU_TYPE_ARM_TYPHOON    0x0200  // Example - verify from 8580
#define CPU_SUBTYPE_ARM_TYPHOON 0x0001  // Example - verify from 8580
```

---

## Platform Expert Matching (IOPlatformExpert)

### J81 Board Identification
```cpp
// Expected compatible strings for J81 (from ipad-nixos device tree)
"apple,j81"
"apple,t7001"
"arm64"
```

### Platform Match Logic
1. Device tree `compatible` property matched against `IOPlatformExpert` subclasses
2. `IOPlatformExpertARM64` → `AppleARMPlatformExpert` → J81-specific subclass
3. Platform expert initializes: clocks, power, interrupts, timers, consoles

---

## Kernel Configuration for J81 (T7001)

### Required Board Config (NEW - must create)
```c
// pexpert/pexpert/arm64/board_config.h - ADD NEW SECTION
#ifdef ARM64_BOARD_CONFIG_T7001
#include <pexpert/arm64/T7001.h>

#define MAX_L2_CLINE                   6
#define MAX_CPUS                       3
#define MAX_CPU_CLUSTERS               1
#define MAX_CPU_CLUSTER_PHY_ID         1

#define PMAP_CS                        1
#define PMAP_CS_ENABLE                 1
#define XNU_MONITOR                    1
#define __ARM_42BIT_PA_SPACE__         1
#define USE_APPLEARMSMP                1
#endif  /* ARM64_BOARD_CONFIG_T7001 */
```

### T7001.h (NEW - must create based on ipad-nixos)
```c
// pexpert/pexpert/arm64/T7001.h
#ifndef _PEXPERT_ARM64_T7001_H
#define _PEXPERT_ARM64_T7001_H

#define T7001 1

// A8X / T7001 SoC
#define CPU_TYPHOON 1
#define SOC_A8X 1

// GICv3 interrupt controller
#define HAS_GIC_V3 1

// PMGR base
#define PMGR_BASE 0x20e000000

// GPU (PowerVR G13G / T7001)
#define GPU_BASE 0x201000000
#define GPU_RGX_OFFSET 0x00000000
#define GPU_FENDER_OFFSET 0x00e00000
#define GPU_PMGR_OFFSET 0x00e00000  // actually 0x20e000000 is separate
#define GPU_BRIDGES_OFFSET 0x00f00000

// PMIC D2207
#define PMIC_I2C_ADDR 0x3C

// SPI3 Touch
#define SPI3_BASE 0x20a08c000
#define SPI3_IRQ 155

// UART3 Bluetooth
#define UART3_BASE 0x20a0cc000

// UART5 HDQ Battery
#define UART5_BASE 0x20a0e8000

// USB DWC2
#define USB_BASE 0x20c100000

// ASP/ANS1 Storage
#define ASP_BASE 0x208040000

// PCIe (WiFi BCM4350)
#define PCIE_BASE 0x...  // from ADT

#endif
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

### Platform KEXTs (J81 Specific - from ipad-nixos driver list)
| KEXT | Bundle ID | Purpose | Priority |
|------|-----------|---------|----------|
| AppleT7001Platform | com.apple.driver.AppleT7001Platform | T7001 SoC support | CRITICAL |
| AppleJ81Platform | com.apple.driver.AppleJ81Platform | J81 board support | CRITICAL |
| AppleD2207PMU | com.apple.driver.AppleD2207PMU | PMIC D2207 | CRITICAL |
| AppleT7001Display | com.apple.driver.AppleT7001Display | adbe display driver | CRITICAL |
| AppleS5L8960XSPI | com.apple.driver.AppleS5L8960XSPI | SPI3 controller | CRITICAL |
| AppleZ2Touch | com.apple.driver.AppleZ2Touch | Touch screen | CRITICAL |
| AppleASP | com.apple.driver.AppleASP | ANS1 storage | CRITICAL |
| AppleT7001PCIe | com.apple.driver.AppleT7001PCIe | PCIe controller (WiFi) | HIGH |
| AppleBCM4350WiFi | com.apple.driver.AppleBCM4350WiFi | brcmfmac driver | HIGH |
| AppleT7001UART | com.apple.driver.AppleT7001UART | UART3/5 driver | HIGH |
| AppleSEP | com.apple.driver.AppleSEP | Secure Enclave | HIGH |
| AppleT7001GPU | com.apple.driver.AppleT7001GPU | pvr_apple kernel portion | HIGH |
| AppleDWC2 | com.apple.driver.AppleDWC2 | USB OTG | MEDIUM |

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

*Based on XNU 8796 analysis and ios-sweet patches*

| Area | 8580 API | 8796 API | Impact | Mitigation |
|------|----------|----------|--------|------------|
| Platform Expert | Standard | Standard | LOW | Reuse |
| Device Tree Parsing | Standard | Standard | LOW | Reuse |
| Power Management | PMGR v1 | PMGR v2? | HIGH | Backport apple_a8x.c PMGR calls |
| Clock/Timer | Standard | Standard | MEDIUM | Check timer init |
| Interrupt Controller | GICv3 | GICv3 | MEDIUM | Verify AIC mapping |
| IOKit Matching | Standard | Standard | LOW | Reuse |
| KEXT Loading | Standard | Standard | LOW | Reuse |
| Memory Management | Standard | Standard | MEDIUM | Check pmap changes |
| SMP/Bootstrap | AppleARMSMP | AppleARMSMP | HIGH | Backport AppleARMSMP.c |
| Security/AMFI | Standard | Stricter | MEDIUM | Dev bypass |

---

## Build Configuration

### Target: ARM64 iPadOS 16 (T7001/J81)
```bash
# Build command (from XNU source)
make SDKROOT=iphoneos \
     ARCH_CONFIGS=ARM64 \
     KERNEL_CONFIGS=RELEASE \
     BUILD_DST=/build/j81 \
     BUILD_ITERATION=1 \
     CURRENT_MACHINE_CONFIG=T7001
```

### Required MakeInc.def Addition
```makefile
# In SUPPORTED_ARM64_MACHINE_CONFIGS:
SUPPORTED_ARM64_MACHINE_CONFIGS = BCM2837 T6000 T8101 T8103 VMAPPLE T7001

# Machine flags:
MACHINE_FLAGS_ARM64_T7001 = -DARM64_BOARD_CONFIG_T7001 -mcpu=cortex-a57
```

---

## Compatibility Matrix

| Component | iPadOS 15 (8580) | iPadOS 16 (8796) | Compatibility | Action |
|-----------|------------------|------------------|---------------|--------|
| XNU Core | ✅ | ✅ | SAME | Rebuild |
| A8X Platform Code | ✅ | ❌ REMOVED | BROKEN | Backport from 8580 |
| J81 Board Code | ✅ | ❌ NEVER EXISTED | BROKEN | Implement new |
| PMIC Driver (D2207) | ✅ | ? | UNKNOWN | Adapt from 8580 + ipad-nixos |
| Display Driver (adbe) | ✅ | ? | UNKNOWN | Port from Orchard/Linux |
| Touch Driver (SPI3/Z2) | ✅ | ? | UNKNOWN | Port from Linux |
| Storage Driver (ASP) | ✅ | ? | UNKNOWN | Port from Linux ans1 |
| SEP Driver | ✅ | ? | UNKNOWN | Test with 8580 SEP |
| GPU Driver (pvr_apple) | ✅ | ? | UNKNOWN | Port Orchard's kernel portion |
| WiFi/BT Driver (brcmfmac) | ✅ | ? | UNKNOWN | Port Linux driver |
| IOKit Framework | ✅ | ✅ | SAME | Rebuild |
| KEXT Loading | ✅ | ✅ | SAME | Rebuild |
| Code Signing | ✅ | ✅ | SAME | Use dev certs |
| AMFI | ✅ | ✅ | SAME | Bypass for dev |

---

## Next Steps (Priority Order)

1. **Create T7001 board config** in `pexpert/pexpert/arm64/board_config.h` and `T7001.h`
2. **Backport `apple_a8x.c`** from XNU 8580 to 8796
3. **Backport `arm_procs.h`** Typhoon CPU definition
4. **Backport `sleh.c`** interrupt handling for Typhoon
5. **Add T7001 to MakeInc.def** SUPPORTED_ARM64_MACHINE_CONFIGS
6. **Create J81 device tree** based on ipad-nixos hardware-verified data
7. **Build test kernel** with T7001 config
8. **Port drivers** in priority order: PMIC → Display → Touch → Storage → WiFi/BT → GPU

---

*Updated after XNU 8796 source analysis showing A8X support removed.*