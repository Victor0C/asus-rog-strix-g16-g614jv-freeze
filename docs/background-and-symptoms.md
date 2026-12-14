# Background and symptoms in detail

[← back to README](../README.md) · [Freeze log](freeze-log.md) · [Tests](tests.md)

## How it started (as I remember it)
1. The laptop (G614JV, 2023) came with ASUS's factory Windows 11. For work I used it in **dual boot with Ubuntu** (GRUB). **No freezes** in that period.
2. I added a **second NVMe SSD** (512 GB). The laptop kept working without freezes.
3. I replaced the dual boot with **Windows 11 + WSL2**: formatted, clean install, set up WSL. **The freezes started after this format, at least at the beginning of 2026.**
4. Later (date not recorded), believing it was a memory problem, I upgraded the RAM from 16 GB (original) to 2×16 GB DDR5-5600. It did not help.
5. I formatted again with the official Microsoft image (current install from 05/09/2026). It kept freezing.
6. On 05–06/12/2026 I did the ASUS factory restore (Cloud Recovery) and ran Ubuntu from a USB stick. **It froze on both.**

Interpretation today: the freezes started around the time of the format, but they also happen on the factory image and on Linux. The format probably coincided with the problem appearing (or with heavier daily use), rather than causing it. The laptop is **out of warranty**.

## Class A: the total freeze (main problem)
What I see and feel:
- **Everything stops at once**: picture, mouse cursor, keyboard (Caps Lock LED does not toggle), sound.
- **No blue screen and no automatic reboot.** I waited long periods, and it never recovers. Only holding the power button works.
- **Screens:**
  - Until October (hybrid GPU mode, external HDMI monitor): the **internal screen often went black with blinking red lines/bands at the top**, while the external monitor kept showing the frozen desktop. Sometimes the internal screen just went off.
  - From late November (Ultimate mode, and later on the factory image and Linux): **no red lines**, the picture simply freezes.
- **Sound:** during a browser call (21/10) the audio got **stuck in a loop/buzz**. Other times there is a strange noise, or simply silence.
- **Fans:**
  - In October–November several freezes came with the **fans ramping up and staying high**.
  - In others the fans stayed normal.
  - In December (factory image) the fans **did not react**.
- **Battery LED:**
  - On 07/11 (charger connected): **white steady, battery LED orange blinking (~1 Hz), third LED off**.
  - On 05/12: battery LED blinking orange.
  - On many other freezes the LED was "normal" or not observed.
- **USB devices** stay powered (mouse LEDs on).
- The forced-crash keyboard shortcut switched off the USB peripherals but produced **no blue screen and no dump** (01/12).

When it happens:
- **Idle or light use** most of the time: IDE, browser, terminal, video calls, or just clicking to open Chrome. It also happened while gaming (Valhalla, RDR2), but not more often than at idle.
- **Almost never right after boot.** Until 12/12 the shortest uptime was 1 h 09 min. On the evening of 12/12 it froze twice in a row only ~30 and ~26 min after power-on. On work days the typical uptime was ~3 h, and at most 5 h 47 min.
- On work days (boot ~08:00) it froze **between 11:00 and 12:30 almost every day** for months, and again ~3 h after an afternoon boot.
- **Rebooting resets the clock**: a planned reboot around 10:30 seemed to avoid the late-morning freeze (an informal observation).
- Sessions with **sleep/resume** in the middle behaved the same (timed from resume).
- **On AC and on battery.** With and without the external monitor and the USB hub.

What Windows records:
- Only `Kernel-Power 41`, BugcheckCode 0, no power-button timestamp, no WHEA errors.
- No `MEMORY.DMP`, minidump or LiveKernelReport for the freeze itself.
- No warning or error in the minutes before. The last log lines are routine background activity.
- Event 6008 often reports a time *earlier* than activity that was still logged.

What Linux recorded (Ubuntu live, 06/12):
- Nothing. The NMI watchdog (hard/soft lockup panic on) printed nothing over netconsole. The machine stopped answering ping and **ARP** in the same second.
- The per-second log shows normal idle values up to the last second: CPU 0.2–1.4%, package 4–7 W, 60 °C, no I/O, no memory pressure, no new SMI or ACPI GPE activity.

## Class B: instant power-off under GPU load (secondary)
- **26/10** playing Valhalla, **20/11** playing Valhalla (29 min after boot, CPU/GPU ~70 °C), and **07/11** during OCCT 3D Adaptive Switch (rapid 25–100% load steps).
- The laptop simply **turned off**, with no freeze first. Same KP41 with BugcheckCode 0.
- Windows cannot cut power without logging, so this is a hardware/firmware power protection (VRM / EC / charging circuit).
- It may share a cause with class A (power delivery), but that is not proven.

## GPU timeouts (secondary)
- NVIDIA `nvlddmkm` timeouts (event 153 and LiveKernelEvent **0x141** dumps): 05/09 (Valhalla), 17/10, 25/10, 01/11 and 20/11 (event 153 while gaming).
- Also a **0x1A8** (display configuration) and a **0x193** live dump in September.
- These were recovered TDRs, **not** the total freezes. The analysed dumps point to `nvlddmkm` in a TDR stack, without a private-symbol root cause.
- After late November (Ultimate mode, factory drivers) no more GPU timeouts appeared, but the total freezes continued.

## Other observations
- **HAL event 21 / `_SRT timeout fail`:** the BIOS 334 ACPI method that sets the RTC fails on every time sync.
- **PHAT "boot error" record:** appears in the boot after an abnormal shutdown. A consequence, not a cause.
- **ASUS Cloud Recovery got stuck** ~2 h 20 min on "Installing INFUpdate_DCH_ROG": the installer was waiting for OneDrive to exit. Not related to the freeze, but useful to know if you try the factory restore.
- **Windows Update offered BIOS 331** (older than the installed 334). If you are on 334, hide or remove it.
- After running Ubuntu live, **Windows showed the clock 3 h ahead** (Linux wrote the RTC in UTC). Not related, but it confuses log analysis.
