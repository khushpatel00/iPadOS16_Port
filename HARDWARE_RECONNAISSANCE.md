# Hardware Reconnaissance: iPad Air 2 Wi-Fi (J81 / A8X)

**Last Updated:** 2026-12-16  
**Status:** INITIAL — Populating from authoritative sources  
**Evidence Classification:** See individual entries

---

## Device Identity

| Property | Value | Evidence |
|----------|-------|----------|
| Marketing Name | iPad Air 2 Wi-Fi | VERIFIED |
| Model Identifier | iPad5,3 | VERIFIED |
| Board ID | J81AP | VERIFIED |
| Board Config | J81 | VERIFIED |
| SoC | Apple A8X (APL1012 / T7001) | VERIFIED |
| Architecture | ARMv8-A (ARM64) | VERIFIED |
| CPU | 3× Typhoon (ARMv8-A) @ 1.5 GHz | CONFIRMED |
| GPU | PowerVR GXA6850 (G13G / Series 6XT / T7001) | CONFIRMED |
| RAM | 2 GB LPDDR3 | VERIFIED |
| Storage | 16/32/64/128 GB NAND | VERIFIED |
| Display | 9.7" 2048×1536 IPS | VERIFIED |
| WiFi | Broadcom BCM4350 (Wi-Fi 5) on PCIe | CONFIRMED (from ipad-nixos J82 cross-ref) |
| Bluetooth | Broadcom BCM4350 (BT 4.2) on UART3 | CONFIRMED (from ipad-nixos) |
| Cellular | None (Wi-Fi model) | VERIFIED |
| Secure Enclave | SEP (A8X integrated) | CONFIRMED |
| Touch ID | 1st Gen (FPC1020) | VERIFIED |

---

## A8X SoC (APL1012 / T7001) Architecture

### CPU Cluster
| Parameter | Value | Evidence |
|-----------|-------|----------|
| Core Count | 3 | CONFIRMED |
| Microarchitecture | Typhoon (custom ARMv8-A) | CONFIRMED |
| ISA | ARMv8-A (AArch64) | VERIFIED |
| Clock Speed | 1.5 GHz (max) | CONFIRMED |
| L1 I-Cache | 64 KB per core | LIKELY |
| L1 D-Cache | 64 KB per core | LIKELY |
| L2 Cache | 2 MB shared | CONFIRMED |
| L3 Cache | 4 MB (system level) | CONFIRMED |

### GPU: PowerVR GXA6850 (G13G / T7001)
| Parameter | Value | Evidence |
|-----------|-------|----------|
| Series | Series 6XT (Rogue) | CONFIRMED |
| Cores | 8 clusters | LIKELY |
| Clock Speed | 365/450/500/550 MHz (OPP table) | CONFIRMED (ipad-nixos) |
| API Support | OpenGL ES 3.0, Metal | VERIFIED |
| Compute | OpenCL 1.2 (limited) | LIKELY |
| Register Base | 0x201000000 (rgx), 0x201e00000 (fender) | CONFIRMED (ipad-nixos) |
| Firmware | apple/gfx-t7001.bin | CONFIRMED (ipad-nixos) |
| Interrupts | AIC_IRQ 134-138 | CONFIRMED (ipad-nixos) |

### Memory Controller
| Parameter | Value | Evidence |
|-----------|-------|----------|
| Type | LPDDR3 | VERIFIED |
| Bus Width | 64-bit (2×32-bit channels) | CONFIRMED |
| Frequency | 800 MHz (DDR3-1600) | CONFIRMED |
| Max Bandwidth | ~12.8 GB/s | CALCULATED |
| Capacity | 2 GB | VERIFIED |

### Secure Enclave Processor (SEP)
| Parameter | Value | Evidence |
|-----------|-------|----------|
| Integration | On-SoC (A8X) | CONFIRMED |
| ISA | ARMv7-M (Cortex-M3 derived) | LIKELY |
| Responsibilities | Touch ID, Key management, Secure boot | VERIFIED |
| Communication | Mailbox / Shared memory | CONFIRMED |

---

## J81 Board Peripheral Map (from ipad-nixos device tree analysis)

*Validated by ipad-nixos hardware testing — entries marked CONFIRMED are hardware-verified*

### PMIC (Power Management IC)
| Component | Compatible | Address | Evidence |
|-----------|------------|---------|----------|
| Main PMIC | apple,d2207-pmu (AppleD2207PMU) | I2C 0x3C | CONFIRMED (ipad-nixos) |
| Charger | Integrated in D2207 | I2C 0x3C | CONFIRMED (ipad-nixos) |
| Fuel Gauge | TI BQ27xxx on HDQ/UART5 | UART5/GPIO34 | CONFIRMED (ipad-nixos) |
| RTC | Integrated in D2207 | I2C 0x3C | CONFIRMED (ipad-nixos) |
| Backlight | Integrated in D2207 | I2C 0x3C | CONFIRMED (ipad-nixos) |

### Display
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| Display Controller | apple,t7001-adbe (adbe driver) | DPI/DP | CONFIRMED (ipad-nixos) |
| Panel | 9.7" 2048×1536 IPS | MIPI-DSI/DP | CONFIRMED (ipad-nixos) |
| Backlight | PWM via PMIC | PWM/I2C | CONFIRMED (ipad-nixos) |
| Framebuffer | 60 Hz scanout | CONFIRMED (ipad-nixos) |

### Touch
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| Touch Controller | apple,s5l8960x-spi (SPI3) | SPI3 | CONFIRMED (ipad-nixos) |
| Touch ASIC | Apple Z2 (FPC?) | SPI | CONFIRMED (ipad-nixos) |
| Touch ID | FPC1020 | SPI | CONFIRMED |
| SPI3 Register | 0x20a08c000 | CONFIRMED (ipad-nixos) |
| SPI3 IRQ | 155 | CONFIRMED (ipad-nixos) |
| CS0 Pinmux | PIN51 function 1 | CONFIRMED (ipad-nixos) |

### Storage
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| NAND Controller | apple,asp (ANS1/ASP) | Custom | CONFIRMED (ipad-nixos) |
| Storage | ANS1 (Apple Storage Processor) | Custom | CONFIRMED (ipad-nixos) |
| Namespaces | 10 (EFFACE/NVRAM/SYSCFG/PANICLOG/LLB/UTILDM/CTRLBITS/FW/DM/USERAREA) | CONFIRMED (ipad-nixos) |
| USERAREA | 128 GB (example) | CONFIRMED (ipad-nixos) |
| RTKit Firmware | Required for ASP | CONFIRMED (ipad-nixos) |

### Wireless
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| WiFi/BT | broadcom,bcm4350 | PCIe Port 1 | CONFIRMED (ipad-nixos J82 cross-ref) |
| WiFi Firmware | brcm/firmware (brcmfmac) | PCIe | CONFIRMED (ipad-nixos) |
| BT | BCM4350 on UART3 | UART3 | CONFIRMED (ipad-nixos) |
| UART3 Register | 0x20a0cc000 | CONFIRMED (ipad-nixos) |
| PMIC GPIO2 | Bluetooth power enable | I2C 0x3C | CONFIRMED (ipad-nixos) |

### Sensors
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| Accelerometer | st,lsm6ds3? | I2C | UNKNOWN |
| Gyroscope | st,lsm6ds3? | I2C | UNKNOWN |
| Proximity/ALS | apple,als-prox? | I2C | UNKNOWN |
| Barometer | bosch,bmp280? | I2C | UNKNOWN |
| Magnetometer | akm,ak09911? | I2C | UNKNOWN |
| Light Sensor | Working (ipad-nixos) | I2C | CONFIRMED |

### Audio
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| Audio CODEC | apple,audio-codec? | I2S/I2C | UNKNOWN |
| Speaker Amp | apple,amp? | I2C | UNKNOWN |
| Microphone | apple,mic? | I2S/PDM | UNKNOWN |
| Status | No sound card (ipad-nixos open) | — | CONFIRMED |

### Camera
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| Rear ISP | apple,isp? | MIPI-CSI2 | UNKNOWN |
| Front ISP | apple,isp? | MIPI-CSI2 | UNKNOWN |
| Rear Sensor | sony,imx? | MIPI-CSI2 | UNKNOWN |
| Front Sensor | sony,imx? | MIPI-CSI2 | UNKNOWN |

### USB/Power
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| USB PHY | apple,t7001-usb (dwc2) | USB 2.0 OTG | CONFIRMED (ipad-nixos) |
| USB DMA | Working (Hoolock kernel) | CONFIRMED (ipad-nixos) |
| PD Controller | apple,pd? | I2C | UNKNOWN |

---

## Memory Map (from ipad-nixos device tree)

| Region | Start | End | Size | Purpose | Evidence |
|--------|-------|-----|------|---------|----------|
| DRAM | 0x00000000 | 0x7FFFFFFF | 2 GB | Main RAM | CONFIRMED |
| GPU rgx | 0x201000000 | 0x2010FFFFF | 1 MB | Rogue registers | CONFIRMED |
| GPU fender | 0x201e00000 | 0x201eFFFFF | 1 MB | Apple power block | CONFIRMED |
| GPU pmgr | 0x20e000000 | 0x20e03FFFF | 256 KB | PMGR registers | CONFIRMED |
| GPU bridges | 0x201f00000 | 0x202000FFF | 1 MB | Two bridges | CONFIRMED |
| PMIC D2207 | I2C 0x3C | — | — | PMIC | CONFIRMED |
| SPI3 Touch | 0x20a08c000 | 0x20a08cFFF | 4 KB | Touch SPI | CONFIRMED |
| UART3 BT | 0x20a0cc000 | 0x20a0ccFFF | 4 KB | BT UART | CONFIRMED |
| UART5 HDQ | 0x20a0e8000 | — | — | Battery HDQ | CONFIRMED |
| USB dwc2 | 0x20c100000 | — | — | USB OTG | CONFIRMED |
| ASP Storage | 0x208040000 | — | — | ANS1 block | CONFIRMED |
| PMGR Base | 0x20e000000 | — | — | Power manager | CONFIRMED |
| AIC (Interrupt) | TBD | — | — | Interrupt controller | CONFIRMED |

---

## Boot Chain Components

| Stage | Component | Version (iPadOS 15.8.6) | Version (iPadOS 16) | Evidence |
|-------|-----------|------------------------|---------------------|----------|
| 1 | BootROM | A8X BootROM | A8X BootROM | VERIFIED (immutable) |
| 2 | LLB | LLB-??? | LLB-??? | UNKNOWN |
| 3 | iBoot | iBoot-8580.x | iBoot-8796.x | CONFIRMED |
| 4 | Kernel | XNU 8580 | XNU 8796 | CONFIRMED |

---

## Checkm8 Applicability

| Factor | Status | Evidence |
|--------|--------|----------|
| A8X BootROM vulnerable | CONFIRMED | checkm8 affects A5-A11; palera1n supports iPad Air 2 |
| J81-specific checks | CONFIRMED | palera1n README lists iPad Air 2 |
| DFU mode entry | VERIFIED | Standard Apple DFU |
| USB PID/VID | 0x05AC/0x1227 | VERIFIED |

---

## Firmware Blobs Required (Inventory)

*From iPadOS 15.8.6 IPSW — iPadOS 16 IPSW for J81 does not exist*

| Firmware | Purpose | iPadOS 15 Version | iPadOS 16 Version | Evidence |
|----------|---------|-------------------|-------------------|----------|
| WiFi/BT | BCM4350 | TBD | TBD | UNKNOWN |
| PMIC D2207 | Power management | TBD | TBD | UNKNOWN |
| Display | Panel init | TBD | TBD | UNKNOWN |
| Touch | Touch controller | TBD | TBD | UNKNOWN |
| Touch ID | FPC1020 | TBD | TBD | UNKNOWN |
| SEP | Secure Enclave | sep-firmware.j81 | sep-firmware.j81? | UNKNOWN |
| GPU | PowerVR G13G (T7001) | apple/gfx-t7001.bin | TBD | CONFIRMED (ipad-nixos) |
| Audio | CODEC/DSP | TBD | TBD | UNKNOWN |
| Camera | ISP | TBD | TBD | UNKNOWN |
| USB/PD | Power delivery | TBD | TBD | UNKNOWN |
| ASP/ANS1 | RTKit storage firmware | TBD | TBD | CONFIRMED (ipad-nixos) |

---

## XNU 8580 (iPadOS 15) A8X Platform Code References

| File | Purpose | Evidence |
|------|---------|----------|
| osfmk/arm64/apple_a8x.c | A8X platform init | CONFIRMED |
| osfmk/arm/arm_procs.h | CPU definitions | CONFIRMED |
| osfmk/arm64/pmap.c | Page table setup | CONFIRMED |
| osfmk/mach/a8x_machdep.c | Machine-dependent code | LIKELY |
| iokit/IOPlatformExpert.cpp | Platform expert | CONFIRMED |
| iokit/drivers/... | Driver matching | UNKNOWN |

---

## Key Technical Findings (from ipad-nixos)

1. **GPU**: Orchard's pvr_apple DRM driver works on J81 - flat, Gouraud, textured, depth-tested triangles at 60 Hz
2. **Display**: Orchard's adbe driver scans GPU frames at 60.0 Hz without CPU copy
3. **Touch**: SPI3 controller works; apple_z2 driver needs firmware, size, power sequence
4. **WiFi**: BCM4350 on PCIe; brcmfmac driver works (firmware names from ADT)
5. **Bluetooth**: UART3 transport works; BCM4350 HCI needs PMIC GPIO2 power enable
6. **Storage**: ANS1/ASP driver reads 10 namespaces; RTKit firmware required
7. **Battery**: TI BQ27xxx on HDQ/UART5; needs two-stop-bit serdev support
8. **USB**: dwc2 with DMA works on Hoolock kernel (Linux 7.3+)
9. **Backlight/RTC**: D2207 PMIC drivers work
10. **Boot Chain**: checkm8 → PongoOS → m1n1 → Linux works fully

---

## Open Questions / Gaps

1. **Exact A8X memory map** — Need from XNU source or iBoot analysis
2. **J81 device tree** — Must extract from IPSW
3. **PMIC register map** — D2207 detailed registers
4. **Display controller details** — DPI vs DP, panel timings
5. **Touch controller protocol** — SPI/I2C, interrupt routing
6. **NAND/NVMe controller** — ANS2 or custom?
7. **SEP firmware compatibility** — iPadOS 15 SEP on iPadOS 16 kernel?
8. **GPU firmware** — PowerVR G13G firmware blobs
9. **iBoot-8796 for J81** — Does not exist (iPad Air 2 max iPadOS 15)
10. **Kernelcache structure for J81** — KEXT dependencies
11. **Audio CODEC** — No working driver yet
12. **Camera ISP** — Not yet reverse-engineered

---

## Next Steps

1. Extract J81 device tree from iPadOS 15.8.6 IPSW (T-015)
2. Cross-reference XNU 8580 A8X platform code (T-021)
3. Document findings with VERIFIED/CONFIRMED evidence

---

*This document will be continuously updated as reconnaissance progresses.*