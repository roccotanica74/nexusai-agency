# pod_up.ps1 - accende un pod Vast per HistoriaKids con la procedura fissa:
#   1. guardia: nessun'altra istanza accesa (mai due pod in parallelo)
#   2. creazione on-demand (mai "price": rende l'istanza interruptible)
#   3. PRE-FLIGHT: banda PyPI e HuggingFace, GPU, disco -> se non passa, distruggo
#   4. installazione (pod_setup.sh): Godot 4.8 + template + JDK17 + Android SDK + Blender
#   5. salvo host/porta/id in C:\llm\pod.json
#
# Uso:
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_up.ps1
#   ... -Gpu "RTX 4090" -Disk 60
#   ... -SkipInstall        (solo creazione + pre-flight)

param(
    [string]$Label = "historiakids",
    [string]$Gpu = "RTX 4090",
    [int]$Disk = 60,
    [double]$MinGithubMB = 5.0,
    [double]$MinHfMB = 3.0,
    [int]$MaxCandidates = 4,
    [switch]$SkipInstall
)

$ErrorActionPreference = "Continue"
$dir = "C:\llm"
$apiKey = (Get-Content "$dir\vast.key" -Raw).Trim()
$H = @{ Authorization = "Bearer $apiKey" }
$image = "vastai/base-image:cuda-12.9.2-auto"

function Api($path) { Invoke-RestMethod -Uri ("https://console.vast.ai/api/v0/" + $path) -Headers $H -TimeoutSec 40 }
function Instances { (Invoke-RestMethod -Uri "https://console.vast.ai/api/v1/instances/" -Headers $H -TimeoutSec 30).instances }
function Destroy($id) {
    try { Invoke-WebRequest -Uri ("https://console.vast.ai/api/v0/instances/$id/") -Method Delete -Headers $H -TimeoutSec 40 -UseBasicParsing | Out-Null } catch {}
}

Write-Host "=== 1. guardia istanze ===" -ForegroundColor Cyan
$attive = Instances
if ($attive) {
    $attive | ForEach-Object { Write-Host ("  ATTIVO: {0} {1} {2} {3:N3} USD/h" -f $_.id, $_.gpu_name, $_.actual_status, $_.dph_total) -ForegroundColor Yellow }
    Write-Host "C'e' gia' un pod acceso: usalo oppure spegnilo prima (pod_down.ps1)." -ForegroundColor Yellow
    exit 1
}
$u = Api "users/current/"
Write-Host ("credito disponibile: {0:N2} USD" -f [double]$u.credit)

Write-Host "`n=== 2. offerte ===" -ForegroundColor Cyan
$q = @{ rentable = @{ eq = $true }; num_gpus = @{ eq = 1 }; disk_space = @{ gte = $Disk }; reliability2 = @{ gte = 0.97 }; type = "on-demand" }
if ($Gpu) { $q["gpu_name"] = @{ eq = $Gpu } }
$qJson = $q | ConvertTo-Json -Compress -Depth 6
$offers = (Api ("bundles/?q=" + [uri]::EscapeDataString($qJson))).offers |
    Where-Object { $_.geolocation -match 'Germany|France|Poland|Netherlands|Italy|Austria|Czech|Belgium|Ireland|Latvia|Lithuania|Bulgaria|Romania|Spain|Sweden|Denmark|Finland|Switzerland|Portugal' } |
    Sort-Object dph_total | Select-Object -First $MaxCandidates
if (-not $offers) { throw "nessuna offerta disponibile per '$Gpu'" }

# Pre-flight sui server da cui si scarica davvero in questa procedura:
# GitHub (Godot + template), download.blender.org (Blender), dl.google.com (Android SDK), HuggingFace.
$probe = @'
set -u
nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
python3 -V 2>&1 | head -1
df -h / | tail -1
timeout 20 curl -sL -o /dev/null -w 'GITHUB %{speed_download}\n' -r 0-31457279 https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip
timeout 20 curl -sL -o /dev/null -w 'BLENDER %{speed_download}\n' -r 0-31457279 https://download.blender.org/release/Blender4.5/blender-4.5.9-linux-x64.tar.xz
timeout 20 curl -sL -o /dev/null -w 'GOOGLE %{speed_download}\n' -r 0-31457279 https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
timeout 15 curl -sL -o /dev/null -w 'HF %{speed_download}\n' -r 0-52428799 https://huggingface.co/camenduru/dinov3-vitl16-pretrain-lvd1689m/resolve/main/model.safetensors
'@
$probe = $probe -replace "`r", ""
$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($probe))

$scelto = $null
foreach ($o in $offers) {
    Write-Host ("`n-- provo {0} {1} {2:N3} USD/h (RAM {3} GB, rel {4:N3})" -f $o.geolocation, $o.gpu_name, $o.dph_total, [math]::Round($o.cpu_ram / 1024, 0), $o.reliability2)
    $body = @{ client_id = "me"; image = $image; disk = $Disk; runtype = "ssh"; label = $Label; onstart = "echo ready" } | ConvertTo-Json -Compress
    try { $r = Invoke-WebRequest -Uri ("https://console.vast.ai/api/v0/asks/" + $o.id + "/") -Method Put -Headers $H -Body $body -ContentType "application/json" -TimeoutSec 90 -UseBasicParsing } catch { Write-Host "   creazione fallita"; continue }
    $cid = ($r.Content | ConvertFrom-Json).new_contract
    $inst = $null
    # Vast puo' restare in 'loading' (pull immagine) anche 6-8 minuti: prima di dire 'non parte' si aspetta 9 min
    for ($i = 0; $i -lt 90; $i++) {
        Start-Sleep -Seconds 6
        $inst = Instances | Where-Object { $_.id -eq $cid }
        if ($inst -and $inst.actual_status -eq "running") { break }
        if ($inst -and $inst.actual_status -in @("exited", "error")) { break }
    }
    if (-not $inst -or $inst.actual_status -ne "running") { Write-Host "   non parte, distruggo"; Destroy $cid; continue }
    Start-Sleep -Seconds 8
    $out = & ssh -i "$dir\vast_ed25519" -p $inst.ssh_port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes -o ConnectTimeout=30 ("root@" + $inst.ssh_host) "echo $b64 | base64 -d > /root/bw.sh; bash /root/bw.sh" 2>$null
    $out | ForEach-Object { Write-Host ("   " + $_) }
    $gh = 0; $hf = 0
    foreach ($line in $out) {
        if ("$line" -match 'GITHUB\s+([\d.]+)') { [void][double]::TryParse($Matches[1], [ref]$gh) }
        if ("$line" -match 'HF\s+([\d.]+)') { [void][double]::TryParse($Matches[1], [ref]$hf) }
    }
    $ghMB = [math]::Round($gh / 1048576, 1); $hfMB = [math]::Round($hf / 1048576, 1)
    Write-Host ("   banda: GitHub $ghMB MB/s | HF $hfMB MB/s")
    if ($ghMB -ge $MinGithubMB -and $hfMB -ge $MinHfMB) {
        Write-Host "   PRESTAZIONI OK" -ForegroundColor Green
        $scelto = [ordered]@{ id = $cid; host = $inst.ssh_host; port = $inst.ssh_port; gpu = $inst.gpu_name; price = $o.dph_total; label = $Label; started = (Get-Date).ToString("s") }
        break
    } else {
        Write-Host "   banda insufficiente, distruggo" -ForegroundColor Yellow
        Destroy $cid
    }
}
if (-not $scelto) { throw "nessun host ha passato il pre-flight" }

$scelto | ConvertTo-Json | Set-Content "$dir\pod.json" -Encoding UTF8
Write-Host ("`npod: {0} | {1}:{2} | {3:N3} USD/h" -f $scelto.id, $scelto.host, $scelto.port, $scelto.price) -ForegroundColor Cyan

if ($SkipInstall) { Write-Host "-SkipInstall: mi fermo qui."; exit 0 }

Write-Host "`n=== 4. installazione (Godot + template + Android SDK + Blender) ===" -ForegroundColor Cyan
& scp -i "$dir\vast_ed25519" -P $scelto.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null "$dir\pod_setup.sh" ("root@" + $scelto.host + ":/root/pod_setup.sh")
$run = @'
set -u
chmod +x /root/pod_setup.sh
: > /var/log/pod_setup.log
nohup bash /root/pod_setup.sh >/dev/null 2>&1 &
for i in $(seq 1 120); do
  if grep -q "=== PRONTO" /var/log/pod_setup.log 2>/dev/null; then echo "SETUP-OK"; break; fi
  sleep 10
done
tail -14 /var/log/pod_setup.log
'@
$b64run = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($run -replace "`r", "")))
& ssh -i "$dir\vast_ed25519" -p $scelto.port -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes -o ServerAliveInterval=30 -o ConnectTimeout=40 ("root@" + $scelto.host) "echo $b64run | base64 -d > /root/setup_run.sh; bash /root/setup_run.sh"
Write-Host "`nPod pronto. Prossimi comandi: pod_apk.ps1 / pod_render.ps1 / pod_down.ps1" -ForegroundColor Green
