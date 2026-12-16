# Firmware Research: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Status:** UPDATED — Key firmware components identified from ipad-nixos

---

## Firmware Architecture Overview

iOS/iPadOS firmware components are packaged as IMG4 containers (signed, encrypted) within IPSW. Each component targets a specific hardware block.

### IMG4 Format
```
IMG4 Container
├── IM4M (magic)
├── IM4P (payload) — encrypted/compressed firmware
├── IM4K (keybag) — encryption keys (KBAG)
├── IM4S (signature) — RSA/PKCS#1 signature
└── IM4R (certificate) — Apple certificate chain
```

### Firmware Loading in XNU
1. Kernel/IOKit identifies device needing firmware
2. Firmware request sent to userspace (firmware daemon)
3. Firmware loaded from `/usr/share/firmware/` or kernelcache
4. IOKit driver writes firmware to hardware via registers/DMA
5. Hardware acknowledges initialization complete

---

## J81 Firmware Inventory (from ipad-nixos hardware analysis)

*Validated by ipad-nixos hardware testing — entries marked CONFIRMED are hardware-verified*

| Firmware Component | IMG4 Name | Target Hardware | iPadOS 15 Version | iPadOS 16 Version | Evidence |
|--------------------|-----------|-----------------|-------------------|-------------------|----------|
| **Boot Components** | | | | | |
| BootROM | (in ROM) | A8X BootROM | Immutable | Immutable | VERIFIED |
| LLB | LLB.j81.img4 | LLB | TBD | N/A | UNKNOWN |
| iBoot | iBoot.j81.img4 | iBoot | iBoot-8580 | N/A | CONFIRMED |
| **SEP** | | | | | |
| SEP Firmware | sep-firmware.j81.img4 | Secure Enclave | TBD | TBD | UNKNOWN |
| SEP OS | sep-firmware.j81.img4 | SEP OS | TBD | TBD | UNKNOWN |
| **Baseband/Modem** | | | | | |
| N/A | — | Wi-Fi only | — | — | VERIFIED |
| **WiFi/Bluetooth** | | | | | |
| WiFi Firmware | (from ADT) | BCM4350 WiFi | TBD | TBD | CONFIRMED (ipad-nixos: brcmfmac reads from ADT) |
| BT Firmware | (from ADT) | BCM4350 BT | TBD | TBD | CONFIRMED (ipad-nixos: hci0 registers) |
| **PMIC** | | | | | |
| PMIC Firmware | (in D2207) | D2207 PMIC | TBD | TBD | CONFIRMED (ipad-nixos: RTC/backlight/charger working) |
| Charger Firmware | (in D2207) | D2207 Charger | TBD | TBD | CONFIRMED (ipad-nixos: charge control via 0x04c0) |
| **Display** | | | | | |
| Display Controller | (in adbe) | adbe display | TBD | TBD | CONFIRMED (ipad-nixos: 60 Hz scanout) |
| Panel Init | (in ADT) | LCD Panel | TBD | TBD | CONFIRMED |
| **Touch** | | | | | |
| Touch Controller | (in SPI flash?) | Apple Z2 ASIC | TBD | TBD | CONFIRMED (ipad-nixos: bring-up sequence known) |
| Touch ID | (in SEP) | FPC1020 | TBD | TBD | CONFIRMED |
| **Storage** | | | | | |
| RTKit/ASP Firmware | (in firmware) | ANS1/ASP | TBD | TBD | CONFIRMED (ipad-nixos: 10 namespaces, RTKit traffic) |
| **GPU** | | | | | |
| PowerVR Firmware | apple/gfx-t7001.bin | T7001 GPU | TBD | TBD | CONFIRMED (ipad-nixos: driver keys layout on hash) |
| **Audio** | | | | | |
| Audio CODEC | (unknown) | Audio CODEC | TBD | TBD | OPEN (ipad-nixos: no sound card) |
| DSP | (unknown) | Audio DSP | TBD | TBD | OPEN |
| **Camera** | | | | | |
| ISP Firmware | (unknown) | Image Signal Proc | TBD | TBD | UNKNOWN |
| **Sensors** | | | | | |
| Sensor Hub | (unknown) | Sensor Hub MCU | TBD | TBD | PARTIAL (light sensor working) |
| **USB/PD** | | | | | |
| USB PHY | (in DWC2) | USB OTG | TBD | TBD | CONFIRMED (ipad-nixos: DWC2 DMA working) |
| PD Controller | (unknown) | PD Controller | TBD | TBD | UNKNOWN |

---

## Firmware Extraction Process

### From IPSW
```bash
# 1. Unzip IPSW
unzip iPadOS_15.8.6_iPad5,3_Restore.ipsw -d /tmp/ipsw_15/

# 2. List firmware files
ls -la /tmp/ipsw_15/Firmware/

# 3. Extract IMG4 payloads
# Use img4tool: img4tool -e input.img4 output.bin
# Use ipwndfu tools for decryption if keys known
```

### Key Resources for Decryption
- `img4tool` — IMG4 manipulation
- `ipwndfu` — AES keys for older devices
- `tsschecker` — SHSH blobs for version verification
- AES keys for J81 (may be public for iPadOS 15)

---

## Firmware Compatibility Matrix

| Component | iPadOS 15 Firmware on iPadOS 16 Kernel | Risk | Mitigation |
|-----------|----------------------------------------|------|------------|
| SEP Firmware | UNKNOWN | HIGH | Test early; SEP protocol may change |
| WiFi/BT (BCM4350) | LIKELY OK | LOW | ipad-nixos uses iPadOS 15 firmware with Linux kernel |
| PMIC (D2207) | LIKELY OK | LOW | ipad-nixos: RTC/backlight/charger working with iPadOS 15 firmware |
| Display (adbe) | LIKELY OK | LOW | Panel timings static; ipad-nixos 60 Hz scanout |
| Touch (Z2) | LIKELY OK | MEDIUM | Bring-up sequence known; needs firmware blob |
| Touch ID | UNKNOWN | HIGH | SEP-dependent |
| Storage (ANS1/RTKit) | LIKELY OK | LOW | ipad-nixos: RTKit firmware works with Linux |
| GPU (T7001) | UNKNOWN | HIGH | Firmware hash-matched by driver; ipad-nixos has blob |
| Audio | UNKNOWN | MEDIUM | No working driver yet |
| Camera | UNKNOWN | LOW | Deferred |
| USB/PD (DWC2) | LIKELY OK | LOW | ipad-nixos: DWC2 DMA working |

---

## Critical Firmware Challenges

### 1. SEP Firmware Compatibility (HIGHEST RISK)
- SEP runs independent OS (SEPOS)
- Communicates with kernel via mailbox/shared memory
- Protocol version negotiated at boot
- iPadOS 16 kernel expects SEPOS version X
- iPadOS 15 SEP provides version Y
- **Mismatch → Touch ID broken, Keychain broken, Secure Boot affected**

**Research Needed**: SEP mailbox protocol, version negotiation, backward compatibility

### 2. GPU Firmware (HIGH RISK)
- PowerVR G13G (T7001) firmware loaded by kernel driver
- Firmware version tied to kernel driver version
- File: `apple/gfx-t7001.bin` (extracted by ipad-nixos)
- Driver keys firmware layout on hash
- **Mismatch → GPU init fails, no graphics acceleration**

**Research Needed**: PowerVR firmware versioning, driver-firmware contract

### 3. PMIC Firmware (MEDIUM RISK - MITIGATED)
- PMIC (D2207) firmware appears to be in ROM/OTP
- ipad-niosos confirms RTC/backlight/charger working with iPadOS 15 state
- Register `0x04c0` charge control works
- **No firmware update needed for basic operation**

### 4. Touch Firmware (MEDIUM RISK)
- Apple Z2 touch ASIC needs firmware blob
- Bring-up sequence known (from AppleMultitouchSPIJ82.kext)
- KLCT PMGR gate: 8µs enable, 100µs disable, 32.768 kHz
- **Need touch firmware blob from IPSW**

---

## Firmware Loading in XNU (IOKit)

### Standard Flow
```cpp
// In driver's probe/attach:
IOBufferMemoryDescriptor *fw = IOBufferMemoryDescriptor::withCapacity(size, kIODirectionOutbound);
firmware_data = fw->getBytesNoCopy();
// Request firmware from userspace via IOFirmware
// Or load from kernelcache __firmware section
```

### Kernelcache Embedded Firmware
- Some firmware embedded in kernelcache `__firmware` section
- Accessed via `PE_get_firmware()` or similar
- For development: can embed test firmware in custom kernelcache

### Userspace Firmware Daemon
- `firmwared` (launchd job)
- Serves firmware from `/usr/share/firmware/`
- Requires valid code signatures

---

## Development Approach for Firmware

### Phase 1: Inventory (Current)
- Extract all IMG4 from iPadOS 15.8.6 J81 IPSW
- Catalog each with target hardware, version, size
- Identify which are in kernelcache vs standalone

### Phase 2: Compatibility Testing
- Build XNU 8796 with iPadOS 15 firmware
- Test each driver's firmware loading
- Log success/failure per component

### Phase 3: Firmware Modification (If Needed)
- Only if absolutely necessary
- Requires Apple signing keys (unavailable)
- Alternative: binary patch firmware (checksums!)
- **Risk: BRICK DEVICE** — Only with explicit approval

### Phase 4: SEP Deep Dive
- Analyze SEP-mailbox communication
- Determine protocol version requirements
- Test iPadOS 15 SEP with iPadOS 16 kernel

---

## Firmware Tools Needed

| Tool | Purpose | Status |
|------|---------|--------|
| img4tool | IMG4 extract/create | PENDING INSTALL |
| ipwndfu | AES keys, decryption | PENDING CLONE |
| tsschecker | SHSH verification | PENDING INSTALL |
| irecovery | Device communication | PENDING INSTALL |
| jtool2 | Mach-O/IMG4 analysis | PENDING INSTALL |

---

## Next Steps

1. Obtain iPadOS 15.8.6 IPSW for iPad5,3 (J81)
2. Extract and catalog all Firmware/*.img4 files
3. Decrypt/analyze key firmware (SEP, PMIC, GPU, WiFi)
4. Document versions and target hardware
5. Plan compatibility test matrix

---

*Update as firmware extraction and analysis progresses.*