# Freeze log: every event, September → December 2026

[← back to README](../README.md)

All times are local (UTC−03:00, America/Sao_Paulo). Dates are DD/MM/2026.

## How the time of each freeze was determined
- **KP41:** `Kernel-Power 41` is written by Windows at the *next* boot. It marks the **recovery**, not the freeze. Every one of these had **BugcheckCode = 0**, `PowerButtonTimestamp = 0` and `WHEABootErrorCount = 0`.
- **From 23/11:** the freeze moment comes from the **last heartbeat** of a background service that logs every ~30 s (ASUS Framework). The next expected heartbeat never arrived.
- **Per-second monitor:** used on 27/11, 06/12 (Windows) and 06/12 (Ubuntu). The last written line marks the freeze to within 1 s.
- **Event 6008** ("previous shutdown was unexpected") often reported a time *earlier* than activity that was still logged, so it was not used as the freeze time.
- **Uptime** = time from boot (Kernel-General 12) to the freeze.
- **NI** = not informed or not recorded for that event.

## Classes of events
| Class | Description |
|---|---|
| **A: total freeze** | The main problem: picture stops, no input, held power button needed |
| **B: instant power-off** | Machine just turned off, only under heavy GPU load (games, OCCT) |
| **GPU TDR** | NVIDIA timeout (`nvlddmkm` event 153 and/or LiveKernelEvent 0x141 dump). Windows recovered or not, depending on the case |
| **Unexplained reboot** | KP41 found in the logs with no user report attached. Probably class A, not confirmed |

---

## Phase 1: September to 27 October (Windows 11 clean install + WSL2; RAM already upgraded 16 → 32 GB earlier, after the freezes had started, date not recorded)

Most of these were found in the event log afterwards, so details are scarce. The pattern is already visible: **nearly every morning between ~11:00 and ~12:30**, about 3 h after the usual ~08:00 boot on work days.

| Date | KP41 (recovery) | Reported freeze | Class | Notes |
|---|---|---|---|---|
| 05/09 | — | ~13:07 | GPU TDR | Dump 0x1A8 (display configuration failed) |
| 05/09 | 15:42 | NI | reboot | |
| 05/09 | — | ~19:00 | GPU TDR | Dump 0x141 `nvlddmkm` while playing Assassin's Creed Valhalla (hard hang) |
| 08/09 | 11:01 | ~11:00 | A | |
| 08/09 | — | 20:14 | GPU TDR | Live dump 0x193 (dwm context) |
| 09/09 | 11:30 | ~11:30 | A | Process monitor running: Chrome, VS Code, WSL (vmmem ~6 GB) |
| 10/09 | 11:08 | 11:07 | A | |
| 11/09 | 12:13 | NI | reboot | |
| 14/09 | 11:07 | 11:06 | A | |
| 17/09 | 12:08 | 12:07 | A | |
| 21/09 | 12:08 | NI | reboot | |
| 22/09 | 12:34 | NI | reboot | |
| 23/09 | 12:29 | NI | reboot | |
| 24/09 | 11:25 | ~11:25 | A | |
| 25/09 | 12:26 | NI | reboot | |
| 28/09 | 11:30 | 11:27 | A | |
| 29/09 | 12:11 | 12:10 | A | |
| 30/09 | 12:25 | NI | reboot | |
| 01/10 | 11:51 | NI | reboot | |
| 01/10 | 16:14 | 16:13 | A | |
| 03/10 | 20:25 and 20:34 | NI | reboot ×2 | Right after updating NVIDIA (617.14) and Intel (7092) drivers. The series already existed before this |
| 05/10 | 11:44 | NI | reboot | |
| 06/10 | 11:50 | NI | reboot | "Low virtual memory" warning at 11:45 |
| 07/10 | 11:26 | NI | reboot | |
| 08/10 | 12:16 and 15:49 | NI | reboot ×2 | |
| 09/10 | 12:06 | ~12:04 | A | Internal screen **black with a reddish band at the top**; external monitor showed the frozen desktop. A memory monitor showed 77% commit at the last sample, so memory was not exhausted |
| 13/10 | 11:20 | NI | reboot | |
| 14/10 | 11:37 | NI | reboot | |
| 15/10 | 12:01 and 16:26 | NI | reboot ×2 | |
| 16/10 | 11:09 | ~11:08 | A | Total freeze including audio and input. VS Code Remote-WSL, HDMI monitor, USB hub, charger |
| 17/10 | — | 18:06 | GPU TDR | 0x141 `nvlddmkm` dump, not noticed by the user |
| 18/10 | 15:42 | NI | reboot | |
| 19/10 | 11:43 | ~11:38 | A | Internal screen off, external frozen, **fans ramped up and stayed high**, USB devices still powered. Caps Lock, Ctrl+Alt+Del and Win+Ctrl+Shift+B: no reaction |
| 20/10 | 11:23 | ~11:22 | A | Both screens frozen. **Internal: blinking red lines at the top, black below.** Chrome, VS Code, terminal, editors open |
| 20/10 | 16:58 | ~16:56 | A | Same red lines. Chrome, Docker, DB client, terminal |
| 21/10 | 11:11 | ~11:10 | A | **External monitor disconnected** (hub and charger connected). Red lines, **stuck/looping audio** during a browser call |
| 22/10 | 11:24 | ~11:24 | A | **USB hub disconnected** (monitor connected). Red lines and noise |
| 23/10 | 12:12 | NI | reboot | |
| 25/10 | — | 14:22 | GPU TDR | 0x141 `nvlddmkm` dump |
| 25/10 | 14:45, 15:01, 15:47 | NI | reboot ×3 | |
| 26/10 | 07:49, 08:04, 12:12 | NI | reboot ×3 | |
| 26/10 | 21:18 | ~21:18 | **B** | **Instant power-off** playing Valhalla, original ASUS charger, no monitor or hub |
| 27/10 | 11:47 | ~11:35 | A | The day after the Intel graphics driver was rolled back to 6790. Same apps, everything connected, fans "as before" |

## Phase 2: 28 October to 29 November (same Windows; tests one at a time)

| Date | Boot | Freeze | Uptime | Class | Conditions / notes |
|---|---|---|---|---|---|
| 01/11 | NI | ~16:49 | NI | A | Only Valhalla and Discord open; charger; "same symptoms" |
| 01/11 | — | 22:41 | 44 min | GPU TDR | 0x141 `nvlddmkm` dump |
| 04/11 | NI | ~11:52 | NI | A | **On battery only, nothing connected** (no charger, monitor, hub, mouse or keyboard), *Silent* profile, work apps. Artifacts/noise |
| 04/11 | 11:53 | ~15:15 | ~3 h 22 | A | Everything connected |
| 06/11 | resume 07:59 | ~11:35 | ~3 h 36 after resume | A | *Performance* profile. Black screen with red lines, noise, **fans ramped up** |
| 07/11 | NI | NI | — | **B** | **Power-off during OCCT "3D Adaptive Switch" (25–100%, 500 ms)** at 8 min 38 s. CPU ~98 °C, GPU ~87 °C. A second identical run passed |
| 07/11 | NI | NI | NI | A | Charger connected. Picture frozen, Caps Lock dead, fans normal. **LEDs: 1st white steady, 2nd (battery) orange blinking ~1 Hz, 3rd off.** ~90% battery after reboot. **EC reset (40 s) done afterwards** |
| 09/11 | resume 07:55 | ~11:55 | ~4 h after resume | A | **2 days after the EC reset.** LED not observed |
| 10/11 | NI | ~12:09 | NI | A | Charger, HDMI, hub |
| 11/11 | NI | ~12:05 | NI | A | Same conditions |
| 13/11 | 08:30 | ~11:01–11:10 | ~2 h 40 | A | **Fast Startup disabled.** Battery LED normal |
| 13/11 | 14:04 | ~17:00 | ~3 h | A | |
| 16/11 | 07:59 | 11:52 | 3 h 52 | A | LED normal, everything connected |
| 17/11 | 07:56 | ~11:37 | 3 h 41 | A | LED normal |
| 17/11 | 11:37 | before 14:57 | < 3 h 20 | A | |
| 19/11 | 08:06 | ~11:51 | ~3 h 45 | A | Found in logs |
| 19/11 | 13:46 | ~16:49 | ~3 h | A | Found in logs |
| 20/11 | 13:11 | 17:31 | 4 h 20 | A | Playing Valhalla. NVIDIA event 153 at 17:17 |
| 20/11 | 17:32 | 18:01 | 29 min | **B** | **Instant power-off playing Valhalla**, CPU/GPU ~70 °C, battery 100%, charger |
| 20/11 | 18:45 | 22:20 | 3 h 35 | A or B | Playing Valhalla. Found in logs |
| 22/11 | 10:26 | 15:57 | 5 h 30 | A | Playing Red Dead Redemption 2, **internal screen only**, "not hot". *Memory Integrity off since 20/11* |
| 23/11 | 07:59 | 10:42 | 2 h 43 | A | Work day |
| 24/11 | 08:00 | 10:53 | 2 h 53 | A | Work day |
| 26/11 | 07:59 | 12:21 | 4 h 21 | A | Work day |
| 27/11 | 08:06 | **11:47:55** | 3 h 41 | A | **First freeze captured by the per-second monitor.** WSL VM (~4 GB), terminal, Chrome, OneDrive |
| 27/11 | 11:48 | 16:34 | 4 h 46 | A | |
| 29/11 | 14:48 | ~19:06 | 4 h 18 | A | **GPU mode Ultimate** (NVIDIA only, MUX). RDR2. **No red lines, just frozen.** Waited a long time, no recovery |

## Phase 3: 30 November to 4 December (work days; the "3 hours" series)

In this week, **10 of 10** work-day sessions froze between **2 h 54 min and 3 h 05 min** after boot. Some sessions on other days ran 3.5–4.7 h without freezing, so the timer is **not** fixed.

| Date | Boot | Last heartbeat (freeze) | Uptime |
|---|---|---|---|
| 30/11 | 08:02:37 | 11:01:35 | 2 h 58 min 57 s |
| 30/11 | 13:58:12 | 16:55:14 | 2 h 57 min 01 s |
| 01/12 | 07:59:04 | 10:56:59 | 2 h 57 min 55 s |
| 01/12 | 13:30:59 | 16:35:24 | 3 h 04 min 25 s |
| 01/12 | 17:32:06 | 20:36:00 | 3 h 03 min 54 s. **Forced-crash keyboard shortcut (configured as Right Ctrl + Space ×2) tried:** mouse, keyboard and headset turned off, but **no blue screen and no dump** |
| 02/12 | 08:01:44 | 11:00:39 | 2 h 58 min 55 s |
| 03/12 | 08:00:47 | 10:58:12 | 2 h 57 min 25 s |
| 03/12 | 13:20:46 | 16:15:13 | 2 h 54 min 27 s |
| 04/12 | 07:57:13 | 10:59:10 | 3 h 01 min 57 s |
| 04/12 | 13:46:42 | 16:41:52 | 2 h 55 min 10 s |

All: WSL Ubuntu and Armoury Crate running, no red lines reported ("just freezes everything"). No WHEA, `nvlddmkm` or display error in this period.

## Phase 4: 5–6 December (decisive tests)

| Date | Boot | Freeze | Uptime | Conditions |
|---|---|---|---|---|
| 05/12 | ~17:00 | ~19:23–19:26 | ~2 h 23 | **ASUS Cloud Recovery, factory audit mode**, BIOS defaults (F9), **second SSD physically removed**. Total freeze: mouse stopped, **battery LED blinking orange, fans did not ramp up**. Recorded on video |
| 06/12 | 20:17:43 (05/12) | **02:04:35** | 5 h 46 min 52 s | **Clean factory Windows, offline**, no user software, no WSL/hypervisor, no Armoury Crate or GPU vendor drivers yet, sleep disabled, light use. A 1-line-per-second heartbeat file ended with 43 null bytes (frozen mid-write) |
| 06/12 | 11:21:42 | **12:30:58** | 1 h 09 min | Factory drivers + Armoury Crate installed, Memory Integrity and hypervisor on. **Froze the moment Chrome was clicked to open.** Per-second monitor (with EC polling started 66 s earlier). No red lines, no fan ramp |
| 06/12 | 12:35:04 | — | — | **EC polling test:** 1 h 19 min of EC reads every second, **no freeze** (stopped to boot Ubuntu) |
| 06/12 | 14:30:49 | **19:05:23** | 4 h 34 min | **Ubuntu 26.04.1 live USB**, nothing installed, open-source drivers, microcode 0x12F, idle, on AC at 100%. NMI watchdog with panic + netconsole: **no output**. Ping/ARP from another PC died at the same second |

## Phase 5: 7–9 December (charger test, RAM reseat, Windows 26H2)

| Date | Power-on | Freeze | Time since power-on | Conditions |
|---|---|---|---|---|
| 07/12 | 07:56:44 (Fast Startup resume; Windows kernel running since 06/12 19:11) | **10:56:15** (last per-second line) | **2 h 59 min 31 s** | Factory Windows 24H2 + WSL/Docker, hypervisor and Memory Integrity on, NVIDIA 566.07. Work use (Orca, Chrome, Docker, Armoury Crate). **Charger test:** started on battery, plugged in 08:43, unplugged 10:02, plugged in 10:41. Froze **on AC, 15 min after plugging in**, battery 63%. Per-second monitor without EC polling: normal values up to the last second (CPU 6–13%, GPU P5 63 °C ~11 W). LED and fans NI |
| 07/12 | 13:25:07 (**cold boot**, after a full shutdown at 12:22) | ~16:15:28–16:16:50 (last logged event) | **~2 h 50–2 h 52 min** | First freeze on **Windows 11 26H2** (installed earlier that day). WSL/hypervisor running. No per-second monitor. AC/battery, LED and fans NI |
| 07/12 | 21:10:17 (Fast Startup) | **08/12 00:04:48** (last per-second line) | **2 h 54 min 31 s** | **RAM modules removed and reseated** just before this session. Left on overnight, idle, on AC at 100%, CPU 0–11% in the last seconds. Per-second monitor (no EC polling) |
| 08/12 | 07:58:43 (cold boot) | ~10:43:30–10:48 (last logged event) | **~2 h 45–2 h 49 min** | Work use, WSL running. No monitor. Details NI |
| 08/12 | 13:50:50 (Fast Startup, after a normal shutdown at 12:50) | ~16:35:58–16:36:50 (last logged event) | **~2 h 45–2 h 46 min** | Work use. No monitor. Details NI |
| 09/12 | 08:06:01 (Fast Startup) | ~10:54:41–10:56 (last logged event) | **~2 h 49–2 h 50 min** | Work use. No monitor. Details NI |
| 09/12 | 13:48:07 (Fast Startup, after a normal shutdown at 13:01) | ~16:36:52–16:38 (last logged event) | **~2 h 49–2 h 50 min** | Work use. No monitor. Details NI |

**New observation (one case):** the freeze matched the **time since the laptop was powered on** (2 h 59 min), not the uptime of the Windows kernel (15 h 45 min, because Fast Startup resumed a hibernated kernel). This points to a count that restarts when the hardware powers on, not to the operating system. The later cases agree: after a normal shutdown and power-on (08/12 13:50, 09/12 13:48) and after a cold boot (07/12 13:25, 08/12 07:58), the ~3 h count restarted from zero each time.

**7–9 December in short:** 7 class A freezes in 3 days, all ~2 h 45–3 h 00 after power-on, all with KP41 code 0 and no WHEA or dump. **Reseating the RAM changed nothing** (froze at 2 h 54 min). **Windows 26H2** changed nothing. The most recent cases came slightly earlier (~2 h 45–2 h 50) than the late-November series (2 h 54–3 h 05).

## Phase 6: 10–12 December (two freezes far outside the pattern)

| Date | Powered on | Freeze | Time since power-on | Conditions |
|---|---|---|---|---|
| 10/12 | 14:06:54 (Fast Startup, after a normal shutdown at 13:03) | after 16:57:24 (last logged event; exact time NI, next boot the following morning) | **≥ 2 h 50 min** | Work use. No monitor. Details NI |
| 11/12 | 08:00:51 (cold boot, after the previous freeze) | ~10:52:00–10:53 (last logged event) | **~2 h 51–2 h 52 min** | Work use. No monitor. Details NI |
| 12/12 | 18:56:45 (Fast Startup, after 1 h 12 min powered off; started on battery, charger plugged in 26 s later) | ~19:26:39–19:28 (last logged event) | **~30–32 min** | No monitor. Details NI |
| 12/12 | 19:28:32 (cold boot, right after the previous freeze) | ~19:54:05–19:57 (last logged event) | **~26–28 min** | No monitor. Details NI |

All four: KP41 code 0, no WHEA, no dump, Windows 26H2, BIOS 334.

**10–12 December in short:** the first two follow the usual ~2 h 50 pattern. The two on the evening of 12/12 are the **shortest ever recorded** (~30 and ~26 min, back to back) and **do not fit** the "~3 h after power-on" pattern. Before them the laptop had been on for 1 h 26 min (16:18–17:44) without freezing and then off for 1 h 12 min. The cause of the early freezes is unknown (load, temperature and power conditions not recorded). Sessions that ended before the window did not freeze (for example 11/12 20:05–22:55, shut down by me at 2 h 49 min 47 s).

## Phase 7: 14–15 December (back to the pattern)

| Date | Powered on | Freeze | Time since power-on | Conditions |
|---|---|---|---|---|
| 14/12 | 08:01:47 (Fast Startup) | ~10:49:44–10:51 (last logged event) | **~2 h 48–2 h 49 min** | Work use. No monitor. Details NI |
| 14/12 | 14:05:29 (Fast Startup, after a normal shutdown at 13:19) | ~16:52:41–16:53 (last logged event) | **~2 h 47–2 h 48 min** | Work use. No monitor. Details NI |
| 15/12 | 09:38:37 (**normal restart**; on since 08:00:52) | after 12:25:01 (last logged event; exact time NI, next boot 13:32) | **≥ 2 h 46 min** after the restart | No monitor. Details NI |
| 15/12 | 13:32:45 (cold boot, after the previous freeze) | ~16:23:06–16:25 (last logged event) | **~2 h 50–2 h 52 min** | Work use. No monitor. Details NI |

All four: KP41 code 0, no WHEA, no dump, Windows 26H2, BIOS 334.

**14–15 December in short:** back to the usual ~2 h 45–2 h 52 after power-on. The 15/12 09:38 case suggests that a **normal restart also resets the count**, not only a shutdown (one case, exact freeze time unknown).

## The same symptom on battery
- **04/11 ~11:52**: on battery, nothing connected, Silent profile. Froze.
- The user reports other battery-only freezes too (no exact time recorded).

## Summary of uptime-to-freeze (class A, sessions without sleep)
2.4 · 2.5 · 2.7 · 2.7 · 2.9 · 2.75–2.85 (×5: 07–09/12) · 2.9–3.1 (×12: work week ×10 + 07/12 + 08/12 overnight) · 3.3 · 3.4 · 3.5 · 3.6 · 3.7 · 3.7 · 3.8 · 3.9 · 4.0 · 4.1 · 4.3 · 4.4 · 4.6 · 4.8 · 5.5 · 5.8 h, plus a single **1.15 h** case, and two back-to-back cases on 12/12 at **~0.5 h** and **~0.45 h**. Not counted above: 10/12 (≥ 2.85 h), 11/12 (~2.85 h), 14/12 (~2.8 h ×2), 15/12 (≥ 2.75 h after a restart, ~2.85 h).
