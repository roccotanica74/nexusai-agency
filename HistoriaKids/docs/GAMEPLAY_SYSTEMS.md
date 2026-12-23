# GAMEPLAY_SYSTEMS — Sistemica del prototipo

Stato al 21/12/2026: **Fase 2 (movimento) e Fase 3 (interazione/fisica) del
primo milestone implementate e testate**; Fasi 4-8 parziali o pianificate.
Ogni voce indica chiaramente cosa è operativo e cosa è solo predisposto.

## 1. Movimento e azione — OPERATIVO

File: `player/controller/player.gd`, `core/input/input_actions.gd`.

- Camminata 3.6 m/s, corsa 6.5 m/s, salto 5.2 con coyote time 0.12 s e buffer
  0.14 s, gravità 16.
- Superamento di piccoli ostacoli fino a 0.32 m (gradino del Playground 0.28 m,
  bordo del tronco-ponte 0.21 m).
- Rampa percorribile (19.4°) fino a piattaforma a +1.2 m.
- Accovacciamento con capsula 0.96 m e blocco del rialzamento sotto soffitto.
- Camera con collisioni `CameraPivot/SpringArm3D/Camera3D`: il giocatore sceglie
  **terza persona** (default) o **prima persona** dal menu iniziale (pannello
  "Come vuoi esplorare?"), dalle impostazioni o dalla pausa; la scelta è salvata
  in `GameState.settings["camera_mode"]` (`"third"`/`"first"`). Rotazione mouse
  e touch; in prima persona il modello è nascosto, la camera va all'altezza
  occhi (1,52 m) e la torcia segue lo sguardo. Gli interni Domus possono forzare
  temporaneamente la prima persona e al ritorno ripristinano la vista scelta.
  Crawling preservato.
- Controlli touch su telefono in **orizzontale** (`window/handheld/orientation=4`
  sensor landscape, `stretch/mode="canvas_items"`, `aspect="expand"`): joystick
  virtuale semitrasparente in basso a sinistra (`ui/joystick_virtuale.gd`, base
  fissa + pomello, deadzone 0.14, multi-touch) al posto del vecchio D-pad, più
  pulsanti semitrasparenti SALTA e PARLA in basso a destra. Il joystick è figlio
  dell'HUD e sparisce con i pannelli/menu.
- Checkpoint e recupero caduta senza penalità.

**Non ancora**: arrampicata completa (`ClimbableComponent` pronto ma non
collegato), animazioni dedicate carry/push/pull/crouch (si riusano
idle/walk/run/jump/pickup del GLB).

## 2. Interazione universale — OPERATIVO

Componenti in `systems/interaction/`:

| Componente | Stato | Funzione |
|---|---|---|
| `InteractiveObjectData` | operativo | Risorsa con proprietà dichiarative (id, nome, materiale, peso, flag) |
| `InteractiveProp` | operativo | RigidBody3D generico che crea i componenti in base ai flag |
| `PropInteractable` | operativo | Area di interazione figlia, prompt contestuale |
| `CarryableComponent` | operativo | Trasporto entro `max_weight` |
| `PushableComponent` | operativo | Spinta (velocità lungo asse giocatore→oggetto) |
| `PullableComponent` | operativo | Trascinamento in allontanamento |
| `FloatingComponent` | operativo | Galleggiamento con molla smorzata |
| `FlammableComponent` | operativo | Braciere: luce, particelle, accensione con torcia |
| `ToolComponent` | operativo | Raccolta strumento e invio a GameState/player |
| `InspectableComponent` | operativo | Scheda informativa, sblocco contenuto, XP scoperta |
| `ClimbableComponent` | predisposto | Dati superficie arrampicabile, non collegato |
| `Collectible` (Fase 1) | operativo | Reperti collezionabili con scheda |

Esempio concreto — **Tronco** (`resources/props/tronco.tres`):
`material_type="legno"`, `weight=14`, `carryable=false`, `pushable=true`,
`pullable=true`, `floating=true`, `flammable=true`. Comportamento derivato
dai flag, senza script dedicato.

**Pietra** (`resources/props/pietra.tres`): `weight=8`, `carryable=true`.
Serve per la piastra a pressione (`required_weight=7`): qualunque corpo fisico
di peso sufficiente funziona, quindi anche il tronco è una soluzione valida in
linea di principio.

## 3. Strumenti e inventario — OPERATIVO (Fase 4 avanzata)

- **9 strumenti con modelli GLB PBR e icone UI 512×512**: Torcia, Corda,
  Martello, Ascia, Vaso, Cesta, Tavola, Arco, Sacca.
- **Inventario visuale** (`Ui._panel_inventory`): griglia 3×3, icone, nome,
  descrizione, stato; si apre con `I`/`Tab`, pulsante HUD **STRUMENTI** o menu
  pausa; congela il player e mostra solo gli strumenti posseduti.
- **Equipaggiamento**: clic su uno strumento posseduto → modello tenuto in mano
  dal personaggio (`Visual/StrumentoEquipaggiato`), hint HUD aggiornato.
- **Uso contestuale (`R`) per tutti i 9 strumenti**:
  - **Torcia**: luce calda 2.8, raggio 9.5, fiamma; accende bracieri
    (`F` accende/spegne, `R` fa lo stesso).
  - **Vaso**: riempimento presso `WaterSourceComponent` (torrente) e
    spegnimento di un `FlammableComponent` acceso (acqua che spegne il fuoco).
  - **Corda**: portata di presa/spinta/trascinamento estesa da 3.2 a 5.2 m.
  - **Arco**: raycast frontale fino a 18 m; colpisce `TargetComponent`
    (bersaglio), 100 XP al primo centro e progresso missione arciere.
  - **Martello**: ripara `RepairableComponent` (staccionata rotta: 3 colpi,
    +100 XP, notifica `repair`).
  - **Ascia**: raccoglie `legna` dal `ResourceNodeComponent` del ceppo (3 usi).
  - **Cesta**: raccoglie `grano` dal covone (2 usi).
  - **Tavola**: posa un ponte calpestabile sul torrente presso
    `PlankBridgeSlot` (terzo percorso alternativo, +100 XP).
  - **Sacca**: apre/chiude il pannello inventario.
- Nel Playground il **banco degli strumenti** vicino allo spawn espone tutti gli
  strumenti raccoglibili; quando si raccoglie uno strumento `ToolComponent`
  aggiunge a `GameState.unlocked_tools`, lo equipaggia e notifica `Quests`.

## 4. Enigmi ambientali — OPERATIVO (primo puzzle)

Componenti: `WeightTrigger`, `PressurePlate`, `DoorController`, `PuzzleManager`,
`ObjectSocket`.

- Playground: **Pressione** (piastra 1.6×1.6, soglia 7) → `PuzzleManager
  playground_pressione` (+200 XP) → **Cancello** che scorre lateralmente nel
  muro; reset e rivalutazione funzionanti; stato in `GameState`.
- La scoperta della sorgente assegna +100 XP (`playground.sorgente`) una sola
  volta; il completamento della missione avviene solo consegnando il vaso pieno
  al Capotribù.
- **ObjectSocket** `PonteTronco`: quando il centro del tronco entra nel volume
  dell'alloggiamento, il tronco viene agganciato e diventa ponte statico
  calpestabile.
- **Scorciatoia** `Scorciatoia` a (8, -1): ponte di legno creato all'inizio ma
  chiuso (collision_layer 0); dopo la soluzione dell'enigma diventa visibile e
  calpestabile per tornare al villaggio senza ripetere gli ostacoli.
- **Recupero pietra**: se la pietra cade nel torrente o fuori dall'area prima
  dell'enigma, torna a `STONE_START` e l'enigma viene resettato.
- Feedback: piastra che si abbassa e diventa verde, cancello animato, luce
  graduale del braciere, particelle, toast e banner ricompensa.
- **Non ancora**: `TargetTrigger`, `SequenceTrigger`, `MovableObstacle`
  generici, sincronizzazione multiplayer, salvataggio dello stato degli oggetti
  non-enigma (posizione tronco ecc.).

## 5. Playground — layout e soluzioni

Scena: `worlds/nuragic_age/gameplay_playground.tscn` / `.gd`.
Coordinate: terreno x∈[-12,12], z∈[-16,16], quota 0; torrente scavato tra
z=+0.2 e z=-2.2 (acqua a y=-0.42); muri perimetrali di roccia.

Percorso:
1. **Spawn** (0, 12) con Luca/Sofia; gradino basso (3.6, 10.8) di 0.28 m;
   rampa + piattaforma a est (x=5.8, quota 1.2); torcia sul sostegno (1.8, 10.2).
   Landmark lontano: `Nuraghe_v01.glb` a nord oltre il muro.
2. **Grotta** sulla sponda nord (x∈[-10.2,-6.2], z∈[-8.2,-4.2]) raggiunta da
   un sentiero naturale dal checkpoint: porta a est, braciere infiammabile con
   luce graduale e stele osservabile (scheda + `content.acqua_nuragica` + 50 XP).
3. **Torrente** (z -2.2..0.2):
   - **percorso A** — tre pietre di passaggio a x=-4.5;
   - **percorso B** — tronco a (0, 2.6) da spingere/trascinare fino allo
     `PonteTronco` (0, -1.0), che lo blocca come ponte;
   - **percorso C** — tavola sullo `SlotTavola` a (4.8, -1.0).
   Chi cade in acqua torna al checkpoint (sponda sud all'inizio, sponda nord
   attivata attraversando).
4. **Enigma** — pietra a (2.4, -4.6) da trasportare sulla piastra (2.2, -6.8);
   il cancello a z=-9 si apre; dopo l'enigma si apre la scorciatoia a (8, -1).
5. **Sorgente** provvisoria a (0, -13.5) con bacino in pietra, acqua animata,
   luce e `WaterSourceComponent` `is_spring=true`: avvicinandosi si scopre
   (musica, +100 XP, scheda enciclopedica), il vaso si riempie solo qui.
6. **Checkpoint** `CheckpointSpondaNord` a z=-3.2.
7. **Villaggio del Playground**: banco strumenti a (-2.9, 10.3), Capotribù a
   (-2.4, 8.4), Pastore, Contadino, Artigiana, Pellegrino, Arciere, Tessitrice e
   altri abitanti lungo il lato sud; bersaglio arco a (4.5, 14.6); oggetti
   osservabili ciotola, fascio di grano, fuso e bronzetto (nella grotta nord);
   animali: pecora e muflone a est, cervo sulla sponda nord-est, cinghiale lungo
   il sentiero verso la grotta.

Regole di design: il giocatore può scegliere liberamente il percorso e
l'ordine; non ci sono frecce o dialoghi obbligatori.

## 6. Missioni, dialoghi, NPC, animali, enciclopedia — stato

- **Quest Manager (`Quests`)**: missioni data-driven in `resources/quests/*.tres`
  (`QuestData` + `QuestObjective`), prerequisiti, obiettivi opzionali, eventi
  (`checkpoint`, `enter_cave`, `light`, `solve_puzzle`, `discover`, `fill_vase`,
  `deliver`, `inspect`, `collect_tool`, `talk`, `target`), ricompense una sola
  volta, stato persistente in `GameState` v5, reset. Per la missione principale
  usa una macchina a stati ordinata (`NOT_STARTED` → ... → `COMPLETED`),
  suggerimenti progressivi, azioni in anticipo e consegna al Capotribù; dettagli
  in `MISSIONE_SORGENTE.md`.
- **Missione principale nel Playground — “La prova del capotribù – Il mistero
  della sorgente perduta”** (500 XP + capitolo 1 da 1000 XP + 100 XP scoperta):
  recupera torcia e vaso, attraversa il torrente, segui il sentiero fino alla
  grotta, accendi il braciere, risolvi l'enigma, scopri la sorgente, riempi il
  vaso e riportalo al Capotribù tramite la scorciatoia; facoltativi: osserva la
  stele e incontra il cinghiale.
- **6 missioni secondarie (250 XP ciascuna)**:
  - Pastore — *Il recinto degli animali*: ripara la staccionata con il Martello
    e avvicinati alla pecora (muflone facoltativo);
  - Contadino — *Il raccolto*: 2 grano dal covone con la Cesta;
  - Artigiana — *Legna per il forno*: 3 legna dal ceppo con l'Ascia;
  - Arciere — *L'occhio dell'arciere*: 2 colpi al bersaglio con l'Arco;
  - Tessitrice — *Lana e fuso*: osserva il fuso;
  - Sacerdotessa — *L'offerta al santuario*: osserva la ciotola (bronzetto
    nella grotta facoltativo).
- **QuestNPC**: dialoghi brevi, scheda con obiettivi e pulsante “Accetta la
  missione”, marcatore `!`/`?`, rotazione verso il giocatore, collisione solida,
  supporto modelli riggati con animazioni (`idle`, `talk`, `saluta`) o statici.
  Quando il giocatore si avvicina (raggio 4,2 m) il personaggio sorride e fa un
  saluto: i riggati riproducono l'animazione `saluta` (braccio alzato, inchino,
  oscillazione), gli statici un saluto procedurale di tutto il corpo (piccoli
  rimbalzi, inchino e oscillazione); il saluto si ripete dopo un cooldown di
  5 s se il giocatore resta vicino e si interrompe quando inizia il dialogo.
- **Personaggi nel Playground**: Capotribù nuragico, Pastore antico, Contadino
  nuragico, Artigiana della ceramica, Pellegrino nuragico (riggati/animati),
  Arciere mediterraneo, Tessitrice sarda, Sacerdotessa nuragica, Suonatore
  sardo, Donna offerente (statici); Sacerdote e Fabbro restano nel villaggio.
- **Animali**: pecora, muflone, cinghiale, cervo realistici riggati (18 ossa,
  animazioni `idle`/`graze`/`walk`/`trot`/`run`) gestiti da `AnimalActor`:
  locomozione cinematica con accelerazione, virata progressiva, soste e
  brucaggio, separazione tra animali, atteggiamento vigile quando il giocatore
  si avvicina e fuga (specie piu' diffidenti: cervo e muflone; il cinghiale
  resta vigile piu' a lungo) con animazione `run`; notifica `meet_animal` quando
  il giocatore si avvicina (usata dalla missione del pastore).
  Salvataggio/segui **[PIANIFICATO]**.
- **Progressione locale**: XP, punteggio, livello (1 livello ogni 500 XP),
  premi unici, **7 medaglie** (`MedalCatalog`: Primo enigma, Occhio
  dell'arciere, Esploratore, Collezionista, Aiutante del villaggio, Capitolo 1,
  **Custode della sorgente**) e **capitolo 1** sbloccato dalla missione
  principale (+1000 XP).
- **Enciclopedia progressiva**: 4 contenuti; i primi 3 sono di base, le nuove
  schede (es. `content.acqua_nuragica`) restano bloccate “??? (da scoprire)” e
  si sbloccano con scoperte/missioni; le schede con foto/modello 3D ruotabile
  restano da completare.
- **Pannello pausa**: riepilogo livello/XP, medaglie, capitoli, risorse
  (`legna`, `grano`) e missioni attive con obiettivi.
- **Salvataggio**: `GameState` v4 persiste reperti, contenuti, XP, punteggio,
  puzzle, strumenti, scoperte, premi, missioni, progresso obiettivi, risorse,
  medaglie e capitoli.
- **NavigationAgent3D / routine NPC / dialoghi a scelte multiple**: non ancora
  implementati.

## 7. Criteri del primo milestone — verifica

| Criterio | Esito |
|---|---|
| Avvio senza errori bloccanti | Sì (checker, test, smoke, APK) |
| Luca e Sofia utilizzabili | Sì (test cambio modello/animazioni) |
| Movimento fluido | Sì (test camminata/corsa/salto/rampa/gradino) |
| Telecamera corretta | Sì (SpringArm/Camera3D + rotazione) |
| Correre e saltare | Sì (velocità 3.6→6.5; salto max ~0.89 m) |
| Interagire con oggetti fisici | Sì (pietra, tronco, torcia, braciere, stele) |
| Raccogliere e trasportare | Sì (pietra: raccolta, trasporto, rilascio) |
| Superare un ostacolo in modi diversi | Sì (torrente: pietre o tronco-ponte) |
| Entrare in un ambiente interno | Sì (grotta attraversabile + interni Domus/Pozzo esistenti) |
| Completare un semplice enigma | Sì (piastra→cancello→obiettivo, con reset) |
| Testato concretamente | Sì (test_playground + test_phase1 + Gut 13/13 + smoke + screenshot) |
| Documentato ed estensibile | Sì (11 documenti + sistemi modulari) |

## 8. Estensioni successive al primo milestone — già operative

- **Inventario e strumenti** (Fase 4): 9 modelli/icone, pannello, equipaggiamento,
  uso di Torcia/Vaso/Corda/Arco.
- **Fauna e personaggi** (Fasi 4/6): 4 animali ambientali, 10 personaggi
  disponibili come NPC (5 riggati/animati + 5 statici), dialoghi e missione
  principale del Playground.
- **Oggetti di scena/missione** (Fase 4): bersaglio, ciotola offerta, fascio di
  grano, fuso con lana, bronzetto stilizzato, con schede e XP di scoperta.

## Aggiornamento 22/12/2026 - Missione 1 nel villaggio reale

- La Missione 1 non usa piu' la scatola del Playground: dal menu il pulsante
  "Missione 1 - La prova del Capotribu - Il mistero della sorgente perduta"
  avvia `village_demo` con `GameState.missione_1_attiva = true`.
- Capanna del Capotribu = capanna visitabile esistente vicino a Santu Antine:
  Fabbro rimosso, Capotribu seduto vicino al fuoco (animazione `seduto`), si
  alza e spiega la missione quando il giocatore entra, fumo visibile dal tetto
  (`FumoCapanna`), tavolo con torcia/vaso/corda/tavola prendibili.
- Inizio: obiettivo `FIND_HUT` "Raggiungi la capanna del Capotribu",
  suggerimento dopo 18 s e aiuto forte dopo 50 s (testo + colonna/etichetta
  luminosa `IndicatoreCapanna`). Il giocatore parte nel villaggio vicino alla piazza.
- Pulsante MANO sopra PARLA/SALTA nei controlli touch, icona mano, overlay
  animato `ManoPrendeFx` e animazione pickup del personaggio.
- Percorso nel paesaggio (`worlds/village/missione_1_village.gd`): torrente a
  ovest della capanna (x~-55) con 3 passaggi fisici (pietre z=42, tronco z=54,
  tavola z=60) e barriere layer 2; sentiero con cinghiale; grotta ovest
  (-72,50) con braciere/stele; conca rocciosa con piastra (-64,58.5), pietra
  (-60.5,57) e cancello (-68,66); sorgente provvisoria (-68,75); scorciatoia
  sul torrente a z=48 aperta dopo l'enigma.
- HUD: `FIND_HUT -> ACCEPTED -> ... -> COMPLETED`, tracker con un solo
  obiettivo, popup dialogo ampliato a 820x560.
- Test dedicato `tests/test_missione_villaggio.tscn` (vedi `MISSIONE_SORGENTE.md`).
  La scena `gameplay_playground.tscn` resta solo come test legacy e non e' piu'
  raggiungibile dal menu.

## Aggiornamento 22/12/2026 - Missione 1 con elementi esistenti: seconda domus, fuoco, grotta e Pozzo Santa Cristina

- **Rimossi torrente, barriere, grotta a cubi, conca, cancello, sorgente provvisoria, scorciatoia e cinghiale inventati** da `missione_1_village.gd`.
- **Percorso**: capanna del Capotribu -> sentiero del Monte Pulchiana -> **seconda domus** (Tomba delle Fate) -> **fuoco accanto alla domus** (`FaloNuragico` sempre acceso + `TorchIgnitionComponent` per accendere la torcia) -> **grotta** = interno visitabile esistente della seconda domus (`DomusInterno`) -> sentiero a tornanti fino in vetta -> **Pozzo di Santa Cristina** (`245, 64, 130`) con interno e vasca (`WaterSourceComponent.is_spring=true`) -> ritorno e consegna.
- **Pozzo in vetta**: spianata a 64 m, foro nella mesh/collisione del terreno del monte per la scala, solaio di collisione attorno al foro, ometto spostato, esclusione di rocce/vegetazione attorno al pozzo; rimosso il foro dal prato del villaggio.
- **Torcia**: si accende solo vicino a un fuoco (gruppo `fonti_fuoco`, es. fuoco della domus); nuovo pulsante touch **AZIONE** sopra **MANO** per torcia/strumento (al posto di F/R su touch).
- **Menu**: scelta obbligatoria **prima/terza persona** prima di `Inizia l'avventura`, `Continua l'avventura` e `Missione 1`; la vista scelta viene riapplicata anche dopo il caricamento del salvataggio.
- **Testi**: obiettivi, suggerimenti, dialoghi del Capotribu e risorse missione aggiornati; macchina a stati ed eventi restano compatibili col Playground legacy.

### Aggiornamento 22/12/2026 (terza revisione) - Fuochi, vaso in camera, bastone, animali, ponte rotto, sguardo del Capotribu

- **Fuoco Pozzo**: `FuocoPozzoSantaCristina` sempre acceso vicino all'ingresso del Pozzo (con punto accensione torcia).
- **Fuoco seconda domus**: spento di giorno, acceso di notte tramite `CicloGiornoNotte.e_notte()`; corretto `FaloNuragico.accendi(false)` che al primo frame non spegneva la fiamma.
- **Vaso**: rimosso dalla capanna del Capotribu; ora `VasoCameraSecondaDomus` e' in un angolo della camera interna della seconda domus (`DomusInterno`). Stato `CAVE_REACHED` = prendi il vaso; `BRAZIER_LIT` = raggiungi il Pozzo.
- **Bastone**: nuovo strumento (10 totali) con icona `OBJ011_bastone.png` e modello `OBJ011_bastone.tscn`, raccoglibile vicino alla prima domus; aggiunto anche al Playground legacy per compatibilita' test.
- **Animali montagna**: 5 cinghiali, 2 mufloni e 2 cervi (`AnimalActor` indipendenti) lungo il sentiero del Monte Pulchiana.
- **Ponte antico**: `PonteLegno1` (sentiero est) consumato e rotto al centro (assi mancanti/storte, muschio, corrimano spezzati, varco senza collisione); `SlotTavolaPonte` (`PlankBridgeSlot`) richiede la Tavola equipaggiata e `R/AZIONE` per creare la passerella.
- **Capotribu**: `explain_radius` 4,9 m, si alza all'ingresso; rotazione dello sguardo corretta in coordinate locali (capanna ruotata 135 gradi) cosi' guarda davvero il giocatore.
- **Test**: `test_missione_villaggio` esteso con tutti i nuovi controlli; GUT aggiornato (10 strumenti).

### Aggiornamento 22/12/2026 (quarta revisione) - Animali sul sentiero, sistema fuochi e asset da oggetti2

- **Animali montagna**: `AnimalActor` supporta `stay_on_path`/`terrain_node`/`path_points`: i 9 animali del monte restano sul sentiero e ai bordi, seguono la quota del terreno, fuggono brevemente lungo il sentiero e poi guardano il giocatore.
- **Fuochi**: ogni `FaloNuragico` aggiunge automaticamente `AccensioneTorcia` (torcia accendibile da tutti i fuochi, fucina della capanna inclusa). `CicloGiornoNotte` aggiorna tutti i nodi in gruppo `fuochi`: `sempre_acceso` resta acceso, gli altri seguono giorno/notte. 13 fuochi su 6 zone (2+ per zona), 4 sempre accesi (~31%): villaggio centro, area remota, spiaggia, Pozzo.
- **Capotribu**: posizione seduta davanti alla porta, panca dietro, lontano dal forno: gambe e piedi visibili; si alza e guarda il giocatore.
- **Asset oggetti2**: corda, tavola, torcia, vaso e ponte generati con Rodin Gen-2, puliti in Blender (`tools/prep_oggetti2.py`), GLB + `.blend` salvati; ponte antico usato nel mondo al posto delle assi centrali procedurali.

### Quinta revisione (22/12/2026) - Ponte antico senza rampe, caduta in acqua e Capotribu in piedi

- Ponte antico: solo modello 3D in due tronconi, nessuna rampa; piano a 0.66 m raggiungibile solo con salto; varco centrale 5.6 m; tavola 6.2 m; caduta in acqua con ritorno a 10 s di cammino dal ponte (36 m sul sentiero). Capotribu in piedi davanti al fuoco, si gira, si muove e parla all'ingresso del giocatore.

### Sesta revisione (22/12/2026) - Casa del pastore, domus buie, ponte fedele, camminata e mano realistica

- Casa del pastore 3D dopo la prima domus con 5 pecore che pascolano attorno e si allontanano/guardano all'avvicinarsi del giocatore.
- Camere interne delle domus buie senza luci fisse: serve la torcia accesa per vedere (luce ambiente ridotta al 4,5% dentro le domus).
- Ponte antico con proporzioni e materiali originali (niente stiramenti), fiume ristretto localmente, salto per salire, varco 5,6 m, tavola 6,2 m, caduta in acqua con ritorno a ~10 s dal ponte.
- Camminata 3,0 m/s base, 4,3 m/s dopo 4 s di avanti, camera con leggero su/giu'; mano 3D realistica (bracciale in pelle e pelliccia) che tiene l'oggetto e si muove col passo.

### Settima revisione (22/12/2026) - Casa del pastore vivibile, Pozzo notte, fuochi torri, Mappa, Energia, caricamento

- Interno visitabile della casa del pastore con focolare, pilastro dipinto, panche, mensole e ingresso/uscita dalla porta; fumo dal tetto; madre con bambino che entra in casa vicino al fuoco all'avvicinarsi del giocatore; contadino che zappa, entra/esce di casa e dice "Chi è?" avvicinandosi.
- Pozzo di Santa Cristina: di notte camera buia (serve la torcia) e luna piena visibile dall'oculo; fuochi notturni in cima alle torri (piccoli sui monotorre, medio su Santu Antine, grande su Losa); Santu Antine e Losa +30%%.
- HUD: barra Energia con calo/recupero, avviso al 30%% e musica drammatica; pulsante MAPPA con mappa del territorio e obiettivi lampeggianti; STRUMENTI piu' grande; versione e FPS sotto il joystick; barra di caricamento all'avvio del gioco.


---

### Nona revisione (23/12/2026) - Nuraghe monotorre visitabile, scala e terrazza; ritocchi Missione 1

- **Nuraghe monotorre** (`Nuraghe` nel villaggio): interno visitabile dalla porta sul fronte; collisione ad anello con varco, interno a tholos con lastre in pietra, portale con architrave, finestrino, due nicchie con panca; scala in pietra di 25 gradini (senza corridoi) con feritoia-panorama e luce dall'alto; terrazza sommitale lastricata con parapetto a conci, merli, portale della scala e panorama del mondo di gioco. Discesa dalla terrazza al pianerottolo e uscita dalla porta. Di giorno luci da finestrino/porta/scala, di notte buio con luna dal finestrino (serve la torcia).
- **Energia**: camminata -15% ogni 5 s, corsa massima -25% ogni 5 s; da fermo +5% ogni 10 s; avviso e musica drammatica al 30%.
- **Inventario**: selezionando uno strumento nella schermata Strumenti e inventario la schermata si chiude da sola.
- **Casa del pastore**: rimosso il piano di terra zappata; contadino con zappa animato piu' ampiamente; pecore costrette al cortile pianeggiante attorno alla casa.


---

### Decima revisione (23/12/2026) - Interni visitabili per tutti i nuraghi

- **Nuraghe 2 e Nuraghe 12**: stesso interno visitabile del nuraghe monotorre (camera a tholos con lastre, portale, finestrino, nicchie con panche, scala in pietra di 25 gradini, terrazza sommitale con parapetto, merli, portale e panorama del mondo, luci giorno/notte). Terrazza adattata per dimensioni e posizione alla sommità di ciascuna torre; collisione esterna ad anello con varco porta.
- **Nuraghe Santu Antine**: 4 camere visitabili (moduli camera a tholos con scala) collegate da 3 corridoi in pietra (grandi conci arrotondati, volta a ogiva a corbelle, pavimento in terra battuta, portali in pietra alle estremita'). Percorso: ingresso dalla porta -> Camera 1 -> Corridoio 1 -> Camera 2 -> scala -> Corridoio 2 -> Camera 3 (primo piano) -> scala -> Corridoio 3 -> Camera 4 (secondo piano) -> scala -> terrazza sommitale grande con parapetto merlato, portale e panorama. Transizioni bidirezionali; collisioni dedicate per camere, corridoi e terrazza; luci giorno/notte (di notte buio, serve la torcia).
- **Nuraghe Losa**: 2 camere visitabili con scala interna -> terrazza sommitale grande esterna con panorama; collisione esterna ad anello sul profilo della facciata con vestibolo d'ingresso; luci giorno/notte.
- **Modelli**: riuso di `NuragheInterno_v01.glb` e `NuragheTerrazza_v01.glb`; nuovi `NuragheCorridoio_v01.glb` e `NuragheTerrazzaGrande_v01.glb`; terrazze posizionate sopra le sommita' originali (nessun taglio dei modelli esterni per i complessi e per i monotorre 2/12).


---

### Undicesima revisione (23/12/2026) - Ingresso Santu Antine, salto doppio, contadino, oggetti casa, fumo capanna, spirali/ocra

- **Salto doppio** (`player.gd`): un tocco del salto = salto normale; due tocchi entro `DOUBLE_TAP_WINDOW = 0.32 s` = salto di altezza doppia (velocita' calcolata per apice doppio `JUMP_FORCE^2 / GRAVITY`), si azzera atterrando; vale anche per il pulsante touch (`Ui.consume_jump()`).
- **Ingresso Santu Antine e Losa**: varco della collisione, trigger e normale esterna sulla porta vera del modello (`porta_model`, Santu Antine `(-10.5, 6.97)` sul bastione sinistro verso la capanna del Capotribu; Losa `(0.0, 12.62)`). Lo scalino resta; si entra camminando o saltando.
- **Nuovo contadino con zappa**: `ContadinoZappatore.glb` fuori dalla casa del pastore, corpo e zappa separati con animazione procedurale (colpo di zappa, busto, passo); il vecchio contadino e' l'NPC "Aiuto contadino" in piazza a (9, 0, 9) con `AiutoContadino.glb`.
- **Casa del pastore**: 6 oggetti 3D nuovi al posto dei vecchi oggetti bianchi/procedurali: focolare nuragico, baule in legno e bronzo, vaso grande, vaso decorato, macina in granito, telaio in legno.
- **Capanna del Capotribu**: niente colonna/luce gialla sul tetto (solo etichetta con il nome); fumo del tetto denso e visibile da lontano.
- **Santu Antine prima camera**: pietre rosso ocra e 6 spirali neolitiche bianche (2 grandi, 4 piccole).


---

### Dodicesima revisione (23/12/2026) - Movimenti riggati, tessitrice, cibo/giaciglio, cortile Santu Antine, trasparenza, erba secca

- **Contadino**: `ContadinoZappatore.glb` riggato (19 ossa) con `idle`/`walk`/`talk`/`zappa`; cammina con accelerazione, frenata e virata fluide e animazione sincronizzata alla velocita'; di notte rientra e resta dentro casa davanti al fuoco; se il giocatore entra si gira verso di lui (animazione `talk`/`idle`). Di giorno routine zappa/entra/esce invariata; fuori si gira e dice "Chi e'?" avvicinandosi.
- **Tessitrice sarda**: riggata (`Tessitrice_sarda_rig.glb`) e posta in casa davanti al telaio, animazione `tessere` in loop.
- **Madre con bambino**: dentro casa animata (`idle`/`walk`/`talk`); se entra il giocatore si muove verso di lui, si gira e parla, poi torna vicino al fuoco.
- **Cibo e tavoli**: `TavoloNuragico` con Banchetto/Pagnotta/Borraccia e `TavolinoRustico` con Formaggio; ogni cibo e' un `ToolComponent` raccoglibile con MANO e compare in Strumenti e inventario (ToolCatalog a 14 voci; i cibi non hanno uso contestuale, servono per dopo).
- **Giaciglio**: `GiaciglioInteragibile` (classe `Giaciglio`) in fondo alla sala tra le panche; di notte "Dormi sul giaciglio" porta al mattino (`imposta_tempo(15)`) e recupera l'energia; di giorno avvisa che non si ha sonno.
- **Pecore di notte**: le 5 pecore del cortile della casa del pastore sono nascoste di notte e visibili di giorno.
- **Santu Antine**: piano terra camera1 con scala al primo piano e due porte dei corridoi (`PortaCorridoio1/2`) che portano al cortile all'aperto; i due corridoi collegano camera1 ↔ cortile; primo piano camera2 (solo camera + scala al secondo piano); secondo piano camera3 (solo camera + scala alla terrazza). Nessun corridoio ai piani superiori. Cortile circolare in pietra con muri, merli, due portali e cielo aperto.
- **Trasparenza uscite**: in casa, nuraghi (monotorre/cloni/complessi) e domus i pannelli degli ingressi/uscite (porte, corridoi, scale, terrazza, tunnel domus) sono in materiale alpha e diventano trasparenti avvicinandosi (scompaiono sotto ~1.5-1.7 m), tornando opachi lontano.
- **Paesaggio**: erba verde solo entro i raggi di villaggio/nuraghi/case/monumenti; nelle zone lontane erba secca alta giallina e cespugli/arbusti della macchia.

---

### Quattordicesima revisione (23/12/2026) - Energia, torcia, oggetti spostati, clone casa, fauna, cinghiali, audio notte, muri del Pozzo, madre

- **Energia**: camminata **-9% ogni 5 s**, corsa alla massima velocita' **-16% ogni 5 s**; da fermo **10 s** di riposo recuperano **+20%**, poi servono **5 minuti** di attesa prima di riattivare il recupero (muovendosi il conteggio dei 10 s riparte da zero). Al **30%** avviso e musica drammatica. Dormire sul **giaciglio** riporta l'energia al **100%** e porta al mattino. I 4 cibi (pagnotta, formaggio, banchetto, borraccia) selezionati in Strumenti e inventario si consumano e danno **+70%** (tetto 100%; non consumati se l'energia e' gia' al massimo).
- **Energia a 0%**: i progressi della missione vengono azzerati, gli strumenti e gli oggetti raccolti tornano al loro posto (incluse porte/tavola/ponte e interni), il giocatore riparte dal **punto di inizio gioco** con energia al 100%.
- **Torcia**: si accende solo a fuochi **accesi** (falò di notte o sempre accesi, fucina, focolare della casa del pastore). A un fuoco spento non si accende ne' con AZIONE ne' con l'interazione diretta.
- **Oggetti spostati**: nella **capanna del Capotribu** sul tavolo ci sono **torcia e vaso nuragico**; nella **camera del nuraghe monotorre** ci sono **tavola e pagnotta**; il vaso non e' piu' nella domus.
- **Clone casa del pastore**: `CasaPastoreFiume` (con `CasaPastoreInternoFiume`: focolare, baule, vasi, macina, telaio, tessitrice, tavoli, cibi, giaciglio) tra il **fiume** e il **Nuraghe 12** a `(62, 0, -112)`, con recinto di legno (`RecintoPecoreFiume`) e **8 pecore dentro**; **5 pecore fuori** attorno alla casa, nascoste di notte. Ingresso/uscita dalla porta funzionanti.
- **Madre con bambino**: nuovo modello `MadreBambino.glb` (da immagine 5, 30.149 triangoli, 1,30 m) riggato 19 ossa con animazioni `idle`, `walk`, `talk` (`tools/rig_pose_umanoide.py` profilo `madre` + `tools/anima_personaggi_pose.py`).
- **Pozzo di Santa Cristina**: collisione prismatica sagomata sul profilo esterno reale della torre (retro, lati e spalle) + muri della casa-vestibolo estesi fino all'innesto: dall'esterno il giocatore sbatte e si ferma contro i muri visibili senza entrarci.
- **Cinghiale della seconda domus**: `CinghialeDomusFate` vicino alla Tomba delle Fate; se vede il giocatore lo avvicina e lo tocca togliendo **5% di energia**, poi aspetta **10 s** prima di riavvicinarsi. **Torcia accesa** o **bastone equipaggiato** lo allontanano e impediscono il tocco. Soluzione: entrare nella **casa del pastore** e accendere la torcia al **focolare acceso** (`AccensioneTorciaFocolare` in `CasaPastoreInterno`).
- **Fauna del villaggio** (`fauna_villaggio.gd`): **6 pecore** sparse nel villaggio, visibili di giorno e **nascoste di notte**; di notte arrivano **15 cinghiali** aggressivi, ognuno con il **proprio percorso ad anello** (corsia/fase/verso distinti) che gira di continuo su tutto il perimetro del gioco; di giorno non ci sono (disattivati).
- **Audio notte**: nuovo brano pauroso `mus_notte.ogg` (drone grave, accordi dissonanti, rintocchi, battito lento) e ambiente `amb_notte.ogg` (grilli, vento, gufi lontani) al posto di `mus_mistero`/`amb_prato` (uccellini) di notte; `AudioManager.set_notte()` allineato a `CicloGiornoNotte.e_notte()`. Generati da `tools/genera_audio.py` (`musica_notte`, `amb_notte`).
- **Fonti nuragiche** (`FonteNuragica` in `worlds/village/fonte_nuragica.gd`, modello 3D `assets/models/env/FonteNuragica.glb` da `Desktop\nuraghe\Fonte Nuragica in Pietra Antica.png`): 3 fonti in pietra con vasca, una vicino al **Nuraghe 12** `(52, -68)`, una vicino al **Nuraghe Losa** `(31, 61)` (a ovest, fuori dall'ingombro del complesso) e una vicino al **fiume a nord-ovest** `(-128, 128)`, con collisione. Cliccando/interagendo sulla fonte (pulsante **MANO** o **E**) il giocatore recupera **+30% di energia** (fino al 100%); a energia piena mostra "energia gia' al massimo" senza consumare nulla. Audio `water_fill` e toast con energia aggiornata.
- **Indicazioni e suggerimenti aggiornati**: avviso HUD al 30% ("riposa 10 s, mangia un cibo (+70%) o clicca una fonte nuragica (+30%)"), nuova riga permanente `SuggerimentoEnergia` sotto la barra ("fonte +30% - cibo +70% - riposo 10 s +20% - giaciglio 100%"), sottotitolo inventario, pannello pausa con tutte le regole energia, prompt della fonte, toast del giaciglio, dialogo del Capotribu, suggerimenti della missione (`FASI_MAIN` in `quest_manager.gd`: fonti +30%, cibi +70%, riposo +20%, cinghiale e torcia/bastone) e nota del menu principale.
- **Focolari esterni**: `falo_nuragico.gd` usa il nuovo modello 3D `assets/models/env/FocolareRustico.glb` (1,87 x 1,90 x 0,56 m, 18.089 triangoli, da `Desktop\oggetti\Focolare Rustico con Pietre e Fiamme.png`, Replicate `hyper3d/rodin` + `prep_oggetti2.py` tipo `focolare_rustico`) al posto delle pietre/ciocchi/cenere procedurali; restano `FiammaFalo` animata (accesa di notte/sempre accesi), `LuceFalo`, collisione e `AccensioneTorcia`. Il modello ha massi, ciocchi e braci senza fiamme alte: di giorno spento, di notte con fiamma animata sopra.
