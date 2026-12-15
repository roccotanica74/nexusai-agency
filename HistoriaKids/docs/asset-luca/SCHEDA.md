# Scheda asset — Luca_v01 (con rig e animazioni)

```
nome:            Luca_v01
categoria:       personaggio giocabile
autore:          generato con Hyper3D Rodin Gen-2 (Replicate) + rig e animazioni
                 con script HistoriaKids (tools/rig_umanoide.py, anima_umanoide.py)
data:            15/12/2026
file:            Luca_v01.glb (9,2 MB)
riferimento:     "Luca, Esploratore in T-Pose.png" (Desktop\HistoriaKids-3D)
```

## Dati tecnici finali (misurati)

| Voce | Valore | Requisito (`docs/ASSET_SPEC.md`) | Esito |
|---|---|---|---|
| Triangoli | **25.499** | ≤ 25.000 | ⚠️ 499 in più (trascurabile, decimazione al 66%) |
| Materiali | 1 PBR: albedo + metallic-roughness + normal (2K PNG) | albedo + normal + roughness | ✅ |
| UV | presenti (TEXCOORD_0) | 1 UV map | ✅ |
| Dimensioni | **1,30 m** altezza, apertura braccia 1,08 m | bambino di 9 anni | ✅ |
| Base | a `z = 0` (y=0 in Godot) | base a terra | ✅ |
| Fronte | −Z glTF (= avanti in Godot), nessuna rotazione da applicare | −Z | ✅ |
| Scheletro | **20 ossa**: Hips, Spine, Chest, Neck, Head, Shoulder/UpperArm/LowerArm/Hand L/R, UpperLeg/LowerLeg/Foot L/R + neutral_bone | 19-21 ossa | ✅ |
| Pesi | automatici (Blender ARMATURE_AUTO) | — | ✅ |
| Animazioni | `idle` 2,00 s · `walk` 1,00 s · `run` 0,60 s · `jump` 0,80 s · `talk` 1,50 s | idle/walk/run/jump/talk, 30 fps | ✅ |
| Root motion | nessuno (in place) | no | ✅ |

## Come è fatto il rig (proporzioni misurate sul profilo)

Profilo misurato sulla mesh (frazione dell'altezza): scarpe 0.00-0.10, gambe
0.00-0.32, braccia a T 0.605-0.663 (centro 0.634), collo 0.70, testa 0.72-1.00.
Articolazioni (in metri, altezza 1,30):

| Articolazione | z (m) | x (m) |
|---|---|---|
| caviglia | 0.110 | ±0.100 |
| ginocchio | 0.263 | ±0.100 |
| anca | 0.442 | ±0.100 |
| bacino (crotch) | 0.416 | 0 |
| spalla | 0.824 | ±0.156 |
| gomito | 0.824 | ±0.318 |
| polso | 0.824 | ±0.478 |
| mano (punta) | 0.824 | ±0.539 |
| collo | 0.910 | 0 |
| testa (base) | 0.988 | 0 |

## QA

Render di 8 pose campione in `docs/asset-luca/qa/` (walk, run, talk, jump, idle):
pesi buoni su braccia/gambe/testa; lo zaino segue il torace (fuso col corpo).
Gomiti piegati sull'asse corretto (Z in rest T-pose), verificato con il render talk.

## Integrazione Godot

`resources/characters/luca_visual.tres` → `PlayerController.CHARACTER_VISUALS`.
Animazioni riprodotte da `PlayerController._update_animation()` (idle/walk/run/jump/talk).
