# pod_down.ps1 - spegne il pod, ma SOLO se l'utente ha dato il permesso.
#
# REGOLA (AGENTS.md §2): l'agente non distrugge mai un pod di iniziativa.
# Senza -Confermo questo script NON distrugge niente: mostra lo stato e si ferma.
#
# Uso:
#   powershell ... -File C:\llm\pod_down.ps1                  -> solo stato (sicuro)
#   powershell ... -File C:\llm\pod_down.ps1 -Confermo        -> distrugge (dopo permesso esplicito)

param([switch]$Confermo)

$ErrorActionPreference = "Continue"
$dir = "C:\llm"
$apiKey = (Get-Content "$dir\vast.key" -Raw).Trim()
$H = @{ Authorization = "Bearer $apiKey" }

$insts = (Invoke-RestMethod -Uri "https://console.vast.ai/api/v1/instances/" -Headers $H -TimeoutSec 30).instances

if (-not $Confermo) {
    Write-Host "`n=== SOLO STATO (nessuna distruzione) ===" -ForegroundColor Yellow
    if (-not $insts) {
        Write-Host "nessun pod acceso" -ForegroundColor Green
    } else {
        foreach ($i in $insts) {
            $costo = $i.duration / 3600 * $i.dph_total
            Write-Host ("pod {0} | {1} | {2} | {3:N3} USD/h | costo finora {4:N3} USD | SSH {5}:{6}" -f $i.id, $i.gpu_name, $i.actual_status, $i.dph_total, $costo, $i.ssh_host, $i.ssh_port)
        }
        Write-Host "`nPer spegnere serve il permesso dell'utente, poi:" -ForegroundColor Yellow
        Write-Host "  powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_down.ps1 -Confermo"
    }
    exit 0
}

Write-Host "`n=== spegnimento confermato ===" -ForegroundColor Cyan
Get-Process ssh -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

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
Write-Host ("istanze residue: {0} | credito: {1:N2} USD" -f $rest, [double]$u.credit) -ForegroundColor Cyan
if (Test-Path "$dir\pod.json") { Remove-Item "$dir\pod.json" -Force }
if ($rest -eq 0) { Write-Host "billing azzerato" -ForegroundColor Green }
