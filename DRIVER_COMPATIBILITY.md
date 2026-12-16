# Driver Compatibility: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Status:** UPDATED — Hardware-verified driver list from ipad-nixos

---

## Driver Porting Strategy

**Principle**: Do NOT assume Linux drivers can directly operate under XNU. XNU uses IOKit (C++), different driver model, different memory management, different power management. Linux drivers are reference only for register maps and initialization sequences.

**Approach**:
1. Analyze iPadOS 15 J81 KEXTs (from kernelcache) for reference implementations
2. Cross-reference with XNU 8796 IOKit APIs
3. **Use ipad-nixos hardware-verified register maps and initialization sequences as primary reference**
4. Implement/adapt using XNU patterns
5. Test incrementally

---

## Driver Inventory (HARDWARE-VERIFIED by ipad-nixos)

| Driver | Linux Driver | iPadOS 15 KEXT | iPadOS 16 KEXT | Status | Priority | Notes |
|--------|--------------|----------------|----------------|--------|----------|-------|
| PMIC | `apple-d2207-pmu` | AppleD2207PMU? | ? | CONFIRMED | CRITICAL | D2207 @ I2C 0x3C, RTC/backlight/charger working |
| Display | `adbe` (Orchard) | AppleDisplay? | ? | CONFIRMED | CRITICAL | 60 Hz scanout, no CPU copy |
| Touch | `spi-apple` + `apple_z2` | AppleTouch? | ? | CONFIRMED | CRITICAL | SPI3 @ 0x20a08c000, IRQ 155, CS0 PIN51 func 1 |
| Touch ID | (via SEP) | AppleTouchID? | ? | CONFIRMED | HIGH | FPC1020, SEP communication |
| Storage | `ans1` (Nick Chan) | AppleASP? | ? | CONFIRMED | CRITICAL | ANS1 @ 0x208040000, 10 namespaces, RTKit fw |
| GPU | `pvr_apple` (Orchard) | AppleGPU? | ? | CONFIRMED | HIGH | T7001 @ 0x201000000, 365-550 MHz, Rogue |
| WiFi | `brcmfmac` | AppleWiFi? | ? | CONFIRMED | HIGH | BCM4350 PCIe Port 1, firmware from ADT |
| Bluetooth | `hci_uart` + `btbcm` | AppleBluetooth? | ? | CONFIRMED | HIGH | BCM4350 on UART3, needs PMIC GPIO2 |
| Audio | (none working) | AppleAudio? | ? | OPEN | MEDIUM | No sound card yet (ipad-nixos open) |
| Camera | (not started) | AppleCamera? | ? | UNKNOWN | LOW | ISP, sensors |
| Sensors | `iio` drivers | AppleSensors? | ? | PARTIAL | MEDIUM | Light sensor working, others unknown |
| USB | `dwc2` | AppleUSB? | ? | CONFIRMED | MEDIUM | DWC2 with DMA (Hoolock kernel) |
| SEP | (via mailbox) | AppleSEP? | ? | UNKNOWN | HIGH | Mailbox/shared memory |

---

## PMIC Driver (AppleD2207PMU) - HARDWARE VERIFIED

### Function
- Voltage regulation (CPU, GPU, RAM, peripherals)
- Battery charging management (D2207 integrated charger)
- Power sequencing (on/off/sleep)
- Thermal management
- Fuel gauge (via HDQ on UART5)
- RTC
- Backlight control (PWM)

### Hardware Details (ipad-nixos verified)
- **Compatible**: `apple,d2207-pmu`
- **Interface**: I2C @ 0x3C
- **Registers Verified**:
  - `0x04c0` — Input current limit (100/500/1000/2100/2400 mA) — **WRITABLE, CHANGES CHARGE CURRENT**
  - `0x0010` bit 2 — USB input current suspend bit
  - `0x03e6` / `0x0402` — GPIO2 (Bluetooth power enable)
  - `0x04cf` — Constant charge current max
- **Charging**: 1000 mA (0x4a) achieves `Charging` status, net ~100-115 mA charge rate
- **Backlight**: PWM via PMIC, visually confirmed dimming
- **RTC**: Sets system clock from hardware time

### XNU 8796 Adaptation
- IOPMPowerSource / IOPMBattery
- IOPlatformPowerManagement
- Driver matching via device tree `compatible = "apple,d2207-pmu"`
- **Key insight**: `0x04c0` is the primary charge control register; `0x0010` bit 2 suspends USB input

---

## Display Driver (AppleT7001Display / adbe) - HARDWARE VERIFIED

### Function
- Display controller initialization (adbe - Apple Display Backend Engine)
- Panel timing (2048×1536 @ 60Hz)
- Framebuffer scanout from GPU (zero-copy)
- Backlight control (via PMIC PWM)
- Brightness/gamma

### Hardware Details (ipad-nixos verified)
- **Compatible**: `apple,t7001-adbe`
- **Driver**: Orchard's `adbe` DRM driver
- **Scanout**: 60.0 Hz KMS flips, zero CPU copy
- **GPU Integration**: Scans GPU frames directly (pvr_apple → adbe)
- **Panel**: 9.7" 2048×1536 IPS

### XNU 8796 Adaptation
- IOFramebuffer / IODisplay
- IOGraphicsFamily
- **Port Orchard's adbe kernel driver** to XNU IOKit
- Backlight via PMIC D2207 PWM

---

## Touch Driver (AppleS5L8960XSPI + AppleZ2Touch) - HARDWARE VERIFIED

### Function
- SPI3 controller communication
- Touch ASIC (Apple Z2) bring-up
- Touch event processing
- Gesture recognition
- Coordinate transformation
- Interrupt handling

### Hardware Details (ipad-nixos verified)
- **SPI3 Controller**: `apple,s5l8960x-spi` @ 0x20a08c000, IRQ 155
- **CS0 Pinmux**: PIN51 function 1 (periph1) — **CONFIRMED on hardware**
- **Touch ASIC**: Apple Z2 (FPC?) — compatible `apple,j81-touchscreen`
- **Bring-up Sequence** (from AppleMultitouchSPIJ82.kext):
  - `ref-clk-div-addr/-val`
  - `const-cal-addr/-val` (swapped based on chip version)
  - `clk32-clock-enable-addr/-val` (when non-zero)
- **KLCT (PMGR Gate)**: 8µs enable, 100µs disable, 32.768 kHz target (divisor 732 @ 24 MHz)
- **PMGR Gate Index**: Not yet pinned — but may not block bring-up

### XNU 8796 Adaptation
- IOHIDFamily
- AppleMultitouchDriver
- **Port Linux `spi-apple.c` + `apple_z2.c` to XNU IOKit**
- **Critical**: Add `apple,j81-touchscreen` to match tables to avoid NULL deref

---

## Storage Driver (AppleASP / ans1) - HARDWARE VERIFIED

### Function
- NAND controller management (ANS1 / ASP - Apple Storage Processor)
- RTKit firmware communication
- Wear leveling, ECC
- Partition management (10 namespaces)
- Encryption (APFS)

### Hardware Details (ipad-nixos verified)
- **Compatible**: `apple,asp` (ANS1)
- **Register Base**: 0x208040000
- **Namespaces (10)**: EFFACE, NVRAM, SYSCFG, PANICLOG, LLB, UTILDM, CTRLBITS, FW, DM, USERAREA
- **USERAREA**: 128 GB (example), read-only mount working
- **RTKit Firmware**: Required for ASP operation (EFFACE/NVRAM/SYSCFG/PANICLOG/LLB/UTILDM/CTRLBITS/FW/DM traffic)
- **Apple's ASP Driver**: `com.apple.driver.ASPSupportNodes`, `AppleStorageProcessorNodes-195.3.1` (iOS 8.1 kernelcache)

### XNU 8796 Adaptation
- IOStorageFamily
- **Port Linux `ans1` driver** (Nick Chan's work) to XNU IOKit
- **Critical**: Remove unconditional write unlock, mark all namespaces read-only initially
- **Apple's behavior**: `SetWritable` called conditionally, not unconditionally

---

## GPU Driver (AppleT7001GPU / pvr_apple) - HARDWARE VERIFIED

### Function
- GPU initialization (PowerVR G13G / T7001 / Rogue)
- Memory management (VRAM/GTT/BIF)
- Command submission (CDM/TDM/PDS)
- Interrupt handling (IRQ 134-138)
- Power management (PMGR gate 124 - PS_GFX)
- Firmware loading (`apple/gfx-t7001.bin`)

### Hardware Details (ipad-nixos verified)
- **Compatible**: `apple,t7001-gpu`
- **Register Base**: 0x201000000
- **Register Regions**:
  - `rgx` (Rogue): 0x201000000 - 0x2010FFFFF (1 MB)
  - `fender` (Apple power): 0x201e00000 - 0x201eFFFFF (1 MB)
  - `pmgr` (PS_GFX): 0x20e000000 - 0x20e03FFFF (256 KB)
  - `bridges` (2x): 0x201f00000 - 0x202000FFF (1 MB)
- **Interrupts**: AIC_IRQ 134, 135, 136, 137, 138 (firmware SW_SET)
- **Firmware**: `apple/gfx-t7001.bin` (extracted, driver keys layout on hash)
- **OPP Table**: 365/450/500/550 MHz + half-clock states
- **Power Domain**: PS_GFX (PMGR gate 124), PS_DWI must stay always-on
- **No DART/IOMMU**: GPU uses own Rogue MMU (BIF_CAT_BASE0), 36-bit DMA mask

### XNU 8796 Adaptation
- **Port Orchard's `pvr_apple` kernel driver** to XNU IOKit
- **Kernel portion only**: DRM/KMS driver, memory management, command submission
- **Userspace**: Mesa PVR driver (Orchard's Mesa A8 Vulkan)
- **Key insight**: Kernel driver achieves 60 Hz scanout with zero-copy

---

## WiFi/BT Driver (AppleBCM4350 / brcmfmac) - HARDWARE VERIFIED

### Function
- BCM4350 WiFi (PCIe) + BT (UART3)
- Firmware loading
- MAC/PHY configuration
- 802.11ac / BT 4.2
- Coexistence

### Hardware Details (ipad-nixos verified)
- **WiFi**: BCM4350 on **PCIe Port 1** (not SDIO!)
- **BT**: BCM4350 on **UART3** @ 0x20a0cc000
- **PCIe Controller**: `apcie` @ ADT-verified addresses
- **PMIC GPIO2**: Bluetooth power enable (I2C 0x3C, register 0x03e6/0x0402)
- **Firmware**: From ADT (brcmfmac reads firmware names from device tree)
- **DART/IOMMU**: Required for PCIe (AppleDART driver)

### XNU 8796 Adaptation
- IO80211Family → port `brcmfmac` to XNU
- IOBluetoothFamily → `hci_uart` + `btbcm` for UART3 transport
- **PCIe Driver**: Port Linux `pcie-apple-t7000` (ipad-nixos stages 1-5)
- **DART Driver**: Port Linux `apple-dart` (ipad-nixos resolved: needs `power-domains = <&ps_pcie>`)

---

## Bluetooth Transport (UART3) - HARDWARE VERIFIED

### Function
- UART3 transport for BCM4350 BT controller
- HCI command/event channel
- Firmware download via HCI

### Hardware Details (ipad-nixos verified)
- **UART3 Register**: 0x20a0cc000
- **UART3 IRQ**: Verified working
- **PMIC GPIO2**: Power enable for BT radio (I2C 0x3C)
- **HCI**: `btattach` on `ttySAC1` registers `hci0`
- **Status**: `hci0` registers, but chip silent — needs PMIC GPIO2 write

### XNU 8796 Adaptation
- `AppleT7001UART` driver for UART3
- PMIC GPIO2 control via `AppleD2207PMU`
- `btbcm` firmware download via HCI

---

## Battery Driver (BQ27xxx on HDQ/UART5) - HARDWARE VERIFIED

### Function
- Battery fuel gauge (TI BQ27xxx)
- HDQ single-wire protocol over UART5
- Capacity, voltage, current, temperature reporting

### Hardware Details (ipad-nixos verified)
- **UART5 Register**: 0x20a0e8000
- **HDQ Protocol**: Single-wire, needs loopback (charger IC mux)
- **Gauge**: TI BQ27xxx — identified via live `DEVICE_TYPE` readback
- **Issue**: RX silence — charger IC HDQ mux not switched
- **Serdev Fix**: Two-stop-bit support needed (mainline lacks, samsung_tty honors CSTOPB)

### XNU 8796 Adaptation
- `AppleT7001UART` for UART5
- `AppleBQ27xxxHDQ` serdev frontend
- PMIC HDQ mux control (charger IC `k48` node)

---

## USB Driver (AppleDWC2) - HARDWARE VERIFIED

### Function
- USB 2.0 OTG (device/host)
- Gadget mode (Ethernet, serial, etc.)
- DMA support (required for bulk transfers)

### Hardware Details (ipad-nixos verified)
- **Controller**: `apple,t7001-usb` (DWC2) @ 0x20c100000
- **DMA**: **Required** — historical kernel forced PIO, failed; Hoolock kernel enables DMA, works
- **Gadget**: `g_ether` / configfs ECM/RNDIS working
- **Networking**: USB Ethernet bidirectional, 0% ping loss

### XNU 8796 Adaptation
- IOUSBHostFamily / IOUSBDeviceFamily
- Port DWC2 with DMA enabled
- Gadget drivers for development access

---

## Driver Development Checklist (UPDATED PRIORITY)

For each driver (in priority order):
- [ ] **PMIC (D2207)** — I2C 0x3C, charge control, RTC, backlight, GPIO2
- [ ] **Display (adbe)** — 60 Hz scanout, GPU frame import, PMIC backlight
- [ ] **Touch (SPI3 + Z2)** — SPI3 @ 0x20a08c000, bring-up sequence, KLCT gate
- [ ] **Storage (ASP/ANS1)** — RTKit firmware, 10 namespaces, read-only first
- [ ] **WiFi (PCIe + brcmfmac)** — PCIe controller, DART, firmware from ADT
- [ ] **Bluetooth (UART3 + PMIC GPIO2)** — HCI transport, radio power enable
- [ ] **GPU (pvr_apple)** — Rogue registers, firmware, PMGR gate 124, 36-bit DMA
- [ ] **Battery (BQ27xxx HDQ)** — UART5, HDQ mux, two-stop-bit serdev
- [ ] **USB (DWC2)** — DMA enabled, gadget support
- [ ] **SEP** — Mailbox protocol, SEP firmware compatibility
- [ ] **Audio** — CODEC, DSP (not yet working on Linux)
- [ ] **Camera** — ISP, sensors (defer)

---

## Next Steps

1. Extract J81 kernelcache from iPadOS 15.8.6 IPSW
2. Decompose kernelcache to individual KEXTs
3. Cross-reference with ipad-nixos register maps
4. Start XNU driver implementation in priority order above

---

*Updated with ipad-nixos hardware-verified driver details.*