# pod_down.ps1 - spegne tutto: distrugge il pod, riporta il costo, azzera il billing.
# Regola del progetto: a fine sessione il pod si distrugge (lo storage si paga anche da spento).
#
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_down.ps1

param([switch]$MantieniArchivio)

$ErrorActionPreference = "Stop"
$dir = "C:\llm"
$apiKey = (Get-Content "$dir\vast.key" -Raw).Trim()
$H = @{ Authorization = "Bearer $apiKey" }

Write-Host "`n=== spegnimento ===" -ForegroundColor Cyan
Get-Process ssh -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

$insts = (Invoke-RestMethod -Uri "https://console.vast.ai/api/v1/instances/" -Headers $H -TimeoutSec 30).instances
if (-not $insts) {
    Write-Host "nessuna istanza attiva" -ForegroundColor Green
} else {
    foreach ($i in $insts) {
        $costo = $i.duration / 3600 * $i.dph_total
        Write-Host ("distruggo {0} ({1}, {2}) - costo sessione {3:N3} USD" -f $i.id, $i.gpu_name, $i.actual_status, $costo) -ForegroundColor Yellow
        try {
            Invoke-WebRequest -Uri ("https://console.vast.ai/api/v0/instances/" + $i.id + "/") -Method Delete -Headers $H -TimeoutSec 40 -UseBasicParsing | Out-Null
        } catch { Write-Host ("  errore: " + $_.Exception.Message) -ForegroundColor Red }
    }
}

Start-Sleep -Seconds 4
$rest = (Invoke-RestMethod -Uri "https://console.vast.ai/api/v1/instances/" -Headers $H -TimeoutSec 30).total_instances
$u = Invoke-RestMethod -Uri "https://console.vast.ai/api/v0/users/current/" -Headers $H -TimeoutSec 30
Write-Host ("istanze residue: {0} | credito: {1:N2} USD | spesa totale: {2:N2} USD" -f $rest, [double]$u.credit, [double]$u.total_spend) -ForegroundColor Cyan
if (Test-Path "$dir\pod.json") { Remove-Item "$dir\pod.json" -Force }
if ($rest -eq 0) { Write-Host "billing azzerato" -ForegroundColor Green }
