# Simulation Status: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Status:** INITIAL - Component matrix established

---

## Component Simulation Matrix

| Component | Simulation Status | Test Environment | Mocks Used | Hardware Verified | Physical HW Required | Limitations |
|-----------|-------------------|------------------|------------|-------------------|---------------------|-------------|
| **Core Kernel** | | | | | | |
| ARM64 Instruction Execution | ✅ Full | QEMU virt + cortex-a57 | None | N/A | No | No A8X-specific instructions |
| Memory Management (MMU) | ✅ Full | QEMU virt | None | N/A | No | No A8X cache hierarchy |
| Exception Handling | ✅ Full | QEMU virt | None | N/A | No | No A8X-specific exceptions |
| Syscall Handling | ✅ Full | QEMU virt | None | N/A | No | Standard ARM64 |
| **Platform Hardware** | | | | | | |
| Device Tree Parsing | ✅ Full | Static analysis + QEMU | None | ✅ (ipad-nixos) | No | J81 DT created |
| Memory Map Validation | ✅ Full | Static analysis | None | ✅ (ipad-nixos) | No | 2GB DRAM, MMIO regions |
| CPU Topology | ✅ Full | Static analysis | None | ✅ (ipad-nixos) | No | 3× Typhoon, 1 cluster |
| Cache Hierarchy | 🔴 Mocked | Static analysis | L1/L2/L3 sizes | ✅ (ipad-nixos) | No | No functional simulation |
| **Interrupt Controller** | | | | | | |
| GICv3 (generic) | ✅ Partial | QEMU virt | None | N/A | No | Apple AIC not modeled |
| Apple AIC | 🔴 Mocked | Static analysis | Register map | ✅ (ipad-nixos) | Yes | No functional simulation |
| **Timer** | | | | | | |
| Architected Timer (24MHz) | ✅ Full | QEMU virt | None | N/A | No | Standard ARMv8 |
| **PMGR (Power Manager)** | | | | | | |
| PMGR Registers | 🔴 Mocked | Static analysis | Gate array, power domains | ✅ (ipad-nixos) | Yes | No power sequencing |
| PS_GFX (GPU, gate 124) | 🔴 Mocked | Static analysis | Gate control | ✅ (ipad-nixos) | Yes | |
| PS_DISP (Display, gate 125) | 🔴 Mocked | Static analysis | Gate control | ✅ (ipad-nixos) | Yes | |
| PS_DWI (Display Wrapper, gate 126) | 🔴 Mocked | Static analysis | Always-on | ✅ (ipad-nixos) | Yes | Must stay on |
| PS_PCIE (PCIe, gate 127) | 🔴 Mocked | Static analysis | Gate control | ✅ (ipad-nixos) | Yes | |
| **PMIC (D2207)** | | | | | | |
| I2C Interface (0x3C) | 🔴 Mocked | Static analysis | Register map | ✅ (ipad-nixos) | Yes | No I2C simulation |
| Charge Control (0x04c0) | 🔴 Mocked | Static analysis | 100-2400 mA | ✅ (ipad-nixos) | Yes | |
| RTC | 🔴 Mocked | Static analysis | Time get/set | ✅ (ipad-nixos) | Yes | |
| Backlight PWM | 🔴 Mocked | Static analysis | Brightness control | ✅ (ipad-nixos) | Yes | |
| GPIO2 (BT enable) | 🔴 Mocked | Static analysis | Bit control | ✅ (ipad-nixos) | Yes | |
| **Display (adbe)** | | | | | | |
| Display Controller | 🔴 Mocked | Static analysis | Register map | ✅ (ipad-nixos) | Yes | No framebuffer sim |
| Panel Timing (2048×1536@60Hz) | 🔴 Mocked | Static analysis | Timing params | ✅ (ipad-nixos) | Yes | |
| Framebuffer Scanout | 🔴 Mocked | Static analysis | Zero-copy GPU→Display | ✅ (ipad-nixos) | Yes | |
| **Touch (SPI3 + Apple Z2)** | | | | | | |
| SPI3 Controller | 🔴 Mocked | Static analysis | 0x20a08c000, IRQ 155 | ✅ (ipad-nixos) | Yes | |
| Touch ASIC Bring-up | 🔴 Mocked | Static analysis | Bring-up sequence | ✅ (ipad-nixos) | Yes | |
| KLCT PMGR Gate | 🔴 Mocked | Static analysis | 8µs/100µs/32.768kHz | ✅ (ipad-nixos) | Yes | |
| **Storage (ANS1/ASP)** | | | | | | |
| ASP Controller | 🔴 Mocked | Static analysis | 0x208040000, 10 NS | ✅ (ipad-nixos) | Yes | |
| RTKit Firmware | 🔴 Stubbed | Static analysis | Required for ASP | ✅ (ipad-nixos) | Yes | |
| **PCIe / DART (WiFi)** | | | | | | |
| PCIe Controller | 🔴 Mocked | Static analysis | Port 1, 2.5 GT/s | ✅ (ipad-nixos) | Yes | |
| DART IOMMU | 🔴 Mocked | Static analysis | 36-bit DMA, gate 127 | ✅ (ipad-nixos) | Yes | |
| BCM4350 WiFi | 🔴 Mocked | Static analysis | Firmware from ADT | ✅ (ipad-nixos) | Yes | |
| **Bluetooth** | | | | | | |
| UART3 Transport | 🔴 Mocked | Static analysis | 0x20a0cc000 | ✅ (ipad-nixos) | Yes | |
| BCM4350 BT | 🔴 Mocked | Static analysis | HCI over UART3 | ✅ (ipad-nixos) | Yes | |
| PMIC GPIO2 Enable | 🔴 Mocked | Static analysis | Power enable | ✅ (ipad-nixos) | Yes | |
| **Battery (HDQ/UART5)** | | | | | | |
| UART5 HDQ | 🔴 Mocked | Static analysis | Single-wire protocol | ✅ (ipad-nixos) | Yes | |
| BQ27xxx Gauge | 🔴 Mocked | Static analysis | DEVICE_TYPE readback | ✅ (ipad-nixos) | Yes | |
| **USB (DWC2)** | | | | | | |
| DWC2 Controller | 🔴 Mocked | Static analysis | DMA required | ✅ (ipad-nixos) | Yes | |
| Gadget Mode | 🔴 Mocked | Static analysis | Ethernet/Serial | ✅ (ipad-nixos) | Yes | |
| **GPU (PowerVR G13G / T7001)** | | | | | | |
| Rogue Registers | 🔴 Stubbed | Static analysis | 0x201000000 | ✅ (ipad-nixos) | Yes | No command submission |
| Firmware (gfx-t7001.bin) | 🔴 Stubbed | Static analysis | Hash-matched | ✅ (ipad-nixos) | Yes | |
| PMGR Gate 124 | 🔴 Mocked | Static analysis | PS_GFX power | ✅ (ipad-nixos) | Yes | |
| **SEP (Secure Enclave)** | | | | | | |
| Mailbox Interface | 🔴 Stubbed | Static analysis | Shared memory | ❌ | Yes | No protocol docs |
| Touch ID | 🔴 Stubbed | Static analysis | FPC1020 | ✅ (ipad-nixos) | Yes | |
| **Boot Chain** | | | | | | |
| BootROM / checkm8 | ❌ Unsimulated | Hardware only | N/A | ✅ (palera1n) | Yes | Unpatchable ROM |
| LLB / iBoot | ❌ Unsimulated | Hardware only | N/A | ✅ (ipad-nixos) | Yes | iBoot-8796 N/A for J81 |
| PongoOS | ❌ Unsimulated | Hardware only | N/A | ✅ (palera1n) | Yes | |
| PongoOS → XNU Handoff | 🔴 Designed | Static analysis | DTB + boot args | ✅ (ipad-nixos) | Yes | Protocol defined |
| **Userspace** | | | | | | |
| dyld_shared_cache | ❌ Unsimulated | Cross-compile only | None | ❌ | Yes | Requires iOS SDK |
| launchd PID 1 | ❌ Unsimulated | Cross-compile only | None | ❌ | Yes | Requires iOS SDK |
| Essential Daemons | ❌ Unsimulated | Cross-compile only | None | ❌ | Yes | Requires iOS SDK |
| Binary Execution | ❌ Unsimulated | Cross-compile only | None | ❌ | Yes | Requires iOS SDK |

---

## Build System Status

| Item | Status | Notes |
|------|--------|-------|
| XNU Cross-Compilation | 🟡 IN PROGRESS | Xcode 27.3 + iPhoneOS27.3 SDK installed |
| CommandLineTools Only | ✅ Available | macOS SDK only, no iOS SDK |
| ios-sweet Patches | ✅ Applied | 0001, 0002, 0009 |
| T7001 Board Config | ✅ Added | board_config.h, T7001.h, MakeInc.def |
| apple_a8x.c Backport | ✅ Added | osfmk/arm64/apple_a8x.c |
| pe_cpu_t7001.c | ✅ Added | pexpert/arm/pe_cpu_t7001.c |
| PMGR Mock Driver | ✅ Added | osfmk/arm64/pmgr_mock.c/.h |
| T7001 Cache Line Defs | ✅ Added | proc_reg.h: MMU_I_CLINE=6, MMU_CLINE=6 |
| arm64e Exception for T7001 | ✅ Added | MakeInc.def: A8X has no pointer auth |
| QEMU Test Build | 🟡 IN PROGRESS | Build in progress, missing Kernel.framework |

## Xcode/SDK Requirements (Verified from Build Failures)

| Component | Required | Status | Source |
|-----------|----------|--------|--------|
| Xcode | 15.x+ | ✅ INSTALLED | Xcode 27.3 (Build 27C47) |
| iOS SDK (iphoneos) | Matching Xcode | ✅ INSTALLED | iPhoneOS27.3.sdk |
| KDK (Kernel Development Kit) | Matching Xcode | ❌ MISSING | Apple Developer Program |
| migcom | Mach IPC generator | ✅ AVAILABLE | Xcode toolchain |
| iig | Interface Generator | ✅ AVAILABLE | Xcode toolchain |
| availability.pl | Availability data | ✅ AVAILABLE | ios-sweet patch + local copy |

**Current Build Blockers:**
- `missing Kernel.framework` — iOS SDK lacks Kernel.framework (using macOS SDK fallback)
- `missing libsa EXPORT_HDRS` — Build system expects EXPORT_HDRS/libsa directory
- `missing version number in '-mmacosx-version-min='` — SDKROOT not properly detected
- `Missing KDK` — Some KEXTs won't build without Kernel Development Kit

**ios-sweet Patches Applied:**
- 0001: Cross-platform build fixes
- 0002: Missing header workarounds
- 0009: ARM64 compilation fixes
- **Result:** Source compiles, but linking fails due to missing Kernel.framework in iOS SDK

---

## QEMU Status

| Item | Status | Notes |
|------|--------|-------|
| QEMU Installation | ✅ Installed | qemu 11.1.4 via Homebrew |
| ARM64 Virt Machine | ✅ Tested | cortex-a57, basic boot |
| J81 Device Tree | ✅ Created | research/j81-device-tree.dts |
| QEMU J81 Overlay | ✅ Created | research/qemu-j81-overlay.dts, DTB compiles |
| PMGR Mock | ✅ Implemented | osfmk/arm64/pmgr_mock.c/.h |
| Test Makefile | ✅ Created | research/xnu/test/Makefile |
| Kernel Boot Test | 🟡 IN PROGRESS | Build in progress, missing Kernel.framework |

---

## Documentation Status

| Document | Status | Last Updated |
|----------|--------|--------------|
| README.md | ✅ Complete | 2026-12-16 |
| PROJECT_ROADMAP.md | ✅ Complete | 2026-12-16 |
| TASK_QUEUE.md | ✅ Complete | 2026-12-16 |
| HARDWARE_RECONNAISSANCE.md | ✅ Complete | 2026-12-16 |
| DEVELOPMENT_ENVIRONMENT.md | ✅ Complete | 2026-12-16 |
| ENGINEERING_LOG.md | ✅ Complete | 2026-12-16 |
| TEST_RESULTS.md | ✅ Complete | 2026-12-16 |
| RISKS_AND_BLOCKERS.md | ✅ Complete | 2026-12-16 |
| BOOT_CHAIN_RESEARCH.md | ✅ Complete | 2026-12-16 |
| KERNEL_COMPATIBILITY.md | ✅ Complete | 2026-12-16 |
| DRIVER_COMPATIBILITY.md | ✅ Complete | 2026-12-16 |
| FIRMWARE_RESEARCH.md | ✅ Complete | 2026-12-16 |
| SIMULATION_STRATEGY.md | ✅ Complete | 2026-12-16 |
| SIMULATION_STATUS.md | ✅ Complete | 2026-12-16 |
| J81 Device Tree | ✅ Complete | research/j81-device-tree.dts |

---

## Next Actions (Priority Order)

1. **Install full Xcode** with iOS SDK to enable kernel cross-compilation
2. **Obtain KDK (Kernel Development Kit)** if possible - required for some KEXTs
3. **Implement QEMU J81 device tree overlay** for virt machine
3. **Implement PMGR mock** in XNU for simulation
4. **Add `make test` target** to XNU build system
5. **Create J81 device tree overlay for QEMU virt**
6. **Set up GitHub Actions CI** for cross-compilation and static analysis
7. **Build test kernel** with T7001 config once Xcode available
8. **Run automated kernel boot test** in QEMU virt

---

## Known Blockers

| Blocker | Impact | Resolution |
|---------|--------|------------|
| No iOS SDK (full Xcode not installed) | Cannot build iPadOS kernel | Install Xcode 15+ with iOS SDK |
| No KDK (Kernel Development Kit) | Some KEXTs won't build | May need Apple Developer Program |
| No physical device testing | Cannot validate on real hardware | Owner approval required per directive |
| No GPU simulation | Graphics driver untested | Requires Orchard's pvr_apple port |

---

*Status updated per simulation-first architectural directive.*