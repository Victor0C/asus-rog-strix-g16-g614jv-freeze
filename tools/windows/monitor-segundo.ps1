# Monitor de 1 em 1 segundo até o congelamento (SÓ LEITURA). Pedido do usuário em 06/12/2026.
# Saída: Área de Trabalho\monitor-AAAA-MM-DD_HH-mm-ss.ndjson (1 linha JSON por segundo, write-through + flush a cada linha).
# Otimização: contadores de desempenho criados uma vez (leitura em microssegundos); nvidia-smi como processo contínuo
# (-lms 1000, só se lê a última linha); itens caros espaçados (ASUS WMI/WSL a cada 5 s, top processos a cada 15 s).
# Rodar como ADMINISTRADOR para ler as ventoinhas/MUX pelo ASUS WMI (só leitura, DSTS).
# 06/12 12:30: incluída temp_cpu_c a cada segundo (ASUS WMI DSTS 0x00120094, ~20 ms). A zona ACPI (temp_acpi_c) fica fixa em ~28 °C e não é a CPU.
# Campo "ms" = tempo gasto na coleta daquela linha. Parar: criar o arquivo PARAR-MONITOR.txt na Área de Trabalho, ou fechar o processo.
param([double]$Horas = 14)
$ErrorActionPreference = 'SilentlyContinue'
$desk = [Environment]::GetFolderPath('Desktop')
$arq  = Join-Path $desk ("monitor-{0}.ndjson" -f (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
$stop = Join-Path $desk 'PARAR-MONITOR.txt'
Remove-Item $stop -ErrorAction SilentlyContinue
$fs = New-Object IO.FileStream($arq, [IO.FileMode]::Append, [IO.FileAccess]::Write, [IO.FileShare]::Read, 4096, [IO.FileOptions]::WriteThrough)
$enc = New-Object Text.UTF8Encoding $false
function Grava([string]$s) { $b = $enc.GetBytes($s + "`n"); $fs.Write($b, 0, $b.Length); $fs.Flush($true) }
$inv = [Globalization.CultureInfo]::InvariantCulture
function N($v, $d = 1) { [Math]::Round([double]$v, $d).ToString($inv) }
function J([string]$s) { '"' + ($s -replace '\\', '\\' -replace '"', '\"') + '"' }

# --- contadores (criados uma vez)
function PC($cat, $ctr, $inst = '') { try { $c = New-Object Diagnostics.PerformanceCounter($cat, $ctr, $inst, $true); [void]$c.NextValue(); $c } catch { $null } }
$C = [ordered]@{
  cpu      = PC 'Processor Information' '% Processor Time' '_Total'
  perf     = PC 'Processor Information' '% Processor Performance' '_Total'
  dpc      = PC 'Processor Information' '% DPC Time' '_Total'
  intr     = PC 'Processor Information' '% Interrupt Time' '_Total'
  dpcq     = PC 'Processor Information' 'DPCs Queued/sec' '_Total'
  intrs    = PC 'Processor Information' 'Interrupts/sec' '_Total'
  queue    = PC 'System' 'Processor Queue Length'
  ctxsw    = PC 'System' 'Context Switches/sec'
  threads  = PC 'System' 'Threads'
  procs    = PC 'System' 'Processes'
  avail    = PC 'Memory' 'Available MBytes'
  commit   = PC 'Memory' 'Committed Bytes'
  limit    = PC 'Memory' 'Commit Limit'
  npool    = PC 'Memory' 'Pool Nonpaged Bytes'
  ppool    = PC 'Memory' 'Pool Paged Bytes'
  pfault   = PC 'Memory' 'Page Faults/sec'
  pagesin  = PC 'Memory' 'Pages Input/sec'
  diskidle = PC 'PhysicalDisk' '% Idle Time' '_Total'
  diskq    = PC 'PhysicalDisk' 'Current Disk Queue Length' '_Total'
  diskr    = PC 'PhysicalDisk' 'Disk Read Bytes/sec' '_Total'
  diskw    = PC 'PhysicalDisk' 'Disk Write Bytes/sec' '_Total'
}
$tz = @(); try { $tz = (New-Object Diagnostics.PerformanceCounterCategory('Thermal Zone Information')).GetInstanceNames() | ForEach-Object { PC 'Thermal Zone Information' 'Temperature' $_ } | Where-Object { $_ } } catch {}
$mhzBase = (Get-CimInstance Win32_Processor | Select-Object -First 1).MaxClockSpeed
Add-Type -AssemblyName System.Windows.Forms
$pw = [Windows.Forms.SystemInformation]::PowerStatus

# --- nvidia-smi contínuo
$gpu = ''; $gpuT = [DateTime]::MinValue
$smi = Get-Command nvidia-smi.exe -ErrorAction SilentlyContinue
if ($smi) {
  $psi = New-Object Diagnostics.ProcessStartInfo($smi.Source, '--query-gpu=pstate,temperature.gpu,power.draw,utilization.gpu,memory.used,clocks.gr,clocks.mem,clocks_event_reasons.active,fan.speed --format=csv,noheader,nounits -lms 1000')
  $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.CreateNoWindow = $true
  $nv = [Diagnostics.Process]::Start($psi)
  $script:nvTask = $nv.StandardOutput.ReadLineAsync()
}

# --- ASUS WMI (ventoinhas, modo de GPU) a cada 5 s
$atk = Get-CimInstance -Namespace root\wmi -ClassName AsusAtkWmi_WMNB | Select-Object -First 1
function Dsts($id) { try { ([uint32](Invoke-CimMethod -InputObject $atk -MethodName DSTS -Arguments @{ Device_ID = [uint32]$id }).device_status) -band 0xFFFF } catch { -1 } }

# --- cabeçalho
$os = Get-CimInstance Win32_OperatingSystem; $boot = $os.LastBootUpTime
$hdr = '{"tipo":"inicio","t":' + (J (Get-Date -Format o)) + ',"boot":' + (J $boot.ToString('o')) + ',"build":' + (J "$($os.Version)") +
       ',"bios":' + (J (Get-CimInstance Win32_BIOS).SMBIOSBIOSVersion) + ',"hipervisor":' + ([string](Get-CimInstance Win32_ComputerSystem).HypervisorPresent).ToLower() +
       ',"contadores_ok":' + (@($C.Values | Where-Object { $_ }).Count) + ',"contadores_total":' + $C.Count + ',"zonas_termicas":' + @($tz).Count +
       ',"nvidia_smi":' + ([string][bool]$smi).ToLower() + ',"asus_wmi":' + ([string][bool]$atk).ToLower() + ',"pid":' + $PID + '}'
Grava $hdr

$fim = (Get-Date).AddHours($Horas); $n = 0; $prevCpu = @{}
$sw = [Diagnostics.Stopwatch]::StartNew()
$prox = [DateTime]::Now.Date.AddSeconds([Math]::Ceiling(([DateTime]::Now - [DateTime]::Now.Date).TotalSeconds))
while ([DateTime]::Now -lt $fim) {
  $espera = ($prox - [DateTime]::Now).TotalMilliseconds; if ($espera -gt 0) { [Threading.Thread]::Sleep([int]$espera) }
  $t0 = $sw.Elapsed.TotalMilliseconds; $agora = [DateTime]::Now; $n++
  $v = @{}; foreach ($k in $C.Keys) { $v[$k] = if ($C[$k]) { $C[$k].NextValue() } else { -1 } }
  if ($smi -and $script:nvTask.IsCompleted) { while ($script:nvTask.IsCompleted) { $l = $script:nvTask.Result; if ($l -eq $null) { break }; $gpu = $l.Trim(); $gpuT = $agora; $script:nvTask = $nv.StandardOutput.ReadLineAsync() } }
  $s = New-Object Text.StringBuilder 900
  [void]$s.Append('{"t":').Append((J $agora.ToString('yyyy-MM-ddTHH:mm:ss.fff'))).Append(',"up_s":').Append([int]($agora - $boot).TotalSeconds)
  [void]$s.Append(',"cpu":').Append((N $v.cpu)).Append(',"mhz":').Append([int]($mhzBase * $v.perf / 100)).Append(',"dpc":').Append((N $v.dpc 2)).Append(',"intr":').Append((N $v.intr 2))
  [void]$s.Append(',"dpcq_s":').Append([int]$v.dpcq).Append(',"intr_s":').Append([int]$v.intrs).Append(',"fila":').Append([int]$v.queue).Append(',"ctxsw":').Append([int]$v.ctxsw)
  [void]$s.Append(',"threads":').Append([int]$v.threads).Append(',"procs":').Append([int]$v.procs)
  [void]$s.Append(',"livre_mb":').Append([int]$v.avail).Append(',"commit_gb":').Append((N ($v.commit / 1GB) 2)).Append(',"limite_gb":').Append((N ($v.limit / 1GB) 2))
  [void]$s.Append(',"npool_mb":').Append([int]($v.npool / 1MB)).Append(',"ppool_mb":').Append([int]($v.ppool / 1MB)).Append(',"pfault_s":').Append([int]$v.pfault).Append(',"pagin_s":').Append([int]$v.pagesin)
  [void]$s.Append(',"disco_ocup":').Append((N (100 - $v.diskidle))).Append(',"disco_fila":').Append([int]$v.diskq).Append(',"disco_r_mb":').Append((N ($v.diskr / 1MB))).Append(',"disco_w_mb":').Append((N ($v.diskw / 1MB)))
  if ($tz.Count) { [void]$s.Append(',"temp_acpi_c":[').Append((($tz | ForEach-Object { [int]($_.NextValue() - 273.15) }) -join ',')).Append(']') }
  if ($atk) { [void]$s.Append(',"temp_cpu_c":').Append((Dsts 0x00120094)) }   # temperatura da CPU pela placa (ASUS WMI, mesmo código do G-Helper)
  [void]$s.Append(',"tomada":').Append(([string]($pw.PowerLineStatus -eq 'Online')).ToLower()).Append(',"bat":').Append([int]($pw.BatteryLifePercent * 100))
  if ($smi) { [void]$s.Append(',"gpu":').Append((J $gpu)).Append(',"gpu_idade_s":').Append([int]($agora - $gpuT).TotalSeconds) }
  if ($n % 5 -eq 1) {
    if ($atk) { [void]$s.Append(',"fan_cpu":').Append((Dsts 0x00110013)).Append(',"fan_gpu":').Append((Dsts 0x00110014)).Append(',"fan_meio":').Append((Dsts 0x00110031)).Append(',"mux":').Append((Dsts 0x00090016)) }
    $vm = [Diagnostics.Process]::GetProcessesByName('vmmemWSL') + [Diagnostics.Process]::GetProcessesByName('vmmem')
    [void]$s.Append(',"vmmem_mb":').Append([int](($vm | Measure-Object WorkingSet64 -Sum).Sum / 1MB))
  }
  if ($n % 15 -eq 1) {
    $ps = [Diagnostics.Process]::GetProcesses(); $lst = foreach ($p in $ps) { $cpuMs = 0; try { $cpuMs = $p.TotalProcessorTime.TotalMilliseconds } catch {}; $d = $cpuMs - [double]$prevCpu[$p.Id]; $prevCpu[$p.Id] = $cpuMs; [pscustomobject]@{ n = $p.ProcessName; d = $d; m = $p.PrivateMemorySize64; h = $p.HandleCount } }
    [void]$s.Append(',"top_cpu":').Append((J (($lst | Sort-Object d -Descending | Select-Object -First 5 | ForEach-Object { "$($_.n)=$([int]($_.d / 150))%" }) -join ' ')))
    [void]$s.Append(',"top_mem":').Append((J (($lst | Sort-Object m -Descending | Select-Object -First 5 | ForEach-Object { "$($_.n)=$([int]($_.m / 1MB))MB" }) -join ' ')))
    [void]$s.Append(',"handles":').Append([int](($lst | Measure-Object h -Sum).Sum))
  }
  $ms = $sw.Elapsed.TotalMilliseconds - $t0
  [void]$s.Append(',"ms":').Append([int]$ms).Append('}')
  Grava $s.ToString()
  $prox = $prox.AddSeconds(1); while ($prox -le [DateTime]::Now) { $prox = $prox.AddSeconds(1) }   # se atrasar, pula para o próximo segundo cheio
  if ($n % 10 -eq 0 -and (Test-Path $stop)) { break }
}
Grava ('{"tipo":"fim","t":' + (J (Get-Date -Format o)) + ',"amostras":' + $n + '}')
if ($nv -and -not $nv.HasExited) { $nv.Kill() }
$fs.Close()
