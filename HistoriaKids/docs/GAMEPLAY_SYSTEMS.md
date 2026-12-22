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
- L'obiettivo assegna +100 XP (`playground.obiettivo`) una sola volta.
- **ObjectSocket** `PonteTronco`: quando il centro del tronco entra nel volume
  dell'alloggiamento, il tronco viene agganciato e diventa ponte statico
  calpestabile.
- Feedback: piastra che si abbassa e diventa verde, cancello animato, segnale
  luminoso dell'obiettivo, toast.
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
2. **Grotta** a ovest (x∈[-9.5,-5.5], z∈[4.5,8.5]) con porta 1.2×2.05 m,
   braciere infiammabile e stele osservabile (scheda + `content.acqua_nuragica`
   + 50 XP).
3. **Torrente** (z -2.2..0.2):
   - **percorso A** — tre pietre di passaggio a x=-4.5;
   - **percorso B** — tronco a (0, 2.6) da spingere/trascinare fino allo
     `PonteTronco` (0, -1.0), che lo blocca come ponte.
   Chi cade in acqua torna al checkpoint (sponda sud all'inizio, sponda nord
   attivata attraversando).
4. **Enigma** — pietra a (2.4, -4.6) da trasportare sulla piastra (2.2, -6.8);
   il cancello a z=-9 si apre; obiettivo a (0, -13.5) con +100 XP.
5. **Checkpoint** `CheckpointSpondaNord` a z=-3.2.
6. **Villaggio del Playground**: banco strumenti a (-2.9, 10.3), Capotribù a
   (-2.4, 8.4), Pastore, Contadino, Artigiana, Pellegrino, Arciere, Tessitrice e
   altri abitanti lungo il lato sud; bersaglio arco a (4.5, 14.6); oggetti
   osservabili ciotola, fascio di grano, fuso e bronzetto; 4 animali tra prato e
   sponda nord.

Regole di design: il giocatore può scegliere liberamente il percorso e
l'ordine; non ci sono frecce o dialoghi obbligatori.

## 6. Missioni, dialoghi, NPC, animali, enciclopedia — stato

- **Quest Manager (`Quests`, Fase 6 prima parte)**: missioni data-driven in
  `resources/quests/*.tres` (`QuestData` + `QuestObjective`), prerequisiti,
  obiettivi opzionali, eventi (`checkpoint`, `light`, `solve_puzzle`, `goal`,
  `inspect`, `collect_tool`, `talk`, `target`), ricompense una sola volta,
  stato persistente in `GameState` v3, reset.
- **Missione principale nel Playground — “La prova del capotribù”** (500 XP +
  capitolo 1 da 1000 XP): attraversa il torrente, accendi il braciere, risolvi
  l'enigma, raggiungi la colonna luminosa; obiettivo facoltativo: osserva la
  stele.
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
  premi unici, **6 medaglie** (`MedalCatalog`: Primo enigma, Occhio
  dell'arciere, Esploratore, Collezionista, Aiutante del villaggio, Capitolo 1)
  e **capitolo 1** sbloccato dalla missione principale (+1000 XP).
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
