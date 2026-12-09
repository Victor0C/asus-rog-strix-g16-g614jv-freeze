# Everything I tested, in chronological order

[← back to README](../README.md) · [Freeze log](freeze-log.md) · [Background and symptoms](background-and-symptoms.md)

Each change was tested **one at a time**, where possible over several normal-use sessions. "Froze" means a class A total freeze still happened under that condition. Dates are DD/MM/2026.

## Operating system and software
| When | Test / change | Result |
|---|---|---|
| Before Sep (date not recorded) | Replaced the dual-boot setup (factory Windows + Ubuntu) with a clean Windows 11 + WSL2 | **Freezes started after this** (as reported) |
| Sep | Second clean install with the official Microsoft image | Froze |
| 16/10 | Removed 16 Windows/editor extensions and a remote audio tool | Froze |
| 20/11 | Uninstalled Wallpaper Engine (also evaluated from logs: almost idle before freezes) | Froze |
| 20/11 | Full Microsoft Defender scan + manual persistence audit (services, drivers, tasks, Run keys, WMI, hosts/DNS…) | **Clean** |
| 20/11 | Checked every scheduled task and the dev servers in WSL for a ~3 h timer | Nothing that matches |
| 13/11 | **Fast Startup disabled** (full cold boots) | Froze |
| 20/11 → 22/11 | **Memory Integrity (HVCI) off** | Froze (22/11, 5 h 30 min) |
| 05–06/12 | **ASUS Cloud Recovery** (factory image from the BIOS over Ethernet), BIOS defaults (F9), offline, **nothing of mine installed, no WSL/Docker/hypervisor, no GPU vendor drivers, no Armoury Crate** | **Froze twice** (2 h 23 min in audit mode; 5 h 47 min on clean factory Windows) |
| 06/12 | Factory Windows + all factory drivers/apps + Memory Integrity and hypervisor back on | Froze (1 h 09 min) |
| 06/12 | **Ubuntu 26.04.1 live USB**, nothing installed, open-source drivers, same microcode (0x12F) | **Froze (4 h 34 min)** |
| 07/12 | Windows Update to **Windows 11 26H2** | Froze (07/12 ~2 h 51 min; 6 more times by 09/12) |

## Drivers and firmware
| When | Test / change | Result |
|---|---|---|
| Sep–Oct | Official ASUS/Intel/NVIDIA updates; BIOS up to **334** (latest) | Froze on every version |
| 03/10 | NVIDIA 617.14 + Intel 32.0.101.7092 | Froze (series existed before) |
| 26/10 | **Intel graphics rolled back** 7092 → 6790 | Froze next day |
| 06/12 | NVIDIA **566.07** (factory) instead of 617.14 | Froze |
| 07/11 | **EC reset** (power button held 40 s) | Froze again on 09/11 |
| 29/11 | Intel VMD on (RST driver) | **Not possible**: INACCESSIBLE_BOOT_DEVICE without a reinstall. Reverted. VMD is off (also after F9) |
| 29/11 | NVMe HMB limit | Not applied: both SSDs already ask for ≤ 64 MB, so it would change nothing |
| 06/12 | Inventory of every firmware vs. latest available | Nothing outdated (BIOS 334 + EC 0.53 + microcode 0x12F are current). See [firmware.md](firmware.md) |
| 06/12 | Windows Update offered a **BIOS 331 capsule** (a downgrade) | Removed before reboot; driver updates through Windows Update blocked |

## Graphics
| When | Test / change | Result |
|---|---|---|
| 21/10 | **No external monitor** (internal screen only) | Froze |
| 22/11 | Internal screen only, game (RDR2) | Froze |
| 29/11 | **GPU mode Ultimate** (dGPU only via MUX; Intel iGPU drives no screen) | Froze (4 h 18 min). Red lines no longer appeared |
| Nov–Dec | Hybrid / Optimus mode | Froze |
| — | Eco mode (dGPU off) | Proposed, never run as a long test |

## Power and peripherals
| When | Test / change | Result |
|---|---|---|
| 22/10 | **No USB hub** | Froze |
| 04/11 | **Battery only, nothing connected at all**, Silent profile | **Froze** |
| Oct–Dec | Armoury Crate profiles Silent, Performance, Turbo | Froze in all |
| 20/11 | Battery health (`powercfg /batteryreport`): 78.4 of 90.0 Wh (~87%), stable since September | Healthy |
| — | Original ASUS 3-prong charger; the outlet has 3 pins but **no ground wire** | Ungrounded outlet noted. Battery-only freezes show it is not required |
| 06/12 | Polling the EC (ASUS WMI: fans, CPU temp) every second for 1 h 19 min | **No freeze**, so EC polling is not a trigger |
| 07/12 | **Charger plug/unplug transitions** ([Lucas Zimerman] suggested charge resume as a trigger): on battery from power-on, plugged in at 08:43 (28%), unplugged at 10:02 (100%), plugged in at 10:41 (40%). Pre-set criterion: freeze within ~1 min of a transition, more than once | **Negative.** No transition caused a freeze. It froze at 10:56:15, **15 min after** the last plug-in, 2 h 59 min after power-on |

## Memory and storage
| When | Test / change | Result |
|---|---|---|
| After the freezes started (date not recorded) | RAM upgraded 16 GB (original) → 2×16 GB ADATA DDR5-5600 | Froze before and after |
| 09/10 | Memory monitor up to the freeze | 77% commit at the last sample, so memory was **not** exhausted |
| 07/11 | OCCT Memory (80% RAM, 15 min), CPU+RAM (15 min), VRAM (80%, 10 min) | Passed |
| 05/12 | Second SSD **physically removed** | Froze |
| 07/12 | **Both RAM modules removed and reseated** | Froze (08/12 00:04:48, 2 h 54 min after power-on, left on overnight) |
| 06/12 | SMART / NVMe error logs of both SSDs (from Linux) | Clean, 0 media errors |

## Stress / thermal
| When | Test | Result |
|---|---|---|
| 07/11 | OCCT CPU (6 min), GPU Steady Extreme 100% (5 min) | Passed |
| 07/11 | OCCT 3D Adaptive **Switch** 25–100%, 500 ms | **1st run: instant power-off at 8 min 38 s** (class B). 2nd run (10 min): passed |
| — | CPU ~96–98 °C, GPU ~86–89 °C under OCCT. Idle freezes happen at ~60 °C | **The freezes are not thermal and not load-related** |

## Capturing the moment of the freeze
| When | Method | What it showed |
|---|---|---|
| 19/10 | Caps Lock, Ctrl+Alt+Del, Win+Ctrl+Shift+B (GPU reset) | No reaction at all |
| 09/11–10/11 | Scheduled collector (processes, services, GPU) every ~10 s | Nothing unusual before the freeze |
| 27/11 → 06/12 | **Per-second monitor** (CPU, DPC/ISR, memory, disk, GPU, temps, fans, AC/battery, top processes); writes and flushes every second | Normal values up to the last second. No ramp, no spike |
| 01/12 | **Forced crash from the keyboard** (CrashOnCtrlScroll-style, kernel dump, 32 GB pagefile) | Shortcut recognised (USB peripherals switched off), but **no blue screen and no dump** |
| 06/12 | Ubuntu: **NMI watchdog with panic + netconsole** to another PC, plus ping every second | **Nothing** sent. Ping and ARP stopped in the same second |

## Pending / next
1. Ubuntu live with `intel_idle.max_cstate=1` (cores limited to C1), 2 sessions of 7 h or more.
2. MemTest86, one full pass.
3. Optional: full shutdown vs. Fast Startup, to confirm that the ~3 h count starts at power-on (see 07/12 in the freeze log).
4. ASUS service center: board / CPU / power diagnosis with a long light-use test.

Done: charger plug/unplug transitions (07/12): negative, see "Power and peripherals".
