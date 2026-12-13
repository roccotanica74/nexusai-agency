# glb_info.ps1 - legge un file .glb e riporta contenuto, conteggi e texture.
# Non richiede Blender: legge direttamente il contenitore glTF binario.
#
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\glb_info.ps1 -Path file.glb

param(
    [Parameter(Mandatory = $true)][string]$Path,
    [bool]$AsJson = $false
)

$ErrorActionPreference = "Stop"
function cnt($v) { if ($null -eq $v) { return 0 } else { return @($v).Count } }
$bytes = [IO.File]::ReadAllBytes((Resolve-Path $Path).Path)

$magic = [Text.Encoding]::ASCII.GetString($bytes, 0, 4)
if ($magic -ne "glTF") { throw "non e' un file GLB (magic=$magic)" }
$version = [BitConverter]::ToUInt32($bytes, 4)
$totalLen = [BitConverter]::ToUInt32($bytes, 8)

# primo chunk = JSON
$chunkLen = [BitConverter]::ToUInt32($bytes, 12)
$chunkType = [Text.Encoding]::ASCII.GetString($bytes, 16, 4)
if ($chunkType -ne "JSON") { throw "primo chunk non JSON ($chunkType)" }
$json = [Text.Encoding]::UTF8.GetString($bytes, 20, $chunkLen).TrimEnd([char]0)
$g = $json | ConvertFrom-Json

$accessors = $g.accessors
$vertTot = 0
$triTot = 0
$primTot = 0
$prims = @()
foreach ($m in $g.meshes) {
    foreach ($p in $m.primitives) {
        $primTot++
        $nv = 0
        if ($p.attributes.POSITION -ne $null) { $nv = $accessors[$p.attributes.POSITION].count }
        $vertTot += $nv
        $idx = 0
        if ($p.indices -ne $null) {
            $idx = $accessors[$p.indices].count
        } else {
            $idx = $nv
        }
        $mode = if ($p.mode -ne $null) { $p.mode } else { 4 }
        $tris = if ($mode -eq 4) { [math]::Floor($idx / 3) } elseif ($mode -eq 5) { [math]::Max(0, $idx - 2) } else { 0 }
        $triTot += $tris
        $prims += [pscustomobject]@{
            mesh     = $m.name
            vertici  = $nv
            indici   = $idx
            triangoli = $tris
            modo     = $mode
            materiale = $p.material
        }
    }
}

# bounding box complessiva dalle min/max degli accessor POSITION
$min = @(1e9, 1e9, 1e9); $max = @(-1e9, -1e9, -1e9)
foreach ($m in $g.meshes) {
    foreach ($p in $m.primitives) {
        if ($p.attributes.POSITION -eq $null) { continue }
        $a = $accessors[$p.attributes.POSITION]
        if ($a.min -and $a.max) {
            for ($i = 0; $i -lt 3; $i++) {
                if ($a.min[$i] -lt $min[$i]) { $min[$i] = $a.min[$i] }
                if ($a.max[$i] -gt $max[$i]) { $max[$i] = $a.max[$i] }
            }
        }
    }
}
$size = @(
    [math]::Round($max[0] - $min[0], 4),
    [math]::Round($max[1] - $min[1], 4),
    [math]::Round($max[2] - $min[2], 4)
)

$textures = @()
foreach ($img in $g.images) {
    $conn = ($img.bufferView -ne $null)
    $len = 0
    if ($conn) { $len = $g.bufferViews[$img.bufferView].byteLength }
    $textures += [pscustomobject]@{
        nome     = $img.name
        mime     = $img.mimeType
        KB       = [math]::Round($len / 1KB, 0)
        embed    = $conn
    }
}

$usiTexture = @()
foreach ($mat in $g.materials) {
    $pbr = $mat.pbrMetallicRoughness
    $voci = @()
    if ($pbr.baseColorTexture) { $voci += "albedo" }
    if ($pbr.metallicRoughnessTexture) { $voci += "metallic-roughness" }
    if ($mat.normalTexture) { $voci += "normal" }
    if ($mat.occlusionTexture) { $voci += "occlusion" }
    if ($mat.emissiveTexture) { $voci += "emissive" }
    $usiTexture += [pscustomobject]@{
        materiale = $mat.name
        mappe     = ($voci -join ", ")
        alphaMode = $mat.alphaMode
        doubleSided = $mat.doubleSided
    }
}

$rapporto = [pscustomobject]@{
    file        = [IO.Path]::GetFileName($Path)
    dimensione_MB = [math]::Round($totalLen / 1MB, 2)
    versione_glTF = $version
    generatore  = $g.asset.generator
    nodi        = (cnt $g.nodes)
    mesh        = (cnt $g.meshes)
    primitive   = $primTot
    vertici     = $vertTot
    triangoli   = $triTot
    materiali   = (cnt $g.materials)
    texture     = $textures.Count
    bbox_min    = $min
    bbox_max    = $max
    dimensioni  = $size
    animazioni  = (cnt $g.animations)
    skin        = (cnt $g.skins)
    primitive_dettaglio = $prims
    mappe = $usiTexture
    immagini = $textures
}

if ($AsJson) {
    $rapporto | ConvertTo-Json -Depth 6
    exit 0
}

Write-Output ("== " + $rapporto.file + " ==")
Write-Output ("dimensione      : " + $rapporto.dimensione_MB + " MB (glTF " + $rapporto.versione_glTF + ")")
Write-Output ("generatore      : " + $rapporto.generatore)
Write-Output ("nodi / mesh     : " + $rapporto.nodi + " / " + $rapporto.mesh + " (primitive: " + $rapporto.primitive + ")")
Write-Output ("vertici         : " + $rapporto.vertici)
Write-Output ("triangoli       : " + $rapporto.triangoli)
Write-Output ("materiali       : " + $rapporto.materiali + " | texture: " + $rapporto.texture)
Write-Output ("dimensioni      : X " + $size[0] + "  Y " + $size[1] + "  Z " + $size[2])
Write-Output ("animazioni/skin : " + $rapporto.animazioni + " / " + $rapporto.skin)
Write-Output ""
Write-Output "primitive:"
$prims | Format-Table -AutoSize | Out-String | Write-Output
Write-Output "materiali:"
$usiTexture | Format-Table -AutoSize | Out-String | Write-Output
if ($textures.Count) {
    Write-Output "texture:"
    $textures | Format-Table -AutoSize | Out-String | Write-Output
}
