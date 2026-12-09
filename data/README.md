# Data

| Folder | Freeze | Content |
|---|---|---|
| `2026-11-27_windows-11-47/` | 27/11 11:47:55, 3 h 41 min after boot (Windows + WSL, work day) | First per-second monitor (CPU, DPC/ISR, memory/commit, pools, disk, threads, top processes). Last line = last second before the freeze |
| `2026-12-06_factory-windows-02-04/` | 06/12 02:04:35, 5 h 46 min 52 s after boot (**clean factory Windows, offline**) | `heartbeat.txt` (UTF-16): one timestamp per second from 20:27:03. It ends with 43 null bytes, so it froze in the middle of a write |
| `2026-12-06_windows-12-30/` | 06/12 12:30:58, 1 h 09 min after boot (factory Windows + factory drivers) | Per-second monitor incl. NVIDIA (P-state, temp, power, clocks, throttle reasons). The `12-29-52` file also polls the EC (CPU temp, 3 fans, GPU MUX mode) |
| `2026-12-06_ubuntu-live/` | 06/12 19:05:23, 4 h 34 min after boot (**Ubuntu live USB**) | Per-second monitor: package C-states, package W, temps, SMI, GPE/SCI, interrupts, memory, top processes. One line containing local IP addresses was removed |
| `2026-12-07_windows-10-56/` | 07/12 10:56:15, **2 h 59 min 31 s after power-on** (07:56:44, Fast Startup resume). Charger transition test | Per-second monitor without EC polling (no fans / CPU temp). `tomada` = on AC, `bat` = battery %: plugged in 08:43:12, unplugged 10:02:26, plugged in 10:41:08. Note: `up_s` is the Windows kernel uptime (since 06/12 19:11:12, because of the Fast Startup resume), not the time since power-on |
| `2026-12-08_windows-00-04/` | 08/12 00:04:48, **2 h 54 min 31 s after power-on** (07/12 21:10:17, Fast Startup). RAM modules had just been reseated. Left on overnight, idle, on AC at 100% | Per-second monitor without EC polling. Last line = last second before the freeze. `up_s` is the Windows kernel uptime, not the time since power-on |

Times are local (UTC−03:00). Process names are kept (one desktop app name anonymized as `app`). No personal data.
