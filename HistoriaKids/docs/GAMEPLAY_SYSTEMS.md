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
- Camera terza persona `CameraPivot/SpringArm3D/Camera3D` con collisioni;
  rotazione mouse e touch; prima persona e crawling preservati per interni.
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

## 3. Strumenti — Torcia operativa, catalogo per il futuro

- Catalogo `ToolCatalog`: Torcia (operativa), Corda, Martello, Ascia, Vaso,
  Cesta, Tavola, Arco, Sacca (definiti come contratto, `implemented=false`).
- Torcia: raccolta in Playground (`ToolComponent`), equipaggiata, accesa/spenta
  con `F`, luce calda, accende il braciere della grotta (che rifiuta senza
  torcia accesa), illumina la grotta.
- **Prossimo**: inventario visuale, sacca, strumenti contestuali e uso su
  oggetti (ascia/tavola/corda).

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

Regole di design: il giocatore può scegliere liberamente il percorso e
l'ordine; non ci sono frecce o dialoghi obbligatori.

## 6. Quest, dialoghi, NPC, enciclopedia, progressione — stato

- **Quest Manager / dialoghi / missioni**: non implementati (Fase 6).
- **NPC attuali**: sacerdote educativo e fabbro animato (Fase 1); nessun
  NavigationAgent3D.
- **Progressione locale**: XP, punteggio, livello (1 livello ogni 500 XP),
  premi unici; **medaglie, capitoli, strumenti sbloccabili** da fare.
- **Enciclopedia**: catalogo di 4 contenuti, pannello esistente; sblocco
  progressivo e schede ricche (foto/modello 3D ruotabile) da completare.
- **Salvataggio**: `GameState` v2 persiste reperti, contenuti ascoltati,
  XP, punteggio, puzzle, strumenti, scoperte, premi.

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
| Testato concretamente | Sì (test_playground + test_phase1 + Gut + smoke + screenshot) |
| Documentato ed estensibile | Sì (11 documenti + sistemi modulari) |
