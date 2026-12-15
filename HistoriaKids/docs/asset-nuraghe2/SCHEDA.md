# Scheda asset — Nuraghe2_v01 (nuraghe monotorre senza balaustra)

```
nome:            Nuraghe2_v01
categoria:       monumento (Area 1 - villaggio nuragico, lato opposto)
autore:          Hyper3D Rodin Gen-2 (Replicate) + preparazione Blender (monumento_glb.py)
data:            15/12/2026
riferimento:     "Nuraghe 2.png" (Desktop\HistoriaKids-3D)
```

## Reference: sfondo rimosso prima della generazione

La reference originale aveva uno sfondo paesaggio (alberi, cielo). La prima generazione
includeva alberi/rocce laterali (bbox 1,88 × 1,06 × 1,76, torre schiacciata).
Sul pod è stato rimosso lo sfondo con **rembg** (sfondo bianco), poi la generazione è
stata ripetuta.

## Dati finali

| Voce | Valore | Requisito | Esito |
|---|---|---|---|
| Triangoli | **34.856** | ≤ 60.000 | ✅ |
| Altezza | **11,0 m** (scala 7,055×) | — | ✅ |
| Ingombro | 11,77 × 12,45 m (con sasso alla base, r 6,23) | — | ✅ |
| Base | a `z = 0`, centro `(0,0)` | base a terra | ✅ |
| Fronte | ingresso con nicchia cieca verso `+Z` | — | ✅ |
| Materiali | 1 PBR, 3 texture 2K | ≤ 3 | ✅ |
| Collisione | cilindro r 5,0 × h 11 | forma semplificata | ✅ |

## In gioco

`StaticBody3D "Nuraghe2"` a `Vector3(0, 0, 34)`, rotazione Y 180°: l'ingresso guarda
verso il villaggio. Distanza dal Nuraghe 1: **52 m** (parti opposte del villaggio).

Nota storica: nicchia cieca sopra l'ingresso e architrave monolitico seguono la
reference del progetto; ricostruzione stilizzata.

Render: `fronte.png`, `quarti.png`.
