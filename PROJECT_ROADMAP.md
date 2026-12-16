# Project Roadmap: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Current Phase:** 1 — Hardware Reconnaissance & Environment Setup  
**Target:** Functional experimental iPadOS 16 boot on iPad Air 2 Wi-Fi (J81/A8X)

---

## Phase Overview

| Phase | Name | Status | Dependencies |
|-------|------|--------|--------------|
| 1 | Hardware Reconnaissance & Environment Setup | 🔄 In Progress | — |
| 2 | A8X / J81 Architecture Deep Dive | ⏳ Pending | Phase 1 |
| 3 | BootROM & iBoot Research | ⏳ Pending | Phase 2 |
| 4 | checkm8 & PongoOS Integration | ⏳ Pending | Phase 3 |
| 5 | m1n1 & Existing A8X Boot Research | ⏳ Pending | Phase 3 |
| 6 | XNU 8796 / iPadOS 16 Kernel Investigation | ⏳ Pending | Phase 2, 5 |
| 7 | Device Tree Compatibility | ⏳ Pending | Phase 6 |
| 8 | Firmware & Security Component Compatibility | ⏳ Pending | Phase 3, 6 |
| 9 | Kernel Adaptation & Build | ⏳ Pending | Phase 6, 7, 8 |
| 10 | Hardware Driver Porting | ⏳ Pending | Phase 9 |
| 11 | Userspace Compatibility Layer | ⏳ Pending | Phase 9 |
| 12 | launchd & Essential System Services | ⏳ Pending | Phase 11 |
| 13 | SpringBoard Integration | ⏳ Pending | Phase 12 |
| 14 | Graphics & Hardware Acceleration | ⏳ Pending | Phase 10, 13 |
| 15 | Functional iPadOS 16 Boot Validation | ⏳ Pending | Phase 14 |

---

## Phase 1: Hardware Reconnaissance & Environment Setup (CURRENT)

### Objectives
- [ ] Complete development environment validation
- [ ] Establish repository structure and documentation baseline
- [ ] Clone and index upstream research repositories
- [ ] Document iPad Air 2 hardware specifications from authoritative sources
- [ ] Identify A8X SoC peripheral map and memory layout
- [ ] Establish J81 board-specific configuration references
- [ ] Create initial TASK_QUEUE.md with actionable items

### Deliverables
- [x] Git repository initialized
- [x] README.md with project overview
- [x] PROJECT_ROADMAP.md (this file)
- [ ] TASK_QUEUE.md
- [ ] HARDWARE_RECONNAISSANCE.md
- [ ] DEVELOPMENT_ENVIRONMENT.md
- [ ] ENGINEERING_LOG.md
- [ ] Cloned upstream repos in `/research/`

### Success Criteria
- Build environment compiles "Hello World" ARM64 XNU kernel module
- All research repositories cloned and indexed
- Hardware specification document has VERIFIED entries for A8X/J81

---

## Phase 2: A8X / J81 Architecture Deep Dive

### Objectives
- [ ] Map A8X CPU cluster topology (Typhoon cores, cache hierarchy)
- [ ] Document G13G GPU (PowerVR Series 6XT) register interface
- [ ] Enumerate J81 board peripherals (PMIC, display, touch, storage, wireless)
- [ ] Identify secure enclave (SEP) integration points
- [ ] Map memory regions: RAM, I/O, firmware, bootloader

### Key Resources
- Apple A8X die analysis (Chipworks, etc.)
- iOS kernel source: `osfmk/arm/arm_procs.h`, `osfmk/arm64/apple_a8x.c`
- Device tree sources from iOS 15/16 IPSW
- checkm8/PongoOS A8X support code

### Success Criteria
- Complete A8X peripheral register map documented
- J81 board device tree fragment extracted and annotated
- Memory map cross-referenced with XNU expectations

---

## Phase 3: BootROM & iBoot Research

### Objectives
- [ ] Analyze A8X BootROM version and checkm8 applicability
- [ ] Document iBoot-8796 (iPadOS 16) vs iBoot-8580 (iPadOS 15) changes
- [ ] Identify iBoot environment variables for J81
- [ ] Research iBoot device tree injection mechanism
- [ ] Analyze secure boot chain: BootROM → LLB → iBoot → XNU

### Key Resources
- checkm8 exploit code (axi0mX)
- PongoOS iBoot interaction layer
- iBoot source fragments (leaked/opensource)
- iOS 16 IPSW iBoot binaries for J81

### Success Criteria
- checkm8 exploit path confirmed for A8X J81
- iBoot-8796 binary analyzed for J81 compatibility
- Device tree injection method documented

---

## Phase 4: checkm8 & PongoOS Integration

### Objectives
- [ ] Build checkm8 for A8X (J81)
- [ ] Build PongoOS with A8X/J81 support
- [ ] Test PongoOS boot on device (requires owner approval)
- [ ] Implement PongoOS → XNU handoff protocol
- [ ] Validate USB DFU mode interaction

### Key Resources
- palera1n/palera1n (checkm8 integration)
- PongoOS source
- iPadOS 16 kernelcache for J81

### Success Criteria
- PongoOS boots to shell on J81 via checkm8
- Kernelcache loading verified
- Handoff protocol functional

---

## Phase 5: m1n1 & Existing A8X Boot Research

### Objectives
- [ ] Analyze m1n1 bootloader for Apple Silicon concepts applicable to A8X
- [ ] Research existing A8X Linux boot efforts (ipad-nixos, ipadlinux.org)
- [ ] Identify reusable device tree fragments
- [ ] Document hardware initialization sequences

### Key Resources
- m1n1 (Asahi Linux)
- ipad-nixos device trees
- ipadlinux.org documentation

### Success Criteria
- Reusable initialization code identified
- Device tree fragments catalogued
- Gaps between Linux init and XNU init documented

---

## Phase 6: XNU 8796 / iPadOS 16 Kernel Investigation

### Objectives
- [ ] Clone and build XNU 8796 (iPadOS 16 kernel)
- [ ] Identify A8X-specific code paths in XNU
- [ ] Compare XNU 8580 (iPadOS 15) → 8796 (iPadOS 16) diffs
- [ ] Analyze kernelcache structure for J81
- [ ] Document required KEXTs for J81 boot

### Key Resources
- apple-oss-distributions/xnu (tag xnu-8796)
- iOS 16 IPSW kernelcache for J81
- Kernel KEXT dependency graph

### Success Criteria
- XNU 8796 builds for ARM64
- A8X platform code located and documented
- J81 kernelcache deconstructed
- KEXT dependency map complete

---

## Phase 7: Device Tree Compatibility

### Objectives
- [ ] Extract device tree from iPadOS 16 IPSW for J81
- [ ] Compare with iPadOS 15 J81 device tree
- [ ] Identify missing/changed nodes for iPadOS 16
- [ ] Create compatible device tree for XNU 8796
- [ ] Validate device tree against XNU platform expectations

### Key Resources
- dtc (device tree compiler)
- iOS device tree extraction tools
- XNU platform_expert device tree parsing

### Success Criteria
- Valid device tree compiles to dtb
- XNU 8796 parses device tree without panic
- All required J81 peripherals present

---

## Phase 8: Firmware & Security Component Compatibility

### Objectives
- [ ] Inventory firmware blobs required by J81 (WiFi, Bluetooth, PMIC, GPU, SEP)
- [ ] Analyze iPadOS 16 firmware versions vs iPadOS 15
- [ ] Research firmware loading mechanism in XNU
- [ ] Identify signing/encryption requirements
- [ ] Test firmware compatibility with iPadOS 16 kernel

### Key Resources
- IPSW firmware payloads
- Apple firmware research (iphonedev wiki)
- XNU firmware loading code (IOKit)

### Success Criteria
- Complete firmware inventory with versions
- Loading mechanism documented
- Compatibility matrix: iPadOS 15 firmware on iPadOS 16 kernel

---

## Phase 9: Kernel Adaptation & Build

### Objectives
- [ ] Create J81 platform configuration for XNU 8796
- [ ] Implement missing A8X/J81 platform code
- [ ] Adapt PMIC driver for J81 power management
- [ ] Implement display controller driver (DPHY/DP)
- [ ] Implement touch controller driver
- [ ] Implement storage controller (NVMe/NAND)
- [ ] Build bootable kernelcache for J81

### Key Resources
- XNU platform_expert (ARM64)
- Existing A8X platform code in XNU
- iOS 15 J81 kernelcache as reference

### Success Criteria
- Kernelcache builds without errors
- Boots to userspace (init) in QEMU or on device
- Panic-free early boot

---

## Phase 10: Hardware Driver Porting

### Objectives
- [ ] WiFi/Bluetooth (Broadcom/Apple) — AirDrop, Continuity
- [ ] GPU (PowerVR G13G) — Metal, Core Animation
- [ ] Audio (CODEC, DSP) — Core Audio
- [ ] Camera (ISP) — Core Image, AVFoundation
- [ ] Sensors (accel, gyro, proximity, ambient light)
- [ ] USB/PD — charging, accessories
- [ ] Secure Enclave — SEP communication, Touch ID

### Key Resources
- XNU IOKit driver model
- Linux drivers for reference (NOT directly portable)
- iOS 15 J81 driver KEXTs as reference

### Success Criteria
- Each driver loads without kernel panic
- Basic functionality verified (probe/attach)
- Userspace frameworks can access hardware

---

## Phase 11: Userspace Compatibility Layer

### Objectives
- [ ] Analyze dyld shared cache for iPadOS 16 ARM64
- [ ] Identify missing/changed system libraries
- [ ] Research dyld cache generation for custom kernelcache
- [ ] Validate userspace binary compatibility with adapted kernel
- [ ] Test launchd bootstrap

### Key Resources
- iOS 16 IPSW dyld_shared_cache
- dyld source (opensource.apple.com)
- launchd source

### Success Criteria
- dyld_shared_cache loads
- launchd starts successfully
- Basic binaries execute (/bin/ls, /bin/ps)

---

## Phase 12: launchd & Essential System Services

### Objectives
- [ ] Configure launchd.plist for J81
- [ ] Start essential daemons: notifyd, logd, distnoted, syslogd
- [ ] Validate launchd job management
- [ ] Test launchctl operations

### Success Criteria
- launchd runs as PID 1
- Essential daemons active
- Service management functional

---

## Phase 13: SpringBoard Integration

### Objectives
- [ ] Analyze SpringBoard dependencies
- [ ] Adapt BackBoardServices for J81
- [ ] Implement display server integration
- [ ] Test SpringBoard launch
- [ ] Validate touch input pipeline

### Success Criteria
- SpringBoard renders to display
- Touch input functional
- Basic UI responsive

---

## Phase 14: Graphics & Hardware Acceleration

### Objectives
- [ ] Implement PowerVR G13G kernel driver
- [ ] Implement userspace GPU libraries (Metal, OpenGL ES)
- [ ] Validate Core Animation composition
- [ ] Test hardware video decode/encode
- [ ] Benchmark GPU performance

### Success Criteria
- Metal API functional
- Core Animation hardware-accelerated
- Video playback accelerated

---

## Phase 15: Functional iPadOS 16 Boot Validation

### Objectives
- [ ] Full cold boot to SpringBoard
- [ ] WiFi connectivity
- [ ] Touch/touch ID functional
- [ ] App launch (Stock apps)
- [ ] Sleep/wake cycle
- [ ] Battery management
- [ ] OTA update readiness assessment

### Success Criteria
- **DEFINITION OF DONE**: iPad Air 2 boots iPadOS 16 kernel, reaches SpringBoard, WiFi works, touch works, basic apps launch
- All safety restrictions maintained
- Rollback to iPadOS 15.8.6 verified

---

## Risk Register (High-Level)

| Risk | Impact | Mitigation |
|------|--------|------------|
| A8X BootROM not vulnerable to checkm8 | BLOCKER | Research alternative exploit paths; document as BLOCKED |
| iBoot-8796 doesn't support J81 | BLOCKER | Hybrid iBoot-8580 + XNU-8796 approach |
| XNU 8796 A8X platform code removed | HIGH | Backport from XNU 8580; implement missing pieces |
| Firmware signing prevents iPadOS 16 blobs on iPadOS 15 SEP | HIGH | Research SEP firmware compatibility; use iPadOS 15 blobs |
| 2GB RAM insufficient for iPadOS 16 userspace | MEDIUM | Optimize userspace; test memory pressure |
| GPU driver complexity | HIGH | Incremental: framebuffer → 2D → 3D → Metal |
| No physical device testing approval | BLOCKER | Develop extensive QEMU/emulation validation first |

---

## Next Actions (Immediate)

1. Create TASK_QUEUE.md with granular tasks
2. Clone all research repositories to `/research/`
3. Begin HARDWARE_RECONNAISSANCE.md with A8X/J81 specs
4. Document development environment in DEVELOPMENT_ENVIRONMENT.md
5. Start ENGINEERING_LOG.md

---

*Roadmap is living — reorder phases when technical evidence justifies*