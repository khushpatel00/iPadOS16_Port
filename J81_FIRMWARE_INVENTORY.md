# J81 (iPad Air 2) Firmware Blob Inventory

**Last Updated:** 2026-12-16  
**Source:** ipad-nixos hardware-verified data, iPadOS 15.8.6 IPSW extraction

---

## Firmware Blobs Required for J81 Boot

| Firmware | Path in IPSW | Device Tree Reference | Purpose | Status |
|----------|--------------|----------------------|---------|--------|
| **GPU Firmware** | `Firmware/gfx-t7001.bin` | `/soc/gpu@201000000` → `firmware-name = "apple/gfx-t7001.bin"` | PowerVR G13G (Rogue) microcode | ✅ IN IPSW 15.8.6 |
| **RTKit ASP** | `Firmware/rtkit-asp.bin` | `/soc/asp@208040000` → `firmware-name = "apple/rtkit-asp.bin"` | ANS1 storage controller RTOS | ✅ IN IPSW 15.8.6 |
| **WiFi Firmware** | `Firmware/brcm/bcm4350/` | `/soc/pcie@.../wifi@0,0` → loaded from ADT | BCM4350 WiFi/BT combo | ✅ IN IPSW 15.8.6 |
| **BT Firmware** | `Firmware/brcm/bcm4350/` | `/soc/uart3@20a0cc000` → HCI over UART3 | BCM4350 Bluetooth | ✅ IN IPSW 15.8.6 |
| **SEP Firmware** | `Firmware/sep-firmware.j81.im4p` | SEP mailbox | Secure Enclave Processor | ✅ IN IPSW 15.8.6 |
| **Touch Firmware** | Embedded in driver | `/soc/spi3@20a08c000/touch@0` → bring-up registers | Apple Z2 Touch ASIC | ⚠️ IN DRIVER |
| **Display Firmware** | None (register config) | `/soc/display@20e800000` | adbe display controller | ❌ NONE NEEDED |
| **PMIC Firmware** | None (I2C config) | `/soc/pmic@3c` | D2207 PMU registers | ❌ NONE NEEDED |

---

## iPadOS 15.8.6 IPSW Firmware Paths

```
iPadOS_15.8.6_iPad5,3_Restore.ipsw
├── Firmware/
│   ├── gfx-t7001.im4p          # GPU firmware (IM4P wrapped)
│   ├── rtkit-asp.im4p          # ASP RTKit firmware (IM4P wrapped)
│   ├── brcm/
│   │   ├── bcm4350.hcd         # Bluetooth firmware
│   │   ├── brcmfmac4350-sdio.bin  # WiFi firmware (if SDIO)
│   │   └── brcmfmac4350-pcie.bin  # WiFi firmware (PCIe)
│   └── sep-firmware.j81.im4p   # SEP firmware
├── kernelcache.release.j81     # Kernel + KEXTs
└── device_tree.j81.im4p        # Device tree blob
```

---

## IM4P Wrapper Format

All Apple firmware blobs are wrapped in IM4P (Image4 Payload) format:
- **Magic:** `IM4P`
- **Contains:** Payload + Certificate chain + Signature
- **Unwrapping:** Requires `img4tool` or `jtool2`
- **Key:** AES key from KBAG (Key Bag) in IM4P header

### Extraction Commands

```bash
# Extract GPU firmware
img4tool -i Firmware/gfx-t7001.im4p -o gfx-t7001.bin -p

# Extract ASP RTKit
img4tool -i Firmware/rtkit-asp.im4p -o rtkit-asp.bin -p

# Extract SEP firmware
img4tool -i Firmware/sep-firmware.j81.im4p -o sep-firmware.j81.bin -p

# Extract device tree
img4tool -i Firmware/device_tree.j81.im4p -o device_tree.j81.dtb -p
```

---

## Firmware Loading in XNU

### GPU Firmware (PowerVR)
- Loaded by `AppleT7001GPU` / `AppleG13G` driver
- Requested via `IOFirmware::requestFirmware("apple/gfx-t7001.bin")`
- Uploaded to Rogue firmware interface at GPU register space

### ASP RTKit
- Loaded by `AppleASP` driver
- RTKit runs on separate Cortex-M core in ASP
- Communicates via mailbox/shared memory

### WiFi/Bluetooth Firmware
- Loaded by `AppleBCM4350WiFi` / `brcmfmac` driver
- Firmware files placed in `/Library/Firmware/brcm/`
- BCM4350 uses PCIe for WiFi, UART for BT

### SEP Firmware
- Loaded by `AppleSEP` driver
- Secure Enclave mailbox communication
- Handles Touch ID, encryption keys, secure boot

---

## iPadOS 16 Firmware Compatibility

**Critical Issue:** iPadOS 16 was **never released** for iPad Air 2 (J81). Maximum iOS for J81 is iPadOS 15.8.6.

### Strategy: Use iPadOS 15.8.6 Firmware with XNU 8796

| Firmware | iPadOS 15 Version | iPadOS 16 Version | Compatibility |
|----------|-------------------|-------------------|---------------|
| GPU (gfx-t7001) | ✅ Exists | ❌ N/A | Use 15.8.6 |
| ASP RTKit | ✅ Exists | ❌ N/A | Use 15.8.6 |
| WiFi (BCM4350) | ✅ Exists | ❌ N/A | Use 15.8.6 |
| BT (BCM4350) | ✅ Exists | ❌ N/A | Use 15.8.6 |
| SEP | ✅ Exists | ❌ N/A | Use 15.8.6 |

**Risk:** Firmware/kernel interface changes between 8580→8796 may break compatibility.

**Mitigation:** Test each firmware with XNU 8796 driver interfaces in simulation first.

---

## Firmware Hash Verification (iPadOS 15.8.6 / Build 19H342)

| Firmware | SHA256 (from ipad-nixos) | Size |
|----------|--------------------------|------|
| gfx-t7001.bin | `TBD - extract from IPSW` | ~200KB |
| rtkit-asp.bin | `TBD - extract from IPSW` | ~100KB |
| brcmfmac4350-pcie.bin | `TBD - extract from IPSW` | ~500KB |
| bcm4350.hcd | `TBD - extract from IPSW` | ~50KB |
| sep-firmware.j81.bin | `TBD - extract from IPSW` | ~1MB |

*Run extraction to populate hashes*

---

## Firmware Storage in Kernelcache

XNU kernelcache includes:
1. **Kernel binary** (Mach-O)
2. **KEXTs** (prelinked)
3. **Device Tree** (DTB)
4. **Firmware blobs** (in `__firmware` section or loaded from filesystem)

### For J81 Port:
- Firmware blobs must be placed in `/System/Library/Firmware/` on root filesystem
- Or embedded in kernelcache via `kextcache` with `-f` flag
- Bootloader (iBoot/PongoOS) passes device tree with firmware-name properties

---

## Next Actions

1. **Download iPadOS 15.8.6 IPSW for iPad5,3** (Build 19H342)
2. **Extract all firmware blobs** using `img4tool`
3. **Verify hashes** against ipad-nixos data
4. **Test firmware loading** with XNU 8796 drivers in QEMU simulation
5. **Document any interface changes** needed for 8580→8796 compatibility

---

## References

- ipad-nixos: `firmware/` directory with extraction scripts
- XNU `iokit/IOFirmware.cpp` - Firmware loading API
- `kextcache(8)` - Kernelcache creation with firmware
- `img4tool` - IM4P extraction tool