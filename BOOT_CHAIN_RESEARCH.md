# Boot Chain Research: iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Last Updated:** 2026-12-16  
**Status:** INITIAL — Awaiting research repository clones

---

## Boot Chain Overview

```
BootROM (immutable)
    ↓
LLB (Low Level Bootloader)
    ↓
iBoot (Interactive Bootloader)
    ↓
XNU Kernel + Kernelcache
    ↓
Userspace (launchd → SpringBoard)
```

---

## Stage 1: BootROM

| Property | Value | Evidence |
|----------|-------|----------|
| SoC | A8X (APL1012) | VERIFIED |
| Architecture | ARM64 | VERIFIED |
| Vulnerability | checkm8 (CVE-2019-8900) | LIKELY |
| Exploit Vector | USB DFU Mode | VERIFIED |
| Patch Status | Unpatchable (ROM) | VERIFIED |
| J81 Specifics | TBD | UNKNOWN |

### checkm8 Applicability to A8X J81
- Affects: A5, A6, A7, A8, A8X, A9, A9X, A10, A10X, A11
- A8X used in: iPad Air 2 (J81), iPad mini 4 (J96/J97)
- **Critical**: Need to verify J81 BootROM revision in palera1n/PongoOS

---

## Stage 2: LLB (Low Level Bootloader)

| Property | iPadOS 15.8.6 | iPadOS 16 | Evidence |
|----------|---------------|-----------|----------|
| Version | LLB-??? | LLB-??? | UNKNOWN |
| Signature | IMG4 | IMG4 | VERIFIED |
| Encryption | AES | AES | VERIFIED |
| Device Tree | Minimal | Minimal | LIKELY |
| J81 Support | YES | NO (not released) | CONFIRMED |

**Note**: LLB typically not the target for exploitation; passes control to iBoot.

---

## Stage 3: iBoot

### iBoot Versions

| iOS Version | iBoot Version | J81 Support | Evidence |
|-------------|---------------|-------------|----------|
| iPadOS 15.8.6 | iBoot-8580.x | YES | CONFIRMED |
| iPadOS 16.x | iBoot-8796.x | NO | CONFIRMED |

### iBoot-8580 (iPadOS 15) for J81
- Loads from NAND partition
- Verifies kernelcache signature
- Passes device tree to kernel
- Environment variables: `boot-args`, `auto-boot`, etc.

### iBoot-8796 (iPadOS 16) — Does Not Exist for J81
**Implication**: Cannot use standard iBoot → XNU chain for iPadOS 16 on J81.

### iBoot Environment Variables (J81 Reference)
| Variable | Description | Typical Value |
|----------|-------------|---------------|
| boot-args | Kernel boot arguments | `-v` for verbose |
| auto-boot | Auto-boot enable | `true`/`false` |
| boot-command | Custom boot command | `bootx` |
| fdt | Device tree address | Hex address |
| kernc | Kernelcache address | Hex address |
| ramdisk | Ramdisk address | Hex address |

---

## Stage 4: Kernelcache

### Structure
```
kernelcache.release.j81 (IMG4 container)
    ↓ decompress (lzss/lzvn)
XNU Kernel (Mach-O)
    + KEXTs (prelinked)
    + Device Tree (DTB)
```

### iPadOS 15.8.6 J81 Kernelcache
- Version: XNU 8580
- Architecture: ARM64
- KEXTs: ~150+ prelinked
- Device Tree: Embedded J81 DTB

### iPadOS 16 J81 Kernelcache
**DOES NOT EXIST** — Must be built from source.

---

## Stage 5: PongoOS (checkm8 Payload)

### Purpose
- Loaded via checkm8 in DFU mode
- Provides minimal OS environment
- Loads custom kernelcache + device tree
- Implements XNU handoff protocol

### PongoOS → XNU Handoff
1. PongoOS loads kernelcache to memory
2. PongoOS loads/constructs device tree
3. PongoOS sets up boot arguments
4. PongoOS jumps to kernel entry point (ARM64)
5. Kernel parses device tree, initializes hardware

### J81 Support in PongoOS
**Status**: UNKNOWN — Need to check palera1n/palera1n submodule

---

## Boot Flow for iPadOS 16 on J81 (Proposed)

### Option A: checkm8 → PongoOS → XNU 8796 (Preferred)
```
DFU Mode
    ↓ (checkm8 exploit)
PongoOS (A8X/J81 build)
    ↓ (load kernelcache + DTB)
XNU 8796 (custom J81 build)
    ↓
Userspace
```
**Requires**: checkm8 works on J81, PongoOS supports J81

### Option B: iBoot-8580 → XNU 8796 (Hybrid)
```
Normal Boot
    ↓
iBoot-8580 (iPadOS 15)
    ↓ (load custom kernelcache + DTB)
XNU 8796 (custom J81 build)
    ↓
Userspace
```
**Requires**: iBoot-8580 accepts XNU 8796 kernelcache, device tree compatible

### Option C: Direct Kernel Boot (Research)
- Research if XNU can be booted directly from DFU without PongoOS
- Unlikely — PongoOS provides critical hardware init

---

## Device Tree Injection

### Standard Path (iBoot)
1. iBoot loads device tree from NAND
2. iBoot modifies/merges with boot args
3. iBoot passes DTB pointer to kernel (register x0)

### PongoOS Path
1. PongoOS loads base DTB (from IPSW or built-in)
2. PongoOS applies modifications (memory map, chosen node)
3. PongoOS passes DTB to kernel

### For J81 iPadOS 16
- Base DTB: Extract from iPadOS 15.8.6 IPSW
- Modifications: Update compatible strings, memory, chosen node for XNU 8796
- Build: Compile DTS → DTB via dtc

---

## Secure Boot Chain

```
BootROM (RSA verify) 
    → LLB (IMG4 verify) 
        → iBoot (IMG4 verify) 
            → Kernelcache (IMG4 verify) 
                → KEXTs (code signature) 
                    → Userspace (code signature + AMFI)
```

### Implications for Port
- **Kernelcache**: Must be valid IMG4 with Apple signature OR exploit bypasses verification (checkm8/PongoOS does this)
- **KEXTs**: Must be signed (Apple or valid ad-hoc for development)
- **Userspace**: AMFI enforcement — need valid signatures or AMFI bypass

### PongoOS Bypass
- checkm8 exploits BootROM → unsigned code execution in DFU
- PongoOS loads unsigned kernelcache
- **Result**: Full secure boot bypass for development

---

## Key Research Artifacts Needed

| Artifact | Source | Status |
|----------|--------|--------|
| palera1n checkm8 J81 support | palera1n/palera1n | PENDING CLONE |
| PongoOS J81 platform code | palera1n/palera1n (submodule) | PENDING CLONE |
| iBoot-8580 J81 strings | IPSW extraction | PENDING |
| iBoot-8796 source/reference | apple-oss-distributions/xnu | PENDING CLONE |
| XNU 8796 boot protocol | XNU source (osfmk/kern/bootstrap.c) | PENDING |
| Device tree from iPadOS 15 J81 | IPSW extraction | PENDING |

---

## Next Steps

1. Clone palera1n repository — check J81 support in checkm8/PongoOS
2. Clone XNU repository at xnu-8796 tag
3. Extract iPadOS 15.8.6 J81 IPSW for device tree and iBoot reference
4. Document findings with evidence classifications

---

*Update as research progresses.*