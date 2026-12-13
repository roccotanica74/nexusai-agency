# replicate_3d.ps1 - genera un modello 3D da un'immagine tramite un modello
# ospitato su Replicate. Nessuna dipendenza: solo PowerShell.
#
# Esempi:
#   .\replicate_3d.ps1 -Image "C:\...\Luca.png" -Model hyper3d/rodin -Options @{ tapose=$true; mesh_mode="Quad" }
#   .\replicate_3d.ps1 -Image "C:\...\Luca.png" -Model tencent/hunyuan-3d-3.1 -Options @{ face_count=40000; enable_pbr=$true }
#
# Token: C:\llm\replicate_token.txt (oppure variabile d'ambiente REPLICATE_API_TOKEN).

param(
    [Parameter(Mandatory = $true)][string]$Image,
    [string]$Model = "hyper3d/rodin",
    [string]$Out = "C:\llm\out\replicate",
    [hashtable]$Options = @{},
    [string]$OptionsJson = "",
    [string]$OptionsFile = "",
    [int]$TimeoutMin = 30
)

$ErrorActionPreference = "Stop"
if ($OptionsFile) {
    if (-not (Test-Path $OptionsFile)) { throw "file opzioni non trovato: $OptionsFile" }
    $OptionsJson = [IO.File]::ReadAllText($OptionsFile, [Text.Encoding]::UTF8)
}
if ($OptionsJson) {
    $j = $OptionsJson | ConvertFrom-Json
    foreach ($p in $j.PSObject.Properties) { $Options[$p.Name] = $p.Value }
}
$api = "https://api.replicate.com/v1"

function Get-Token {
    if ($env:REPLICATE_API_TOKEN) { return $env:REPLICATE_API_TOKEN.Trim() }
    $f = "C:\llm\replicate_token.txt"
    if (Test-Path $f) { return ([IO.File]::ReadAllText($f, [Text.Encoding]::UTF8)).Trim() }
    throw "token assente: mettilo in $f"
}

$headers = @{ Authorization = "Bearer $(Get-Token)" }

if (-not (Test-Path $Image)) { throw "immagine non trovata: $Image" }
New-Item -ItemType Directory -Force -Path $Out | Out-Null

# --- dati del modello e nome dell'input immagine
$info = Invoke-RestMethod -Uri "$api/models/$Model" -Headers $headers -TimeoutSec 60
$props = $info.latest_version.openapi_schema.components.schemas.Input.properties
$imgKey = if ($props.PSObject.Properties.Name -contains "image") { "image" } elseif ($props.PSObject.Properties.Name -contains "images") { "images" } else { throw "il modello $Model non accetta immagini" }
Write-Output ("modello: " + $Model + " | input immagine: " + $imgKey)

# --- input: immagine come data URI
$ext = [IO.Path]::GetExtension($Image).ToLower()
$mime = switch ($ext) { ".png" { "image/png" } ".jpg" { "image/jpeg" } ".jpeg" { "image/jpeg" } ".webp" { "image/webp" } default { "image/png" } }
$b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Resolve-Path $Image).Path))
$uri = "data:$mime;base64,$b64"

$input = @{}
foreach ($k in $Options.Keys) { $input[$k] = $Options[$k] }
if ($imgKey -eq "images") { $input["images"] = @($uri) } else { $input["image"] = $uri }

$body = @{ input = $input; version = $info.latest_version.id } | ConvertTo-Json -Depth 8 -Compress
Write-Output "invio la richiesta..."
$pred = Invoke-RestMethod -Uri "$api/predictions" -Method Post -Headers $headers -ContentType "application/json" -Body $body -TimeoutSec 120
Write-Output ("prediction: " + $pred.id + " | stato: " + $pred.status)

# --- attesa
$t0 = Get-Date
while ($pred.status -notin @("succeeded", "failed", "canceled")) {
    Start-Sleep -Seconds 5
    $pred = Invoke-RestMethod -Uri "$api/predictions/$($pred.id)" -Headers $headers -TimeoutSec 60
    $sec = [int]((Get-Date) - $t0).TotalSeconds
    Write-Output ("  " + $pred.status.PadRight(10) + " " + $sec + " s")
    if ($sec -gt ($TimeoutMin * 60)) { throw "timeout dopo $TimeoutMin minuti" }
}

$sec = [int]((Get-Date) - $t0).TotalSeconds
Write-Output ("tempo totale: " + $sec + " s")
if ($pred.metrics) { Write-Output ("metriche: " + ($pred.metrics | ConvertTo-Json -Compress)) }

if ($pred.status -ne "succeeded") {
    Write-Output ("ERRORE: " + $pred.error)
    exit 2
}

# --- scarico gli output
$files = New-Object System.Collections.ArrayList
function Walk-Output($node, $name) {
    if ($node -is [string] -and $node.StartsWith("http")) { [void]$files.Add(@{ name = $name; url = $node }) }
    elseif ($node -is [System.Collections.IEnumerable] -and $node -isnot [string]) {
        $i = 0
        foreach ($v in $node) { Walk-Output $v ("$name" + "_$i"); $i++ }
    }
    elseif ($node -is [pscustomobject]) {
        foreach ($p in $node.PSObject.Properties) { Walk-Output $p.Value $p.Name }
    }
}
Walk-Output $pred.output "output"

$safe = $Model.Replace("/", "_")
foreach ($f in $files) {
    $u = $f.url.Split("?")[0]
    $e = [IO.Path]::GetExtension($u)
    if (-not $e) { $e = ".bin" }
    $dest = Join-Path $Out ("$safe" + "_" + $f.name + $e)
    Invoke-WebRequest -Uri $f.url -OutFile $dest -TimeoutSec 600 -UseBasicParsing
    Write-Output ("scaricato: " + $dest + " (" + [math]::Round((Get-Item $dest).Length / 1MB, 2) + " MB)")
}
Write-Output "FATTO"
