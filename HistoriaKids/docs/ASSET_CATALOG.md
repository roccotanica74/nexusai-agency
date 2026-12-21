# ASSET_CATALOG — Inventario reale degli asset

Verifica al 21/12/2026: **36 modelli GLB**, 17 texture, 55 script GDScript di
gioco (esclusi `addons/gut`), 12 scene di gioco (escluse quelle di test/Gut),
12 risorse `.tres`.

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

## 2. Presenti solo come immagini/riferimenti (non GLB nel progetto)

- Capotribù, offerenti, arcieri, abitanti/artigiani generici (esiste solo il
  Fabbro), abitazioni prenuragiche.
- Foto originali dei reperti per le schede enciclopediche.
- Eventuali modelli di animali (cinghiali, cervi, uccelli sono resi con shader
  o particelle, non GLB dedicati).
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

## 6. Provenienza e licenze

- Modelli originali HistoriaKids prodotti con Replicate (`hyper3d/rodin`,
  Tencent Hunyuan 3D 3.1) e puliti in Blender; immagini di riferimento dello
  Studio.
- Vegetazione/rocce Poly Haven CC0, ottimizzate.
- Plugin di test Gut 9.6.1 (escluso dall'export APK).
- Dettagli in `HistoriaKids/THIRD_PARTY_LICENSES.md`.

**Regola**: non sostituire i modelli approvati; i nuovi asset mancanti vanno
creati/validati con render e `glb_info.ps1` prima dell'integrazione.
