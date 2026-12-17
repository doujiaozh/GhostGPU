$ErrorActionPreference='Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$d = Join-Path $root 'data'
New-Item -ItemType Directory -Force $d | Out-Null
$a = for($i=0;$i -lt 64;$i++){ '{0:x8}' -f ((($i*7+3)%11)+1) }
$b = for($i=0;$i -lt 64;$i++){ '{0:x8}' -f ((($i*5+2)%13)+1) }
Set-Content -Path (Join-Path $d 'a.hex') -Value $a -Encoding ascii
Set-Content -Path (Join-Path $d 'b.hex') -Value $b -Encoding ascii
