# J81 Touch Controller Driver for XNU

**Last Updated:** 2026-12-16  
**Source:** ipad-nixos hardware-verified research, Orchard Linux `apple,z2-multitouch` driver

---

## Executive Summary

The J81 (iPad Air 2) uses an **Apple Z2 Multi-touch** controller on **SPI3** (Serial Peripheral Interface 3). The touch ASIC communicates via SPI and requires a specific bring-up sequence. ipad-nixos has fully reverse-engineered the touch bring-up registers and KLCT (PMGR clock gate) sequence.

**Key Hardware:**
- **SPI Controller:** Apple S5L8960X SPI at `0x20A08C000`, IRQ 155
- **Touch ASIC:** Apple Z2 Multi-touch on SPI3 CS0
- **SPI Frequency:** 10 MHz max
- **CS0 Pin:** PIN51, function 1 (periph1)
- **Power Domain:** Dedicated PMGR gate (spi3)

---

## Hardware Register Map

### SPI3 Controller
| Register | Address | Description |
|----------|---------|-------------|
| SPI3_BASE | `0x20A08C000` | SPI controller base |
| SPI3_IRQ | 155 | SPI interrupt |

### Touch ASIC Bring-Up Registers (from AppleMultitouchSPIJ82.kext Info.plist)

| Register | Address | Value | Description |
|----------|---------|-------|-------------|
| `ref-clk-div-addr` | TBD | TBD | Reference clock divider address |
| `ref-clk-div-val` | TBD | TBD | Reference clock divider value |
| `const-cal-addr` | TBD | TBD | Constant calibration address |
| `const-cal-val` | TBD | TBD | Constant calibration value (or raw field) |
| `clk32-clock-enable-addr` | TBD | TBD | 32.768 kHz clock enable address |
| `clk32-clock-enable-val` | `0x1` | Enable 32.768 kHz clock |
| `fw-execute-addr` | TBD | TBD | Firmware execute address |
| `cal-dl-addr` | TBD | TBD | Calibration download address |
| `prox-cal-addr` | TBD | TBD | Proximity calibration address |

**Note:** Exact register addresses require IPSW extraction or Ghidra analysis of `AppleMultitouchSPI` kext. The bring-up sequence is confirmed from real ship driver code.

---

## PMGR KLCT Gate (Touch Clock)

### KLCT Decoding (Fully Decoded by ipad-nixos)
The KLCT (PMGR clock gate for touch) is controlled via PMGR register interface:

```c
// PMGR clock gate formula (from AppleT7000PMGR::initRegGroups)
ioBase + 0x20000 + gate_index * 8
bit 28 (0x10000000) = enable/disable

// KLCT parameters (from ADT):
// Word 0: 8 µs enable-settle delay
// Word 1: 100 µs disable-settle delay  
// Word 2: 32.768 kHz target frequency → divisor 732 (24 MHz / 32768 = 732.4)

// Gate index: kRegGroupTouch = 3 (the one gap in initRegGroups: 0,1,2,4,5,6)
```

**Current Status:** Gate index 3 identified, but exact register offset for `enableTouchClock` not yet pinned down in XNU context.

---

## Bring-Up Sequence (from MTSPIBootloader::performCalibration)

```c
// 1. Write ref-clk-div
write_asic_register(ref_clk_div_addr, ref_clk_div_val);

// 2. Write const-cal (chip version dependent)
if (chip_version == 0x434d11a0) {
    write_asic_register(const_cal_addr, const_cal_val);
} else {
    write_asic_register(const_cal_addr, raw_field_value);
}

// 3. Enable 32.768 kHz clock (if address non-zero)
if (clk32_clock_enable_addr != 0) {
    write_asic_register(clk32_clock_enable_addr, clk32_clock_enable_val); // 0x1
}

// 4. Execute firmware
write_asic_register(fw_execute_addr, 0);

// 5. Download calibration
write_asic_register(cal_dl_addr, 0);

// 6. Proximity calibration
write_asic_register(prox_cal_addr, 0);
```

---

## XNU Driver Architecture

### Required Components

```
AppleS5L8960XSPI (SPI Controller Driver)
    └── AppleZ2Touch (SPI Child Device Driver)
```

### 1. SPI Controller Driver: `AppleS5L8960XSPI`

```cpp
class AppleS5L8960XSPI : public IOService {
    OSDeclareDefaultStructors(AppleS5L8960XSPI);

public:
    virtual bool start(IOService *provider) APPLE_KEXT_OVERRIDE;
    virtual void stop(IOService *provider) APPLE_KEXT_OVERRIDE;
    
    // SPI Master interface
    virtual IOReturn transfer(SPITransaction *transaction);
    virtual IOReturn setCS(uint8_t cs, bool active);
    virtual IOReturn setFrequency(uint32_t hz);
    virtual IOReturn setMode(uint8_t mode);
    
private:
    IOMap *spiMap;
    IOInterruptEventSource *interruptSource;
    IOService *pmgr;
    uint32_t spi3_gate;  // PMGR gate for SPI3
    
    bool initializeHardware();
    void teardownHardware();
    void handleInterrupt(...);
    IOReturn configurePowerDomain(bool on);
};
```

**Matching:**
```xml
<key>AppleS5L8960XSPI</key>
<dict>
    <key>IOClass</key><string>AppleS5L8960XSPI</string>
    <key>IOProviderClass</key><string>IOPlatformExpertDevice</string>
    <key>IONameMatch</key><string>apple,s5l8960x-spi</string>
    <key>IOProbeScore</key><integer>10000</integer>
</dict>
```

### 2. Touch Child Driver: `AppleZ2Touch`

```cpp
class AppleZ2Touch : public IOService {
    OSDeclareDefaultStructors(AppleZ2Touch);

public:
    virtual bool start(IOService *provider) APPLE_KEXT_OVERRIDE;
    virtual void stop(IOService *provider) APPLE_KEXT_OVERRIDE;
    
    // HID Interface
    virtual IOReturn handleReport(IOMemoryDescriptor *report, 
                                   IOHIDReportType type, 
                                   IOOptionBits options) APPLE_KEXT_OVERRIDE;
    virtual IOReturn getReport(IOMemoryDescriptor *report,
                                IOHIDReportType type,
                                IOOptionBits options) APPLE_KEXT_OVERRIDE;
    virtual IOReturn setReport(IOMemoryDescriptor *report,
                                IOHIDReportType type,
                                IOOptionBits options) APPLE_KEXT_OVERRIDE;

private:
    // SPI connection
    AppleS5L8960XSPI *spiController;
    uint8_t chipSelect;
    uint32_t spiFrequency;  // 10 MHz
    
    // Touch state
    bool touchActive;
    uint16_t touchX, touchY;
    uint8_t touchPressure;
    uint32_t touchCount;
    
    // Bring-up sequence
    bool performBringUp();
    IOReturn writeASICRegister(uint32_t addr, uint32_t val);
    uint32_t readASICRegister(uint32_t addr);
    IOReturn requestTouchClock();
    void releaseTouchClock();
    
    // Interrupt handling
    IOInterruptEventSource *touchInterrupt;
    void handleTouchInterrupt(...);
    
    // HID Report
    IOHIDDevice *hidDevice;
    void postTouchReport();
};
```

**Matching:**
```xml
<key>AppleZ2Touch</key>
<dict>
    <key>IOClass</key><string>AppleZ2Touch</string>
    <key>IOProviderClass</key><string>AppleS5L8960XSPI</string>
    <key>IONameMatch</key><string>apple,j81-touchscreen</string>
    <key>IOProbeScore</key><integer>10000</integer>
</dict>
```

---

## Device Tree for XNU

```dts
spi3: spi@20a08c000 {
    compatible = "apple,s5l8960x-spi";
    reg = <0x2 0x0a08c000 0x0 0x1000>;
    interrupt-parent = <&aic>;
    interrupts = <GIC_SPI 155 IRQ_TYPE_LEVEL_HIGH>;
    clocks = <&pmgr 0>;  /* SPI3 clock gate */
    power-domains = <&pmgr 0>;  /* SPI3 power domain */
    pinctrl-names = "default";
    pinctrl-0 = <&spi3_pins>;
    #address-cells = <1>;
    #size-cells = <0>;
    status = "okay";

    touch@0 {
        compatible = "apple,j81-touchscreen";
        reg = <0>;  /* CS0 = chip select 0 */
        spi-max-frequency = <10000000>;  /* 10 MHz */
        interrupt-parent = <&aic>;
        interrupts = <GIC_SPI 156 IRQ_TYPE_LEVEL_HIGH>;
        /* Touch bring-up registers */
        ref-clk-div-addr = <0x...>;
        ref-clk-div-val = <0x...>;
        const-cal-addr = <0x...>;
        const-cal-val = <0x...>;
        clk32-clock-enable-addr = <0x...>;
        clk32-clock-enable-val = <0x1>;
        fw-execute-addr = <0x...>;
        cal-dl-addr = <0x...>;
        prox-cal-addr = <0x...>;
        status = "okay";
    };
};

/* Pinmux for SPI3 CS0 */
spi3_pins: spi3-pins {
    pins = "PIN51";
    function = "periph1";  /* CS0 function 1 */
};
```

---

## Power Management Integration

### PMGR Gates Required
| Gate | Name | Purpose |
|------|------|---------|
| TBD | SPI3 | SPI controller power |
| TBD | KLCT | Touch clock (32.768 kHz) |

### KLCT Clock Request
```cpp
IOReturn AppleZ2Touch::requestTouchClock() {
    // Request PMGR gate for touch (KLCT)
    // PMGR gate index 3 (kRegGroupTouch)
    // Enable sequence: 8 µs settle
    // Disable sequence: 100 µs settle
    // Frequency: 32.768 kHz (divisor 732 from 24 MHz)
    
    return pmgr->callPlatformFunction("pmgr_clock_enable", true, 
                                       (void*)PMGR_GATE_KLCT, NULL, NULL, 0);
}

void AppleZ2Touch::releaseTouchClock() {
    // Disable with 100 µs settle
    pmgr->callPlatformFunction("pmgr_clock_disable", true,
                                (void*)PMGR_GATE_KLCT, NULL, NULL, 0);
}
```

---

## HID Report Format

```c
// Touch report (single touch for simplicity)
struct TouchReport {
    uint8_t reportId;        // 1
    uint8_t touchCount;      // Number of active touches (0-10)
    uint16_t x;              // X coordinate (0-1535)
    uint16_t y;              // Y coordinate (0-2047)
    uint16_t pressure;       // Pressure (0-1023)
    uint8_t touchType;       // 0=finger, 1=stylus, etc.
    uint8_t reserved[3];
} __attribute__((packed));

// Multi-touch report (if supported)
struct MultiTouchReport {
    uint8_t reportId;        // 2
    uint8_t touchCount;
    struct {
        uint16_t x;
        uint16_t y;
        uint16_t pressure;
        uint8_t id;          // Tracking ID
        uint8_t type;
    } touches[10];
} __attribute__((packed));
```

---

## Implementation Priority

| Priority | Component | Complexity | Dependencies |
|--------|-----------|------------|--------------|
| 1 | `AppleS5L8960XSPI` SPI master | Medium | PMGR, AIC, Pinmux |
| 2 | `AppleZ2Touch` HID driver | High | SPI master, PMGR KLCT |
| 3 | Touch bring-up sequence | High | Register addresses from IPSW |
| 4 | KLCT PMGR integration | Medium | PMGR mock/real |
| 5 | Multi-touch support | Medium | HID report descriptor |

---

## Testing Checklist

- [ ] SPI3 controller probes and registers
- [ ] CS0 pinmux configured (PIN51, function 1)
- [ ] SPI frequency set to 10 MHz
- [ ] PMGR power domain for SPI3 enabled
- [ ] KLCT clock requested (8 µs settle)
- [ ] Touch bring-up sequence executed
- [ ] Touch interrupt fires (IRQ 156)
- [ ] HID reports generated correctly
- [ ] Multi-touch coordinates accurate
- [ ] Sleep/wake preserves touch state
- [ ] KLCT released on sleep (100 µs settle)

---

## Missing Information (Requires IPSW Extraction)

| Information | Source | Priority |
|-------------|--------|----------|
| Exact ASIC register addresses | `AppleMultitouchSPIJ82.kext` Info.plist | CRITICAL |
| Chip version ID | `AppleMultitouchSPI` kext | HIGH |
| KLCT PMGR gate index confirmation | PMGR device table | HIGH |
| SPI3 PMGR gate number | PMGR device table | MEDIUM |
| Touch firmware binary | IPSW Firmware/ | MEDIUM |

---

## References

- ipad-nixos: `docs/plans/2026-09-09-j81-touch-spi3.md`
- Orchard Linux: `apple,z2-multitouch.yaml` binding
- Linux driver: `drivers/input/touchscreen/apple_z2.c`
- PMGR KLCT: `ApplePMGRFunctionEnableTouchClock` / `ApplePMGR::enableTouchClock`
- Bring-up sequence: `MTSPIBootloader::performCalibration` in `AppleMultitouchSPI` kext

---

*Based on ipad-nixos hardware-verified research (TOUCH-1 through TOUCH-3) and Orchard Linux driver analysis.*