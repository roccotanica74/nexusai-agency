# pod_apk.ps1 - compila l'APK Android di HistoriaKids sul pod e lo scarica.
# Segue HANDOFF.md: import, poi export-debug in build/ (la cartella deve esistere).
#
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_apk.ps1
#      ... -Out "$env:USERPROFILE\Desktop\HistoriaKids-test.apk"

param(
    [string]$Out = "",
    [string]$Preset = "Android",
    [switch]$Release
)

$ErrorActionPreference = "Continue"
$dir = "C:\llm"
$pod = Get-Content "$dir\pod.json" -Raw | ConvertFrom-Json
$key = "$dir\vast_ed25519"
$proj = "C:\Users\Gian Mario\Documents\Progetto predefinito\HistoriaKids\godot"
if (-not $Out) { $Out = Join-Path $env:USERPROFILE ("Desktop\HistoriaKids-" + (Get-Date -Format "yyyyMMdd-HHmm") + ".apk") }

function RunSsh($cmd) { & ssh.exe -i $key -p $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes -o ServerAliveInterval=30 -o ConnectTimeout=40 ("root@" + $pod.host) $cmd 2>$null }

Write-Host "=== 1. carico il progetto sul pod ===" -ForegroundColor Cyan
RunSsh "rm -rf /work/godot /work/build; mkdir -p /work/godot /work/build" | Out-Null
# un solo archivio: scp di molti file singoli andava a 1 KB/s (misurato); 12,7 MB in 13 s
$tgz = "C:\llm\proj.tgz"
if (Test-Path $tgz) { Remove-Item $tgz -Force }
& tar.exe -czf $tgz --exclude=.godot --exclude=.import -C $proj .
& scp.exe -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null $tgz ("root@" + $pod.host + ":/tmp/proj.tgz") 2>$null
RunSsh "tar xzf /tmp/proj.tgz -C /work/godot" | Out-Null

Write-Host "=== 2. import + export ===" -ForegroundColor Cyan
$mode = if ($Release) { "--export-release" } else { "--export-debug" }
$job = @"
set -u
cd /work/godot
echo '--- versioni ---'
godot --version
ls -d assets addons 2>/dev/null | head -5
echo '--- import (primo avvio: 1-3 min) ---'
godot --headless --path /work/godot --import 2>&1 | tail -3
mkdir -p /work/build
echo '--- export $Preset ---'
godot --headless --path /work/godot $mode "$Preset" /work/build/historia.apk 2>&1 | tail -12
echo '--- esito ---'
ls -l /work/build/historia.apk 2>/dev/null || echo 'APK NON PRODOTTO'
"@
$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($job -replace "`r", "")))
$res = RunSsh ("echo $b64 | base64 -d > /root/apk.sh; bash /root/apk.sh")
$res | ForEach-Object { Write-Host $_ }

Write-Host "=== 3. scarico l'APK ===" -ForegroundColor Cyan
& scp -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null ("root@" + $pod.host + ":/work/build/historia.apk") $Out
if (Test-Path $Out) {
    Write-Host ("APK: " + $Out + "  " + [math]::Round((Get-Item $Out).Length / 1MB, 1) + " MB") -ForegroundColor Green
} else {
    Write-Host "APK non scaricato: leggi l'output dell'export sopra." -ForegroundColor Red
    exit 1
}
