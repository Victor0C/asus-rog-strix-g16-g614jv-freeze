#!/usr/bin/env python3
# Monitor de 1 em 1 segundo para o Ubuntu live (SÓ LEITURA). Investigação de congelamentos G614JV, 06/12/2026.
# Uma linha JSON por segundo, alinhada ao relógio, gravada com flush + fsync (o último segundo antes do congelamento fica no disco).
# Inclui as mensagens novas do kernel (/dev/kmsg) de cada segundo. Rodar com sudo.
# CPU: temperatura pelo coretemp (direto do processador, SEM consultar o EC). Ventoinhas (EC, via asus-nb-wmi) a cada 5 s;
# com --sem-ec, não lê ventoinhas; com --ec-1s, lê a cada segundo (teste do EC).
import os, sys, time, json, glob, subprocess, select, argparse

ap = argparse.ArgumentParser()
ap.add_argument('--saida', default=os.path.expanduser('~' + os.environ.get('SUDO_USER', '') + '/travamentos'))
ap.add_argument('--horas', type=float, default=14)
g = ap.add_mutually_exclusive_group(); g.add_argument('--sem-ec', action='store_true'); g.add_argument('--ec-1s', action='store_true')
a = ap.parse_args()
os.makedirs(a.saida, exist_ok=True)
arq = os.path.join(a.saida, time.strftime('monitor-linux-%Y-%m-%d_%H-%M-%S.ndjson'))
fd = os.open(arq, os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o644)
def grava(obj):
    os.write(fd, (json.dumps(obj, separators=(',', ':'), ensure_ascii=False) + '\n').encode()); os.fsync(fd)

def ler(p, d=None):
    try:
        with open(p) as f: return f.read().strip()
    except Exception: return d

# --- fontes de sensores (descobertas uma vez)
hw = {}
for h in glob.glob('/sys/class/hwmon/hwmon*'):
    hw.setdefault(ler(h + '/name', '?'), []).append(h)
def temps(nome):
    out = {}
    for h in hw.get(nome, []):
        for t in sorted(glob.glob(h + '/temp*_input')):
            lab = ler(t.replace('_input', '_label'), os.path.basename(t)); v = ler(t)
            if v is not None: out[lab] = int(v) // 1000
    return out
fans = [f for n in ('asus', 'asus_nb_wmi', 'asus-nb-wmi') for h in hw.get(n, []) for f in sorted(glob.glob(h + '/fan*_input'))]
freqs = sorted(glob.glob('/sys/devices/system/cpu/cpu[0-9]*/cpufreq/scaling_cur_freq'))
ac = [p for p in glob.glob('/sys/class/power_supply/*') if ler(p + '/type') == 'Mains']
bat = [p for p in glob.glob('/sys/class/power_supply/*') if ler(p + '/type') == 'Battery']
discos = [os.path.basename(d) for d in glob.glob('/sys/block/*') if not os.path.basename(d).startswith(('loop', 'ram', 'zram'))]

# --- nvidia-smi contínuo (só se o driver NVIDIA estiver carregado; no live normalmente é nouveau)
nv = None; gpu = ''; gpu_t = 0
if subprocess.run(['sh', '-c', 'command -v nvidia-smi'], capture_output=True).returncode == 0:
    try:
        nv = subprocess.Popen(['nvidia-smi', '--query-gpu=pstate,temperature.gpu,power.draw,utilization.gpu,memory.used,clocks.gr,clocks_event_reasons.active',
                               '--format=csv,noheader,nounits', '-lms', '1000'], stdout=subprocess.PIPE, text=True)
        os.set_blocking(nv.stdout.fileno(), False)
    except Exception: nv = None

# --- mensagens do kernel: só as novas
try:
    kfd = os.open('/dev/kmsg', os.O_RDONLY | os.O_NONBLOCK); os.lseek(kfd, 0, os.SEEK_END)
except Exception: kfd = None
def kmsg():
    out = []
    while kfd is not None:
        try: r = os.read(kfd, 8192)
        except BlockingIOError: break
        except OSError: continue   # mensagem sobrescrita (EPIPE): seguir
        if not r: break
        s = r.decode(errors='replace'); cab, _, msg = s.partition(';'); out.append(cab.split(',')[0] + ':' + msg.split('\n')[0][:300])
    return out

def stat():
    v = {}
    for l in open('/proc/stat'):
        p = l.split()
        if p[0] == 'cpu': v['cpu'] = list(map(int, p[1:9]))
        elif p[0] in ('ctxt', 'intr', 'procs_running', 'procs_blocked'): v[p[0]] = int(p[1])
    return v
def mem():
    m = {}
    for l in open('/proc/meminfo'):
        k, x = l.split(':'); m[k] = int(x.split()[0])
    return m
def dstats():
    r = {}
    for l in open('/proc/diskstats'):
        p = l.split()
        if p[2] in discos: r[p[2]] = (int(p[5]), int(p[9]), int(p[12]))   # setores lidos, escritos, ms em IO
    return r
def procs_cpu():
    r = {}
    for d in os.listdir('/proc'):
        if d.isdigit():
            try:
                s = open('/proc/%s/stat' % d).read(); nome = s[s.find('(') + 1:s.rfind(')')]; p = s[s.rfind(')') + 2:].split()
                r[int(d)] = (nome, int(p[11]) + int(p[12]), int(p[21]) * os.sysconf('SC_PAGE_SIZE'))
            except Exception: pass
    return r


# --- (Ubuntu 06/12) contadores de firmware: SMI (MSR 0x34), estados de pacote, energia, status térmico; GPE/SCI do ACPI
import struct
try: mfd = os.open('/dev/cpu/0/msr', os.O_RDONLY)
except Exception: mfd = None
def msr(r):
    try: return struct.unpack('<Q', os.pread(mfd, 8, r))[0]
    except Exception: return None
MSRS = {'smi': 0x34, 'pc2': 0x60D, 'pc3': 0x3F8, 'pc6': 0x3F9, 'pc8': 0x630, 'pc10': 0x632, 'tsc': 0x10, 'pkg_j': 0x611}
gpes = sorted(glob.glob('/sys/firmware/acpi/interrupts/gpe[0-9A-Fa-f][0-9A-Fa-f]')) + ['/sys/firmware/acpi/interrupts/sci']
def gpe():
    r = {}
    for g in gpes:
        v = ler(g)
        if v and not v.startswith('0 '): r[os.path.basename(g)] = int(v.split()[0])
    return r
m0 = {k: msr(v) for k, v in MSRS.items()} if mfd is not None else None
up0 = float(ler('/proc/uptime').split()[0]); boot = time.time() - up0
grava({'tipo': 'inicio', 't': time.strftime('%Y-%m-%dT%H:%M:%S%z'), 'boot': time.strftime('%Y-%m-%dT%H:%M:%S%z', time.localtime(boot)),
       'kernel': os.uname().release, 'cmdline': ler('/proc/cmdline'), 'bios': ler('/sys/class/dmi/id/bios_version'),
       'ec': ler('/sys/class/dmi/id/ec_firmware_release'), 'hwmon': sorted(hw.keys()), 'ventoinhas': len(fans), 'nvidia_smi': nv is not None,
       'nmi_watchdog': ler('/proc/sys/kernel/nmi_watchdog'), 'hardlockup_panic': ler('/proc/sys/kernel/hardlockup_panic'),
       'pstore': os.listdir('/sys/fs/pstore') if os.path.isdir('/sys/fs/pstore') else None, 'modo_ec': 'sem' if a.sem_ec else ('1s' if a.ec_1s else '5s'), 'pid': os.getpid()})

s0 = stat(); d0 = dstats(); p0 = procs_cpu(); hz = os.sysconf('SC_CLK_TCK'); n = 0
fim = time.time() + a.horas * 3600; prox = int(time.time()) + 1
while time.time() < fim:
    dt = prox - time.time()
    if dt > 0: time.sleep(dt)
    t0 = time.perf_counter(); n += 1; agora = time.time()
    s1 = stat(); d1 = dstats(); m = mem()
    dc = [x - y for x, y in zip(s1['cpu'], s0['cpu'])]; tot = sum(dc) or 1
    o = {'t': time.strftime('%Y-%m-%dT%H:%M:%S', time.localtime(agora)) + '.%03d' % int(agora % 1 * 1000), 'up_s': int(agora - boot),
         'cpu': round(100 * (tot - dc[3] - dc[4]) / tot, 1), 'iowait': round(100 * dc[4] / tot, 1), 'irq': round(100 * (dc[5] + dc[6]) / tot, 2),
         'run': s1['procs_running'], 'bloq': s1['procs_blocked'], 'ctxsw': s1['ctxt'] - s0['ctxt'], 'intr_s': s1['intr'] - s0['intr'],
         'livre_mb': m.get('MemAvailable', 0) // 1024, 'commit_mb': m.get('Committed_AS', 0) // 1024, 'slab_mb': m.get('Slab', 0) // 1024,
         'swap_mb': (m.get('SwapTotal', 0) - m.get('SwapFree', 0)) // 1024, 'dirty_mb': m.get('Dirty', 0) // 1024}
    if m0 is not None:
        m1 = {k: msr(v) for k, v in MSRS.items()}
        dtsc = (m1['tsc'] - m0['tsc']) or 1
        o['smi'] = m1['smi']; o['smi_s'] = m1['smi'] - m0['smi']
        o['pc'] = {k: round(100 * (m1[k] - m0[k]) / dtsc, 1) for k in ('pc2', 'pc3', 'pc6', 'pc8', 'pc10') if m1[k] is not None and m0[k] is not None}
        if m1['pkg_j'] is not None: o['pkg_w'] = round(((m1['pkg_j'] - m0['pkg_j']) & 0xffffffff) * 6.103515625e-05 / max(dtsc / 2.4192e9, 0.001), 1)
        tst = msr(0x1B1); o['pkg_therm'] = hex(tst) if tst is not None else None
        m0 = m1
    o['gpe'] = gpe()
    if freqs:
        f = [int(ler(x, 0)) for x in freqs]; o['mhz_med'] = sum(f) // len(f) // 1000; o['mhz_max'] = max(f) // 1000
    ct = temps('coretemp'); o['temp_cpu'] = ct.get('Package id 0', max(ct.values()) if ct else None); o['temp_nucleo_max'] = max(ct.values()) if ct else None
    for nome in ('nvme', 'acpitz', 'nouveau', 'iwlwifi_1', 'iwlwifi'):
        tv = temps(nome)
        if tv: o['temp_' + nome] = list(tv.values())
    o['io'] = {k: [(d1[k][0] - d0[k][0]) // 2048, (d1[k][1] - d0[k][1]) // 2048, d1[k][2] - d0[k][2]] for k in d1 if k in d0 and d1[k] != d0[k]}   # MB lidos, MB escritos, ms ocupado
    if ac: o['tomada'] = ler(ac[0] + '/online') == '1'
    if bat: o['bat'] = int(ler(bat[0] + '/capacity', -1))
    if nv:
        try:
            while True:
                l = nv.stdout.readline()
                if not l: break
                gpu = l.strip(); gpu_t = agora
        except Exception: pass
        o['gpu'] = gpu; o['gpu_idade_s'] = int(agora - gpu_t) if gpu_t else None
    if fans and not a.sem_ec and (a.ec_1s or n % 5 == 1):
        o['ventoinhas_rpm'] = [int(ler(x, -1)) for x in fans]
    if n % 15 == 1:
        p1 = procs_cpu()
        top = sorted(((p1[k][1] - p0.get(k, (0, p1[k][1]))[1], p1[k][0]) for k in p1), reverse=True)[:5]
        o['top_cpu'] = ' '.join('%s=%d%%' % (nm, 100 * d / hz / 15) for d, nm in top)
        o['top_mem'] = ' '.join('%s=%dMB' % (v[0], v[2] // 1048576) for v in sorted(p1.values(), key=lambda v: -v[2])[:5])
        p0 = p1
    km = kmsg()
    if km: o['kmsg'] = km[-20:]
    o['ms'] = int((time.perf_counter() - t0) * 1000)
    grava(o); s0 = s1; d0 = d1
    prox += 1
    while prox <= time.time(): prox += 1
grava({'tipo': 'fim', 't': time.strftime('%Y-%m-%dT%H:%M:%S%z'), 'amostras': n})
