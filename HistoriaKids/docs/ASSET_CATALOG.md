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
| Bastone | `OBJ011_bastone.tscn` (procedurale) | `OBJ011_bastone.png` (512x512) | — | bastone da cammino vicino alla prima domus |

### Animali realistici (Rodin Gen-2 da `Desktop\animali2` + Blender pod, 22/12/2026)
`assets/models/animali/` + icone in `assets/icons/animali/` (rese in Blender
con `tools/icona_animale.py` dal modello pulito):

| Animale | GLB | Icona | Triangoli | Ingombro (L × H × W m) | Rig / animazioni |
|---|---|---|---:|---|---|
| Pecora | `ANI001_sheep.glb` | `ANI001_sheep.png` | 30.150 | 1.45 × 1.05 × 0.48 | 18 ossa: idle, graze, walk, trot, run |
| Muflone | `ANI002_mouflon.glb` | `ANI002_mouflon.png` | 30.150 | 1.46 × 1.20 × 0.68 | 18 ossa: idle, graze, walk, trot, run |
| Cinghiale | `ANI003_boar.glb` | `ANI003_boar.png` | 30.150 | 1.77 × 0.95 × 0.40 | 18 ossa: idle, graze, walk, trot, run |
| Cervo | `ANI004_deer.glb` | `ANI004_deer.png` | 30.150 | 2.09 × 2.00 × 0.80 | 18 ossa: idle, graze, walk, trot, run |

Generati con Replicate `hyper3d/rodin` Gen-2 (4 run, qualità medium, mesh Quad,
PBR, da 4 immagini `Pecora/Montone/Cinghiale/Cervo` in `Desktop\animali2`);
texture ridotte a 1024, base a terra, muso verso +Y Blender = -Z Godot
(`tools/prep_quadrupede.py`). Rig creato con `tools/rig_quadrupede.py`
(scheletro Hips/Spine/Neck/Head/Tail + 4 zampe a 3 ossa, pesi analitici) e
animazioni con `tools/anima_quadrupede.py` (30 fps, export NLA tracks):
`idle`, `graze`, `walk` (sequenza laterale a 4 tempi), `trot` (diagonali),
`run` (galoppo). `AnimalActor` usa le animazioni con crossfade e locomozione
cinematica (accelerazione, virata progressiva, fuga, allerta, separazione tra
animali). Sostituiscono i precedenti 4 modelli procedurali stilizzati
(13k-15k triangoli senza rig), rimossi dal progetto.

### Personaggi (Rodin Gen-2, rodati e ripuliti in Blender pod)
`assets/models/personaggi/` — texture 1024, 28.000-30.000 triangoli, base a
terra, fronte verso -Z Godot:

| Personaggio | GLB | Altezza | Stato |
|---|---|---:|---|
| Capotribù nuragico | `Capotribu_nuragico.glb` | 1,62 m | rig 20 ossa + idle/walk/run/jump/talk/pickup/saluta |
| Pastore antico | `Pastore_antico.glb` | 1,58 m | rig + idle/walk/run/jump/talk/pickup/saluta |
| Contadino nuragico | `Contadino_nuragico.glb` | 1,55 m | rig + idle/walk/run/jump/talk/pickup/saluta |
| Artigiana della ceramica | `Artigiana_ceramica.glb` | 1,52 m | rig + idle/walk/run/jump/talk/pickup/saluta |
| Pellegrino nuragico | `Pellegrino_nuragico.glb` | 1,56 m | rig + idle/walk/run/jump/talk/pickup/saluta |
| Arciere mediterraneo | `Arciere_mediterraneo.glb` | 1,58 m | statico (posa neutra) |
| Tessitrice sarda | `Tessitrice_sarda.glb` | 1,52 m | statico (posa neutra) |
| Sacerdotessa nuragica | `Sacerdotessa_nuragica.glb` | 1,55 m | statico (posa neutra) |
| Suonatore sardo | `Suonatore_sardo.glb` | 1,52 m | statico (posa neutra) |
| Donna offerente | `Donna_offerente.glb` | ~1,53 m | statico (posa neutra) |

Tutti derivano dalle immagini di riferimento in `Desktop\personaggi` (una
selezione; le altre immagini restano riferimenti non convertiti). I 5 riggati
hanno ricevuto il 22/12/2026 l'animazione `saluta` (braccio alzato, braccio
aperto, inchino e oscillazione) con `tools/aggiungi_saluto.py`; i 5 statici
usano un saluto procedurale di tutto il corpo in `QuestNPC` (rimbalzo, inchino,
oscillazione) attivato quando il giocatore si avvicina. I volti delle immagini
di riferimento sono già sorridenti e restano tali nelle texture.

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
- Pacchetti 21/12/2026 forniti dallo Studio: 9 strumenti + icone (generati
  proceduralmente, nessun servizio esterno). I 4 animali stilizzati del
  pacchetto sono stati sostituiti il 22/12/2026 da 4 modelli realistici
  generati con Replicate `hyper3d/rodin` Gen-2 dalle immagini
  `Desktop\animali2`, riggati/animati in Blender pod (`prep_quadrupede.py`,
  `rig_quadrupede.py`, `anima_quadrupede.py`) e con nuove icone
  (`icona_animale.py`).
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

### Aggiornamento icona mano e Capotribu seduto (22/12/2026)

- `assets/icons/ui/mano.png`: icona 256x256 del pulsante MANO (creata internamente).
- `Capotribu_nuragico.glb`: aggiunta animazione `seduto` con
  `tools/aggiungi_seduto.py` (ora 8 animazioni: idle, walk, run, jump, talk,
  pickup, saluta, seduto).

### Aggiornamento 22/12/2026 - Asset da Desktop\oggetti2

- `assets/models/oggetti/OBJ001_wooden_plank.glb`: tavola rustica 1,80 x 0,39 x 0,09 m, 14.070 tris, texture 1024; sorgente `source_assets/blend/tavola.blend`.
- `assets/models/oggetti/OBJ002_rope.glb`: corda di fibra arrotolata 0,55 x 0,52 x 0,18 m, 14.070 tris, texture 1024; sorgente `source_assets/blend/corda.blend`.
- `assets/models/oggetti/OBJ010_torch.glb`: torcia primitiva con fiamma 0,20 x 0,95 x 0,16 m, 14.069 tris, texture 1024; sorgente `source_assets/blend/torcia.blend`.
- `assets/models/oggetti/OBJ004_nuragic_vase.glb`: vaso nuragico decorato 0,44 x 0,42 x 0,40 m, 14.069 tris, texture 1024; sorgente `source_assets/blend/vaso.blend`.
- `assets/models/env/PonteAntico_v01.glb`: ponte antico spezzato (due tronconi, piloni in pietra, cordame) 0,48 x 0,39 x 1,00 m normalizzato, 28.139 tris, texture 1024; sorgente `source_assets/blend/ponte.blend`; in gioco scalato a coprire il tratto piano del ponte est.
- Nuove icone 512x512 RGBA in `assets/icons/strumenti/` ricavate dalle immagini `oggetti2`.
- Generazione: Replicate `hyper3d/rodin` Gen-2 (5 run, qualita' medium, mesh Quad, PBR) + Blender 4.5.9 sul pod (`tools/prep_oggetti2.py`).

### Aggiornamento 22/12/2026 - Ponte antico in due tronconi

- `assets/models/env/PonteAntico_v01.glb` rigenerato da `ponte.blend` con due mesh separate `PonteLatoNegZ` e `PonteLatoPosZ` (28.139 tris totali, texture 1024): ciascun troncone ha origine al proprio centro e base a terra; in gioco vengono posizionati dal ciglio del fiume con varco centrale di 5,6 m. Sorgente `source_assets/blend/ponte.blend` aggiornata con i due tronconi affiancati.

### Aggiornamento 22/12/2026 (sesta revisione)

- `assets/models/env/CasaPastore_v01.glb` + `source_assets/blend/casa_pastore.blend`: casa del pastore generata da immagine (Rodin), 30.148 tris, texture 1024, dimensioni 8,5 x 6,926 x 4,646 m.
- `assets/models/oggetti/ManoBracciale_v01.glb` + `source_assets/blend/mano_bracciale.blend`: mano + avambraccio con bracciale in pelle e pelliccia generata da immagine (Rodin), 14.069 tris, texture 1024, 0,46 m di lunghezza.
- `assets/models/env/PonteAntico_v01.glb` rigenerato: due tronconi `PonteLatoPosZ`/`PonteLatoNegZ` con proporzioni fedeli (larghezza 2,6 m, altezza 2,05 m, lunghezza 3,4 m ciascuno, piano a 1,074 m dalla base), 28.139 tris, texture 1024, materiali originali.
- `tools/prep_oggetti2.py`: aggiunti i tipi `casa` e `mano` e la normalizzazione fedele del ponte.

### Aggiornamento 22/12/2026 (settima revisione)

- `assets/models/personaggi/MadreBambino.glb`: madre con bambino in abiti tradizionali (da immagine Desktop `Madre e bambino in abiti tradizionali-6.png`, Rodin), 25.500 tris, texture 1024, rig 20 ossa con 7 animazioni (idle, walk, run, jump, talk, pickup, saluta); altezza modello 1,30 m, scalata 1,245 in gioco (~1,62 m).
- Nuovi script: `worlds/village/casa_pastore_interno.gd`, `worlds/village/casa_pastore_vita.gd`, `worlds/village/fuoco_torre.gd`, `ui/mappa_gioco.gd`; nuovi test `tests/test_caricamento.*` e `tests/capture_mano.*`.

### Aggiornamento 23/12/2026 (ottava revisione)

- `assets/models/personaggi/ContadinoZappa.glb`: contadino con zappa in mano (da immagine Desktop `Contadino sardo stilizzato con zappa-7.png`, Rodin), 25.500 tris, texture 1024, rig 20 ossa con 8 animazioni (idle, walk, run, jump, talk, pickup, saluta, zappa); altezza modello 1,30 m, scalata 1,19 in gioco (~1,55 m). Sorgente `HistoriaKids-3D-contadino-zappa\3-FINITI\contadino_zappa.glb`.
- `tools/aggiungi_zappa.py`: aggiunge l'animazione `zappa` ai personaggi riggati preservando le animazioni esistenti.


### Nona revisione (23/12/2026)

- `assets/models/nuraghe_visitabile/NuragheInterno_v01.glb`: interno del nuraghe monotorre da immagini `Desktop\nuraghe` - camera a tholos con 248 conci, lastre di pavimento, portale, finestrino, 2 nicchie con panche, scala in pietra di 25 gradini con feritoia, pareti a conci (55.541 vertici, 55.390 facce, 3,7 MB). Materiali: `PietraA-D`, `Terra`, `MuroScuro` (texture applicate in Godot da `roccia_rosata`). Sorgente: `tools/crea_nuraghe_interno.py`.
- `assets/models/nuraghe_visitabile/NuragheTerrazza_v01.glb`: terrazza sommitale lastricata con parapetto ad anelli, 5 merli, portale della scala con architrave e gradini scuri, soglia; 9.750 vertici, 10.096 facce (0,58 MB).
- `assets/models/personaggi/ContadinoZappa.glb` aggiornato: animazione `zappa` con braccio piu' ampio (`tools/aggiungi_zappa.py`).
- `worlds/village/nuraghe_interno.gd`: logica ingresso/uscita, scala, terrazza, collisioni, luci giorno/notte, texture procedurali cielo/panorama/fondo porta.


### Decima revisione (23/12/2026)

- `assets/models/nuraghe_visitabile/NuragheCorridoio_v01.glb`: corridoio in pietra da immagini `Desktop\nuraghe` - grandi conci arrotondati, volta a ogiva a corbelle, pavimento in terra battuta (`Terra`), portali in pietra alle estremita', guscio scuro; 7.984 vertici, 7.696 facce (0,55 MB). Sorgente `tools/crea_corridoio_nuragico.py`. Usato 3 volte in Santu Antine.
- `assets/models/nuraghe_visitabile/NuragheTerrazzaGrande_v01.glb`: terrazza sommitale grande (raggio 12,90 m, parapetto 12,55 m, 12 merli, portale scala, lastricato esteso, base scura) per Santu Antine e Losa; 32.008 vertici, 33.816 facce (1,83 MB). Generata da `tools/crea_nuraghe_interno.py`.
- `worlds/village/nuraghe_complesso.gd`: gestore multi-zona per Santu Antine (4 camere + 3 corridoi + terrazza) e Losa (2 camere + terrazza), transizioni, collisioni, luci giorno/notte, sky/backdrop procedurali.
- `tools/crea_corridoio_nuragico.py`: generatore Blender del modulo corridoio.
- `NuragheInterno_v01.glb` e `NuragheTerrazza_v01.glb` riusati anche per Nuraghe 2 e Nuraghe 12 con scala/offset terrazza configurabili (`nuraghe_interno.gd`).
- `worlds/village/village_demo.gd`: collisione ad anello con varco porta per tutti i nuraghi; per Santu Antine e Losa collisione sul profilo della facciata (`PROF_SANTU`, `PROF_LOSA`) e costruzione dei complessi visitabili.


### Undicesima revisione (23/12/2026)

- `assets/models/casa_pastore/FocolareNuragico.glb` (3,77 MB): focolare circolare in pietra con bracieri/tronchi, da `Desktop\oggetti` (Replicate `hyper3d/rodin` + `tools/prep_oggetti2.py`, tipo `focolare`, 14k triangoli). Sostituisce il vecchio focolare procedurale.
- `assets/models/casa_pastore/BauleLegnoBronzo.glb` (3,61 MB): baule in legno con borchie e cerniere in bronzo (tipo `baule`).
- `assets/models/casa_pastore/VasoGrandeTerracotta.glb` (3,58 MB): grande vaso in terracotta (tipo `vaso_grande`).
- `assets/models/casa_pastore/VasoDecoratoTerracotta.glb` (3,66 MB): vaso in terracotta decorato con motivi geometrici (tipo `vaso_decorato`, 14.070 triangoli, 0,52 x 0,52 x 0,46 m).
- `assets/models/casa_pastore/MacinaGranito.glb` (4,29 MB): macina in granito (tipo `macina`).
- `assets/models/casa_pastore/TelaioLegno.glb` (3,69 MB): telaio in legno con tela appesa (tipo `telaio`).
- `assets/models/personaggi/ContadinoZappatore.glb` (4,35 MB): nuovo contadino con zappa da `Desktop\personaggi\contadino zappa.png` e `contadino zappa 2.png` (Replicate `hyper3d/rodin`; 18.008 vertici, 32.160 triangoli, 1 materiale con 3 texture): mesh `Corpo` (1,55 m) e `Zappa` separata con origine all'impugnatura; nessuno scheletro, animazione procedurale in `casa_pastore_vita.gd`.
- `assets/models/personaggi/AiutoContadino.glb` (4,55 MB): copia del vecchio `ContadinoZappa.glb`, ora NPC "Aiuto contadino" in piazza a `(9, 0, 9)`.
- `tools/prep_oggetti2.py`: aggiunti i tipi `focolare`, `baule`, `vaso_grande`, `macina`, `telaio`, `vaso_decorato`.
- `worlds/village/nuraghe_complesso.gd`: prima camera Santu Antine con set materiali ocra (`_materiali_cam1`, `_crea_set_materiali`) e 6 spirali bianche procedurali (`Spirale_grande_1/2`, `Spirale_piccola_1..4`).
- `worlds/village/casa_pastore_interno.gd`: preload e posizionamento dei 6 nuovi oggetti; rimossi pelli, cuscini, vasi/brocche OBJ, ciotole, fascio d'erbe, pentola, stuoia e vecchio focolare.
- `worlds/village/missione_1_village.gd`: rimosso `ColonnaLuce` (colonna/fiamma gialla) e luce gialla dall'indicatore della capanna del Capotribu; resta l'etichetta con il nome.


### Dodicesima revisione (23/12/2026)

- `assets/models/personaggi/ContadinoZappatore.glb` aggiornato: rig 19 ossa (pesi per regione, zappa rigida nella mano destra), animazioni `idle`, `walk`, `talk`, `zappa`; 18.008 vertici, 32.160 triangoli, 1,55 m (4,67 MB). Sorgente `tools/rig_pose_umanoide.py` + `anima_personaggi_pose.py` (copie in `Desktop\HistoriaKids-3D-contadino-zappatore\3-FINITI`).
- `assets/models/personaggi/Tessitrice_sarda_rig.glb` (4,20 MB, 18.362 vertici, 30.149 triangoli, 1,52 m): tessitrice sarda riggata (19 ossa) con animazioni `idle`, `walk`, `talk`, `tessere`; usata in casa davanti al `TelaioLegno`.
- `assets/models/cibo/` (7 modelli da `Desktop\cibo` via Replicate `hyper3d/rodin` + `tools/prep_oggetti2.py`, texture 1024, ~14k triangoli):
  - `TavolinoRustico.glb` (1,025 x 1,05 x 0,741 m, 3,62 MB) e `TavoloNuragico.glb` (1,85 x 0,862 x 0,845 m, 3,65 MB): i due tavoli;
  - `Pagnotta.glb` (0,34 m, 4,74 MB), `Formaggio.glb` (0,22 m, 4,12 MB), `Banchetto.glb` (0,62 m, 4,24 MB), `Borraccia.glb` (0,36 m, 4,25 MB): cibi raccoglibili;
  - `Giaciglio.glb` (0,819 x 1,75 x 0,349 m, 4,10 MB): giaciglio in paglia e pelliccia.
- `assets/icons/strumenti/Cibo_{pagnotta,formaggio,banchetto,borraccia}.png` (256 px RGBA): icone per Strumenti e inventario (`tools/icona_cibo.py`).
- `worlds/village/giaciglio.gd` (`class_name Giaciglio`): interagibile per dormire (di notte `imposta_tempo(15)` e `reset_energia`).
- `systems/inventory/tool_catalog.gd`: aggiunte 4 voci cibo (`pagnotta`, `formaggio`, `banchetto`, `borraccia`).
- `worlds/village/casa_pastore_interno.gd`: 2 tavoli + 4 ToolComponent cibo + 5 vasi in angolo (`VasoAngolo1..5`) + TessitriceAlTelaio + Giaciglio; pannello `LuceEsternaPorta` trasparente vicino all'uscita.
- `worlds/village/casa_pastore_vita.gd`: animazioni scheletriche + movimento fluido per contadino e madre; reazione interna; notte contadino al fuoco che si gira verso chi entra.
- `worlds/village/monte_visitabile.gd`: pecore del cortile nascoste di notte, visibili di giorno.
- `worlds/village/village_demo.gd`: erba verde solo vicino a strutture, erba secca alta giallina (`ErbaSeccaAlta*`) e cespugli/arbusti (`CespuglioLontano*`, `ArbustoLontano*`) nelle zone lontane.
- `worlds/village/nuraghe_complesso.gd`: nuova struttura Santu Antine con cortile all'aperto (`_costruisci_cortile`, `Zona_cortile` a quota +32, muri con merli, due portali, `VanoCortile_1/2`), porte corridoi in camera1 (`PortaCorridoio1/2`), nessun corridoio ai piani superiori; trasparenza dei pannelli uscita.
- `worlds/village/nuraghe_interno.gd`, `domus_interno.gd`, `domus_interno_1.gd`: pannelli-portale con dissolvenza trasparenza; tunnel domus con `PannelloUscitaTunnel` separato.
- `tools/ottimizza_import.py` (tredicesima revisione): comprime le texture importate (`compress/mode=2` VRAM ETC2/S3TC, `normal_map=1` per le normal map, `process/size_limit=1024` per 68 texture principali e 512 per le altre 187) subito dopo il primo `godot --import` sul pod; `.ctex` 248,5 -> 93,4 MB. Integrato in `pod_verifica.ps1` con export release.


### Quattordicesima revisione (23/12/2026)

- `assets/models/personaggi/MadreBambino.glb` sostituito: nuovo modello da `Madre e bambino in abiti tradizionali-5.png` (Replicate `hyper3d/rodin`), 18.608 vertici / 30.149 triangoli, 1 materiale con 3 texture, 1,30 m, rig 19 ossa (`rig_pose_umanoide.py` profilo `madre`), animazioni `idle`, `walk`, `talk` (`anima_personaggi_pose.py`).
- `assets/audio/music/mus_notte.ogg` (170 KB, 32 s loop) e `assets/audio/ambience/amb_notte.ogg` (305 KB, 24 s loop): sintetizzati da `tools/genera_audio.py` (`musica_notte`, `amb_notte`), originali; musica notturna paurosa e ambiente con grilli/vento/gufi senza uccellini.
- `worlds/village/casa_pastore_fiume.gd`: clone di casa del pastore + interno (riusa `CasaPastore_v01.glb` e `casa_pastore_interno.gd`), recinto in legno procedurale, 8 pecore dentro e 5 fuori (nascoste di notte).
- `worlds/village/fauna_villaggio.gd`: 6 pecore sparse nel villaggio (nascoste di notte) e 15 cinghiali notturni con 15 percorsi ad anello (120 punti ciascuno) sul perimetro; `components/animal/animal_actor.gd` esteso con modalita' aggressiva (`aggressivo`, danno 5%, cooldown 10 s, fuga da torcia/bastone) e `loop_percorso`.
- `worlds/village/casa_pastore_interno.gd`: aggiunto `AccensioneTorciaFocolare` (`TorchIgnitionComponent`) sul focolare acceso della casa.
- `worlds/village/village_demo.gd`: collisione prismatica sagomata `CollisioneTorreBase` del Pozzo di Santa Cristina + muri casa-vestibolo estesi; pickup capanna torcia+vaso; `worlds/village/nuraghe_interno.gd`: `OggettoNuraghe_tavola` e `OggettoNuraghe_pagnotta`; `missione_1_village.gd`: rimosso `VasoCameraSecondaDomus`; `systems/quests/quest_manager.gd` + `prova_capotribu.tres`: testi aggiornati.
- `ui/ui.gd`: energia -9%/-16% per 5 s, riposo 10 s = +20% con cooldown 300 s, `danneggia_energia`, reset a 0% (`_azzera_progressi_energia_zero`), cibo +70% in inventario; `player/controller/player.gd`: `riavvia_posizione_inizio`, `disequipaggia`; `tool_component.gd`: `ripristina`; `torch_ignition_component.gd`: `fuoco_acceso`.
- `systems/audio/audio_bank.gd`, `audio_manager.gd`, `worlds/village/ciclo_giorno_notte.gd`: stato `notte`, ambienza `notte` al posto di `prato` di notte, `set_notte`; `docs/AUDIO_SYSTEM.md` aggiornato.
- `assets/models/env/FonteNuragica.glb` (4,60 MB, 26.130 triangoli, 3,20 x 2,79 x 2,17 m, texture 1024): fonte nuragica in pietra con tetto a capanna, vasca e zampillo, generata con Replicate `hyper3d/rodin` da `Desktop\nuraghe\Fonte Nuragica in Pietra Antica.png` e preparata con `prep_oggetti2.py` tipo `fonte`; sorgente in `Desktop\HistoriaKids-3D-fonte-nuragica\3-FINITI`.
- `worlds/village/fonte_nuragica.gd` (`class_name FonteNuragica`): interagibile (gruppo `fonti_nuragiche`) per ricaricare +30% di energia cliccando/interagendo (pulsante MANO o E); usato su `FonteNuragica_Nuraghe12` `(52, -68)`, `FonteNuragica_Losa` `(31, 61)` e `FonteNuragica_FiumeNO` `(-128, 128)` in `village_demo.gd` (`_build_fonti_nuragiche`).
- `assets/models/env/FocolareRustico.glb` (4,82 MB, 18.089 triangoli, 1,87 x 1,90 x 0,56 m, texture 1024): focolare rustico in pietra con cerchio di massi, ciocchi e braci, senza fiamme alte, generato con Replicate `hyper3d/rodin` da `Desktop\oggetti\Focolare Rustico con Pietre e Fiamme.png` e preparato con `prep_oggetti2.py` tipo `focolare_rustico`; sorgente in `Desktop\HistoriaKids-3D-focolare-rustico\3-FINITI`. Sostituisce in `falo_nuragico.gd` i vecchi `PietraFalo*`/`Ciocco*`/`Cenere` procedurali (restano `FiammaFalo`, `LuceFalo`, collisione e `AccensioneTorcia`).
