# Data

| Folder | Freeze | Content |
|---|---|---|
| `2026-11-27_windows-11-47/` | 27/11 11:47:55, 3 h 41 min after boot (Windows + WSL, work day) | First per-second monitor (CPU, DPC/ISR, memory/commit, pools, disk, threads, top processes). Last line = last second before the freeze |
| `2026-12-06_factory-windows-02-04/` | 06/12 02:04:35, 5 h 46 min 52 s after boot (**clean factory Windows, offline**) | `heartbeat.txt` (UTF-16): one timestamp per second from 20:27:03. It ends with 43 null bytes, so it froze in the middle of a write |
| `2026-12-06_windows-12-30/` | 06/12 12:30:58, 1 h 09 min after boot (factory Windows + factory drivers) | Per-second monitor incl. NVIDIA (P-state, temp, power, clocks, throttle reasons). The `12-29-52` file also polls the EC (CPU temp, 3 fans, GPU MUX mode) |
| `2026-12-06_ubuntu-live/` | 06/12 19:05:23, 4 h 34 min after boot (**Ubuntu live USB**) | Per-second monitor: package C-states, package W, temps, SMI, GPE/SCI, interrupts, memory, top processes. One line containing local IP addresses was removed |

Times are local (UTC−03:00). Process names are kept (one desktop app name anonymized as `app`). No personal data.
