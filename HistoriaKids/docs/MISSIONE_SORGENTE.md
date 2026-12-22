# Missione 1 – La prova del Capotribù – Il mistero della sorgente perduta

Revisione 22/12/2026. La missione si svolge nel **paesaggio reale del villaggio**
(`worlds/village/village_demo.tscn`), non più nella scatola del Playground.
Conserva i sistemi esistenti (PlayerController, inventario, Quest Manager,
interazioni, enigmi, audio, animali, NPC) e riusa la **capanna visitabile** già
presente vicino a Santu Antine come capanna del Capotribù.

## 1. Struttura narrativa e di gioco

| Elemento | Realizzazione |
|---|---|
| **Problema** | Il villaggio ha sete: l'acqua buona viene da una sorgente oltre il torrente, ma il passaggio è bloccato. |
| **Motivazione** | Il Capotribù, seduto vicino al fuoco nella sua capanna, incarica Luca o Sofia di recuperare torcia e vaso, attraversare il torrente, liberare il passaggio, riempire il vaso alla sorgente e riportarlo al villaggio. |
| **Esplorazione** | Villaggio reale con capanne, nuraghe, Santu Antine, pozzo Santa Cristina e paesaggio esteso; capanna del Capotribù riconoscibile dal **fumo sul tetto**; sentiero naturale verso il torrente, la grotta e la sorgente. |
| **Ostacolo** | Torrente con **tre passaggi** (pietre, tronco da spostare, tavola), trasporto della pietra, ritorno tramite scorciatoia. |
| **Enigma** | Torcia per il braciere, vaso per l'acqua, pietra + piastra a pressione per aprire il cancello; piastra compatibile con oggetti di massa ≥ 7; recupero automatico della pietra se persa. |
| **Scoperta** | Sorgente provvisoria con musica di scoperta, +100 XP, sblocco `content.acqua_nuragica`, stele facoltativa nella grotta; sorgente/passaggio/ponte dichiarati enigmi narrativi inventati. |
| **Risultato** | Cancello aperto, scorciatoia calpestabile, vaso `EMPTY → FULL` solo con acqua della sorgente. |
| **Ricompensa** | Consegna al Capotribù: +500 XP missione, +100 XP scoperta, capitolo 1 (+1000 XP), distintivo **Custode della sorgente**, banner ricompensa temporaneo. |

## 2. Fasi e percorso

1. **Menu**: il pulsante `Missione 1  “La prova del Capotribù – Il mistero della sorgente perduta”` avvia una nuova partita in `village_demo` con `GameState.missione_1_attiva = true`.
2. **Ricerca della capanna**: all'avvio il tracker mostra solo **“Raggiungi la capanna del Capotribù”** (`Progresso: 0/7`). Dopo 18 s compare un suggerimento; dopo **50 s** arriva l'aiuto forte: testo più esplicito e **indicatore luminoso con etichetta** sulla capanna. Il giocatore parte nel villaggio, vicino alla piazza, con visuale verso ovest/nord-ovest.
3. **Capanna del Capotribù** (stessa capanna visitabile di prima: muri, tetto, pavimento, forno con fuoco, scaffale, arredi):
   - il Fabbro è stato sostituito dal **Capotribù seduto** vicino al fuoco (nuova animazione Blender `seduto`);
   - dal tetto esce **fumo** visibile dall'esterno (particelle);
   - quando il giocatore entra, il Capotribù **si alza** e apre il dialogo della missione (senza elenco soluzioni); con “Accetta la missione” lo stato passa a `ACCEPTED`;
   - su un tavolo dedicato nella capanna ci sono **torcia, vaso nuragico, corda e tavola**: si prendono con **E** o con il nuovo **pulsante MANO**; si vede l'animazione della mano che prende e il personaggio fa l'animazione di presa.
4. **Torrente** (a ovest della capanna, x≈-55, z 36–65): tre passaggi fisici:
   - **pietre** (z=42), attraversabili a piedi;
   - **tronco** (z=54) da spingere/trascinare nell'alloggiamento `PonteTronco`;
   - **tavola** (z=60) sullo `SlotTavola`.
   Barriere invisibili layer 2 impediscono di guadare; si aprono solo col passaggio giusto. Superando il torrente si attiva il checkpoint (`playground_sponda_nord`).
5. **Sentiero e grotta**: sentiero naturale verso ovest, **cinghiale** lungo il percorso (non bloccante), grotta sulla sponda ovest con braciere (luce graduale, particelle, suoni, stinger `scoperta`) e stele facoltativa.
6. **Enigma**: conca naturale chiusa da pareti rocciose con **cancello** (x=-68, z=66); fuori dalla conca ci sono **pietra** e **piastra a pressione** (x=-64, z=58.5). La pietra apre il cancello e la **scorciatoia** sul torrente (z=48), vicino alla capanna.
7. **Sorgente**: dentro la conca (x=-68, z=75) bacino provvisorio con acqua animata, luce e `WaterSourceComponent.is_spring=true`: avvicinandosi scatta la scoperta (musica, +100 XP, scheda enciclopedica, banner); il vaso si riempie **solo qui** con stato `FULL` + `vaso_da_sorgente`.
8. **Ritorno e consegna**: si torna alla capanna attraversando la scorciatoia; entrando il Capotribù si alza e mostra il pulsante **“Consegna il vaso”**; la missione passa a `COMPLETED`, il vaso viene svuotato, vengono assegnati XP, capitolo 1 e distintivo **Custode della sorgente**.

## 3. Macchina a stati

`NOT_STARTED → FIND_HUT → ACCEPTED → EQUIPMENT_READY → RIVER_CROSSED → CAVE_REACHED → BRAZIER_LIT → PUZZLE_SOLVED → SPRING_DISCOVERED → WATER_COLLECTED → RETURNED_TO_CHIEF → COMPLETED`

- `FIND_HUT` è lo stato iniziale della Missione 1 (prima dell'accettazione): obiettivo capanna, suggerimenti a 18 s e aiuto forte a 50 s con segnale `mission_help_triggered`.
- Lo stato è salvato in `GameState.quest_states["prova_capotribu"]`; salvato anche `missione_1_attiva` (salvataggio v5).
- Gestione azioni in anticipo, obiettivi facoltativi separati (`osserva_stele`, `incontra_cinghiale`), nessuna duplicazione XP, salvataggio/caricamento di stato, vaso, braciere, enigma, scorciatoia e checkpoint.
- Riuso completo di `QuestManager`, `QuestData`, `QuestObjective`, `QuestNPC`, `PressurePlate`, `PuzzleManager`, `DoorController`, `InteractiveProp`, `ObjectSocket`, `PlankBridgeSlot`, `FlammableComponent`, `WaterSourceComponent`, `InspectableComponent`, `ToolComponent`, `AnimalActor`.

## 4. Interfaccia

- **Tracker HUD**: nome missione, un solo obiettivo corrente, barra e `Progresso: X/7`, suggerimento facoltativo progressivo (18 s / 42 s; 18 s / 50 s per `FIND_HUT`).
- **Pulsante MANO** sopra SALTA/PARLA (controlli touch): icona mano, accoda l'interazione di presa; overlay animato della mano che prende al centro dello schermo + animazione pickup del personaggio.
- **Dialogo** più ampio (820×560) per leggere il testo senza tagli; banner ricompense temporaneo (4,5 s) in alto al centro.
- Aiuto dopo 50 s: suggerimento esplicito + colonna luminosa/etichetta **“Capanna del Capotribu”** sul tetto della capanna, nascosta dopo l'accettazione.

## 5. File modificati / aggiunti

| File | Modifica |
|---|---|
| `godot/core/game_state/game_state.gd` | `missione_1_attiva` salvato/caricato; già presenti `quest_states`, `vase_state`, `vase_from_spring`. |
| `godot/systems/quests/quest_manager.gd` | Stato `FIND_HUT`, `start_mission_1()`, segnale `mission_help_triggered`, soglia 50 s, testi aggiornati per il villaggio/capanna. |
| `godot/systems/dialogue/quest_npc.gd` | Supporto `seated_animation`, `auto_explain_on_enter`, `explain_radius`; si alza all'ingresso, spiega, si risiede all'uscita. |
| `godot/worlds/village/village_demo.gd` | Avvio Missione 1, spawn dedicato, capanna con Capotribù seduto, tavolo oggetti, fumo sul tetto, rimozione Fabbro e Capotribù dalla piazza. |
| `godot/worlds/village/missione_1_village.gd` | Nuovo percorso nel paesaggio reale: torrente 3 passaggi + scorciatoia, sentieri, cinghiale, grotta, enigma, conca, sorgente, indicatore capanna. |
| `godot/ui/main_menu.gd` | Pulsante rinominato “Missione 1 – La prova del Capotribù – Il mistero della sorgente perduta” e avvio su `village_demo`. |
| `godot/ui/ui.gd` | Tracker per `FIND_HUT`/Missione 1, pulsante MANO, overlay mano animata, popup più grande. |
| `godot/player/controller/player.gd` | Animazione di presa anche per `ToolComponent` e trigger overlay mano. |
| `godot/assets/models/personaggi/Capotribu_nuragico.glb` | Nuova animazione `seduto` (8 animazioni totali). |
| `godot/assets/icons/ui/mano.png` | Nuova icona pulsante mano. |
| `tools/aggiungi_seduto.py` | Script Blender per aggiungere l'animazione `seduto` preservando le altre. |
| `godot/tests/test_missione_villaggio.gd/.tscn` | Test end-to-end della Missione 1 nel villaggio. |
| `godot/tests/gut/test_controls.gd`, `test_systems.gd`, `test_animali_personaggi.gd` | Test menu Missione 1, pulsante MANO, stato FIND_HUT/aiuto 50 s, animazione `seduto`. |

## 6. Sistemi riutilizzati
PlayerController (movimento/camera/trasporto/torcia/vaso), inventario e ToolCatalog, Interactable/ToolComponent/InspectableComponent/FlammableComponent/WaterSourceComponent, InteractiveProp/ObjectSocket/PlankBridgeSlot/WeightTrigger/PressurePlate/PuzzleManager/DoorController, SaveSystem/CheckpointComponent, QuestManager/QuestNPC, AudioManager/MusicManager/AudioBank, AnimalActor, UI HUD/toast/pausa/inventario/enciclopedia, modelli della capanna visitabile e ambiente del villaggio.

## 7. Nuovi asset necessari
- **Nessun asset esterno nuovo**: sorgente, sentiero, conca e ponte-scorciatoia sono procedurali; fumo e icona mano generati internamente.
- Nuova animazione `seduto` sul GLB esistente del Capotribù.
- Resta opzionale un modello definitivo futuro di sorgente/grotta.

## 8. Test
- `test_missione_villaggio.tscn`: **`TEST_MISSIONE_VILLAGGIO_OK`** — tracker `FIND_HUT`, indicatore dopo 50 s, Capotribù seduto→in piedi/dialogo, missione accettata, pulsante MANO + animazione mano + oggetti, passaggio pietre, tronco, tavola, grotta/braciere/stele, enigma/cancello/scorciatoia, sorgente + vaso FULL, scorciatoia attraversata, consegna al Capotribù e `COMPLETED` con distintivo.
- Gut: **35 test, 591 assert, tutti verdi**.
- Smoke village exit=0; **APK 237,4 MB** -> `Desktop\\HistoriaKids-test-20261222-1447.apk`.
- `test_phase1.tscn`: **PASS - 13 gruppi**; `test_playground.tscn` legacy: **`TEST_PLAYGROUND_OK`**.
- Checker progetto, script, smoke e APK: vedi `PROJECT_STATUS.md`.

## 9. Criteri di accettazione
- Missione nell'ambiente reale del villaggio, nessuna scatola con 4 pareti: **sì**.
- Nome menu richiesto: **sì**.
- Suggerimento iniziale capanna + aiuto dopo 50 s: **sì**.
- Capanna visitabile riusata con Capotribù seduto, si alza e spiega, fumo dal tetto: **sì**.
- Oggetti nella capanna e pulsante MANO sopra SALTA/PARLA con mano visibile che prende: **sì**.
- Tre percorsi sul torrente, nessun blocco per oggetto perso, nessun combattimento, completamento tramite ritorno al Capotribù: **sì**.
- Compatibilità futura cooperativa: stato serializzabile in `GameState`.
