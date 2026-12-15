# Scheda asset — Sofia_v01

```
nome:            Sofia_v01
categoria:       personaggio giocabile
autore:          generato con Hyper3D Rodin Gen-2 (Replicate) + rig e animazioni
                 con script HistoriaKids (tools/rig_umanoide.py, anima_umanoide.py)
data:            15/12/2026
file:            Sofia_v01.glb (10,2 MB)
riferimento:     "Sofia in tenuta da esploratrice Adesso.png" (Desktop\HistoriaKids-3D)
```

## Generazione (Replicate)

| Voce | Valore |
|---|---|
| Modello | `hyper3d/rodin`, `tapose=true`, `mesh_mode=Quad`, `material=PBR`, `quality=medium` |
| Tempo previsione | 106,6 s |
| Triangoli grezzi | 37.399 |
| Texture | 3 PNG 2K (albedo, metallic-roughness, normal) |
| Dimensioni grezze | 1,521 × 1,842 × 0,653 m (normalizzate a 1,30 m) |

## Dopo rig + animazioni (Blender 4.5.9, pod)

| Voce | Valore |
|---|---|
| Triangoli | ≤ 25.000 (decimazione: 37.399 → 25.499) |
| Altezza | **1,30 m**, base a `z = 0`, fronte `-Z` glTF (= avanti in Godot) |
| Scheletro | 20 ossa (Hips, Spine, Chest, Neck, Head, Shoulder/UpperArm/LowerArm/Hand L/R, UpperLeg/LowerLeg/Foot L/R, neutral_bone) |
| Pesi | automatici (Blender ARMATURE_AUTO) |
| Animazioni | `idle` 2,00 s · `walk` 1,00 s · `run` 0,60 s · `jump` 0,80 s · `talk` 1,50 s — 30 fps, in place, cicliche tranne `jump` |
| Materiali | 1, PBR (albedo + metallic-roughness + normal) |

## QA

Render di 8 pose campione controllati (walk/run/jump/talk/idle) in `docs/asset-sofia/`.
Posa walk: braccia lungo i fianchi, gambe in passo, nessuna rottura dei pesi.
Nota: lo zaino è fuso col corpo (un solo pezzo) come per Luca.

## Integrazione Godot

`resources/characters/sofia_visual.tres` (`CharacterVisualData`) →
`PlayerController.CHARACTER_VISUALS` → scelta dal menù con `GameState.set_character("sofia")`.
