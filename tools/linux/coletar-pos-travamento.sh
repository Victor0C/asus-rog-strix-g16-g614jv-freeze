#!/bin/bash
# Rodar DEPOIS de um congelamento, já no Ubuntu do pendrive de novo:  sudo bash coletar-pos-travamento.sh
# Junta: journal da sessão anterior, mensagens do kernel, pstore (registro de pânico do detector de travamento),
# erros de hardware (MCE) relatados no boot atual, últimas linhas do monitor. Copia tudo para a partição
# do pendrive que o Windows enxerga (pasta logs-travamento), para analisar depois na pasta de travamentos.
set -u
[ "$(id -u)" = 0 ] || { echo "Rode com sudo."; exit 1; }
U="${SUDO_USER:-ubuntu}"; H=$(getent passwd "$U" | cut -d: -f6); D="$H/travamentos"
C="$D/coleta-$(date +%Y-%m-%d_%H-%M-%S)"; mkdir -p "$C"
journalctl --list-boots --no-pager > "$C/boots.txt" 2>&1
journalctl -b -1 -o short-precise --no-pager > "$C/journal-sessao-anterior.txt" 2>&1
journalctl -k -b -1 -o short-precise --no-pager > "$C/kernel-sessao-anterior.txt" 2>&1
journalctl -b -1 -p warning -o short-precise --no-pager > "$C/avisos-sessao-anterior.txt" 2>&1
dmesg > "$C/dmesg-boot-atual.txt"
grep -iE 'mce|machine check|hardware error|whea|corrected|uncorrected|acpi (bios )?error|firmware bug|lockup|watchdog|panic|nmi' "$C/dmesg-boot-atual.txt" > "$C/erros-boot-atual.txt"
grep -iE 'lockup|watchdog|panic|nmi|mce|hardware error|acpi (bios )?error|nvme|i915|xe |nouveau|timeout|reset' "$C/kernel-sessao-anterior.txt" | tail -200 > "$C/kernel-suspeitos-sessao-anterior.txt"
mkdir -p "$C/pstore"; cp -a /sys/fs/pstore/. "$C/pstore/" 2>/dev/null; cp -a /var/lib/systemd/pstore/. "$C/pstore/" 2>/dev/null
M=$(ls -t "$D"/monitor-linux-*.ndjson 2>/dev/null | sed -n 2p); [ -z "$M" ] && M=$(ls -t "$D"/monitor-linux-*.ndjson 2>/dev/null | head -1)
[ -n "$M" ] && { tail -n 180 "$M" > "$C/monitor-ultimas-180.ndjson"; echo "monitor: $M" > "$C/monitor-origem.txt"; }
{ echo "coleta: $(date -Is)"; echo "boot atual: $(uptime -s)"
  echo "pstore: $(ls "$C/pstore" | wc -l) arquivo(s)"; echo "erros no boot atual: $(wc -l < "$C/erros-boot-atual.txt")"
  echo "suspeitos no kernel anterior: $(wc -l < "$C/kernel-suspeitos-sessao-anterior.txt")"
  echo "== último registro do journal anterior:"; tail -n 3 "$C/journal-sessao-anterior.txt"
  [ -n "$M" ] && { echo "== última linha do monitor:"; grep '"t"' "$M" | tail -n 1 | cut -c1-200; }
} | tee "$C/RESUMO.txt"
chown -R "$U:" "$D"

# Copiar para a partição do pendrive visível no Windows (a do Rufus, montada em /cdrom ou /run/live/medium)
for P in /cdrom /run/live/medium /isodevice; do
  if mountpoint -q "$P"; then mount -o remount,rw "$P" 2>/dev/null
    if mkdir -p "$P/logs-travamento" 2>/dev/null && cp -r "$D"/. "$P/logs-travamento/" 2>/dev/null; then sync; echo "== Copiado para $P/logs-travamento (no Windows: <pendrive>:\\logs-travamento)"; exit 0; fi
  fi
done
echo "== Não consegui copiar para a partição do Windows. Os logs estão em $D (persistência); no Windows dá para ler com 'wsl --mount'."
