# pod_verifica.ps1 - verifica completa sul pod dopo una modifica al gioco:
#   import -> test Gut -> test nativo -> screenshot con il modello 3D -> APK
# Scarica APK e screenshot sul PC.
#
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_verifica.ps1

param(
    [string]$OutDir = "$env:USERPROFILE\Desktop",
    [switch]$SaltaTest
)

$ErrorActionPreference = "Stop"
$dir = "C:\llm"
$pod = Get-Content "$dir\pod.json" -Raw | ConvertFrom-Json
$key = "$dir\vast_ed25519"
$proj = "C:\Users\Gian Mario\Documents\Progetto predefinito\HistoriaKids\godot"

function Ssh($cmd) { & ssh -i $key -p $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes -o ServerAliveInterval=30 -o ConnectTimeout=40 ("root@" + $pod.host) $cmd 2>&1 }

Write-Host ("pod: {0}:{1} ({2}, {3:N3} USD/h)" -f $pod.host, $pod.port, $pod.gpu, $pod.price) -ForegroundColor Cyan

Write-Host "=== 1. carico il progetto ===" -ForegroundColor Cyan
Ssh "rm -rf /work/project && mkdir -p /work/project /work/build" | Out-Null
& scp -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -r $proj ("root@" + $pod.host + ":/work/project/")
if ($LASTEXITCODE -ne 0) { throw "caricamento progetto fallito" }

Write-Host "=== 2. import + test + screenshot + APK ===" -ForegroundColor Cyan
$job = @'
set -u
cd /work/project
echo "--- versioni ---"
godot --version
echo "--- import (1-3 min) ---"
godot --headless --path /work/project --import 2>&1 | tail -4
echo "--- errori di import ---"
godot --headless --path /work/project --import 2>&1 | grep -iE "error|failed" | head -8 || true
'@
if (-not $SaltaTest) {
    $job += @'

echo "--- test Gut ---"
godot --headless --path /work/project -s addons/gut/gut_cmdln.gd -gdir=res://tests/gut -gexit -glog=1 2>&1 | tail -8
echo "--- test nativo ---"
godot --headless --path /work/project res://tests/test_phase1.tscn 2>&1 | tail -12
'@
}
$job += @'

echo "--- screenshot con il modello 3D ---"
mkdir -p /work
xvfb-run -a godot --path /work/project --rendering-driver opengl3 res://tests/capture_player.tscn 2>&1 | grep -E "PLAYER_FOUND|MODELLO|visual child|SHOT_RESULT|SHOT_FAIL|ERROR" | head -12
ls -l /work/shot_luca.png 2>/dev/null || echo "screenshot non prodotto"

echo "--- export APK ---"
mkdir -p /work/build
godot --headless --path /work/project --export-debug "Android" /work/build/historia.apk 2>&1 | tail -8
ls -l /work/build/historia.apk 2>/dev/null || echo "APK NON PRODOTTO"
'@
$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($job -replace "`r", "")))
$res = Ssh ("echo $b64 | base64 -d > /root/verifica.sh; bash /root/verifica.sh")
$res | ForEach-Object { Write-Host $_ }

Write-Host "=== 3. scarico APK e screenshot ===" -ForegroundColor Cyan
$stamp = Get-Date -Format "yyyyMMdd-HHmm"
$apk = Join-Path $OutDir ("HistoriaKids-test-" + $stamp + ".apk")
& scp -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null ("root@" + $pod.host + ":/work/build/historia.apk") $apk 2>$null
if (Test-Path $apk) { Write-Host ("APK: " + $apk + " (" + [math]::Round((Get-Item $apk).Length / 1MB, 1) + " MB)") -ForegroundColor Green }
& scp -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null ("root@" + $pod.host + ":/work/shot_luca.png") (Join-Path $dir "out\shot_luca.png") 2>$null
if (Test-Path (Join-Path $dir "out\shot_luca.png")) { Write-Host ("screenshot: " + (Join-Path $dir "out\shot_luca.png")) -ForegroundColor Green }
