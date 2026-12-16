# Simulation-First Development Strategy: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Status:** ACTIVE ARCHITECTURAL DIRECTIVE

---

## Executive Summary

**The physical iPad Air 2 (J81/A8X) is a protected deployment target. It must NOT be used as the primary development or testing environment.**

All development, testing, and validation must happen in simulation/cross-compilation environments first. The physical device will only be touched for final validation after explicit owner approval with documented risk assessment.

---

## Target Device (Protected)

| Property | Value |
|----------|-------|
| Device | iPad Air 2 Wi-Fi |
| Board | J81 |
| SoC | Apple A8X (APL1012 / T7001) |
| Architecture | ARMv8-A (ARM64) |
| CPU | 3× Typhoon @ 1.5 GHz |
| GPU | PowerVR GXA6850 (G13G / T7001) |
| RAM | 2 GB LPDDR3 |
| Current OS | iPadOS 15.8.6 |
| Jailbreak | Dopamine (preserved) |
| Package Managers | Sileo, Zebra |

---

## Simulation Infrastructure Research

### 1. QEMU ARM64 System Emulation

**Status:** INVESTIGATING

**Capabilities:**
- Generic ARM64 (aarch64) system emulation via `qemu-system-aarch64`
- Machine types: `virt`, `raspi3`, `mach-virt`
- CPU models: `cortex-a57`, `cortex-a53`, `max` (host passthrough)
- TCG (Tiny Code Generator) for full system emulation
- KVM acceleration (Linux host only - not available on macOS)

**Limitations for A8X/J81:**
- No A8X/T7001-specific machine model exists in upstream QEMU
- No Typhoon CPU model (cortex-a57 is closest approximation)
- No Apple PMGR, D2207 PMIC, adbe display, SPI3 touch, ANS1 storage models
- No PowerVR G13G GPU emulation
- No Apple DART/IOMMU emulation
- No Apple AIC interrupt controller emulation
- No Apple PMGR power management emulation
- No SEP/Secure Enclave emulation
- No iBoot/BootROM/DFU mode emulation

**Workarounds:**
- Use `virt` machine with `cortex-a57` for generic ARM64 kernel testing
- Implement device tree overlays for J81 memory map
- Mock/stub unavailable hardware interfaces
- Focus on kernel initialization, memory management, ARM64 execution

### 2. QEMU Custom Machine Models

**Status:** RESEARCH NEEDED

**Approach:**
- Extend QEMU with `apple-j81` machine type
- Implement T7001 SoC device models:
  - PMGR (Power Manager) at 0x20e000000
  - AIC (Apple Interrupt Controller) at 0x20e400000
  - D2207 PMIC (I2C 0x3C)
  - adbe Display Controller at 0x20e800000
  - SPI3 Touch at 0x20a08c000
  - UART3 (Bluetooth) at 0x20a0cc000
  - UART5 (Battery HDQ) at 0x20a0e8000
  - USB DWC2 at 0x20c100000
  - ASP/ANS1 Storage at 0x208040000
  - PCIe Controller (WiFi)
  - DART IOMMU
  - GPU (PowerVR G13G) at 0x201000000

**Complexity:** HIGH - Requires deep QEMU internals knowledge

### 3. UTM (macOS QEMU Frontend)

**Status:** AVAILABLE

**Capabilities:**
- macOS-native QEMU wrapper
- ARM64 VM support
- VirtIO devices
- Apple Silicon hypervisor framework acceleration
- Good for userspace testing, limited for kernel development

**Use Case:** Testing ARM64 userspace binaries, filesystem operations, service startup

### 4. LLVM Cross-Compilation

**Status:** CONFIGURED

**Capabilities:**
- `clang -target arm64-apple-ios` for iOS/iPadOS binaries
- `clang -target aarch64-linux-gnu` for Linux ARM64 binaries
- Cross-compilation for XNU kernel (with proper SDK)
- Static analysis via `clang-tidy`, `scan-build`

**Limitations:**
- iOS SDK required for iPadOS binaries (Xcode provides)
- Kernel development needs KDK (Kernel Development Kit) - not publicly available
- No cycle-accurate simulation

### 5. Renode

**Status:** EVALUATING

**Capabilities:**
- Framework for hardware simulation
- Supports ARM Cortex-M/R/A
- Device tree based platform description
- Peripheral simulation (UART, SPI, I2C, GPIO, timers, interrupts)
- GDB integration

**Limitations:**
- No A8X/T7001 platform definition exists
- Would need custom platform definition from ipad-nixos device tree
- More suited for microcontroller/SoC development than application processor

### 6. XNU Kernel Testing Approaches

**Status:** PARTIALLY CONFIGURED

**Approaches:**
1. **QEMU `virt` machine** - Generic ARM64 kernel boot test
2. **XNU unit tests** - Kernel subsystems (locks, memory, scheduling)
3. **Static analysis** - `clang-tidy`, `cppcheck`, `scan-build`
4. **Reproducible builds** - Verify build determinism
5. **Kernel debugger (kdp)** - Remote debugging via serial/gdb stub
6. **KASAN/KCOV** - Memory error detection and coverage (in supported configs)

---

## Layered Test Architecture

### Layer A: Generic ARM64 Execution
**Environment:** QEMU `virt` machine + `cortex-a57` CPU
**Tests:**
- ARM64 instruction execution
- Memory management (MMU, page tables)
- Exception handling (EL1/EL0 transitions)
- Timer/interrupt handling (generic GICv3)
- SMP bring-up (spin-table)
- Locking primitives
- Memory allocation (kmem, kalloc, zalloc)
- Thread scheduling
- Syscall handling

**Limitations:** No J81-specific hardware, no Apple SoC features

### Layer B: A8X-Specific Hardware Modelling
**Environment:** Custom QEMU machine (future) or device-tree validation
**Tests:**
- Device tree parsing for J81
- Memory map validation (2GB DRAM, MMIO regions)
- PMGR register access patterns
- GICv3 interrupt routing
- Timer frequency validation
- CPU topology (3 cores, 1 cluster)
- Cache hierarchy (L1 64KB, L2 2MB, L3 4MB)

**Mocks Required:**
- PMGR power domain control
- D2207 PMIC I2C transactions
- adbe display controller
- SPI3 touch controller
- ANS1 storage protocol
- PCIe/DART enumeration
- PowerVR GPU command submission

### Layer C: Kernel Compatibility and Initialization
**Environment:** QEMU `virt` + device tree overlay
**Tests:**
- XNU 8796 boot with T7001 board config
- Platform expert matching (`apple,j81`, `apple,t7001`)
- apple_a8x.c initialization sequence
- apple_t7001.c CPU platform expert
- IOKit driver matching (stubbed)
- Kernel extension loading (core KEXTs)
- Early userspace handoff (launchd bootstrap)

### Layer D: iPadOS Userspace and Service Compatibility
**Environment:** UTM ARM64 VM + iOS SDK cross-compilation
**Tests:**
- dyld_shared_cache loading
- launchd PID 1 startup
- Essential daemons: notifyd, logd, distnoted, syslogd
- launchctl service management
- Basic binary execution (/bin/ls, /bin/ps, /bin/sh)
- Framework loading (Foundation, CoreFoundation, IOKit)

### Layer E: Boot Configuration and Artifact Validation
**Environment:** Build system + img4tool + custom scripts
**Tests:**
- Kernelcache build (KEXT dependency resolution)
- IMG4 container creation/validation
- Device tree compilation (dtc)
- Boot arguments parsing
- Device tree injection simulation
- Firmware blob cataloging

---

## Simulation Requirements Matrix

| Test Category | Feasible in Simulation | Mock Required | Physical Hardware Required |
|---------------|------------------------|---------------|---------------------------|
| ARM64 instruction execution | ✅ Full | No | No |
| Memory management | ✅ Full | No | No |
| Exception handling | ✅ Full | No | No |
| Generic GICv3 interrupts | ✅ Partial | Yes (AIC) | No |
| Timer (architected) | ✅ Full | No | No |
| SMP bring-up | ✅ Partial | Yes (spin-table) | No |
| Device tree parsing | ✅ Full | No | No |
| PMGR register access | ⚠️ Mocked | Yes | Yes (behavior) |
| D2207 PMIC I2C | ⚠️ Mocked | Yes | Yes (register map) |
| adbe display | ⚠️ Mocked | Yes | Yes (panel timing) |
| SPI3 touch | ⚠️ Mocked | Yes | Yes (ASIC bring-up) |
| ANS1 storage | ⚠️ Mocked | Yes | Yes (RTKit fw) |
| PCIe/DART | ⚠️ Mocked | Yes | Yes (link training) |
| PowerVR GPU | ❌ Stubs only | Yes | Yes (firmware) |
| SEP/Secure Enclave | ❌ Stubs only | Yes | Yes (mailbox) |
| iBoot/DFU/BootROM | ❌ Not simulated | N/A | Yes |
| Power management | ⚠️ Partial mocks | Yes | Yes (sleep/wake) |
| Physical sleep/wake | ❌ No | N/A | Yes |

---

## Mock Strategy

### Hardware Interface Mocks

```c
// Example: PMGR Mock for simulation
struct pmgr_mock {
    uint32_t gates[128];
    uint32_t power_domains[32];
    bool dwi_always_on;
};

static void pmgr_mock_write_gate(int index, uint32_t value) {
    mock->gates[index] = value;
    if (index == 126) mock->dwi_always_on = true; // PS_DWI always-on
}

static uint32_t pmgr_mock_read_gate(int index) {
    return mock->gates[index];
}
```

### Mock vs Real Implementation Tracking

| Interface | Mock Status | Real Implementation Location | Hardware Verified |
|-----------|-------------|------------------------------|-------------------|
| PMGR gates | 🔴 Mock | `pexpert/arm64/apple_a8x.c` | ✅ (ipad-nixos) |
| D2207 PMIC I2C | 🔴 Mock | `drivers/i2c/apple_d2207.c` (planned) | ✅ (ipad-nixos) |
| adbe display | 🔴 Mock | `drivers/gpu/drm/apple/adbe.c` (planned) | ✅ (ipad-nixos) |
| SPI3 touch | 🔴 Mock | `drivers/spi/spi-apple.c` + `apple_z2.c` | ✅ (ipad-nixos) |
| ANS1 storage | 🔴 Mock | `drivers/block/apple_asp.c` (planned) | ✅ (ipad-nixos) |
| PCIe/DART | 🔴 Mock | `drivers/pci/pcie-apple-t7000.c` + `apple-dart.c` | ✅ (ipad-nixos) |
| PowerVR GPU | 🔴 Stub | `drivers/gpu/drm/pvr/pvr_apple.c` (Orchard) | ✅ (ipad-nixos) |
| SEP mailbox | 🔴 Stub | `drivers/sep/apple_sep.c` (planned) | ❌ |
| BootROM/DFU | ❌ N/A | N/A (hardware only) | ✅ (checkm8) |

---

## Physical Device Restrictions (ENFORCED)

**The following actions are PROHIBITED without explicit owner approval:**

1. ❌ Flash any firmware (BootROM, LLB, iBoot, SEP, kernelcache)
2. ❌ Modify NAND partitions or filesystem
3. ❌ Install experimental kernels on physical device
4. ❌ Change persistent boot components (NVRAM, boot-args, iBoot env)
5. ❌ Execute experimental power-management operations (sleep/wake, cluster power)
6. ❌ Modify iBoot environment variables on device
7. ❌ Disable security protections (AMFI, SIP, SEP)
8. ❌ Modify existing Dopamine jailbreak installation
9. ❌ Use `irecovery`, `futurerestore`, `idevicerestore` on device
10. ❌ Any `dd` or partition manipulation on `/dev/disk*`

**Approval Process:**
1. Documented risk assessment for each proposed physical test
2. Explicit owner approval in writing
3. Rollback plan documented and tested in simulation
4. Physical test supervised by owner

---

## Continuous Execution Workflow

**Simulation-First Development Loop:**

```
┌─────────────────────────────────────┐
│  1. Write / Modify Code             │
│     (kernel, drivers, build, docs)  │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  2. Cross-Compile (LLVM/Xcode)      │
│     Verify build succeeds           │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  3. Static Analysis                 │
│     clang-tidy, scan-build, cppcheck│
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  4. Unit Tests (Generic ARM64)      │
│     QEMU virt machine               │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  5. Integration Tests (J81 DT)      │
│     QEMU + device tree overlay      │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  6. Mock Validation                 │
│     Verify mock behavior matches    │
│     ipad-nixos hardware data        │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  7. Commit & Push                   │
│     Verified progress only          │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  8. Documentation Update            │
│     What's simulated / mocked /     │
│     real / unverified               │
└─────────────────────────────────────┘
```

---

## Documentation Requirements

Every commit must update `SIMULATION_STATUS.md` with:

| Field | Description |
|-------|-------------|
| **Component** | Name of subsystem/driver |
| **Simulation Status** | Full / Partial / Mocked / Stubbed / Unsimulated |
| **Test Environment** | QEMU virt / QEMU custom / UTM / Static analysis / Cross-compile |
| **Mocks Used** | List of mocked interfaces |
| **Hardware Verified** | Yes/No - reference to ipad-nixos data |
| **Physical Hardware Required** | Yes/No - for final validation |
| **Limitations** | Known gaps in simulation fidelity |

---

## Success Criteria

1. ✅ **Repeatable simulation environment** - `make test` runs full test suite in CI
2. ✅ **Reproducible builds** - `make SDKROOT=iphoneos ARCH_CONFIGS=ARM64 KERNEL_CONFIGS=RELEASE CURRENT_MACHINE_CONFIG=T7001` produces identical output
3. ✅ **Automated kernel boot test** - QEMU boots XNU 8796 with T7001 config to userspace
4. ✅ **Device tree validation** - `dtc` + `dtbschema` pass for J81 device tree
5. ✅ **Mock behavioral equivalence** - Mocks match ipad-nixos register behavior
6. ✅ **Static analysis clean** - Zero warnings from `scan-build` on kernel code
7. ✅ **Documentation complete** - `SIMULATION_STATUS.md` covers all components

---

## Next Immediate Actions

1. **Set up QEMU test infrastructure** - `qemu-system-aarch64 -M virt -cpu cortex-a57 -kernel ...`
2. **Create J81 device tree overlay for QEMU `virt` machine**
3. **Implement PMGR mock for simulation**
4. **Add `make test` target to XNU build system**
5. **Create `SIMULATION_STATUS.md` with initial component matrix**
6. **Set up GitHub Actions CI for cross-compilation and static analysis**

---

*This document supersedes previous development approach. All future work follows simulation-first methodology.*