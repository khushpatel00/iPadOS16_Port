# J81 ADBE Display Driver for XNU

**Last Updated:** 2026-12-16  
**Source:** Orchard Linux `adbe_drv.c` (42e59eff), ipad-nixos hardware verification

---

## Executive Summary

The ADBE (Apple Display Bus Engine) display controller on J81 (iPad Air 2 / T7001) is compatible with Orchard Linux's `adbe_hw_t7000` driver. The hardware is essentially identical to A8 iPhones (N102/N61) and iPad mini 4 (J96).

**Key Finding:** J81's disp0 is `adbe0,t7000` - the same hardware as A8 iPhones. Orchard's adbe driver works unchanged in DART bypass mode.

---

## Hardware Register Map (from Orchard / ADT)

### ADBE Display Pipe (disp0) - Base: `0x206200000`
| Window | Offset | Size | Description |
|--------|--------|------|-------------|
| ADP (main) | `0x00000000` | 1 MiB | Main ADP register block |
| DART0 | `0x00104000` | 16 KiB | DART TCR0 |
| DART1 | `0x00100000` | 16 KiB | DART TCR1 |
| DP (eDP) | `0x00500000` | 4 KiB | eDP transmitter |

### Key ADP Registers (used by adbe driver)
| Offset | Name | Description |
|--------|------|-------------|
| `0x101c` | CTRL | Control register |
| `0x1028` | STATUS | Status |
| `0x102c` | FRAME_CTR | Frame counter |
| `0x1034` | LAYER0_BASE | Layer 0 base address |
| `0x1038` | LAYER0_STRIDE | Layer 0 stride |
| `0x1040` | FORMAT | Pixel format |
| `0x10c0` | FIFO_PORT | FIFO port |
| `0x402c` | LAYER0_CTRL | Layer 0 control |
| `0x4030` | LAYER0_SIZE | Layer 0 size |
| `0x4038` | LAYER0_POS | Layer 0 position |
| `0x4068` | LAYER1_CTRL | Layer 1 control |
| `0x1074` | CRC | CRC register |
| `0x2030` | CRC2 | CRC register 2 |

### Interrupts
- **IRQ 103** - Primary (VBI + packet completion + errors)
- **IRQ 108-111** - Secondary (unused by adbe)

### Power Domains
- **ps_disp0 (gate 112/0x70)** - Display pipe, PMGR state 86
- **ps_dp (gate 114/0x72)** - eDP link, PMGR state unknown

### DART for Display (disp0_dart) - Base: `0x206304000`
- DART TCR + SMMU
- IRQs: 106, 107
- Power domain: ps_disp0
- Bypass address: `{0x800, 0x800}` (16 MiB units → DRAM base `0x8_00000000`)

---

## XNU Driver Architecture

### Required Components

```
AppleT7001Display (IOService)
├── IODisplayWrangler integration
├── IOFramebuffer support
├── IODisplayMode management
├── PMGR power domain control
└── DART IOMMU setup (optional, for translated scanout)
```

### Matching Properties
```c
// Device tree compatible string
"apple,t7001-adbe"

// Platform expert match
IONameMatch = "apple,t7001-adbe"
IOProbeScore = 10000
```

---

## Driver Implementation Plan

### 1. AppleT7001Display Class (IOService)

```cpp
class AppleT7001Display : public IOService {
    OSDeclareDefaultStructors(AppleT7001Display);

public:
    virtual bool start(IOService *provider) APPLE_KEXT_OVERRIDE;
    virtual void stop(IOService *provider) APPLE_KEXT_OVERRIDE;
    virtual IOReturn setDisplayMode(IODisplayModeID modeId, IOOptionBits options) APPLE_KEXT_OVERRIDE;
    virtual IOReturn getDisplayMode(IODisplayModeID *modeId) APPLE_KEXT_OVERRIDE;
    virtual IOReturn getDisplayModes(IODisplayModeID **modes, uint32_t *count) APPLE_KEXT_OVERRIDE;
    virtual IOReturn setFramebuffer(IOFramebuffer *fb) APPLE_KEXT_OVERRIDE;
    virtual IOReturn getFramebuffer(IOFramebuffer **fb) APPLE_KEXT_OVERRIDE;

private:
    // Hardware registers
    IOMap *adpMap;
    IOMap *dartMap;
    IOMap *dpMap;
    
    // Interrupt handling
    IOInterruptEventSource *interruptSource;
    
    // Power management
    IOService *pmgr;
    uint32_t ps_disp0_gate;  // 112
    uint32_t ps_dp_gate;     // 114
    
    // Display state
    IODisplayModeID currentMode;
    IOFramebuffer *framebuffer;
    
    // Panel info
    uint32_t panelWidth = 1536;
    uint32_t panelHeight = 2048;
    uint32_t panelStride = 6144;  // 1536 * 4 (XRGB8888)
    IODisplayModeID nativeMode;
    
    // Helper methods
    bool initializeHardware();
    void teardownHardware();
    IOReturn configurePowerDomains(bool on);
    IOReturn setupInterrupts();
    void handleInterrupt(OSObject *owner, IOInterruptEventSource *sender, int count);
    IOReturn programMode(const IODisplayMode *mode);
    void updateFrameCounter();
    void adoptBootFramebuffer();
};
```

### 2. Start Sequence

```cpp
bool AppleT7001Display::start(IOService *provider) {
    if (!IOService::start(provider)) return false;
    
    // 1. Map hardware registers
    adpMap = mapDeviceMemoryWithRegister("adp", 0);      // 1 MiB
    dartMap = mapDeviceMemoryWithRegister("dart0", 1);   // 16 KiB (optional)
    dpMap = mapDeviceMemoryWithRegister("dp", 3);        // 4 KiB (optional)
    
    if (!adpMap) {
        IOLog("AppleT7001Display: Failed to map ADP registers\n");
        return false;
    }
    
    // 2. Get PMGR service for power domains
    pmgr = waitForService(serviceMatching("IOPMrootDomain"));
    if (!pmgr) {
        IOLog("AppleT7001Display: PMGR not found\n");
        return false;
    }
    
    // 3. Power on display domains
    configurePowerDomains(true);
    
    // 4. Adopt boot framebuffer (from iBoot via simpledrm/fbdev)
    adoptBootFramebuffer();
    
    // 5. Setup interrupts
    setupInterrupts();
    
    // 6. Initialize display mode
    initializeDisplayMode();
    
    // 7. Register with IODisplayWrangler
    registerService();
    
    return true;
}
```

### 3. Power Domain Control

```cpp
IOReturn AppleT7001Display::configurePowerDomains(bool on) {
    // ps_disp0 = gate 112 (0x70)
    // ps_dp = gate 114 (0x72) 
    // Both are always-on in device tree (apple,always-on + apple,manual-pm)
    
    if (on) {
        // Request power domains via PMGR
        pmgr->callPlatformFunction("pmgr_power_on", true, (void*)112, NULL, NULL, 0);
        pmgr->callPlatformFunction("pmgr_power_on", true, (void*)114, NULL, NULL, 0);
    } else {
        // Never turn off - always-on per hardware requirement
    }
    return kIOReturnSuccess;
}
```

### 4. Boot Framebuffer Adoption

```cpp
void AppleT7001Display::adoptBootFramebuffer() {
    // Find boot framebuffer in device tree /chosen/framebuffer0
    // Or via IODisplayWrangler's boot display
    
    OSData *fbData = (OSData*)getProperty("boot-framebuffer");
    if (fbData) {
        // Extract: base, width, height, stride, format
        // Verify format = XRGB8888 (0x80808080)
        // Verify stride % 64 == 0
        // Verify size >= stride * height
        
        // Program ADP registers
        ADPREG(LAYER0_BASE) = fbBase;
        ADPREG(LAYER0_STRIDE) = fbStride;
        ADPREG(FORMAT) = kIO32BitDirectPixels; // XRGB8888
        
        // Validate pipe is running (SPDS check)
        uint32_t spds = ADPREG(STATUS);
        if (!(spds & SPDS_VALID)) {
            IOLog("AppleT7001Display: Pipe not running as iBoot left it\n");
            return;
        }
        
        // Create IOFramebuffer
        framebuffer = IOFramebuffer::withParameters(...);
    }
}
```

### 5. Display Mode Programming

```cpp
IOReturn AppleT7001Display::programMode(const IODisplayMode *mode) {
    // Only one mode supported: 1536x2048 @ 60Hz
    // Pitch must be multiple of 64, >= 6144, <= 32768
    
    ADPREG(LAYER0_BASE) = mode->baseAddress;
    ADPREG(LAYER0_STRIDE) = mode->bytesPerRow;
    ADPREG(FORMAT) = mode->pixelFormat;  // XRGB8888
    ADPREG(LAYER0_SIZE) = (mode->height << 16) | mode->width;
    ADPREG(LAYER0_POS) = 0;  // Full screen
    ADPREG(LAYER0_CTRL) = LAYER_ENABLE | LAYER_FORMAT_XRGB8888;
    
    // Trigger update at frame boundary
    ADPREG(CTRL) |= CTRL_UPDATE_PENDING;
    
    return kIOReturnSuccess;
}
```

### 6. Interrupt Handler

```cpp
void AppleT7001Display::handleInterrupt(...) {
    uint32_t status = ADPREG(STATUS);
    
    // Bit 0 = VBI (vertical blank)
    // Bit 10 = Packet applied (frame boundary)
    // Bit 0xa42 = Error bits
    
    if (status & 0x1) {  // VBI
        // Frame completed - signal page flip event
        if (pageFlipEvent) {
            pageFlipEvent->signal();
        }
    }
    
    if (status & 0x400) {  // Bit 10 - packet applied
        // New framebuffer base has taken effect
        updateFrameCounter();
    }
    
    if (status & 0xa42) {  // Error bits
        IOLog("AppleT7001Display: ADP error bits 0x%x\n", status & 0xa42);
    }
    
    // Acknowledge interrupt
    ADPREG(STATUS) = status;
}
```

---

## IOKit Matching & Configuration

### Info.plist
```xml
<key>IOKitPersonalities</key>
<dict>
    <key>AppleT7001Display</key>
    <dict>
        <key>IOClass</key>
        <string>AppleT7001Display</string>
        <key>IOProviderClass</key>
        <string>IOPlatformExpertDevice</string>
        <key>IONameMatch</key>
        <string>apple,t7001-adbe</string>
        <key>IOProbeScore</key>
        <integer>10000</integer>
        <key>IOResourceMatch</key>
        <string>IOPMrootDomain</string>
    </dict>
</dict>
```

### KernelConfigTables.cpp Entry
```cpp
#if defined(ARM64_BOARD_CONFIG_T7001)
    {
        'IOClass' = AppleT7001Display;
        'IOProviderClass' = IOPlatformExpertDevice;
        'IONameMatch' = 'apple,t7001-adbe';
        'IOProbeScore' = 10000:32;
    },
#endif
```

---

## Memory Requirements

### CMA / Contiguous Memory
- **Framebuffer:** 1536 × 2048 × 4 = 12,582,912 bytes (12 MiB)
- **Double buffering:** 2 × 12 MiB = 24 MiB
- **Triple buffering:** 3 × 12 MiB = 36 MiB
- **Console buffer:** 12 MiB
- **Total recommended:** 64 MiB CMA

### XNU Memory Configuration
```c
// In board_config.h for T7001
#define CMA_SIZE 0x4000000  // 64 MiB
#define CMA_BASE 0x...      // Reserved memory region
```

---

## Risks & Mitigations

| Risk | Mitigation |
|------|------------|
| Panel supply property | Never add `apple,lcd-ldo-gpios` - would drive unverified eDP link |
| DART translated scanout | Keep `disp0_dart` disabled; use bypass mode only |
| Power domain ordering | Both `ps_disp0` and `ps_dp` marked `always-on` + `manual-pm` |
| Interrupt line | First interrupt (103) expected; fallback to 100ms timer works |
| Framebuffer format | Only XRGB8888 supported; validate at adoption |

---

## Build Integration

### files.arm64 Addition
```
# T7001 Display Driver
iokit/Kernel/arm/AppleT7001Display.cpp        optional iokitcpp
```

### Kconfig
```
config DRM_APPLE_T7001_ADBE
    bool "Apple T7001 ADBE Display Driver"
    depends on ARM64 && ARCH_T7001
    select DRM
    select DRM_FBDEV_EMULATION
    default y if ARM64_BOARD_CONFIG_T7001
```

---

## Testing Checklist

- [ ] Driver loads and probes successfully
- [ ] Boot framebuffer adopted from iBoot
- [ ] Native mode 1536x2048 @ 60Hz programmed
- [ ] VBI interrupt fires at 60Hz
- [ ] Page flip events work
- [ ] Power domains stay on during sleep/wake
- [ ] No panel link programming (no `apple,lcd-ldo-gpios`)
- [ ] Console output visible on display

---

## References

- Orchard Linux `drivers/gpu/drm/adbe/adbe_drv.c` (42e59eff)
- Orchard device tree: `t7001.dtsi`, `t7001-j81.dts`
- Binding: `Documentation/devicetree/bindings/display/apple,s8000-display-pipe.yaml`
- ipad-nixos RESULT.md for request 107

---

*Based on Orchard Linux ADBE driver analysis and ipad-nixos hardware verification.*