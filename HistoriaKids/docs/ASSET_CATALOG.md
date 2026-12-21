# ASSET_CATALOG — Inventario reale degli asset

Verifica al 22/12/2026: **64 modelli GLB** (36 storico + 9 strumenti + 4
animali + 10 personaggi + 5 props), 17 texture ambiente + 13 icone UI PNG,
**94 file audio OGG** (~1,86 MB) in `assets/audio/`, 75 script GDScript di gioco
(esclusi `addons/gut`), 12 scene di gioco (escluse quelle di test/Gut),
19 risorse `.tres` (incluse 7 missioni) + `default_bus_layout.tres`.

## 1. Modelli 3D presenti (`HistoriaKids/godot/assets/models/`)

### Personaggi giocabili e storici
| File | Uso |
|---|---|
| `Luca_v01.glb` | Protagonista maschile, riggato con animazioni idle/walk/run/jump/talk/pickup |
| `Sofia_v01.glb` | Protagonista femminile, stesse animazioni |
| `Guerriero_v01.glb` | Personaggio storico (presente, non ancora usato in scena) |
| `Sacerdote_v01.glb` | NPC sacerdote educativo |
| `Fabbro_v01.glb` | Fabbro animato (work/idle) nella capanna visitabile |

### Nuraghi e monumenti
| File | Note |
|---|---|
| `Nuraghe_v01.glb` | Nuraghe monotorre (villaggio e landmark Playground) |
| `Nuraghe2_v01.glb` | Secondo monotorre |
| `Nuraghe12_v01.glb` | Nuraghe area remota sud-est |
| `SantuAntine_v01.glb` | Complesso nuragico (luogo distinto) |
| `Losa_v01.glb` | Complesso nuragico (luogo distinto) |
| `PozzoSantaCristina_v01.glb` | Pozzo sacro con interno visitabile procedurale |
| `PozzoTempiesu_v01.glb` | Fonte sacra |
| `TombaGiganti_v01.glb`, `TombaGiganti2_v01.glb` | Tombe dei giganti |

### Capanne e abitazioni
| File | Note |
|---|---|
| `Capanna_v01.glb`, `Capanna2_v01.glb`, `CapannaRiunioni_v01.glb` | Capanne nuragiche |
| `capanna_visitabile/{Muro,Tetto,Pavimento,Forno,Scaffale,Arredi}_v01.glb` | Capanna del bronzista esplorabile |

### Domus de Janas
| File | Note |
|---|---|
| `domus/DomusNuragica.glb` | Esterno prima tomba + interno procedurale `domus_interno_1.gd` |
| `domus/DomusDelleFate.glb` | Esterno seconda tomba + interno procedurale `domus_interno.gd` |
| `domus/DomusNecropoli.glb` | Terzo esterno (interno non ancora realizzato) |

### Vegetazione e ambiente (Poly Haven CC0, ottimizzati)
`env/Leccio_v01.glb`, `Pino_v01.glb`, `Quercia_v01.glb`, `Ulivo_v01.glb`,
`Cespuglio_v01.glb`, `Arbusto_v01.glb`, `Felce_v01.glb`, `Fiore_v01.glb`,
`Sasso_v01.glb`, `Boulder_v01.glb`.

### Strumenti (Pacchetto B, fornito dallo Studio, procedurale PBR)
`assets/models/oggetti/` + icone 512×512 RGBA in `assets/icons/strumenti/`:

| Strumento | GLB | Icona | Triangoli | Uso nel gioco |
|---|---|---|---:|---|
| Tavola | `OBJ001_wooden_plank.glb` | `OBJ001_wooden_plank.png` | 4.154 | equipaggiabile; uso dedicato da completare |
| Corda | `OBJ002_rope.glb` | `OBJ002_rope.png` | 35.988 | equipaggiabile; portata presa 5.2 m |
| Cesta | `OBJ003_basket.glb` | `OBJ003_basket.png` | 110.276 (da ottimizzare) | equipaggiabile |
| Vaso | `OBJ004_nuragic_vase.glb` | `OBJ004_nuragic_vase.png` | 4.312 | riempimento al torrente, spegne il fuoco |
| Martello | `OBJ005_hammer.glb` | `OBJ005_hammer.png` | 6.172 | equipaggiabile |
| Ascia | `OBJ006_bronze_axe.glb` | `OBJ006_bronze_axe.png` | 5.884 | equipaggiabile |
| Arco | `OBJ007_bow.glb` | `OBJ007_bow.png` | 7.564 | prova di precisione sul bersaglio |
| Sacca | `OBJ009_pouch.glb` | `OBJ009_pouch.png` | 3.540 | inventario personale |
| Torcia | `OBJ010_torch.glb` | `OBJ010_torch.png` | 11.500 | luce e accensione bracieri |

### Animali (pacchetto procedurale stilizzato fornito dallo Studio)
`assets/models/animali/` + icone in `assets/icons/animali/`:

| Animale | GLB | Icona | Triangoli | Ingombro (m) |
|---|---|---|---:|---|
| Pecora | `ANI001_sheep.glb` | `ANI001_sheep.png` | 13.440 | 1.375 × 1.046 × 0.627 |
| Muflone | `ANI002_mouflon.glb` | `ANI002_mouflon.png` | 15.200 | 1.474 × 1.225 × 0.408 |
| Cinghiale | `ANI003_boar.glb` | `ANI003_boar.png` | 7.152 | 1.742 × 0.956 × 0.483 |
| Cervo | `ANI004_deer.glb` | `ANI004_deer.png` | 7.072 | 1.728 × 2.213 × 0.617 |

Origine a terra (min Y = 0), muso verso +X (in scena ruotati di 90° per
guardare avanti in Godot). Senza rig/skinning/animazioni: `AnimalActor` gestisce
vagabondaggio e sguardo.

### Personaggi (Rodin Gen-2, rodati e ripuliti in Blender pod)
`assets/models/personaggi/` — texture 1024, 28.000-30.000 triangoli, base a
terra, fronte verso -Z Godot:

| Personaggio | GLB | Altezza | Stato |
|---|---|---:|---|
| Capotribù nuragico | `Capotribu_nuragico.glb` | 1,62 m | rig 20 ossa + animazioni idle/walk/run/jump/talk/pickup |
| Pastore antico | `Pastore_antico.glb` | 1,58 m | rig + animazioni |
| Contadino nuragico | `Contadino_nuragico.glb` | 1,55 m | rig + animazioni |
| Artigiana della ceramica | `Artigiana_ceramica.glb` | 1,52 m | rig + animazioni |
| Pellegrino nuragico | `Pellegrino_nuragico.glb` | 1,56 m | rig + animazioni |
| Arciere mediterraneo | `Arciere_mediterraneo.glb` | 1,58 m | statico (posa neutra) |
| Tessitrice sarda | `Tessitrice_sarda.glb` | 1,52 m | statico (posa neutra) |
| Sacerdotessa nuragica | `Sacerdotessa_nuragica.glb` | 1,55 m | statico (posa neutra) |
| Suonatore sardo | `Suonatore_sardo.glb` | 1,52 m | statico (posa neutra) |
| Donna offerente | `Donna_offerente.glb` | ~1,53 m | statico (posa neutra) |

Tutti derivano dalle immagini di riferimento in `Desktop\personaggi` (una
selezione; le altre immagini restano riferimenti non convertiti).

### Props e oggetti di scena procedurali (Blender, `tools/crea_oggetti_extra.py`)
`assets/models/props/`:

| File | Descrizione | Triangoli | Ingombro (m) |
|---|---|---:|---|
| `Bersaglio_v01.glb` | Bersaglio di paglia su treppiede per l'Arco | 1.708 | 0,92 × 1,78 × 0,78 |
| `Ciotola_offerta_v01.glb` | Ciotola bronzea di offerta | 752 | 0,31 × 0,14 × 0,31 |
| `Fascio_grano_v01.glb` | Fascio di spighe legato | 1.460 | 0,25 × 0,63 × 0,17 |
| `Fuso_lana_v01.glb` | Fuso in legno con gomitolo di lana | 436 | 0,21 × 0,30 × 0,12 |
| `Bronzetto_v01.glb` | Bronzetto nuragico stilizzato | 764 | 0,17 × 0,23 × 0,09 |

Materiali PBR a colore uniforme, nessuna texture. Dichiarati come ricostruzioni
stilizzate, non repliche di reperti documentati.

### Audio (`assets/audio/`)

| Cartella | File | Contenuto |
|---|---:|---|
| `ui/` | 16 | click, open/close, conferme, errore, back, select, pluck, bong, toggle, pagine/libri (Kenney CC0) |
| `sfx/` | 41 | 36 Kenney CC0 (colpi legno/pietra, ascia, tessuti, oggetti, porte, piastre) + 5 sintetizzati (fuoco, acqua, arco) |
| `footsteps/` | 21 | erba (5), pietra/concrete (5), legno (5), terra (6) — Kenney CC0 |
| `music/` | 5 | esplorazione, villaggio, mistero, pericolo, ricompensa (sintetizzati) |
| `ambience/` | 3 | prato, torrente, grotta (sintetizzati) |
| `animals/` | 8 | 2 versi per pecora, muflone, cinghiale, cervo (sintetizzati) |
| `licenses/` | 4 | testi licenza originali Kenney CC0 |

Licenze per singolo file in `HistoriaKids/AUDIO_LICENSES.csv`; sistema in
`docs/AUDIO_SYSTEM.md`.

### Icone UI (`assets/icons/`)
- `strumenti/`: 9 PNG 512×512 RGBA trasparenti (uno per strumento).
- `animali/`: 4 PNG 512×512 RGBA trasparenti (uno per animale).

## 2. Presenti solo come immagini/riferimenti (non GLB nel progetto)

- Capotribù/pastore/animali sono stati generati; restano solo immagini di
  riferimento non convertite: Custode nuragico, Artigiano mediterraneo,
  Artigiana tessile, Donna sarda, Guerrieri mediterranei, Madre e bambino,
  Navigatore nuragico, Pellegrino con bastone, Tessitrice (variante),
  Suonatore (variante).
- Abitazioni prenuragiche.
- Foto originali dei reperti per le schede enciclopediche.
- Nessun asset proprietario di Zelda o Roblox.

## 3. Asset procedurali e provvisori del Playground

Costruiti in codice (nessun file esterno nuovo):

- Terreno, sponde, muri perimetrali, rampa, piattaforma, gradino, muro/cancello
  (BoxMesh/BoxShape + texture esistenti `grass_ground_*`, `roccia_rosata*`).
- Acqua del torrente: `PlaneMesh` + `worlds/village/fiume.gdshader`.
- Tronco: `CylinderMesh` + collisione scatolare per una superficie di ponte
  stabile; dati in `resources/props/tronco.tres`.
- Pietra: `SphereMesh` + collisione box; dati in `resources/props/pietra.tres`.
- Grotta: solidi scatolari con texture roccia; piedistallo braciere; stele con
  fascia ocra.
- Torcia raccoglibile, braciere (`fiamma.png`), piastra, cancello, obiettivo,
  checkpoint: costruiti dai componenti generici.

## 4. Texture (`assets/textures/`)

- `fx/fiamma.png` — fiamma additiva (fucina, braciere, torcia).
- `ground/grass_ground_{diff,nor_gl,rough}_1k.jpg` — terreno.
- `landscape/montagna_*` — montagne.
- `spiaggia/{sabbia,roccia_rosata}*` — spiaggia e rocce.
- `well/{pietra_nuraghe*,pool_bottom}.png` — pozzo.
- `ground/dirt_path.png` — sentiero.

## 5. Risorse di gioco (`resources/`)

- Personaggi: `characters/luca_visual.tres`, `sofia_visual.tres`.
- Reperti: `collectibles/{bronzetto,ceramica,fuso}.tres`.
- Contenuti: `content/{nuraghe,bronzetti,vita,playground_acqua}.tres`.
- NPC: `npcs/sacerdote.tres`.
- Oggetti fisici dichiarativi: `props/{tronco,pietra}.tres`.
- Missioni: `quests/prova_capotribu.tres` (principale) + 6 secondarie
  (`pastore_recinto`, `contadino_raccolto`, `artigiana_forno`,
  `arciere_bersaglio`, `tessitrice_fuso`, `sacerdotessa_offerta`).

## 6. Provenienza e licenze

- Modelli originali HistoriaKids prodotti con Replicate (`hyper3d/rodin`,
  Tencent Hunyuan 3D 3.1) e puliti in Blender; immagini di riferimento dello
  Studio.
- Pacchetti 21/12/2026 forniti dallo Studio: 9 strumenti + icone, 4 animali +
  icone (generati proceduralmente, nessun servizio esterno).
- Personaggi 21/12/2026: 10 modelli generati con Replicate `hyper3d/rodin`
  Gen-2 da immagini di riferimento dello Studio; 5 riggati/animati in Blender
  pod (`rig_umanoide.py`, `anima_umanoide.py`), 5 statici normalizzati con
  `prep_personaggio_glb.py`; texture ridotte a 1024.
- Props extra: generati in Blender con `tools/crea_oggetti_extra.py` (nessun
  servizio esterno).
- Vegetazione/rocce Poly Haven CC0, ottimizzate.
- Plugin di test Gut 9.6.1 (escluso dall'export APK).
- Dettagli in `HistoriaKids/THIRD_PARTY_LICENSES.md`.

**Regola**: non sostituire i modelli approvati; i nuovi asset mancanti vanno
creati/validati con render e `glb_info.ps1` prima dell'integrazione.
