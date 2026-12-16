# ASUS ROG Strix G16 (G614JV) — random total freezes (also on Linux, also on battery)

🇧🇷 [Leia em português](README.pt-BR.md)

A community write-up of a hard-freeze problem on an **ASUS ROG Strix G16 G614JV (2023, i9-13980HX)**, with everything I tested between September and December 2026 and the raw per-second monitoring data up to the exact second of the freeze. My goal is to help other owners with the same symptom, and to make it easier to show ASUS that this is **not a software problem**.

Inspired by and complementary to [lucas-zimerman/Asus-ROG-Strix-freeze-repository](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository). His EC firmware analysis in [issue #3](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/3) is the best explanation I have found.

## Credits
**Many thanks to Lucas Zimerman ([@lucas-zimerman](https://github.com/lucas-zimerman))** and his repository [lucas-zimerman/Asus-ROG-Strix-freeze-repository](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository). His reverse engineering of the ASUS EC firmware ([issue #3](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/3)) and his list of reported cases ([issue #2](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/2)) shaped a large part of this investigation. **His repository has much more detail than this one, so read it first.** Every point below that comes from his work is marked **[Lucas Zimerman]**. Everything else (tests, logs, measurements) is from my own unit.

> **Status: not solved** (December 2026). The next step is the ASUS service center. I will update this repository with the result.

## The machine
| Item | Value |
|---|---|
| Model | ROG Strix G16 **G614JV** (2023) |
| CPU / GPU | Intel Core **i9-13980HX** / RTX 4060 Laptop + Intel UHD |
| BIOS / EC | **G614JV.334** (latest on the ASUS site) / EC **0.53** |
| CPU microcode / Intel ME | 0x12F / 16.1.38.2676 |
| RAM | 2×16 GB DDR5-5600 (third-party; it **also froze with the original RAM**) |
| SSD | WD PC SN740 512 GB (original, fw 73101000) + a second NVMe (it **also froze with it removed**) |

## Full documentation
| Document | Contents |
|---|---|
| [docs/freeze-log.md](docs/freeze-log.md) | **Every freeze, Sep → Dec 2026**: date, boot time, freeze time, uptime, what was open, conditions (monitor, hub, charger, GPU mode, profile) |
| [docs/tests.md](docs/tests.md) | **Every test and change** in chronological order, with its result |
| [docs/background-and-symptoms.md](docs/background-and-symptoms.md) | How it started, every symptom in detail (screens, red lines, audio, fans, LEDs), the instant power-offs and the GPU timeouts |
| [docs/firmware.md](docs/firmware.md) | Firmware inventory vs. latest versions |

## The symptom
- **Total freeze:** the image stops and the mouse and keyboard stop responding. There is no blue screen, no automatic reboot and no recovery. The only way out is holding the power button.
- Sometimes the **battery LED blinks orange** (on the charger).
- **Fans:** in Oct–Nov they often ramped up and stayed high. In December (factory image) they did not react.
- **Screens:** until October the internal screen often went **black with blinking red lines at the top** (hybrid mode, external monitor showing the frozen desktop). Since late November the picture just freezes, with no lines. Sometimes the **audio gets stuck in a loop**.
- **Secondary problems:** a few **instant power-offs under heavy GPU load** (games, OCCT) and some recovered **NVIDIA timeouts (0x141)**. See [background-and-symptoms](docs/background-and-symptoms.md).
- **Nothing is logged.** Windows records only `Kernel-Power 41` with **BugcheckCode = 0**. There is no dump and no WHEA/hardware error, and even the forced-crash keyboard shortcut does not produce a dump.
- **When:** mostly **idle or light use** (browsing, IDE, even just clicking to open Chrome). It has never happened right after power-on.
- **Time from boot to freeze:** 26 min to 5 h 47 min. On ordinary days since late November, **23 of 25** freezes happened between ~2 h 45 min and 3 h 05 min after power-on (or after a normal restart, one case). The two exceptions came back to back on the evening of 12/12, only **~30 and ~26 min** after power-on (the shortest ever recorded). Rebooting "resets the clock". On 07/12 the count matched the time since **power-on** (2 h 59 min), not the Windows kernel uptime (15 h 45 min after a Fast Startup resume), which suggests the count restarts with the hardware, not with the OS (one case).
- It started **at least at the beginning of 2026**. I only began logging it in detail in September 2026. Dozens of occurrences.

## What I ruled out (and how)
| Hypothesis | Test | Result |
|---|---|---|
| My software (WSL, Docker, Hyper-V, apps) | **ASUS Cloud Recovery** (factory image from the BIOS), BIOS defaults (F9), offline, nothing installed, no WSL/hypervisor | **Froze twice**: once still in factory audit mode (2 h 23 min, with the second SSD removed) and once on the clean factory Windows (5 h 47 min) |
| Windows itself / drivers | **Ubuntu 26.04.1 live USB** (nothing installed on the laptop), open-source drivers only (nouveau), microcode pinned to the same 0x12F, idle | **Froze after 4 h 34 min**: screen, network (not even ping/ARP) and kernel all stopped. The NMI watchdog with panic was on and **nothing** came out over netconsole |
| Charger / outlet | Used **on battery only** (power-saving mode, nothing connected) | **Froze too** |
| Second SSD | Removed | Froze |
| RAM | Original vs. third-party | Froze with both |
| GPU driver / GPU mode | NVIDIA 566.07 (factory) and 617.14; Intel 6790/7092; MUX Ultimate and Hybrid | Froze in all combinations |
| Memory Integrity (HVCI) / hypervisor | On and off | Froze in both |
| Performance profile | Silent, Performance, Turbo | Froze in all |
| EC state | **EC reset** (40 s power button), 07/11 | Froze again 2 days later |
| Polling the EC every second (monitoring tools) | 1 h 19 min of EC polling at 1 Hz | No freeze, so polling the EC is not a trigger |
| Charger plug/unplug as a trigger (suggested by **[Lucas Zimerman]**) | 07/12: battery → plugged in → unplugged → plugged in, per-second log of AC state | **Not a trigger.** No freeze near any transition; it froze 15 min after the last plug-in, at 2 h 59 min |
| Stress | OCCT CPU, GPU, VRAM, RAM, CPU+RAM (5–15 min each) | Passed. **The freezes are not load-related** |
| Malware, battery health | Scans; battery report | Clean / good |

**Conclusion:** the freeze needs neither Windows, nor any driver, nor my software, nor the charger. **It is hardware or low-level firmware.**

## The best explanation so far (hypothesis), by Lucas Zimerman
**[Lucas Zimerman]** Summary of his reverse engineering of the EC firmware ([issue #3](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/3)), across BIOS 313 → 334 on the G614J* family:
- When the board's combined **power-good** signal drops for a moment (likely the **VCCIN_AUX** regulator, or DDR5 VDD2 / 3.3 V), the EC immediately drops **SYS_PWROK**. That turns off the CPU core regulator **without reset and without shutdown**, so the laptop stays "frozen but powered".
- The **fast orange LED** is the EC's "charge error/timeout" state. The EC is still alive and only notices that everything else stopped. That is why on battery there is no LED, but the freeze is the same.
- This matches everything I see: no log, no NMI/panic output on Linux (the CPU has no core voltage), fans not reacting in the recent freezes, and the EC still responding to the power button.
- **No BIOS fixes it:** the reaction logic never changed from 313 to 334. Updates only removed some triggers.

My own data adds two points to his analysis:
1. **It also happens on battery only.** His unit never froze on battery.
2. On Linux, the package **never entered PC6/PC8/PC10** during the whole session and still froze, so deep package C-states are **not required**. Core C6/C7 were in use.

This is a **hypothesis**, not an ASUS diagnosis.

## Other findings (for technicians)
- **HAL event 21** on every time sync: the ACPI `_SRT` method of BIOS 334 fails (`_SRT timeout fail`), so the RTC is not updated. Another G614JV owner on BIOS 334 reports the same ([ROG forum](https://rog-forum.asus.com/t5/rog-strix-series/g614jv-bios-334-acpi-firmware-bug-causing-system-freezes/td-p/1157154)). There is no proven timing link to the freezes.
- **PHAT / HwErrRec "boot error" record** (Health = 0) appears in the boot right after an abnormal shutdown. It is a consequence, not a cause.
- **Windows Update offered a BIOS 331 capsule** (older than the installed 334). I removed it before rebooting. Watch out for this.
- Ubuntu ACPI errors at boot (`_UPC/_PLD` duplicates, `TZ.THRM`, missing `TPL1`, `SEN2`, `WQ00`) are known BIOS noise with no timing relation.
- SMART is clean on both SSDs.

## What I will try next
1. **Ubuntu live with `intel_idle.max_cstate=1`** (cores limited to C1), 2 sessions of 7 h or more: are idle transitions the trigger?
2. **MemTest86**, one full pass.
3. Optional: **full shutdown vs. Fast Startup**, to confirm that the ~3 h count starts at power-on.
4. **ASUS service center**, asking for a board/CPU/power diagnosis with a long (6 h or more), light-use test before return.

## Data in this repository
| Path | What it is |
|---|---|
| [`data/`](data/README.md) | **All per-second logs** (27/11, factory test 06/12 02:04, 06/12 12:30, Ubuntu 06/12 19:05, charger test 07/12 10:56, RAM reseat overnight 08/12 00:04), described in data/README.md |
| `data/2026-12-06_ubuntu-live/monitor-linux.ndjson` | One JSON line per second, 14:37:39 → **19:05:23 (freeze)**, Ubuntu live. Fields: CPU %, interrupts, package C-states (`pc2…pc10`), package W, CPU/NVMe temps, SMI count, GPE/SCI, AC/battery, top processes |
| `data/2026-12-06_windows-12-30/*.ndjson` | Windows, one line per second up to the **12:30:58 freeze** (1 h 09 min after boot). The 12:29:52 file also polls the EC (CPU temp, fans) |
| `tools/windows/monitor-segundo.ps1` | The 1 Hz Windows logger (PowerShell; writes and flushes every line so the last second survives a freeze) |
| `tools/linux/` | The Linux live kit: 1 Hz logger (`monitor-linux.py`), session setup (NMI watchdog panic, netconsole, persistent journal) and post-freeze collection |

Times are local (UTC−03:00). Comments in the scripts are in Portuguese.

Personal information (names, serial numbers, hostnames, IP/MAC addresses, account data) has been removed. Raw Windows event logs and hardware inventories are not published for that reason.

## If you have the same problem
- Add your case (model, BIOS, LED, on AC or battery, idle or load) to [lucas-zimerman's poll](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/1), or open an issue here.
- Before paying for repairs, run the **Linux live USB test**. If it freezes there too, the technician cannot blame Windows or drivers.
- **[Lucas Zimerman]** With every freeze, record: the time, the LED state, AC or battery, what you were doing, and whether a USB-C device was powered by the laptop.

## References
- [Asus-ROG-Strix-freeze-repository: EC firmware analysis (issue #3)](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/3) and [list of reported cases (issue #2)](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/2)
- ROG forum:
  - [G614JV BIOS 334 freezes](https://rog-forum.asus.com/t5/rog-strix-series/g614jv-bios-334-acpi-firmware-bug-causing-system-freezes/td-p/1157154)
  - [G16 orange LED + freezing](https://rog-forum.asus.com/t5/gaming-notebooks/g16-battery-indicator-flashing-orange-and-system-freezing/td-p/1017434)
  - [G614JI random freeze](https://rog-forum.asus.com/t5/rog-strix-series/rog-strix-g16-g614ji-random-freeze/td-p/955097)
  - [G814JI freezing, hardware confirmed](https://rog-forum.asus.com/t5/gaming-notebooks/asus-rog-strix-g814ji-keeps-on-freezing-with-blinking-orange/td-p/1005261)
- [ASUS G614JV BIOS downloads](https://www.asus.com/supportonly/g614jv/helpdesk_bios/)

*Labels used in my notes: FACT = measured or logged; HYPOTHESIS = plausible explanation still to be tested.*
