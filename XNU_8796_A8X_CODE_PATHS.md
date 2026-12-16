# A8X/T7001 Code Paths in XNU 8796

**Last Updated:** 2026-12-16  
**Status:** Analysis complete — XNU 8796 has NO native T7001/A8X support

---

## Executive Summary

XNU 8796 (iPadOS 16 kernel) has **completely removed** A8X/T7001 support that existed in XNU 8580 (iPadOS 15). The following files in XNU 8796 contain **zero** A8X-specific code paths — they must be backported or implemented from scratch.

---

## Files Requiring A8X/T7001 Implementation

### 1. Board Configuration (NEW — Not Present)

| File | Status | Action |
|------|--------|--------|
| `pexpert/pexpert/arm64/board_config.h` | ❌ MISSING T7001 section | Add `#ifdef ARM64_BOARD_CONFIG_T7001` block |
| `pexpert/pexpert/arm64/T7001.h` | ❌ NOT EXIST | Create new from ipad-nixos data |
| `makedefs/MakeInc.def` | ❌ MISSING | Add T7001 to `SUPPORTED_ARM64_MACHINE_CONFIGS` |

**Reference:** ios-sweet patch 0004 adds SWEET config as template.

---

### 2. Platform Initialization

| File | 8580 Status | 8796 Status | Action |
|------|-------------|-------------|--------|
| `osfmk/arm64/apple_a8x.c` | ✅ EXISTS | ❌ REMOVED | **BACKPORT REQUIRED** (created from ipad-nixos) |
| `osfmk/arm/arm_procs.h` | ✅ EXISTS (Typhoon) | ❌ NOT IN 8796 | Backport Typhoon CPU definition |
| `osfmk/arm64/sleh.c` | ✅ EXISTS | ⚠️ PARTIAL | Check for `APPLETYPHOON` conditionals |

**Current:** We created `osfmk/arm64/apple_a8x.c` from ipad-nixos data.

---

### 3. CPU / Cache / Topology

| File | A8X Code Paths | Action |
|------|----------------|--------|
| `osfmk/arm/cpuid.c` | `CPU_PART_TYPHOON` (0x2), `CPU_PART_TYPHOON_CAPRI` (0x3) | ✅ PRESENT in 8796 |
| `osfmk/arm64/cpu.c` | `APPLETYPHOON` conditionals for WFI | ✅ PRESENT in 8796 |
| `osfmk/arm64/proc_reg.h` | `APPLETYPHOON` cache line defines | ✅ PRESENT in 8796 |
| `osfmk/mach/machine.h` | `CPUFAMILY_ARM_TYPHOON` (0x2c91a47e) | ✅ PRESENT in 8796 |
| `pexpert/pexpert/arm64/apple_arm64_common.h` | `APPLETYPHOON` checks | ✅ PRESENT in 8796 |
| `pexpert/pexpert/arm64/apple_arm64_regs.h` | `APPLETYPHOON` register defines | ✅ PRESENT in 8796 |

**Good news:** Core Typhoon CPU identification is still in XNU 8796!

---

### 4. Interrupt Handling (GICv3 / AIC)

| File | A8X Code Paths | Action |
|------|----------------|--------|
| `osfmk/arm64/sleh.c` | `APPLETYPHOON` interrupt handling | ⚠️ Check conditionals |
| `pexpert/arm/pe_fiq.c` | FIQ setup for Apple GIC | ⚠️ Check conditionals |

**Reference:** ios-sweet patch 0004 shows `sleh.c` and `pe_fiq.c` modifications for SWEET.

---

### 5. Platform Expert / IOKit

| File | A8X Code Paths | Action |
|------|----------------|--------|
| `iokit/Kernel/arm/AppleARMSMP.cpp` | SMP init for Apple ARM | ✅ PRESENT (generic) |
| `iokit/conf/files.arm64` | Platform expert registration | Need T7001 entry |
| `iokit/KernelConfigTables.cpp` | Platform matching | Need T7001 entry |

**Reference:** ios-sweet patch 0016 shows pattern for device-tree platform expert.

---

### 6. Power Management (PMGR)

| File | A8X Code Paths | Action |
|------|----------------|--------|
| `osfmk/arm64/pmgr_mock.c` | **OUR MOCK** | ✅ Created for simulation |
| `osfmk/arm64/pmgr_mock.h` | **OUR MOCK** | ✅ Created for simulation |

**Note:** Real PMGR driver needs backport from 8580 + ipad-nixos data.

---

### 7. Startup / Early Boot

| File | A8X Code Paths | Action |
|------|----------------|--------|
| `osfmk/arm64/start.s` | `VMAPPLE` exception; add T7001 | Add `|| defined(T7001)` |
| `pexpert/arm/pe_start.c` | Early platform init | Check for T7001 |

**Reference:** ios-sweet patch 0004 modifies `start.s` for SWEET.

---

## ios-sweet Patch Reference for T7001 Implementation

### Pattern: Adding a New Machine Config (from 0004-sweet-machine-config.patch)

1. **makedefs/MakeInc.def:**
   ```makefile
   SUPPORTED_ARM64_MACHINE_CONFIGS = ... T7001
   MACHINE_FLAGS_ARM64_T7001 = -DARM64_BOARD_CONFIG_T7001 -mcpu=cortex-a57
   ```

2. **pexpert/pexpert/arm64/board_config.h:**
   ```c
   #ifdef ARM64_BOARD_CONFIG_T7001
   #include <pexpert/arm64/T7001.h>
   #define MAX_L2_CLINE    6
   #define MAX_CPUS        3
   #define MAX_CPU_CLUSTERS 1
   #endif
   ```

3. **pexpert/pexpert/arm64/T7001.h:** (NEW FILE)
   - See our created version at `pexpert/pexpert/arm64/T7001.h`

4. **osfmk/arm64/proc_reg.h:**
   ```c
   #elif defined(T7001)
   #define MMU_I_CLINE 6
   #define MMU_CLINE   6
   ```

5. **osfmk/arm64/start.s:**
   ```assembly
   #if !VMAPPLE && !defined(T7001)
   ```

6. **pexpert/arm/pe_fiq.c & osfmk/arm64/sleh.c:** Add T7001 GICv3/AIC init

---

## Missing A8X Drivers (From ipad-nixos & KERNEL_COMPATIBILITY.md)

| Driver | Priority | Source | Notes |
|--------|----------|--------|-------|
| AppleT7001Platform | CRITICAL | New | Board platform expert |
| AppleJ81Platform | CRITICAL | New | J81 board support |
| AppleD2207PMU | CRITICAL | 8580 + ipad-nixos | PMIC I2C 0x3C |
| AppleT7001Display | CRITICAL | Orchard/Linux | adbe display controller |
| AppleS5L8960XSPI | CRITICAL | Linux | SPI3 touch controller |
| AppleZ2Touch | CRITICAL | Linux | Touch screen ASIC |
| AppleASP | CRITICAL | Linux ans1 | ANS1 storage |
| AppleT7001PCIe | HIGH | Linux | PCIe for WiFi |
| AppleBCM4350WiFi | HIGH | Linux brcmfmac | WiFi firmware from ADT |
| AppleT7001UART | HIGH | New | UART3 (BT), UART5 (HDQ) |
| AppleSEP | HIGH | 8580 | Secure Enclave mailbox |
| AppleT7001GPU | HIGH | Orchard pvr_apple | PowerVR G13G kernel portion |
| AppleDWC2 | MEDIUM | Linux | USB OTG |

---

## Build Configuration for T7001

```bash
make SDKROOT=iphoneos \
     ARCH_CONFIGS=ARM64 \
     KERNEL_CONFIGS=RELEASE \
     BUILD_DST=/build/j81 \
     BUILD_ITERATION=1 \
     CURRENT_MACHINE_CONFIG=T7001
```

---

## Verification Checklist

- [ ] T7001 added to `SUPPORTED_ARM64_MACHINE_CONFIGS` in MakeInc.def
- [ ] `ARM64_BOARD_CONFIG_T7001` section in board_config.h
- [ ] `pexpert/pexpert/arm64/T7001.h` created with all register bases
- [ ] `osfmk/arm64/apple_a8x.c` backported (DONE — our version)
- [ ] `proc_reg.h` has T7001 cache line defines
- [ ] `start.s` has T7001 exception
- [ ] `sleh.c` has T7001 interrupt handling
- [ ] `pe_fiq.c` has T7001 FIQ setup
- [ ] IOKit platform expert for T7001/J81
- [ ] KernelConfigTables.cpp has J81 platform match
- [ ] All driver stubs created

---

## Next Steps

1. **Apply ios-sweet pattern** to add T7001 to all build system files
2. **Complete apple_a8x.c** with real PMGR register operations (currently stubs)
3. **Create IOKit platform expert** `AppleT7001Platform` / `AppleJ81Platform`
4. **Implement driver stubs** for PMIC, Display, Touch, Storage
5. **Test build** once Xcode + iOS SDK available

---

*Analysis based on XNU 8796.141.3 source, ios-sweet patches, ipad-nixos hardware data.*