# Scheda asset — Capanna_v01 (capanna di pietra con tetto di paglia)

```
nome:            Capanna_v01
categoria:       capanna (Area 1 - villaggio nuragico)
autore:          generato con Hyper3D Rodin Gen-2 (Replicate) + preparazione Blender
                 (tools/monumento_glb.py)
data:            15/12/2026
file:            Capanna_v01.glb (12,2 MB)
riferimento:     "Capanna di pietra con tetto di paglia.png" (Desktop\HistoriaKids-3D)
```

## Generazione (Replicate)

| Voce | Valore |
|---|---|
| Modello | `hyper3d/rodin`, `tapose=false`, `mesh_mode=Quad`, `material=PBR`, `quality=medium` |
| Tempo previsione | 114,6 s |
| Triangoli grezzi | 32.844 |
| Texture | 3 PNG 2K embedded (albedo, metallic-roughness, normal) |

## Preparazione Blender (`monumento_glb.py`)

| Voce | Valore | Requisito (`ASSET_SPEC`) | Esito |
|---|---|---|---|
| Triangoli | **14.571** (da 32.844) | ≤ 15.000 | ✅ |
| Altezza | **3,8 m** (scala 2,816×) | capanna | ✅ |
| Ingombro | 4,81 × 4,86 m (raggio 2,43 m) | — | ✅ |
| Base | a `z ≈ 0`, centro `(0,0)` | base a terra | ✅ |
| Fronte | porta verso `+Z` glTF/Godot | — | ✅ |
| Materiali | 1 PBR, 3 texture 2K | max 3 | ✅ |
| Collisione in gioco | cilindro r = 2,3 m, h = 3,8 m | forma semplificata | ✅ |

## Integrazione in Godot

`worlds/village/village_demo.gd` → `_build_huts()`: 3 capanne vicino al nuraghe,
ruotate in modo diverso (porta verso il villaggio):

| Capanna | Posizione | Rotazione Y |
|---|---|---|
| Capanna1 | (-7.6, 0, -14.4) | 28° |
| Capanna2 | (6.9, 0, -14.1) | 205° |
| Capanna3 | (1.2, 0, -10.3) | 300° |

Sono state rimosse le 5 capanne segnaposto procedurali.

## Nota per l'enciclopedia

Tetto in paglia su muri di pietra a secco e pali intrecciati in sommità: ricostruzione
stilizzata da reference fornita dal progetto. Le coperture delle capanne nuragiche sono
oggetto di dibattito (paglia/legno/frascame): segnalare come ipotesi ricostruttiva.

## Render di controllo

`fronte.png`, `lato.png`, `retro.png`, `quarti.png` in questa cartella.
