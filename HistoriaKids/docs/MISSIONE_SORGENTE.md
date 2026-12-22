# Missione 1 — La prova del Capotribù — Il mistero della sorgente perduta

Revisione 22/12/2026 (seconda). La missione si svolge nel **paesaggio reale del
villaggio e del Monte Pulchiana** (`worlds/village/village_demo.tscn`) e usa
**solo elementi già esistenti nel mondo**:
- la **capanna visitabile** del villaggio come capanna del Capotribù;
- la **seconda domus** sul sentiero del Monte Pulchiana (Tomba delle Fate);
- un **fuoco accanto alla seconda domus** (stesso `FaloNuragico` del villaggio);
- la **grotta** = camera interna visitabile della seconda domus (`DomusInterno`);
- il **Pozzo di Santa Cristina**, spostato in cima al sentiero del monte, con la
  sua vasca d'acqua interna (`pozzo_interno.gd`).

Non esistono più torrente finto, barriere invisibili, grotta a cubi, conca,
cancello, sorgente provvisoria, ponte-scorciatoia o cinghiale inventato.

## 1. Struttura narrativa e di gioco

| Elemento | Realizzazione |
|---|---|
| **Problema** | Il villaggio ha bisogno dell'acqua del Pozzo di Santa Cristina, in cima al Monte Pulchiana. |
| **Motivazione** | Il Capotribù, seduto vicino al fuoco nella sua capanna, incarica Luca o Sofia di prendere torcia e vaso, salire al Pozzo, riempire il vaso e riportarlo al villaggio. |
| **Esplorazione** | Villaggio reale, sentieri verso il Monte Pulchiana, prima e seconda domus, fuoco accanto alla seconda domus, grotta interna, sentiero a tornanti fino alla vetta con il Pozzo di Santa Cristina. |
| **Ostacolo** | La torcia si accende solo al fuoco accanto alla seconda domus; la grotta si visita strisciando dal portello basso; la discesa nel pozzo porta alla camera a tholos con la vasca. |
| **Enigma / scoperta** | Accendere la torcia al fuoco, entrare nella grotta, scendere nel Pozzo e scoprire l'acqua della vasca: +100 XP, scheda `content.acqua_nuragica`, banner ricompensa. |
| **Risultato** | Vaso `EMPTY → FULL` con acqua del Pozzo (`vaso_da_sorgente=true`). |
| **Ricompensa** | Consegna al Capotribù: +500 XP missione, capitolo 1 (+1000 XP), distintivo **Custode della sorgente**, banner ricompensa. |

## 2. Fasi e percorso

1. **Menu**: il pulsante `Missione 1 — La prova del Capotribù — Il mistero della sorgente perduta` chiede **sempre prima** la scelta tra **prima persona** e **terza persona**; solo dopo la scelta avvia la missione. Anche `Continua l'avventura` passa obbligatoriamente dalla scelta vista.
2. **Ricerca della capanna**: tracker `Raggiungi la capanna del Capotribù` (`Progresso: 0/7`), suggerimento a 18 s, aiuto forte a 50 s con indicatore luminoso/etichetta sulla capanna.
3. **Capanna del Capotribù** (capanna visitabile esistente):
   - il Capotribù è **seduto** vicino al fuoco (animazione Blender `seduto`), si alza all'ingresso e spiega la missione;
   - fumo sul tetto (`FumoCapanna`), tavolo con **torcia, vaso, corda, tavola** prendibili con **MANO/E** e animazione della mano;
   - il Capotribù non è più nella piazza e il Fabbro è stato rimosso dalla capanna.
4. **Verso il Monte Pulchiana**: si esce dalla capanna e si segue il sentiero segnalato verso est fino al monte (sentieri e cartello `Monte Pulchiana` già esistenti).
5. **Seconda domus — fuoco**: sulla piazzola della seconda domus c'è un **FaloNuragico sempre acceso** accanto alla facciata. Il giocatore equipaggia la torcia e la accende con il nuovo pulsante touch **AZIONE** (oppure E/MANO sul fuoco o R). Lontano da un fuoco la torcia non si accende.
6. **Seconda domus — grotta**: il portello basso laterale porta al tunnel strisciato e alla camera sepolcrale visitabile già esistente (`domus_interno.gd`); entrare registra `raggiungi_grotta`.
7. **Sentiero fino al Pozzo**: si riprende il sentiero a tornanti fino alla vetta; il **Pozzo di Santa Cristina** è alla fine del sentiero (`(245, 64, 130)`), con spianata in cima, foro nella collisione del terreno per la scala e interno visitabile. Entrare nel recinto/portale registra l'arrivo al Pozzo.
8. **Discesa e scoperta**: si scende la scala di pietra fino alla camera a tholos; avvicinandosi alla vasca scatta la scoperta dell'acqua (musica, +100 XP, scheda enciclopedica, banner). La vasca contiene un `WaterSourceComponent.is_spring=true`.
9. **Riempi il vaso**: equipaggiato il vaso, con **AZIONE** (o R) vicino alla vasca si riempie con l'acqua del Pozzo (`FULL`, `vaso_da_sorgente=true`).
10. **Ritorno e consegna**: si riscende il sentiero fino alla capanna; il Capotribù si alza e mostra **Consegna il vaso**; missione `COMPLETED`, XP, capitolo 1 e distintivo **Custode della sorgente**.

## 3. Macchina a stati

`NOT_STARTED → FIND_HUT → ACCEPTED → EQUIPMENT_READY → RIVER_CROSSED → CAVE_REACHED → BRAZIER_LIT → PUZZLE_SOLVED → SPRING_DISCOVERED → WATER_COLLECTED → RETURNED_TO_CHIEF → COMPLETED`

Gli identificativi interni degli stati e degli eventi sono mantenuti compatibili con il Playground legacy (`gameplay_playground.tscn` resta solo test, non raggiungibile dal menu). I testi visibili di obiettivi e suggerimenti sono quelli della nuova missione sul monte.

Mappatura eventi nella missione:
- `checkpoint playground_sponda_nord`: torcia accesa al fuoco della seconda domus;
- `enter_cave grotta_playground`: ingresso nella grotta interna della seconda domus;
- `light braciere_grotta`: arrivo al Pozzo di Santa Cristina;
- `solve_puzzle playground_pressione`: discesa nella camera della vasca;
- `discover sorgente`: avvicinamento alla vasca;
- `fill_vase sorgente`: riempimento del vaso alla vasca;
- `deliver`: consegna al Capotribù.

## 4. Interfaccia

- **Tracker HUD**: nome missione, un solo obiettivo corrente, barra e `Progresso: X/7`, suggerimento facoltativo progressivo (18 s / 42 s; 18 s / 50 s per `FIND_HUT`).
- **Pulsanti touch** (dall'alto verso il basso): **AZIONE** (torcia / usa strumento, sostituisce F e R su touch), **MANO** (prendi/interagisci con animazione), **PARLA**, **SALTA**, joystick semitrasparente.
- **Tastiera**: F/R torcia e strumento, E interagisci, I inventario; il nuovo pulsante AZIONE accoda `usa_strumento()` (per la torcia equivale a F).
- Popup dialogo 820x560, banner ricompense 4,5 s, indicatore luminoso sulla capanna dopo 50 s.

## 5. File modificati / aggiunti

| File | Modifica |
|---|---|
| `godot/worlds/village/missione_1_village.gd` | Riscritto: solo elementi esistenti (seconda domus, FaloNuragico + punto accensione, DomusInterno, Pozzo in vetta), indicatore capanna. |
| `godot/worlds/village/monte_visitabile.gd` | Pozzo in vetta: spianata a 64 m, foro nella mesh/collisione del terreno per la scala, solaio di collisione attorno al foro, ometto spostato, esclusione vegetazione/rocce attorno al pozzo. |
| `godot/worlds/village/village_demo.gd` | Pozzo spostato dal villaggio alla vetta del monte; rimosso il foro nel prato del villaggio; nuovo ordine di costruzione; dialoghi del Capotribù aggiornati; spawn Missione 1 semplificato. |
| `godot/worlds/village/pozzo_interno.gd` | `WaterSourceComponent` sulla vasca (`is_spring=true`) e metodo `nella_camera_vasca()`. |
| `godot/systems/interaction/components/torch_ignition_component.gd` | Nuovo componente `fonti_fuoco` per accendere la torcia al fuoco. |
| `godot/systems/interaction/components/water_source_component.gd` | Forma di collisione predefinita se assente. |
| `godot/player/controller/player.gd` | Torcia accendibile solo vicino a un fuoco (`fonti_fuoco`); pulsante AZIONE via `Ui.consume_action()`; testi HUD aggiornati. |
| `godot/ui/ui.gd` | Pulsante touch `AZIONE` sopra `MANO`; coda azione `consume_action()`. |
| `godot/ui/main_menu.gd` | Scelta vista obbligatoria prima di iniziare, continuare o avviare la Missione 1; vista scelta riapplicata dopo il caricamento. |
| `godot/systems/quests/quest_manager.gd` | Obiettivi, suggerimenti e messaggi della nuova missione; stessa macchina a stati compatibile col legacy. |
| `godot/resources/quests/prova_capotribu.tres` | Descrizioni obiettivi aggiornate. |
| `godot/tests/test_missione_villaggio.gd` | Test end-to-end aggiornato: nessuna geometria inventata, fuoco/domus/grotta/Pozzo, torcia solo al fuoco, AZIONE, vasca, consegna. |
| `godot/tests/gut/test_controls.gd`, `test_systems.gd` | Test vista obbligatoria, pulsante AZIONE, testo obiettivo aggiornato. |

## 6. Sistemi riutilizzati

PlayerController, inventario e ToolCatalog, `Interactable`, `ToolComponent`, `InspectableComponent`, `WaterSourceComponent`, `TorchIgnitionComponent`, `FaloNuragico`, `DomusInterno`, `PozzoInterno`, `QuestManager`, `QuestNPC`, `SaveSystem`, `AudioManager`, HUD/toast/pausa/inventario/enciclopedia, capanna visitabile e paesaggio del villaggio/Monte Pulchiana.

## 7. Nuovi asset esterni
- **Nessuno**: riuso del GLB `PozzoSantaCristina_v01.glb`, di `DomusDelleFate.glb`, del `FaloNuragico` procedurale e dell'icona `mano.png` già presente.

## 8. Test
- `test_missione_villaggio.tscn`: verifica assenza geometrie inventate, elementi esistenti (seconda domus, fuoco, grotta, Pozzo in vetta), tracker/capanna/dialogo, oggetti con MANO, torcia spenta lontano dal fuoco, accensione al fuoco con AZIONE, ingresso grotta, arrivo al Pozzo, discesa e scoperta, vaso FULL alla vasca, consegna e `COMPLETED`.
- GUT: test vista obbligatoria, pulsante AZIONE sopra MANO, oggetti, stato e salvataggi.
- `test_phase1.tscn` e `test_playground.tscn` legacy mantenuti compatibili.

## 9. Criteri di accettazione
- Nessuna grotta o fiume inventati: **sì** (rimossi).
- Grotta nella montagna vicino alla seconda domus: **sì** (`DomusInterno` esistente).
- Fuoco accanto alla domus stile fuochi esistenti, dove accendere la torcia: **sì** (`FaloNuragico` + `TorchIgnitionComponent`).
- Pozzo di Santa Cristina alla fine del sentiero del monte: **sì** (vetta, `245, 64, 130`).
- Scelta prima/terza persona obbligatoria prima di giocare: **sì**.
- Pulsante azione sopra MANO: **sì**.
- Stato serializzabile, nessun combattimento/multiplayer/RPG: **sì**.
