# iPadOS 16 Port for iPad Air 2 (J81 / A8X)

**Experimental engineering project** — Autonomous systems engineering effort to port iPadOS 16 to the Apple iPad Air 2 Wi-Fi (J81 board, A8X SoC, ARM64, 2GB RAM).

## Target Device

| Property | Value |
|----------|-------|
| Device | iPad Air 2 Wi-Fi |
| Board | J81 |
| SoC | Apple A8X |
| Architecture | ARM64 |
| RAM | 2GB |
| Current OS | iPadOS 15.8.6 |
| Jailbreak | Dopamine |
| Package Managers | Sileo, Zebra |
| Development Machine | Apple M1 MacBook Air (macOS 27.2.1, Darwin 27.2.0) |

## Project Status

**Phase: Initial Setup & Reconnaissance** — Establishing development environment, repository structure, and research baselines.

## Research Sources (Continuously Monitored)

- [palera1n](https://github.com/palera1n/palera1n) — iOS/iPadOS jailbreak tooling
- [ipad-nixos](https://github.com/mattonik/ipad-nixos) — NixOS on iPad hardware
- [omarchy-a](https://github.com/OrchardLinux/omarchy-a) — Arch Linux on Apple Silicon
- [xnu](https://github.com/apple-oss-distributions/xnu) — Apple's open-source kernel
- [ios-sweet](https://github.com/dipa-studio/ios-sweet) — iOS research toolkit
- [ipadlinux.org](https://ipadlinux.org/) — iPad Linux community documentation

## Engineering Priorities (Dependency-Ordered)

1. Hardware reconnaissance
2. A8X and J81 architecture research
3. BootROM and iBoot research
4. checkm8 and PongoOS integration
5. m1n1 and existing A8X boot research
6. XNU 8796 / iPadOS 16 kernel investigation
7. Device tree compatibility
8. Firmware and security component compatibility
9. Kernel adaptation
10. Hardware drivers
11. Userspace compatibility
12. launchd and essential system services
13. SpringBoard
14. Graphics and hardware acceleration
15. Functional iPadOS 16 boot

## Safety Restrictions (Non-Negotiable)

- Existing iPadOS 15.8.6 installation **must remain intact**
- No restore/erase of iPad
- No storage repartitioning
- No experimental firmware flashing
- No bootloader replacement
- No persistent boot component modification
- No destructive device commands
- No experimental kernels on physical iPad
- No security protection disabling
- No modification of existing Dopamine jailbreak

## Development Approach

All initial development occurs on the M1 MacBook Air. Experimental boot artifacts are built separately. Physical-device testing requires explicit owner-approved test procedure.

## Documentation Index

| Document | Purpose |
|----------|---------|
| [PROJECT_ROADMAP.md](PROJECT_ROADMAP.md) | High-level milestone roadmap |
| [TASK_QUEUE.md](TASK_QUEUE.md) | Live engineering task queue |
| [HARDWARE_RECONNAISSANCE.md](HARDWARE_RECONNAISSANCE.md) | Hardware discovery findings |
| [BOOT_CHAIN_RESEARCH.md](BOOT_CHAIN_RESEARCH.md) | Boot chain analysis |
| [KERNEL_COMPATIBILITY.md](KERNEL_COMPATIBILITY.md) | XNU kernel compatibility matrix |
| [DRIVER_COMPATIBILITY.md](DRIVER_COMPATIBILITY.md) | Hardware driver porting status |
| [FIRMWARE_RESEARCH.md](FIRMWARE_RESEARCH.md) | Firmware component analysis |
| [RISKS_AND_BLOCKERS.md](RISKS_AND_BLOCKERS.md) | Known risks and blocking issues |
| [DEVELOPMENT_ENVIRONMENT.md](DEVELOPMENT_ENVIRONMENT.md) | Build environment setup |
| [ENGINEERING_LOG.md](ENGINEERING_LOG.md) | Chronological engineering log |
| [TEST_RESULTS.md](TEST_RESULTS.md) | Test execution records |

## Evidence Classifications

- **VERIFIED** — Confirmed by direct testing or authoritative source
- **CONFIRMED** — Strong evidence, minor verification needed
- **LIKELY** — Reasonable inference, needs validation
- **UNKNOWN** — Insufficient data
- **BLOCKED** — Cannot proceed without external resolution

## Commit Convention

```
<component>: <summary>

<details>

Evidence: <classification>
```

---

*Autonomous engineering session — continuous execution per directive*