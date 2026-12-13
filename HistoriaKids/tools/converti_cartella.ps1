# converti_cartella.ps1 - converte in 3D tutte le immagini di una cartella.
#
# Uso:
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\converti_cartella.ps1
#   ... -Model "hyper3d/rodin" -Quality "medium"
#
# Cartelle (create automaticamente):
#   Desktop\HistoriaKids-3D\1-IMMAGINI      -> metti qui le immagini
#   Desktop\HistoriaKids-3D\2-MODELLI       -> qui arrivano i .glb
#   Desktop\HistoriaKids-3D\3-COMPLETATI    -> immagini gia' elaborate
#
# Accanto a ogni immagine puoi mettere un .txt con lo stesso nome e la
# descrizione dell'oggetto: viene usata come prompt.

param(
    [string]$Base = (Join-Path $env:USERPROFILE "Desktop\HistoriaKids-3D"),
    [string]$Model = "hyper3d/rodin",
    [string]$Quality = "medium",
    [switch]$TieniImmagine
)

$ErrorActionPreference = "Stop"
$script = "C:\llm\replicate_3d.ps1"

$dirIn = Join-Path $Base "1-IMMAGINI"
$dirOut = Join-Path $Base "2-MODELLI"
$dirDone = Join-Path $Base "3-COMPLETATI"
$dirTmp = Join-Path $Base ".lavoro"
foreach ($d in @($dirIn, $dirOut, $dirDone, $dirTmp)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }

$estensioni = @(".png", ".jpg", ".jpeg", ".webp")
$immagini = Get-ChildItem $dirIn -File | Where-Object { $estensioni -contains $_.Extension.ToLower() }

if (-not $immagini) {
    Write-Output "Nessuna immagine in $dirIn"
    exit 0
}

Write-Output ("Immagini da convertire: " + $immagini.Count)
$fatti = 0
$errori = 0

foreach ($img in $immagini) {
    $nome = [IO.Path]::GetFileNameWithoutExtension($img.Name)
    Write-Output ""
    Write-Output ("=== " + $img.Name + " ===")

    # prompt: dal .txt con lo stesso nome, altrimenti generico
    $txt = Join-Path $dirIn ($nome + ".txt")
    $prompt = "single stylized game object, clean topology, centered, plain background, no base"
    if (Test-Path $txt) {
        $p = ([IO.File]::ReadAllText($txt, [Text.Encoding]::UTF8)).Trim()
        if ($p) { $prompt = $p }
        Write-Output "prompt dal file .txt"
    }
    Write-Output ("prompt: " + $prompt.Substring(0, [Math]::Min(110, $prompt.Length)))

    # tapose solo per i personaggi
    $umano = $prompt -match "(?i)personagg|character|bambin|ragazz|uomo|donna|bimbo|bimba|esplorator|boy|girl|man|woman"
    $opt = @{
        prompt               = $prompt
        tapose               = $umano
        mesh_mode            = "Quad"
        material             = "PBR"
        quality              = $Quality
        geometry_file_format = "glb"
        preview_render       = $true
        tier                 = "Gen-2"
    }
    $optFile = Join-Path $dirTmp ($nome + "_opts.json")
    $opt | ConvertTo-Json -Depth 4 | Set-Content -Path $optFile -Encoding UTF8

    $outTmp = Join-Path $dirTmp $nome
    New-Item -ItemType Directory -Force -Path $outTmp | Out-Null

    try {
        powershell -NoProfile -ExecutionPolicy Bypass -File $script -Image $img.FullName -Model $Model -Out $outTmp -OptionsFile $optFile
    } catch {
        Write-Output ("ERRORE su " + $img.Name + ": " + $_.Exception.Message)
        $errori++
        continue
    }

    # sposto modello e anteprime con il nome dell'immagine
    $glb = Get-ChildItem $outTmp -Filter *.glb -File | Select-Object -First 1
    if ($glb) {
        $destGlb = Join-Path $dirOut ($nome + ".glb")
        if (Test-Path $destGlb) { Remove-Item $destGlb -Force }
        Move-Item $glb.FullName $destGlb
        Write-Output ("MODELLO -> " + $destGlb)
    } else {
        Write-Output "nessun .glb prodotto"
        $errori++
    }
    Get-ChildItem $outTmp -File | Where-Object { $_.Extension -in @(".png", ".jpg", ".webp", ".mp4", ".gif") } | ForEach-Object {
        $d = Join-Path $dirOut ($nome + "_" + $_.Name)
        Move-Item $_.FullName $d -Force
    }
    Remove-Item $outTmp -Recurse -Force -ErrorAction SilentlyContinue

    if (-not $TieniImmagine) {
        Move-Item $img.FullName (Join-Path $dirDone $img.Name) -Force
        if (Test-Path $txt) { Move-Item $txt (Join-Path $dirDone ($nome + ".txt")) -Force }
    }
    $fatti++
}

Write-Output ""
Write-Output ("FINE: " + $fatti + " convertite, " + $errori + " errori")
Write-Output ("Modelli in: " + $dirOut)
