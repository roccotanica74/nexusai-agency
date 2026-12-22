# Missione 1 — La prova del Capotribù — Il mistero della sorgente perduta

Revisione 22/12/2026 (terza). La missione si svolge nel **paesaggio reale del
villaggio e del Monte Pulchiana** (`worlds/village/village_demo.tscn`) e usa
**solo elementi già esistenti nel mondo**:
- la **capanna visitabile** del villaggio come capanna del Capotribù;
- la **prima domus** sul sentiero del Monte Pulchiana (con il **bastone** da raccogliere vicino alla facciata);
- la **seconda domus** (Tomba delle Fate), con:
  - **fuoco accanto alla domus** (`FaloNuragico`) spento di giorno e acceso di notte come gli altri falò, con punto per accendere la torcia;
  - **grotta** = camera interna visitabile della domus (`DomusInterno`), con il **vaso nuragico** da prendere in un angolo;
- il **Pozzo di Santa Cristina** in cima al sentiero del monte, con un **fuoco sempre acceso** vicino al pozzo e la vasca d'acqua interna (`pozzo_interno.gd`);
- il **ponte antico rotto al centro** sul sentiero est verso il monte: per attraversarlo serve la **tavola** (`PlankBridgeSlot`);
- **5 cinghiali, 2 mufloni e 2 cervi** lungo il cammino della montagna (`AnimalActor` indipendenti).

Non esistono più torrente finto, barriere invisibili, grotta a cubi, conca,
cancello, sorgente provvisoria, ponte-scorciatoia o cinghiale inventato.

## 1. Struttura narrativa e di gioco

| Elemento | Realizzazione |
|---|---|
| **Problema** | Il villaggio ha bisogno dell'acqua del Pozzo di Santa Cristina, in cima al Monte Pulchiana. |
| **Motivazione** | Il Capotribù, seduto vicino al fuoco nella sua capanna, si alza e guarda il giocatore quando entra, poi lo incarica di prendere torcia e tavola, attraversare il ponte rotto, accendere la torcia alla seconda domus, prendere il vaso nella grotta, salire al Pozzo e riportare l'acqua. |
| **Esplorazione** | Villaggio reale, sentiero est con ponte antico rotto, prima domus con bastone, seconda domus con fuoco giorno/notte e grotta interna, sentiero a tornanti fino alla vetta con il Pozzo di Santa Cristina e il suo fuoco sempre acceso. |
| **Ostacolo** | Ponte est rotto al centro: senza la tavola non si attraversa; la torcia si accende solo vicino a un fuoco; la grotta si visita strisciando dal portello basso; la discesa nel pozzo porta alla camera a tholos con la vasca. |
| **Scoperta** | Discesa nella camera della vasca del Pozzo: +100 XP, scheda `content.acqua_nuragica`, banner ricompensa. |
| **Risultato** | Vaso `EMPTY → FULL` con acqua del Pozzo (`vaso_da_sorgente=true`). |
| **Ricompensa** | Consegna al Capotribù: +500 XP missione, capitolo 1 (+1000 XP), distintivo **Custode della sorgente**, banner ricompensa. |

## 2. Fasi e percorso

1. **Menu**: `Missione 1` (e anche `Inizia`/`Continua`) chiede **sempre prima** la scelta tra **prima persona** e **terza persona**; solo dopo la scelta avvia il gioco.
2. **Ricerca della capanna**: tracker `Raggiungi la capanna del Capotribù` (`Progresso: 0/7`), suggerimento a 18 s, aiuto forte a 50 s con indicatore luminoso/etichetta sulla capanna.
3. **Capanna del Capotribù** (capanna visitabile esistente):
   - il Capotribù è **seduto** vicino al fuoco (animazione Blender `seduto`); quando il giocatore entra si **alza** (raggio 4,9 m), si gira per **guardarlo** e apre il dialogo della missione; quando esce si risiede;
   - fumo sul tetto (`FumoCapanna`), tavolo con **torcia, corda, tavola** prendibili con **MANO/E** e animazione della mano; **il vaso non è più qui**;
   - scelta `Recupera l'equipaggiamento: prendi la torcia nella capanna del Capotribù`.
4. **Ponte antico rotto (sentiero est verso il Monte Pulchiana)**: il ponte `PonteLegno1` è consumato, con assi storte/mancanti, muschio, corrimano spezzati e un **varco centrale senza collisione** (circa 3 m). Con la tavola equipaggiata, vicino al centro si usa **R/AZIONE** (`PlankBridgeSlot` `SlotTavolaPonte`): compare la passerella e si attraversa a piedi. Senza tavola si cade nel varco.
5. **Prima domus**: vicino alla facciata c'è il **bastone** (`OBJ011_bastone`), raccoglibile con MANO/E e aggiunto ai 10 strumenti dell'inventario.
6. **Seconda domus — fuoco**: sulla piazzola c'è un `FaloNuragico` accanto alla facciata. Di **giorno è spento** (solo pietre e legna), di **notte è acceso** con fiamma e luce, come gli altri falò del villaggio (`CicloGiornoNotte.e_notte()`). Avvicinandosi con la torcia, con **AZIONE** o E/MANO la si accende; lontano da un fuoco la torcia non si accende.
7. **Seconda domus — grotta e vaso**: il portello basso laterale porta al tunnel strisciato e alla camera sepolcrale visitabile già esistente (`domus_interno.gd`). In un angolo della camera c'è il **vaso nuragico** (`VasoCameraSecondaDomus`, posizione locale `(2.65, 0.02, -3.55)`), da prendere con MANO/E.
8. **Sentiero fino al Pozzo**: si riprende il sentiero a tornanti; lungo il cammino si incontrano **5 cinghiali, 2 mufloni e 2 cervi** indipendenti (`AnimalActor` con raggio, velocità e stato propri). In vetta, alla fine del sentiero, c'è il **Pozzo di Santa Cristina** (`245, 64, 130`) con spianata, foro nella collisione del terreno per la scala e un **fuoco sempre acceso** accanto all'ingresso (`FuocoPozzoSantaCristina`).
9. **Discesa e scoperta**: si scende la scala di pietra fino alla camera a tholos; avvicinandosi alla vasca scatta la scoperta dell'acqua (musica, +100 XP, scheda enciclopedica, banner). La vasca contiene un `WaterSourceComponent.is_spring=true`.
10. **Riempi il vaso**: equipaggiato il vaso, con **AZIONE** (o R) vicino alla vasca si riempie con l'acqua del Pozzo (`FULL`, `vaso_da_sorgente=true`).
11. **Ritorno e consegna**: si riscende il sentiero fino alla capanna; il Capotribù si alza e guarda il giocatore, mostra **Consegna il vaso**; missione `COMPLETED`, XP, capitolo 1 e distintivo **Custode della sorgente**.

## 3. Macchina a stati

`NOT_STARTED → FIND_HUT → ACCEPTED → EQUIPMENT_READY → RIVER_CROSSED → CAVE_REACHED → BRAZIER_LIT → PUZZLE_SOLVED → SPRING_DISCOVERED → WATER_COLLECTED → RETURNED_TO_CHIEF → COMPLETED`

Gli identificativi interni degli stati e degli eventi sono mantenuti compatibili con il Playground legacy (`gameplay_playground.tscn` resta solo test, non raggiungibile dal menu). I testi visibili di obiettivi e suggerimenti sono quelli della nuova missione.

Mappatura eventi nella missione:
- `collect_tool torcia` → `ACCEPTED → EQUIPMENT_READY` (torcia presa in capanna);
- `checkpoint playground_sponda_nord` → torcia accesa al fuoco della seconda domus (`RIVER_CROSSED`);
- `enter_cave grotta_playground` → ingresso nella grotta interna della seconda domus (`CAVE_REACHED`);
- `collect_tool vaso` → vaso raccolto nell'angolo della camera;
- `light braciere_grotta` → dopo il vaso, si prosegue verso il Pozzo (`BRAZIER_LIT`);
- `solve_puzzle playground_pressione` → arrivo al Pozzo (`PUZZLE_SOLVED`);
- `discover sorgente` → discesa nella camera della vasca (`SPRING_DISCOVERED`);
- `fill_vase sorgente` → vaso pieno (`WATER_COLLECTED`);
- `deliver` → consegna al Capotribù (`COMPLETED`).

## 4. Interfaccia

- **Tracker HUD**: nome missione, un solo obiettivo corrente, barra e `Progresso: X/7`, suggerimento facoltativo progressivo (18 s / 42 s; 18 s / 50 s per `FIND_HUT`).
- **Pulsanti touch** (dall'alto verso il basso): **AZIONE** (torcia / usa strumento, sostituisce F e R su touch), **MANO** (prendi/interagisci con animazione), **PARLA**, **SALTA**, joystick semitrasparente.
- **Tastiera**: F/R torcia e strumento, E interagisci, I inventario; il nuovo pulsante AZIONE accoda `usa_strumento()` (per la torcia equivale a F).
- Popup dialogo 820x560, banner ricompense 4,5 s, indicatore luminoso sulla capanna dopo 50 s.
- Inventario con **10 strumenti**: torcia, corda, martello, ascia, vaso, cesta, tavola, arco, sacca, **bastone** (icona `OBJ011_bastone.png`, modello `OBJ011_bastone.tscn`).

## 5. File modificati / aggiunti

| File | Modifica |
|---|---|
| `godot/worlds/village/missione_1_village.gd` | Missione su elementi esistenti; fuoco domus giorno/notte; fuoco sempre acceso al Pozzo; vaso nell'angolo della camera della seconda domus; bastone vicino alla prima domus; eventi aggiornati. |
| `godot/worlds/village/monte_visitabile.gd` | Pozzo in vetta con spianata/foro/solaio; ometto spostato; esclusione rocce/vegetazione; **5 cinghiali + 2 mufloni + 2 cervi** indipendenti lungo il sentiero. |
| `godot/worlds/village/village_demo.gd` | Pozzo in vetta; capanna senza vaso (torcia, corda, tavola); Capotribù con raggio di ingresso 4,9 m e dialoghi aggiornati; spawn Missione 1 semplificato. |
| `godot/worlds/village/ambiente_esteso.gd` | Ponte est `PonteLegno1` antico/rotto al centro (assi mancanti/storte, muschio, corrimano spezzati, varco senza collisione) + `PlankBridgeSlot` `SlotTavolaPonte`. |
| `godot/worlds/village/falo_nuragico.gd` | Fix inizializzazione: `accendi(false)` applica davvero lo stato spento al primo frame; i falò seguono correttamente giorno/notte. |
| `godot/worlds/village/ciclo_giorno_notte.gd` | Metodo `e_notte()`. |
| `godot/systems/dialogue/quest_npc.gd` | Rotazione dello sguardo in coordinate locali (funziona con capanna ruotata) e più rapida; il Capotribù guarda il giocatore. |
| `godot/worlds/village/pozzo_interno.gd` | `WaterSourceComponent` sulla vasca (`is_spring=true`) e `nella_camera_vasca()`. |
| `godot/systems/inventory/tool_catalog.gd` | Aggiunto **bastone** (10 strumenti). |
| `godot/assets/icons/strumenti/OBJ011_bastone.png`, `godot/assets/models/oggetti/OBJ011_bastone.tscn` | Nuova icona e nuovo modello del bastone (generati internamente, nessun costo Replicate). |
| `godot/player/controller/player.gd` | Torcia solo vicino a fonti di fuoco; AZIONE; modello del bastone impugnato; testi HUD. |
| `godot/ui/ui.gd` | Pulsante touch `AZIONE` sopra `MANO`; coda azione. |
| `godot/ui/main_menu.gd` | Scelta vista obbligatoria prima di iniziare, continuare o avviare la Missione 1. |
| `godot/systems/quests/quest_manager.gd` | Stati/obiettivi/suggerimenti/messaggi aggiornati (torcia → ponte/tavola/fuoco → grotta/vaso → Pozzo → vasca). |
| `godot/resources/quests/prova_capotribu.tres` | Descrizioni obiettivi aggiornate. |
| `godot/worlds/nuragic_age/gameplay_playground.gd` | Aggiunto `Strumento_bastone` per mantenere il test legacy compatibile con i 10 strumenti. |
| `godot/tests/test_missione_villaggio.gd` | Test aggiornato: fuochi giorno/notte, vaso in camera, bastone, animali (5/2/2), ponte rotto con tavola, Capotribù che guarda, percorso completo. |
| `godot/tests/gut/test_controls.gd`, `test_systems.gd`, `godot/tests/test_phase1.gd` | Test vista obbligatoria, AZIONE, 10 strumenti, testi obiettivi. |
| `godot/tests/capture_missione.gd/.tscn` | Screenshot di verifica (domus/fuoco giorno e notte, pozzo, ponte, bastone, vaso, animale). |

## 6. Nuovi asset esterni
- **Nessuno**: riuso dei GLB esistenti (`PozzoSantaCristina_v01.glb`, `DomusDelleFate.glb`, animali `ANI002/003/004`, `OBJ004`, `OBJ010`, `OBJ001`), del `FaloNuragico` procedurale e dell'icona `mano.png`. Icona e modello del bastone sono generati internamente (PNG + scena Godot).

## 7. Test
- `test_missione_villaggio.tscn`: assenza geometrie inventate; fuoco domus spento di giorno/acceso di notte; fuoco Pozzo sempre acceso; vaso in camera; bastone vicino prima domus; 5 cinghiali/2 mufloni/2 cervi indipendenti; ponte rotto attraversato con tavola; Capotribù in piedi e rivolto al giocatore; torcia accesa al fuoco con AZIONE; ingresso grotta; vaso raccolto; arrivo al Pozzo; discesa reale della scala fino alla vasca; scoperta; vaso FULL; consegna e `COMPLETED`.
- GUT: vista obbligatoria, AZIONE, catalogo 10 strumenti, stati e salvataggi.
- `test_phase1` 13 gruppi e `test_playground` legacy mantenuti compatibili.

## 8. Criteri di accettazione
- Fuoco sempre acceso vicino al Pozzo: **sì**.
- Fuoco davanti alla seconda domus spento di giorno e acceso di notte: **sì**.
- Vaso prendibile nell'angolo della camera della seconda domus: **sì**.
- Bastone tra gli strumenti e raccoglibile vicino alla prima domus: **sì**.
- 5 cinghiali, 2 mufloni, 2 cervi indipendenti lungo il cammino della montagna: **sì**.
- Ponte antico rotto al centro, attraversabile solo con la tavola: **sì**.
- Capotribù si alza e guarda il giocatore quando entra: **sì**.
- Scelta vista obbligatoria, pulsante AZIONE sopra MANO, nessun combattimento/multiplayer/RPG: **sì**.

## Aggiornamento 22/12/2026 (quarta revisione) - Animali sul sentiero, sistema fuochi, Capotribu e asset da oggetti2

- **Animali montagna**: 5 cinghiali, 2 mufloni e 2 cervi ora usano `AnimalActor` con vincolo al sentiero e ai bordi (`stay_on_path`, `path_points`, `max_path_distance = 3.2`) e seguono la quota del terreno (`_altezza_rete`), quindi non camminano piu' sulle pareti. Quando il giocatore si avvicina (raggio 4.2 m) fuggono brevemente lungo il sentiero (0.9-1.5 s), si allontanano un po' e poi si fermano girandosi a guardarlo (`look_distance = 10 m`).
- **Fuochi**:
  - ogni `FaloNuragico` crea automaticamente il figlio `AccensioneTorcia` (`TorchIgnitionComponent`, gruppo `fonti_fuoco`): la torcia si accende da tutti i fuochi del gioco;
  - aggiunto `AccensioneTorciaFucina` anche alla fucina della capanna;
  - `CicloGiornoNotte` gestisce tutti i nodi nel gruppo `fuochi`: `sempre_acceso` resta accesso giorno/notte, gli altri seguono il ciclo;
  - 13 fuochi su 6 zone: **villaggio** 3, **bosco** 2, **monumenti** 2, **area_remota** 2, **spiaggia** 2, **monte** 2 (seconda domus + Pozzo). Sempre accesi: 4/13 (~30,8%): villaggio centro, area remota, spiaggia, Pozzo di Santa Cristina. Nuovi fuochi in bosco, area remota e spiaggia (2); fuochi di domus e Pozzo creati nel `MontePulchiana` e presenti sempre.
- **Capotribu**: seduta spostata davanti alla porta (locale `(-0.55, 0.02, 1.35)`), lontano dal forno; la panca e' dietro di lui. Da seduto le gambe e i piedi sono visibili; all'ingresso si alza, si gira e guarda il giocatore.
- **Asset 3D da `Desktop\oggetti2`** (Replicate `hyper3d/rodin` Gen-2 + Blender sul pod, `tools/prep_oggetti2.py`):
  - `Corda di fibra naturale arrotolata-2.png` -> `OBJ002_rope.glb` + `corda.blend`;
  - `Tavola di legno rustica invecchiata-4.png` -> `OBJ001_wooden_plank.glb` + `tavola.blend`;
  - `Torcia primitiva con fiamme luminose-1.png` -> `OBJ010_torch.glb` + `torcia.blend`;
  - `Vaso di terracotta antico decorato-3.png` -> `OBJ004_nuragic_vase.glb` + `vaso.blend`;
  - `Ponte di legno antico spezzato.png` -> `assets/models/env/PonteAntico_v01.glb` + `ponte.blend`, usato come modello visuale del ponte antico rotto (sostituisce le assi procedurali del tratto centrale).
  - Tutti i GLB sono stati normalizzati (base a terra, centro XZ), decimati (14k tris strumenti, 28k ponte), texture ridotte a 1024 px; i file `.blend` sorgente sono in `HistoriaKids/source_assets/blend/` e in `Desktop\HistoriaKids-3D-oggetti2\3-FINITI`.
  - Nuove icone 512x512 RGBA ricavate dalle immagini `oggetti2` per corda, tavola, torcia, vaso.
  - `PlankBridgeSlot` aggiornato alle dimensioni della nuova tavola (1.80 x 0.391 x 0.089 m) e il modello del ponte antico ha materiale scurito per integrarsi con l'ambiente.

### Aggiornamento 22/12/2026 (quinta revisione) - Ponte antico senza rampe e Capotribu in piedi

- **Ponte antico (sentiero est)**: rimosse completamente le rampe procedurali (grafica e collisione). Resta solo il modello 3D da `oggetti2`, diviso in due tronconi (`PonteLatoNegZ` / `PonteLatoPosZ`) posizionati dal ciglio del fiume (`L_end = w + 7.4`) con piano a `H = 0.66 m`: dal prato si sale solo con un **salto** (gradino 0.32 m).
- **Varco centrale ampio**: `gap_half = 2.8 m` (varco 5,6 m) per impedire il salto anche in corsa; la tavola posata dallo `SlotTavolaPonte` è lunga 6,2 m e collega i due tronconi. Senza tavola, camminando o saltando nel varco si cade nell'acqua.
- **Caduta in acqua e ritorno**: `AmbienteEsteso` rileva la caduta nel fiume presso il ponte antico e riposiziona il giocatore sul sentiero a **10 secondi di cammino** dal ponte (36 m indietro lungo il percorso verso il villaggio, calcolato da `TerritorioExtra`) con messaggio a schermo.
- **Capotribu**: non è più seduto; sta **in piedi davanti al fuoco** (posizione locale `(-1.25, 0.02, 1.15)`), rivolto verso l'ingresso. Quando il giocatore entra nella capanna si gira a guardarlo, si muove (animazione `talk`) e parla; gambe e piedi sono sempre visibili.
- **Test**: `test_missione_villaggio` verifica niente rampe, due tronconi del modello, salto obbligatorio per salire, caduta camminando e saltando con ritorno al punto a 10 s dal ponte, traversata solo con la tavola, Capotribu in piedi davanti al fuoco con animazione attiva.

### Aggiornamento 22/12/2026 (sesta revisione) - Casa del pastore con gregge, domus buie con torcia, ponte fedele, camminata e mano 3D

- **Casa del pastore + 5 pecore**: modello 3D generato dall'immagine `Ricostruzione di una casa nuragica primitiva-2.png` e inserito dopo il ponte nello spazio subito dopo la prima domus (`MontePulchiana/CasaPastore`, collisione, spianata e masso di raccordo). Attorno pascolano 5 pecore (`ANI001_sheep`, pascolo/animation graze) vincolate al cortile: se il giocatore si avvicina si allontanano e poi si girano a guardarlo.
- **Domus buie**: rimosse le luci fisse interne da entrambe le domus; `CicloGiornoNotte` abbassa la luce ambiente quando il giocatore e' dentro una domus (gruppo `limite_camera_domus`). Senza torcia accesa l'interno e' quasi nero; con la torcia accesa la luce illumina la camera.
- **Ponte antico fedele all'immagine**: `PonteAntico_v01.glb` rigenerato dai modelli originali con proporzioni fedeli (larghezza 2,6 m, altezza 2,05 m, tronconi 3,4 m, piano a 1,074 m dalla base) e materiali originali (pietra e legno riconoscibili). Fiume ristretto dolcemente attorno al ponte (`w=2,45` per ~26 m), tronconi a `L_end=6,2 m`, niente rampe, piano a `H=0,66 m` raggiungibile con un salto, varco 5,6 m, tavola 6,2 m, caduta in acqua con ritorno a ~10 s / ~36 m dal ponte.
- **Camminata**: velocita' base abbassata a 3,0 m/s; dopo 4 s consecutivi con "avanti" premuto sale a 4,3 m/s; leggera oscillazione verticale della camera (headbob 0,038 m) sincronizzata col passo.
- **Mano realistica con oggetto**: generata da `Mano con bracciale in pelle e pelliccia.png` (mano + avambraccio con bracciale in pelle, stringhe e pelliccia), ottimizzata in `ManoBracciale_v01.glb`; visibile in prima persona davanti alla camera e in terza persona sul personaggio, impugna lo strumento equipaggiato (torcia, tavola, vaso, bastone, ecc.) e oscilla con il passo.

### Aggiornamento 22/12/2026 (settima revisione) - Interno casa pastore, vita attorno alla casa, Pozzo notte, fuochi torri, HUD con Mappa ed Energia

- **Interno casa del pastore visitabile**: nuovo `casa_pastore_interno.gd` con sala in pietra/legno/travi e tetto di canne, pilastro centrale con simboli rossi, focolare in pietra con pentola sospesa e luce tremolante, due panche con pelli, mensole con vasi, stuoia, anfore e cesti. Si entra avvicinandosi alla porta esterna del portico (auto-ingresso con vista in prima persona) e si esce camminando verso la porta interna; test di ingresso/uscita e contenuti.
- **Vita attorno alla casa (`casa_pastore_vita.gd`)**: fumo visibile dal tetto; madre con bambino (nuovo modello `MadreBambino.glb` generato dall'immagine Desktop `Madre e bambino in abiti tradizionali-6.png`, rig 20 ossa + 7 animazioni) fuori vicino alla pecora: all'avvicinarsi del giocatore cammina fino alla porta, entra in casa e resta vicino al fuoco (visibile anche nell'interno); contadino nuragico con zappa che zappa la terra davanti a casa, ogni tanto entra in casa e poi esce a continuare; se il giocatore si avvicina si gira verso di lui e dice "Chi è?" (fumetto + audio), riprendendo dopo che si allontana.
- **Pozzo di Santa Cristina di notte**: di notte le luci fisse della camera si spengono e l'ambiente interno viene ridotto (come nelle domus): serve la torcia accesa per vedere; resta solo un debole raggio lunare bluastro dall'oculo. L'oculo mostra un cielo notturno stellato con la luna piena (texture dedicata giorno/notte) visibile guardando in alto dalla camera.
- **Fuochi notturni sulle torri (`fuoco_torre.gd`)**: di notte si accendono piccoli fuochi in cima ai nuraghe monotorre (Nuraghe, Nuraghe 2, Nuraghe 12), un fuoco medio su Santu Antine e un fuoco grande su Nuraghe Losa; spenti di giorno, non alterano il rapporto ~30%% dei fuochi di gioco.
- **Santu Antine e Nuraghe Losa ingranditi del 30%%**: scala 1,40 -> 1,82 (modello e collisione), fuochi in cima riposizionati automaticamente; alberi Leccio Losa spostati per non finire dentro il modello.
- **HUD**: barra **Energia** in alto al centro (verde al 100%% -> rossa verso zero): -3%% ogni 5 s di camminata, -5%% ogni 5 s di corsa massima; al 30%% compare "Attenzione, devi riposare e mangiare" e la musica passa allo stato drammatico "pericolo"; da fermo +5%% ogni 10 s. Pulsante **MAPPA** di fianco a STRUMENTI: mappa quasi a tutto schermo con villaggio, nuraghi, capanne/case, domus, ponti, fiume, Monte Pulchiana, casa del pastore, Pozzo, posizione del giocatore e obiettivi Missione 1 lampeggianti. Pulsante STRUMENTI ingrandito (MENU invariato). Versione `v0.6.0` e FPS in piccolo sotto il joystick.
- **Barra di caricamento**: dal menu il villaggio viene caricato in background (`ResourceLoader.load_threaded_request`) con overlay e barra di avanzamento/percentuale, poi nascosto a scena pronta.
- **Mano**: migliorata la presa di torcia e corda nel viewmodel in prima persona.
