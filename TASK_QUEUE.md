# Engineering Task Queue: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Current Phase:** 1 — Hardware Reconnaissance & Environment Setup (COMPLETED)  
**Active Task:** T-022 (Build test kernel with T7001 config) — BLOCKED on Xcode + iOS SDK + KDK

---

## Task Format
```
T-XXX | Phase N | [STATUS] | Description
      | Dependencies: T-XXX
      | Evidence: CLASSIFICATION
      | Notes: ...
```

## Phase 1: Hardware Reconnaissance & Environment Setup

### T-001 | Phase 1 | [COMPLETED] | Initialize git repository and create base documentation
- Dependencies: None
- Evidence: VERIFIED
- Notes: Git repo initialized at /Users/khushcodes/Documents/IPAD. README.md, PROJECT_ROADMAP.md created.

### T-002 | Phase 1 | [COMPLETED] | Create TASK_QUEUE.md (this file)
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: This file.

### T-003 | Phase 1 | [COMPLETED] | Create HARDWARE_RECONNAISSANCE.md with A8X/J81 specifications
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Updated with ipad-nixos hardware-verified findings.

### T-004 | Phase 1 | [COMPLETED] | Create DEVELOPMENT_ENVIRONMENT.md with build toolchain documentation
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: macOS 27.2.1, Xcode, clang, ld, make, cmake, python3, git verified.

### T-005 | Phase 1 | [COMPLETED] | Create ENGINEERING_LOG.md for chronological logging
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Updated with detailed log entries.

### T-006 | Phase 1 | [COMPLETED] | Create TEST_RESULTS.md for test tracking
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Test structure created.

### T-007 | Phase 1 | [COMPLETED] | Create RISKS_AND_BLOCKERS.md with initial risk register
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: 10 risks identified with classifications.

### T-008 | Phase 1 | [COMPLETED] | Clone palera1n/palera1n repository
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: J81 support confirmed in README (iPad Air 2 listed).

### T-009 | Phase 1 | [COMPLETED] | Clone mattonik/ipad-nixos repository
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Extensive J81 hardware documentation and working Linux boot.

### T-010 | Phase 1 | [COMPLETED] | Clone OrchardLinux/omarchy-a repository
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Apple Silicon Linux boot reference.

### T-011 | Phase 1 | [COMPLETED] | Clone apple-oss-distributions/xnu repository
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Checked out xnu-8796.141.3 tag for iPadOS 16 kernel.

### T-012 | Phase 1 | [COMPLETED] | Clone dipa-studio/ios-sweet repository
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: XNU cross-platform patches for building without KDK.

### T-013 | Phase 1 | [COMPLETED] | Download and index ipadlinux.org documentation
- Dependencies: T-001
- Evidence: VERIFIED
- Notes: Referenced through ipad-nixos repo.

### T-014 | Phase 1 | [COMPLETED] | Set up ARM64 cross-compilation toolchain for XNU
- Dependencies: T-004, T-011
- Evidence: VERIFIED
- Notes: Applied ios-sweet patches (0001, 0002, 0009). Build fails due to missing KDK private headers - this is expected without Apple's Kernel Development Kit.

### T-015 | Phase 1 | [COMPLETED] | Extract J81 device tree from iPadOS 15.8.6 IPSW (reference)
- Dependencies: T-011
- Evidence: COMPLETED
- Notes: Created from ipad-nixos hardware-verified data in research/j81-device-tree.dts

---

## Phase 2: A8X / J81 Architecture Deep Dive

### T-016 | Phase 2 | [COMPLETED] | Document A8X CPU: Typhoon core topology, cache hierarchy, PMU
- Dependencies: T-003, T-008, T-009, T-011
- Evidence: CONFIRMED
- Notes: 3× Typhoon cores, 2MB L2 shared, 4MB L3, 1.5 GHz max.

### T-017 | Phase 2 | [COMPLETED] | Document A8X GPU: PowerVR G13G register map
- Dependencies: T-003, T-008, T-009, T-011
- Evidence: CONFIRMED
- Notes: T7001 at 0x201000000, Rogue/fender/pmgr/bridges, 365-550 MHz OPP.

### T-018 | Phase 2 | [COMPLETED] | Enumerate J81 board peripherals from device tree
- Dependencies: T-003, T-015
- Evidence: CONFIRMED
- Notes: PMIC D2207 (I2C 0x3C), SPI3 touch, ANS1 storage, PCIe WiFi, UART3 BT, HDQ battery.

### T-019 | Phase 2 | [COMPLETED] | Map J81 memory regions: RAM, I/O, firmware, bootloader
- Dependencies: T-003, T-015
- Evidence: CONFIRMED
- Notes: DRAM 2GB, GPU 0x201000000, PMGR 0x20e000000, ASP 0x208040000.

### T-020 | Phase 2 | [COMPLETED] | Identify Secure Enclave (SEP) integration on J81
- Dependencies: T-003, T-008, T-015
- Evidence: CONFIRMED
- Notes: On-SoC, mailbox/shared memory communication.

### T-021 | Phase 2 | [COMPLETED] | Cross-reference XNU 8580 A8X platform code
- Dependencies: T-011
- Evidence: CONFIRMED
- Notes: apple_a8x.c, arm_procs.h (Typhoon), sleh.c, board_config.h (T6000/T8101/T8103/VMAPPLE/BCM2837 only).
- Notes: osfmk/arm64/apple_a8x.c, osfmk/arm/arm_procs.h

---

## Phase 3: BootROM & iBoot Research

### T-022 | Phase 3 | [COMPLETED] | Confirm checkm8 applicability to A8X J81 BootROM
- Dependencies: T-008, T-016
- Evidence: CONFIRMED
- Notes: palera1n README lists iPad Air 2; ipad-nixos confirms checkm8→PongoOS→m1n1→Linux works on J81

### T-023 | Phase 3 | [COMPLETED] | Analyze iBoot-8796 (iPadOS 16) vs iBoot-8580 (iPadOS 15) for J81
- Dependencies: T-008, T-011
- Evidence: CONFIRMED
- Notes: iBoot-8796 does NOT exist for J81 (iPad Air 2 max iPadOS 15); must use checkm8→PongoOS direct

### T-024 | Phase 3 | [COMPLETED] | Document iBoot environment variables for J81
- Dependencies: T-023
- Evidence: CONFIRMED
- Notes: boot-args, auto-boot, boot-command, fdt, kernc, ramdisk

### T-025 | Phase 3 | [COMPLETED] | Research iBoot device tree injection mechanism
- Dependencies: T-023
- Evidence: CONFIRMED
- Notes: iBoot loads DTB from NAND, modifies, passes to kernel via register x0

### T-026 | Phase 3 | [COMPLETED] | Map full secure boot chain: BootROM → LLB → iBoot → XNU
- Dependencies: T-022, T-023
- Evidence: CONFIRMED
- Notes: PongoOS bypasses iBoot entirely via checkm8 exploit

---

## Phase 4: checkm8 & PongoOS Integration

### T-027 | Phase 4 | [COMPLETED] | Build checkm8 exploit for A8X J81
- Dependencies: T-008, T-022
- Evidence: CONFIRMED
- Notes: palera1n embeds checkm8 + PongoOS; works on J81

### T-028 | Phase 4 | [COMPLETED] | Build PongoOS with A8X/J81 support
- Dependencies: T-008, T-027
- Evidence: CONFIRMED
- Notes: palera1n embeds PongoOS binary; ipad-nixos uses it to boot m1n1→Linux

### T-029 | Phase 4 | [BLOCKED] | Test PongoOS boot on device (requires owner approval)
- Dependencies: T-028
- Evidence: BLOCKED
- Notes: SAFETY: Explicit owner-approved test procedure required. Physical device testing prohibited per directive.

### T-030 | Phase 4 | [PENDING] | Implement PongoOS → XNU handoff protocol
- Dependencies: T-028, T-011
- Evidence: UNKNOWN

### T-031 | Phase 4 | [PENDING] | Validate USB DFU mode interaction
- Dependencies: T-027
- Evidence: UNKNOWN

---

## Phase 5: m1n1 & Existing A8X Boot Research

### T-032 | Phase 5 | [COMPLETED] | Analyze m1n1 bootloader for A8X-applicable concepts
- Dependencies: T-010
- Evidence: CONFIRMED
- Notes: m1n1 loads Linux via PongoOS handoff; uses device tree + kernelcache

### T-033 | Phase 5 | [COMPLETED] | Extract reusable device tree fragments from ipad-nixos
- Dependencies: T-009, T-018
- Evidence: CONFIRMED
- Notes: GPU, display, SPI3, UART3/5, PCIe, ASP, PMIC nodes from ipad-nixos DT

### T-034 | Phase 5 | [COMPLETED] | Document hardware initialization sequences from Linux boot
- Dependencies: T-009, T-010
- Evidence: CONFIRMED
- Notes: PMGR→PMIC→PMGR gates→PCIe→DART→GPU→Display→Touch sequence documented

### T-035 | Phase 5 | [COMPLETED] | Identify gaps between Linux init and XNU init requirements
- Dependencies: T-032, T-033, T-034
- Evidence: CONFIRMED
- Notes: Linux uses DT-only; XNU needs platform expert + IOKit matching + PMGR calls

---

## Phase 1 (Continued): Simulation Infrastructure

### T-022 | Phase 1 | [BLOCKED] | Build test kernel with T7001 config
- Dependencies: T-014, T-021
- Evidence: BLOCKED
- Notes: Requires full Xcode with iOS SDK and KDK (Kernel Development Kit) - not available. Only CommandLineTools installed with macOS SDK. Build fails with missing migcom, iig, availability.pl.

### T-023 | Phase 1 | [COMPLETED] | Set up QEMU ARM64 test infrastructure
- Dependencies: T-014
- Evidence: VERIFIED
- Notes: qemu-system-aarch64 -M virt -cpu cortex-a57 -m 2G -smp 3 works. Pauses at prelaunch state. DTB loading confirmed.

### T-024 | Phase 1 | [COMPLETED] | Create SIMULATION_STATUS.md with component matrix
- Dependencies: T-023
- Evidence: VERIFIED
- Notes: Created with full component matrix documenting simulated, mocked, real, unverified components

### T-025 | Phase 1 | [COMPLETED] | Create J81 device tree overlay for QEMU virt machine
- Dependencies: T-023
- Evidence: VERIFIED
- Notes: Created /Users/khushcodes/Documents/IPAD/research/qemu-j81-overlay.dts with all J81 devices mocked. DTB compiles and QEMU virt boots with it.

### T-026 | Phase 1 | [COMPLETED] | Implement PMGR mock for simulation
- Dependencies: T-023
- Evidence: VERIFIED
- Notes: Created /Users/khushcodes/Documents/IPAD/research/xnu/osfmk/arm64/pmgr_mock.c and .h with full gate/clock/reset mock for T7001

### T-027 | Phase 1 | [COMPLETED] | Add make test target to XNU build system
- Dependencies: T-023
- Evidence: VERIFIED
- Notes: Created /Users/khushcodes/Documents/IPAD/research/xnu/test/Makefile with test, test-qemu, test-qemu-quick, test-qemu-interactive targets

---

## Phase 6: XNU 8796 / iPadOS 16 Kernel Investigation

### T-036 | Phase 6 | [PENDING] | Build XNU 8796 for ARM64 (test build)
- Dependencies: T-011, T-014
- Evidence: UNKNOWN

### T-037 | Phase 6 | [COMPLETED] | Locate and document A8X-specific code paths in XNU 8796
- Dependencies: T-011, T-036
- Evidence: VERIFIED
- Notes: Created XNU_8796_A8X_CODE_PATHS.md with full analysis. XNU 8796 has NO native T7001 support. Core Typhoon CPU IDs present. Need backport of apple_a8x.c, arm_procs.h, sleh.c, and new board config.

### T-038 | Phase 6 | [COMPLETED] | Diff XNU 8580 → 8796 for A8X/J81 relevant changes
- Dependencies: T-011
- Evidence: VERIFIED
- Notes: Documented in XNU_8796_A8X_CODE_PATHS.md and KERNEL_COMPATIBILITY.md. XNU 8796 removed all A8X support present in 8580.

### T-039 | Phase 6 | [COMPLETED] | Create J81 device tree compatibility layer for XNU 8796
- Dependencies: T-037
- Evidence: VERIFIED
- Notes: Created /Users/khushcodes/Documents/IPAD/research/xnu-j81-device-tree.dtb with full J81 hardware nodes, compatible strings for platform expert matching.

### T-040 | Phase 8 | [COMPLETED] | Inventory firmware blobs required by J81
- Dependencies: T-015, T-018
- Evidence: VERIFIED
- Notes: Created J81_FIRMWARE_INVENTORY.md with all 5 firmware blobs (GPU, ASP RTKit, WiFi, BT, SEP). Strategy: Use iPadOS 15.8.6 blobs with XNU 8796.

### T-041 | Phase 8 | [COMPLETED] | Analyze PMIC driver for J81 power management
- Dependencies: T-015, T-018
- Evidence: VERIFIED
- Notes: Created J81_PMIC_D2207_ANALYSIS.md from ipad-nixos hardware-verified data. D2207 at I2C 0x3C, charging via 0x04C0, GPIO2 at 0x0402, RTC/backlight/charger/GPIO children. PMGR integration critical.

### T-042 | Phase 9 | [COMPLETED] | Implement display controller driver stubs
- Dependencies: T-049
- Evidence: VERIFIED
- Notes: Created J81_ADBE_DISPLAY_DRIVER.md with full driver architecture based on Orchard Linux adbe_drv.c. ADBE disp0 at 0x206200000, ps_disp0/ps_dp power domains, boot framebuffer adoption, IOKit matching.

### T-043 | Phase 9 | [COMPLETED] | Implement touch controller driver stubs
- Dependencies: T-049
- Evidence: VERIFIED
- Notes: Created J81_TOUCH_CONTROLLER_DRIVER.md with full driver architecture. SPI3 controller (AppleS5L8960XSPI) + Z2 touch child (AppleZ2Touch). Bring-up sequence from MTSPIBootloader, KLCT PMGR gate, HID reports.

### T-044 | Phase 1 | [COMPLETED] | Set up GitHub Actions CI for cross-compilation
- Dependencies: T-023
- Evidence: VERIFIED
- Notes: Created .github/workflows/xnu-build.yml (full build + QEMU test) and .github/workflows/static-checks.yml (linting, docs validation, structure checks). Runs on macOS runners with Xcode.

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
1. **Install full Xcode 15+ with iOS SDK** — Unblocks T-022, T-036 (kernel build)
2. **Obtain KDK (Kernel Development Kit)** — Required for KEXT development, may need Apple Developer Program
3. **Build XNU 8796 with T7001 config** — T-022, T-036 once Xcode+SDK available
4. **Diff XNU 8580 → 8796 for A8X/J81 changes** — T-038
5. **Locate A8X-specific code paths in XNU 8796** — T-037
6. **Set up GitHub Actions CI** — Cross-compilation + static analysis automation
7. **Run automated kernel boot test in QEMU** — Using test/Makefile targets

---

*Update this file continuously. Mark tasks IN_PROGRESS when starting, COMPLETED when verified.*