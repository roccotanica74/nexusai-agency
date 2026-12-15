# pod_verifica.ps1 - verifica completa sul pod dopo una modifica al gioco:
#   upload -> import -> test Gut -> test nativo -> screenshot 3D -> APK
# Scarica APK e screenshot sul PC.
#
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_verifica.ps1
#
# NOTE (regole AGENTS.md):
#  - funzione RunSsh (MAI "Ssh": PowerShell e' case-insensitive -> ricorsione)
#  - 2>$null su ssh/scp, ErrorActionPreference=Continue
#  - il progetto viene copiato in /work/godot (scp -r dir crea /work/godot)

param(
    [string]$OutDir = "$env:USERPROFILE\Desktop",
    [switch]$SaltaTest
)

$ErrorActionPreference = "Continue"
$dir = "C:\llm"
$pod = Get-Content "$dir\pod.json" -Raw | ConvertFrom-Json
$key = "$dir\vast_ed25519"
$proj = "C:\Users\Gian Mario\Documents\Progetto predefinito\HistoriaKids\godot"
$remote = "/work/godot"

function RunSsh($cmd) { & ssh.exe -i $key -p $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes -o ServerAliveInterval=30 -o ConnectTimeout=40 ("root@" + $pod.host) $cmd 2>$null }

Write-Host ("pod: {0}:{1} ({2}, {3:N3} USD/h)" -f $pod.host, $pod.port, $pod.gpu, $pod.price) -ForegroundColor Cyan

Write-Host "=== 1. carico il progetto ===" -ForegroundColor Cyan
# REGOLA: mai "scp -r" di una cartella con molti file (misurato: 1 KB/s effettivo).
# Un solo archivio: 12,7 MB in 13 s (circa 1 MB/s).
$tgz = "C:\llm\proj.tgz"
if (Test-Path $tgz) { Remove-Item $tgz -Force }
& tar.exe -czf $tgz --exclude=.godot --exclude=.import -C $proj .
Write-Host ("   archivio: " + [math]::Round((Get-Item $tgz).Length / 1MB, 2) + " MB")
& scp.exe -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null $tgz ("root@" + $pod.host + ":/tmp/proj.tgz") 2>$null
RunSsh "rm -rf $remote /work/build; mkdir -p $remote /work/build; tar xzf /tmp/proj.tgz -C $remote" | Out-Null
$check = RunSsh "test -f $remote/project.godot && echo PROGETTO-OK || echo PROGETTO-MANCANTE"
Write-Host ("   " + ($check -join " "))
if (($check -join " ") -notmatch "PROGETTO-OK") { throw "caricamento progetto fallito" }

# checker delle skill (godot-nodes-scenes, godot-gdscript): sempre nella verifica
$skills = "C:\Users\Gian Mario\Documents\Progetto predefinito\.agents\skills"
& scp.exe -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null "$skills\godot-nodes-scenes\scripts\check_godot_project.py" ("root@" + $pod.host + ":/root/check_godot_project.py") 2>$null
& scp.exe -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null "$skills\godot-gdscript\assets\check_scripts_compile.gd" ("root@" + $pod.host + ":/root/check_scripts_compile.gd") 2>$null

Write-Host "=== 2. import + checker skill + test + screenshot + APK ===" -ForegroundColor Cyan
$job = @'
set -u
P=__P__
cd $P
echo "--- versioni ---"
godot --version
echo "--- import (1-3 min) ---"
godot --headless --path $P --import 2>&1 | tail -4
echo "--- errori di import ---"
godot --headless --path $P --import 2>&1 | grep -iE "error|failed" | head -8 || true
echo "--- CHECKER skill godot-nodes-scenes: check_godot_project.py ---"
python3 /root/check_godot_project.py $P 2>&1 | tail -4
echo "--- CHECKER skill godot-gdscript: check_scripts_compile.gd ---"
godot --headless --path $P --script /root/check_scripts_compile.gd 2>&1 | grep -E "BROKEN|scripts checked|SCRIPT ERROR|Parse Error" | tail -10
'@
if (-not $SaltaTest) {
    $job += @'

echo "--- test Gut ---"
godot --headless --path $P -s addons/gut/gut_cmdln.gd -gdir=res://tests/gut -gexit -glog=1 2>&1 | tail -6
echo "--- test nativo ---"
godot --headless --path $P res://tests/test_phase1.tscn 2>&1 | tail -10
echo "--- smoke village_demo (120 frame) ---"
godot --headless --path $P --fixed-fps 60 --quit-after 120 res://worlds/village/village_demo.tscn > /tmp/run_v.log 2>&1; echo "exit=$?"
grep -nE "SCRIPT ERROR|^ERROR:" /tmp/run_v.log | head -6 || true
'@
}
$job += @'

echo "--- screenshot con il modello 3D ---"
mkdir -p /work
# timeout: su alcuni host Xvfb si blocca (P10) e non deve fermare la verifica
timeout 90 xvfb-run -a godot --path $P --rendering-driver opengl3 res://tests/capture_player.tscn 2>&1 | grep -E "PLAYER_FOUND|MODELLO|ANIM_PLAYER|visual child|SHOT_RESULT|SHOT_FAIL" | head -12 || true
ls -l /work/shot_luca.png 2>/dev/null || echo "screenshot non prodotto (host senza Xvfb funzionante)"

echo "--- export APK ---"
mkdir -p /work/build
godot --headless --path $P --export-debug "Android" /work/build/historia.apk 2>&1 | tail -8
ls -l /work/build/historia.apk 2>/dev/null || echo "APK NON PRODOTTO"
'@
$job = $job.Replace("__P__", $remote) -replace "`r", ""
$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($job))
$res = RunSsh ("echo $b64 | base64 -d > /root/verifica.sh; bash /root/verifica.sh")
$res | ForEach-Object { Write-Host $_ }

Write-Host "=== 3. scarico APK e screenshot ===" -ForegroundColor Cyan
$stamp = Get-Date -Format "yyyyMMdd-HHmm"
$apk = Join-Path $OutDir ("HistoriaKids-test-" + $stamp + ".apk")
& scp.exe -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null ("root@" + $pod.host + ":/work/build/historia.apk") $apk 2>$null
if (Test-Path $apk) { Write-Host ("APK: " + $apk + " (" + [math]::Round((Get-Item $apk).Length / 1MB, 1) + " MB)") -ForegroundColor Green }
$shot = Join-Path $dir "out\shot_luca.png"
New-Item -ItemType Directory -Force -Path (Split-Path $shot) | Out-Null
& scp.exe -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null ("root@" + $pod.host + ":/work/shot_luca.png") $shot 2>$null
if (Test-Path $shot) { Write-Host ("screenshot: " + $shot) -ForegroundColor Green }
