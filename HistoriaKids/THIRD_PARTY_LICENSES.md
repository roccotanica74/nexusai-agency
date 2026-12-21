# THIRD_PARTY_LICENSES

Registro delle componenti di terze parti valutate e utilizzate.
Ultimo aggiornamento: 13/12/2026.

## Ambiente

| Componente | Versione | Licenza | Note |
|---|---|---|---|
| Godot Engine | **4.8 stable** (`4.8.stable.official.6b1d9928d`) | MIT | renderer usato: **GL Compatibility** |
| Blender (pipeline asset) | 4.5.9 LTS | GPL | usato solo per generare GLB, non distribuito |

## Componenti installate nel progetto

| Componente | Versione / commit | Licenza | Dove | Motivo |
|---|---|---|---|---|
| **Gut** (Godot Unit Test) | **9.6.1**, commit `cf45f66` | **MIT** (`addons/gut/LICENSE.md`) | `godot/addons/gut/` | test automatici richiesti dalle istruzioni |
| **Awesome GameDev Agent Skills** | commit `b673603e9cbb12c02bf8efe8f21881bbfeeae2e5` (15/12/2026), 82 skill + router | **Apache-2.0** (`LICENSE`) | `.agents/skills/` + `skills-lock.json` | competenze per l'agente (Godot, game-loop, UI, asset, ecc.) |

Esclusa dall'export dei pacchetti tramite `exclude_filter="addons/gut/*"`:
verificato che l'APK non contenga file dell'addon.

## Repository analizzati (non installati)

| Repository | Commit | Licenza | CompatibilitÃ  | Decisione |
|---|---|---|---|---|
| `Jeh3no/Godot-Third-Person-Controller` | `380d949` | MIT | GDScript, Godot 4, nessun vincolo di renderer | **Non integrato**: il controller nativo giÃ  implementato copre camminata/corsa/salto/terza persona. Sostituirlo violerebbe "non sovrascrivere il codice funzionante" |
| `gdquest-demos/godot-4-3d-third-person-controller` | â€” (non clonato, 398 MB) | **MIT per il codice, CC-BY-NC-SA per gli asset** | Godot 4 | **Rifiutato**: gli asset sono **non commerciali**, incompatibili con un gioco pubblicabile. Il codice non aggiunge nulla al nostro |
| `SummerEngine/template-3d-open-world-explore-tps` | â€” (non clonato) | "Other" (non standard) | Richiede **Summer Engine**, non Godot standard | **Rifiutato**: incompatibile con Godot e licenza non chiara |
| `nathanhoad/godot_dialogue_manager` | â€” | MIT | Godot 4 | **Non integrato**: le spiegazioni sono lineari, una UI nativa Ã¨ piÃ¹ semplice (come indicato nelle istruzioni) |
| `CodingQuests/godot-save-system` | `bbc37a0` | MIT | Godot 4, import senza errori | **Non integrato**: il nostro salvataggio JSON Ã¨ piÃ¹ corto e giÃ  testato |
| `godotengine/godot-demo-projects` | â€” | MIT | Godot 4 | **Riferimento**: non clonato (436 MB), consultato come documentazione |
| `TokisanGames/Terrain3D` | v1.1.0 | MIT | GDExtension: Android/desktop sÃ¬, **web no** (verificato: dlink non inizializza) | **Fase 2**, non installato ora |
| `Zylann/godot_heightmap_plugin` | â€” | "Other" (custom) | GDScript, progetto datato | **Non selezionato**: alternativa a Terrain3D ma meno mantenuta |
| `HungryProton/scatter` | `7198cc0` | MIT | GDScript, import senza errori | **Fase 2** (vegetazione), non installato ora |
| `fstxz/scene_tools` | `03800bf` | MIT | plugin editor-only | **Non necessario** in questa fase |
| `ramokz/phantom-camera` | `83f3b1a` | MIT | GDScript, Godot 4 | **Fase 2** (telecamere cinematiche); la camera nativa basta per il prototipo |
| `paulriordanfb/stylized-water` | â€” | **nessun file di licenza** | dichiara GL Compatibility (Godot 4.6+) | **Rifiutato**: licenza assente, non utilizzabile |

## Pipeline di produzione 3D (immagine â†’ modello)

Non Ã¨ una dipendenza del gioco: Ã¨ uno **strumento di produzione** eseguito su un
pod GPU a noleggio. Nessun file di questi componenti viene distribuito con il gioco.

| Componente | Versione / commit | Licenza | Ruolo | Note |
|---|---|---|---|---|
| **microsoft/TRELLIS.2-4B** (pesi) | 22 file, 16 GB, `microsoft/TRELLIS.2-4B` | **MIT** (tag `license:mit` su HF) | generatore immagine â†’ mesh texturizzata | uso commerciale consentito; gli output non hanno obblighi di attribuzione |
| **ComfyUI** | `master` al 13/12/2026, `vastai/base-image:cuda-12.9.2-auto` | **GPL-3.0** (solo applicazione) | interfaccia/runner del modello | eseguito **solo sul pod**, non distribuito: la GPL non si estende agli asset prodotti nÃ© al gioco |
| **ComfyUI-Trellis2** (wrapper) | `custom_nodes/ComfyUI-Trellis2` | **MIT** | nodi ComfyUI per TRELLIS.2 | **patch locale** obbligatoria a `image_feature_extractor.py` (vedi RUNBOOK Â§4.6) |
| **DINOv3 ViT-L/16** (feature extractor) | `facebook/dinov3-vitl16-pretrain-lvd1689m` (repo ufficiale, *gated*: accesso approvato e accettato il 13/12/2026), `model.safetensors` 1.212.559.808 byte | **DINOv3 License** (Meta, 19/08/2025) | estrazione feature immagine | consente uso **commerciale**; vieta usi militari/sanzionati e reverse engineering; **nessun obbligo sugli output**. Il token HF Ã¨ usato solo sul pod e non finisce nel repository |
| **PyTorch** | 2.9.1+cu128 | BSD-3-Clause | runtime del modello | non distribuito |
| **spconv-cu126** | ultima su PyPI | Apache-2.0 | convoluzioni sparse (backend GPU) | necessario perchÃ© le wheel `flex_gemm` fornite sono compilate **solo per sm_90** |
| **trimesh, plyfile, zstandard, easydict** | ultime | MIT / MIT / BSD-3 / MIT | I/O mesh e config | non distribuiti |

### Asset ambientali di terze parti (15/12/2026)

Tutti da **Poly Haven** (https://polyhaven.com), licenza **CC0 1.0** (pubblico dominio,
nessun obbligo di attribuzione; attribuzione comunque riportata qui):

| Asset | Tipo | File nel progetto | Uso |
|---|---|---|---|
| `grass_ground` (1K) | texture PBR (albedo, normal, roughness) | `godot/assets/textures/ground/grass_ground_*_1k.jpg` | prato del villaggio e prato del Monte Pulchiana |
| `sand_01` (1K) | texture PBR (albedo, normal, roughness) | `godot/assets/textures/spiaggia/sabbia.jpg`, `sabbia_normal.jpg`, `sabbia_rough.jpg` | sabbia della spiaggia e bordi delle lagune (21/12/2026) |
| `rock_boulder_dry` (1K) | texture PBR (albedo, normal, roughness) | `godot/assets/textures/spiaggia/roccia_rosata.jpg`, `roccia_rosata_normal.jpg`, `roccia_rosata_rough.jpg` | rocce della spiaggia, massi e granito del Monte Pulchiana (21/12/2026) |
| `namaqualand_boulder_04` | modello | `godot/assets/models/env/Boulder_v01.glb` (6.030 tris) e `Sasso_v01.glb` (402 tris) | massi grandi e pietre piccole |
| `fern_02` | modello | `godot/assets/models/env/Felce_v01.glb` | felci |
| `flower_empodium` | modello | `godot/assets/models/env/Fiore_v01.glb` | fiori |
| `island_tree_02` | modello | `godot/assets/models/env/Leccio_v01.glb` (1.072.212 â†’ 14.070 tris) | lecci (quercia sempreverde mediterranea): 2 vicino al Nuraghe 2 + 3 sparsi |
| `weed_plant_02` | modello | `godot/assets/models/env/Cespuglio_v01.glb` (11.116 â†’ 5.025 tris) | cespugli della macchia |
| `shrub_03` | modello | `godot/assets/models/env/Arbusto_v01.glb` (8.287 â†’ 7.034 tris) | arbusti |

Preparazione: `tools/pulizia_asset.py`. L'erba bassa e alta Ã¨ generata in codice (tre MultiMesh
in `village_demo.gd`: ErbaBassa, ErbaAlta, ErbaAlta2).
**Rimosso** `quiver_tree_02` (pianta del deserto namibiano, impropria per la Sardegna) il 15/12/2026.

## Servizi in uso dal 13/12/2026

| Componente | Licenza / termini | Ruolo | Note |
|---|---|---|---|
| **Replicate** (replicate.com) | servizio commerciale a consumo | esecuzione remota dei modelli 3D | si pagano i secondi di GPU; nessuna installazione locale |
| **Hyper3D Rodin Gen-2** (hyper3d/rodin) | termini del fornitore, **da verificare per uso commerciale** | immagine -> GLB con PBR, topologia a quad, opzione T-pose | output prodotti sulle nostre reference; prima della pubblicazione va letta la licenza Hyper3D |
| **Tencent Hunyuan 3D 3.1 / 3.6** (tencent/hunyuan-3d-*) | termini Tencent, **da verificare** | alternativa con controllo del numero di poligoni e PBR | usato il 21/12/2026 per la Domus de Janas nella roccia mediterranea-2 (dopo che Rodin non ha replicato l'intera facciata) |

### Licenza degli asset generati

- I modelli 3D prodotti con TRELLIS.2 (MIT) sono **liberamente utilizzabili**,
  anche commercialmente, senza obbligo di attribuzione.
- Restano soggetti alla licenza dell'**immagine di riferimento** in ingresso:
  le reference approvate arrivano dallo Studio di produzione HistoriaKids.
- **Verifica dovuta prima della pubblicazione**: i pesi sono addestrati su dataset
  pubblici; come per ogni modello generativo non c'Ã¨ garanzia di non-riconoscibilitÃ 
  di opere protette. Per un gioco commerciale conviene un controllo visivo finale
  sugli asset (nessuna somiglianza con personaggi/IP esistenti).

## Policy sull'uso di AI

- Nei README esaminati (Gut, GDQuest, Summer Engine, stylized-water) **non Ã¨
  presente alcuna clausola specifica** sull'uso di AI generativa.
- Per i repository non esaminati in dettaglio la verifica resta da fare **prima**
  di una eventuale integrazione.
- Nota: gli asset del prototipo sono **geometrie generate proceduralmente** in
  GDScript (capsule, cilindri, coni): nessun asset di terzi Ã¨ incluso nel gioco.

## Dipendenze

Il progetto non ha dipendenze esterne obbligatorie oltre a Godot.
Gut Ã¨ l'unica dipendenza aggiunta e serve solo in sviluppo/test.

## Come riprodurre la verifica

```bash
# cloni in cartella separata (non nel progetto)
mkdir -p thirdparty && cd thirdparty
git clone --depth 1 https://github.com/bitwes/Gut.git
git clone --depth 1 https://github.com/Jeh3no/Godot-Third-Person-Controller.git
# ... ecc.

# test di import per ogni progetto con project.godot
godot --headless --path gut --import
```

Esito reale: `gut` 0 errori, `scatter` 0 errori, `save-system` 0 errori.

## Asset 3D generati il 17/12/2026

| Asset | File nel progetto | Generatore | Reference | Note |
|---|---|---|---|---|
| Nuraghe Santu Antine | `godot/assets/models/SantuAntine_v01.glb` | Hyper3D Rodin Gen-2 via Replicate | immagine Studio `Ricostruzione 3D del Nuraghe Santu Antine.png` | 36.668 tris, 12,5 m, PBR 1K, preparato con `monumento_glb.py` + `ottimizza_glb.py` |
| Nuraghe Losa | `godot/assets/models/Losa_v01.glb` | Hyper3D Rodin Gen-2 via Replicate | immagine Studio `Ricostruzione 3D del Nuraghe Losa.png` | 37.570 tris, 10,8 m, PBR 1K, preparato con `monumento_glb.py` + `ottimizza_glb.py` |

Gli asset Poly Haven CC0 (lecci, cespugli, arbusti, massi, sassi, felci, fiori) sono ora usati anche
attorno alle due nuove zone nuragiche.

## Asset 3D generati il 17/12/2026 (pomeriggio) - Capanna visitabile

| File | Fonte | Lavorazione |
|---|---|---|
| `godot/assets/models/capanna_visitabile/Muro_v01.glb` | Rodin (Replicate) da `Muretto Circolare in Pietra a Secco-1.png` | rimodellato in Blender: Ã˜ 7,0 m, h 2,4 m, spessore 0,6 m, ingresso 1,2 m |
| `godot/assets/models/capanna_visitabile/Tetto_v01.glb` | Rodin (Replicate) da `Tetto conico di paglia intrecciata-2.png` (texture) | cono chiuso Ã˜ 7,4 m h 2,4 m + 12 travi, 2 anelli, tappo |
| `godot/assets/models/capanna_visitabile/Pavimento_v01.glb` | Rodin (Replicate) da `Arena circolare in pietra e terra-3.png` | scala a Ã˜ 5,8 m, ribassato |
| `godot/assets/models/capanna_visitabile/Arredi_v01.glb` | Rodin (Replicate) da `Fucina nuragica nella capanna di pietra.png` | scala 1,85, cesto appoggiato a terra, base a 0 |

Le immagini di riferimento sono state fornite dallo Studio HistoriaKids.

## Asset 3D aggiunti il 17/12/2026 (sera)

| File | Fonte | Note |
|---|---|---|
| `godot/assets/models/capanna_visitabile/Forno_v01.glb` | costruito in Blender | cupola in blocchi di pietra, apertura ad arco, braci emissive; texture `stone_blocks` derivata dallo stile del Nuraghe 2 (Rodin/Replicate) |
| `godot/assets/models/capanna_visitabile/Scaffale_v01.glb` | Rodin (Replicate) da `Scaffale vasi in legno.png` | normalizzato a 1,55 m, texture 1K |
| `godot/assets/textures/fx/fiamma.png` | generata proceduralmente | sprite per le particelle del fuoco animato |
| `SantuAntine_v01.glb` / `Losa_v01.glb` (aggiornati) | geometria Rodin + Blender | scala 16 m / 14 m, nuova muratura a blocchi di pietra |

## Aggiornamento asset 19/12/2026

- `SantuAntine_v01.glb` e `Losa_v01.glb`: scala +30% (20,8 m e 18,2 m), texture pietre e colori
  derivati dalla reference del Nuraghe 2 (immagine fornita dallo Studio HistoriaKids), normal map generata.

## Asset 3D aggiunti il 19/12/2026 (notte)

| File | Fonte | Note |
|---|---|---|
| `godot/assets/models/Fabbro_v01.glb` | Rodin (Replicate) da `Fabbro mediterraneo in posa eroica.png` | rig 20 ossa, animazioni `work` e `idle` (`tools/anima_fabbro.py`), texture 1K |
| `godot/assets/models/TombaGiganti_v01.glb` | Rodin (Replicate) da `Tomba 1.png` | normalizzata a 4,5 m con `monumento_glb.py`, texture 1K |

## Asset 3D aggiunti il 20/12/2026

| File | Fonte | Note |
|---|---|---|
| `godot/assets/models/Nuraghe12_v01.glb` | Rodin (Replicate) da `Nuraghe 12.png` | 14 m, pietre e colori del Nuraghe 2 (texture tile + normal) |
| `godot/assets/models/PozzoTempiesu_v01.glb` | Rodin (Replicate) da `Ricostruzione del Sacro Pozzo Su Tempiesu.png` | 4,5 m, normalizzato con `monumento_glb.py`, texture 1K |
| `godot/assets/models/TombaGiganti2_v01.glb` | Rodin (Replicate) da `tomba 12.png` | 4,5 m, normalizzata, texture 1K |

## Aggiornamento 20/12/2026 (mattina)

- `godot/assets/textures/ground/dirt_path.png`: texture procedurale del sentiero di terra battuta.
- `PozzoTempiesu_v01.glb`: scala +30% (5,85 m).

## Asset 3D aggiunti il 20/12/2026 (pomeriggio)

| File | Fonte | Note |
|---|---|---|
| `godot/assets/models/Sacerdote_v01.glb` | Rodin (Replicate) da `Sacerdote nuragico in posa benevola.png` | 1,55 m, 33.844 tris, texture 1K; sostituisce il segnaposto Tani |
| `godot/assets/models/PozzoSantaCristina_v01.glb` | Rodin (Replicate) da `Pozzo santa cristina.png` | 6,0 m, 34.006 tris, texture 1K; vicino alla capanna visitabile |

## Alberi aggiunti il 20/12/2026 (Poly Haven CC0)

| Asset | File nel progetto | Fonte Poly Haven | Note |
|---|---|---|---|
| Pino | `godot/assets/models/env/Pino_v01.glb` | `pine_tree_01` (variante b) | billboard 1024 RGBA, 9 m, 0,73 MB |
| Quercia | `godot/assets/models/env/Quercia_v01.glb` | `island_tree_01` | billboard 1024 RGBA, 9,5 m, 1,4 MB |
| Ulivo | `godot/assets/models/env/Ulivo_v01.glb` | `island_tree_03` | billboard 1024 RGBA, 5,5 m, 1,16 MB |

Tutti CC0 1.0 (Poly Haven). I modelli Rodin provati dagli esempi dello Studio sono stati scartati e non sono distribuiti.

## Paesaggio perimetrale aggiunto il 20/12/2026

Foto paesaggistiche fornite dall'utente (archivio personale sardegna turistica), ritagliate con sfondo trasparente e rielaborate come quinte di sfondo:

| File nel progetto | Fonte |
|---|---|
| `godot/assets/textures/landscape/montagna_picco.png` | `Monte Pulchiana.png` (archivio personale) |
| `godot/assets/textures/landscape/montagna_crinale_fb.png` | `fb omodeo.png` (archivio personale, Lago Omodeo) |
| `godot/assets/textures/landscape/montagna_crinale_in.png` | `insta omodeo2.png` (archivio personale, Lago Omodeo) |

Le immagini sono usate solo come sfondo paesaggistico nel progetto educativo; watermark e didascalie originali sono stati rimossi nel ritaglio.

---

## Aggiornamento 21/12/2026 - Primo milestone Fase 2-3

Nessun nuovo asset esterno, libreria o dipendenza introdotta: il Gameplay
Playground riusa modelli e texture gia' presenti (`Nuraghe_v01.glb`,
`Boulder_v01.glb`, `Sasso_v01.glb`, texture `grass_ground_*`, `roccia_rosata*`,
`fiamma.png`, shader `fiume.gdshader`) e geometrie procedurali GDScript. Il
plugin Gut resta solo per i test ed e' escluso dall'export APK.

## Aggiornamento 21/12/2026 (sera) - Strumenti, animali, personaggi, props

- **Pacchetto strumenti e animali** (fornito dallo Studio in
  `Desktop\oggetti`, `Desktop\oggetti mancanti`, `Desktop\animali`): modelli
  procedurali PBR a colore uniforme e icone PNG RGBA 512x512; nessun servizio
  esterno. Il catalogo originale li dichiara interpretazioni generiche, non
  repliche archeologiche documentate.
- **Personaggi**: 10 modelli generati con Replicate `hyper3d/rodin` Gen-2 da
  immagini di riferimento dello Studio (`Desktop\personaggi`), poi riggati /
  animati / ottimizzati in Blender sul pod. I diritti delle immagini di
  riferimento restano dello Studio; i modelli derivati sono usati nel progetto
  HistoriaKids.
- **Props extra** (`Bersaglio_v01`, `Ciotola_offerta_v01`, `Fascio_grano_v01`,
  `Fuso_lana_v01`, `Bronzetto_v01`): generati proceduralmente in Blender con
  `tools/crea_oggetti_extra.py`, nessun servizio esterno.
- Nessuna nuova libreria o dipendenza software; Gut sempre escluso dall'APK.
## Aggiornamento 21/12/2026 (notte) - Fase 4-6B

Nessun nuovo asset esterno o dipendenza: aggiunti solo script GDScript, risorse
missione `.tres` e geometrie procedurali (staccionata, ceppo, covone, ponte di
tavola) che riusano modelli gia' presenti. Gut sempre escluso dall'APK.

## Aggiornamento 22/12/2026 - Sistema audio

- **Kenney CC0** (Kenney.nl, CC0 1.0 Universal, attribuzione non richiesta):
  - *Interface Sounds* — https://kenney.nl/assets/interface-sounds
  - *Impact Sounds* — https://kenney.nl/assets/impact-sounds
  - *RPG Audio* — https://kenney.nl/assets/rpg-audio
  - Testi licenza originali salvati in `godot/assets/audio/licenses/`.
- **Audio originali HistoriaKids** generati proceduralmente con
  `tools/genera_audio.py` (musica, ambienti, versi animali, SFX fuoco/acqua/arco):
  nessun campione esterno, rilasciati come progetto/CC0.
- Nessun audio estratto da videogiochi commerciali, nessuna nuova libreria o
  dipendenza software. Dettaglio per file in `AUDIO_LICENSES.csv`.
- Godot resta l'unico motore; Gut sempre escluso dall'APK.