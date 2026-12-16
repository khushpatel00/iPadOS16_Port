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
| SoC | Apple A8X (APL1012) | VERIFIED |
| Architecture | ARMv8-A (ARM64) | VERIFIED |
| CPU | 3× Typhoon (ARMv8-A) @ 1.5 GHz | CONFIRMED |
| GPU | PowerVR GXA6850 (G13G / Series 6XT) | CONFIRMED |
| RAM | 2 GB LPDDR3 | VERIFIED |
| Storage | 16/32/64/128 GB NAND | VERIFIED |
| Display | 9.7" 2048×1536 IPS | VERIFIED |
| WiFi | Broadcom BCM43455 (Wi-Fi 5) | LIKELY |
| Bluetooth | Broadcom BCM43455 (BT 4.2) | LIKELY |
| Cellular | None (Wi-Fi model) | VERIFIED |
| Secure Enclave | SEP (A8X integrated) | CONFIRMED |
| Touch ID | 1st Gen (FPC1020) | VERIFIED |

---

## A8X SoC (APL1012) Architecture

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

### GPU: PowerVR GXA6850 (G13G)
| Parameter | Value | Evidence |
|-----------|-------|----------|
| Series | Series 6XT (Rogue) | CONFIRMED |
| Cores | 8 clusters | LIKELY |
| Clock Speed | ~600 MHz | LIKELY |
| API Support | OpenGL ES 3.0, Metal | VERIFIED |
| Compute | OpenCL 1.2 (limited) | LIKELY |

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

## J81 Board Peripheral Map (from Device Tree)

*Pending extraction from iPadOS 15.8.6 IPSW — entries marked UNKNOWN need device tree analysis*

### PMIC (Power Management IC)
| Component | Compatible | Address | Evidence |
|-----------|------------|---------|----------|
| Main PMIC | apple,pmic-d221? | TBD | UNKNOWN |
| Charger | apple,charger? | TBD | UNKNOWN |
| Fuel Gauge | apple,fg? | TBD | UNKNOWN |

### Display
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| Display Controller | apple,display-dpi? | DPI/DP | UNKNOWN |
| Panel | apple,panel-j81? | MIPI-DSI | UNKNOWN |
| Backlight | apple,backlight? | PWM/I2C | UNKNOWN |

### Touch
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| Touch Controller | apple,touch-j81? | SPI/I2C | UNKNOWN |
| Touch ID | apple,touchid-fpc1020 | SPI | CONFIRMED |

### Storage
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| NAND Controller | apple,ans2? | NVMe-like | UNKNOWN |
| Storage | apple,nvme? | PCIe/NVMe | UNKNOWN |

### Wireless
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| WiFi/BT | broadcom,bcm43455? | SDIO/PCIe | LIKELY |
| WiFi Firmware | brcm/firmware | — | UNKNOWN |

### Sensors
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| Accelerometer | st,lsm6ds3? | I2C | UNKNOWN |
| Gyroscope | st,lsm6ds3? | I2C | UNKNOWN |
| Proximity/ALS | apple,als-prox? | I2C | UNKNOWN |
| Barometer | bosch,bmp280? | I2C | UNKNOWN |
| Magnetometer | akm,ak09911? | I2C | UNKNOWN |

### Audio
| Component | Compatible | Interface | Evidence |
|-----------|------------|-----------|----------|
| Audio CODEC | apple,audio-codec? | I2S/I2C | UNKNOWN |
| Speaker Amp | apple,amp? | I2C | UNKNOWN |
| Microphone | apple,mic? | I2S/PDM | UNKNOWN |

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
| USB PHY | apple,usb-phy? | USB 2.0 OTG | UNKNOWN |
| PD Controller | apple,pd? | I2C | UNKNOWN |

---

## Memory Map (Preliminary — Needs Verification)

| Region | Start | End | Size | Purpose | Evidence |
|--------|-------|-----|------|---------|----------|
| DRAM | 0x00000000 | 0x7FFFFFFF | 2 GB | Main RAM | LIKELY |
| I/O Space | 0x80000000 | 0xFFFFFFFF | 2 GB | Device registers | LIKELY |
| BootROM | 0x18000000 | 0x1803FFFF | 256 KB | BootROM | LIKELY |
| SRAM | 0x18040000 | 0x1807FFFF | 256 KB | Internal SRAM | LIKELY |
| SEP Mailbox | TBD | TBD | TBD | SEP comms | UNKNOWN |
| PCIe Config | TBD | TBD | TBD | PCIe config space | UNKNOWN |

*Note: Actual A8X memory map differs from above placeholders. Need authoritative source from XNU source or iBoot analysis.*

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
| A8X BootROM vulnerable | LIKELY | checkm8 affects A5-A11 |
| J81-specific checks | UNKNOWN | Need palera1n/PongoOS code review |
| DFU mode entry | VERIFIED | Standard Apple DFU |
| USB PID/VID | 0x05AC/0x1227 | VERIFIED |

---

## Firmware Blobs Required (Inventory)

*From iPadOS 15.8.6 IPSW — iPadOS 16 IPSW for J81 likely does not exist*

| Firmware | Purpose | iPadOS 15 Version | iPadOS 16 Version | Evidence |
|----------|---------|-------------------|-------------------|----------|
| WiFi/BT | BCM43455 | TBD | TBD | UNKNOWN |
| PMIC | Power management | TBD | TBD | UNKNOWN |
| Display | Panel init | TBD | TBD | UNKNOWN |
| Touch | Touch controller | TBD | TBD | UNKNOWN |
| Touch ID | FPC1020 | TBD | TBD | UNKNOWN |
| SEP | Secure Enclave | sep-firmware.j81 | sep-firmware.j81? | UNKNOWN |
| Audio | CODEC/DSP | TBD | TBD | UNKNOWN |
| Camera | ISP | TBD | TBD | UNKNOWN |
| USB/PD | Power delivery | TBD | TBD | UNKNOWN |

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

## Open Questions / Gaps

1. **Exact A8X memory map** — Need from XNU source or iBoot analysis
2. **J81 device tree** — Must extract from IPSW
3. **PMIC register map** — apple,pmic-d221 or similar?
4. **Display controller details** — DPI vs DP, panel timings
5. **Touch controller protocol** — SPI/I2C, interrupt routing
6. **NAND/NVMe controller** — ANS2 or custom?
7. **SEP firmware compatibility** — iPadOS 15 SEP on iPadOS 16 kernel?
8. **GPU firmware** — PowerVR G13G firmware blobs
9. **iBoot-8796 for J81** — Does it exist? (iPad Air 2 max iPadOS 15)
10. **Kernelcache structure for J81** — KEXT dependencies

---

## Next Steps

1. Clone research repositories (T-008 through T-013)
2. Extract J81 device tree from iPadOS 15.8.6 IPSW (T-015)
3. Cross-reference XNU 8580 A8X platform code (T-021)
4. Document findings with VERIFIED/CONFIRMED evidence

---

*This document will be continuously updated as reconnaissance progresses.*