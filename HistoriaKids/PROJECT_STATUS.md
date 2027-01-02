# PROJECT_STATUS — HistoriaKids

## Progetto
**I Piccoli Esploratori del Tempo — Alla scoperta dei Nuragici**
Videogioco educativo 3D per bambini 7-10 anni.
Motore: **Godot 4.8 stable**, renderer **GL Compatibility**.
Pipeline asset: Blender -> GLB.

## Fase corrente
**Fase 1 — Prototipo tecnico: COMPLETATA** (in attesa di approvazione)

### Aggiornamento 15/12/2026 — analisi e Gamedev Agent Skills

- **Skill installate**: `awesome-gamedev-agent-skills` commit `b673603e` (Apache-2.0),
  82 skill + router in `.agents/skills/`, `skills-lock.json` alla radice. Dettagli in
  `docs/ANALISI-2026-12-15.md`.
- **Regressione Fase 1** (pod Vast 4090, Godot 4.8): import OK, `check_godot_project.py`
  0 errori / 1 warning, `check_scripts_compile.gd` 102 script / 0 rotti, Gut tutti verdi,
  test nativo 7 gruppi PASS, smoke run senza errori, APK 40 MB firmato. Unico passo non
  riprodotto: screenshot Xvfb (bloccato su questo host). Referto in
  `docs/REGRESSIONE-2026-12-15.md`.
- **Problemi aperti** (proposta, nessuna modifica al codice): P1 scelta Luca/Sofia non
  cambia il modello visibile; P2 `nuraghe_monotorre.glb` non usato; P3 nessuna azione
  InputMap; P4 Luca senza rig/animazioni; P5 tipizzazione parziale; P6 villaggio
  procedurale; P7 enciclopedia 3 voci su 10 categorie; P8 nessun `git push`; P9 export
  web non testato; P10 screenshot Xvfb.
- **Prossima attività proposta**: push di backup, rig + animazioni di Luca in Blender,
  `CharacterVisual` + `AnimationTree`, checker delle skill dentro `pod_verifica.ps1`.
  In attesa di approvazione.

### Aggiornamento 15/12/2026 (sera) — personaggi animati in gioco

- **Sofia** e **Guerriero** generati con Rodin (Replicate), 37k triangoli ciascuno, texture PBR 2K.
- **Luca e Sofia riggati e animati in Blender** (pod 4090): 1,30 m, base a terra, fronte -Z,
  25.499 triangoli, 20 ossa, `idle/walk/run/jump/talk` a 30 fps dentro il GLB.
- **Godot**: `CharacterVisualData` (`resources/characters/luca_visual.tres`, `sofia_visual.tres`),
  `player.gd` istanzia il modello da dati e pilota le animazioni (idle/walk/run/jump/talk).
  Risolve P1: selezionando Sofia appare Sofia.
- **Verifica sul pod**: import OK, checker skill 0 errori (1 warning Gut), 103 script compilati 0 rotti,
  Gut 5/5, test nativo **8 gruppi PASS** (nuovo gruppo sul player animato), smoke run OK,
  **APK 58,6 MB** -> `Desktop\HistoriaKids-anim-20261215.apk`.
- Screenshot Xvfb ancora non producibile su questo host (P10); i test funzionali sono verdi.
- `git push` eseguito (backup su GitHub).

## Integrazione repository e plugin

Analisi completa in `THIRD_PARTY_LICENSES.md`. Sintesi:

| Componente | Stato |
|---|---|
| **Gut 9.6.1** (MIT) | **installato** in `godot/addons/gut/` per i test automatici |
| Terrain3D v1.1.0 (MIT) | Fase 2, non compatibile con l'export web |
| Scatter (MIT) | Fase 2 (vegetazione) |
| PhantomCamera (MIT) | Fase 2 (telecamere cinematiche) |
| Dialogue Manager, save-system, controller esterni | valutati e **non integrati**: le funzioni native sono sufficienti e già testate |
| Template Summer Engine, GDQuest TPS, stylized-water | **rifiutati** (richiede Summer Engine / asset non commerciali / licenza assente) |

## Struttura

```text
HistoriaKids/
├── godot/
│   ├── project.godot
│   ├── core/            game_state, save_system, catalog
│   ├── player/controller/   controller terza persona
│   ├── components/      interactable, collectible, educational_npc
│   ├── education/content/   EducationalContent
│   ├── resources/       collectibles, content, npcs
│   ├── ui/              ui.tscn (autoload), main_menu
│   ├── worlds/village/  village_demo.tscn
│   ├── tests/           test_phase1.tscn (nativo), capture.tscn, gut/test_core.gd
│   └── addons/gut/      Gut 9.6.1 (MIT)
├── build/historia-fase1.apk      APK di test (26 MB)
├── docs/screenshot-village.png   screenshot reale della demo
├── THIRD_PARTY_LICENSES.md
└── PROJECT_STATUS.md
```

## Funzionalità implementate

| Requisito | Stato |
|---|---|
| Menu principale con 6 voci | ✅ |
| Selezione personaggio Luca / Sofia | ✅ |
| Controller terza persona (camminata, corsa, salto) | ✅ |
| Telecamera terza persona (SpringArm + mouse/touch) | ✅ |
| `Collectible` + `CollectibleData` | ✅ |
| `EducationalNPC` + `EducationalNPCData` | ✅ |
| `EducationalContent` condivisa NPC/enciclopedia | ✅ |
| Scheda educativa (testo, audio opzionale, riascolta, chiudi) | ✅ |
| Blocco movimento durante la spiegazione | ✅ |
| Collezione (trovati / da scoprire, contatori) | ✅ |
| Enciclopedia "Conosciamo i Nuragici" (3 argomenti) | ✅ |
| Menu di pausa (collezione, enciclopedia, salva, menu) | ✅ |
| Salvataggio locale + "Continua l'avventura" | ✅ |
| Controlli touch (D-pad, salta, parla) | ✅ |
| Test automatici (Gut + test nativo) | ✅ |

## Test eseguiti (risultati reali)

Ambiente: Godot 4.8 headless su Linux, progetto importato da zero.

```
godot --headless --import                                   -> 0 errori
godot --headless -s addons/gut/gut_cmdln.gd -gdir=...        -> Tests 5, Passing 5, Asserts 22
godot --headless res://tests/test_phase1.tscn               -> TEST_RESULT: PASS (7 gruppi)
godot --headless res://worlds/village/village_demo.tscn     -> 0 errori runtime
xvfb-run godot --rendering-driver opengl3 res://tests/capture.tscn
                                                            -> SHOT_RESULT: 0, 1280x720
godot --headless --export-debug Android                     -> APK 27 MB, rc=0
```

Test Gut (`tests/gut/test_core.gd`):
1. catalogo popolato
2. raccolta e rifiuto dei doppioni
3. salvataggio e ripristino completo
4. contenuti con testo valido
5. coerenza id/area dei collectible

Test nativo (`tests/test_phase1.tscn`): NPC -> spiegazione, raccolta, doppia raccolta,
save/load, enciclopedia, collezione (7 gruppi).

## Criteri di completamento

| Criterio | Esito | Verifica |
|---|---|---|
| Avvio senza errori | ✅ | import + run headless |
| Personaggio si muove | ✅ | codice + screenshot |
| Telecamera funziona | ✅ | screenshot in terza persona |
| Interazione NPC | ✅ | test automatico |
| Spiegazione visualizzata | ✅ | test automatico |
| Oggetto raccoglibile | ✅ | test automatico |
| Oggetto nella collezione | ✅ | test automatico |
| Enciclopedia con contenuti | ✅ | test automatico |
| Salvataggio e recupero | ✅ | test automatico + Gut |

## Problemi riscontrati

1. **Inferenza di tipo GDScript 4.8**: `var x := load(...)` e `var v := Ui.prop`
   generano errori; risolto con annotazioni esplicite (`: Resource`, `: Vector2`).
2. **Dipendenza circolare** player -> autoload Ui -> classe PlayerController:
   risolta tipizzando la variabile.
3. **`get_meta` con default null** generava errori a ogni frame; sostituito con un
   campo booleano `focused`.
4. **Collisioni Area3D**: layer/mask incoerenti tra NPC e area di interazione del
   giocatore; corretti (layer 1 oggetti, maschera 1 sul giocatore).
5. **Esposizione**: la prima build era sovraesposta (bianco); corretta con ACES,
   esposizione 0,72, sole 0,95 e ambient 0,30.
6. **Screenshot headless**: `--headless` non renderizza; risolto con Xvfb + llvmpipe
   e `add_child.call_deferred` per la scena.
7. **APK**: l'export falliva se la cartella di destinazione non esisteva.

## Limiti noti

- Personaggi e ambiente sono **segnaposto geometrici** (capsule, cilindri): la
  modellazione definitiva è Fase 2.
- **Nessun audio**: campo `narration_audio` pronto, UI segnala l'assenza.
- Solo l'area villaggio; monumenti e costa non iniziati.

## Come provare

1. installa `build/historia-fase1.apk`
2. menu -> **Inizia l'avventura** -> Luca o Sofia
3. avvicinati a **Tani, il bronzista** -> **PARLA**
4. avvicinati al bronzetto -> **PARLA**
5. **MENU** -> collezione / enciclopedia / salva
6. chiudi e riapri -> **Continua l'avventura**

## Prossimo passo (non iniziato)

Fase 2 — villaggio definitivo: nuraghe monotorre (scansione reale già disponibile)
al posto del segnaposto, capanne e laboratori modellati in Blender, vegetazione con
Scatter, audio delle spiegazioni.

---

## Processo Fase 2 â€” ingresso asset (aggiornato 13/12/2026)

La produzione 3D Ã¨ gestita dallo **Studio di produzione HistoriaKids**. Questo
repository **non genera** ricostruzioni archeologiche o personaggi definitivi:
importa, verifica, integra e ottimizza i modelli consegnati.

### Specifica di consegna
`docs/ASSET_SPEC.md` (formato, scala, origine, budget triangoli, texture,
animazioni, collisioni, scheda di consegna con licenza).

### Validatore automatico
```bash
tools/valida_modello.sh /percorso/modello.glb /tmp/validazione
```
Produce un report JSON (triangoli, dimensioni, base a terra, centratura,
materiali, texture, UV) e due render di controllo.

### Primo test reale del validatore (nuraghe monotorre)
```
triangoli: 150.000  -> PROBLEMA (budget monumenti 60k)
materiali: 11       -> da ridurre (max 3)
dimensioni: 13.39 x 13.42 x 13.47 m
base a terra: 0.018 m (ok)   centro XY: 0.01 / 0.002 (ok)
texture: 8 x 256px  -> risoluzione bassa
UV: presenti
```
Esito: modello ben posizionato ma **fuori budget** e con texture povere.
Da riportare allo Studio prima dell'integrazione.

### Stato
In attesa dei primi modelli 3D. Nessuna costruzione del villaggio iniziata,
base Fase 1 invariata.

---

### Aggiornamento 15/12/2026 (notte) — Area 1: villaggio nuragico con asset 3D

- **Edifici**: Nuraghe 1 (11 m, con balaustra), **Nuraghe 2** (11 m, lato opposto a 52 m,
  senza balaustra, ingresso con nicchia), 3 Capanna tipo 1, **10 Capanna tipo 2**
  (5 attorno a ciascun nuraghe; corretto il secondo varco sul retro), 1 **Capanna delle
  Riunioni** (6,4 m). GLB da Rodin (Replicate), preparati con `monumento_glb.py`,
  texture PBR 1K, collisioni cilindriche.
- **Ambiente** (Poly Haven CC0): prato fotografico, lecci (`island_tree_02`), cespugli,
  arbusti, felci, fiori, 10 massi grandi, 48 sassi piccoli, erba bassa e alta procedurale
  (MultiMesh). Rimosse le palme.
- **Ottimizzazione**: texture GLB 2048->1024 (`ottimizza_glb.py`), APK 142,7 -> 78,3 MB
  (97,9 MB con i nuovi asset ambiente).
- **Test**: 10 gruppi nativo PASS, Gut 5/5, checker skill 0 errori, smoke villaggio OK.
- **Script nuovi in tools/**: `monumento_glb.py`, `ottimizza_glb.py`, `pulizia_asset.py`,
  `chiudi_varco.py`, `anima_umanoide.py` aggiornata.
- **Git**: tutto pushato su `origin/main` (repo `roccotanica74/nexusai-agency`, pubblico).
- **Pod Vast distrutto** a fine sessione: per riprendere basta `C:\llm\pod_up.ps1`.
- **Disco PC**: liberati ~740 MB di file temporanei.


---

### Aggiornamento 17/12/2026 - Nuraghe Santu Antine e Losa in due nuove zone

- **Nuovi asset 3D** (Replicate, hyper3d/rodin Gen-2, da immagini fornite dallo Studio):
  - `SantuAntine_v01.glb`: 36.668 triangoli, 18,34 x 18,82 x 12,5 m, raggio ingombro 9,41 m, texture PBR 1K, 5,23 MB
  - `Losa_v01.glb`: 37.570 triangoli, 20,70 x 16,44 x 10,8 m, raggio ingombro 10,35 m, texture PBR 1K, 5,19 MB
  - Preparazione Blender sul pod: `monumento_glb.py` (scala, base a terra, centro XY)
    + `ottimizza_glb.py` (texture 2048 -> 1024, nessuna modifica a mesh/UV).
    Validazione `validate_glb.py`: `ok: true`, 0 problemi, 0 warning; render di controllo guardati.
- **Posizionamento in `village_demo.gd`**: Santu Antine a **Ovest (-48, 0, 8)** con rotazione 90 gradi,
  Losa a **Est (48, 0, 8)** con rotazione -90 gradi (ingressi verso il villaggio), collisioni cilindriche
  9,0 m e 9,7 m. Distano ~55 m da entrambi i nuraghi esistenti e ~96 m tra loro: nascono due zone distinte.
- **Ambiente attorno alle due zone**: per ciascuna 2 lecci fissi + 4 a random (6 totali), 10 cespugli,
  8 arbusti, 6 felci, 8 fiori, 4 massi grandi, 24 sassi piccoli e 3 MultiMesh di erba (260 bassa,
  100 alta, 80 alta2). Verifica runtime: 268 nodi figli nel villaggio, conteggi ambiente confermati.
  Layout preesistente del villaggio non alterato (RNG separato, seed 1234 e 77).
- **Verifica sul pod** (Godot 4.8, 17/12/2026):
  - import OK; `check_godot_project.py`: 0 errori, 1 warning (`addons/gut/menu_manager.gd.uid` gia' noto)
  - `check_scripts_compile.gd`: 103 script esaminati, 0 rotti
  - Gut: tutti i test passati; test nativo: **PASS - 10 gruppi** (aggiunti SantuAntine e Losa al gruppo nuraghi)
  - smoke `village_demo` 120 frame: exit=0; screenshot: `SHOT_RESULT: 0`; screenshot zone in `C:\llm\out\zone_*.png`
  - APK: **108,8 MB** -> `Desktop\HistoriaKids-test-20261217-1554.apk`
- **Costi**: 2 run Rodin (Replicate, ~239 s GPU totali, pochi centesimi); pod Vast 66430654
  (Poland, RTX 4090, disco 60 GB, ~0,40 $/h) acceso dalle 15:24; Qwen 66394770 in pausa (0,0139 $/h).

---

### Aggiornamento 17/12/2026 (pomeriggio) - Capanna visitabile vicino a Santu Antine

- **Riferimenti forniti**: muro circolare in pietra a secco, tetto conico in paglia, pavimento in terra battuta, interno con fucina.
- **Generazione 3D**: 4 modelli con Rodin (Replicate) -> lavorati in Blender:
  - `capanna_visitabile/Muro_v01.glb`: muratura circolare ricavata dal modello Rodin e rimodellata:
    Ø esterno 7,0 m, Ø interno 5,8 m, altezza 2,4 m, spessore 0,6 m, varco di luce 1,2 m (~1,9 m di altezza);
  - `capanna_visitabile/Tetto_v01.glb`: tetto conico chiuso Ø 7,4 m, altezza 2,4 m, paglia con texture dal modello Rodin + 12 travi radiali, 2 anelli e tappo;
  - `capanna_visitabile/Pavimento_v01.glb`: pavimento Ø 5,8 m, bordo pietre ribassato per essere calpestabile;
  - `capanna_visitabile/Arredi_v01.glb`: banco da lavoro con utensili, mantice, cesto, sgabello (dal modello "Fucina nuragica"), riposizionati e appoggiati a terra.
  - Texture PBR ridotte a 1K (`ottimizza_glb.py`); dimensioni file: 4,07 + 0,68 + 4,82 + 4,33 MB.
- **Godot** (`village_demo.gd`): `_build_capanna_visitabile()` a **(-48, 0, 23)**, rotazione 135 gradi (ingresso verso Santu Antine/villaggio).
  Collisione ad anello con **24 settori** + architrave sopra la porta, varco libero; collisione cilindrica tetto per la telecamera;
  luce calda interna (OmniLight3D) per rendere visibile l'interno.
- **Test di visitabilita' in gioco** (Godot su pod, scena di controllo):
  - `HUT_FOUND: true`
  - `RAY_PASSAGGIO_LIBERO: true` (raggio attraverso la porta)
  - `MURO_COLPISCE: true collider=CapannaVisitabile`
  - `CAPSULA_NEL_VARCO_LIBERA: true n=0` (capsula giocatore 0,35 x 1,6 m)
  - screenshot: `C:\llm\out\capanna_zona.png`, `capanna_esterno.png`, `capanna_interno.png`
- **Verifica completa**: import OK; checker 0 errori / 1 warning (uid Gut); 103 script 0 rotti;
  Gut verde; test nativo **PASS - 11 gruppi** (nuovo gruppo capanna visitabile); smoke exit=0; screenshot SHOT_RESULT 0;
  **APK 122,8 MB** -> `Desktop\HistoriaKids-test-20261217-1631.apk`.
- **Nota**: 2 generazioni extra Replicate (forno e scaffale separati) rifiutate per credito insufficiente; non addebitate.

---

### Aggiornamento 17/12/2026 (sera) - Fucina, scaffale e nuraghi maestosi in blocchi di pietra

- **Nuraghe Santu Antine**: portato a **16,0 m** di altezza (23,48 x 24,09 m di ingombro, collisione 11,5 m);
  **Nuraghe Losa**: portato a **14,0 m** (26,83 x 21,31 m, collisione 12,5 m).
  Entrambi rimaterializzati con una **muratura a blocchi di pietra** (texture tileable + normal map ricavate
  dallo stile del Nuraghe 2, UV box-projection in Blender): file GLB da ~1,5 MB ciascuno.
  Aggiornati alberi fissi spostati piu' in fuori, aree di scatter ampliate (19-22 m), cespugli/arbusti/massi/sassi/erba aumentati.
- **Capanna visitabile** spostata a **(-42, 0, 25)** per lasciare spazio a Santu Antine piu' grande.
- **Forno-fucina** `capanna_visitabile/Forno_v01.glb`: cupola in blocchi di pietra con apertura ad arco,
  interno scuro e braci emissive, costruita in Blender (il primo tentativo Rodin era inutilizzabile).
- **Scaffale con vasi** `capanna_visitabile/Scaffale_v01.glb`: da Rodin (nuovo run riuscito), normalizzato a 1,55 m.
- **Fuoco acceso e animato**: `fiamma_fucina.gd` con sprite fiamma (`assets/textures/fx/fiamma.png`),
  CPUParticles3D additive, lingua centrale pulsante e OmniLight tremolante.
  Verifica runtime: `FUOCO_TROVATO: true`, `FUOCO_ANIMATO: true` (luce 1,49 -> 2,07).
- **Visitabilita' confermata**: `RAY_PASSAGGIO_LIBERO: true`, `CAPSULA_NEL_VARCO_LIBERA: true`, `MURO_COLPISCE: true`.
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 104 script 0 rotti; Gut verde;
  test nativo **PASS - 11 gruppi** (gruppo capanna con Forno e Scaffale); smoke exit=0; screenshot SHOT_RESULT 0;
  **APK 119,6 MB** -> `Desktop\HistoriaKids-test-20261217-1744.apk`.
- **Screenshot**: `C:\llm\out\capanna_interno.png` (fucina con fuoco e scaffale), `capanna_zona.png`,
  `zone_santu.png`, `zone_losa.png`, `zone_panoramica.png`.
- **Costi**: Replicate 2 run riusciti (,80) + 1 run forno Rodin inutilizzabile (,40) = ,20 in questa fase;
  pod Vast acceso dalle 15:24 (~0,40 $/h). Qwen in pausa (0,0139 $/h).

---

### Aggiornamento 19/12/2026 - Santu Antine e Losa: pietre del Nuraghe 2 e +30% dimensioni

- **Pietre e colore copiati dal Nuraghe 2**: texture ricavata direttamente dalla reference del Nuraghe 2
  (pietre tondeggianti bruno-oro con lichene), resa continua senza cuciture e applicata con UV box-projection
  in Blender + normal map derivata; stessa resa cromatica dei primi due nuraghi.
- **Dimensioni +30%** rispetto alla versione precedente:
  - Santu Antine: **20,8 m** di altezza, ingombro 30,52 x 31,32 m, collisione 14,5 m
  - Losa: **18,2 m** di altezza, ingombro 34,88 x 27,71 m, collisione 16,2 m
  - GLB: 2,49 MB e 2,52 MB (texture embedded).
- **Ambiente e capanna**: alberi fissi spostati piu' in fuori, aree di scatter ampliate (22-26 m),
  conteggi vegetazione/erba aumentati; capanna visitabile spostata a **(-42, 0, 29)** per non sovrapporsi al Santu Antine.
- **Verifica completa** (pod 66841142): checker 0 errori / 1 warning (uid Gut); 104 script 0 rotti; Gut verde;
  test nativo **PASS - 11 gruppi**; smoke exit=0; screenshot SHOT_RESULT 0;
  **APK 121,9 MB** -> `Desktop\HistoriaKids-test-20261219-2231.apk`.
  Screenshot aggiornati: `C:\llm\out\zone_santu.png`, `zone_losa.png`, `zone_panoramica.png`.

---

### Aggiornamento 19/12/2026 (notte) - Fabbro animato nella capanna e Tomba dei giganti

- **Fabbro** `Fabbro_v01.glb` (Rodin, 38k -> 25.500 tris, 1,30 m, texture 1K, 4,06 MB):
  rig a 20 ossa con `rig_umanoide.py`; nuove animazioni `idle` e `work` create con `anima_fabbro.py`
  (in `tools/`). Inserito nella capanna visitabile accanto al forno (forno ruotato a 35 gradi per lasciare
  spazio davanti al fuoco). Logica in `components/fabbro/fabbro.gd`: mentre il giocatore e' fuori lavora
  (animazione `work`), quando entra nel raggio interno della capanna (2,75 m) passa a `idle` e ruota verso il giocatore.
  Verifica runtime: `FABBRO_ANIM_INIZIO: work`, `FABBRO_ANIM_INGRESSO: idle`, `FABBRO_GUARDA_PLAYER_DOT: 1.0`.
- **Tomba dei giganti** `TombaGiganti_v01.glb` (Rodin -> `monumento_glb.py` + `ottimizza_glb.py`):
  34.672 tris, **4,5 m** di altezza, ingombro 12,94 x 17,87 m, raggio 8,93 m, texture 1K, 4,7 MB;
  validazione `ok: true` senza problemi; render di controllo guardato.
- **Posizioni lontane**: Losa spostata a **(54, 0, 50)**, tomba dei giganti a **(-52, 0, -54)** (rotazione 40 gradi):
  due zone distinte, lontane da nuraghi e capanne del villaggio e tra loro; il giocatore deve camminare per raggiungerle.
  Vegetazione dedicata attorno alla tomba (lecci, cespugli, arbusti, felci, fiori, massi, sassi, erba).
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 105 script 0 rotti; Gut verde;
  test nativo **PASS - 12 gruppi** (nuovo gruppo fabbro/tomba con controllo animazioni); smoke exit=0;
  screenshot SHOT_RESULT 0; **APK 130,4 MB** -> `Desktop\HistoriaKids-test-20261219-2304.apk`.
  Screenshot: `C:\llm\out\capanna_fabbro_lavora.png`, `capanna_fabbro_guarda.png`,
  `zona_losa_lontana.png`, `zona_tomba.png`, `zona_panoramica2.png`.
- **Costi**: Replicate 2 run Rodin (,80); pod Vast acceso (0,27 $/h).

---

### Aggiornamento 19/12/2026 (notte 2) - Nuraghi +20% e distanze +30% tra tutti i nuraghi

- **Santu Antine** e **Losa** ingranditi del **20%**:
  - Santu Antine: **24,96 m** (36,62 x 37,58 m), collisione 17,4 m
  - Losa: **21,84 m** (41,85 x 33,25 m), collisione 19,4 m
- **Tutte le distanze tra i quattro nuraghi +30%**: posizioni scalate di 1,3 rispetto al centro:
  - Nuraghe (0, -23.4), Nuraghe 2 (0, 44.2), Santu Antine (-62.4, 10.4), Losa (70.2, 65.0)
  - distanze: N1-N2 67,6 m; N1-Santu 71,0 m; N2-Santu 71,0 m; N2-Losa 73,2 m; N1-Losa 112,9 m; Santu-Losa 143,4 m
- **Terreno ampliato** a 240 x 240 m (collisione e texture prato riscalate), capanne del Nuraghe 1 spostate con esso,
  alberi fissi e scatter aggiornati per N2, Santu e Losa; capanna visitabile spostata a (-55, 33) vicino a Santu Antine.
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 105 script 0 rotti; Gut verde;
  test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot SHOT_RESULT 0;
  **APK 130,4 MB** -> `Desktop\HistoriaKids-test-20261219-2327.apk`.
  Screenshot: `C:\llm\out\zone_panoramica.png` (tutti i nuraghi distanziati), `zone_santu.png`,
  `zone_losa.png`, `zona_tomba.png`.

---

### Aggiornamento 20/12/2026 - Area remota sud-est: Nuraghe 12, Pozzo Su Tempiesu, Tomba 12

- **Nuraghe 12** `Nuraghe12_v01.glb` (Rodin -> Blender): 35.256 tris, **14,0 m**, 8,75 x 9,59 m,
  rimaterializzato con le stesse pietre/colore del Nuraghe 2 (tile 480x430 + normal map), 2,5 MB.
- **Sacro Pozzo Su Tempiesu** `PozzoTempiesu_v01.glb`: 37.092 tris, **4,5 m**, 4,33 x 8,64 m,
  raggio 4,32 m, texture 1K, 5,1 MB; validazione `ok: true`.
- **Tomba 12** `TombaGiganti2_v01.glb`: 33.326 tris, **4,5 m**, 11,65 x 17,69 m,
  raggio 8,85 m, texture 1K, 5,1 MB; validazione `ok: true`.
- **Posizionamento**: nuova area remota a **sud-est**, lontana da tutto il resto:
  Nuraghe 12 a **(62, -62)** rot -42; Pozzo Su Tempiesu a **(86, -78)** rot -45;
  Tomba 12 a **(42, -84)** rot -25. Nessun altro edificio nelle vicinanze; si raggiunge camminando dal villaggio.
- **Bosco e macchia fitta** attorno all'area (centro 62, -74): conteggi verificati in runtime:
  **42 lecci**, **44 cespugli**, **38 arbusti**, 28 felci, 34 fiori, **36 massi grandi**, **120 pietre piccole**,
  erba MultiMesh 1300 bassa + 480 alta + 340 alta2. Totale 342 alberi/cespugli/arbusti/pietre + 2120 ciuffi d'erba.
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 105 script 0 rotti; Gut verde;
  test nativo **PASS - 12 gruppi** (gruppo fabbro/tomba esteso ai 3 nuovi GLB); smoke exit=0;
  screenshot SHOT_RESULT 0; **APK 143,4 MB** -> `Desktop\HistoriaKids-test-20261220-0013.apk`.
  Screenshot: `C:\llm\out\remota_area.png`, `remota_nuraghe12.png`, `remota_pozzo.png`, `remota_tomba2.png`.
- **Costi**: Replicate 3 run Rodin = 1,20 $; pod Vast acceso (0,27 $/h).

---

### Aggiornamento 20/12/2026 (mattina) - Partenza nel bosco con sentiero e Pozzo Su Tempiesu +30%

- **Nuova partenza**: il giocatore inizia in mezzo al **bosco fitto** a **(0, 1, -88)** con visuale rivolta verso il sentiero/villaggio.
- **Bosco iniziale** attorno a (0, -82): 4 grandi lecci fissi che incorniciano la partenza + lecci, cespugli, arbusti,
  felci, fiori, massi e sassi (conteggio runtime: 42 lecci, 46 cespugli, 40 arbusti, 52 felci, 26 fiori, 130 sassi,
  massi visibili in scena) e **2.380 ciuffi d'erba** (1400 bassa + 560 alta + 420 alta2), con erba che evita il sentiero.
- **Sentiero di terra battuta**: mesh a nastro lungo ~110 m da (0,-99) alla piazza del villaggio (0,7),
  aggira le capanne del Nuraghe 1; texture procedurale `assets/textures/ground/dirt_path.png`;
  occupazione lungo il percorso per tenere liberi alberi/pietre/erba.
- **Pozzo Su Tempiesu ingrandito del 30%**: da 4,5 m a **5,85 m** (5,62 x 11,23 m), collisione 5,2 m.
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 105 script 0 rotti; Gut verde;
  test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot SHOT_RESULT 0;
  **APK 143,4 MB** -> `Desktop\HistoriaKids-test-20261220-0042.apk`.
  Screenshot: `C:\llm\out\start_bosco.png`, `bosco_dall_alto.png`, `uscita_bosco.png`, `pozzo_big.png`.
- **Costi**: nessun costo Replicate; pod Vast acceso (~0,15 $).

---

### Aggiornamento 20/12/2026 - Sacerdote al posto di Tani, Pozzo Santa Cristina e collisioni oggetti

- **Sacerdote nuragico** `Sacerdote_v01.glb` (Rodin -> Blender): 33.844 tris, **1,55 m**, texture 1K, 4,1 MB;
  sostituisce il segnaposto Tani: nuovo `resources/npcs/sacerdote.tres` (display_name "Sacerdote nuragico",
  character_model impostato, narrazione bronzetti mantenuta). Posa sorridente con mano alzata; quando il giocatore
  si avvicina entro 4,5 m si gira verso di lui e oscilla/agita le braccia in segno di saluto.
  Verifica runtime: `NPC_MODELLO: true`, `SACERDOTE_SALUTA: true`, `SACERDOTE_OSCILLA: true`.
- **Pozzo di Santa Cristina** `PozzoSantaCristina_v01.glb` (Rodin -> `monumento_glb.py` + `ottimizza_glb.py`):
  34.006 tris, **6,0 m** di altezza, 11,71 x 19,14 m, raggio 9,57 m, texture 1K, 4,5 MB; validazione `ok: true`.
  Posizionato a **(-34, 0, 34)** (rot 127) vicino alla capanna visitabile (-55, 33) e a Santu Antine; collisione 9,0 m.
- **Collisioni oggetti**: aggiunta collisione cilindrica alle istanze di alberi, massi, cespugli e arbusti
  (`_collisione_cerchio`) in tutte le zone (bosco iniziale, villaggio, nuraghi, tombe, area remota);
  sacerdote con collisione solida `CollisioneCorpo`. Verifica con raggi fisici: `ALBERO_BLOCCA: true`,
  `MASSO_BLOCCA: true`; sentiero ancora libero (occupazione del percorso). I sassolini/piante basse restano calpestabili.
  (I massi del bosco iniziale sono stati spostati prima del sottobosco per trovare spazio e ricevere collisione.)
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 105 script 0 rotti; Gut verde;
  test nativo **PASS - 12 gruppi** (gruppo modelli esteso a Sacerdote e Pozzo Santa Cristina); smoke exit=0;
  screenshot SHOT_RESULT 0; **APK 152,1 MB** -> `Desktop\HistoriaKids-test-20261220-0135.apk`.
  Screenshot: `C:\llm\out\sacerdote_saluta.png`, `pozzo_sc_e_capanna.png`, `pozzo_santa_cristina.png`.
- **Costi**: Replicate 2 run Rodin = 0,80 $; pod Vast acceso (0,27 $/h).

---

### Aggiornamento 20/12/2026 - Nuovi alberi: Pino, Quercia, Ulivo nel paesaggio

- **Fonti**: modelli Poly Haven CC0 (come il Leccio esistente):
  - **Pino** da `pine_tree_01` (variante b)
  - **Quercia** da `island_tree_01`
  - **Ulivo** da `island_tree_03`
  (I 3 modelli Rodin dai riferimenti dello Studio erano inutilizzabili - chiome a blocchi - e NON sono stati inseriti.)
- **Ottimizzazione per mobile**: ciascun albero e' stato renderizzato in Blender come immagine RGBA trasparente 1024x1024
  e trasformato in un **billboard 3D a pannello singolo** (`Pino_v01.glb` 0,73 MB, `Quercia_v01.glb` 1,4 MB,
  `Ulivo_v01.glb` 1,16 MB; 2 triangoli per albero, `BILLBOARD_FIXED_Y` + `ALPHA_SCISSOR`, non illuminato perche'
  luce/ombre sono nel render). Dimensioni: Pino 9 m, Quercia 9,5 m, Ulivo 5,5 m.
- **Inserimento**: 8 pini, 6 querce, 6 ulivi (20 alberi) distribuiti tra bosco iniziale, area remota e campagna,
  con collisione cilindrica sul tronco. Conteggi verificati in runtime: `ALBERI_COUNTS: {Pino: 8, Quercia: 6, Ulivo: 6}`.
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 105 script 0 rotti; Gut verde;
  test nativo **PASS - 12 gruppi** (controllo esistenza GLB ambiente esteso); smoke exit=0; screenshot SHOT_RESULT 0;
  **APK 155,2 MB** -> `Desktop\HistoriaKids-test-20261220-1400.apk`.
  Screenshot: `C:\llm\out\albero_pino.png`, `albero_quercia.png`, `albero_ulivo.png`.
- **Costi**: Replicate 4 run Rodin = 1,60 $ (3 alberi + 1 uliveto partito per errore, output scartati);
  pod Vast acceso (0,377 $/h).

---

### Aggiornamento 20/12/2026 - Interno visitabile del Pozzo Santa Cristina con acqua animata

- **Ingresso**: apertura nel terreno a sud del pozzo (lato villaggio), soglia in pietra, **15 gradini** che scendono
  da 0 a -4,4 m; collisione a rampa liscia (discesa/risalita senza gradini fisici) e muri laterali solidi.
- **Camera a tholos** sotto il pozzo: muratura circolare diametro 8 m in blocchi di pietra calda, cupola con **oculo**
  luminoso e luce direzionata, luci calde; altezza 2,2 m + cupola.
- **Vasca circolare** diametro 4 m con bordo in pietra, parete interna bagnata, fondo con sassolini e **acqua animata**
  (`worlds/village/acqua_pozzo.gdshader`): onde stratificate, riflesso di Fresnel, trasparenza al centro,
  tinta turchese, luccichii e movimento continuo.
- **Script**: `worlds/village/pozzo_interno.gd` (geometria con SurfaceTool, collider, luci), integrato in
  `village_demo.gd` (`POZZO_INTERNO`, foro nel prato con 4 lastre di collisione, `PozzoInterno` come figlio).
- **Telecamera**: il modello del giocatore viene nascosto quando la SpringArm si avvicina troppo (<1,05 m)
  negli spazi stretti (`player.gd`), per non coprire la vista.
- **Test reale con controller**: discesa `(-34, 0, 20.4) -> (-34, -4.40, 31.6)` (bloccato dal bordo vasca),
  giro attorno alla vasca `(-37.25, -4.40, 32.31)`, risalita `(-33.27, 0, 18.1)`, sempre `on_floor=true`.
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 106 script 0 rotti; Gut verde;
  test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot SHOT_RESULT 0;
  **APK 155,4 MB** -> `Desktop\HistoriaKids-test-20261220-1459.apk`.
  Screenshot: `C:\llm\out\interno_camera.png`, `interno_vasca.png`, `interno_scala.png`,
  `interno_ingresso.png`, `player_interno.png`, `player_interno2.png`.
- **Costi**: nessun costo Replicate; ~0,32 $ Vast per questa fase (pod acceso 0,377 $/h). Pod messo in pausa.

---

### Aggiornamento 20/12/2026 - Revisione interno Pozzo Santa Cristina (ingresso frontale, pietra fedele, telecamera confinata)

Sostituisce la versione precedente dell'interno (che aveva l'ingresso sbagliato sul retro).
- **Ingresso frontale**: si entra dal portale della casa-vestibolo (+Z locale, 127 gradi nel mondo), attraverso il varco del recinto ovale e il portale trapezoidale; una scala di 16 gradini in pietra scende dall'interno del portale fino a -4,4 m nella camera tholos sotto la torre. Eliminato il foro sul retro nel prato: ora il prato ha solo il foro ruotato del vano scala (trimesh con triangoli d'angolo) e collisioni dedicate per recinto, pilastri, muri casa, portale (passaggio 1,24 m), torre, muri scala, rampa e vasca.
- **Modello GLB**: ripulito `PozzoSantaCristina_v01.glb` dai triangoli finti interni (pavimento, scaletta, setti): 34.006 -> 31.133 triangoli; facciata, tetto, torre e recinto invariati.
- **Fedelta' alle immagini di riferimento**: nuova pietra rustica a grandi blocchi caldi (ocra/marrone), cupola a corbelle con oculo, raggio di luce additivo (`raggio_pozzo.gdshader`), cornice in lastre attorno alla vasca, gradini in pietra, fondo con sassi arrotondati, acqua turchese/verde trasparente al centro con onde e riflessi (`acqua_pozzo.gdshader`). Sistemati i normals delle facce (prima i muri risultavano verde/blu).
- **Telecamera**: muri del vano scala alzati fino a 2,75 m + soletta di copertura e chiusura sopra l'apertura della camera; `PozzoInterno` espone `contiene_player`/`limita_camera` e `player.gd` confina la telecamera all'interno di camera/scala, accorcia la SpringArm a 1,45 m e nasconde il modello solo se la camera e' a meno di 0,55 m. Nessuna vista sull'esterno.
- **Test con controller reale** (coordinate locali del pozzo): ingresso da `(0, 0, 11.6)` -> scala `(0, -1.70, 2.41)` (camera dentro il vano `y=-0.04`) -> camera tholos `(0, -4.40, -1.68)` fermo al bordo vasca -> giro attorno alla vasca `(2.33, -4.40, -2.85)` con camera dentro il pozzo -> risalita `(0, -0.13, 4.31)` sul pianerottolo alto, sempre `on_floor=true`.
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 106 script 0 rotti; Gut verde; test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot SHOT_RESULT 0; **APK 156,3 MB** -> `Desktop\HistoriaKids-test-20261220-1953.apk`.
  Screenshot: `C:\llm\out\pozzo_est_ingresso.png`, `pozzo_est_portale.png`, `pozzo_int_camera.png`, `pozzo_int_scala.png`, `pozzo_int_vasca.png`, `pozzo_player_scala.png`, `pozzo_player_camera.png`, `pozzo_player_giro.png`.
- **Infrastruttura**: nuovo pod **66993809** (Romania, RTX 4090, 0,256 $/h); vecchio pod 66944379 distrutto su richiesta esplicita dell'utente (non ripartiva per `resources_unavailable`).
- **Costi**: nessun costo Replicate; ~0,14 $ Vast per questa fase (credito 2,22 -> 2,08 $).

---

### Aggiornamento 20/12/2026 - Correzioni interno Pozzo Santa Cristina (uscita, pietra dei nuraghi, orientamento e telecamera)

- **Uscita sbloccata**: rimosso il collider rialzato della soglia (creava uno spigolo a 3 cm che bloccava la capsula in salita); la rampa si innesta direttamente sul prato a quota 0. Aggiunto `floor_max_angle` a 50 gradi sul player. Test reale: risalita da `(0, -4.38, -1.55)` fino a uscire sul prato (`z` locale 26.2, `on_floor=true`).
- **Pietre come i nuraghi**: sostituite le vecchie texture procedurali con `assets/textures/well/pietra_nuraghe.png` e `pietra_nuraghe_normal.png` estratte da `SantuAntine_v01.glb` (`tile_stone_big`, la stessa pietra di Santu Antine/Losa/Nuraghe12, con lo stesso colore e lichene/muschio). Usata su muri camera, cupola, pavimento, cornice, gradini, muri scala e soglia. Rimosse `stone_calda.png` e `stone_calda_normal.png`.
- **Telecamera e personaggio**: eliminato il clamp forzato con `look_at` che bloccava la rotazione della visuale; ora la SpringArm (2,35 m all'interno) collide con la cupola (trimesh) e con soffitto/chiusura del vano scala, quindi resta dentro il pozzo ma mouse/touch ruotano liberamente la visuale e il personaggio si orienta col movimento. Verifica: ruotando la visuale di 140 gradi il personaggio si muove e guarda nella direzione di marcia (`vis_dot_move=1.0`), telecamera sempre dentro (`dentro=true` in scala, camera e giro).
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 106 script 0 rotti; Gut verde; test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot SHOT_RESULT 0; **APK 156,3 MB** -> `Desktop\HistoriaKids-test-20261220-2026.apk`.
  Screenshot: `C:\llm\out\pozzo_est_ingresso.png`, `pozzo_est_portale.png`, `pozzo_int_camera.png`, `pozzo_int_scala.png`, `pozzo_int_vasca.png`, `pozzo_player_scala.png`, `pozzo_player_camera.png`, `pozzo_player_giro.png`, `pozzo_player_uscita.png`.
- **Costi**: nessun costo Replicate; ~0,15 $ Vast per questa fase (credito 2,08 -> 1,93 $).

---

### Aggiornamento 20/12/2026 - Nuraghe ingranditi + montagne e fiumi attorno al perimetro

- **Nuraghe ingranditi**: Nuraghe 1, Nuraghe 2 e Nuraghe 12 **+30%** (`NURAGHE_SCALA = 1.30`); Santu Antine e Losa **+40%** (`NURAGHE_SCALA_GRANDE = 1.40`). Scala applicata a modello, collisione cilindrica e occupazione. Riposizionati per evitare sovrapposizioni: capanna visitabile `(-55,33) -> (-44,46)`, 3 capanne vicino al Nuraghe 1, anello capanne attorno al Nuraghe 2 (10 -> 12,6 m), lecci fissi attorno a Santu Antine e Losa; estese erba e macchia attorno ai complessi (estensione 42 m).
- **Prato esteso**: suolo portato da 240x240 a 720x720 m (`GROUND_HALF = 360`) con stessa texture erba e collisione trimesh, per ospitare fiumi e montagne.
- **Montagne fotorealistiche**: trovate foto reali nei archivi del PC (Monte Pulchiana, colline del Lago Omodeo), ritagliate con sfondo trasparente e salvate in `assets/textures/landscape/`: `montagna_picco.png`, `montagna_crinale_fb.png`, `montagna_crinale_in.png`. Nuovo script `worlds/village/ambiente_esteso.gd` + shader `montagna_sfondo.gdshader`: 36 quinte curve fotografiche su due file (raggi 266-332 m) con contrasto, colore, foschia atmosferica e fusione laterale morbida.
- **Fiumi**: fiume ad anello a rettangolo arrotondato con meandri attorno all'area giocabile (~152 m) + 2 affluenti (est e ovest), shader `fiume.gdshader` (onde in scorrimento, Fresnel, schiuma leggera sulle rive), sponde in terra/ghiaia con profilo a 4 fasce, sassi, massi, felci, cespugli, arbusti e alberi billboard lungo le rive. Barriera invisibile sul corso su layer 2 (`player.collision_mask = 3`) per non camminare nell'acqua senza disturbare la telecamera.
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 107 script 0 rotti; Gut verde; test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot SHOT_RESULT 0; **APK 158,1 MB** -> `Desktop\HistoriaKids-test-20261220-2126.apk`.
  Screenshot: `C:\llm\out\amb_alto.png`, `amb_nord.png`, `amb_est.png`, `amb_ovest.png`, `amb_sud.png`, `amb_fiume_nord.png`, `amb_fiume_angolo.png`, `amb_santu.png`, `amb_losa.png`, `amb_nuraghe1.png`, `amb_nuraghe2.png`.
- **Costi**: nessun costo Replicate; ~0,30 \$ Vast stimati per questa fase (pod 66993809, 0,256 \$/h; credito ricaricato dall'utente a 6,66 \$).

---

### Aggiornamento 20/12/2026 - Cielo dinamico, ciclo giorno/notte, uccelli, aquile, stella cadente e falò

- **Cielo** (`worlds/village/cielo.gdshader`): shader sky con gradiente dinamico giorno/tramonto/notte, sole con alone, **nuvole procedurali** di varie forme (fbm con domain warp, movimento e ombreggiatura), **luna piena** con mari e alone, **campo stellato** con scintillio, **stella cadente** all'orizzonte (scia continua) ogni 2 minuti durante la notte.
- **Ciclo giorno/notte** (`worlds/village/ciclo_giorno_notte.gd`): 5 minuti di giorno (con alba rapida di 4 s al riavvio), 2 minuti di tramonto in cui la luce scende, 5 minuti di notte, ciclo infinito di 720 s. Gestisce sole direzionale, luce lunare bluastra (0,95 di energia), ambiente/nebbia, uniform del cielo, quinte montuose scurite di notte, falò, uccelli e timer della stella cadente. Metodi di servizio `imposta_tempo(t)` e `forza_stella_cadente(az)` per i test.
- **Uccelli** (`worlds/village/uccelli.gd` + `uccello.gdshader`): 3 stormi in formazione (11+9+7 uccelli), 10 uccelli singoli a varie altezze e zone, **2 aquile** che volteggiano in alto in zone diverse (39 istanze in 5 MultiMesh, ali animate nel vertex shader); di notte si ritirano. Gli alberi billboard vengono oscurati dal ciclo (niente più chiome luminose di notte).
- **Falò** (`worlds/village/falo_nuragico.gd`): 7 falò di legna con cerchio di pietre (piazza, bosco iniziale, Nuraghe 2, capanna/Santu Antine, zona Losa, area remota SE, tomba SW): spenti di giorno (solo legna e pietre), accesi di notte con fiamma animata e luce calda tremolante (raggio 13,5 m), collisione dedicata e occupazione per la vegetazione.
- **Verifica completa**: checker 0 errori / 1 warning (uid Gut); 110 script 0 rotti; Gut verde; test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot SHOT_RESULT 0; **APK 158,1 MB** -> `Desktop\HistoriaKids-test-20261220-2226.apk`.
  Screenshot: `C:\llm\out\ciclo_giorno_villaggio.png`, `ciclo_giorno_cielo.png`, `ciclo_giorno_aquila.png`, `ciclo_giorno_falo.png`, `ciclo_tramonto_villaggio.png`, `ciclo_notte_villaggio.png`, `ciclo_notte_falo.png`, `ciclo_notte_luna.png`, `ciclo_notte_stella.png`.
- **Costi**: nessun costo Replicate; ~0,27 \$ Vast per questa fase (credito 6,66 -> 6,39 \$).

---

### Aggiornamento 21/12/2026 - Spiaggia, mare, fenicotteri, boschi con ponti e Monte Pulchiana visitabile

- **Spiaggia e mare a sud** (`worlds/village/spiaggia.gd`, `mare.gdshader`, `laguna.gdshader`): spiaggia sabbiosa con duna (profilo 0 -> 0,16 m -> riva), collisione trimesh dedicata, scogliera e massi di granito rosato, spiaggia estesa su tutto il lato sud; mare con shader (turchese vicino a riva, blu profondo al largo, onde animate, schiuma leggera, riflesso del cielo, adattamento giorno/notte) esteso fino a 640 m di larghezza e 900 m di profondita'; il prato si ferma esattamente all'inizio della spiaggia (fascia costiera a griglia) per evitare sovrapposizioni; il settore sud delle quinte montuose e' aperto sull'orizzonte marino.
- **Lagune e fenicotteri** (`fenicotteri.gd`, `fenicottero.gdshader`): due lagune costiere dietro il cordone dunoso (con canneto e bordo sabbioso), 6 fenicotteri a terra e 4 in volo con ali animate, colori rosa/bianco/nero, adattati al ciclo giorno/notte.
- **Vegetazione costiera**: 1100 ciuffi d'erba delle dune, 340 canne delle lagune, 26 alberi costieri (pini, ulivi, querce), 64 tra cespugli, arbusti, felci e fiori marini, tutti posizionati sulla quota della sabbia o del prato.
- **Sentieri nel bosco e ponti di legno** (`territorio_extra.gd`, `ambiente_esteso.gd`): due sentieri (verso la spiaggia a sud e verso il Monte Pulchiana a est) con boschi molto fitti ai lati, sottobosco e cartelli in legno; due ponti di legno con assi, spallette, ringhiere e rampe; la barriera invisibile del fiume lascia un varco ampio attorno a ciascun ponte, con barriere laterali invisibili. Test reale con controller: attraversamento del ponte sud da `(37.4, -133.1)` fino a `(48.0, 0.0, -183.2)` oltre l'uscita `(43.38, -161.41)`, quota massima sul ponte 0,9 m, sempre `on_floor=true`.
- **Monte Pulchiana visitabile** (`worlds/village/monte_visitabile.gd`, `monte_terreno.gdshader`): cupola di granito alta 64 m con raggio 78 m, mesh 120x36 con collisione trimesh; sentiero a spirale di 112 punti (1,35 giri) scavato nel terreno fino alla vetta con ometto di pietre; **pendenza massima 18,7 gradi**; camminata di prova sul sentiero a meta' salita (+2,0 m, `on_floor=true`); massi e affioramenti di granito con geometry e normali morbide, cespugli, arbusti, felci, fiori e alberi sui pendii dolci; shader con texture fotografiche del prato e del granito, macchia e roccia nuda per pendenza/quota; quinte montuose e vegetazione esistenti evitano l'area del monte.
- **Texture**: sostituite le texture procedurali con PBR Poly Haven CC0 (`sand_01` per la sabbia, `rock_boulder_dry` per il granito) in `assets/textures/spiaggia/` (albedo, normal, roughness), registrate in `THIRD_PARTY_LICENSES.md`.
- **Correzioni tecniche**: verso dei triangoli (winding) corretto per sabbia, mare, lagune, rocce e terreno del monte (prima erano back-facing o dentro-out); rimosso lo z-fighting mare/prato; barriera del fiume con varco ampio 3 indici per i ponti; risolto il blocco del giocatore sulla rampa del ponte sud.
- **Verifica completa**: import senza errori; checker progetto **0 errori / 1 warning** (uid Gut); **114 script 0 rotti**; Gut verde; test nativo **PASS - 12 gruppi**; smoke `village_demo` exit=0; screenshot `SHOT_RESULT: 0`; **APK 164,6 MB** -> `Desktop\HistoriaKids-test-20261221-0053.apk`.
  Screenshot di verifica: `C:\llm\out\extra_alto_sud.png`, `extra_alto_est.png`, `extra_spiaggia.png`, `extra_spiaggia_rocce.png`, `extra_laguna1.png`, `extra_laguna2.png`, `extra_fenicotteri_volo.png`, `extra_bosco_sentiero.png`, `extra_ponte_sud.png`, `extra_ponte_sud_alto.png`, `extra_bosco_monte.png`, `extra_ponte_est.png`, `extra_monte_lontano.png`, `extra_monte_sentiero.png`, `extra_monte_pendici.png`, `extra_veduta_ovest.png`, `extra_veduta_dalla_vetta.png`.
- **Costi**: nessun costo Replicate; **~0,33 $ Vast** misurati per questa fase (credito 6,06 -> 5,73 $, pod 66993809 a 0,256 $/h). Pod 66993809 distrutto su richiesta esplicita dell'utente a fine verifica; istanze residue 0.
---

### Aggiornamento 21/12/2026 - Correzione piedi sul sentiero, vegetazione fitta e Domus de Janas sul Monte Pulchiana

- **Bug piedi/gambe che sprofondano sul sentiero**: il sentiero visivo di `monte_visitabile.gd` ora viene costruito con 4 colonne per segmento campionando l'altezza esatta della mesh/collisione del terreno (`_altezza_rete`, interpolazione lineare sui triangoli della griglia 120x36) con offset di soli 2,6 cm, invece dei +17 cm che lo facevano galleggiare sopra la collisione. Verifica reale: `PLAYER_SENTIERO: y=13.96988, mesh_h=13.96, floor=true`; camminata sul sentiero `+1.55 m`, `floor=true`; pendenza massima del sentiero sempre **18,7 gradi**. Screenshot ravvicinato `C:\llm\out\domus\sentiero_piedi.png` con gambe e scarpe appoggiate sulla terra battuta.
- **Vegetazione fitta sul monte e lungo il sentiero**: 130 pini, 58 querce, 48 ulivi (billboard, con 4 alberi dedicati attorno alla domus iniziale), 95 cespugli, 80 arbusti, 60 felci e 85 fiori 3D esistenti distribuiti con prevalenza lungo il percorso; prato in MultiMesh con 5.200 ciuffi bassi, 2.600 alti e 1.500 dorati; 920 mazzetti di fiori colorati in 4 MultiMesh (bianchi 260, gialli 250, rosa 230, rossi 180) per migliaia di fiori visibili. Tutta la vegetazione evita sentiero, rocce, domus e pendii ripidi ed e' posizionata sull'altezza esatta della mesh del terreno.
- **Domus de Janas lungo il percorso** (`worlds/village/domus_de_janas.gd`, procedurale, ispirate alle 5 foto in `Desktop\HistoriaKids-3D\1-IMMAGINI`):
  - **«domus all'inizio»** (t=0, prima del sentiero): masso tondeggiante con portello ad arco, camera visitabile, massi e querce attorno;
  - **«domus in basso»** (t=0,058): fronte roccioso largo con nicchie ovali, nicchia rettangolare e grande portale incorniciato visitabile;
  - **«domus dopo 20 secondi di percorso»** (t=0,118, ~72 m a 3,6 m/s): parete di granito rosastro con portale quadrato, cornice e architrave in pietra, camera visitabile;
  - **«domus dopo 40 secondi di percorso»** (t=0,250, ~144 m): lungo masso muschioso con 4 celle (ovale, due finestrelle e portale) con luci calde interne;
  - **«domus in alto nella roccia»** (t=0,680): parete verticale con portello ad arco sopraelevato, cornice e mensola, visibile dal sentiero.
  - Ogni domus ha facciata in pietra con aperture passanti, camere interne, collisioni dedicate (facciata, camere, corpo roccioso), piazzole pianeggianti ricavate nel terreno senza deformare il sentiero, muschio e dettagli in pietra. Verifica ingresso/uscita con controller su tutte e 4 le domus visitabili: inizio `dentro=2.15 uscita=-4.45`, basso `dentro=2.05 uscita=-4.55`, venti `dentro=2.30 uscita=-4.30`, quaranta `dentro=2.30 uscita=-4.22`, sempre `floor=true`.
- **Verifica completa**: import senza errori; checker progetto **0 errori / 1 warning** (uid Gut) su 454 file; **115 script 0 rotti**; Gut verde; test nativo **PASS - 12 gruppi**; smoke `village_demo` exit=0; screenshot `SHOT_RESULT: 0`; **APK 164,7 MB** -> `Desktop\HistoriaKids-test-20261221-1110.apk`.
  Screenshot Domus e sentiero: `C:\llm\out\domus\domus_panoramica.png`, `domus_sentiero_basso.png`, `domus_sentiero_alto.png`, `domus_inizio.png`, `domus_inizio_b.png`, `domus_basso.png`, `domus_basso_b.png`, `domus_venti.png`, `domus_venti_b.png`, `domus_quaranta.png`, `domus_quaranta_b.png`, `domus_alto.png`, `domus_alto_b.png`, `sentiero_piedi.png`.
- **Costi**: nessun costo Replicate; **~0,29 $ Vast** per questa fase (credito 5,71 -> 5,42 $, pod 67100405 a 0,256 $/h, ancora acceso).
---

### Aggiornamento 21/12/2026 - Alberi rimossi dai ponti e Domus de Janas 3D fedeli alle immagini

- **Albero in mezzo ai due ponti**: causa individuata nella vegetazione delle rive e nei boschi lungo i sentieri, che poteva crescere sull'asse dei ponti e sulle rampe. Aggiunto in `ambiente_esteso.gd` il filtro `_vicino_ponte()` (esclude alberi, cespugli, felci, arbusti, massi e sassi dal corridoio di entrambi i ponti, impalcato + rampe + accessi fino a ~18 m oltre le rampe) e in `territorio_extra.gd` `_vicino_ponti()` per i boschi lungo i sentieri. Spostati anche i 2 alberi decorativi della domus iniziale che finivano vicino all'uscita del ponte est. Verifica automatica e screenshot: `PONTE 0: alberi_sul_ponte=0`, `PONTE 1: alberi_sul_ponte=0`, impalcati e rampe liberi in `ver_ponte_sud.png`, `ver_ponte_sud2.png`, `ver_ponte_est.png`, `ver_ponte_est2.png`.
- **3 Domus de Janas 3D create dalle immagini in `1-IMMAGINI`** e sistemate in Blender con `prep_domus_glb.py` / `clean_domus2h.py` (scala, base a terra, centratura, riduzione texture a 1024, decimazione, pulizia lastra di fondo):
  - `assets/models/domus/DomusNuragica.glb` (da *Tomba nuragica nella luce mediterranea-1*): generata con **Hyper3D Rodin Gen-2**, 32.014 triangoli, 8,09 × 4,20 × 1,97 m, 4,55 MB; corretta in Blender la texture bianca della sommità con granito/lichene/muschio; aggiunto fondo scuro interno dietro la facciata incassata per rendere scure le tre aperture passanti.
  - `assets/models/domus/DomusDelleFate.glb` (da *Tomba delle Fate al Tramonto-3*): Rodin Gen-2, 34.689 triangoli, 8,58 × 2,50 × 3,83 m, 4,88 MB.
  - `assets/models/domus/DomusNecropoli.glb` (da *Domus de janas nella roccia mediterranea-2*): dopo due tentativi Rodin che modellavano solo il portale centrale, generata con **Tencent Hunyuan 3D 3.1** (PBR, 60k facce, 4096 px); in Blender rimossi lastra di fondo e piano di terra, texture 1024, 45.225 triangoli, 8,33 × 3,00 × 8,56 m, 4,80 MB.
- **Integrazione nel Monte Pulchiana**: `monte_visitabile.gd` ora usa i 3 modelli GLB lungo il sentiero (inizio sentiero, ~20 s, ~40 s) con piazzole pianeggianti, collisioni scatolari, fondo scuro per le aperture passanti e occupazione per la vegetazione; rimosso `worlds/village/domus_de_janas.gd` procedurale. Verifiche: 3 domus istanziate, pendenza sentiero **18,7°**, camminata sentiero `+1,55 m, floor=true`, piedi appoggiati sulla mesh (`PLAYER_SENTIERO y=13.96988 mesh_h=13.96 floor=true`), avvicinamento alla necropoli con collisione `floor=true`.
- **Verifica completa**: import senza errori; checker progetto **0 errori / 1 warning** (uid Gut) su 464 file; **114 script 0 rotti**; Gut verde; test nativo **PASS - 12 gruppi**; smoke `village_demo` exit=0; screenshot `SHOT_RESULT: 0`; **APK 178,7 MB** -> `Desktop\HistoriaKids-test-20261221-1412.apk`.
  Screenshot di verifica: `C:\llm\out\ver\ver_ponte_sud.png`, `ver_ponte_sud2.png`, `ver_ponte_est.png`, `ver_ponte_est2.png`, `ver_domus_inizio.png`, `ver_domus_inizio_b.png`, `ver_domus_fate.png`, `ver_domus_fate_b.png`, `ver_domus_necropoli.png`, `ver_domus_necropoli_b.png`, `ver_monte.png`, `ver_sentiero_piedi.png`, piu' `C:\llm\out\d1_fix.png`.
- **Costi**: Replicate **2,50 $** (5 run Rodin × 0,40 $ + 1 run Hunyuan 3D 3.1 × 0,50 $); Vast **~1,09 $** (credito 5,71 -> 4,62 $, pod 67100405 acceso).
---

### Aggiornamento 21/12/2026 - Domus de Janas inglobate nella roccia del monte e colori allineati

- **Prima domus (Tomba nuragica)**: non e' piu' un masso isolato sul prato all'inizio del percorso. Spostata dentro il versante del monte a t=0,055 (~38 m dal trailhead) con piazzola orientata, massa rocciosa (`MassoRetro`) dietro la facciata e massi di raccordo ai lati; rimossi il grande pannello nero e il vecchio posizionamento fuori dal monte. Il fondo scuro delle aperture passanti ora e' una superficie in pietra scura (`_mat_tappo` con texture roccia) nascosta dietro la facciata incassata.
- **Inglobamento di tutte e 3 le domus**: piazzola di scavo orientata (lastrico solo davanti/attorno alla facciata, il terreno risale subito dietro e ai lati, blend 1,5 m), massi di raccordo laterali e posteriori con lo stesso shader/roccia del Monte Pulchiana (`_mat_roccia`), collisioni dedicate. Le domus ora emergono dalla parete rocciosa invece di essere appoggiate sul prato.
- **Colori allineati alla montagna**: disattivato il lucido metallico dei materiali PBR importati (metallic=0, roughness_texture rimossa, roughness 0,96, specular 0,16) e ricolorite in Blender le texture diffuse delle 3 domus (desaturazione 55%, tinte granito rosato/ocra) per avvicinarle alla roccia del monte; tinte alcolore per tipo in `monte_visitabile.gd`. Verifica visiva: `C:\llm\out\ver2\ver2_domus_inizio.png`, `ver2_domus_fate.png`, `ver2_domus_necropoli.png`, `ver2_domus_necropoli_b.png`.
- **Controlli**: `DOMUS_COUNT: 3`, pendenza sentiero **18,7 gradi**, `PONTE 0/1 alberi_sul_ponte=0`, `PLAYER_SENTIERO mesh_h=13.96 y=13.96 floor=true`.
- **Verifica completa**: import senza errori; checker **0 errori / 1 warning** (uid Gut) su 464 file; **114 script 0 rotti**; Gut verde; test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot `SHOT_RESULT: 0`; **APK 178,0 MB** -> `Desktop\HistoriaKids-test-20261221-1501.apk`.
- **Costi**: nessun nuovo costo Replicate; **~0,22 $ Vast** per questa correzione (credito 4,62 -> 4,40 $; pod 67100405 acceso).
---

### Aggiornamento 21/12/2026 - Interno della seconda Domus de Janas e ingresso strisciando

- **Ambiente interno** (`worlds/village/domus_interno.gd`): camera sepolcrale scolpita ricostruita dalla foto `Camera sepolcrale di pietra scolpita-1.png`: sala rettangolare in pietra ocra/rossastra con zoccolo scuro e fasce orizzontali, pilastro centrale con base/capitello/fascia macchiata, soffitto a travi con pannelli dipinti rossi/ocra/scuri, falsa porta sulla parete di fondo a tre cornici concentriche con nicchia scura, falsa porta incorniciata sulla parete destra con soglia e pannello, nicchia alta a destra nello spessore del muro, banco in pietra a sinistra, pavimento con bacino circolare a gradoni concentrici e pozzetto centrale scuro, luci calde e guscio esterno spesso che blocca la luce solare.
- **Ingresso/uscita strisciando**: aggiunto lo stato `crawling` in `player/controller/player.gd` (capsula abbassata a 0,76 m, modello sdraiato a terra, camera bassa, velocita' 1,25 m/s, niente salto). Nella seconda tomba (Tomba delle Fate) avvicinandosi al portello rettangolare a destra il giocatore si sdraia, striscia dentro un tunnel basso e nella sala si rialza; per uscire si risdraia all'imbocco del tunnel, striscia fuori e si rialza all'esterno. Il tunnel e' collegato all'ambiente interno collocato sotto il monte (`monte_visitabile.gd`).
- **Test automatici**: `FASE1_SDAIATO_ESTERNO crawling=true`; `FASE2_DENTRO_TUNNEL local=(-2.30, 0.00, 5.19) crawling=true`; `FASE3_SALA entrato=true local=(-2.30, 0.00, 2.68) crawling=false floor=true`; `FASE4_USCITA uscito=true crawling=false`. Screenshot: `C:\llm\out\int\int_sala.png`, `int_sala_2.png`, `int_sala_3.png`, `int_bacino.png`, `int_player_cam.png`, `int_est_crawl.png`, `int_tunnel_crawl.png`.
- **Verifica completa**: import senza errori; checker **0 errori / 1 warning** (uid Gut) su 466 file; **115 script 0 rotti**; Gut verde; test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot `SHOT_RESULT: 0`; **APK 178,1 MB** -> `Desktop\HistoriaKids-test-20261221-1633.apk`.
- **Costi**: nessun costo Replicate; **~0,14 $ Vast** per questa fase (credito 4,13 -> 3,99 $; pod 67100405 acceso).
---

### Aggiornamento 21/12/2026 - Prima persona nella camera sepolcrale, simboli in rilievo e travi rosse/nere

- **Prima persona nell'interno**: in `player.gd` aggiunto `prima_persona` con `imposta_prima_persona()`: entrando nel tunnel/sala il modello del giocatore viene nascosto, la SpringArm si azzera (camera all'altezza occhi 1,52 m, 0,44 m strisciando), mouse/touch ruotano liberamente la visuale e non si vedono piu' pareti esterne/pixel del gioco. Uscendo si torna automaticamente alla terza persona col modello visibile. Test: `FASE2_TUNNEL prima_persona=true visual=false`, `FASE3_SALA prima_persona=true visual=false floor=true`, `FASE4_USCITA prima_persona=false visual=true`.
- **Simboli ad alto rilievo** (`domus_interno.gd`): nuovi motivi scolpiti con sporgenza 7-7,5 cm ispirati alle immagini fornite: spirali concentriche, segno a X con estremita' ricurve, fregio a doppio semicerchio/occhi con coppelle e fascia, distribuiti su parete sinistra, fondo, destra e parete d'ingresso.
- **Travi del soffitto**: alternate **rosse e nere** (rosso ossido / nero carbone) su travi longitudinali e trasversali, cornice perimetrale nera; pannelli dipinti mantenuti.
- **Screenshot in prima persona**: `C:\llm\out\fp\fp_sala.png`, `fp_soffitto.png`, `fp_parete_sx.png`, `fp_parete_dx.png`.
- **Verifica completa**: import senza errori; checker **0 errori / 1 warning** (uid Gut) su 466 file; **115 script 0 rotti**; Gut verde; test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot `SHOT_RESULT: 0`; **APK 178,1 MB** -> `Desktop\HistoriaKids-test-20261221-1721.apk`.
- **Costi**: nessun costo Replicate; **~0,22 $ Vast** (credito 3,99 -> 3,77 $; pod 67100405 acceso).
### Aggiornamento 21/12/2026 - Correzione soffitto della camera sepolcrale

- **Soffitto rifatto** secondo la foto del tetto: rimossi i grandi pannelli dipinti; ora ci sono **travi trasversali fitte** (13 travi, passo ~0,58 m) disposte su entrambi i lati di una **trave centrale longitudinale** in pietra scura che corre dal fondo all'ingresso, con cornice perimetrale e **alternanza rosso ossido / nero carbone**. Pilastro centrale allineato sotto la trave centrale (x=0).
- **Verifica completa**: import senza errori; checker **0 errori / 1 warning** (uid Gut) su 466 file; **115 script 0 rotti**; Gut verde; test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot `SHOT_RESULT: 0`; **APK 178,1 MB** -> `Desktop\HistoriaKids-test-20261221-1736.apk`.
  Screenshot prima persona: `C:\llm\out\fp\fp_sala.png`, `fp_soffitto.png`, `fp_parete_sx.png`, `fp_parete_dx.png`.
- **Costi**: nessun costo Replicate; **~0,07 $ Vast** per questa correzione (credito 3,77 -> 3,70 $; pod 67100405 acceso).
---

### Aggiornamento 21/12/2026 - Interno visitabile della prima tomba (Tomba nuragica)

- **Nuovo interno** (`worlds/village/domus_interno_1.gd`) ricostruito dalle 2 immagini fornite: sala con pilastro centrale, zoccolo scuro e fasce orizzontali, soffitto a travi fitte rosse/nere alternate con trave centrale e pannelli del soffitto alternati rossi/scuri, nicchia incorniciata sulla parete di fondo, grande porta rettangolare incorniciata sulla destra verso una seconda cella visitabile con nicchia e luce calda, bacino circolare a gradoni concentrici sul pavimento, pannello ocra con 4 spirali rosse, linea ondulata e fasce in alto rilievo sulla parete sinistra (prima foto), luci calde e guscio esterno anti-sole.
- **Ingresso/uscita strisciando** dalla porta laterale destra della prima tomba: avvicinandosi il giocatore si sdraia, entra nel tunnel basso in prima persona (modello nascosto), striscia nella sala e si rialza; per uscire si risdraia all'imbocco del tunnel sulla sinistra e striscia fuori. Aggiunta una guardia in entrambi i controller interni (`domus_interno.gd` e `domus_interno_1.gd`) perche' ognuno gestisca il giocatore solo vicino alla propria tomba, e il player controlla tutti i nodi `limite_camera_domus`.
- **Test automatici**: `FASE1_SDAIATO crawling=true`, `FASE2_TUNNEL prima_persona=true visual=false`, `FASE3_SALA local=(-2.47,0,2.60) crawling=false prima_persona=true visual=false floor=true`, `FASE3B_SECONDA_CELLA local=(6.55,0,0.70) floor=true`, `FASE4_USCITA uscito=true crawling=false prima_persona=false visual=true`. Screenshot: `C:\llm\out\int1\int1_sala.png`, `int1_soffitto.png`, `int1_spirali.png`, `int1_porta_dx.png`, `int1_est_crawl.png`.
- **Verifica completa**: import senza errori; checker **0 errori / 1 warning** (uid Gut) su 468 file; **116 script 0 rotti**; Gut verde; test nativo **PASS - 12 gruppi**; smoke exit=0; screenshot `SHOT_RESULT: 0`; **APK 178,1 MB** -> `Desktop\HistoriaKids-test-20261221-1903.apk`.
- **Costi**: nessun costo Replicate; **~0,39 $ Vast** per questa fase (credito 3,70 -> 3,31 $; pod 67100405 acceso).
---

### Aggiornamento 21/12/2026 - Fase 1-3 "HISTORICAL ONLINE ADVENTURE": audit, movimento/interazione, Gameplay Playground

- **Audit**: `docs/AUDIT-2026-12-21.md` (31 script di gioco, 9 scene, 36 GLB, 17 texture prima di questo milestone); tag Git `checkpoint-pre-historia-online-adventure-2026-12-21` su `07a31a8`.
- **Nuovi sistemi modulari** (nessun file esistente spostato):
  - `core/input/input_actions.gd`: InputMap runtime con tastiera (`physical_keycode`) + gamepad per movimento, corsa, salto, interazione, accovacciamento, rilascio oggetto, torcia.
  - `systems/interaction/`: `InteractiveObjectData`, `InteractiveProp`, `PropInteractable`, componenti `Carryable`, `Pushable`, `Pullable`, `Floating`, `Flammable`, `Tool`, `Inspectable`, `Climbable` (predisposto); risorse dichiarative `resources/props/tronco.tres` e `pietra.tres`.
  - `systems/puzzles/`: `WeightTrigger`, `PressurePlate`, `DoorController`, `PuzzleManager` (reset + stato persistente), `ObjectSocket`.
  - `systems/progression/progression_rules.gd` (punteggi centralizzati e livelli), `systems/inventory/tool_catalog.gd`, `systems/save_game/checkpoint_component.gd`; `GameState` v2 con XP/punteggio/puzzle/strumenti/scoperte/premi unici e salvataggio atomico.
- **PlayerController potenziato**: corsa, salto con coyote time + jump buffer, superamento gradini fino a 0.32 m, accovacciamento con blocco sotto soffitto, trasporto davanti al personaggio, spinta/trascinamento, torcia con luce/fiamma, checkpoint e recupero caduta; preservati crawling/prima persona/interni Domus e Pozzo (verifica ingresso `DomusInternoInizio` e `DomusInterno` OK).
- **Gameplay Playground** (`worlds/nuragic_age/gameplay_playground.tscn/.gd`): terreno, rocce GLB, rampa+piattaforma a 1.2 m, gradino 0.28 m, torrente con shader, **due percorsi alternativi** (3 pietre di passaggio a x=-4.5 oppure tronco spinto/trascinato e agganciato come ponte dall'`ObjectSocket`), torcia raccoglibile, grotta attraversabile con braciere infiammabile e stele osservabile (scheda + `content.acqua_nuragica` + 50 XP), pietra trasportabile, piastra a pressione -> cancello scorrevole -> obiettivo (+200 XP enigma, +100 XP obiettivo), checkpoint, recupero caduta in acqua, nuraghe lontano come landmark. Nuova voce menu "Gameplay Playground (prototipo)". HUD con Livello/XP e hint strumento/trasporto.
- **Test**:
  - `test_playground.tscn`: `TEST_PLAYGROUND_OK` (camminata 3.60 m/s, corsa 6.50 m/s, salto max 0.89 m, accovacciamento 0.96->1.60, gradino max y=0.30, rampa max y=1.20, torcia, grotta, stele, braciere, pietra, piastra->cancello->obiettivo, reset enigma, pietre x=-4.5, tronco agganciato a (0,0.02,-1.00) e attraversato, caduta->checkpoint).
  - `test_phase1.tscn`: `PASS - 13 gruppi`.
  - Gut: `Tests 11 / Passing Tests 11 / All tests passed!`.
  - Smoke `village_demo` exit=0, smoke `gameplay_playground` exit=0, nessun `SCRIPT ERROR`.
  - Screenshot Playground: `C:\llm\out\pg\pg_overview.png`, `pg_player.png`, `pg_grotta.png`, `pg_enigma.png`.
- **Verifica completa**: import senza errori; checker **0 errori / 1 warning** (uid Gut) su 522 file; **140 script 0 rotti**; test nativo 13 gruppi PASS; screenshot player `SHOT_RESULT: 0`; **APK 178,2 MB** -> `Desktop\HistoriaKids-test-20261221-2151.apk`.
- **Documentazione**: creati `docs/GAME_DESIGN.md`, `TECHNICAL_DESIGN.md`, `GAMEPLAY_SYSTEMS.md`, `WORLD_DESIGN.md`, `ASSET_CATALOG.md`, `HISTORICAL_ACCURACY.md`, `MULTIPLAYER_ARCHITECTURE.md`, `ROADMAP.md`, `TEST_PLAN.md`; aggiornati `PROJECT_STATUS.md`, `docs/PROCEDURA.md`, `THIRD_PARTY_LICENSES.md`, `docs/AUDIT-2026-12-21.md`.
- **Costi**: nessun costo Replicate; **~0,11 $ Vast** per questa sessione di sviluppo/test (credito 3,25 -> 3,14 $; pod 67100405 acceso).
---

### Aggiornamento 21/12/2026 (notte) - Fase 4 avanzata + Fase 6 avviata: strumenti, animali, 10 personaggi, oggetti di scena e missione

- **Strumenti e animali integrati**:
  - 9 modelli GLB in `assets/models/oggetti/` + 9 icone 512x512 RGBA in `assets/icons/strumenti/` (Pacchetto B fornito dallo Studio).
  - 4 modelli GLB in `assets/models/animali/` + 4 icone in `assets/icons/animali/` (pecora, muflone, cinghiale, cervo).
- **Inventario e uso strumenti**: pannello inventario (`Ui._panel_inventory`, tasto `I`/`Tab`, pulsante HUD STRUMENTI, menu pausa) con 9 slot, icone, descrizioni, equipaggiamento visivo sul personaggio. Uso contestuale con `R`: Torcia (luce/bracieri), Vaso (si riempie a `WaterSourceComponent` nel torrente e spegne il braciere), Corda (portata presa 5.2 m), Arco (raycast sul `TargetComponent` +100 XP). Catalogo `ToolCatalog` aggiornato con icone/modelli per tutti i 9 strumenti.
- **10 personaggi da `Desktop\personaggi`** in `assets/models/personaggi/`:
  - Riggati (20 ossa) + animati in Blender pod (`rig_umanoide.py`, `anima_umanoide.py`) e ottimizzati 1024 px: **Capotribu_nuragico** (1.62 m, 4.13 MB), **Pastore_antico** (1.58 m, 4.34 MB), **Contadino_nuragico** (1.55 m, 4.97 MB), **Artigiana_ceramica** (1.52 m, 4.44 MB), **Pellegrino_nuragico** (1.56 m, 4.01 MB, recuperato dal run gia' completato).
  - Statici normalizzati con `tools/prep_personaggio_glb.py` (texture 1024, ~30k tris, fronte -Z, base a terra): **Arciere_mediterraneo** (1.58 m), **Tessitrice_sarda** (1.52 m), **Sacerdotessa_nuragica** (1.55 m), **Suonatore_sardo** (1.52 m), **Donna_offerente** (1.53 m).
  - Tutti piazzati come `QuestNPC` nel villaggio del Playground (10 NPC: 5 riggati/animati + 5 statici), con dialoghi, nomi, collisioni e sguardo al giocatore.
- **Oggetti mancanti creati in Blender** (`tools/crea_oggetti_extra.py`, nessun costo Replicate): `assets/models/props/{Bersaglio_v01,Ciotola_offerta_v01,Fascio_grano_v01,Fuso_lana_v01,Bronzetto_v01}.glb` (436-1.708 tris, PBR a colore uniforme, anteprime controllate). Bersaglio funzionante con Arco; ciotola/grano/fuso/bronzetto osservabili con scheda e +50 XP.
- **Fase 6 (prima parte)**: autoload **`Quests`** (`systems/quests/quest_manager.gd`, `quest_data.gd`, `quest_objective.gd`, `quest_catalog.gd`), risorsa `resources/quests/prova_capotribu.tres`, `QuestNPC` (`systems/dialogue/quest_npc.gd`), scheda dialogo con pulsante "Accetta la missione", marcatore `!`/`?`, eventi da torcia/braciere/enigma/checkpoint/stele/arco/strumenti. Missione **"La prova del capotribu"**: torrente + braciere + enigma + obiettivo (+ stele facoltativa), ricompensa 500 XP e contenuto enciclopedico. `GameState` v3 salva missioni attive/completate/progresso obiettivi.
- **Test**:
  - `test_phase1.tscn`: **PASS - 13 gruppi**.
  - Gut: **Tests 13 / Passing Tests 13 / All tests passed!**
  - `test_playground.tscn`: **`TEST_PLAYGROUND_OK`** con 25 check: 10 NPC (5 riggati+5 statici), dialogo e missione accettata, torcia, grotta, stele, braciere, vaso, inventario 9 strumenti, arco sul bersaglio (+100 XP), ciotola osservabile (+50 XP), pietra/piastra/enigma/cancello/obiettivo, reset enigma, pietre e tronco-ponte, caduta/checkpoint, missione completata (+500 XP).
  - Smoke `village_demo` exit=0, smoke `gameplay_playground` exit=0, nessun `SCRIPT ERROR`.
  - Screenshot Playground (6): `C:\\llm\\out\\pg\\pg_overview.png`, `pg_villaggio.png`, `pg_animali.png`, `pg_player.png`, `pg_grotta.png`, `pg_enigma.png`; anteprime personaggi in `C:\\llm\\out\\pers\\` e props in `C:\\llm\\out\\props_prev\\`.
- **Verifica completa**: import senza errori; checker **0 errori / 1 warning** (uid Gut) su **610 file**; **148 script 0 rotti**; **APK 220,4 MB** -> `Desktop\\HistoriaKids-test-20261221-2322.apk`.
- **Costi**: Replicate **10 run Rodin ~4,00 $** (5 + Pellegrino gia' in volo + 5 nuova generazione); Vast **~0,25 $** misurati durante la sessione (spesa totale -17,03 -> -17,28 $; credito 7,72 $ dopo ricarica utente; pod 67100405 acceso).
---

### Aggiornamento 21/12/2026 (notte) - Fase 4-6B completata: usi di tutti i 9 strumenti, 6 missioni secondarie, medaglie, capitolo 1 ed enciclopedia progressiva

- **Strumenti (Fase 4 - tutti e 9 operativi con R)**:
  - **Martello**: `RepairableComponent` staccionata rotta del recinto (3 colpi, +100 XP, notifica `repair`);
  - **Ascia**: `ResourceNodeComponent` ceppo di legna (3 legna);
  - **Cesta**: covone di grano (2 grano);
  - **Tavola**: `PlankBridgeSlot` a (4.8,-1.0) crea un ponte calpestabile sul torrente (+100 XP, terzo percorso alternativo verificato con attraversamento);
  - **Sacca**: apre/chiude l'inventario; Torcia/Vaso/Corda/Arco gia' operativi.
- **Risorse**: `GameState.resources` (`legna`, `grano`) persistite e mostrate in HUD/pausa.
- **Missioni secondarie (Fase 6B)**: 6 risorse `.tres` + `QuestCatalog` aggiornato:
  Pastore *Il recinto degli animali* (staccionata + pecora), Contadino *Il raccolto* (2 grano), Artigiana *Legna per il forno* (3 legna), Arciere *L'occhio dell'arciere* (2 colpi al bersaglio), Tessitrice *Lana e fuso* (osserva fuso), Sacerdotessa *L'offerta al santuario* (ciotola, bronzetto facoltativo); 250 XP ciascuna. Animali con `animal_id` e notifica `meet_animal`; dialoghi/accettazione verificati via NPC; toast di progresso obiettivi.
- **Progressione/Enciclopedia (Fase 7)**:
  - `MedalCatalog`: 6 medaglie (Primo enigma, Occhio dell'arciere, Esploratore, Collezionista, Aiutante del villaggio, Capitolo 1);
  - **Capitolo 1** sbloccato dalla missione principale (+1000 XP);
  - **Enciclopedia progressiva**: schede non scoperte bloccate ("??? da scoprire"), `content.acqua_nuragica` sbloccata da stele/missione;
  - **Pannello pausa** con livello/XP, medaglie, capitoli, risorse e missioni attive con obiettivi;
  - `GameState` v4 e `SaveSystem` con risorse/medaglie/capitoli/missioni.
- **Test**:
  - `test_phase1.tscn`: **PASS - 13 gruppi**;
  - Gut: **15/15 test superati** (nuovi test su missioni secondarie, risorse, medaglie, capitoli, enciclopedia e salvataggio v4);
  - `test_playground.tscn`: **`TEST_PLAYGROUND_OK`** con tutti i check 6B (martello, pecora/pastore, ascia, cesta, arco 2 colpi, fuso/bronzetto, tavola/ponte attraversato a z=-3.9, sacca, missioni secondarie completate, enciclopedia, medaglie 5/6, capitolo 1 e missione principale +1500 XP);
  - smoke `village_demo` exit=0, smoke `gameplay_playground` exit=0, nessun `SCRIPT ERROR`;
  - screenshot Playground (6) aggiornati in `C:\llm\out\pg\`.
- **Verifica completa**: import senza errori; checker **0 errori / 1 warning** (uid Gut) su **624 file**; **152 script 0 rotti**; Gut verde; test nativo PASS; `SHOT_RESULT: 0`; **APK 220,5 MB** -> `Desktop\HistoriaKids-test-20261221-2344.apk`.
- **Costi**: nessun costo Replicate; Vast **~0,09 $** misurati in questo blocco (spesa totale -17,28 -> -17,37 $; credito 7,63 $; pod 67100405 acceso).
---

### Aggiornamento 22/12/2026 - Sistema audio completo (musiche dinamiche, ambienti, passi, audio 3D, UI/missioni, riverbero, impostazioni)

- **Asset audio**: 94 file OGG Vorbis (~1,86 MB) in `assets/audio/`: 16 UI e 36 SFX e 21 passi da Kenney CC0 (Interface Sounds, Impact Sounds, RPG Audio; licenze originali in `assets/audio/licenses/`) + 5 SFX, 5 musiche, 3 ambienti e 8 versi animali originali sintetizzati con `tools/genera_audio.py` (numpy + ffmpeg). Creato `AUDIO_LICENSES.csv` (94 righe: nome, autore, URL, licenza, attribuzione, data 2026-12-22). Nessun audio da videogiochi commerciali.
- **Sistema**: `AudioManager` autoload (`systems/audio/audio_manager.gd`) + `default_bus_layout.tres` con 8 bus (Master, Music, Ambience, SFX, Animals, Footsteps, UI, Voice); `MusicManager` (crossfade esplorazione/villaggio/mistero/pericolo/nessuna/ricompensa e stinger), `AmbienceManager` (prato/torrente/grotta), `FootstepManager` (erba/pietra/legno/terra), `AnimalAudioComponent`, `InteractionAudioComponent`; pool UI 6 / SFX 8 / 3D 16 con priorita' e furto voce, variazioni pitch/volume, riverbero interni su SFX/Footsteps/Ambience, impostazioni con 8 slider salvate in `GameState.settings` e riapplicate dopo load.
- **Agganci**: UI/menu/inventario/enciclopedia/pausa, pickup/equip/drop, torcia, vaso, corda, arco+bersaglio, martello/staccionata, ascia/legna, cesta/grano, tavola/ponte, sacca, braciere, cancello, checkpoint, QuestNPC (bus Voice), animali, missioni/progressi/ricompense/medaglie/capitolo, zona/orario/interni del Playground e ciclo giorno/notte del villaggio.
- **Documentazione**: `docs/AUDIO_SYSTEM.md` (architettura, bus, musica dinamica, ambienti, passi, priorita'/limiti, riverbero, Web/memoria, verifiche); aggiornati `GAME_DESIGN.md`, `TECHNICAL_DESIGN.md`, `ROADMAP.md`, `TEST_PLAN.md`, `ASSET_CATALOG.md`, `THIRD_PARTY_LICENSES.md`.
- **Verifiche**:
  - `check_audio_buses.gd`: `buses in layout: Master, Music, Ambience, SFX, Animals, Footsteps, UI, Voice; unknown bus references: 0`;
  - Gut: **Tests 23 / Passing Tests 23 / All tests passed!** (8 nuovi test audio in `tests/gut/test_audio.gd`);
  - `test_phase1`: **PASS - 13 gruppi**;
  - `test_playground`: **`TEST_PLAYGROUND_OK`**;
  - smoke village_demo exit=0; smoke playground exit=0; nessun SCRIPT ERROR (resta il warning noto headless `resources still in use at exit` per OGG in riproduzione al quit, exit code 0);
  - livelli generati con ffmpeg volumedetect: picchi tra -1,7 e -6,4 dBFS, nessun clipping;
  - Web: `audio/general/default_playback_type.web = 1` (Stream) verificato nelle impostazioni di progetto, OGG Vorbis.
- **Verifica completa**: import senza errori; checker **0 errori / 1 warning** (uid Gut) su **735 file**; **160 script 0 rotti**; **APK 222,2 MB** -> `Desktop\HistoriaKids-test-20261222-0027.apk`.
- **Costi**: nessun costo Replicate; Vast **~0,19 $** misurati in questo blocco (spesa totale -17,37 -> -17,56 $; credito 7,44 $; pod 67100405 acceso).
---

### Aggiornamento 22/12/2026 - Personaggi nel villaggio, scelta prima/terza persona, orizzontale e joystick virtuale

- **Personaggi nel villaggio principale (`worlds/village/village_demo.gd`)**: i 10 modelli di `assets/models/personaggi/` (Capotribu, Sacerdotessa, Donna offerente, Artigiana, Suonatore, Pellegrino, Tessitrice, Pastore, Contadino, Arciere) ora sono `QuestNPC` anche nel villaggio caricato da "Gioca"/"Continua" (prima esistevano solo nel Gameplay Playground), con nomi, collisioni, dialoghi e sguardo al giocatore; aggiunti pecora e muflone vicino al pastore. Il sacerdote storico resta come NPC narrante. Screenshot verificato: `C:\llm\out\shot_village_touch.png`.
- **Scelta prima/terza persona**:
  - `GameState.settings["camera_mode"]` (`"third"` default, `"first"`), `get_camera_mode()`, `is_first_person()`, `set_camera_mode()` con segnale `camera_mode_changed`; la scelta viene salvata nel salvataggio.
  - Menu iniziale: "Inizia l'avventura" apre il pannello **"Come vuoi esplorare?"** con due card (Terza persona / Prima persona), poi la scelta di Luca/Sofia; selettore **Vista** anche in Impostazioni; pulsante **Vista: ... (cambia)** nel menu Pausa.
  - `PlayerController`: `_applica_vista_camera()` gestisce SpringArm (4,2 m in terza persona, 0,04 m in prima), altezza occhi 1,52 m, modello nascosto in prima persona e torcia che segue lo sguardo. La prima persona forzata dagli interni Domus (`imposta_prima_persona`) e' separata dalla preferenza utente: uscendo dagli interni si torna alla vista scelta. Screenshot prima persona: `C:\llm\out\shot_village_first.png`; menu: `C:\llm\out\shot_menu_mode.png`.
- **Telefono in orizzontale**: in `project.godot` `window/handheld/orientation=4` (sensor landscape), `window/stretch/mode="canvas_items"`, `window/stretch/aspect="expand"`; l'interfaccia resta leggibile su schermi larghi.
- **Joystick virtuale semitrasparente**: nuovo `ui/joystick_virtuale.gd` (`class_name JoystickVirtuale`: base 94 px, pomello 38 px, corsa 56 px, deadzone 0,14, multi-touch con indice del dito, base fissa in basso a sinistra). In `ui/ui.gd` il vecchio D-pad a 4 pulsanti e' stato sostituito dal joystick; SALTA e PARLA sono pulsanti semitrasparenti in basso a destra. I controlli touch sono figli dell'HUD e spariscono con pannelli/menu.
- **Test**:
  - `check_scripts_compile.gd`: **162 script / 0 rotti**; `check_godot_project.py`: **0 errori / 1 warning** (uid Gut) su **739 file**;
  - Gut: **4 script, 28 test, 465 assert, tutti verdi** (5 nuovi test in `tests/gut/test_controls.gd`: salvataggio vista, menu vista, orientamento/stretch, joystick multi-touch, joystick nell'HUD);
  - `test_playground.tscn`: **`TEST_PLAYGROUND_OK`** con nuovo check `vista camera: scelta prima/terza persona, vista forzata interni e ritorno`;
  - `test_phase1.tscn`: **PASS - 13 gruppi**; smoke `village_demo` exit=0; screenshot `SHOT_RESULT: 0 size=(1280, 720)`; nessun `SCRIPT ERROR`.
- **Verifica completa**: import pulito; **APK 222,3 MB** -> `Desktop\HistoriaKids-test-20261222-1107.apk`.
- **Costi**: nessun costo Replicate; Vast **~0,32 $** misurati (credito 7,26 -> 6,94 $; nuovo pod **67295400** RTX 4090 ~0,363 $/h acceso, dopo la distruzione del pod 67100405 che non si riavviava piu' dalla pausa). Documenti aggiornati: `GAMEPLAY_SYSTEMS.md`, `TECHNICAL_DESIGN.md`, `TEST_PLAN.md`, `PROCEDURA.md` §5.
---

### Aggiornamento 22/12/2026 - Animali realistici riggati/animati e saluto dei personaggi

- **Nuovi animali 3D realistici** dalle 4 immagini in `Desktop\animali2` (pecora, muflone, cinghiale, cervo):
  - generati con Replicate `hyper3d/rodin` Gen-2 (4 run, qualità medium, `mesh_mode=Quad`, PBR, `tapose=false`, 1 immagine per run; 9,1-14,4 MB grezzi, 30,9k-35,7k triangoli);
  - puliti in Blender pod con `tools/prep_quadrupede.py`: texture PBR ridotte a 1024, decimati a **30.150 triangoli**, base a terra, muso verso -Z Godot; dimensioni L × H × W: pecora **1,45 × 1,05 × 0,48 m**, muflone **1,46 × 1,20 × 0,68 m**, cinghiale **1,77 × 0,95 × 0,40 m**, cervo **2,09 × 2,00 × 0,80 m**;
  - rig quadrupede in Blender con `tools/rig_quadrupede.py`: **18 ossa** (Root, Hips, Spine, Neck, Head, Tail + 4 zampe Upper/Lower/Hoof), pesi analitici da posizione dei vertici (nessun bone heat), corretti il punto di attacco delle zampe del cervo e l'influenza di zoccoli/piedi;
  - animazioni con `tools/anima_quadrupede.py` (30 fps, NLA tracks): **`idle`, `graze`, `walk` (sequenza laterale a 4 tempi), `trot` (diagonali), `run` (galoppo)**; GLB finali: `ANI001_sheep.glb` 5,26 MB, `ANI002_mouflon.glb` 4,34 MB, `ANI003_boar.glb` 4,90 MB, `ANI004_deer.glb` 3,90 MB (con 5 animazioni/skin 1);
  - nuove **icone 512x512 RGBA** in `assets/icons/animali/` generate dai modelli con `tools/icona_animale.py` (sostituite le vecchie icone stilizzate);
  - render di controllo (fronte/lato/retro/quarti e pose idle/graze/walk/trot/run) ispezionati in `C:\llm\out\animali2\`; screenshot in gioco: `C:\llm\out\new_assets\shot_village_animals.png`, `shot_playground_animals.png`.
- **Movimento realistico (`components/animal/animal_actor.gd`)**: AnimationPlayer con crossfade (`idle`/`graze`/`walk`/`run`), locomozione cinematica con accelerazione, virata progressiva (`rotate_toward`), riduzione velocita' in curva, soste e brucaggio, separazione tra animali, territorio limitato attorno al punto di origine; quando il giocatore si avvicina l'animale resta vigile e lo guarda, poi fugge (fuga con `run`, parametri per specie: cervo/muflone piu' diffidenti, cinghiale piu' tranquillo) e rientra dopo il cooldown; `meet_animal` preservato per la missione del pastore. Velocita' di pascolo aggiornate in `gameplay_playground.gd` (0,55-0,75 m/s) e `village_demo.gd` (pecora 0,55, muflone 0,65).
- **Saluto dei personaggi (`systems/dialogue/quest_npc.gd` + `tools/aggiungi_saluto.py`)**:
  - i 5 personaggi riggati (Capotribu, Pastore, Contadino, Artigiana, Pellegrino) hanno ora l'animazione **`saluta`** (7 animazioni totali: idle/walk/run/jump/talk/pickup/saluta): braccio destro alzato che saluta, braccio sinistro aperto, inchino, testa inclinata e piccolo rimbalzo; render QA in `C:\llm\out\saluto_test\`;
  - i 5 personaggi statici (Arciere, Tessitrice, Sacerdotessa, Suonatore, Donna offerente) hanno un **saluto procedurale di tutto il corpo** (piccoli rimbalzi, inchino, oscillazione laterale) in `_process`;
  - trigger automatico quando il giocatore entra entro **4,2 m** (`greet_radius`), durata 2,4 s, cooldown 5 s, ripetizione se il giocatore resta vicino, interruzione all'avvio del dialogo; i volti delle immagini di riferimento sono gia' sorridenti e restano tali nelle texture. Funziona sia nel villaggio sia nel Playground.
- **Test**:
  - Gut: **5 script, 32 test, 532 assert, tutti verdi** (`tests/gut/test_animali_personaggi.gd`: 4 nuovi test su rig/animazioni animali, camminata+fuga di `AnimalActor`, `saluta` sui riggati, saluto riggato/statico di `QuestNPC`);
  - `test_playground.tscn`: **`TEST_PLAYGROUND_OK`**; `test_phase1.tscn`: **PASS - 13 gruppi**;
  - `check_godot_project.py`: **0 errori / 1 warning** (uid Gut) su **753 file**; `check_scripts_compile.gd`: **163 script / 0 rotti**; smoke `village_demo` exit=0; `SHOT_RESULT: 0 size=(1280, 720)`.
- **Verifica completa**: import pulito; **APK 237,3 MB** -> `Desktop\HistoriaKids-test-20261222-1208.apk`.
- **Costi**: **~1,60 $ Replicate** (4 run Rodin Gen-2, stima ~0,40 $/run) + **~0,36 $ Vast** (credito 6,94 -> 6,58 $; pod 67295400 RTX 4090 acceso). Documenti aggiornati: `ASSET_CATALOG.md`, `GAMEPLAY_SYSTEMS.md`, `PROCEDURA.md` §5.
---

### Aggiornamento 22/12/2026 - Revisione prima missione: "La prova del Capotribu - Il mistero della sorgente perduta"

- **Obiettivo**: trasformare la missione del Gameplay Playground in avventura narrativa (Problema -> Motivazione -> Esplorazione -> Ostacolo -> Enigma -> Scoperta -> Risultato -> Ricompensa), conservando i sistemi esistenti. Documento: `docs/MISSIONE_SORGENTE.md`.
- **Macchina a stati (`QuestManager`)**: `NOT_STARTED -> ACCEPTED -> EQUIPMENT_READY -> RIVER_CROSSED -> CAVE_REACHED -> BRAZIER_LIT -> PUZZLE_SOLVED -> SPRING_DISCOVERED -> WATER_COLLECTED -> RETURNED_TO_CHIEF -> COMPLETED`; salvata in `GameState.quest_states` (v5), monotona, azioni in anticipo riallineate, obiettivi facoltativi separati (`osserva_stele`, `incontra_cinghiale`), suggerimenti progressivi dopo 18 s/42 s, nessuna duplicazione XP, consegna al Capotribu.
- **Playground (`gameplay_playground.gd`)**: Capotribu spiega problema e indica torcia/vaso senza elenco soluzioni; 3 percorsi torrente invariati; grotta spostata sulla **sponda nord** con sentiero naturale, cinghiale lungo il percorso e stele facoltativa; braciere con luce graduale/particelle/suoni/stinger `scoperta`; piastra/cancello invariati + recupero automatico pietra con reset enigma; **sorgente provvisoria** a (0,-13.5) con bacino, acqua animata, luce e `WaterSourceComponent.is_spring=true` (scoperta: +100 XP `playground.sorgente`, scheda enciclopedica, banner); **scorciatoia** ponte a est aperta dopo l'enigma; ritorno al Capotribu con pulsante "Consegna il vaso", +500 XP, capitolo 1, distintivo **Custode della sorgente**.
- **Vaso/Player**: stati `EMPTY`/`FULL` e flag `vaso_da_sorgente`; al torrente si riempie per usi liberi ma non completa la missione; solo alla sorgente diventa acqua buona da consegnare; stato salvato in `GameState` e ripristinato nel player.
- **HUD/UI**: tracker missione con nome, un solo obiettivo corrente, barra e `Progresso: X/7`, suggerimento facoltativo progressivo, banner ricompense temporaneo (4,5 s); `QuestNPC` con dialogo iniziale senza soluzioni, obiettivo/suggerimento e consegna.
- **Salvataggio**: `GameState` v5 con `quest_states`, `vase_state`, `vase_from_spring`; ripristino braciere, enigma/cancello, sorgente, scorciatoia, checkpoint e spawn nord.
- **Documentazione**: nuovo `docs/MISSIONE_SORGENTE.md`; aggiornati `GAMEPLAY_SYSTEMS.md`, `GAME_DESIGN.md`, `TEST_PLAN.md`, `ROADMAP.md`, `HISTORICAL_ACCURACY.md`, `playground_acqua.tres`, `PROCEDURA.md`.
- **Test**: checker **0 errori / 1 warning noto** su **753 file**; **163 script / 0 rotti**; Gut **5 script, 33 test, 566 assert, tutti verdi**; `test_playground` **`TEST_PLAYGROUND_OK`**; `test_phase1` **PASS - 13 gruppi**; smoke `village_demo` exit=0; `SHOT_RESULT: 0 size=(1280, 720)`.
- **Verifica completa**: import pulito; **APK 237,4 MB** -> `Desktop\HistoriaKids-test-20261222-1303.apk`.
- **Costi**: nessun costo Replicate; **~0,34 $ Vast** (credito 6,58 -> 6,25 $; pod 67295400 acceso).
---

### Aggiornamento 22/12/2026 - Missione 1 nel villaggio reale: capanna del Capotribu, fumo, oggetti, mano e percorso nel paesaggio

- **Menu**: il pulsante "Gameplay Playground (prototipo)" e' diventato **"Missione 1  La prova del Capotribu - Il mistero della sorgente perduta"**; avvia `village_demo` con `GameState.missione_1_attiva = true` (niente piu' scatola con 4 pareti; `gameplay_playground.tscn` resta solo test legacy non raggiungibile dal menu).
- **Inizio missione**: nuovo stato `FIND_HUT` con tracker "Raggiungi la capanna del Capotribu" (`Progresso: 0/7`), suggerimento a 18 s e **aiuto forte a 50 s** (testo esplicito + segnale `mission_help_triggered` + colonna/etichetta luminosa `IndicatoreCapanna` sulla capanna). Spawn dedicato nel villaggio vicino alla piazza, sguardo verso ovest/nord-ovest.
- **Capanna del Capotribu** (capanna visitabile esistente vicino a Santu Antine):
  - rimosso il Fabbro e il Capotribu dalla piazza;
  - **Capotribu seduto** vicino al fuoco con nuova animazione Blender `seduto` (`tools/aggiungi_seduto.py`, 8 animazioni totali), seduta in pietra;
  - quando il giocatore entra, il Capotribu **si alza** e apre il dialogo della missione (senza elenco soluzioni), poi si risiede quando il giocatore esce;
  - **fumo visibile dal tetto** (`FumoCapanna`, particelle CPUParticles3D con texture radiale);
  - **tavolo degli oggetti** nella capanna: torcia, vaso nuragico (obbligatori), corda e tavola (facoltativi), prendibili con E o pulsante MANO.
- **Pulsante MANO**: aggiunto sopra SALTA/PARLA nei controlli touch con icona `assets/icons/ui/mano.png`; overlay animato `ManoPrendeFx` al centro e animazione di presa del personaggio (`ToolComponent`/`Collectible`).
- **Percorso nel paesaggio reale (`worlds/village/missione_1_village.gd`)**: torrente a ovest della capanna con **3 passaggi fisici** (pietre z=42, tronco z=54, tavola z=60) e barriere layer 2, sentiero con **cinghiale**, grotta ovest (-72,50) con braciere/stele, conca rocciosa con piastra/pietra/cancello, **sorgente provvisoria** (-68,75), **scorciatoia** sul torrente a z=48 aperta dopo l'enigma; nessuna scatola, paesaggio del villaggio esistente.
- **UI**: popup dialogo ampliato a 820x560, tracker HUD anche in `FIND_HUT`, banner ricompense, pulsanti touch semitrasparenti.
- **Test**:
  - `test_missione_villaggio.tscn`: **`TEST_MISSIONE_VILLAGGIO_OK`** (tracker FIND_HUT, aiuto 50 s, Capotribu seduto->in piedi/dialogo, accettazione, MANO + oggetti, pietre/tronco/tavola, grotta/braciere/stele, enigma/cancello/scorciatoia, sorgente/vaso FULL, scorciatoia attraversata, consegna, COMPLETED, distintivo);
  - Gut: **5 script, 35 test, 591 assert, tutti verdi** (menu Missione 1, pulsante MANO, FIND_HUT/50 s, animazione seduto);
  - `test_phase1`: **PASS - 13 gruppi**; `test_playground` legacy: **`TEST_PLAYGROUND_OK`**;
  - `check_godot_project.py`: **0 errori / 1 warning noto** (uid Gut) su **759 file**;
  - `check_scripts_compile.gd`: **165 script / 0 rotti**;
  - smoke `village_demo` exit=0; `SHOT_RESULT: 0 size=(1280, 720)`.
- **Verifica completa**: import pulito; **APK 237,4 MB** -> `Desktop\HistoriaKids-test-20261222-1447.apk`.
- **Costi**: nessun costo Replicate; **~0,63 $ Vast** (credito 6,25 -> 5,61 $; pod 67295400 acceso). Documenti aggiornati: `MISSIONE_SORGENTE.md`, `GAMEPLAY_SYSTEMS.md`, `GAME_DESIGN.md`, `TEST_PLAN.md`, `ASSET_CATALOG.md`, `PROCEDURA.md`.
---

### Aggiornamento 22/12/2026 - Missione 1 con elementi esistenti: seconda domus, fuoco, grotta e Pozzo di Santa Cristina

- **Rimossa la missione inventata**: eliminate da `missione_1_village.gd` torrente, barriere layer 2, grotta a cubi, conca, cancello, sorgente provvisoria, scorciatoia, cinghiale e sentieri finti.
- **Percorso reale**:
  - capanna del Capotribu (capanna visitabile esistente, Capotribu seduto, fumo, tavolo oggetti, indicatore aiuto 50 s);
  - sentiero del Monte Pulchiana fino alla **seconda domus** (Tomba delle Fate);
  - **fuoco accanto alla domus**: `FaloNuragico` sempre acceso + nuovo `TorchIgnitionComponent` (gruppo `fonti_fuoco`); la torcia si accende solo vicino a un fuoco, non lontano;
  - **grotta** = interno visitabile esistente della seconda domus (`DomusInterno`, ingresso strisciando dal portello basso);
  - **Pozzo di Santa Cristina** spostato alla fine del sentiero del monte (vetta, `245, 64, 130`): spianata a 64 m, foro nella mesh/collisione del terreno per la scala, solaio di collisione attorno al foro, ometto spostato, esclusione rocce/vegetazione attorno al pozzo, rimosso il foro dal prato del villaggio;
  - interno del pozzo con `WaterSourceComponent` sulla vasca (`is_spring=true`) e metodo `nella_camera_vasca()`; discesa reale a piedi lungo la scala verificata nel test;
  - riempimento del vaso alla vasca, ritorno e consegna al Capotribu.
- **UI/Controlli**:
  - nuovo pulsante touch **AZIONE** sopra **MANO** (gerarchia AZIONE > MANO > PARLA > SALTA), coda `consume_action()` e uso di torcia/strumento; testi HUD aggiornati;
  - menu: scelta obbligatoria **prima/terza persona** prima di `Inizia l'avventura`, `Continua l'avventura` e `Missione 1`; vista scelta riapplicata dopo il caricamento;
  - torcia accendibile solo a un fuoco esistente (gruppo `fonti_fuoco`).
- **Testi**: obiettivi, suggerimenti, messaggi di stato, dialoghi del Capotribu e `prova_capotribu.tres` aggiornati; macchina a stati ed eventi compatibili con il Playground legacy. Corretto un BOM UTF-8 nella risorsa `.tres` che causava Parse Error all'import.
- **Test reali**:
  - `test_missione_villaggio.tscn`: **`TEST_MISSIONE_VILLAGGIO_OK`** (assenza geometrie inventate, seconda domus + fuoco + grotta + Pozzo in vetta, tracker/capanna/dialogo, oggetti con MANO, torcia spenta lontano dal fuoco e accesa al fuoco con AZIONE, ingresso grotta, arrivo al Pozzo, discesa reale della scala fino alla camera della vasca, scoperta acqua/scheda, vaso FULL, consegna, COMPLETED e distintivo);
  - Gut: **5 script, 36 test, 606 assert, tutti verdi**;
  - `test_phase1`: **PASS - 13 gruppi**;
  - `test_playground` legacy: **`TEST_PLAYGROUND_OK`**;
  - `check_godot_project.py`: **0 errori / 1 warning noto** (uid Gut) su **764 file**;
  - `check_scripts_compile.gd`: **167 script / 0 rotti**;
  - import pulito senza Parse Error; smoke `village_demo` exit=0; `SHOT_RESULT: 0 size=(1280, 720)`;
  - screenshot di verifica Missione 1 in `C:\llm\out\vis\` (domus+fuoco, pozzo est/ovest/interno, sentiero): ispezionati.
- **Verifica completa**: **APK 237,4 MB** -> `Desktop\HistoriaKids-test-20261222-1559.apk` (248.936.964 byte).
- **Costi**: nessun costo Replicate; **~0,25 $ Vast** (credito 5,41 -> 5,16 $; pod 67295400 acceso). Documenti aggiornati: `MISSIONE_SORGENTE.md`, `GAMEPLAY_SYSTEMS.md`, `GAME_DESIGN.md`, `TEST_PLAN.md`, `ANALISI-2026-12-15.md`, `PROCEDURA.md`.

---

### Aggiornamento 22/12/2026 (terza revisione) - Fuoco al Pozzo, fuoco domus giorno/notte, vaso in camera, bastone, animali, ponte rotto, sguardo Capotribu

- **Fuoco vicino al Pozzo di Santa Cristina**: `FuocoPozzoSantaCristina` (`FaloNuragico`) sempre acceso accanto all'ingresso del pozzo, con punto di accensione torcia; fiamma ingrandita.
- **Fuoco seconda domus**: ora segue il ciclo giorno/notte (`CicloGiornoNotte.e_notte()`): spento di giorno, acceso di notte come gli altri falò. Corretto `FaloNuragico.accendi(false)` che al primo frame non applicava lo stato spento.
- **Vaso nuragico**: rimosso dalla capanna del Capotribu; ora è `VasoCameraSecondaDomus` in un angolo della camera interna della seconda domus (`DomusInterno`, locale `(2.65, 0.02, -3.55)`). Macchina a stati aggiornata: `ACCEPTED` torcia in capanna, `EQUIPMENT_READY` ponte/tavola + fuoco domus, `RIVER_CROSSED` grotta, `CAVE_REACHED` vaso in camera, `BRAZIER_LIT` verso il Pozzo, `PUZZLE_SOLVED` discesa, `SPRING_DISCOVERED` scoperta acqua, `WATER_COLLECTED` vaso pieno.
- **Bastone**: nuovo strumento (10 totali) con icona `OBJ011_bastone.png` e modello `OBJ011_bastone.tscn` (generati internamente, nessun costo Replicate); raccoglibile vicino alla prima domus; aggiunto anche al Playground legacy per compatibilità test.
- **Animali montagna**: 5 cinghiali, 2 mufloni e 2 cervi (`AnimalActor` indipendenti con raggio/velocità propri) lungo il sentiero del Monte Pulchiana.
- **Ponte antico**: `PonteLegno1` (sentiero est verso il monte) consumato e rotto al centro: assi mancanti/storte, muschio, corrimano spezzati, varco centrale senza collisione; `SlotTavolaPonte` (`PlankBridgeSlot`) richiede Tavola equipaggiata e `R`/`AZIONE` per posare la passerella e attraversare.
- **Capotribu**: raggio di ingresso portato a 4,9 m, si alza all'ingresso; rotazione dello sguardo corretta in coordinate locali (capanna ruotata 135°) e resa più rapida: guarda il giocatore.
- **Test reali**:
  - `test_missione_villaggio.tscn`: **`TEST_MISSIONE_VILLAGGIO_OK`** (fuochi giorno/notte, fuoco Pozzo sempre acceso, vaso in camera, bastone, 5 cinghiali/2 mufloni/2 cervi in movimento, ponte rotto con tavola, Capotribu in piedi e rivolto al giocatore, percorso completo fino a `COMPLETED`);
  - Gut: **5 script, 36 test, 610 assert, tutti verdi**;
  - `test_phase1`: **PASS - 13 gruppi**;
  - `test_playground` legacy: **`TEST_PLAYGROUND_OK`**;
  - `check_godot_project.py`: **0 errori / 1 warning noto** (uid Gut) su **766 file**;
  - `check_scripts_compile.gd`: **167 script / 0 rotti**;
  - import pulito; smoke `village_demo` exit=0; `SHOT_RESULT: 0 size=(1280, 720)`;
  - screenshot di verifica aggiornati in `C:\llm\out\vis\` (domus/fuoco giorno e notte, Pozzo con fuoco, ponte rotto, bastone, vaso in camera, animale): ispezionati.
- **Verifica completa**: **APK 237,4 MB** -> `Desktop\HistoriaKids-test-20261222-1712.apk` (248.966.099 byte).
- **Costi**: nessun costo Replicate; **~0,44 $ Vast** (credito 5,16 -> 4,72 $; pod 67295400 acceso). Documenti aggiornati: `MISSIONE_SORGENTE.md`, `GAMEPLAY_SYSTEMS.md`, `GAME_DESIGN.md`, `TEST_PLAN.md`, `ASSET_CATALOG.md`, `ANALISI-2026-12-15.md`, `PROCEDURA.md`.

---

### Aggiornamento 22/12/2026 (quarta revisione) - Animali sul sentiero, sistema fuochi, Capotribu e asset 3D da oggetti2

- **Animali montagna (5 cinghiali, 2 mufloni, 2 cervi)**: `AnimalActor` ora supporta `stay_on_path`, `terrain_node`, `path_points` e `max_path_distance`; gli animali restano nel corridoio del sentiero e ai bordi, seguono la quota del terreno (`_altezza_rete`), non camminano piu' sulle pareti. Reazione al passaggio del giocatore: fuga breve (0.9-1.5 s) lungo il sentiero, allontanamento di poco e sguardo verso il giocatore (`look_distance` 10 m).
- **Sistema fuochi**:
  - ogni `FaloNuragico` crea automaticamente `AccensioneTorcia` (`TorchIgnitionComponent`, gruppo `fonti_fuoco`): la torcia si accende da tutti i fuochi; aggiunto punto di accensione anche alla fucina della capanna;
  - `CicloGiornoNotte` aggiorna tutti i nodi del gruppo `fuochi`: `sempre_acceso` resta acceso giorno/notte, gli altri seguono il ciclo;
  - **13 fuochi su 6 zone**: villaggio 3, bosco 2, monumenti 2, area_remota 2, spiaggia 2, monte 2 (seconda domus + Pozzo). **4 sempre accesi su 13 (~30,8%)**: villaggio centro, area remota, spiaggia, Pozzo di Santa Cristina. Nuovi fuochi in bosco, area remota e spiaggia; fuochi domus e Pozzo creati nel `MontePulchiana` (presenti in ogni modalita').
- **Capotribu**: seduta spostata davanti alla porta (`(-0.55, 0.02, 1.35)`), panca dietro e lontano dal forno: gambe e piedi visibili; all'ingresso si alza, si gira e guarda il giocatore.
- **Asset 3D da `Desktop\oggetti2`** (Replicate `hyper3d/rodin` Gen-2, 5 run, + Blender 4.5.9 pod con `tools/prep_oggetti2.py`):
  - `corda` -> `OBJ002_rope.glb` (14.070 tris, 0.55x0.52x0.18 m) + `source_assets/blend/corda.blend`;
  - `tavola` -> `OBJ001_wooden_plank.glb` (14.070 tris, 1.80x0.39x0.09 m) + `tavola.blend`;
  - `torcia` -> `OBJ010_torch.glb` (14.069 tris, 0.20x0.95x0.16 m) + `torcia.blend`;
  - `vaso` -> `OBJ004_nuragic_vase.glb` (14.069 tris, 0.44x0.42x0.40 m) + `vaso.blend`;
  - `ponte` -> `assets/models/env/PonteAntico_v01.glb` (28.139 tris, normalizzato 0.48x0.39x1.00 m) + `ponte.blend`, usato come modello visuale del ponte antico rotto (sostituisce le assi centrali procedurali, materiale scurito per integrarsi); `PlankBridgeSlot` adattato alle nuove dimensioni della tavola.
  - Nuove icone 512x512 RGBA ricavate dalle immagini `oggetti2`. File `.blend` anche in `Desktop\HistoriaKids-3D-oggetti2\3-FINITI`.
- **Test reali**:
  - `test_missione_villaggio.tscn`: **`TEST_MISSIONE_VILLAGGIO_OK`** (fuochi per zona e ~30% sempre accesi, punto accensione su ogni fuoco/fucina, animali vincolati a sentiero/terreno con fuga e sguardo, ponte antico con tavola, Capotribu lontano dal forno, percorso completo);
  - Gut: **5 script, 36 test, 610 assert, tutti verdi**;
  - `test_phase1`: **PASS - 13 gruppi**;
  - `test_playground` legacy: **`TEST_PLAYGROUND_OK`**;
  - `check_godot_project.py`: **0 errori / 1 warning noto** (uid Gut) su **782 file**;
  - `check_scripts_compile.gd`: **167 script / 0 rotti**;
  - import pulito; smoke `village_demo` exit=0; `SHOT_RESULT: 0 size=(1280, 720)`;
  - screenshot ispezionati in `C:\llm\out\vis\` (ponte antico con nuovo modello, Capotribu seduto con gambe/piedi visibili, tavolo con nuovi modelli, vaso in camera, pozzo/fuoco, animali).
- **Verifica completa**: **APK 254,6 MB** -> `Desktop\HistoriaKids-test-20261222-1921.apk` (266.951.820 byte).
- **Costi**: **~2,00 $ Replicate (stima 5 run Rodin)** + **~0,57 $ Vast** (credito 4,72 -> 4,15 $; pod 67295400 acceso, incluso il periodo offline). Documenti aggiornati: `MISSIONE_SORGENTE.md`, `GAMEPLAY_SYSTEMS.md`, `GAME_DESIGN.md`, `TEST_PLAN.md`, `ASSET_CATALOG.md`, `ANALISI-2026-12-15.md`, `PROCEDURA.md`.

---

### Aggiornamento 22/12/2026 (quinta revisione) - Ponte antico senza rampe e Capotribu in piedi

- **Ponte antico (sentiero est)**: rimosse tutte le rampe procedurali (grafica e collisione). Resta solo il modello 3D da `oggetti2`, diviso in due tronconi `PonteLatoNegZ` / `PonteLatoPosZ` posizionati dal ciglio del fiume (`L_end = w + 7.4`) con piano a `H = 0.66 m`. Dal prato si sale solo con un **salto** (gradino massimo 0.32 m). Varco centrale allargato a **5,6 m** (`gap_half = 2.8`); la tavola e' lunga 6,2 m e collega i due tronconi. Senza tavola, camminando o saltando nel varco si cade nell'acqua.
- **Caduta in acqua e ritorno**: `AmbienteEsteso` rileva la caduta nel fiume presso il ponte antico e riposiziona il giocatore sul sentiero a **10 secondi di cammino** dal ponte (36 m indietro lungo il percorso verso il villaggio, calcolato da `TerritorioExtra._punto_a_distanza_da_fine`), con messaggio a schermo.
- **Capotribu**: non e' piu' seduto; sta **in piedi davanti al fuoco** (`(-1.25, 0.02, 1.15)`), rivolto verso l'ingresso. Quando il giocatore entra nella capanna si gira a guardarlo, si muove (animazione `talk`) e parla; gambe e piedi sempre visibili.
- **Asset**: `PonteAntico_v01.glb` rigenerato in due mesh separate (28.139 tris totali), `source_assets/blend/ponte.blend` e `3-FINITI` aggiornati; `tools/prep_oggetti2.py` divide automaticamente i tronconi.
- **Test reali**:
  - `test_missione_villaggio.tscn`: **`TEST_MISSIONE_VILLAGGIO_OK`** (niente rampe, due tronconi, salto obbligatorio per salire, caduta camminando e saltando con ritorno a 10 s dal ponte, traversata solo con tavola, Capotribu in piedi con animazione attiva);
  - Gut: **5 script, 36 test, 610 assert, tutti verdi**;
  - `test_phase1`: **PASS - 13 gruppi**;
  - `test_playground` legacy: **`TEST_PLAYGROUND_OK`**;
  - `check_godot_project.py`: **0 errori / 1 warning noto** su **782 file**; `check_scripts_compile.gd`: **167 script / 0 rotti**;
  - import pulito; smoke `village_demo` exit=0; `SHOT_RESULT: 0 size=(1280, 720)`; screenshot aggiornati in `C:\llm\out\vis\` (ponte antico in due tronconi, Capotribu in piedi davanti al fuoco).
- **Verifica completa**: **APK 254,6 MB** -> `Desktop\HistoriaKids-test-20261222-2028.apk` (266.955.916 byte).
- **Costi**: nessun nuovo costo Replicate; **~0,40 $ Vast** (credito 4,15 -> 3,75 $; pod 67295400 acceso). Documenti aggiornati: `MISSIONE_SORGENTE.md`, `GAMEPLAY_SYSTEMS.md`, `GAME_DESIGN.md`, `TEST_PLAN.md`, `ASSET_CATALOG.md`, `ANALISI-2026-12-15.md`, `PROCEDURA.md`.

---

### Aggiornamento 22/12/2026 (sesta revisione) - Casa del pastore con gregge, domus buie con torcia, ponte fedele, camminata e mano 3D

- **Casa del pastore + 5 pecore**: modello 3D generato dall'immagine Desktop `Ricostruzione di una casa nuragica primitiva-2.png` (30.148 tris, texture 1024) e inserito dopo il ponte subito dopo la prima domus (`MontePulchiana/CasaPastore`, collisione, spianata, masso di raccordo, luce calda all'ingresso). Attorno pascolano 5 pecore `ANI001_sheep` vincolate al cortile (niente sentiero/parete rocciosa): se il giocatore si avvicina si allontanano e poi si girano a guardarlo.
- **Camere interne delle domus buie**: rimosse tutte le luci fisse da `DomusInterno` e `DomusInternoInizio`; `CicloGiornoNotte` riduce la luce ambiente al 4,5% quando il giocatore e' dentro una domus. Senza torcia accesa l'interno e' quasi nero; con la torcia accesa la luce illumina ambiente, colonna, travi e pareti dipinte.
- **Ponte antico fedele all'immagine**: `PonteAntico_v01.glb` rigenerato dai modelli originali con proporzioni fedeli (larghezza 2,6 m, altezza 2,05 m, tronconi da 3,4 m, piano a 1,074 m dalla base) e materiali originali (pietra, legno, corde riconoscibili; niente stiramenti ne' tinta scura). Fiume ristretto dolcemente attorno al ponte (w locale 2,45 m per ~26 m), tronconi a `L_end=6,2 m` poggiati sulle rive, nessuna rampa, piano a `H=0,66 m` raggiungibile con un salto, varco centrale 5,6 m, tavola 6,2 m, caduta in acqua con ritorno a ~10 s / ~36 m dal ponte. Percorsi di `TerritorioExtra` collegati ai nuovi estremi.
- **Camminata e camera**: velocita' base abbassata da 3,6 a **3,0 m/s**; dopo **4 s** consecutivi con "avanti" premuto sale a **4,3 m/s**; leggera oscillazione verticale della camera (headbob 0,038 m) sincronizzata col passo.
- **Mano realistica con oggetto**: generata dall'immagine Desktop `Mano con bracciale in pelle e pelliccia.png` (Rodin, 14.069 tris, texture 1024, 0,46 m) in `ManoBracciale_v01.glb`; visibile in prima persona davanti alla camera e in terza persona sul personaggio, impugna lo strumento equipaggiato (torcia, tavola, vaso, bastone, ecc.) e oscilla con il passo; fiamma torcia allineata alla cima della torcia impugnata.
- **Test reali**:
  - `test_missione_villaggio.tscn`: **`TEST_MISSIONE_VILLAGGIO_OK`** (tutte le voci, incluse casa/5 pecore, camminata 3,00 -> 4,30 m/s, camera e mano, domus buie con torcia, ponte a scala 1 con proporzioni 2,6x2,05x3,4 m, caduta in acqua e traversata con tavola);
  - GUT: **5 script, 36 test, 610 assert, tutti verdi**;
  - `test_phase1`: **PASS - 13 gruppi**;
  - `test_playground` legacy: **`TEST_PLAYGROUND_OK`**;
  - `check_godot_project.py`: **0 errori / 1 warning noto** su **790 file**; `check_scripts_compile.gd`: **167 script / 0 rotti**;
  - import pulito; smoke `village_demo` exit=0; `SHOT_RESULT: 0`; screenshot aggiornati in `C:\llm\out\vis\` (ponte fedele, casa pastore con pecore, domus buia con/senza torcia, mano con torcia/tavola/vaso/bastone).
- **Verifica completa**: **APK 263,8 MB** -> `Desktop\HistoriaKids-test-20261222-2129.apk` (276.620.458 byte).
- **Costi**: **~0,80 $ Replicate** (2 run Rodin, stima: casa pastore + mano) + **~0,38 $ Vast** (credito 3,75 -> 3,37 $; pod 67295400 acceso). Documenti aggiornati: `MISSIONE_SORGENTE.md`, `GAMEPLAY_SYSTEMS.md`, `GAME_DESIGN.md`, `TEST_PLAN.md`, `ASSET_CATALOG.md`, `ANALISI-2026-12-15.md`, `PROCEDURA.md`.

---

### Aggiornamento 22/12/2026 (settima revisione) - Casa del pastore vivibile, Pozzo notte, fuochi torri, Mappa, Energia, caricamento

- **Mano con oggetto**: migliorata la presa di torcia e corda nel viewmodel in prima persona.
- **Casa del pastore**: interno visitabile (`casa_pastore_interno.gd`) con focolare, pilastro dipinto, panche, mensole, anfore, stuoia, tetto in travi; ingresso dalla porta esterna e uscita da quella interna. Fumo dal tetto; madre con bambino (`MadreBambino.glb`, modello Rodin riggato 20 ossa/7 animazioni) fuori vicino alla pecora che entra in casa e va vicino al fuoco all'avvicinarsi del giocatore; contadino nuragico che zappa la terra, entra/esce di casa e dice "Chi è?" avvicinandosi (`casa_pastore_vita.gd`).
- **Pozzo di Santa Cristina**: di notte la camera interna e' buia (luci fisse spente, ambiente ridotto), serve la torcia accesa; l'oculo mostra cielo stellato con luna piena (texture giorno/notte).
- **Fuochi notturni sulle torri** (`fuoco_torre.gd`): piccoli sui nuraghe monotorre (Nuraghe, Nuraghe 2, Nuraghe 12), medio su Santu Antine, grande su Nuraghe Losa; spenti di giorno.
- **Santu Antine e Nuraghe Losa +30%%**: scala 1,40 -> 1,82 (modello e collisione), fuochi riposizionati, alberi Leccio Losa spostati.
- **HUD**: barra **Energia** in alto al centro (verde 100%% -> rossa verso zero): -3%% ogni 5 s di camminata, -5%% ogni 5 s di corsa massima; al 30%% avviso "Attenzione, devi riposare e mangiare" e musica drammatica (stato "pericolo"); da fermo +5%% ogni 10 s. Pulsante **MAPPA** di fianco a STRUMENTI con mappa quasi fullscreen (giocatore, nuraghi, capanne/case, domus, ponti, fiume, Monte Pulchiana, casa del pastore, Pozzo, obiettivi Missione 1 lampeggianti). STRUMENTI ingrandito, MENU invariato. Versione `v0.6.0` e FPS sotto il joystick.
- **Barra di caricamento** dal menu con caricamento threaded del villaggio e overlay con percentuale.
- **Test reali**:
  - `test_missione_villaggio.tscn`: **`TEST_MISSIONE_VILLAGGIO_OK`**;
  - `test_caricamento.tscn`: **`TEST_CARICAMENTO_OK`**;
  - GUT: **5 script, 36 test, 610 assert, tutti verdi**;
  - `test_phase1`: **PASS - 13 gruppi**; `test_playground`: **`TEST_PLAYGROUND_OK`**;
  - checker: **0 errori / 1 warning noto** su **808 file**; **173 script / 0 rotti**; import pulito; smoke `village_demo` exit=0; `SHOT_RESULT: 0`;
  - screenshot in `C:\llm\out\vis\`: HUD (Energia 100%%/30%%, MAPPA, STRUMENTI, versione/FPS), mappa, caricamento, fuochi torri (Nuraghe, Santu Antine, Losa), casa del pastore con fumo/personaggi, interni, Pozzo notte con luna piena, mano con strumenti.
- **Verifica completa**: **APK 267,5 MB** -> `Desktop\HistoriaKids-test-20261222-2331.apk` (280.481.367 byte).
- **Costi**: **~0,40 $ Replicate** (1 run Rodin, stima: madre con bambino) + **~0,74 $ Vast** (credito 3,37 -> 2,63 $; pod 67295400 acceso). Documenti aggiornati: `MISSIONE_SORGENTE.md`, `GAMEPLAY_SYSTEMS.md`, `GAME_DESIGN.md`, `TEST_PLAN.md`, `ASSET_CATALOG.md`, `ANALISI-2026-12-15.md`, `PROCEDURA.md`.

---

### Aggiornamento 23/12/2026 (ottava revisione) - Contadino con zappa da immagine e barra di caricamento fluida

- **Nuovo contadino con zappa**: il contadino che lavora davanti alla casa del pastore ora usa `assets/models/personaggi/ContadinoZappa.glb`, generato dall'immagine Desktop `Contadino sardo stilizzato con zappa-7.png` (Rodin), riggato (20 ossa) con 8 animazioni: idle, walk, run, jump, talk, pickup, saluta e la nuova **zappa** (colpo di zappa a terra, `tools/aggiungi_zappa.py`). Il modello include la zappa in mano (niente zappa procedurale); pesi del mantello sul retro sistemati per evitare fessure; scala 1,19 sul rig normalizzato (1,30 m -> ~1,55 m) e orientamento corretto verso il giocatore. Resta la routine: zappa davanti a casa, ogni tanto entra in casa, poi esce a zappare; se il giocatore si avvicina si gira e dice "Chi è?".
- **Barra di caricamento**: risolto il blocco apparente al 25%. L'avanzamento ora sale in modo fluido combinando il dato reale del loader con una crescita temporale, arriva al 100% con la scritta "Preparazione del villaggio nuragico..." e attende un frame prima di sostituire la scena; durante l'inizializzazione del villaggio l'overlay resta al 100%.
- **Test reali**: `test_missione_villaggio.tscn` **`TEST_MISSIONE_VILLAGGIO_OK`** (controlla anche che il contadino usi `ContadinoZappa.glb` con animazione `zappa`); `test_caricamento.tscn` **`TEST_CARICAMENTO_OK`**; GUT **5 script/36 test/610 assert verdi**; `test_phase1` **PASS - 13 gruppi**; `test_playground` **`TEST_PLAYGROUND_OK`**; checker **0 errori/1 warning** su **812 file**; **173 script/0 rotti**; import pulito; smoke exit=0; screenshot in `C:\llm\out\vis\` (contadino con zappa davanti alla casa, mappa, HUD, ecc.).
- **Verifica completa**: **APK 271,2 MB** -> `Desktop\HistoriaKids-test-20261223-1129.apk` (284.402.282 byte).
- **Costi**: **~0,40 $ Replicate** (1 run Rodin, stima: contadino con zappa) + **~0,45 $ Vast** (credito 2,57 -> 2,12 $; pod 67498894 acceso).


---

### Nona revisione (23/12/2026) - Nuraghe monotorre visitabile con scala e terrazza; ritocchi Missione 1

- **Nuraghe monotorre visitabile** (fedele alle immagini in `Desktop\nuraghe`): camera circolare a tholos con grandi conci arrotondati, **pavimento a lastre di pietra**, porta bassa con architrave monolitico, finestrino soprastante, due nicchie laterali con panca in pietra e fondo ribassato. Dalla camera, **senza corridoi**, si sale una **scala in pietra di 25 gradini** (pareti a conci, feritoia-panorama, cielo aperto in cima) fino alla **terrazza sommitale** lastricata con parapetto ad anelli, merli in pietra, portale della scala e **panorama reale del mondo di gioco** dall'alto. Ingresso dalla porta, uscita, discesa dalla terrazza e luci giorno/notte (di notte la camera e' buia: serve la torcia). La vecchia balaustra lignea della torre esterna e' stata rimossa e sostituita dalla terrazza in pietra.
- **Nuovi file**: `assets/models/nuraghe_visitabile/NuragheInterno_v01.glb` (3,7 MB, ~55k facce), `NuragheTerrazza_v01.glb` (0,58 MB, ~10k facce), `worlds/village/nuraghe_interno.gd`, `tools/crea_nuraghe_interno.py` (generatore Blender). Collisione esterna del Nuraghe ad anello con varco sulla porta, rampa liscia di salita per la scala, collisioni interne e della terrazza.
- **Missione 1 / ritocchi**: rimosso il riquadro marrone di terra zappata davanti al contadino; animazione `zappa` piu' ampia e visibile; pecore vincolate al cortile pianeggiante (griglia terreno 240x72, spianata piu' ampia) e test che verifica che non salgano sul pendio; consumi Energia aggiornati a **-15% ogni 5 s di camminata** e **-25% ogni 5 s di corsa massima**; nella schermata **Strumenti e inventario** la selezione di uno strumento chiude automaticamente la schermata.
- **Test reali**: `test_missione_villaggio.tscn` -> `TEST_MISSIONE_VILLAGGIO_OK` con il nuovo controllo `nuraghe monotorre visitabile`: camera, materiali, geometria, collisione ad anello, ingresso, **salita a piedi lungo la scala** (input avanti reale), arrivo in terrazza, discesa, uscita, luci giorno/notte; `test_playground.tscn` -> `TEST_PLAYGROUND_OK` (chiusura automatica inventario); `test_caricamento.tscn` -> `TEST_CARICAMENTO_OK`.
- **Screenshot in gioco**: `C:\llm\out\vis\` - `cn_interno.png` (camera con lastre, nicchie, porta, finestrino), `cn_scala_ingresso.png`, `cn_scala.png`, `cn_terrazza.png` (panorama dall'alto), `cn_terrazza_porta.png`, `cn_notte.png` (camera buia con luna dal finestrino), piu' `vis_nuraghe_*.png`.

- **Verifica completa finale**: import pulito; checker `0 errori / 1 warning noto` su **816 file**; **174 script / 0 rotti**; GUT tutti verdi; `test_phase1` **PASS - 13 gruppi**; `TEST_MISSIONE_VILLAGGIO_OK`; smoke `village_demo` exit=0; **APK 275,2 MB** (288.552.197 byte) -> `Desktop\HistoriaKids-test-20261223-1321.apk`.
- **Costi**: **0 \$ Replicate** in questa revisione (nuraghe ricostruito in Blender; il contadino con zappa era stato generato nella revisione precedente) + **~0,78 \$ Vast** (credito 2,12 -> 1,34 \$; pod 67498894 acceso).

---

### Decima revisione (23/12/2026) - Interni visitabili per Nuraghe 2, Nuraghe 12, Santu Antine e Losa

- **Nuraghe 2 e Nuraghe 12**: stesso interno visitabile del monotorre (camera a tholos con lastre, portale, finestrino, nicchie con panche, scala in pietra di 25 gradini, terrazza sommitale con parapetto, merli, portale e panorama del mondo, luci giorno/notte). Terrazze posizionate sulle rispettive sommita' (Nuraghe 2: scala terrazza 1.25/1.12/1.25 e offset; Nuraghe 12: scala 1.08 e offset), collisione esterna ad anello con varco porta.
- **Nuraghe Santu Antine**: 4 camere visitabili collegate da **3 corridoi in pietra** (`NuragheCorridoio_v01.glb`, grandi conci, volta a ogiva a corbelle, terra battuta, portali), con scale che portano alla camera del primo piano, poi a quella del secondo piano, e infine alla **terrazza sommitale grande** con parapetto merlato, portale e panorama. Percorso completo bidirezionale (ritorno camera2 -> corridoio1 -> camera1 verificato), collisione esterna ad anello sul profilo della facciata con varco porta.
- **Nuraghe Losa**: 2 camere visitabili con scala, **terrazza sommitale grande** con panorama; collisione esterna ad anello sul profilo con vestibolo d'ingresso incassato.
- **Nuovi file**: `NuragheCorridoio_v01.glb` (0,55 MB, 7.984 vertici), `NuragheTerrazzaGrande_v01.glb` (1,83 MB, 32.008 vertici), `worlds/village/nuraghe_complesso.gd`, `tools/crea_corridoio_nuragico.py`; aggiornati `nuraghe_interno.gd` (sommita'/scala/offset terrazza configurabili), `village_demo.gd` (costruzione complessi e collisioni), `crea_nuraghe_interno.py` (terrazza parametrica e variante grande). Terrazze posate sopra le sommita' originali senza tagli (nessuna compenetrazione).
- **Test reali**: `test_missione_villaggio.tscn` -> `TEST_MISSIONE_VILLAGGIO_OK` con i nuovi controlli `nuraghe monotorre 2 e 12` e `complessi visitabili` (Santu Antine 4 camere/3 corridoi/terrazza e Losa 2 camere/terrazza: transizioni complete, ritorni, collisioni, luci per zona giorno/notte); `test_playground.tscn` -> `TEST_PLAYGROUND_OK`; `test_caricamento.tscn` -> `TEST_CARICAMENTO_OK`; GUT **5 script / 36 test / 610 assert, tutti verdi**; `test_phase1` **PASS - 13 gruppi**; checker **0 errori / 1 warning noto** su **820 file**; **175 script / 0 rotti**; import pulito; smoke `village_demo` exit=0.
- **Screenshot in gioco** (`C:\llm\out\vis\nuraghes_tour\`): `cx_Nuraghe2_interno/terrazza`, `cx_Nuraghe12_interno/terrazza`, `cx_SantuAntine_camera1/camera3/corridoio1/terrazza/esterno`, `cx_Losa_camera1/terrazza/esterno`.
- **Verifica completa finale**: **APK 277,6 MB** (291.104.692 byte) -> `Desktop\HistoriaKids-test-20261223-1447.apk`.
- **Costi**: **0 $ Replicate** + **~0,65 $ Vast** (spesa totale -23,66 -> -24,31 $; credito 5,69 $ dopo ricarica; pod 67498894 acceso).

---

### Undicesima revisione (23/12/2026) - Ingresso Santu Antine, salto doppio, nuovo contadino, 6 oggetti della casa, fumo capanna, prima camera ocra con spirali

- **Ingresso Santu Antine**: la porta del modello e' sul bastione sinistro rivolto verso la capanna del Capotribu, non al centro del fronte. `village_demo.gd` (`_costruisci_complesso_visitabile`) accetta ora `porta_model: Vector2` e sposta varco della collisione ad anello, normale esterna e trigger d'ingresso sulla porta reale (Santu Antine `(-10.5, 6.97)` con `gap_half 0.060`; Losa `(0.0, 12.62)` con `gap_half 0.072`). Lo scalino visivo resta; si entra camminando o saltando. Verificato con cammino reale del player dall'esterno: `TEST_INGRESSO Santu entrato=true`, `TEST_INGRESSO Losa entrato=true` (`tests/test_santu_ingresso.gd/.tscn`).
- **Salto doppio**: `player.gd` introduce `DOUBLE_TAP_WINDOW = 0.32 s`: un tocco = salto normale (0,89 m nel test), due tocchi ravvicinati = salto di altezza doppia (1,64 m, velocita' calcolata per apice doppio `JUMP_FORCE^2 / GRAVITY`), si azzera atterrando; funziona anche con il pulsante touch (`Ui.consume_jump()`) ed e' pronto per le missioni future.
- **Nuovo contadino**: `assets/models/personaggi/ContadinoZappatore.glb` (4,35 MB, 18.008 vertici, 32.160 triangoli) generato con Replicate (`hyper3d/rodin`) da `Desktop\personaggi\contadino zappa.png` e `contadino zappa 2.png`: corpo (`Corpo`, alto 1,55 m) e zappa (`Zappa`) separati con origine all'impugnatura; animazione procedurale del colpo di zappa (rotazione zappa + busto) e camminata procedurale in `casa_pastore_vita.gd`. Il rig automatico deformava il modello, quindi niente skin/scheletro.
- **Aiuto contadino**: il vecchio `ContadinoZappa.glb` e' copiato in `assets/models/personaggi/AiutoContadino.glb` e posizionato in piazza come NPC "Aiuto contadino" a `Vector3(9.0, 0.0, 9.0)`.
- **Casa del pastore - 6 nuovi oggetti 3D** (Replicate `hyper3d/rodin`, preparati con `tools/prep_oggetti2.py`, sostituiscono tutti i vecchi oggetti bianchi/procedurali rimossi: pelli, cuscini, vasi/brocche OBJ, ceste, ciotole, fascio d'erbe, pentola, stuoia, vecchio focolare): `FocolareNuragico.glb` (3,77 MB), `BauleLegnoBronzo.glb` (3,61 MB), `VasoGrandeTerracotta.glb` (3,58 MB), `VasoDecoratoTerracotta.glb` (3,66 MB, 14.070 triangoli), `MacinaGranito.glb` (4,29 MB), `TelaioLegno.glb` (3,69 MB) in `assets/models/casa_pastore/`.
- **Capanna del Capotribu**: rimossa la colonna e la luce gialla (`ColonnaLuce`) sopra il tetto che sembrava una fiamma; resta l'etichetta con il nome. Fumo del tetto molto piu' visibile da lontano (piu' particelle, vita piu' lunga, scala maggiore).
- **Santu Antine, prima camera**: pietre delle pareti tinte **rosso ocra** (`nuraghe_complesso.gd`, set materiali dedicato `_materiali_cam1`) e **6 spirali neolitiche bianche** (2 grandi + 4 piccole) dipinte sulle pareti; altre camere e corridoi restano in pietra normale.
- **Test reali**: `test_missione_villaggio.tscn` -> `TEST_MISSIONE_VILLAGGIO_OK` (salto singolo 0,89 m / doppio 1,64 m, fumo capanna, indicatore senza ColonnaLuce, nuovi oggetti casa e assenza vecchi, ContadinoZappatore + zappa, AiutoContadino in piazza, spirali bianche + pietra ocra camera1, piu' tutti i test precedenti); `test_santu_ingresso.tscn` -> ingresso a piedi Santu Antine e Losa; GUT **5 script / 36 test / 610 assert, tutti verdi**; `test_phase1` **PASS - 13 gruppi**; checker **0 errori / 1 warning noto** su **858 file**; **177 script / 0 rotti**; import pulito; smoke `village_demo` exit=0.
- **Screenshot in gioco** (`C:\llm\out\vis\novita\`): `nv_casa1/casa2/casa_focolare` (6 oggetti), `nv_contadino_fronte/alza/zappa`, `nv_aiuto_contadino`, `nv_capanna_fumo/vicino`, `nv_santu_camera1_davanti/retro/lato` (ocra + spirali); anteprime modello `C:\llm\out\vis\split_prev2\`.
- **Verifica completa finale**: **APK 306,8 MB** (321.690.648 byte) -> `Desktop\HistoriaKids-test-20261223-1705.apk` (crescita dovuta ai 6 oggetti 3D e ai 2 modelli contadino).
- **Costi**: **~3,20 $ Replicate** (8 run Rodin riusciti: 2 contadino + 6 oggetti; i tentativi falliti per E003 non sono addebitati; stima ~0,40 $/run come revisioni precedenti) + **~1,21 $ Vast** (spesa totale -24,31 -> -25,52 $; credito 4,48 $; pod 67498894 distrutto su richiesta dell'utente, istanze residue 0, billing azzerato).

---

### Dodicesima revisione (23/12/2026) - Movimenti riggati, tessitrice, cibo e giaciglio, cortile Santu Antine, trasparenza uscite, erba secca

- **Contadino con zappa (`ContadinoZappatore.glb`)**: rig scheletrico 19 ossa con giunti misurati sulla posa e pesi per regione (zappa rigida nella mano destra); animazioni `idle`, `walk`, `talk`, `zappa` (`tools/rig_pose_umanoide.py`, `tools/anima_personaggi_pose.py`). `casa_pastore_vita.gd` usa le animazioni scheletriche e una locomozione con accelerazione/frenata, virata progressiva e velocita' animazione sincronizzata; niente piu' rotazioni rigide. Fuori si gira e dice "Chi e'?" avvicinandosi.
- **Notte del contadino**: di notte rientra da solo in casa e resta dentro davanti al fuoco; se il giocatore entra si gira verso di lui (`talk`/`idle`); al mattino esce e torna a zappare. Le **5 pecore del cortile** sono nascoste di notte e visibili di giorno (`monte_visitabile.gd`).
- **Tessitrice sarda (`Tessitrice_sarda_rig.glb`)**: riggata dal modello statico esistente (19 ossa) con `idle`, `walk`, `talk`, `tessere`; inserita dentro casa davanti al `TelaioLegno`, rivolta al telaio e animata (`casa_pastore_interno.gd`).
- **Madre con bambino**: dentro casa si muove verso il giocatore che entra, si gira verso di lui e parla (`walk`/`talk`/`idle`), poi torna al suo posto vicino al fuoco.
- **Cibo e tavoli**: `TavoloNuragico` con Banchetto/Pagnotta/Borraccia e `TavolinoRustico` con Formaggio (modelli da `Desktop\cibo` via Replicate + `prep_oggetti2.py`); ogni cibo e' un `ToolComponent` raccoglibile con MANO, aggiunto a **Strumenti e inventario** (`ToolCatalog` a 14 voci con icone 256 px) e pronto per gli usi futuri.
- **Giaciglio**: `Giaciglio.glb` in paglia e pelliccia in fondo alla sala tra le panche, con `GiaciglioInteragibile` (classe `Giaciglio`): di notte dormire porta al mattino e recupera l'energia; di giorno avvisa che non si ha sonno.
- **5 vasi in terracotta** nell'angolo sud-ovest (`VasoAngolo1..5`, scale/rotazioni varie, collisioni).
- **Santu Antine ridisegnato**: piano terra camera1 con scala al primo piano e due porte dei corridoi (`PortaCorridoio1/2`) che portano al nuovo **cortile all'aperto** (`Zona_cortile` a quota +32, pavimento in pietra, muro circolare con merli, due portali `VanoCortile_1/2`, luci, cielo reale); i due corridoi collegano camera1 <-> cortile. Primo piano camera2 solo camera con scala al secondo piano; secondo piano camera3 solo camera con scala alla terrazza. Nessun corridoio ai piani superiori.
- **Trasparenza ingressi/uscite**: in casa (`LuceEsternaPorta`), nuraghi monotorre/cloni/complessi (`FondoPorta`, `FondoCorridoio`, `TettoScala`, `FondoScala`, `VanoCorridoio`, `VanoCortile`, `FondoPortaTerrazza`) e domus (`PannelloUscitaTunnel`, rimossi i tappi dietro i tunnel) i pannelli sono in materiale alpha e diventano trasparenti avvicinandosi all'uscita, tornando opachi lontano.
- **Paesaggio**: erba verde solo entro i raggi di villaggio/nuraghi/case/monumenti; nelle zone lontane **erba secca alta giallina** (`ErbaSeccaAlta*`, MultiMesh) e **cespugli/arbusti** della macchia (`CespuglioLontano*`, `ArbustoLontano*`, sparsi e in 4 macchie).
- **Test reali**: `test_missione_villaggio.tscn` -> `TEST_MISSIONE_VILLAGGIO_OK` (28 `MV_OK`: contadino riggato/animato e walk, casa notte madre reattiva + contadino al fuoco + pecore nascoste/presenti, cibo raccolto e slot inventario, tessitrice al telaio, vasi, giaciglio, trasparenza casa/domus/nuraghi/Santu, nuovo Santu Antine con cortile e due corridoi); `test_phase1.tscn` -> `TEST_RESULT: PASS - 13 gruppi`; GUT **36 test / 36 passati**; checker **0 errori / 1 warning noto** su **896 file**; **178 script / 0 rotti**; import pulito; `test_santu_ingresso` -> Santu/Losa entrato=true; smoke `village_demo` exit=0.
- **Screenshot in gioco** (`C:\llm\out\vis\novita2\`): `nv_tavolo_grande`, `nv_tavolino`, `nv_tessitrice`, `nv_giaciglio`, `nv_vasi_angolo`, `nv_contadino_zappa`, `nv_contadino_cammina`, `nv_capanna_fumo`, `nv_santu_camera1_davanti/retro`, `nv_santu_porte_corridoi`, `nv_santu_cortile`, `nv_notte_contadino_fuoco`, `nv_erba_secca`; catture QA animazioni in `C:\llm\out\vis\qa_anim*\`.
- **Verifica completa finale**: **APK 337,5 MB** (353.886.109 byte) -> `Desktop\HistoriaKids-test-20261223-2002.apk`.
- **Costi**: **~3,60 $ Replicate** (9 run Rodin: 7 modelli cibo + 2 T-pose scartati perche' hanno mantenuto la posa; rig/animazioni fatti in Blender sul pod) + **~0,80 $ Vast** (spesa totale -25,52 -> -26,32 $; credito 3,68 $; pod 67572043 acceso).

---

### Tredicesima revisione (23/12/2026) - Fix crash su telefono: ottimizzazione memoria/texture e avvio villaggio

- **Sintomo**: il gioco partiva ma dopo ~20 s di cammino andava in crash con schermo nero. Misure sul pod: avvio villaggio in **21,3 s** e picco **RAM 1136 MB**; 255 texture tutte **lossless** (248,5 MB di `.ctex`), costruzione erba/cespugli in **12,1 s**.
- **Ottimizzazione texture** (`tools/ottimizza_import.py`, integrato in `pod_verifica.ps1` dopo il primo import): `compress/mode=2` (VRAM compressa S3TC/ETC2), `compress/normal_map=1` per le 77 normal map, `process/size_limit=1024` per 68 texture principali (nuraghi, pozzi, tombe, capanne, casa, terreno, personaggi principali) e **512 px per le altre 187**. Texture `.ctex` da **248,5 -> 93,4 MB** (−155 MB), APK da 337,5 a **181,0 MB**.
- **Ottimizzazione costruzione villaggio** (`village_demo.gd`): `_occupa`/`_libero` con griglia spaziale 4 m al posto della scansione lineare di tutti gli occupati; `_crea_erba` con tentativi ridotti, salto rapido dei set senza zona valida e quantita' erba secca ridotte (da 6350 a 4250 ciuffi); cespugli lontani ridotti (122 istanze). Avvio villaggio **21,3 s -> 7,15 s** e picco RAM **1136 -> 394 MB** (−65%). Verifica visiva con `capture_novita` invariata.
- **Export**: `pod_verifica.ps1` ora esporta in **release** (`--export-release "Android"`, fallback debug) con la stessa firma.
- **Verifica completa**: import pulito; `OTTIMIZZA_IMPORT: 255 texture | 68 a 1024 px | 187 a 512 px | 77 normal map | compress/mode=2`; checker **0 errori / 1 warning noto su 896 file**; **178 script / 0 rotti**; GUT **36/36**; `test_phase1` **PASS 13 gruppi**; `TEST_MISSIONE_VILLAGGIO_OK`; `TEST_INGRESSO` Santu/Losa entrato=true; smoke exit=0; screenshot player `SHOT_RESULT: 0`.
- **APK 181,0 MB** (189.760.185 byte) -> `Desktop\HistoriaKids-test-20261223-2109.apk` (contiene 93,4 MB di texture ETC2/S3TC, 59,8 MB di mesh, 22,8 MB di librerie native release).
- **Costi**: 0 $ Replicate + **~0,47 $ Vast** (spesa totale -26,32 -> -26,79 $; credito 3,21 $; pod 67572043 acceso).

---

### Quattordicesima revisione (23/12/2026) - Energia/riposo, torcia, oggetti, clone casa, fauna, cinghiali, audio notte, Pozzo, madre, fonti, focolai

- **Energia** (`ui.gd`): camminata **-9% / 5 s**, corsa massima **-16% / 5 s**; da fermo **10 s = +20%** con cooldown di **5 minuti** (muoversi azzera il conteggio); al 30% avviso e musica drammatica; cibi in Strumenti e inventario **+70%** (consumo, tetto 100%, nessun consumo a energia piena); **giaciglio = 100%** e mattino; a **0%** azzeramento progressi missione, ripristino strumenti/oggetti/interni e ripartenza dal **punto di inizio gioco** con energia 100%.
- **Torcia e pickup**: torcia accendibile solo a fuochi **accesi** (falò di notte/sempre accesi, fucina, focolare casa); capanna del Capotribu con **torcia + vaso**, camera del nuraghe monotorre con **tavola + pagnotta**, domus senza vaso; dialoghi/obiettivi/testi aggiornati.
- **Clone casa del pastore** (`casa_pastore_fiume.gd`): casa + interni clonati a `(62, -112)` tra fiume e Nuraghe 12, recinto in legno con **8 pecore dentro** e **5 fuori** attorno alla casa (nascoste di notte); ingresso/uscita funzionanti.
- **Fauna villaggio** (`fauna_villaggio.gd`): **6 pecore** sparse nel villaggio (visibili di giorno, nascoste e ferme di notte); di notte **15 cinghiali** aggressivi, ognuno con il **proprio percorso ad anello** (120 punti, corsie/fasi/verso distinti) che gira di continuo su tutto il perimetro; di giorno assenti/disattivati.
- **Cinghiale della seconda domus** (`CinghialeDomusFate`): avvicina e tocca il giocatore togliendo **5% energia**, poi aspetta **10 s**; **torcia accesa** o **bastone** lo allontanano; soluzione: accendere la torcia al **focolare dentro la casa del pastore** (`AccensioneTorciaFocolare`).
- **Pozzo di Santa Cristina**: collisione prismatica sagomata sul profilo esterno reale della torre (`CollisioneTorreBase`) + muri casa-vestibolo estesi fino all'innesto; dall'esterno il giocatore sbatte e si ferma senza entrare nei muri.
- **Madre con bambino**: nuovo `MadreBambino.glb` (Replicate da immagine 5, 30.149 triangoli, 1,30 m, 19 ossa, `idle`/`walk`/`talk`).
- **Audio notte**: `mus_notte.ogg` (musica paurosa: drone, dissonanze, rintocchi, battito) e `amb_notte.ogg` (grilli, vento, gufi lontani) al posto di `mus_mistero`/`amb_prato` di notte, senza uccellini; `AudioManager.set_notte()` allineato al ciclo; generati da `tools/genera_audio.py`.
- **Fonti nuragiche** (`FonteNuragica.glb`, 4,60 MB, 26.130 triangoli, da `Desktop\nuraghe\Fonte Nuragica in Pietra Antica.png`): 3 fonti con collisione e interazione **+30% energia** cliccando/interagendo (MANO/E), vicino a **Nuraghe 12** `(52,-68)`, **Nuraghe Losa** `(31,61)` e **fiume nord-ovest** `(-128,128)`; tetto 100%.
- **Focolari esterni** (`FocolareRustico.glb`, 4,82 MB, 18.089 triangoli, da `Desktop\oggetti\Focolare Rustico con Pietre e Fiamme.png`): sostituiscono i 13 focolari procedurali (`falo_nuragico.gd`) con massi/ciocchi/braci 3D; restano fiamma animata, luce, collisione e accensione torcia.
- **Indicazioni/suggerimenti aggiornati**: avviso HUD al 30%, riga permanente `SuggerimentoEnergia` ("fonte +30% - cibo +70% - riposo 10 s +20% - giaciglio 100%"), sottotitolo inventario, pannello pausa, prompt delle fonti, toast giaciglio, dialogo Capotribu, suggerimenti missione (`FASI_MAIN`), nota menu principale.
- **Verifica completa**: import pulito; `OTTIMIZZA_IMPORT: 261 texture | 68 a 1024 px | 193 a 512 px | 79 normal map | compress/mode=2`; checker **0 errori / 1 warning noto** su **918 file**; **183 script / 0 rotti**; GUT tutti verdi; `test_phase1` **PASS - 13 gruppi**; `test_missione_villaggio` **`TEST_MISSIONE_VILLAGGIO_OK`** con **34 `MV_OK`**; `TEST_INGRESSO` Santu/Losa entrato=true; smoke `village_demo` exit=0; screenshot player `SHOT_RESULT: 0`; misura headless villaggio **7,45 s / 402,3 MB** (era 7,15 s / 394 MB).
- **APK 184,2 MB** (193.143.197 byte) -> `Desktop\HistoriaKids-test-20261223-2306.apk`.
- **Costi**: **~1,20 $ Replicate** (3 run Rodin: madre con bambino, fonte nuragica, focolare rustico; stima ~0,40 $/run come revisioni precedenti) + **~0,84 $ Vast** (spesa totale -26,79 -> -27,63 $; credito 3,21 -> 2,37 $; pod 67572043 acceso).

---

### Aggiornamento 26/12/2026 - Pubblicazione build 1.0.0: R2, Web HTML5 e APK release firmato

- **Export preset** (`godot/export_presets.cfg`): package Android definitivo **`it.historiakids.game`**, `version/name="1.0.0"`, `version/code=1` (Web: single-thread, niente GDExtension). Il pod riceve la firma release da uno script che legge la keystore locale fuori dal repo; nel repository non sono salvate password.
- **Keystore release** (nuova, RSA 2048, validita' 10.000 giorni, alias `historiakids`): salvata sul PC in `C:\\llm\\historiakids-release\\historiakids-release.keystore` (2756 byte) con password in `C:\\llm\\historiakids-release\\keystore.txt`, fuori dal repository. **Backup obbligatorio**: senza keystore non si potranno firmare aggiornamenti con lo stesso package.
- **Export Web HTML5** (release, single-thread, 191 MB): `index.html` 5,4 KB, `index.js` 277 KB, `index.wasm` 30,5 MB, `index.pck` 159,9 MB, audio worklet, icone. File locale `Desktop\\HistoriaKids-web-1.0.0.zip` (131,1 MB) e cartella `C:\\llm\\out\\release-1.0.0\\web\\`.
- **Export APK Android** (release firmato): **193.329.269 byte (184,4 MB)** -> `Desktop\\HistoriaKids-1.0.0.apk`; `apksigner verify`: v2 e v3 OK, certificato `CN=HistoriaKids, OU=HistoriaKids, O=HistoriaKids, L=Sardegna, C=IT`, SHA-256 `50a4410da5ecbf707afad6b7e766da615ba0e3f0d09033efe6501ea728b1e0cf`; `aapt2`: package `it.historiakids.game`, versionCode 1, versionName 1.0.0, minSdk 24 (Android 7.0), targetSdk 36, `native-code: arm64-v8a`, permesso `android.permission.INTERNET`.
- **Cloudflare R2**: bucket `historia-app`, URL pubblico `https://pub-268bd6e938cc488ca796010bdbb2f640.r2.dev`. CORS impostato dal dashboard e verificato con curl (GET 200 con `Access-Control-Allow-Origin: *` ed `Expose-Headers`; preflight OPTIONS 204 con `GET, HEAD`). Caricati: `web/` (9 file, Content-Type `application/wasm` per il wasm e `application/octet-stream` per il pck) e `apk/HistoriaKids-1.0.0.apk` (`application/vnd.android.package-archive`). Tutti gli HEAD pubblici rispondono 200 con Content-Length corretto.
- **Test reale del gioco Web live** (Chrome headless via CDP su `https://pub-...r2.dev/web/index.html`): Godot Engine 4.8.stable, WebGL2 attivo, `Build configuration: Emscripten 6.0.12, single-threaded, no GDExtension support`, **0 errori console**, menu principale renderizzato correttamente (screenshot `C:\\llm\\out\\release-1.0.0\\web-live-test.png`).
- **Test sul pod**: import pulito; `OTTIMIZZA_IMPORT: 263 texture | 68 a 1024 px | 195 a 512 px | 79 normal map | compress/mode=2`; checker **0 errori / 1 warning noto** su **936 file**; **191 script / 0 rotti**; GUT tutti verdi; `test_phase1` **PASS - 13 gruppi**; smoke `village_demo` exit=0.
- **Da fare sul portale**: inserire in Lovable le variabili `VITE_GAME_URL=https://pub-268bd6e938cc488ca796010bdbb2f640.r2.dev/web/index.html`, `VITE_APK_URL=https://pub-268bd6e938cc488ca796010bdbb2f640.r2.dev/apk/HistoriaKids-1.0.0.apk`, `VITE_APK_VERSION=1.0.0`, `VITE_APK_FILENAME=HistoriaKids-1.0.0.apk`, `VITE_ANDROID_REQUIREMENTS=Android 7.0 o superiore (arm64)` e fare **Publish**.
- **Costi Vast**: credito 5,57 -> 5,31 USD durante la sessione (pod 68146205 acceso, ~0,33 USD/h; include 2 istanze guaste distrutte).

---

### Aggiornamento 26/12/2026 (sera) - Qualità grafica Web: Prestazioni / Normale (solo build Web)

- **Impostazioni Web** (`ui/main_menu.gd`): nella build Web (e solo Web) il pannello Impostazioni mostra **Qualità grafica** con due pulsanti **Prestazioni** (default) e **Normale**; su Android la riga non compare e il gioco resta invariato. Scelta salvata in `GameState.settings["web_graphics"]` (`"performance"`/`"normal"`), con nuovo test GUT in `tests/gut/test_core.gd`.
- **Modalità Prestazioni** (attiva su Web quando selezionata):
  - scala risoluzione 3D `Viewport.scaling_3d_scale = 0.68` (HUD a risoluzione piena);
  - ombre del sole disattivate (`Sole.shadow_enabled = false`, distanza ombre 45 m in Normale 90 m);
  - shader cielo (`cielo.gdshader`, uniform `prestazioni`): nuvole con un solo rumore invece di 5 fbm a 4 ottave, niente stelle/mare lunare/shooting star;
  - culling per distanza (`visibility_range_end`): interni (casa, nuraghi, domus, pozzo) max 38 m, erba/fiori/felci 52 m, cespugli/arbusti 85 m, altre mesh in base al raggio AABB (70-180 m, monumenti enormi sempre visibili);
  - erba del villaggio dimezzata già in `_crea_erba` (50% delle istanze), MultiMesh erba/cespugli di monte e spiaggia al 60%;
  - luci Omni/Spot con distance fade 30-55 m.
- **Test e build sul pod 68159437** (Svezia, RTX 4090): checker **0 errori / 1 warning noto** su **936 file**; **191 script / 0 rotti**; GUT **tutti verdi** (incluso nuovo test qualità Web); `test_phase1` **PASS - 13 gruppi**; smoke `village_demo` exit=0; export Web 191 MB (`index.pck` 167.622.552 byte) caricato su R2 `web/`.
- **Verifica live in Chrome headless**: pannello Impostazioni mostra "Qualità grafica Prestazioni / Normale", default Prestazioni selezionato, click su Normale e ritorno a Prestazioni evidenziano correttamente la scelta (screenshot in `Desktop\\HistoriaKids-1.0.0\\web-quality-test\\q2-q4`); Missione 1 si avvia in Prestazioni e il villaggio viene renderizzato con HUD e personaggi (screenshot `g3-gioco.png`), nessun errore JS bloccante (solo avviso pointer lock in headless e warning Godot gzip/material gi\u00e0 esistenti). La misura FPS su GPU reale va fatta dal browser dell'utente: il Chrome headless usa SwiftShader (software) e segna 1 FPS in entrambe le modalit\u00e0.
- **File aggiornati sul PC**: `Desktop\\HistoriaKids-1.0.0\\web\\`, `Desktop\\HistoriaKids-web-1.0.0.zip` (nuova build Web); APK 1.0.0 invariato.
- **Costi Vast**: credito 5,10 -> 4,83 USD in questa sessione (include tentativi falliti Bulgaria/Irlanda/Francia/Germania e pod 68159437 acceso a 0,467 USD/h).

---

### Aggiornamento 26/12/2026 (notte) - Prestazioni Web: seconda ottimizzazione e diagnosi hardware del PC

- **Sintomo utente**: build Web ancora lenta, blocchi continui, musica a scatti, alto consumo CPU e memoria.
- **Diagnosi sul PC dell'utente**: scheda video **Intel(R) HD Graphics 3000** (driver 9.17.10.4459), RAM totale **6 GB**; Chrome (anche visibile, non headless) dichiara come renderer WebGL **`ANGLE (Microsoft, Microsoft Basic Render Driver ... Direct3D11)`** = rendering software WARP, nessuna accelerazione GPU. In queste condizioni il rendering 3D gira sulla CPU e spiega CPU alta, scatti e stutter audio.
- **Seconda ottimizzazione solo Web Prestazioni** (file: `game_state.gd`, `village_demo.gd`, `ciclo_giorno_notte.gd`, `fauna_villaggio.gd`, `audio_manager.gd`):
  - scala 3D **0,55** (era 0,68), **Engine.max_fps = 30** in Prestazioni (0 in Normale);
  - culling: interni 24 m, mesh 38-95 m in base al raggio AABB, erba/fiori/felci 36 m, cespugli 60 m, canneti/altre MultiMesh 65 m; terreno/mare/montagne/quinte esclusi dal culling; erba villaggio al **35%** (era 50%), MultiMesh fuori villaggio al 40%;
  - luci Omni/Spot decorative con raggio ridotto a **4-5 m** (torcia del giocatore invariata); niente distance fade;
  - particelle (CPU/GPU) al **35%** del quantitativo; niente uccelli; cinghiali notturni **15 -> 5**;
  - ciclo giorno/notte aggiornato ogni 0,5 s, nuvole statiche (uniform `tempo` non aggiornato), radiance sky 32 px, riflessi cielo e nebbia disattivati;
  - riverberi audio disattivati sui bus SFX/Footsteps/Ambience.
- **Test pod 68159437**: GUT **43/43 test passati** (incluso `test_qualita_grafica_web_default_e_persistenza`), `test_phase1` **PASS 13 gruppi**, checker **0 errori / 1 warning noto** su 936 file, **191 script / 0 rotti**, smoke `village_demo` exit=0, export Web 191 MB (`index.pck` 167.624.568 byte) caricato su R2 `web/`.
- **Verifica live Chrome headless** (SwiftShader software): Missione 1 si avvia in Prestazioni e il villaggio viene renderizzato (screenshot `Desktop\\HistoriaKids-1.0.0\\web-quality-test2\\g3-gioco.png`), nessun errore bloccante. Su questo PC il test visibile conferma renderer software Microsoft Basic Render Driver.
- **File aggiornati**: `Desktop\\HistoriaKids-1.0.0\\web\\`, `Desktop\\HistoriaKids-web-1.0.0.zip`; APK 1.0.0 invariato.
- **Costi Vast**: pod 68159437 acceso a 0,443-0,467 USD/h; credito ~4,8 USD.

### Aggiornamento 26/12/2026 (notte, Ultra-compatibile) - Rilevamento renderer software e modalità Ultra

- **Rilevamento automatico** (`game_state.gd`): su Web legge il renderer WebGL via `JavaScriptBridge.eval` (`WEBGL_debug_renderer_info`); se contiene `swiftshader`, `basic render driver`, `llvmpipe`, `softpipe`, `software` o `microsoft basic` imposta `web_renderer_software = true` e la qualità effettiva diventa **Ultra** (default `web_graphics_mode = "auto"`; con GPU hardware il default resta Prestazioni). Stampa di log: `WEB_QUALITA: renderer_software=... modo=...`.
- **Impostazioni Web**: tre pulsanti **Ultra / Prestazioni / Normale**; su questo PC (`Intel HD Graphics 3000`, Chrome con `Microsoft Basic Render Driver`) il test live ha mostrato `WEB_QUALITA: renderer_software=true modo=ultra`, avviso automatico nel menu principale ("Accelerazione grafica non disponibile: modalità Ultra-compatibile attiva...") e pulsante Ultra selezionato all'apertura delle Impostazioni.
- **Ultra-compatibile**: scala 3D **0,35**, **20 FPS** max; culling mesh 24-48 m (interni 16 m), erba/fiori/felci 22 m e erba villaggio al **18%** (MultiMesh altre zone al 20%); cespugli 35 m, canneti/altre MultiMesh 38 m; luci decorative raggio 1,5-2 m; particelle al **15%**; niente nuvole nello shader cielo (gradiente semplice); 3 cinghiali notturni; niente uccelli; niente riflessi/nebbia/riverberi.
- **Verifica build** (pod 68159437): GUT **tutti verdi** (43 test, incluso auto-rilevamento), test Fase 1 PASS 13 gruppi, checker 0 errori/1 warning su 936 file, 191 script/0 rotti, smoke exit=0, export Web 191 MB (`index.pck` 167.627.000 byte) caricato su R2.
- **Test live Chrome headless (SwiftShader software)**: menu con avviso, Impostazioni con Ultra selezionato, Missione 1 avviata e renderizzata in Ultra (screenshot `Desktop\\HistoriaKids-1.0.0\\web-quality-test3\\g3-gioco.png`); FPS misurato 2 FPS in SwiftShader (software puro, non rappresentativo di un PC con GPU). Su questo PC il gioco Web resta limitato dal rendering software: consigliato APK Android o PC con GPU.
- **Costi Vast**: pod 68159437 acceso (~0,44-0,47 USD/h).

---

### Aggiornamento 26/12/2026 (notte) - Visita Divulgativa (Web ?modo=visita + APK 1.1.0) e portale con login obbligatorio

- **Modalità Visita Divulgativa** (`GameState.modo_visita`, `village_demo.gd`, `guida_visita.gd`, `visita_hud.gd`, `main_menu.gd`, `ui.gd`, `player.gd`, `monte_visitabile.gd`):
  - stesso mondo del villaggio ma senza missioni, energia, inventario, strumenti, animali aggressivi, lotti, NPC/collectible di gioco, salvataggio progressi; player congelato dietro overlay iniziale "Inizia la visita" (sblocca anche l'audio del browser);
  - **12 guide** (`GuidaVisita`) davanti ai monumenti: Nuraghe monotorre, Santu Antine, Losa, Pozzo Santa Cristina, Pozzo Su Tempiesu, Tomba dei giganti, Domus de Janas (inizio), Domus delle Fate, Necropoli di domus, Capanna del Capotribù/fucina (stessa struttura), Casa del pastore Monte Pulchiana, Casa del pastore vicino al fiume; ogni guida ha nome, titolo, testo divulgativo e percorso audio `res://assets/audio/visita/<id>.ogg` (voce assente per ora: pulsante Ascolta disabilitato e avviso "Voce in preparazione");
  - HUD visita con pannello testo, pulsante Ascolta (o tasto E), mappa, pausa con ritorno al menu, qualità grafica Web a 3 modalità, controlli touch (joystick + salto);
  - accesso da menu principale (voce "Visita Divulgativa", anche nell'APK Android) e su Web con `?modo=visita` (default Normale su PC con GPU, Ultra su renderer software).
- **APK Android 1.1.0**: package `it.historiakids.game`, versionCode **2**, versionName **1.1.0**, 193.375.017 byte, firma v2/v3 con stessa keystore (SHA-256 `50a4410d...`), minSdk 24, targetSdk 36, arm64-v8a, permesso INTERNET; include la voce "Visita Divulgativa". File `Desktop\\HistoriaKids-1.1.0.apk`; da caricare in `apk/HistoriaKids-1.1.0.apk`.
- **Web 1.1.0**: export 191 MB (`index.pck` 167.659.604 byte), include gioco + visita via `?modo=visita`; caricato su R2 `web/`.
- **Test Godot (pod 68159437)**: checker **0 errori / 1 warning noto** su **943 file**; **194 script / 0 rotti**; GUT **tutti verdi** (incluso test default visita Normale/Ultra); `test_phase1` PASS 13 gruppi; smoke `village_demo` exit=0; nuovo `tests/test_visita.tscn` -> **TEST_VISITA_OK (17 controlli)**.
- **Portale (`historiapp`)**: nuova route `/visita` con `VisitPage`; `RequireAuth` blocca `/gioca`, `/scarica`, `/visita` per chi non è autenticato (schermata Accesso riservato con Accedi/Registrati); voce "Visita" in navigazione; `VITE_VISIT_URL` con fallback a `VITE_GAME_URL?modo=visita`; aggiornato testo registrazione. Verifiche locali: `tsc --noEmit` OK, `vite build` OK, test **17 passati / 2 saltati**. Da pushare su GitHub/Lovable e Publish.
- **Da fare sul portale Lovable**: aggiornare `VITE_APK_URL=https://pub-268bd6e938cc488ca796010bdbb2f640.r2.dev/apk/HistoriaKids-1.1.0.apk`, `VITE_APK_VERSION=1.1.0`, `VITE_APK_FILENAME=HistoriaKids-1.1.0.apk`; pubblicare dopo il sync del codice.
- **Verifica live portale** (dopo Publish, 26/12/2026): da non autenticato `/gioca`, `/scarica`, `/visita` mostrano "Accesso riservato" con Accedi/Registrati; con account di test il login porta a `/account`, `/gioca` incorpora `web/index.html`, `/visita` incorpora `web/index.html?modo=visita`, `/scarica` mostra link e dettagli APK **1.1.0** (`HistoriaKids-1.1.0.apk`); 0 errori console. Corretta la formulazione della schermata Accesso riservato (commit `389775f`, da ripubblicare da Lovable).
- **Guide visibili nella visita + mouse click/ESC**: il culling Web Ultra (24 m) nascondeva le guide lontane (la più vicina allo spawn, Nuraghe monotorre, è a 32,8 m); ora guide ed etichette sono escluse dal culling e l'HUD mostra "Guida più vicina: ... (distanza)" quando nessuna guida è nel raggio (`TEST_VISITA_OK` aggiornato a 19 controlli). Su Web il pointer lock non viene più richiesto all'avvio: si attiva con un clic sul gioco, ESC libera il mouse (con hint in HUD visita), e l'iframe del portale ha `allow="...; pointerlock"` (commit historiapp `83e9f81`). Trasferimento Web compresso gzip su R2 (~131 MB invece di 191 MB) verificato in Chrome; testi portale aggiornati sul primo caricamento (commit `6381052`).

### Aggiornamento 27/12/2026 - Build 1.2.0: Android prima persona di default, niente scelta vista, Visita con Luca/Sofia e guide che salutano

- **Android / Impostazioni**: su mobile (`OS.has_feature("mobile")`) la vista predefinita è **Prima persona**; su desktop/Web resta Terza persona. La vista si sceglie solo in **Impostazioni → Vista** (`GameState.default_camera_mode`, default `camera_mode=""`); cliccando **Missione 1** non compare più il pannello "Come vuoi esplorare?" (`_request_missione_1` chiama direttamente `_start_missione_1`). Test GUT aggiornati (`test_menu_impostazioni_vista_e_personaggio`, `test_missione_non_chiede_vista`).
- **Visita Divulgativa – scelta personaggio**: nell'overlay iniziale "Inizia la visita" ci sono i pulsanti **Luca / Sofia**; la scelta aggiorna subito il modello del visitatore tramite `GameState.set_character` (funziona sia in APK Android sia in HTML5, incluso `?modo=visita`).
- **Guide**: tutte le 12 guide usano ora modelli riggati/animati (Contadino nuragico, Capotribù, Viandante/Pellegrino, Artigiana, Aiuto contadino/Contadino, Fabbro, Pastore antico); in attesa stanno in `idle` e rivolte in avanti; quando il visitatore si avvicina (≤ ~10 m) la guida **si gira verso di lui** e riproduce in loop l'animazione di saluto/gesto con le braccia (`saluta`, per il Fabbro `work`); si ferma e torna in attesa quando il visitatore si allontana. Durante l'audio usa `talk` se disponibile.
- **Test pod 68219757** (RTX 5060 Ti, 0,095 USD/h): checker **0 errori / 1 warning noto** su 943 file; **194 script / 0 rotti**; GUT **43/43**; `test_phase1` PASS 13 gruppi; smoke `village_demo` exit=0; `test_visita` -> **TEST_VISITA_OK (25 controlli)** (12 guide con animazione saluto, scelta Luca/Sofia applicata, guida che saluta vicino e torna in attesa lontano).
- **Build 1.2.0**: Web 192 MB (caricata su R2 `web/`); APK release `it.historiakids.game` versionCode **3**, versionName **1.2.0**, 193.952.548 byte, firma v2/v3 stessa keystore SHA-256 `50a4410d...`, minSdk 24, targetSdk 36, arm64-v8a; file `Desktop\\HistoriaKids-1.2.0.apk`; da caricare in `apk/HistoriaKids-1.2.0.apk`. Portale `.env` aggiornato a 1.2.0 (commit historiapp `fecca42`), richiede Publish Lovable.
- **Costi Vast**: pod 68219757 acceso a 0,095 USD/h.

### Aggiornamento 27/12/2026 - Mappa Parte 1: 4 Giudicati sardi, tutte le costruzioni segnate, mappa ingrandita

- **Riferimento**: mappa `Giudicati_sardi_2.svg` (Wikimedia Commons, CC BY-SA) con i quattro Giudicati: **Gallura** (nord-est), **Torres** (nord-ovest), **Arborea** (centro-ovest), **Calari** (sud/est). Le costruzioni già presenti nel gioco restano nella parte centrale del territorio.
- **Mappa 2D** (`ui/mappa_gioco.gd`): confini ingranditi a `(-180,-275)..(360,265)`; sfondo mare; 4 zone colorate (blu/viola/verde/arancione) con confini e nomi grandi; spiaggia a nord indicata come "Spiaggia (nord)" fuori dal fiume; etichette geografiche esistenti mantenute.
- **Tutte le costruzioni segnate**: nuraghi (monotorre, 2, 12, Santu Antine, Losa), pozzi sacri (Santa Cristina, Su Tempiesu), tombe dei giganti (2), Domus de Janas/Fate/necropoli, case del pastore (monte e fiume), capanne e Capanna del Capotribù/fucina, fonti nuragiche (3), ponti, Monte Pulchiana, più nuovi simboli per tombe (dolmen), fonti (goccia) e guide della Visita (punto dorato). Obiettivi Missione 1 invariati.
- **Build 1.2.1**: Web 194 MB circa e APK `it.historiakids.game` versionCode **4**, versionName **1.2.1**, 193.956.644 byte, firma v2/v3 stessa keystore; file `Desktop\\HistoriaKids-1.2.1.apk`. Portale `.env` aggiornato a 1.2.1 (commit historiapp `89798ea`), richiede Publish.
- **Test**: `check_scripts_compile`: 194 script / 0 rotti; smoke `village_demo` ok. (La verifica visiva della mappa è in corso in Chrome.)

### Aggiornamento 27/12/2026 - Mappa corretta + scelta area (Giudicato) prima di giocare, build 1.3.0

- **Mappa corretta** (`ui/mappa_gioco.gd`): tutte le costruzioni realizzate sono nel territorio della **Gallura**; Torres, Arborea e Calari sono vuote (da popolare). Il **fiume** scorre lungo il **perimetro esterno** della mappa e lungo i **confini interni** delle 4 aree (non più il quadrato attorno al villaggio). La **spiaggia a nord** è disegnata **fuori dal territorio/mappa**, in mare oltre il fiume perimetrale, con etichetta "Spiaggia a nord · fuori mappa".
- **Catalogo aree** (`core/world/zone_catalog.gd`, `ZoneCatalog`): 4 Giudicati (Gallura, Torres, Arborea, Calari); solo Gallura disponibile con scena `res://worlds/village/village_demo.tscn`; le altre 3 hanno scena vuota e stato "In arrivo".
- **Scelta area prima di iniziare** (`ui/main_menu.gd`, `game_state.gd`): cliccando **Missione 1**, **Visita Divulgativa** o nuova partita si apre il pannello **"Scegli l'area di gioco"** con 4 card colorate; Gallura avvia il caricamento della sua scena, le aree in arrivo mostrano "area in arrivo, sarà popolata prossimamente" senza caricare nulla. La zona scelta è salvata in `GameState.zona_selezionata` e nel salvataggio; si carica solo la scena dell'area scelta (`GameState.scena_zona_corrente()`). Aggiornati i test GUT (`test_scelta_area_giudicati_e_missione_senza_vista`).
- **Build 1.3.0**: Web 194 MB circa, APK `it.historiakids.game` versionCode **6**, versionName **1.3.0**, 193.965.001 byte, firma v2/v3 stessa keystore; file `Desktop\\HistoriaKids-1.3.0.apk`; portale `.env` aggiornato a 1.3.0 (commit historiapp `4cea255`).
- **Test pod 68219757**: checker/compile **195 script / 0 rotti**; GUT **43/43**; `test_visita` **TEST_VISITA_OK (25 controlli)**; export Web + APK riusciti.

### Aggiornamento 27/12/2026 - Mappa 1.3.1: 4 aree di grandezza simile + fiume da sud di Calari al Ponte antico

- **Aree più uguali** (`ui/mappa_gioco.gd`): nuovi poligoni per Gallura (155.650 unità²), Torres (~147.000), Arborea (~138.000), Calari (~136.000); tutte le costruzioni restano in Gallura (verificato che nuraghi, pozze, tombe, domus, case, capanne, fonti compresa Fonte FiumeNO a -128,128, ponti compreso Ponte ovest a 42,-152 e Monte Pulchiana siano dentro Gallura). Mappa ingrandita a `(-545,-260)..(440,565)`.
- **Fiume verso il Ponte antico**: aggiunta polilinea `RIVER_PONTE_ANTICO` da sud di Calari `(135,552)` fino al Ponte antico `(152,82)` (che ora è di nuovo sopra il fiume segnato in mappa), con etichetta "Fiume → Ponte antico". Fiume perimetrale e confini interni aggiornati ai nuovi poligoni; spiaggia nord sempre fuori dal territorio/mappa.
- **Build 1.3.1**: Web e APK `it.historiakids.game` versionCode **7**, versionName **1.3.1**, 193.965.001 byte, firma v2/v3; file `Desktop\\HistoriaKids-1.3.1.apk`; portale `.env` aggiornato a 1.3.1 (commit historiapp `a908a42`).
- **Test**: compile **195 script / 0 rotti**; export Web + APK riusciti.
- **Costi Vast**: pod 68159437 acceso (~0,44-0,47 USD/h).

### Aggiornamento 27/12/2026 - Build 1.4.0: area Torres, mappa per area, visita, inventario e capanne

- **Area Torres** (`worlds/torres/`, `core/world/zone_catalog.gd`, `ui/main_menu.gd`): nuova scena dedicata `torres_demo.tscn` con la **Montagna di Torres** sul lato basso/sud del Giudicato (raggio 104, altezza 96: piu' grande e alta del Monte Pulchiana 78/64), **2 sentieri** dal basso fino alla vetta, **4 domus** (2 sul sentiero Ovest e 2 sul sentiero Est), **nuraghe monotorre** con interno visitabile sulla sommita' piu' alta, alberi/rocce/erba/fiori, fuochi e cartelli. Torres e' ora selezionabile dal menu; scena e' caricata solo per l'area scelta.
- **Mappa solo area selezionata** (`ui/mappa_gioco.gd`, `ui/ui.gd`, `ui/visita_hud.gd`): premendo MAPPA si vede SOLO il Giudicato scelto, ingrandito a tutto pannello (poligono colorato, fiume di confine, fiumi interni ritagliati, marker filtrati, titolo dinamico "Mappa di Gallura/Torres" e "Mappa della visita - Torres"). Verificato con screenshot di Torres e Gallura.
- **Guida della Visita** (`components/visita/guida_visita.gd`): corretto l'orientamento (il target globale veniva applicato come rotazione locale sopra la rotazione iniziale della guida); ora la guida si gira davvero verso il visitatore e fa piccoli movimenti di respiro/oscillazione. `test_visita`: 29 controlli OK inclusa la direzione dello sguardo.
- **Prima persona default e scelta personaggio** (`core/game_state/game_state.gd`, `ui/main_menu.gd`, `ui/visita_hud.gd`): vista predefinita **Prima persona** su tutte le piattaforme; scelta **Luca/Sofia** spostata nelle **Impostazioni**. In prima persona non compare nessun popup personaggio (visita e missioni); in terza persona compare la scelta Luca/Sofia (overlay visita + popup menu). Aggiornati GUT (`test_controls` 44/44, 722 asserzioni) e `test_missione_villaggio`.
- **Strumenti e inventario** (`ui/ui.gd`): gli slot vengono creati una sola volta all'avvio con icone gia' caricate; all'apertura si aggiornano solo testi/colori (niente ricreazione della griglia), con navigazione immediata frecce/WASD, Invio/E per equipaggiare e scorrimento automatico sullo slot selezionato. Nuovo test GUT dedicato; verificato con screenshot.
- **Capanna2_v01** (`assets/models/Capanna2_v01.glb`, `tools/ripara_capanna2.py`, `docs/asset-capanna2/SCHEDA.md`): chiuso lo spacco residuo sul retro (~80-82 gradi) con settore di parete duplicato/ruotato; verifica raycast Blender: unico varco a 256-278 gradi (ingresso principale), resto del perimetro chiuso.
- **Test finali pod 68302802**: import OK; checker progetto 0 errori (1 warning GUT); **200 script / 0 rotti**; GUT **44/44 (722 asserzioni)**; `test_visita` **TEST_VISITA_OK (29 controlli)**; `test_torres` **TEST_TORRES_OK (19 controlli)**; `test_missione_villaggio` **TEST_MISSIONE_VILLAGGIO_OK**.
- **Build 1.4.0**: Web (`web.zip` 137.636.520 byte) e APK release `it.historiakids.game` versionCode **8**, versionName **1.4.0**, 193.487.821 byte, firma v2/v3 stessa keystore; file `C:\llm\out\release-1.4.0\`, `Desktop\\HistoriaKids-1.4.0.apk`, `Desktop\\HistoriaKids-web-1.4.0.zip`; portale `.env` aggiornato a 1.4.0 (commit historiapp `2423cfa`), richiede Publish Lovable.
- **Costi Vast**: pod 68302802 acceso a 0,10 USD/h (credito 2,93 USD al momento della build).
### Aggiornamento 27/12/2026 - Build 1.4.1: 10 guide in Gallura, freccia direzione e tipologia monumento

- **Guide in Gallura ridotte a 10**: rimosse le guide di **Nuraghe Losa** e **Casa del pastore vicino al fiume**; restano: Nuraghe monotorre, Santu Antine, Pozzo di Santa Cristina, Pozzo Su Tempiesu, Tomba dei giganti, Domus de Janas, Domus delle Fate, Necropoli di domus, Capanna del Capotribu/fucina, Casa del pastore sul Monte Pulchiana.
- **Indicatore guida più vicina** (`ui/visita_hud.gd`, `components/visita/guida_visita.gd`): accanto alla scritta compare una **freccia direzionale** disegnata dal codice che ruota rispetto alla direzione del visitatore e punta verso la guida; il testo mostra anche la **tipologia del monumento** (es. "Visita un nuraghe", "Visita una Domus", "Visita un pozzo sacro", "Visita una capanna", "Visita una casa del pastore").
- **Pannello guida**: aggiunta la riga con la tipologia del monumento visitato.
- **Test**: compile 198 script / 0 rotti; GUT 44/44 (722 asserzioni); `test_visita` **TEST_VISITA_OK (33 controlli)** con verifica 10 guide, freccia che ruota, tipo monumento e assenza Losa/casa fiume; `test_torres` 19 controlli; verifica visiva con screenshot HUD.
- **Build 1.4.1**: Web (`web.zip` 137.635.931 byte) e APK release `it.historiakids.game` versionCode **9**, versionName **1.4.1**, 193.482.997 byte, firma v2/v3 stessa keystore; file `Desktop\\HistoriaKids-1.4.1.apk`, `Desktop\\HistoriaKids-web-1.4.1.zip`; portale `.env` aggiornato a 1.4.1 (commit historiapp `811b378`), richiede Publish Lovable.
### Aggiornamento 27/12/2026 - Build 1.4.2: Torres (velocita', domus in parete, 5 fonti, insediamento nord)

- **Velocita' camminata**: corretto `player.gd` (`_ostacolo_verticale_vicino`): il passo automatico dei gradini scattava anche sul pavimento/pendii e sui sentieri in salita aggiungeva ~0,5 m per frame (10-12 m/s). Ora scatta solo contro ostacoli verticali/muri: su strada piana 3,00 m/s, sui sentieri di Torres 2,7-2,9 m/s (come nel resto del gioco).
- **Domus nella parete**: tutte le 4 domus di Torres riportate sul lato interno della montagna con piazzola ampia; verifica angoli: nessuna domus sollevata (max fuori terra 0,22-0,25 m), risultano appoggiate/infossate nella parete.
- **Fonti d'acqua**: 5 fonti nuragiche interagibili (+30% energia): 2 a meta' dei sentieri (Sentiero Ovest ed Est, su piazzola a lato) e 3 nelle aree del territorio (Nord, Est, Ovest). Visibili anche in mappa.
- **Insediamento nella zona libera a nord di Torres**: Capanna del Capotribu' visitabile (con fucina/interno), Nuraghe Santu Antine poco piu' a ovest, e 12 capanne attorno (4 Capanna_v01, 4 Capanna2_v01, 4 CapannaRiunioni_v01), tutte dentro il territorio di Torres e fuori dalla montagna.
- **Test**: compile **202 script / 0 rotti**; GUT **44/44 (722 asserzioni)**; `test_torres` **TEST_TORRES_OK (26 controlli)** (include velocita' sul sentiero, domus non sospese, 5 fonti, insediamento 12 capanne); `test_missione_villaggio` **OK**; verifica visiva con screenshot di insediamento, fonte e domus.
- **Build 1.4.2**: Web (`web.zip` 137.652.661 byte) e APK release `it.historiakids.game` versionCode **10**, versionName **1.4.2**, 193.504.661 byte, firma v2/v3; file `Desktop\\HistoriaKids-1.4.2.apk`, `Desktop\\HistoriaKids-web-1.4.2.zip`; portale `.env` aggiornato a 1.4.2 (commit historiapp `94e3081`), richiede Publish Lovable.
### Aggiornamento 27/12/2026 - Build 1.4.3: Torres (6 capanne a Santu Antine, vegetazione, erba, uccelli, case del pastore)

- **6 capanne vicino all'ingresso di Santu Antine**: aggiunte sul lato sud/ovest del nuraghe, 2 per ciascuna tipologia (Capanna_v01, Capanna2_v01, CapannaRiunioni_v01). In totale nell'insediamento nord: 18 capanne (6 per tipologia).
- **Alberi e vegetazione**: aggiunti pini, querce, ulivi, lecci, cespugli, arbusti, felci e fiori in varie zone del territorio di Torres (insediamento nord, Santu Antine, zone est/ovest e base sud della montagna), evitando edifici, fonti e sentieri.
- **Erba di vario tipo**: 4 MultiMesh nel territorio (erba bassa verde, alta, dorata e secca) distribuiti tra insediamento nord, Santu Antine, zone est/ovest, base sud e anello attorno alla montagna; in modalita' Web Prestazioni/Ultra restano solo i tipi leggeri.
- **Uccelli in cielo a Torres**: `uccelli.gd` e `ciclo_giorno_notte.gd` ora accettano un centro personalizzato; a Torres stormi, uccelli singoli e aquile volano sopra la montagna e l'insediamento (come in Gallura).
- **Case del pastore**:
  - **nord-ovest della montagna**: `CasaPastore` completa come quella del Monte Pulchiana (interno visitabile con focolare, tessitrice, cibi raccoglibili, giaciglio; madre con bambino, contadino con zappa, fumo dal tetto, 5 pecore nel cortile);
  - **est**: `CasaPastoreRecinto` identica a quella vicino al fiume in Gallura (interno completo, recinto con 8 pecore dentro e 5 fuori, oggetti raccoglibili).
- **Test**: compile **200 script / 0 rotti**; GUT **44/44 (722 asserzioni)**; `test_torres` **TEST_TORRES_OK (32 controlli)**; `test_visita` **TEST_VISITA_OK (33 controlli)**; verifica visiva con screenshot di mappa, prato, alberi, erba e uccelli.
- **Build 1.4.3**: Web (`web.zip` 137.660.787 byte) e APK release `it.historiakids.game` versionCode **11**, versionName **1.4.3**, 193.511.874 byte, firma v2/v3; file `Desktop\\HistoriaKids-1.4.3.apk`, `Desktop\\HistoriaKids-web-1.4.3.zip`; portale `.env` aggiornato a 1.4.3, richiede Publish Lovable.
### Aggiornamento 27/12/2026 - Build 1.4.4: orizzonte montuoso di Torres e fonti sulla parete

- **Orizzonte di Torres**: nuovo `worlds/torres/orizzonte_torres.gd` + `montagna_sfondo_torres.gdshader`, nello stesso stile fotografico della Gallura ma con **26 montagne nuove** distribuite su 3 file (lontana, intermedia, colline vicine) e **sagome differenti** (vette singole inclinate, doppie cime, creste dentellate, asimmetrie e fratture) ottenute con profili personalizzati; colori/foschia per profondita', aggiornate anche di notte dal ciclo giorno/notte.
- **Fonti sulla parete**: le 2 fonti a metà dei sentieri della montagna di Torres sono state spostate dal lato a valle al **lato interno/ripido**, addossate alla parete della montagna e rivolte verso il sentiero, con piazzola scavata nella roccia.
- **Test**: compile **201 script / 0 rotti**; `test_torres` **TEST_TORRES_OK (34 controlli)** (include orizzonte con >=20 montagne e >=8 sagome diverse, fonti sulla parete); GUT 44/44; `test_visita` 33 controlli; verifica visiva con screenshot di orizzonte e fonte sulla parete.
- **Build 1.4.4**: Web (`web.zip` 137.670.460 byte) e APK release `it.historiakids.game` versionCode **12**, versionName **1.4.4**, 193.524.803 byte, firma v2/v3; file `Desktop\\HistoriaKids-1.4.4.apk`, `Desktop\\HistoriaKids-web-1.4.4.zip`; portale `.env` aggiornato a 1.4.4, richiede Publish Lovable.
### Aggiornamento 27/12/2026 - Build 1.4.5: Nuraghe 12 a ovest e Nuraghe 2 a est con 5 capanne ciascuno

- **Nuraghe 12 a ovest** `(-455, -100)` e **Nuraghe 2 a est** `(-145, -50)`, modelli originali in scala 1.30 con collisione cilindrica.
- **5 capanne in ordine sparso attorno a ciascun nuraghe**, con tipologie miste (Capanna_v01, Capanna2_v01, CapannaRiunioni_v01): totale 10 nuove capanne; nel territorio di Torres ora ci sono **28 capanne** (10 Capanna1, 10 Capanna2, 8 Riunioni).
- **Test**: compile **200 script / 0 rotti**; GUT **44/44 (722 asserzioni)**; `test_torres` **TEST_TORRES_OK (36 controlli)** (include posizione ovest/est dei nuraghi, 5 capanne miste per ciascuno, totale 28); `test_visita` 33 controlli; verifica geometrica che tutte le capanne siano dentro il territorio di Torres e non sovrapposte a edifici/fonti.
- **Build 1.4.5**: Web (`web.zip` 137.668.504 byte) e APK release `it.historiakids.game` versionCode **13**, versionName **1.4.5**, 193.519.939 byte, firma v2/v3; file `Desktop\\HistoriaKids-1.4.5.apk`, `Desktop\\HistoriaKids-web-1.4.5.zip`; portale `.env` aggiornato a 1.4.5, richiede Publish Lovable.
### Aggiornamento 27/12/2026 - Build 1.5.0: area Arborea (due montagne, 8 domus, 2 nuraghi in vetta)

- **Nuova area Arborea**: `worlds/arborea/arborea_demo.tscn` + `arborea_demo.gd`; `ZoneCatalog` ora rende Arborea disponibile e la carica dal menu.
- **Due grandi montagne ai lati opposti**, con geometrie e profili propri (diversi da Torres e tra loro):
  - **Ovest**: centro `(-432, 270)`, R **84**, H **90**, cupola 1.18, 2 sentieri (Sud-Est e Nord-Est), 4 domus (2 per sentiero), nuraghe monotorre in vetta con ingresso rivolto a est, 2 fonti sulla parete.
  - **Est**: centro `(-160, 308)`, R **76**, H **82**, cupola 1.27, 2 sentieri (Sud-Ovest e Nord-Ovest), 4 domus (2 per sentiero), nuraghe monotorre in vetta con ingresso rivolto a ovest, 2 fonti sulla parete.
- **Territorio**: insediamento nord con Capanna del Capotribu' visitabile, Nuraghe Santu Antine, 12 capanne + 6 vicino a Santu Antine; **Nuraghe 12 a sud** `(-385, 410)` e **Nuraghe 2 a nord** `(-190, 190)` con 5 capanne miste ciascuno (totale **28 capanne**: 10 Capanna1, 10 Capanna2, 8 Riunioni); 3 fonti territoriali (Nord, Centro, Sud); casa del pastore ovest in variante Arborea (5 pecore) e casa con recinto est ruotata di -24 gradi (8 pecore dentro, 5 fuori); 142 alberi, 385 elementi di sottobosco, 4 tipi di erba MultiMesh; uccelli e aquile centrati su `(-280, 0, 310)`.
- **Orizzonte dedicato**: `orizzonte_arborea.gd` + `montagna_sfondo_arborea.gdshader` con **29 montagne** e **29 sagome diverse** (creste seghettate, vette multiple, asimmetrie).
- **Mappa del Giudicato**: `mappa_gioco.gd` mostra solo Arborea, con le 2 montagne, 4 sentieri, 2 nuraghi in vetta, 8 domus, 7 fonti, 29 capanne e 2 case; etichette mantenute dentro il pannello e alleggerite (fonti sui sentieri senza testo, domus spostate verso l'esterno).
- **Test finali pod 68302802**: checker progetto **0 errori / 1 warning GUT**; compilazione **206 script / 0 rotti**; GUT **44/44 (727 asserzioni)**; `test_phase1` **PASS (13 gruppi)**; `test_visita` **33 controlli**; `test_torres` **36 controlli**; `test_arborea` **59 controlli**; `test_missione_villaggio` **OK**. Verifica visiva con 8 screenshot QA (panoramica dalle due montagne, sentieri Ovest/Est, vette con nuraghi, insediamento, casa con recinto, mappa).
- **Build 1.5.0**: Web (`web.zip` **137.772.278 byte**) e APK release `it.historiakids.game` versionCode **14**, versionName **1.5.0**, **193.628.239 byte**, firma v2/v3 stessa keystore (SHA-256 `50a4410d...`); file `Desktop\\HistoriaKids-1.5.0.apk`, `Desktop\\HistoriaKids-web-1.5.0.zip`; R2 `web/` e `apk/HistoriaKids-1.5.0.apk` verificati HTTP 200; portale `.env` aggiornato a 1.5.0 (commit historiapp `0c37422`), richiede Publish Lovable.
### Aggiornamento 27/12/2026 - Build 1.6.0: area Calari (Monte Calari, Pozzo di Santa Cristina, Nuraghe 12 in vetta)

- **Nuova area Calari**: `worlds/calari/calari_demo.tscn` + `calari_demo.gd`; `ZoneCatalog` rende disponibile anche Calari (tutti e 4 i Giudicati hanno una scena).
- **Monte Calari**, volutamente diverso dalle altre montagne: massiccio di calcare chiaro (tinte proprie nello shader terreno), profilo a **mesa** (esponente 0.82, fianchi ripidi e cima ampia), impronta allungata/lobata, centro `(190, 390)`, raggio base 96, raggio mappa 110.4, altezza 86, **due speroni rocciosi secondari** e creste piu' spigolose.
- **1 solo sentiero** (`Sentiero del Calari`, 120 punti) che parte da sud e compie un giro completo salendo in modo dolce fino alla spianata sommitale (pendenza massima ~16-17 gradi; velocita' camminata misurata 2.84 m/s).
- **Lungo il sentiero**:
  - **2 domus visitabili** (`DomusCalari1` tipo inizio con `DomusInternoInizio`, `DomusCalari2` tipo fate con `DomusInterno`), incassate nella parete (max fuori terra 0.00 m).
  - **2 fonti nuragiche** sulla parete (t=0.38 e t=0.74, quote 48.5 m e 76.0 m) che ricaricano **+30% di energia** (verificato interagendo: 40% -> 70% e 55% -> 85%).
- **In cima**: **Nuraghe 12** in scala 1.30 con collisione cilindrica, rivolto verso il sentiero, piu' falò della vetta.
- **Pozzo di Santa Cristina**: modello originale, **interno visitabile** (`PozzoInterno`), collisione completa (recinto, vestibolo, torre) nel lobo ovest di Calari.
- **Territorio** (stesse strutture di Torres/Arborea): insediamento nord con Capanna del Capotribu' visitabile, Nuraghe Santu Antine, 12 capanne + 6 vicino a Santu Antine; **Nuraghe 2** a est con 5 capanne miste; **borgo ai piedi del Nuraghe 12** con 5 capanne miste; totale **28 capanne** (10 Capanna1, 10 Capanna2, 8 Riunioni); 2 case del pastore (ovest variante Calari, est con recinto 8+5 pecore); 3 fonti territoriali (Nord, Ovest, Sud); 148 alberi, 400 elementi di sottobosco, 4 tipi di erba MultiMesh; uccelli e aquile centrati su `(190, 0, 385)`.
- **Orizzonte dedicato**: `orizzonte_calari.gd` + `montagna_sfondo_calari.gdshader` con **26 montagne** e **26 sagome diverse** (guglie appuntite, creste sottili, tinte calde).
- **Mappa del Giudicato**: `mappa_gioco.gd` mostra solo Calari con Monte Calari (impronta allungata a lobi), 1 sentiero, Nuraghe 12 in vetta, Nuraghe 2, Pozzo di Santa Cristina, 2 domus, 5 fonti, 29 capanne/edifici e 2 case; etichette verificate con screenshot.
- **Test finali pod 68302802**: checker progetto **0 errori / 1 warning GUT**; compilazione **212 script / 0 rotti**; GUT **44/44 (730 asserzioni)**; `test_phase1` **PASS (13 gruppi)**; `test_visita` **33 controlli**; `test_torres` **36 controlli**; `test_arborea` **59 controlli**; `test_calari` **51 controlli**; `test_missione_villaggio` **OK**. Verifica visiva con 7 screenshot QA (panoramica Monte Calari, sentiero/domus, sentiero/fonte, vetta Nuraghe 12, Pozzo, insediamento, mappa).
- **Build 1.6.0**: Web (`web.zip` **138.492.778 byte**) e APK release `it.historiakids.game` versionCode **15**, versionName **1.6.0**, **194.309.947 byte**, firma v2/v3 stessa keystore (SHA-256 `50a4410d...`); file `Desktop\\HistoriaKids-1.6.0.apk`, `Desktop\\HistoriaKids-web-1.6.0.zip`; R2 `web/` e `apk/HistoriaKids-1.6.0.apk` verificati HTTP 200; portale `.env` aggiornato a 1.6.0 (commit historiapp `69acd2f`), richiede Publish Lovable.
### Aggiornamento 27/12/2026 - Build 1.7.0: Calari completa (Losa, ingresso, 2 fiumi, fauna) + fauna/torcia/bastone in Torres, Arborea e Calari

- **Calari - Nuraghe Losa visitabile in vetta**: sostituisce il Nuraghe 12 (`NuragheLosa`, `PROF_LOSA`, `nuraghe_complesso.gd`), con porta a sud, camere, scala e terrazza; spianata sommitale ampliata (`VETTA_PIANA_R=30`, `VETTA_PIANA_BLEND=8`, `RAGGIO_VETTA=26`); rimosso il falo' di vetta, restano i 2 fuochi d'ingresso; borgo ai piedi rinominato `_Borgo_` (`BORGO_CALARI_CENTRO`).
- **Ingresso del sentiero**: 2 fuochi **sempre accesi** ai lati del passaggio (`FuocoIngresso1/2`) + `CapannaVisitabileIngresso` visitabile di fianco, rivolta verso l'arrivo.
- **2 fiumi sul sentiero** (`t=0.30` e `t=0.65`): acqua corrente con `fiume.gdshader` a 1,2 m sotto il sentiero (letto scavato 2,8 m); il **primo** (gap 1,4 m) si supera **solo con doppio salto** (controllo di attraversamento sul cambio di lato: il salto singolo riporta indietro), il **secondo** (gap 4 m) richiede la **Tavola** raccoglibile sulla riva e lo `SlotTavolaFiume2` (ponte 5,5 m) posato con AZIONE/R; caduta nel letto = ritorno alla riva prima del fiume.
- **Fauna e oggetti comuni** (`worlds/shared/fauna_aree.gd`): animali di montagna come Gallura (5 cinghiali, 2 mufloni, 2 cervi lungo il sentiero per ogni montagna: Torres, Arborea Ovest/Est, Calari con t spostate lontano dai fiumi); cinghiale aggressivo vicino alla domus "fate" in ogni montagna (tocco -5% energia, cooldown 10 s, torcia accesa o bastone lo allontanano; vista 16, tocco 1,25, attacco 2,6, fuga protetta 11); **5 cinghiali aggressivi in giro a Calari** con 5 giri ad anello fissi (`loop_percorso`, sempre attivi, parametri Gallura: vista 14, tocco 1,3, attacco 2,9, corsa 3,0); torcia nella Capanna del Capotribu' (con tavolino, stessa posizione della Gallura) e bastone davanti alla prima domus (tipo inizio) in Torres, Arborea e Calari.
- **Fix uscita domus** (`monte_torres.gd`, `monte_arborea.gd`, `monte_calari.gd`): `y_uscita = _altezza_rete(...)` davanti alla porta, cosi' il player esce a terra sulla superficie del monte; test in `test_calari` su entrambe le domus.
- **Test finali pod 68302802**: checker progetto **0 errori / 1 warning GUT**; compilazione **214 script / 0 rotti**; GUT **44/44 (730 asserzioni)**; `test_phase1` **PASS (13 gruppi)**; `test_visita` **33 controlli**; `test_torres` **36 controlli**; `test_arborea` **59 controlli**; `test_calari` **65 controlli** (inclusi fiumi: salto singolo respinto, doppio salto, secondo fiume senza Tavola respinto, raccolta Tavola, posa con AZIONE, attraversamento sul ponte); `test_fauna_aree` **27 controlli**; `test_missione_villaggio` **OK**; `test_santu_ingresso` **OK** (Santu Antine e Losa). Catture QA Calari verificate (ingresso con 2 fuochi accesi, 2 fiumi con acqua visibile, Losa in vetta, mappa).
- **Build 1.7.0**: Web (`HistoriaKids-web-1.7.0.zip` **137.917.230 byte**) e APK release `it.historiakids.game` versionCode **17**, versionName **1.7.0**, **193.782.119 byte**, firma v2/v3 stessa keystore (cert SHA-256 `50a4410d...`); file `Desktop\\HistoriaKids-1.7.0.apk`, `Desktop\\HistoriaKids-web-1.7.0.zip`; R2 `web/` e `apk/HistoriaKids-1.7.0.apk` verificati HTTP 200; portale `.env` aggiornato a 1.7.0 (commit historiapp `9aa8935`), richiede Publish Lovable.
- **Costi Vast**: ~0,11 USD nella sessione (credito 2,29 -> 2,18 USD; pod 68302802 acceso, da spegnere solo su permesso).
### Aggiornamento 27/12/2026 - Build 1.8.0: fuochi a Losa, capanna con bastone/pane, cinghiali max 5 s, torcia+fuoco alla prima domus, avvio rapido e caricamento reale

- **Calari - fuochi spostati in vetta**: i 2 fuochi sempre accesi non sono piu' all'ingresso del sentiero ma in vetta ai lati dell'ingresso del Nuraghe Losa (`FuocoLosa1/2`, 8 m tra loro, 4 m a lato del vestibolo); rimossi `FuocoIngresso1/2` e il falò di vetta.
- **CapannaVisitabileIngresso**: dentro c'e' il tavolino (`TavoloMissione`) con **bastone** (`BastoneCapannaIngresso`, tool_id `bastone`) e **pane** (`OggettoCapannaIngresso_pane`, tool_id `pagnotta`), entrambi raccoglibili con MANO (verificato con interazione).
- **5 cinghiali aggressivi in giro a Calari**: ora inseguono il giocatore al massimo **5 secondi** (`tempo_inseguimento_max=5.0`), poi tornano al proprio giro per 6 secondi (`pausa_dopo_inseguimento=6.0`) prima di poter ripartire; aggiunti in `AnimalActor` i parametri export (default 0 = comportamento storico, Gallura invariata).
- **Prima domus di Calari**: aggiunti **torcia fuori** vicino all'ingresso (`TorciaPrimaDomus`, 2,1 m dalla porta) e **fuoco sempre acceso** accanto (`FuocoPrimaDomus`, 3,4 m dalla porta); restano il bastone davanti alla prima domus e la torcia nella Capanna del Capotribu'.
- **Avvio molto piu' rapido e caricamento reale**:
  - `ui/main_menu.gd`: barra basata sul progresso reale del `ResourceLoader` (0-85%), niente piu' stime finte fino al 100%; al passaggio alla scena parte la costruzione del mondo (85-100%) con testo e barra aggiornati.
  - `worlds/shared/caricamento_mondo.gd`: i mondi (Gallura, Torres, Arborea, Calari) quando c'e' l'overlay costruiscono **per fasi** con `await process_frame`, aggiornando barra e testo reali; senza overlay (test/editor) la costruzione resta sincrona. La qualita' Web viene applicata prima di chiudere l'overlay.
  - **Terreni**: griglia polare con quote in un solo passaggio, normali dai vicini e mesh indicizzata (`monte_torres`, `monte_arborea`, `monte_calari`, `monte_visitabile`), senza piu' 4 chiamate extra a `_altezza` per vertice ne' SurfaceTool per triangolo.
  - **Sentieri**: griglia spaziale dei segmenti in `_info_sentieri` (cerca solo i segmenti entro 14 m) e `_normale_rete` veloce per disposizione di alberi/erba/fiori.
  - **Web Prestazioni/Ultra**: non vengono creati erba/fiori che sarebbero subito nascosti e le quantita' di erba sono scalate come in Gallura (0,35/0,18).
  - Misure reali sul pod (headless, costruzione mondo): **Torres 11,9 s -> 0,63 s**, **Arborea 22,6 s -> 1,19 s**, **Calari 20,7 s -> 1,45 s**, **Gallura 3,36 s -> 1,38 s**.
- **Test finali pod 68302802**: checker progetto **0 errori / 1 warning GUT** (1000 file); compilazione **216 script / 0 rotti**; GUT **44/44 (730 asserzioni)**; `test_phase1` **PASS (13 gruppi)**; `test_caricamento` **OK**; `test_visita` **33**; `test_torres` **36**; `test_arborea` **59**; `test_calari` **68** (fuochi Losa, capanna con bastone+pane, torcia+fuoco prima domus, fiumi, uscita domus); `test_fauna_aree` **28** (incluso inseguimento max 5 s e ritorno al giro); `test_missione_villaggio` **OK**; `test_santu_ingresso` **OK**. Catture QA verificate (capanna ingresso, Losa con 2 fuochi all'ingresso, prima domus con torcia e fuoco).
- **Build 1.8.0**: Web (`HistoriaKids-web-1.8.0.zip` **137.941.245 byte**, SHA-256 `a3bd44d1...`) e APK release `it.historiakids.game` versionCode **18**, versionName **1.8.0**, **193.811.360 byte**, SHA-256 `78fd1c5e...`, firma v2/v3 stessa keystore (cert SHA-256 `50a4410d...`); file `Desktop\HistoriaKids-1.8.0.apk`, `Desktop\HistoriaKids-web-1.8.0.zip`; R2 `web/` e `apk/HistoriaKids-1.8.0.apk` verificati HTTP 200; portale `.env` aggiornato a 1.8.0 (commit historiapp `c481a4b`), richiede Publish Lovable.
- **Costi Vast**: ~0,18 USD aggiuntivi (credito 2,18 -> 2,00 USD; pod 68302802 acceso, da spegnere solo su permesso).
### Aggiornamento 27/12/2026 - Build 1.9.0: monete uniche, distintivi per missione, 16 nuove missioni nelle 4 aree, suggerimenti progressivi

- **Sistema unico di punteggio: Monete del Tempo**. In `GameState` `coins_earned` e' l'unica valuta/punteggio (alias in sola lettura `xp`/`score` per salvataggi e test storici); `award_once`/`add_coins`/`collect`/`discover_content`/`mark_heard`/`InspectableComponent`/`AnimalActor`/`Fiamma`/`FonteNuragica`/`QuestActionComponent` accreditano monete una tantum (chiavi in `awarded`): missioni facili 150 (+50 facoltativo), medie 300 (+100), principale 600 (+150), reperti 100, scoperte 25, incontri animali 15, fuoco 10, fonte 10, scheda enciclopedica 10. Salvataggio `coins_earned` con migrazione da `xp/score`; UI HUD/pausa mostrano "Monete del Tempo"; testi ricompense aggiornati a monete; `ProgressionRules.COINS`/`coins_for` configurabili.
- **Distintivi**: `MedalCatalog.BADGE_BY_QUEST` assegna un distintivo unico a ogni missione completata (7 storiche Gallura + 16 nuove); `MedalCatalog.evaluate()` sblocca i distintivi delle missioni; `Ui.open_collection` mostra la sezione "Distintivi: n/totale" con icone e descrizioni; notifica "Distintivo sbloccato".
- **16 nuove missioni** (definite in `systems/quests/missioni_aree.gd`, popolate da `worlds/shared/missioni_aree_mondo.gd` con `QuestNPC`, `QuestActionComponent`, `InspectableComponent`, `CheckpointComponent`, `FlammableComponent`, `ResourceNodeComponent`, `ToolComponent`):
  - **Gallura**: nuova `gallura_festa_spiaggia` (falo' sulla spiaggia, ciotola di offerta, fenicotteri, tramonto) + 6 missioni storiche e principale aggiornate con monete e distintivi.
  - **Torres**: `torres_pane_cortesia`, `torres_gregge_recinto`, `torres_domus_sentiero`, `torres_fuochi`, `torres_veglia_terrazza` (pane al contadino, gregge con Cesta/grano, spirali/stele domus, 2 fuochi sentiero + fuoco vetta + braciere capanna, ciotola Santu Antine + braciere terrazza).
  - **Arborea**: `arborea_lana_fuso`, `arborea_recinto`, `arborea_tavola_pastori`, `arborea_due_cime`, `arborea_via_domus` (fuso della Tessitrice, staccionata con Martello, 4 cibi in tavola, due vette Ovest/Est, 4 domus montagna Ovest).
  - **Calari**: `calari_raccolto_pane`, `calari_acqua_gregge`, `calari_pane_guardiano`, `calari_fuoco_losa`, `calari_pozzo_santa_cristina` (Cesta/grano, Vaso/Fonte Sud/abbeveratoio, Pane al cinghiale + stele Domus Fate, fuoco di Losa con fiumi/Tavola, vasca del Pozzo con Vaso).
- **Spiegazioni e suggerimenti progressivi**: ogni nuova missione ha `hint1/hint2/hint3`; il tracker HUD mostra anche la prima missione secondaria attiva con obiettivo, barra e suggerimento; il dialogo NPC mostra i suggerimenti; `QuestManager.report_struggle()` (chiamato da strumento sbagliato, cinghiale, caduta nel fiume, energia a zero) dopo 2 errori mostra subito il testo esplicito `hint3`; aggiornati anche gli hint delle missioni storiche Gallura nei `.tres`.
- **Test finali pod 68302802**: checker progetto **0 errori / 1 warning GUT** (1006 file); compilazione **219 script / 0 rotti**; GUT **44/44 (730 asserzioni)**; `test_phase1` **PASS (13 gruppi)**; `test_caricamento` **OK**; `test_visita` **33**; `test_torres` **36**; `test_arborea` **59**; `test_calari` **68**; `test_fauna_aree` **28**; `test_missioni_aree` **OK (11 controlli)**; `test_playground` **OK**; `test_santu_ingresso` **OK**; `test_missione_villaggio` **OK**.
- **Build 1.9.0**: Web (`HistoriaKids-web-1.9.0.zip` **138.000.955 byte**, SHA-256 `f36bc233...`) e APK release `it.historiakids.game` versionCode **19**, versionName **1.9.0**, **193.873.393 byte**, SHA-256 `82ae58b9...`, firma v2/v3 stessa keystore (cert SHA-256 `50a4410d...`); file `Desktop\HistoriaKids-1.9.0.apk`, `Desktop\HistoriaKids-web-1.9.0.zip`; R2 `web/` e `apk/HistoriaKids-1.9.0.apk` verificati HTTP 200; portale `.env` aggiornato a 1.9.0 (commit historiapp `bf8bf2a`), richiede Publish Lovable.
- **Costi Vast**: ~0,07 USD aggiuntivi (credito 1,84 -> 1,77 USD; spesa totale -33,16 -> -33,23 USD; pod 68302802 acceso, da spegnere solo su permesso).
### Aggiornamento 27/12/2026 - Build 2.0.0: voce Help nel menu, Percorso missioni 1->5 per Giudicato, missioni completate mostrate con i punteggi

- **Voce "Help" nel menu iniziale**: nuovo pulsante `Help` e pannello scorrevole `_help_panel` in `ui/main_menu.gd` che spiega obiettivo, 4 Giudicati, Percorso missioni 1->5, monete/punteggio e ricompense, distintivi, suggerimenti/aiuto dopo errori, comandi e energia; mostra anche "Missioni completate: X/20", il riepilogo per area e l'elenco `[x]/[ ]` delle 5 missioni di ogni Giudicato.
- **Percorso sequenziale 1->5** (`MissioniAree.PERCORSI`):
  - Gallura: 1 Il raccolto, 2 Legna per il forno, 3 Il recinto degli animali, 4 La festa sulla spiaggia, 5 La prova del Capotribu' - Il mistero della sorgente perduta. Arciere, Tessitrice e Sacerdotessa restano Incontri facoltativi.
  - Torres: 1 Pane e cortesia, 2 Il gregge del recinto, 3 Le domus del sentiero, 4 I fuochi di Torres, 5 La veglia sulla terrazza.
  - Arborea: 1 Lana e fuso, 2 Il recinto di Arborea, 3 A tavola con i pastori, 4 Le due cime di Arborea, 5 La via delle domus.
  - Calari: 1 Il raccolto per il pane, 2 L'acqua del gregge, 3 Il pane del guardiano, 4 Il fuoco di Losa, 5 Il segreto del Pozzo di Santa Cristina.
- **Avvio e blocco**: il pulsante menu diventa "Gioca - Missione 1 di 5"; `Quests.avvia_percorso_area(area)` accetta automaticamente la Missione 1 all'ingresso nell'area; `QuestManager.can_accept` blocca la Missione N finche' la N-1 non e' completata (con messaggio chiaro "Prima devi completare la Missione N di 5..."); a fine missione la successiva viene sbloccata con toast; la missione principale di Gallura e' la Missione 5 e si accetta dal Capotribu; `Missione1` in `village_demo` e' sempre istanziato (non in Visita) per funzionare quando sbloccata. Aggiunto `GameState.percorso_strict` (true in gioco; false solo nei test storici delle meccaniche).
- **Missioni completate dove ci sono i punteggi**: HUD `_status` mostra "Monete del Tempo: N · Missioni completate: X/20 (Area Y/5)"; pausa mostra "Missioni completate: X/20 (Gallura a/5 · Torres b/5 · Arborea c/5 · Calari d/5)"; Collezione mostra "Distintivi: n/tot · Missioni completate: X/20"; tracker HUD numera "Missione N di 5 · titolo" (o "Incontro facoltativo") e, senza missione attiva, mostra la prossima missione sbloccata con "Parla con ...".
- **Test finali pod 68302802**: checker 0 errori / 1 warning GUT (1006 file); compilazione 219 script / 0 rotti; GUT 44/44 (730 asserzioni); test_phase1 13 gruppi; test_caricamento OK; test_visita 33; test_torres 36; test_arborea 59; test_calari 68; test_fauna_aree 28; test_missioni_aree OK (18 controlli: 16 missioni + monete/distintivi + sequenza 1->5 su 4 aree + HUD + Help); test_playground OK; test_santu_ingresso OK; test_missione_villaggio OK.
- **Build 2.0.0**: Web (`HistoriaKids-web-2.0.0.zip` **138.010.252 byte**, SHA-256 `301616a2...`) e APK release `it.historiakids.game` versionCode **20**, versionName **2.0.0**, **193.885.681 byte**, SHA-256 `7c3d5bb5...`, firma v2/v3 stessa keystore (cert SHA-256 `50a4410d...`); file `Desktop\HistoriaKids-2.0.0.apk`, `Desktop\HistoriaKids-web-2.0.0.zip`; R2 `web/` e `apk/HistoriaKids-2.0.0.apk` verificati HTTP 200; portale `.env` aggiornato a 2.0.0 (commit historiapp `7e16c69`), richiede Publish Lovable.
- **Costi Vast**: ~0,06 USD aggiuntivi (credito 1,77 -> 1,71 USD; spesa totale -33,23 -> -33,29 USD; pod 68302802 acceso, da spegnere solo su permesso).
### Aggiornamento 01/01/2027 - Build 2.1.1: riquadro missione con SCOPO e COSA FARE, frecce guida dorate, fix interno Pozzo di Santa Cristina a Calari

- **Riquadro missione laterale migliorato** (`ui/ui.gd`, `systems/quests/quest_manager.gd`):
  - pannello piu' largo (500 px) con intestazioni chiare: **OBIETTIVO ATTUALE**, **SCOPO DELLA MISSIONE**, **COSA FARE**, **SUGGERIMENTO**, **Ricompensa**;
  - `get_quest_purpose(id)` e `get_quest_steps(id)`: elenco puntuale dei passi con `[x]` completati, `>` passo corrente e `[ ]` futuri; per la missione principale passi espliciti (es. "Prendi il Vaso nuragico: e' sul tavolo della capanna del Capotribu', accanto alla Torcia. Avvicinati e premi E (MANO): ti servira' per raccogliere l'acqua.");
  - il tracker sceglie la missione del Percorso in corso, altrimenti un incontro, altrimenti mostra la prossima missione sbloccata con il passo "Parla con ...".
- **Frecce guida nel mondo** (`worlds/shared/guida_missione.gd`): dopo **120 secondi** sullo stesso passo (o dopo 2 errori ripetuti, `guida_anticipata`) compare una **freccia dorata** davanti al giocatore che punta all'obiettivo con distanza in metri, piu' una colonna luminosa sul punto; supporta missione principale (capanna, torcia, vaso, seconda domus, grotta, Pozzo, vasca) e tutte le nuove missioni tramite gruppi `guida_target`/`guida_npc`; aggiunti gli oggetti mancanti delle missioni storiche nel villaggio di Gallura (Cesta, Covone, Ascia, Ceppo, Martello, Staccionata, Arco, Bersaglio, Fuso, Ciotola, Bronzetto).
- **Bug fix interno Pozzo di Santa Cristina a Calari** (`worlds/calari/calari_demo.gd`): il prato di Calari era un unico `PlaneMesh` con `BoxShape3D` piena a y=0, che copriva e bloccava il vano scala del pozzo sotterraneo. `_build_ground()` ora genera una mesh (`ArrayMesh` + `ConcavePolygonShape3D`) con **foro ruotato** in corrispondenza della scala del pozzo (locale x ±0,98, z -0,95..4,64, rotazione 65°); l'interno visitabile (scala, tholos, vasca con `AcquaVascaPozzo` `is_spring=true`) e' accessibile. Aggiunto test raycast nel vano scala.
- **Test finali pod 69426119**: checker progetto **0 errori / 1 warning GUT** (1008 file); compilazione **220 script / 0 rotti**; GUT **44/44 (730 asserzioni)**; `test_missioni_aree` **OK (25 controlli)**; `test_playground` OK; `test_missione_villaggio` OK; `test_caricamento` OK; `test_visita` 33; `test_torres` 36; `test_arborea` 59; `test_calari` 68; `test_fauna_aree` 28; `test_phase1` 13 gruppi; `test_santu_ingresso` OK.
- **Build 2.1.1**: Web (`HistoriaKids-web-2.1.1.zip` **138.036.783 byte**, SHA-256 `eb72ffd9...`) e APK release `it.historiakids.game` versionCode **22**, versionName **2.1.1**, **193.910.432 byte**, SHA-256 `1cc7e08f...`, firma v2/v3 stessa keystore (cert SHA-256 `50a4410d...`); file `Desktop\HistoriaKids-2.1.1.apk`, `Desktop\HistoriaKids-web-2.1.1.zip`; R2 `web/` e `apk/HistoriaKids-2.1.1.apk` verificati HTTP 200; portale `.env` aggiornato a 2.1.1 (commit historiapp `b93404d`), richiede Publish Lovable.
- **Costi Vast**: ~0,24 USD (credito 6,70 -> 6,46 USD; spesa totale -33,30 -> -33,54 USD; pod 69426119 acceso, da spegnere solo su permesso).
### Aggiornamento 01/01/2027 - Build 2.2.0: audio arricchito e musica per area/zona/scena, rinomina costruzioni, monumenti mancanti in tutte le aree

- **Audio e rumori**:
  - copiati **332 file OGG Kenney CC0** da `Desktop\audio game` in `assets/audio/kenney/` (130 impact-sounds, 100 interface-sounds, 51 UI SFX, 51 RPG Audio); licenze aggiornate in `AUDIO_LICENSES.csv`;
  - generati con `tools/genera_audio.py` **10 nuovi brani** (`mus_menu`, `mus_gallura`, `mus_torres`, `mus_torres_villaggio`, `mus_arborea`, `mus_arborea_villaggio`, `mus_calari`, `mus_calari_villaggio`, `mus_spiaggia`, `mus_pozzo`), **5 ambienti** (`amb_mare`, `amb_vento`, `amb_bosco`, `amb_villaggio`, `amb_pozzo`) e **12 rumori one-shot** (uccellini, gabbiano, foglia, ramo, goccia, fuoco, tamburo e campana lontani, vento);
  - `AudioBank` esteso (varianti UI/SFX, rumori per zona); `AudioManager`: `set_area`, `set_interno(attivo, tipo)`, musica per area/zona/interno/notte/menu, ambiente per zona/interno, **rumori ambientali 3D** ogni 4-9 s attorno al giocatore; nuovo `worlds/shared/audio_zone_director.gd` in Gallura, Torres, Arborea, Calari e Playground; menu con musica dedicata e suoni hover; il player passa il tipo di interno (pozzo/grotta/domus-nuraghe).
- **Rinomina costruzioni** (tutti i testi visibili: mappa, guide, missioni, HUD, dialoghi, catalogo, distintivi): `Nuraghe_v01` -> **Nuraghe Monotorre 1**, `Nuraghe2_v01` -> **Nuraghe Monotorre 2**, `Nuraghe12_v01` -> **Nuraghe Monotorre 12**, `Losa_v01` -> **Nuraghe Trilobato**, `SantuAntine_v01` -> **Nuraghe Quadrilobato**, `Capanna_v01`/`Capanna2_v01` -> **Capanna 1**/**Capanna 2**, `CasaPastore_v01` -> **Casa del Pastore**, `PozzoSantaCristina_v01` -> **Pozzo Sacro Cristina**, `PozzoTempiesu_v01` -> **Pozzo Tempiesu**. Nomi interni dei nodi e dei file invariati per compatibilita' con salvataggi e test.
- **Monumenti mancanti in tutte le aree**:
  - **Torres**: aggiunti Nuraghe Trilobato, Tomba dei giganti 1, Tomba dei giganti 2, Pozzo Sacro Cristina, Pozzo Tempiesu;
  - **Arborea**: aggiunti Nuraghe Trilobato, Tomba dei giganti 1, Tomba dei giganti 2, Pozzo Sacro Cristina, Pozzo Tempiesu;
  - **Calari**: aggiunti Nuraghe Monotorre 1, Nuraghe Monotorre 12, Tomba dei giganti 1, Tomba dei giganti 2, Pozzo Tempiesu e terza Domus (tipo necropoli) sul Monte Calari;
  - **Gallura**: gia' completa (tutte le tipologie presenti); aggiornate le etichette mappa ("Tomba dei giganti 1", "Domus 3" a Calari). I monumenti sono in zone libere vicine ai villaggi, con collisione e esclusione da alberi/erba.
- **Test finali pod 69426119**: checker progetto **0 errori / 1 warning GUT** (1369 file); compilazione **221 script / 0 rotti**; GUT **44/44 (947 asserzioni)**; `test_phase1` 13 gruppi; `test_missioni_aree` 25; `test_playground` OK; `test_missione_villaggio` OK; `test_caricamento` OK; `test_visita` 33; `test_torres` 37; `test_arborea` 59; `test_calari` 69; `test_fauna_aree` 28; `test_santu_ingresso` OK.
- **Build 2.2.0**: Web (`HistoriaKids-web-2.2.0.zip` **142.435.360 byte**, SHA-256 `cbb7434c...`) e APK release `it.historiakids.game` versionCode **23**, versionName **2.2.0**, **199.623.464 byte**, SHA-256 `ae8fd083...`, firma v2/v3 stessa keystore (cert SHA-256 `50a4410d...`); file `Desktop\HistoriaKids-2.2.0.apk`, `Desktop\HistoriaKids-web-2.2.0.zip`; R2 `web/` e `apk/HistoriaKids-2.2.0.apk` verificati HTTP 200; portale `.env` aggiornato a 2.2.0 (commit historiapp `072b055`), richiede Publish Lovable.
- **Costi Vast**: ~0,22 USD aggiuntivi (credito 6,46 -> 6,24 USD; spesa totale -33,54 -> -33,76 USD; pod 69426119 acceso, da spegnere solo su permesso).
### Aggiornamento 01/01/2027 - Build 2.2.3: freccia piccola, ripresa missione e oggetti dopo morte/chiusura, Pintadere collezionabili, pioggia dinamica

- **GuidaMissione**: sostituito il vecchio cono 3D (che visto da dietro sembrava un grande cerchio giallo) con una **piccola freccia gialla piatta** davanti alla telecamera che punta all'obiettivo; etichetta "SEGUI LA FRECCIA" ridotta (font 30, pixel_size 0.0018, outline 8), colonna luminosa resa discreta.
- **Morte, caduta e ripresa**:
  - energia a 0 e caduta nel fiume/torrente/ponte antico: la missione in corso NON viene azzerata; il giocatore torna al punto di partenza dell'area (`PlayerController.riavvia_posizione_inizio`);
  - gli oggetti consumati/esauriti tornano in gioco (`Ui.ripristina_oggetti_mondo`): covoni di grano (`ResourceNodeComponent.ripristina`), strumenti, tavole/ponti, enigmi; risolto il bug "Grano: esaurito";
  - salvataggio su chiusura/pausa app (`NOTIFICATION_WM_CLOSE_REQUEST`, `NOTIFICATION_APPLICATION_PAUSED`, focus out), autosalvataggio ogni 10 s in partita e salvataggio su accettazione/progresso missioni;
  - menu principale: pulsante **Continua - Area / Missione N di 5: titolo** che riprende area, missione e progressi salvati; "Nuova partita" resta separata.
- **Pintadere collezionabili**:
  - modello `assets/models/oggetti/Pintadera_v01.glb` creato dall'immagine fornita con Replicate `hyper3d/rodin` e ottimizzato con Blender (1288 triangoli, texture 512 px, 1,23 MB); icona `assets/icons/ui/pintadera.png`;
  - componente `components/pintadera/pintadera.gd`: raccolta automatica a distanza ravvicinata, rotazione/oscillazione, suono monete e toast;
  - posizionate con `worlds/shared/pintadere_mondo.gd`: in tutti gli interni visitabili (pozzi, domus, nuraghi monotorre e complessi, capanne visitabili, case del pastore, grotta) e all'aperto nelle 4 aree; conteggio test: Torres 33, Arborea 33, Calari 36, Gallura 52;
  - `GameState`: `pintadere_raccolte`, `pintadere_ids`, `raccogli_pintadera`, `ha_pintadera`, segnale `pintadere_changed`; tutto salvato/caricato e azzerato da `new_game`; HUD: piccola icona Pintadera + numero accanto a "Energia 100%".
- **Pioggia dinamica** (`worlds/shared/pioggia.gd`): ogni ~13 minuti (780 s) di gioco, se e' giorno, inizia a piovere per 60 s con particelle CPUParticles3D attorno al giocatore; 5% di energia ogni 5 s trascorsi allo scoperto, timer esposizione azzerato al riparo; ripari: nuraghi, domus, capanne visitabili, case del pastore, pozzi e grotta (gruppi `limite_camera_domus`, `limite_camera_pozzo`, `interno_ambienti`, `riparo_pioggia`); nuovi `mus_pioggia.ogg` e `amb_pioggia.ogg` generati; `AudioManager.set_pioggia` cambia musica e ambiente.
- **Test finali pod 69426119**: checker **0 errori / 1 warning GUT** (1382 file); compilazione **224 script / 0 rotti**; GUT **44/44 (949 asserzioni)**; `test_phase1` PASS; `test_missioni_aree` **OK (38 controlli)**; `test_missione_villaggio` OK; `test_calari` **69**; `test_playground` OK; `test_torres` **37**; `test_arborea` **59**; `test_fauna_aree` **28**; `test_visita` **33**; `test_caricamento` OK; `test_santu_ingresso` OK.
- **Build 2.2.3**: Web (`HistoriaKids-web-2.2.3.zip` **144.208.687 byte**, SHA-256 `3e52988a...`) e APK release `it.historiakids.game` versionCode **26**, versionName **2.2.3**, **201.407.424 byte**, SHA-256 `528801ca...`, firma v2/v3 stessa keystore (cert SHA-256 `50a4410d...`); file `Desktop\HistoriaKids-2.2.3.apk`, `Desktop\HistoriaKids-web-2.2.3.zip`; R2 `web/` e `apk/HistoriaKids-2.2.3.apk` verificati HTTP 200; portale `.env` aggiornato a 2.2.3 (commit historiapp `f8a3b3a`), richiede Publish Lovable.
- **Costi Vast**: ~0,32 USD aggiuntivi (credito 6,24 -> 5,92 USD; spesa totale -33,76 -> -34,08 USD; pod 69426119 acceso, da spegnere solo su permesso).
### Aggiornamento 01/01/2027 - Build 2.2.4: missioni con oggetti posseduti in tutte le aree, fix muro Casa del Pastore sul monte, +200 Pintadere per area

- **Missioni e oggetti posseduti (tutte le aree e tutte le missioni)**:
  - `QuestManager` ora ascolta `GameState.inventory_changed` e sincronizza subito gli obiettivi `collect_tool`: qualunque esemplare dello strumento posseduto (anche preso in un'altra area) completa l'obiettivo; sincronizza anche in `accept()` ed `evaluate()`.
  - `GameState.azioni_fatte` (salvato/caricato, azzerato da `new_game`): ogni evento di mondo (`notify_event`) viene registrato; quando una missione viene accettata o rivalutata, il gioco riconosce le azioni gia' compiute (fonte, abbeveratoio, osservazioni, checkpoint, accensioni, ecc.). Gli obiettivi a conteggio (`gather`, `target`, required > 1) continuano a richiedere i colpi/raccolte effettivi.
  - `QuestActionComponent`: nuove opzioni `ripetibile`, `vase_set_full`, `vase_spring_fill`, `vase_require_full`, `vase_empty_on_use`, `extra_events`; Fonte Sud, Abbeveratoio e Riempi Vaso al Pozzo sono riutilizzabili e funzionano con qualunque Vaso posseduto (l'abbeveratoio richiede il vaso pieno e lo svuota; versare con acqua presa altrove riconosce anche il passo dell'acqua).
  - `FonteNuragica`: ogni fonte e' anche una vera sorgente d'acqua (`WaterSourceComponent` figlio `AcquaFonte`): con il Vaso equipaggiato basta R/AZIONE per riempirlo; anche E sulla fonte (con energia al massimo o meno) riempie il Vaso vuoto e segna l'obiettivo `action_target` (Fonte Sud di Calari = `calari_fonte_sud`). La vasca del Pozzo segna `calari_riempi_vaso_pozzo` anche con R.
- **Fix muro strano vicino alla Casa del Pastore sul monte (Gallura)**: rimosso `MassoRetroCasaPastore` in `worlds/village/monte_visitabile.gd` (rocchia di ~12 x 7,4 x 15,5 m che copriva la visuale dal retro/lato della casa); verificato con screenshot dal retro: la casa e' ora visibile.
- **Pintadere: +200 sparse per ogni area** (`PintadereMondo.punti_sparsi` deterministico, fuori da edifici/montagne/acqua):
  - Torres 233 totali (217 all'aperto + 16 interni); Arborea 233 (209 + 24); Calari 236 (213 + 23); Gallura 252 (214 + 38);
  - `Pintadera`: `visibility_range_end = 55 m` per non disegnare quelle lontane.
- **Test finali pod 69426119**: checker **0 errori / 1 warning GUT** (1382 file); compilazione **224 script / 0 rotti**; GUT **44/44 (949 asserzioni)**; `test_phase1` PASS (13 gruppi); `test_missioni_aree` **OK (44 controlli)**; `test_missione_villaggio` OK; `test_calari` **69**; `test_torres` **37**; `test_arborea` **59**; `test_fauna_aree` **28**; `test_visita` **33**; `test_playground` OK; `test_caricamento` OK; `test_santu_ingresso` OK (entrambi gli ingressi verificati).
- **Build 2.2.4**: Web (`HistoriaKids-web-2.2.4.zip` **143.504.291 byte**, SHA-256 `2138475a...`) e APK release `it.historiakids.game` versionCode **27**, versionName **2.2.4**, **200.920.020 byte**, SHA-256 `49f01917...`, firma v2/v3 stessa keystore (cert SHA-256 `50a4410d...`); file `Desktop\HistoriaKids-2.2.4.apk`, `Desktop\HistoriaKids-web-2.2.4.zip`; R2 `web/` e `apk/HistoriaKids-2.2.4.apk` verificati HTTP 200; portale `.env` aggiornato a 2.2.4 (commit historiapp `ff34aeb`), richiede Publish Lovable.
- **Costi Vast**: ~0,27 USD aggiuntivi (credito 5,92 -> 5,65 USD; spesa totale -34,08 -> -34,35 USD; pod 69426119 acceso, da spegnere solo su permesso).
### Aggiornamento 02/01/2027 - Build 2.3.0: ambienti e musiche distinti per i 4 Giudicati, pintadere dritte, fix braciere grigio a Torres

- **Fix braciere grigio accanto al focolare del Sentiero Est (Torres) e della spiaggia (Gallura)**: `FaloNuragico.abilita_missione()` rende il focolare 3D esistente l'obiettivo della missione `light` (con `FlammableComponent` senza visuale extra), eliminando il `BaseBraciere` grigio aggiuntivo; il focolare di missione resta spento finche' non lo si accende con la torcia e poi resta acceso (ignora il ciclo giorno/notte). Rimossi i bracieri duplicati in `missioni_aree_mondo.gd` e il falo' della spiaggia usa il `FaloMissioneSpiaggia` reale.
- **Fix orientamento Pintadere**: ruotato il modello di -90° su X (`pintadera.gd`), cosi' il lato inciso (+Z del GLB) guarda in alto e il giocatore vede il disegno invece del disco piatto.
- **Ambienti distinti per Giudicato** (`worlds/shared/area_ambiente.gd` + `Pioggia` per area):
  - **Torres**: pioggia ogni 7 minuti (420 s, 70 s di durata); bosco fitto (386 alberi, 535 sottobosco), erba alta verde brillante (bassa 4200, alta 3200, dorata 1500, secca 500), prato verde intenso; **2 fiumi** (`FiumeTorres1`/`FiumeTorres2`) con shader acqua, sponde, 4 ponticelli di legno e 2 suoni di torrente; ambiente `torrente`.
  - **Arborea**: pioggia ogni 11 minuti (660 s); prati verde-oro, 224 alberi con chiome d'autunno giallo-arancio (tinta materiali), 325 sottobosco, erba dorata/arancio; musica con campanacci pastorali; ambiente `bosco`.
  - **Calari**: pioggia ogni 13 minuti (780 s); prato secco giallo-ocra, 102 alberi e 290 sottobosco secchi, erba secca gialla (bassa 2600, alta 1500, dorata 2200, secca 2900); ambiente `vento`.
  - **Gallura**: pioggia rara ogni 18 minuti (1080 s); ambiente `bosco`; nuova musica dedicata del villaggio.
- **Musica di sottofondo diversa per ogni Giudicato** (`tools/genera_audio.py`): rigenerate le 8 tracce con timbri e ritmi distinti: Torres (tamburi + flauto ritmico + fruscio d'acqua), Arborea (archi caldi + campanacci), Calari (pizzichi secchi + tamburello), Gallura (arpeggio brillante + flauto + shaker) e nuova `mus_gallura_villaggio.ogg`; `AudioBank`/`AudioManager` mappano `gallura_villaggio`; aggiornato `AUDIO_LICENSES.csv`.
- **Test finali pod 69576708**: checker **0 errori / 1 warning GUT** (1385 file); compilazione **225 script / 0 rotti**; GUT **44/44 (950 asserzioni)**; `test_phase1` PASS (13 gruppi); `test_missioni_aree` **OK (49 controlli)**; `test_missione_villaggio` OK; `test_torres` 37; `test_arborea` 59; `test_calari` 69; `test_fauna_aree` 28; `test_visita` 33; `test_playground` OK; `test_caricamento` OK; `test_santu_ingresso` OK.
- **Build 2.3.0**: Web (`HistoriaKids-web-2.3.0.zip` **143.749.036 byte**, SHA-256 `dca0cd9d...`) e APK release `it.historiakids.game` versionCode **29**, versionName **2.3.0**, **201.170.293 byte**, SHA-256 `433994e4...`, firma v2/v3 stessa keystore (cert SHA-256 `50a4410d...`); file `Desktop\HistoriaKids-2.3.0.apk`, `Desktop\HistoriaKids-web-2.3.0.zip`; R2 `web/` e `apk/HistoriaKids-2.3.0.apk` verificati HTTP 200; portale `.env` aggiornato a 2.3.0 (commit historiapp `137c1eb`), richiede Publish Lovable.
- **Costi Vast**: ~0,31 USD (credito 5,65 -> 5,34 USD; spesa totale -34,35 -> -34,66 USD; pod 69576708 acceso, da spegnere solo su permesso).
### Aggiornamento 02/01/2027 - Build 2.3.2: +100 Pintadere per area e Pintadere nei monumenti, punto luminoso sulla mappa, bussola HUD, autosalvataggio immediato, punteggi e missioni nell'account online

- **Pintadere (+100 per Giudicato e nei monumenti)**:
  - aggiunti 100 punti sparsi in piu' per area (nuovi seed deterministici) oltre ai 200 esistenti: Torres 341 totali (317 all'aperto + 24 interni), Arborea 348 (309 + 39), Calari 349 (313 + 36), Gallura 401 (314 + 87).
  - 3 Pintadere dentro ogni monumento: Domus (3), Capanna (3), Casa del Pastore (3), Pozzo (3); **Nuraghe Monotorre**: 3 nella stanza + 3 lungo la scala + 3 sulla terrazza; **Nuraghe complessi**: 3 nella stanza + 3 sulla scala per ogni camera, 3 per corridoio, 3 nel cortile, 3 sulla terrazza grande.
- **Mappa**: punto luminoso giallo pulsante (alone, raggi, diamante e scritta OBIETTIVO) nella posizione dell'obiettivo corrente della missione giocata, per tutte le missioni e anche per il prossimo incaricato; nuova funzione `ottieni_obiettivo_posizione()` (testata).
- **Bussola HUD**: nuova `ui/bussola.gd` (76x76) a sinistra del pulsante MAPPA: cerchio scuro/oro, freccia dorata verso l'obiettivo rispetto alla telecamera, indicazione N del Nord e distanza in metri; aggiornata ogni frame tramite `ObiettivoMissione`.
- **Autosalvataggio immediato**: `GameState` ascolta `progression_changed`, `quest_changed`, `inventory_changed`, `pintadere_changed`, `collection_changed`, `character_changed`, `settings_changed` e richiede subito il salvataggio (scrittura differita a fine frame, una sola per raffica di eventi); `segnala_modifica()` per stato vaso/azioni; autosave di sicurezza ogni 5 s; salvataggio su chiusura/pausa/focus out; guardia `_caricamento_in_corso` per non salvare durante load/new_game; contatore `salvataggi_eseguiti` per i test.
- **Punteggi e missioni nell'account online**: verificato che il backend pubblico ha i punteggi (`game_scores`, classifica `roccotanica74` 1700); le missioni non erano presenti. Aggiunta la sincronizzazione in `Online`: `maybe_submit_progress()` salva in Supabase `user_metadata` la chiave `historiakids_progress` (punteggio/monete, missioni completate con titolo e area, missione attiva con obiettivo, distintivi, pintadere, data); `fetch_account()` legge `/auth/v1/user`, i punteggi personali da `game_scores` e calcola il migliore; login/registrazione sincronizzano la partita locale; nuovo pulsante "Punteggi e missioni" nel pannello Account online del gioco. Aggiornato anche il portale `historiapp`: la pagina account mostra "I tuoi punteggi" e "Le tue missioni" (commit `87e835d`, richiede Publish Lovable).
- **Test finali pod 69576708**: checker **0 errori / 1 warning GUT** (1389 file); compilazione **227 script / 0 rotti**; GUT **44/44 (954 asserzioni)**; `test_phase1` PASS (13 gruppi); `test_missioni_aree` **OK (55 controlli)**; `test_missione_villaggio` OK; `test_torres` 37; `test_arborea` 59; `test_calari` 69; `test_fauna_aree` 28; `test_visita` 33; `test_playground` OK; `test_caricamento` OK; `test_santu_ingresso` OK.
- **Build 2.3.2**: Web (`HistoriaKids-web-2.3.2.zip` **143.778.212 byte**, SHA-256 `cb433d1e...`) e APK release `it.historiakids.game` versionCode **31**, versionName **2.3.2**, **201.195.191 byte**, SHA-256 `840d87e9...`, firma v2/v3 stessa keystore (cert SHA-256 `50a4410d...`); file `Desktop\HistoriaKids-2.3.2.apk`, `Desktop\HistoriaKids-web-2.3.2.zip`; R2 `web/` e `apk/HistoriaKids-2.3.2.apk` verificati HTTP 200; portale `.env` aggiornato a 2.3.2 (commit historiapp `87e835d`), richiede Publish Lovable.
- **Costi Vast**: ~0,33 USD (credito 5,34 -> 5,01 USD; spesa totale -34,66 -> -34,99 USD; pod 69576708 acceso, da spegnere solo su permesso).