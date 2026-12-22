# La prova del Capotribù – Il mistero della sorgente perduta

Revisione della prima missione del Gameplay Playground (22/12/2026).
Obiettivo: trasformare la dimostrazione tecnica in una breve avventura
narrativa, conservando tutti i sistemi già funzionanti (player controller,
inventario, Quest Manager, interazioni fisiche, enigmi, audio, animali, NPC).

## 1. Struttura narrativa e di gioco

| Elemento richiesto | Come è realizzato |
|---|---|
| **Problema da risolvere** | Il villaggio non ha più acqua buona: la sorgente oltre il torrente è irraggiungibile perché il passaggio è bloccato. |
| **Motivazione narrativa** | Il Capotribù incarica Luca o Sofia: raggiungere la sorgente, liberare il passaggio, riempire il vaso e riportare l'acqua al villaggio. |
| **Esplorazione / Scoperta del mondo** | Banco degli strumenti in piazza, tre percorsi sul torrente, sentiero naturale verso la grotta, grotta con braciere e stele, cancello, sorgente, ponte-scorciatoia a est. Animali opzionali lungo il cammino (pecora, muflone, cervo, cinghiale sul sentiero). |
| **Ostacolo / Azione e movimento** | Attraversamento del torrente (pietre, tronco-ponte, tavola), trasporto della pietra sulla piastra a pressione, ritorno tramite la scorciatoia. |
| **Enigma / Ingegno e strumenti** | Torcia per il braciere, vaso per l'acqua, pietra + piastra a pressione per aprire il cancello; la piastra accetta qualunque oggetto fisico con massa sufficiente (≥ 7). |
| **Scoperta / Conoscenza storica** | Scoperta della sorgente: musica di scoperta, sblocco di `content.acqua_nuragica`, stele dipinta facoltativa nella grotta. L'acqua è documentata come bene prezioso; sorgente, passaggio e ponte di tronco sono dichiarati enigmi narrativi inventati. |
| **Risultato / Conseguenza delle proprie azioni** | Il cancello si apre, la scorciatoia a est diventa calpestabile, il vaso passa da `EMPTY` a `FULL` (solo con acqua della sorgente). |
| **Ricompensa / Progressione personale** | Consegna del vaso al Capotribù: +500 XP missione, +100 XP scoperta sorgente, capitolo 1 (+1000 XP), distintivo/medaglia **Custode della sorgente**, scheda enciclopedica, notifica temporanea delle ricompense. |

## 2. Fasi della missione

1. **Accettazione e preparazione** – dialogo con il Capotribù (spiega il problema e indica torcia e vaso sul banco); obiettivo corrente: recuperare torcia e vaso nuragico (tavola e corda restano facoltativi).
2. **Attraversamento del torrente** – l'interfaccia dice solo “Trova un modo per attraversare il torrente”; restano attivi i tre percorsi (pietre, tronco, tavola) e il checkpoint sulla sponda nord.
3. **Esplorazione del sentiero** – sentiero di terra battuta dalla sponda nord alla grotta (sulla sponda nord), cinghiale lungo il percorso (si può attendere, aggirare o passare altrove), avvistamenti facoltativi degli altri animali.
4. **Esplorazione della grotta** – torcia equipaggiata e accesa, braciere con accensione graduale (circa 1,2 s), particelle, suoni e stinger musicale di scoperta; stele facoltativa.
5. **Enigma ambientale** – obiettivo “Trova un modo per liberare il passaggio”; pietra trasportabile + piastra a pressione + cancello; reset automatico se la pietra cade nel torrente o esce dall'area.
6. **Scoperta della sorgente** – bacino provvisorio con acqua animata al posto della vecchia colonna luminosa; avvicinandosi si attiva la scoperta (musica, +100 XP, scheda enciclopedica); il vaso si riempie solo alla sorgente (`EMPTY` → `FULL`, flag `vaso_da_sorgente`).
7. **Ritorno al villaggio** – dopo l'enigma si apre un ponte-scorciatoia a est sul torrente; si torna dal Capotribù, si consegna il vaso pieno con il pulsante “Consegna il vaso”, si completa la missione.

## 3. Macchina a stati (Quest Manager)

Stati della missione principale `prova_capotribu`:

`NOT_STARTED → ACCEPTED → EQUIPMENT_READY → RIVER_CROSSED → CAVE_REACHED → BRAZIER_LIT → PUZZLE_SOLVED → SPRING_DISCOVERED → WATER_COLLECTED → RETURNED_TO_CHIEF → COMPLETED`

- Stato salvato in `GameState.quest_states["prova_capotribu"]` (salvataggio v5), monotono durante la missione.
- **Azioni in anticipo**: strumenti già posseduti, checkpoint già attivo, enigma già risolto, vaso già pieno dalla sorgente, grotta/braciere già visitati prima di accettare vengono riallineati da `Quests.sync_with_world()` e `Playground._on_quest_accepted()`.
- **Obiettivi facoltativi separati**: `osserva_stele`, `incontra_cinghiale`; non bloccano stato o completamento.
- **Nessuna ricompensa duplicata**: XP missione/capitolo via `GameState.complete_quest/unlock_chapter`, scoperta sorgente via `award_once("playground.sorgente", 100)`, enigma via `GameState.complete_puzzle`, stele via `award_once`.
- **Salvataggio/caricamento**: stato missione, vaso (`vase_state`, `vase_from_spring`), progressi, strumenti, enigma, checkpoint e punto di nascita; braciere, scorciatoia e sorgente scoperta ripristinati senza duplicare eventi; il giocatore riparte dal checkpoint nord se la missione è in corso oltre il torrente.

## 4. Interfaccia

- **Tracker missione** nell'HUD (in alto a sinistra): nome missione, **un solo obiettivo corrente**, barra di avanzamento e testo `Progresso: X/7`.
- **Suggerimenti facoltativi e progressivi**: compaiono solo dopo 18 s (primo indizio) e 42 s (indizio più esplicito) senza avanzamento nello stesso stato; reset a ogni cambio stato.
- **Notifica temporanea ricompense**: banner dorato in alto al centro (4,5 s) per missione accettata, scoperte, vaso pieno e completamento.
- Il dialogo iniziale del Capotribù non elenca tutti gli obiettivi né le soluzioni; il dialogo attivo mostra obiettivo corrente e suggerimento; a missione pronta appare il pulsante “Consegna il vaso”.
- La pausa mantiene il riepilogo completo degli obiettivi.

## 5. File modificati

| File | Modifica |
|---|---|
| `godot/core/game_state/game_state.gd` | `SAVE_VERSION=5`, `quest_states`, `vase_state`, `vase_from_spring`; reset/save/load. |
| `godot/systems/quests/quest_data.gd` | Campi `sequential`, `show_objectives_in_dialogue`. |
| `godot/resources/quests/prova_capotribu.tres` | Nuova trama, 9 obiettivi obbligatori in sequenza + 2 facoltativi. |
| `godot/systems/quests/quest_manager.gd` | Macchina a stati, fasi/obiettivi/suggerimenti, sync azioni in anticipo, consegna al Capotribù, protezione XP, nuovi segnali. |
| `godot/systems/progression/medal_catalog.gd` | Nuovo distintivo `custode_sorgente`; `esploratore` aggiornato. |
| `godot/systems/audio/audio_bank.gd`, `music_manager.gd` | Stinger `scoperta` (riusa `mus_ricompensa.ogg`, senza loop). |
| `godot/worlds/nuragic_age/gameplay_playground.gd` | Grotta nord, sentiero naturale, cinghiale sul percorso, sorgente provvisoria, scorciatoia est, trigger di posizione, recupero pietra, ripristino stato, dialoghi. |
| `godot/systems/dialogue/quest_npc.gd` | Dialogo missione principale senza soluzioni, obiettivo/suggerimento, consegna vaso. |
| `godot/player/controller/player.gd` | Vaso `EMPTY`/`FULL`, `vaso_da_sorgente`, riempimento alla sorgente, evento `fill_vase`, salvataggio stato. |
| `godot/systems/interaction/components/water_source_component.gd` | `is_spring`, gruppo `spring_water`. |
| `godot/systems/interaction/components/flammable_component.gd` | Segnali `ignited`/`estinto`, illuminazione graduale, ripristino stato. |
| `godot/ui/ui.gd` | Tracker missione HUD, suggerimento, barra avanzamento, banner ricompense. |
| `godot/resources/content/playground_acqua.tres` | Testo aggiornato: sorgente/passaggio/ponte dichiarati enigmi narrativi inventati. |
| `godot/tests/test_playground.gd`, `godot/tests/gut/test_systems.gd` | Test aggiornati alla nuova missione, stati, azioni in anticipo, salvataggio. |

## 6. Sistemi riutilizzati (non riscritti)

- `PlayerController`: movimento, camera, input, salto/corsa, trasporto, spinta, torcia (solo estensione stato vaso/sorgente).
- Inventario e `ToolCatalog`: 9 strumenti, icone, equipaggiamento.
- Interazioni: `Interactable`, `ToolComponent`, `InspectableComponent`, `FlammableComponent`, `WaterSourceComponent`, `PropInteractable`.
- Fisica e puzzle: `InteractiveProp`, `ObjectSocket`, `PlankBridgeSlot`, `WeightTrigger`, `PressurePlate`, `PuzzleManager`, `DoorController`.
- Salvataggio: `SaveSystem`, `CheckpointComponent`.
- Missioni e dialoghi: `QuestManager`, `QuestData`, `QuestObjective`, `QuestNPC`.
- Audio: `AudioManager`, `MusicManager`, `AudioBank`, `InteractionAudioComponent`.
- Animali e personaggi: `AnimalActor` (animali realistici riggati), `QuestNPC` con saluto.
- UI: HUD, toast, schede, pausa, inventario, enciclopedia.

## 7. Nuovi asset necessari

- **Nessun asset esterno nuovo** per questa versione: sorgente provvisoria (bacino in pietra, bordo, acqua animata con shader esistente, luce), sentiero naturale e ponte-scorciatoia sono costruiti proceduralmente in `gameplay_playground.gd`.
- **Da valutare in futuro**: modello definitivo della sorgente e della grotta (Blender/Rodin), se si vorrà sostituire l'ambiente provvisorio.

## 8. Test e verifiche

- `check_scripts_compile.gd`: **163 script / 0 rotti**.
- `check_godot_project.py`: **0 errori / 1 warning noto** (uid Gut) su **753 file**.
- Gut: **5 script, 33 test, 566 assert, tutti verdi** (`test_missione_prova_capotribu` e `test_missione_azioni_in_anticipo_e_salvataggio` inclusi).
- `test_playground.tscn`: **`TEST_PLAYGROUND_OK`** (tracker HUD e suggerimento progressivo, grotta nord, cinghiale, sorgente, vaso torrente vs sorgente, enigma, scorciatoia attraversata, consegna al Capotribù, percorsi torrente, caduta/checkpoint, 6 missioni secondarie, inventario, medaglie 6/7, capitolo 1).
- `test_phase1.tscn`: **PASS - 13 gruppi**; smoke `village_demo` exit=0; `SHOT_RESULT: 0 size=(1280, 720)`.
- APK finale: **237,4 MB** -> `Desktop\HistoriaKids-test-20261222-1303.apk`.
- Screenshot: `C:\llm\out\mission_2026\`.

## 9. Criteri di accettazione

- Completamento senza conoscere in anticipo le soluzioni: **sì** (tracker con un obiettivo alla volta, suggerimenti solo dopo attesa, dialogo iniziale senza elenco soluzioni).
- Tre percorsi sul torrente: **sì** (pietre, tronco, tavola; testati).
- Nessun blocco per oggetto perso: **sì** (strumenti in inventario, recupero pietra/reset enigma, vaso riempibile alla sorgente, stato persistente).
- Nessun combattimento obbligatorio: **sì** (cinghiale non bloccante, si può attendere/aggirare/evitare).
- Completamento tramite ritorno al Capotribù: **sì** (colonna luminosa rimossa).
- Durata indicativa 10–15 minuti: **sì** (7 fasi con esplorazione e ritorno tramite scorciatoia).
- Compatibilità futura cooperativa: **sì** (stato serializzabile in `GameState` e segnali; nessun multiplayer implementato).
