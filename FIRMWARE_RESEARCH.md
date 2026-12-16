# Firmware Research: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Status:** INITIAL — Awaiting IPSW extraction and analysis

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

## J81 Firmware Inventory (from iPadOS 15.8.6 IPSW)

*Pending extraction — entries are placeholders based on typical A8X device firmware*

| Firmware Component | IMG4 Name | Target Hardware | iPadOS 15 Version | iPadOS 16 Version | Evidence |
|--------------------|-----------|-----------------|-------------------|-------------------|----------|
| **Boot Components** | | | | | |
| BootROM | (in ROM) | A8X BootROM | Immutable | Immutable | VERIFIED |
| LLB | LLB.j81.img4 | LLB | TBD | TBD | UNKNOWN |
| iBoot | iBoot.j81.img4 | iBoot | iBoot-8580 | N/A | CONFIRMED |
| **SEP** | | | | | |
| SEP Firmware | sep-firmware.j81.img4 | Secure Enclave | TBD | TBD | UNKNOWN |
| SEP OS | sep-firmware.j81.img4 | SEP OS | TBD | TBD | UNKNOWN |
| **Baseband/Modem** | | | | | |
| N/A | — | Wi-Fi only | — | — | VERIFIED |
| **WiFi/Bluetooth** | | | | | |
| WiFi Firmware | brcmfw.img4? | BCM43455 WiFi | TBD | TBD | UNKNOWN |
| BT Firmware | brcmbt.img4? | BCM43455 BT | TBD | TBD | UNKNOWN |
| **PMIC** | | | | | |
| PMIC Firmware | pmic-firmware.img4? | Main PMIC | TBD | TBD | UNKNOWN |
| Charger Firmware | charger-firmware.img4? | Charging IC | TBD | TBD | UNKNOWN |
| **Display** | | | | | |
| Display Controller | display-firmware.img4? | DPHY/Display | TBD | TBD | UNKNOWN |
| Panel Init | panel-firmware.img4? | LCD Panel | TBD | TBD | UNKNOWN |
| **Touch** | | | | | |
| Touch Controller | touch-firmware.img4? | Touch IC | TBD | TBD | UNKNOWN |
| Touch ID | touchid-firmware.img4? | FPC1020 | TBD | TBD | UNKNOWN |
| **Storage** | | | | | |
| NAND/ANS Firmware | ans-firmware.img4? | Storage Controller | TBD | TBD | UNKNOWN |
| **GPU** | | | | | |
| PowerVR Firmware | gpu-firmware.img4? | G13G GPU | TBD | TBD | UNKNOWN |
| **Audio** | | | | | |
| Audio CODEC | audio-firmware.img4? | Audio CODEC | TBD | TBD | UNKNOWN |
| DSP | dsp-firmware.img4? | Audio DSP | TBD | TBD | UNKNOWN |
| **Camera** | | | | | |
| ISP Firmware | isp-firmware.img4? | Image Signal Proc | TBD | TBD | UNKNOWN |
| **Sensors** | | | | | |
| Sensor Hub | sensor-firmware.img4? | Sensor Hub MCU | TBD | TBD | UNKNOWN |
| **USB/PD** | | | | | |
| USB PHY | usb-firmware.img4? | USB PHY | TBD | TBD | UNKNOWN |
| PD Controller | pd-firmware.img4? | PD Controller | TBD | TBD | UNKNOWN |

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
| WiFi/BT | LIKELY OK | MEDIUM | Broadcom firmware often backward compatible |
| PMIC | UNKNOWN | HIGH | Power sequencing critical |
| Display | LIKELY OK | MEDIUM | Panel timings static |
| Touch | LIKELY OK | MEDIUM | Protocol stable |
| Touch ID | UNKNOWN | HIGH | SEP-dependent |
| Storage | LIKELY OK | LOW | ANSI/NVMe standard |
| GPU | UNKNOWN | HIGH | PowerVR firmware may need kernel match |
| Audio | LIKELY OK | LOW | CODEC init standard |
| Camera | LIKELY OK | LOW | ISP firmware stable |
| USB/PD | LIKELY OK | MEDIUM | PD negotiation may vary |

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
- PowerVR G13G firmware loaded by kernel driver
- Firmware version tied to kernel driver version
- iPadOS 16 GPU driver (if exists) expects firmware version Z
- iPadOS 15 provides version W
- **Mismatch → GPU init fails, no graphics acceleration**

**Research Needed**: PowerVR firmware versioning, driver-firmware contract

### 3. PMIC Firmware (HIGH RISK)
- PMIC controls all power rails
- Incorrect firmware → device won't boot, hardware damage risk
- Sleep/wake sequences firmware-dependent
- **Mismatch → boot failure, instability, no sleep/wake**

**Research Needed**: PMIC model, firmware interface, update mechanism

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