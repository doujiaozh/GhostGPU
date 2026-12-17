$ErrorActionPreference = 'Stop'
$r = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $r

$b = Join-Path $r 'build'
$d = Join-Path $r 'data'
New-Item -ItemType Directory -Force $b | Out-Null
New-Item -ItemType Directory -Force $d | Out-Null

$iv = $null
$vv = $null
$candidates = @()
if ($env:IVERILOG_BIN) { $candidates += $env:IVERILOG_BIN }
$candidates += (Join-Path $r 'tools\iverilog\bin')
$candidates += 'D:\iverilog\bin'
foreach ($c in $candidates) {
  if ((Test-Path (Join-Path $c 'iverilog.exe')) -and (Test-Path (Join-Path $c 'vvp.exe'))) {
    $iv = Join-Path $c 'iverilog.exe'
    $vv = Join-Path $c 'vvp.exe'
    break
  }
}
if (-not $iv) {
  $cmd = Get-Command iverilog.exe -ErrorAction SilentlyContinue
  if ($cmd) {
    $iv = $cmd.Definition
    $vv = Join-Path (Split-Path -Parent $iv) 'vvp.exe'
  }
}
if (-not $iv -or -not (Test-Path $vv)) {
  Write-Error "iverilog/vvp not found. Set IVERILOG_BIN or install Icarus Verilog."
  exit 1
}

& (Join-Path $r 'gen.ps1')

function run($f, $a, $n) {
  $si = New-Object System.Diagnostics.ProcessStartInfo
  $si.FileName = $f
  $si.Arguments = ($a -join ' ')
  $si.WorkingDirectory = $r
  $si.UseShellExecute = $false
  $si.CreateNoWindow = $true
  $si.RedirectStandardOutput = $true
  $si.RedirectStandardError = $true
  $p = New-Object System.Diagnostics.Process
  $p.StartInfo = $si
  $p.Start() | Out-Null
  $v = 0
  do {
    $s = 0
    $t = 0
    $l = @(Get-Process -Name iverilog,ivl,ivlpp,vvp -ErrorAction SilentlyContinue)
    foreach ($x in $l) {
      try {
        $s = $s + $x.WorkingSet64
        $t = $t + $x.PeakWorkingSet64
      } catch {}
    }
    if ($s -gt $v) { $v = $s }
    if ($t -gt $v) { $v = $t }
    [System.Threading.Thread]::Sleep(4)
  } while (-not $p.HasExited)
  $so = $p.StandardOutput.ReadToEnd()
  $se = $p.StandardError.ReadToEnd()
  $p.WaitForExit()
  Set-Content -Path (Join-Path $b ($n + '.out')) -Value $so -Encoding ascii
  Set-Content -Path (Join-Path $b ($n + '.err')) -Value $se -Encoding ascii
  return @($v, $p.ExitCode, $so, $se)
}

$ca = @('-g2012','-o',(Join-Path $b 'sim.vvp'),(Join-Path $r 'rtl\g.v'),(Join-Path $r 'rtl\m.v'),(Join-Path $r 'rtl\s.v'),(Join-Path $r 'rtl\x.v'),(Join-Path $r 'rtl\z.v'),(Join-Path $r 'tb\t.v'))
$z = run $iv $ca 'cc'
$m1 = $z[0]
$e1 = $z[1]
if ($e1 -ne 0) {
  $z[3]
  exit $e1
}
$z = run $vv @((Join-Path $b 'sim.vvp')) 'sim'
$m2 = $z[0]
$e2 = $z[1]
$o = $z[2]
$o
$z[3]
$h = (Get-Process -Id $PID).PeakWorkingSet64
$p1 = [math]::Round($m1 / 1MB, 3)
$p2 = [math]::Round($m2 / 1MB, 3)
$ph = [math]::Round($h / 1MB, 3)
$pt = [math]::Round([math]::Max($m1, $m2) / 1MB, 3)
$pa = [math]::Round(($h + [math]::Max($m1, $m2)) / 1MB, 3)
"CC=$e1"
"SIM=$e2"
"CC_PEAK_MB=$p1"
"SIM_PEAK_MB=$p2"
"HOST_PEAK_MB=$ph"
"TOOL_PEAK_MB=$pt"
"ALL_PEAK_MB=$pa"
if ($o -notmatch 'PASS') { exit 3 }
if ($e2 -ne 0) { exit $e2 }
if ($pa -ge 200) { exit 4 }
exit 0
