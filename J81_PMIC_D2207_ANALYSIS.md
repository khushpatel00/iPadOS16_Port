# J81 PMIC (D2207) Driver Analysis for XNU

**Last Updated:** 2026-12-16  
**Source:** ipad-nixos hardware-verified research (extensive live hardware testing)

---

## Executive Summary

The D2207 PMIC on J81 (iPad Air 2) is a Dialog/Apple custom PMU at I2C address **0x3C** on bus 0. ipad-nixos has extensively reverse-engineered and hardware-verified its register map, charging control, GPIO, RTC, and backlight functions.

**Critical Finding:** The D2207 has **no public datasheet**. All knowledge comes from:
1. Live hardware register reads/writes via I2C
2. Disassembly of Apple's `AppleD2207PMU.kext` from iPadOS kernelcaches
3. Cross-referencing with unstripped iOS 10.0/10.3 `AppleDialogPMU` kexts

---

## D2207 Register Map (Hardware-Verified)

### I2C Configuration
- **Address:** 0x3C (7-bit)
- **Bus:** I2C bus 0
- **Transaction Format:** 2-byte register address + data (combined read/write)

### Key Registers (Verified by ipad-nixos)

| Register | Name | Size | Function | Verified |
|----------|------|------|----------|----------|
| `0x0010` | SYS_CTRL | 1 byte | System control, bit 2 = USB input current suspend | ✅ |
| `0x03E6` | GPIO2_DATA | 1 byte | GPIO2 output data (Bluetooth power) | ⚠️ Write ACKs but doesn't persist |
| `0x0402` | GPIO2_CTRL | 1 byte | **Corrected GPIO2 address** (not 0x03E6) | ✅ |
| `0x0403` | GPIO3_CTRL | 1 byte | GPIO3 control | ✅ |
| `0x04C0` | INPUT_CURRENT_LIMIT | 1 byte | USB input current limit (charging tier) | ✅ |
| `0x04CF` | CONST_CHARGE_CURRENT_MAX | 1 byte | Constant charge current max | ✅ |
| `0x0063` | GAUGE_STATUS | 1 byte | Battery gauge status | ✅ |
| `0x4004` | NVMEM_TIMESTAMP | 8 bytes | RTC timestamp | ✅ |

### GPIO Register Address Correction
**ipad-nixos discovered:** The `_index2GPIOAddress` function puts GPIO 0-16 at `0x0400 + i`:
- GPIO2 = `0x0402` (not `0x03E6` as initially assumed)
- GPIO3 = `0x0403`
- Writing `0x0B` to `0x0403` **persisted on hardware** ✅

### Charging Control (`0x04C0`) - FULLY DECODED
```c
// Apple's exact formula (from AppleD2207PMUPowerSource setter)
mA = (code >= 0xFE) ? 3262 : 75 + (100 * code + 7) / 8

// Charging tiers (validated on hardware):
0x02  = 100 mA   (default, too low for charging)
0x0A  = 200 mA   (helps, ~120 mA less draw)
0x1F  = 500 mA
0x3C  = 1000 mA  (ACHIEVES Charging STATUS ✅)
0x7F  = 2100 mA
0x90  = 2400 mA
```

**Hardware Result:** Writing `0x4A` (1000 mA) to `0x04C0` immediately transitions `STATUS` to `Charging` with positive current (+44000 to +76000 µA). No other register needed!

### GPIO2 (Bluetooth Power) - WRITE ISSUE
- **Register:** `0x0402` (corrected from `0x03E6`)
- **Transaction:** `i2ctransfer -f -y 0 w3@0x3c 0x04 0x02 <value>`
- **Problem:** Write ACKs but readback shows no change
- **Root Cause:** Runtime ownership/lock condition, not framing bug
- **Status:** Needs logic analyzer capture during real iPadOS Bluetooth toggle

### RTC (`0x4004`)
- 8-byte timestamp register
- Verified working on hardware (set system clock from real hardware time)

### Backlight
- PWM-controlled via D2207
- Hardware-verified: screen physically dimmed on command

---

## XNU Driver Implementation Requirements

### 1. AppleD2207PMU Driver (I2C Client)
```c
// Required in XNU:
- I2C client driver at 0x3C on bus 0
- Register read/write methods
- MFD (Multi-Function Device) cell for child drivers
```

### 2. Child Drivers (MFD Cells)
| Child | Compatible | Function |
|-------|------------|----------|
| `apple,d2207-rtc` | RTC | Time keeping |
| `apple,d2207-backlight` | PWM backlight | Display brightness |
| `apple,d2207-charger` | Power supply | Charging control |
| `apple,d2207-gpio` | GPIO controller | GPIO2 (BT), GPIO3 |

### 3. Charger Driver (`apple,d2207-charger`)
**Required Properties (Power Supply Class):**
- `POWER_SUPPLY_PROP_INPUT_CURRENT_LIMIT` (R/W)
- `POWER_SUPPLY_PROP_CONSTANT_CHARGE_CURRENT_MAX` (R)
- `POWER_SUPPLY_PROP_STATUS` (Charging/Discharging/Full)
- `POWER_SUPPLY_PROP_CURRENT_NOW` (µA)
- `POWER_SUPPLY_PROP_VOLTAGE_NOW` (µV)

**Write Support:** `POWER_SUPPLY_PROP_INPUT_CURRENT_LIMIT` must be writable with Apple's formula.

### 4. RTC Driver (`apple,d2207-rtc`)
- Read/write `0x4004` timestamp
- Standard RTC subsystem integration

### 5. Backlight Driver (`apple,d2207-backlight`)
- PWM interface for brightness control
- Hardware-verified working

### 6. GPIO Driver (`apple,d2207-gpio`)
- GPIO controller with 2 cells per GPIO
- GPIO2 (index 2) = Bluetooth power enable
- GPIO3 (index 3) = ?

---

## Device Tree for XNU

```dts
pmic@3c {
    compatible = "apple,d2207-pmu";
    reg = <0x3c>;
    status = "okay";

    rtc {
        compatible = "apple,d2207-rtc";
        status = "okay";
    };

    backlight {
        compatible = "apple,d2207-backlight";
        pwm-names = "backlight";
        status = "okay";
    };

    charger {
        compatible = "apple,d2207-charger";
        status = "okay";
    };

    gpio2 {
        compatible = "apple,d2207-gpio";
        gpio-controller;
        #gpio-cells = <2>;
        status = "okay";
    };
};
```

---

## PMGR Integration

The D2207 is controlled via PMGR power domains:
- **PS_DWI (gate 126)** = Display Wrapper, **always-on**, required for GPU power sequencing
- **PS_GFX (gate 124)** = GPU, requires PMIC rail request through PMGR → PMIC
- **PS_DISP (gate 125)** = Display
- **PS_PCIE (gate 127)** = PCIe (WiFi)

**Critical:** `PS_DWI` must stay ON or GPU rail request never reaches PMIC (ipad-nixos finding).

---

## Implementation Priority for XNU

| Priority | Component | Complexity | Notes |
|----------|-----------|------------|-------|
| 1 | I2C D2207 MFD driver | Medium | Core register access |
| 2 | Charger driver | High | Input current limit control critical for boot |
| 3 | RTC driver | Low | Standard RTC |
| 4 | Backlight driver | Low | PWM |
| 5 | GPIO driver | Medium | GPIO2 for Bluetooth |
| 6 | PMGR ↔ PMIC integration | High | Power domain sequencing |

---

## Key Differences: Linux vs XNU

| Aspect | Linux (ipad-nixos) | XNU (iPadOS) |
|--------|-------------------|--------------|
| I2C Framework | `i2c-core` + `i2c-dev` | `IOI2C` family |
| MFD | `mfd-core` | `IOService` + `IOPM` |
| Power Supply | `power_supply` class | `IOPMPowerSource` |
| RTC | `rtc-core` | `IORTC` |
| Backlight | `leds`/`backlight` | `IOBacklight` |
| GPIO | `gpio` subsystem | `IOGPIO` |

---

## Code References from ipad-nixos

### Kernel Patches (Applied to Linux Hoolock)
- `0001` - PMIC RTC driver
- `0002` - PMIC Backlight driver
- `0003`-`0006` - Battery HDQ over UART5 (serdev)
- `0017` - Charger writable property (`INPUT_CURRENT_LIMIT`)

### User-space Tools
- `tools/pmu-peek/pmu-peek.c` - Register read tool
- `boot/ipad_console.py` - Charging tier control (100/500/1000/2100/2400 mA)
- `boot/btattach.nix` - Bluetooth HCI attach

### Disassembly References
- `AppleD2207PMU.kext` - Current setter at `0x04C0` with Apple's tier clamping
- `AppleD2207PMUPowerSource::setProperty` - Input current limit setter
- `AppleDialogPMU` (iOS 10.0/10.3) - Unstripped reference

---

## Next Steps for XNU Port

1. **Create `AppleD2207PMU` I2C driver** in `osfmk/arm64/` or `iokit/`
2. **Implement MFD cell registration** for child drivers
3. **Port charger driver** with writable `INPUT_CURRENT_LIMIT`
4. **Add PMGR → PMIC power sequencing** in `apple_a8x.c`
5. **Integrate with `IOPMPowerSource`** for power management
6. **Test in QEMU simulation** with PMGR mock

---

## Hardware-Verified Truths (Do Not Assume Otherwise)

1. ✅ `0x04C0` alone controls charging - write `0x3C` (1000 mA) → `Charging` status
2. ✅ `0x0010` bit 2 = USB input current SUSPEND (not charge enable)
3. ✅ GPIO2 = `0x0402` (not `0x03E6`)
4. ✅ `PS_DWI` (gate 126) must stay ON for GPU power
5. ✅ D2207 at I2C `0x3C` on bus 0
6. ❌ No public datasheet exists
7. ❌ GPIO2 write ACKs but doesn't persist (ownership lock)
8. ❌ `0x0010` bit 2 + `0x04C0` together ≈ cancel out, not additive

---

*Analysis based on ipad-nixos CLAUDE.md (2026-12-04 session handoff) with 50+ hardware-verified register interactions.*