#!/bin/bash
# Prepara uma sessão de teste no Ubuntu live (pendrive com persistência) e inicia o monitor.
# Uso:  sudo bash preparar-sessao.sh            (ventoinhas/EC a cada 5 s)
#       sudo bash preparar-sessao.sh --sem-ec   (não consulta o EC)
#       sudo bash preparar-sessao.sh --ec-1s    (consulta o EC a cada segundo: teste do EC)
# Não toca nos discos do notebook. Só altera o sistema do pendrive.
set -u
[ "$(id -u)" = 0 ] || { echo "Rode com sudo."; exit 1; }
U="${SUDO_USER:-ubuntu}"; H=$(getent passwd "$U" | cut -d: -f6)
D="$H/travamentos"; mkdir -p "$D"; chown "$U:" "$D"
S="$D/sessao-$(date +%Y-%m-%d_%H-%M-%S)"; mkdir -p "$S"
AQUI="$(cd "$(dirname "$0")" && pwd)"
echo "== Pasta da sessão: $S"

# 1) Persistência: sem ela, tudo se perde ao desligar no botão
if grep -qw persistent /proc/cmdline || mount | grep -qE ' on /(cow|var/lib/casper|media/.*/writable)| writable '; then
  echo "OK: persistência parece ativa."; else
  echo "ATENÇÃO: não encontrei persistência ativa. Os logs podem se perder num congelamento."; echo "         Ver GUIA (Rufus: 'Partição persistente')."; fi

# 2) Detector de travamento do kernel + registros em pstore (EFI)
cat > /etc/sysctl.d/90-travamento.conf <<'EOF'
kernel.nmi_watchdog = 1
kernel.watchdog_thresh = 10
kernel.hardlockup_panic = 1
kernel.softlockup_panic = 1
kernel.softlockup_all_cpu_backtrace = 1
kernel.hardlockup_all_cpu_backtrace = 1
kernel.panic_on_oops = 1
kernel.unknown_nmi_panic = 1
kernel.panic_on_unrecovered_nmi = 1
kernel.panic_on_io_nmi = 1
kernel.hung_task_panic = 0
kernel.panic = 0
kernel.dmesg_restrict = 0
EOF
sysctl -q --system
modprobe efi_pstore 2>/dev/null
mountpoint -q /sys/fs/pstore || mount -t pstore pstore /sys/fs/pstore 2>/dev/null

# 3) journald persistente, gravando a cada 1 s, com limite de tamanho (pendrive pequeno)
mkdir -p /var/log/journal /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/90-travamento.conf <<'EOF'
[Journal]
Storage=persistent
SyncIntervalSec=1s
SystemMaxUse=200M
EOF
systemctl restart systemd-journald

# 4) Sem suspensão, sem apagar a tela por inatividade
systemctl mask -q sleep.target suspend.target hibernate.target hybrid-sleep.target
B="DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$(id -u "$U")/bus"
sudo -u "$U" env $B gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing' 2>/dev/null
sudo -u "$U" env $B gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-battery-type 'nothing' 2>/dev/null
sudo -u "$U" env $B gsettings set org.gnome.desktop.session idle-delay 0 2>/dev/null

# 5) Retrato do ambiente
{
  echo "data: $(date -Is)"; echo "boot: $(uptime -s)"; echo "kernel: $(uname -a)"; echo "cmdline: $(cat /proc/cmdline)"
  echo "BIOS: $(cat /sys/class/dmi/id/bios_version) ($(cat /sys/class/dmi/id/bios_date)) EC: $(cat /sys/class/dmi/id/ec_firmware_release 2>/dev/null)"
  echo "produto: $(cat /sys/class/dmi/id/product_name)"; echo "microcode: $(grep -m1 microcode /proc/cpuinfo)"
  echo "secure boot: $(mokutil --sb-state 2>/dev/null)"; echo "nmi_watchdog=$(cat /proc/sys/kernel/nmi_watchdog) hardlockup_panic=$(cat /proc/sys/kernel/hardlockup_panic)"
  echo "pstore: $(ls /sys/fs/pstore 2>/dev/null | tr '\n' ' ')"; echo "C-states: $(cat /sys/devices/system/cpu/cpuidle/current_driver 2>/dev/null) $(cat /sys/module/intel_idle/parameters/max_cstate 2>/dev/null)"
  echo "== hwmon"; for h in /sys/class/hwmon/hwmon*; do echo "$h $(cat $h/name)"; done
} > "$S/ambiente.txt"
lscpu > "$S/lscpu.txt"; lspci -nnk > "$S/lspci.txt"; lsmod > "$S/lsmod.txt"; dmesg > "$S/dmesg-inicio.txt"
dmidecode -t bios -t system -t baseboard > "$S/dmidecode.txt" 2>/dev/null
journalctl -b -p warning --no-pager > "$S/avisos-boot.txt" 2>/dev/null
grep -iE 'acpi (bios )?error|mce|machine check|hardware error|firmware bug' "$S/dmesg-inicio.txt" > "$S/erros-acpi-mce-boot.txt"
cat "$S/ambiente.txt"; echo "== erros ACPI/MCE no boot: $(wc -l < "$S/erros-acpi-mce-boot.txt") linha(s)"

# 6) Inicia o monitor em segundo plano
nohup setsid python3 "$AQUI/monitor-linux.py" --saida "$D" "$@" > "$S/monitor-stdout.txt" 2>&1 &
sleep 3; echo "== Monitor iniciado (PID $!)."
echo "   Use normalmente (leve), sem suspender. Se travar: anote a hora, desligue no botão e ligue DE NOVO pelo pendrive."
echo "   Depois rode: sudo bash $AQUI/coletar-pos-travamento.sh"
