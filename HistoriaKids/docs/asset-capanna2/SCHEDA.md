# Scheda asset — Capanna2_v01 / CapannaRiunioni_v01 / ambiente

## Capanna2_v01 (capanna con pali sul tetto)

```
nome:            Capanna2_v01
categoria:       capanna (Area 1)
autore:          Hyper3D Rodin Gen-2 (Replicate) + Blender (monumento_glb.py)
riferimento:     "Capanna 2.png"
```

| Voce | Valore | Budget | Esito |
|---|---|---|---|
| Triangoli | **14.571** (da 34.970) | ≤ 15.000 | ✅ |
| Altezza | **3,5 m** (scala 2,902×) | — | ✅ |
| Ingombro | 5,03 × 4,83 m (r 2,51) | — | ✅ |
| Materiali | 1 PBR (3 texture 2K) | ≤ 3 | ✅ |
| Collisione | cilindro r 2,45 × h 3,5 | — | ✅ |

Posizionamento: **5 capanne** in anello di 10,8 m attorno al Nuraghe 1
(angoli 120°, 190°, 235°, 280°, 325°, ruotate diversamente) e **5 capanne**
in anello di 10 m attorno al Nuraghe 2 (angoli 30°, 90°, 150°, 210°, 330°,
ingressi verso il centro). 10 istanze dello stesso GLB (risorsa condivisa).

**Correzione 15/12 — seconda apertura sul retro**: il modello Rodin di Capanna 2
aveva due varchi (uno frontale e uno sul retro a 90°). Rimossa con
`tools/chiudi_varco.py`: duplica un settore di parete adiacente (22° di arco,
stesso cilindro) e lo ruota attorno all'asse Z fino a coprire il varco
(879 facce copiate, tessitura e UV identici alla parete). Verificato sui render:
retro chiuso, nessuna apertura oltre all'ingresso principale
(`capanna2_retro_chiuso.png`). Materiale doubleSided: sì (interno visibile
attraverso l'ingresso).

**Correzione 27/12 — spacco residuo sul retro**: il controllo con raycast
radiale a più quote ha rilevato un piccolo spacco verticale tra i conci sul
retro (circa 80–82°). Chiuso con `tools/ripara_capanna2.py`, che duplica un
settore di parete sano (88–128°), lo ruota di -18° e lo porta leggermente
all'interno (raggio 0,97). Verifica dopo la correzione: unico varco a
256–278° (ingresso principale), nessuna apertura nel resto del perimetro.
SHA-256 `Capanna2_v01.glb`: `5f22b8a896b349e368472e67e327593c5b386cb1b90d93ece7804e5a1a28f815`.

## CapannaRiunioni_v01 (capanna delle riunioni — una sola)

```
nome:            CapannaRiunioni_v01
categoria:       capanna delle riunioni (Area 1)
riferimento:     "Capanna riunioni.png"
```

| Voce | Valore | Budget | Esito |
|---|---|---|---|
| Triangoli | **14.572** (da 34.727) | ≤ 15.000 | ✅ |
| Altezza | **3,6 m** (scala 3,735×) | — | ✅ |
| Ingombro | 6,41 × 6,35 m (r 3,21) — la più grande del villaggio | — | ✅ |
| Materiali | 1 PBR | ≤ 3 | ✅ |
| Collisione | cilindro r 3,1 × h 3,6 | — | ✅ |

Posizione: `Vector3(-10, 0, 0.5)`, rotazione Y 90° (ingresso verso la piazza).

## Ambiente (Poly Haven CC0, vedi THIRD_PARTY_LICENSES.md)

| File | Sorgente | Tris | Uso |
|---|---|---|---|
| `env/Boulder_v01.glb` | `namaqualand_boulder_04` | 6.030 (da 59.066) | 14 massi/rocce 0,3–1,3 m |
| `env/Felce_v01.glb` | `fern_02` | 6.232 | 10 felci |
| `env/Fiore_v01.glb` | `flower_empodium` | 3.053 | 10 fiori |
| `env/Alberello_v01.glb` | `quiver_tree_02` | 12.059 (da 82.074) | 6 alberelli 1,6–2,5 m |
| `textures/ground/grass_ground_*.jpg` | `grass_ground` 1K | — | prato (albedo + normal + rough, 36×36 tile) |
| erba a ciuffi | procedurale (codice) | 12 tri × 280 istanze (MultiMesh) | prato |

Posizionamento sparso deterministico (`seed 42`) con esclusione automatica delle zone
occupate (edifici, spawn, NPC, reperto).

**Nota botanica**: `quiver_tree_02` è un *Aloidendron* (Namibia), usato come alberello
generico. Se serve accuratezza botanica va sostituito (olivo, mirto, lentisco).
