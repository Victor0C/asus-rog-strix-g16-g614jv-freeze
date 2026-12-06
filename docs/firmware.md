# Firmware inventory (06/12/2026)

[← back to README](../README.md)

| Component | Installed | Latest found | Status |
|---|---|---|---|
| BIOS (AMI/ASUS) | **G614JV.334** (image built 10/02/2026) | 334 (ASUS site, published 22/06/2026) | Current |
| EC (ITE, inside the BIOS package) | **0.53** | Only shipped with the BIOS | Current (the one in 334) |
| CPU microcode (i9-13980HX, CPUID B0671) | **0x12F** (from BIOS 334) | 0x12F is Intel's recommendation for Raptor Lake; Linux intel-ucode ships newer | Correct for 334. Linux with 0x12F also froze |
| Intel ME / CSME | 16.1.38.2676 | ASUS does not publish ME separately for this model | Shipped with the BIOS |
| ESRT `4E88068B…` | 0x1120D | — | Not identified |
| ESRT `2FE2CBFC…` | 0x1 | — | Not identified |
| SSD WD PC SN740 512 GB | 73101000 | ASUS lists "SSD Firmware Update V1.0.0.08" (04/2026, stability). Not verified whether it covers the SN740 | Possibly pending |
| NVIDIA VBIOS (RTX 4060 Laptop) | 95.07.16.40.f7 | Not published separately | — |
| ASUS Component Firmware (keyboard/LED HID) | driver 13.82.0.5 | Keyboard FW tool V3.8.3.007 | Unrelated |

**BIOS history on the ASUS site:** 331 (11/12/2024), 333 (12/12/2025), 334 (22/06/2026).

**[Lucas Zimerman]** Per his EC analysis, the changes across those versions were:

| BIOS | Change |
|---|---|
| 317 | "Adapter not OK" no longer forces a charger mode change |
| 321 | Tweaks to the always-on 3.3 V / 5 V rails |
| 324 | EC init restructured |
| 331 | Stops notifying the OS on every battery % change; microcode 0x115 → 0x12B |
| 333 | Shutdown sequence reordered |
| 334 | Cold boot waits for the always-on 3.3 V power-good; microcode 0x12F |

**None of them changed the power-good / LED reaction logic.**

No public report links microcode 0x12F, ME 16.1.38 or SSD firmware 73101000 to this kind of freeze. Intel states that the 13th/14th-gen "Vmin shift" instability does not affect mobile HX parts.
