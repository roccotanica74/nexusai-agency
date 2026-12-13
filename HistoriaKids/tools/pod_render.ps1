# pod_render.ps1 - valida e renderizza un GLB sul pod con Blender, poi scarica.
# Usa gli strumenti del progetto: tools/validate_glb.py e tools/preview_glb.py
#
# Uso:
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_render.ps1 -Glb "C:\...\Luca_v01.glb"
#   ... -Rig            esegue anche il rig automatico (tools/rig_umanoide.py) e ri-valida
#
# Output: C:\llm\out\render\<nome>\ con fronte/lato/retro/quarti e report.json

param(
    [Parameter(Mandatory = $true)][string]$Glb,
    [string]$OutBase = "C:\llm\out\render",
    [switch]$Rig,
    [int]$TriTarget = 25000
)

$ErrorActionPreference = "Continue"
$dir = "C:\llm"
$pod = Get-Content "$dir\pod.json" -Raw | ConvertFrom-Json
$key = "$dir\vast_ed25519"
$tools = "C:\Users\Gian Mario\Documents\Progetto predefinito\HistoriaKids\tools"
$nome = [IO.Path]::GetFileNameWithoutExtension($Glb)
$outDir = Join-Path $OutBase $nome
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

function RunSsh($cmd) { & ssh.exe -i $key -p $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes -o ServerAliveInterval=30 -o ConnectTimeout=40 ("root@" + $pod.host) $cmd 2>$null }

Write-Host "=== 1. carico modello e script ===" -ForegroundColor Cyan
RunSsh "mkdir -p /work/assets /work/render" | Out-Null
& scp -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null $Glb ("root@" + $pod.host + "/work/assets/" + [IO.Path]::GetFileName($Glb))
foreach ($t in @("validate_glb.py", "preview_glb.py", "rig_umanoide.py")) {
    $p = Join-Path $tools $t
    if (Test-Path $p) { & scp -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null $p ("root@" + $pod.host + "/root/" + $t) }
}

Write-Host "=== 2. validazione ===" -ForegroundColor Cyan
$file = "/work/assets/" + [IO.Path]::GetFileName($Glb)
$job = @"
set -u
mkdir -p /work/render/$nome
blender -b -P /root/validate_glb.py -- $file /work/render/$nome 2>&1 | grep -E 'REPORT_JSON|Error:' | tail -3
blender -b -P /root/preview_glb.py -- $file /work/render/$nome 700 2>&1 | grep -E '\[preview\] bbox|Error:' | tail -2
"@
if ($Rig) {
    $job += @"

echo '--- rig automatico ---'
blender -b -P /root/rig_umanoide.py -- $file /work/render/$nome/${nome}_rig.glb $TriTarget 2>&1 | grep -E 'RIG_JSON|Error|Traceback' | tail -4
"@
}
$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($job -replace "`r", "")))
$res = RunSsh ("echo $b64 | base64 -d > /root/render.sh; bash /root/render.sh")
$res | ForEach-Object { Write-Host $_ }

Write-Host "=== 3. scarico i render ===" -ForegroundColor Cyan
& scp -i $key -P $pod.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -r ("root@" + $pod.host + ":/work/render/" + $nome + "/.") $outDir
Get-ChildItem $outDir | Select-Object Name, @{n = 'KB'; e = { [math]::Round($_.Length / 1KB, 0) } }
