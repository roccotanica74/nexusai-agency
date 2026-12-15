# Scheda asset — Nuraghe_v01 (nuraghe monotorre)

```
nome:            Nuraghe_v01
categoria:       monumento (Area 1 - villaggio nuragico)
autore:          generato con Hyper3D Rodin Gen-2 (Replicate) + preparazione Blender
                 (tools/monumento_glb.py)
data:            15/12/2026
file:            Nuraghe_v01.glb (15,7 MB)
riferimento:     "Nuraghe in pietra con balaustra lignea.png" (Desktop\HistoriaKids-3D)
```

## Generazione (Replicate)

| Voce | Valore |
|---|---|
| Modello | `hyper3d/rodin`, `tapose=false`, `mesh_mode=Quad`, `material=PBR`, `quality=medium` |
| Tempo previsione | 116,0 s |
| Triangoli grezzi | 39.481 |
| Texture | 3 PNG 2K embedded (albedo, metallic-roughness, normal) |
| Dimensioni grezze | 1,451 × 1,865 × 1,489 (normalizzate in Blender) |

## Preparazione Blender (`monumento_glb.py`)

| Voce | Valore | Requisito (`ASSET_SPEC`) | Esito |
|---|---|---|---|
| Triangoli | **39.481** | ≤ 60.000 | ✅ (nessuna decimazione) |
| Altezza | **11,0 m** (scala 5,899×) | monumento | ✅ |
| Ingombro base | 8,56 × 8,78 m (raggio 4,39 m con rocce) | — | ✅ |
| Base | a `z = 0`, centro xy in `(0,0)` | base a terra, origine al centro | ✅ |
| Fronte | ingresso verso `+Z` glTF/Godot | verso il giocatore | ✅ |
| Materiali | 1 PBR, 3 texture 2K | max 3 materiali | ✅ |
| Collisione in gioco | cilindro r = 3,4 m, h = 11 m | forma semplificata | ✅ (in `village_demo.gd`) |

## Integrazione in Godot

`worlds/village/village_demo.gd` → `_build_nuraghe()`:
- `preload("res://assets/models/Nuraghe_v01.glb")` istanziato in `StaticBody3D "Nuraghe"`
  a `Vector3(0, 0, -18)` (stessa posizione del segnaposto procedurale)
- collisione: `CylinderShape3D` raggio 3,4 m, centro a y = 5,5
- rimosso il vecchio segnaposto (cono + porta nera) e il vecchio
  `nuraghe_monotorre.glb` (Meshy, 150k triangoli, mai usato) — recuperabile da git

## Note storiche (per lo Studio)

- Il modello è una ricostruzione stilizzata da reference fornita dal progetto:
  torre troncoconica a blocchi, ingresso architravato, finestra, balaustra lignea in cima.
  La balaustra in legno sulla sommità è un elemento di ricostruzione/ipotesi, non
  documentato archeologicamente in questa forma: da segnalare nella scheda educativa
  come "ipotesi ricostruttiva".
- Nessun riferimento a interni percorribili: la porta è chiusa/scura nel modello.

## Render di controllo

`fronte.png`, `lato.png`, `retro.png`, `quarti.png` in questa cartella.
