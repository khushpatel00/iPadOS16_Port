# Engineering Task Queue: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Current Phase:** 1 — Hardware Reconnaissance & Environment Setup  
**Active Task:** T-001 through T-015

---

## Task Format
```
T-XXX | Phase N | [STATUS] | Description
      | Dependencies: T-XXX
      | Evidence: CLASSIFICATION
      | Notes: ...
```

## Phase 1: Hardware Reconnaissance & Environment Setup

### T-001 | Phase 1 | [IN_PROGRESS] | Initialize git repository and create base documentation
- Dependencies: None
- Evidence: VERIFIED
- Notes: Git repo initialized at /Users/khushcodes/Documents/IPAD. README.md, PROJECT_ROADMAP.md created.

### T-002 | Phase 1 | [IN_PROGRESS] | Create TASK_QUEUE.md (this file)
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: This file.

### T-003 | Phase 1 | [PENDING] | Create HARDWARE_RECONNAISSANCE.md with A8X/J81 specifications
- Dependencies: T-001
- Evidence: UNKNOWN
- Notes: Need authoritative A8X specs: CPU cores, cache, GPU, PMIC, memory map, peripherals.

### T-004 | Phase 1 | [PENDING] | Create DEVELOPMENT_ENVIRONMENT.md with build toolchain documentation
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: macOS 27.2.1, Xcode, clang, ld, make, cmake, python3, git verified. Need ARM64 cross-compile setup.

### T-005 | Phase 1 | [PENDING] | Create ENGINEERING_LOG.md for chronological logging
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Empty log file with header structure.

### T-006 | Phase 1 | [PENDING] | Create TEST_RESULTS.md for test tracking
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Empty results file with structure.

### T-007 | Phase 1 | [PENDING] | Create RISKS_AND_BLOCKERS.md with initial risk register
- Dependencies: T-001
- Evidence: LIKELY
- Notes: Seed with high-level risks from PROJECT_ROADMAP.md.

### T-008 | Phase 1 | [PENDING] | Clone palera1n/palera1n repository
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Target: /research/palera1n. Primary checkm8/PongoOS integration reference.

### T-009 | Phase 1 | [PENDING] | Clone mattonik/ipad-nixos repository
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Target: /research/ipad-nixos. Device trees, hardware init for iPad.

### T-010 | Phase 1 | [PENDING] | Clone OrchardLinux/omarchy-a repository
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Target: /research/omarchy-a. Apple Silicon Linux boot reference.

### T-011 | Phase 1 | [PENDING] | Clone apple-oss-distributions/xnu repository
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Target: /research/xnu. Check out xnu-8796 tag for iPadOS 16 kernel.

### T-012 | Phase 1 | [PENDING] | Clone dipa-studio/ios-sweet repository
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Target: /research/ios-sweet. iOS research toolkit.

### T-013 | Phase 1 | [PENDING] | Download and index ipadlinux.org documentation
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Target: /research/ipadlinux-docs. Community hardware docs.

### T-014 | Phase 1 | [PENDING] | Set up ARM64 cross-compilation toolchain for XNU
- Dependencies: T-004, T-011
- Evidence: UNKNOWN
- Notes: Need xnu build dependencies: dtc, img4tool, kmodsign, etc. Test build xnu-8796 ARM64.

### T-015 | Phase 1 | [PENDING] | Extract J81 device tree from iPadOS 15.8.6 IPSW (reference)
- Dependencies: T-011
- Evidence: UNKNOWN
- Notes: Need IPSW for iPad Air 2 WiFi (iPad5,3) iPadOS 15.8.6. Use dtc to decompile.

---

## Phase 2: A8X / J81 Architecture Deep Dive

### T-016 | Phase 2 | [PENDING] | Document A8X CPU: Typhoon core topology, cache hierarchy, PMU
- Dependencies: T-003, T-008, T-009, T-011
- Evidence: UNKNOWN

### T-017 | Phase 2 | [PENDING] | Document A8X GPU: PowerVR G13G (Series 6XT) register map
- Dependencies: T-003, T-008, T-009, T-011
- Evidence: UNKNOWN

### T-018 | Phase 2 | [PENDING] | Enumerate J81 board peripherals from device tree
- Dependencies: T-003, T-015
- Evidence: UNKNOWN

### T-019 | Phase 2 | [PENDING] | Map J81 memory regions: RAM, I/O, firmware, bootloader
- Dependencies: T-003, T-015
- Evidence: UNKNOWN

### T-020 | Phase 2 | [PENDING] | Identify Secure Enclave (SEP) integration on J81
- Dependencies: T-003, T-008, T-015
- Evidence: UNKNOWN

### T-021 | Phase 2 | [PENDING] | Cross-reference XNU 8580 (iPadOS 15) A8X platform code
- Dependencies: T-011
- Evidence: UNKNOWN
- Notes: osfmk/arm64/apple_a8x.c, osfmk/arm/arm_procs.h

---

## Phase 3: BootROM & iBoot Research

### T-022 | Phase 3 | [PENDING] | Confirm checkm8 applicability to A8X J81 BootROM
- Dependencies: T-008, T-016
- Evidence: UNKNOWN
- Notes: CRITICAL BLOCKER if not vulnerable.

### T-023 | Phase 3 | [PENDING] | Analyze iBoot-8796 (iPadOS 16) vs iBoot-8580 (iPadOS 15) for J81
- Dependencies: T-008, T-011
- Evidence: UNKNOWN
- Notes: Need iBoot binaries from IPSW.

### T-024 | Phase 3 | [PENDING] | Document iBoot environment variables for J81
- Dependencies: T-023
- Evidence: UNKNOWN

### T-025 | Phase 3 | [PENDING] | Research iBoot device tree injection mechanism
- Dependencies: T-023
- Evidence: UNKNOWN

### T-026 | Phase 3 | [PENDING] | Map full secure boot chain: BootROM → LLB → iBoot → XNU
- Dependencies: T-022, T-023
- Evidence: UNKNOWN

---

## Phase 4: checkm8 & PongoOS Integration

### T-027 | Phase 4 | [PENDING] | Build checkm8 exploit for A8X J81
- Dependencies: T-008, T-022
- Evidence: UNKNOWN

### T-028 | Phase 4 | [PENDING] | Build PongoOS with A8X/J81 support
- Dependencies: T-008, T-027
- Evidence: UNKNOWN

### T-029 | Phase 4 | [PENDING] | Test PongoOS boot on device (requires owner approval)
- Dependencies: T-028
- Evidence: UNKNOWN
- Notes: SAFETY: Explicit owner-approved test procedure required.

### T-030 | Phase 4 | [PENDING] | Implement PongoOS → XNU handoff protocol
- Dependencies: T-028, T-011
- Evidence: UNKNOWN

### T-031 | Phase 4 | [PENDING] | Validate USB DFU mode interaction
- Dependencies: T-027
- Evidence: UNKNOWN

---

## Phase 5: m1n1 & Existing A8X Boot Research

### T-032 | Phase 5 | [PENDING] | Analyze m1n1 bootloader for A8X-applicable concepts
- Dependencies: T-010
- Evidence: UNKNOWN

### T-033 | Phase 5 | [PENDING] | Extract reusable device tree fragments from ipad-nixos
- Dependencies: T-009, T-018
- Evidence: UNKNOWN

### T-034 | Phase 5 | [PENDING] | Document hardware initialization sequences from Linux boot
- Dependencies: T-009, T-010
- Evidence: UNKNOWN

### T-035 | Phase 5 | [PENDING] | Identify gaps between Linux init and XNU init requirements
- Dependencies: T-032, T-033, T-034
- Evidence: UNKNOWN

---

## Phase 6: XNU 8796 / iPadOS 16 Kernel Investigation

### T-036 | Phase 6 | [PENDING] | Build XNU 8796 for ARM64 (test build)
- Dependencies: T-011, T-014
- Evidence: UNKNOWN

### T-037 | Phase 6 | [PENDING] | Locate and document A8X-specific code paths in XNU 8796
- Dependencies: T-011, T-036
- Evidence: UNKNOWN

### T-038 | Phase 6 | [PENDING] | Diff XNU 8580 → 8796 for A8X/J81 relevant changes
- Dependencies: T-011
- Evidence: UNKNOWN

### T-039 | Phase 6 | [PENDING] | Deconstruct J81 kernelcache from iPadOS 16 IPSW
- Dependencies: T-011
- Evidence: UNKNOWN
- Notes: Need iPadOS 16 IPSW for iPad5,3 (J81). May not exist — iPad Air 2 max is iPadOS 15.

### T-040 | Phase 6 | [PENDING] | Build KEXT dependency graph for J81 boot
- Dependencies: T-037, T-039
- Evidence: UNKNOWN

---

## Phase 7: Device Tree Compatibility

### T-041 | Phase 7 | [PENDING] | Extract device tree from iPadOS 15 J81 IPSW
- Dependencies: T-015
- Evidence: UNKNOWN

### T-042 | Phase 7 | [PENDING] | Create compatible device tree for XNU 8796 on J81
- Dependencies: T-037, T-041
- Evidence: UNKNOWN

### T-043 | Phase 7 | [PENDING] | Validate device tree compiles to dtb without errors
- Dependencies: T-042
- Evidence: UNKNOWN

### T-044 | Phase 7 | [PENDING] | Test device tree parsing in XNU 8796 (QEMU/emulation)
- Dependencies: T-036, T-043
- Evidence: UNKNOWN

---

## Phase 8: Firmware & Security Component Compatibility

### T-045 | Phase 8 | [PENDING] | Inventory firmware blobs required by J81
- Dependencies: T-015, T-018
- Evidence: UNKNOWN

### T-046 | Phase 8 | [PENDING] | Analyze iPadOS 16 firmware versions vs iPadOS 15
- Dependencies: T-045
- Evidence: UNKNOWN
- Notes: iPadOS 16 IPSW for J81 likely doesn't exist — use iPadOS 15 blobs.

### T-047 | Phase 8 | [PENDING] | Document firmware loading mechanism in XNU IOKit
- Dependencies: T-037
- Evidence: UNKNOWN

### T-048 | Phase 8 | [PENDING] | Test iPadOS 15 firmware compatibility with XNU 8796
- Dependencies: T-036, T-046
- Evidence: UNKNOWN

---

## Phase 9: Kernel Adaptation & Build

### T-049 | Phase 9 | [PENDING] | Create J81 platform configuration for XNU 8796
- Dependencies: T-037, T-042
- Evidence: UNKNOWN

### T-050 | Phase 9 | [PENDING] | Implement missing A8X/J81 platform code
- Dependencies: T-049
- Evidence: UNKNOWN

### T-051 | Phase 9 | [PENDING] | Adapt PMIC driver for J81 power management
- Dependencies: T-049
- Evidence: UNKNOWN

### T-052 | Phase 9 | [PENDING] | Implement display controller driver (DPHY/DP)
- Dependencies: T-049
- Evidence: UNKNOWN

### T-053 | Phase 9 | [PENDING] | Implement touch controller driver
- Dependencies: T-049
- Evidence: UNKNOWN

### T-054 | Phase 9 | [PENDING] | Implement storage controller (NVMe/NAND)
- Dependencies: T-049
- Evidence: UNKNOWN

### T-055 | Phase 9 | [PENDING] | Build bootable kernelcache for J81
- Dependencies: T-049, T-050, T-051, T-052, T-053, T-054
- Evidence: UNKNOWN

---

## Phase 10: Hardware Driver Porting

### T-056 | Phase 10 | [PENDING] | WiFi/Bluetooth driver (Broadcom/Apple)
- Dependencies: T-055
- Evidence: UNKNOWN

### T-057 | Phase 10 | [PENDING] | GPU driver (PowerVR G13G) — kernel portion
- Dependencies: T-055
- Evidence: UNKNOWN

### T-058 | Phase 10 | [PENDING] | Audio driver (CODEC, DSP)
- Dependencies: T-055
- Evidence: UNKNOWN

### T-059 | Phase 10 | [PENDING] | Camera driver (ISP)
- Dependencies: T-055
- Evidence: UNKNOWN

### T-060 | Phase 10 | [PENDING] | Sensors driver (accel, gyro, proximity, ALS)
- Dependencies: T-055
- Evidence: UNKNOWN

### T-061 | Phase 10 | [PENDING] | USB/PD driver
- Dependencies: T-055
- Evidence: UNKNOWN

### T-062 | Phase 10 | [PENDING] | Secure Enclave (SEP) driver
- Dependencies: T-055, T-020
- Evidence: UNKNOWN

---

## Phase 11: Userspace Compatibility Layer

### T-063 | Phase 11 | [PENDING] | Analyze dyld_shared_cache for iPadOS 16 ARM64
- Dependencies: T-039
- Evidence: UNKNOWN

### T-064 | Phase 11 | [PENDING] | Research dyld cache generation for custom kernelcache
- Dependencies: T-063
- Evidence: UNKNOWN

### T-065 | Phase 11 | [PENDING] | Validate userspace binary compatibility with adapted kernel
- Dependencies: T-055, T-063
- Evidence: UNKNOWN

### T-066 | Phase 11 | [PENDING] | Test launchd bootstrap
- Dependencies: T-065
- Evidence: UNKNOWN

---

## Phase 12: launchd & Essential System Services

### T-067 | Phase 12 | [PENDING] | Configure launchd.plist for J81
- Dependencies: T-066
- Evidence: UNKNOWN

### T-068 | Phase 12 | [PENDING] | Start essential daemons: notifyd, logd, distnoted, syslogd
- Dependencies: T-067
- Evidence: UNKNOWN

### T-069 | Phase 12 | [PENDING] | Validate launchd job management
- Dependencies: T-068
- Evidence: UNKNOWN

### T-070 | Phase 12 | [PENDING] | Test launchctl operations
- Dependencies: T-069
- Evidence: UNKNOWN

---

## Phase 13: SpringBoard Integration

### T-071 | Phase 13 | [PENDING] | Analyze SpringBoard dependencies
- Dependencies: T-070
- Evidence: UNKNOWN

### T-072 | Phase 13 | [PENDING] | Adapt BackBoardServices for J81
- Dependencies: T-071
- Evidence: UNKNOWN

### T-073 | Phase 13 | [PENDING] | Implement display server integration
- Dependencies: T-052, T-072
- Evidence: UNKNOWN

### T-074 | Phase 13 | [PENDING] | Test SpringBoard launch
- Dependencies: T-073
- Evidence: UNKNOWN

### T-075 | Phase 13 | [PENDING] | Validate touch input pipeline
- Dependencies: T-053, T-074
- Evidence: UNKNOWN

---

## Phase 14: Graphics & Hardware Acceleration

### T-076 | Phase 14 | [PENDING] | Implement PowerVR G13G userspace GPU libraries
- Dependencies: T-057
- Evidence: UNKNOWN

### T-077 | Phase 14 | [PENDING] | Validate Core Animation composition
- Dependencies: T-076
- Evidence: UNKNOWN

### T-078 | Phase 14 | [PENDING] | Test hardware video decode/encode
- Dependencies: T-057, T-076
- Evidence: UNKNOWN

### T-079 | Phase 14 | [PENDING] | Benchmark GPU performance
- Dependencies: T-078
- Evidence: UNKNOWN

---

## Phase 15: Functional iPadOS 16 Boot Validation

### T-080 | Phase 15 | [PENDING] | Full cold boot to SpringBoard
- Dependencies: T-075
- Evidence: UNKNOWN

### T-081 | Phase 15 | [PENDING] | WiFi connectivity test
- Dependencies: T-056, T-080
- Evidence: UNKNOWN

### T-082 | Phase 15 | [PENDING] | Touch/Touch ID functional test
- Dependencies: T-053, T-062, T-080
- Evidence: UNKNOWN

### T-083 | Phase 15 | [PENDING] | App launch test (Stock apps)
- Dependencies: T-080
- Evidence: UNKNOWN

### T-084 | Phase 15 | [PENDING] | Sleep/wake cycle test
- Dependencies: T-051, T-080
- Evidence: UNKNOWN

### T-085 | Phase 15 | [PENDING] | Battery management test
- Dependencies: T-051, T-080
- Evidence: UNKNOWN

### T-086 | Phase 15 | [PENDING] | OTA update readiness assessment
- Dependencies: T-080
- Evidence: UNKNOWN

### T-087 | Phase 15 | [PENDING] | Verify rollback to iPadOS 15.8.6
- Dependencies: T-080
- Evidence: UNKNOWN
- Notes: SAFETY: Mandatory verification.

---

## Task Status Legend
- [IN_PROGRESS] — Currently being worked on
- [PENDING] — Waiting for dependencies or not yet started
- [COMPLETED] — Done and verified
- [BLOCKED] — Cannot proceed, external dependency or hard blocker
- [DEFERRED] — Postponed, not currently actionable

## Next Actions (Priority Order)
1. Complete T-003 through T-007 (documentation files)
2. Execute T-008 through T-013 (clone research repos)
3. Execute T-014 (ARM64 toolchain setup)
4. Execute T-015 (J81 device tree extraction)

---

*Update this file continuously. Mark tasks IN_PROGRESS when starting, COMPLETED when verified.*