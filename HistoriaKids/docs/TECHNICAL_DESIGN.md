# TECHNICAL_DESIGN — HistoriaKids (Godot 4.8)

## 1. Stack e vincoli

- **Godot 4.8 stable**, GDScript tipizzato, renderer **GL Compatibility**
  (`config/features=PackedStringArray("4.8", "GL Compatibility")`).
- Export: **Android** (preset funzionante, build di verifica), **Web**
  (preset presente, non ancora validato), **Windows** (preset da aggiungere).
- Il PC di sviluppo non esegue Godot/Blender: import, test, screenshot e APK
  girano sul pod Vast (vedi `PROCEDURA.md`); il codice è versionato su Git.
- Nessuna dipendenza esterna nuova in questo milestone: solo classi
  `class_name` GDScript e risorse `.tres` del progetto.

## 2. Struttura del progetto (senza spostare il codice esistente)

```text
res://
  core/
    input/input_actions.gd          # InputMap runtime (tastiera + gamepad)
    game_state/game_state.gd        # autoload: personaggio, progressi, XP, tool, puzzle
    save_system/save_system.gd      # salvataggio JSON atomico
    catalog.gd                      # catalogo reperti/contenuti
  player/
    controller/player.gd            # CharacterBody3D + camera + stati
    controller/player.tscn
    visual/character_visual_data.gd
  components/                       # componenti Fase 1 (Collectible, EducationalNPC, ...)
  education/content/educational_content.gd
  systems/
    interaction/
      data/interactive_object_data.gd
      interactive_prop.gd
      prop_interactable.gd
      components/carryable_component.gd
      components/pushable_component.gd
      components/pullable_component.gd
      components/floating_component.gd
      components/flammable_component.gd
      components/tool_component.gd
      components/inspectable_component.gd
      components/climbable_component.gd
    inventory/tool_catalog.gd
    progression/progression_rules.gd
    puzzles/weight_trigger.gd
    puzzles/pressure_plate.gd
    puzzles/door_controller.gd
    puzzles/puzzle_manager.gd
    puzzles/object_socket.gd
    save_game/checkpoint_component.gd
  worlds/
    village/                        # mondo esistente (villaggio, monte, spiaggia, domus...)
    nuragic_age/gameplay_playground.gd/.tscn   # nuovo Playground
  resources/
    props/tronco.tres, pietra.tres
    content/playground_acqua.tres
  ui/                               # main_menu.gd, ui.gd (autoload Ui)
  tests/                            # test_phase1, test_playground, capture, gut/
```

La struttura completa prevista dal documento di design (`characters/`,
`systems/tools|quests|dialogue|encyclopedia|networking`, `worlds/prehistoric_age`)
sarà popolata nelle fasi successive; il codice storico in `worlds/village/` non
è stato spostato per non rompere percorsi `res://` e scene approvate.

## 3. Autoload e input

- `GameState` (`core/game_state/game_state.gd`): stato globale e **registrazione
  InputMap** (`InputActions.ensure()` in `_ready()`).
- `Ui` (`ui/ui.tscn`, `ui/ui.gd`): HUD, prompt, schede, collezione, enciclopedia,
  pausa, touch; ora mostra anche livello/XP e hint strumento/trasporto.
- `InputActions` (`core/input/input_actions.gd`) registra in modo idempotente:
  `move_forward/back/left/right`, `sprint`, `jump`, `interact`, `crouch`,
  `drop_item`, `toggle_torch` con eventi tastiera (`physical_keycode`) e
  gamepad (stick sinistro, A/B/X/Y/LB/RB). Deadzone 0.25.
- Il controller combina `Input.get_vector(...)` con `Ui.move_vector` (touch) e
  `Ui.run_held`.

## 4. PlayerController

`class_name PlayerController extends CharacterBody3D` (root a livello piedi;
capsula 0.35 × 1.6; `collision_mask = 3`: layer 1 mondo/oggetti, layer 2
barriere invisibili dei fiumi).

### Movimento

| Stato | Implementazione |
|---|---|
| Idle / Walk / Run | `SPEED=3.6`, `RUN_SPEED=6.5`, `CROUCH_SPEED=1.8`, `CRAWL_SPEED=1.25`, carry `0.8×`, push/pull `PUSH_SPEED=2.2`; animazioni GLB `idle/walk/run` via AnimationTree |
| Jump | `JUMP_FORCE=5.2`, gravità `16`, **coyote time** 0.12 s, **jump buffer** 0.14 s, `richiedi_salto()` per test |
| Step-up | `STEP_HEIGHT=0.32 m`: arretramento 5 cm, test `test_move` verso l'alto, avanzamento progressivo e raycast a terra; usato per gradino e per salire sul tronco-ponte |
| Crouch | `imposta_abbassato(bool)`: capsula 0.96 m, visual 0.78, controllo spazio libero sopra (`test_move`) prima di rialzarsi |
| Crawling / Prima persona | API storiche `imposta_strisciamento`, `imposta_prima_persona` preservate per Domus e Pozzo |
| Cadute | `FALL_THRESHOLD=-60` (gli interni stanno a y≈-28), `imposta_checkpoint`, `respawn_at_checkpoint`; il Playground gestisce la caduta nel torrente |
| Camera | `CameraPivot` + `SpringArm3D` + `Camera3D`; mouse/touch; pitch limitato; lunghezza molla adattata da interni/domus/pozzo |

### Interazione fisica

- `raccogli_oggetto(prop)`: delega `prop.raccogli(self)`, congela il corpo,
  lo porta davanti al giocatore (lerp a 1.05 m di altezza, 0.78 m avanti),
  nasconde l'area di interazione del prop.
- `lascia_oggetto()`: riattiva collisioni e fisica, posiziona l'oggetto 0.66 m
  avanti a 0.55 m di altezza.
- `afferra_oggetto(prop)` / `rilascia_oggetto_afferrato()`: presa per
  spinta/trascinamento; mentre è afferrato il prop ha `lock_rotation=true` e
  riceve velocità orizzontale lungo l'asse giocatore-oggetto in base
  all'input (spinta se verso l'oggetto, trazione se in allontanamento).
- Selezione del bersaglio: `InteractionArea` (Area3D sfera raggio 3, layer 2,
  mask 1) rileva `Interactable` (layer 1); il più vicino viene ricontrollato
  ogni 0.12 s per gestire oggetti vicini.
- `_try_interact()`: se trasporta e non c'è bersaglio, lascia l'oggetto.

### Torcia

- `equip_tool(id)` verifica `GameState.has_tool(id)`; `set_torch_active`,
  `toggle_torch`, `is_torch_lit`.
- `Torcia` (Node3D) + `LuceTorcia` (OmniLight3D 2.8 energia, raggio 9.5) +
  `FiammaTorcia` (QuadMesh con texture `fiamma.png`, additive).
- Accende `FlammableComponent` solo se `is_torch_lit()` è vero.

## 5. Sistema di interazione universale

- **`InteractiveObjectData`** (Resource): `id`, `display_name`,
  `material_type`, `weight`, `carryable`, `pushable`, `pullable`, `floating`,
  `flammable`, `climbable`, `inspectable`, `interaction_radius`, `description`.
- **`InteractiveProp`** (RigidBody3D): assegna `mass=data.weight`; aggiunge in
  automatico i componenti coerenti (`CarryableComponent`, `PushableComponent`,
  `PullableComponent`, `FloatingComponent`) e un figlio `PropInteractable`.
  API: `can_carry`, `can_push_or_pull`, `raccogli`, `lascia`,
  `imposta_afferrato`, `lock_in_socket`, `release_from_socket`.
- **`PropInteractable`** (Area3D → `Interactable`): prompt dinamico
  (Raccogli / Spingi-tira / Rilascia) e delega al player.
- **`FloatingComponent`**: molla smorzata verso `water_level + float_height`
  (`water_level=-0.42` nel Playground), attiva solo se il corpo scende sotto il
  livello; trascinamento orizzontale.
- **`FlammableComponent`** (Area3D → `Interactable`): luce + particelle +
  nucleo fiamma; `interact()` richiede torcia accesa; `ignite()/estingui()`.
- **`ToolComponent`** (Area3D → `Interactable`): raccolta strumento, aggiunge a
  `GameState`, equipaggia e mostra suggerimento tasto.
- **`InspectableComponent`** (Area3D → `Interactable`): apre scheda (`Ui`),
  segna `heard`, sblocca contenuto e assegna XP di scoperta una sola volta.
- **`ClimbableComponent`**: Area3D con `climb_height`, `climb_speed`,
  `max_weight`; gruppo `climbable_surfaces`. Non ancora collegato al player.
- Layer: oggetti nel mondo layer 1; aree interattive layer 1, mask 0; area
  giocatore layer 2, mask 1.

## 6. Enigmi e checkpoint

- **`WeightTrigger`** (Area3D): somma il peso dei `RigidBody3D` sovrapposti
  (ignora i personaggi, ignora oggetti trasportati; filtro opzionale
  `accepted_group`), valuta ogni `check_interval` (0.05 s), emette
  `state_changed(active)`, `activated`, `deactivated`.
- **`PressurePlate`** estende `WeightTrigger`: base, piano mobile, cambio colore
  ed emissione quando premuta.
- **`DoorController`** (Node3D): trasla lungo `open_offset` con velocità
  `speed` (default 1.5), `set_open(bool, instant)`, `is_open`,
  `is_fully_open`, `get_progress`. Nel Playground scorre lateralmente dentro il
  muro (`open_offset=(2.35,0,0)`).
- **`PuzzleManager`** (Node): collega `plate_path` e `door_path`, assegna
  `reward_xp` una sola volta via `GameState.complete_puzzle`, salva lo stato in
  `GameState.completed_puzzles`, emette `puzzle_solved`, supporta
  `reset_puzzle()` (chiude il cancello, revoca ricompensa, rivaluta).
- **`ObjectSocket`** (Area3D): accetta `accepted_ids`; per default richiede il
  **centro** del prop dentro il box (evita agganci precoci su oggetti lunghi),
  blocca il prop sul transform dello socket (`lock_in_socket`), emette
  `object_placed`/`object_removed`.
- **`CheckpointComponent`** (Area3D): chiama `imposta_checkpoint` e
  `segna_checkpoint_id` sul player, emette `checkpoint_reached`.

## 7. Progressione e salvataggio

- `ProgressionRules`: punteggi centralizzati (monumento 100, reperto 50,
  scoperta 50, enigma 200, secondaria 250, principale 500, capitolo 1000),
  `XP_PER_LEVEL=500`, `level_for_xp`.
- `GameState`: `xp`, `score`, `completed_puzzles`, `unlocked_tools`,
  `discovered`, `awarded` (chiavi premio una sola volta). `award_once`,
  `add_xp`, `add_tool`, `complete_puzzle`, `revoke_puzzle`, `discover_content`.
  I progressi locali sono separati da futuri punteggi online verificati.
- `SaveSystem`: JSON in `user://historiakids_save.json`, scrittura atomica con
  file `.tmp` + rename (fallback diretto), `SAVE_VERSION=2`; i salvataggi
  versione 1 vengono letti con valori di default per i nuovi campi.

## 8. UI

- HUD: contatore reperti, nuova riga `Livello N · XP M`, hint
  strumento/trasporto (`Ui.set_tool_hint`), prompt `[E] ...`, toast, menu pausa.
- `Ui.show_info_card(title, body)`: riusa il popup educativo con congelamento
  del player e pulsante Chiudi.
- Nuova voce menu: **Gameplay Playground (prototipo)**.

## 9. Test e verifica

- `tests/test_phase1.tscn` (nativo, 13 gruppi) include ora esistenza di tutti i
  nuovi script/risorse, InputMap, dati tronco/pietra, punteggi e catalogo.
- `tests/test_playground.tscn` (nativo end-to-end, headless): verifica InputMap,
  Luca/Sofia, camera, camminata/corsa/salto/accovacciamento/gradino/rampa,
  torcia, grotta, stele, braciere, trasporto pietra, piastra→cancello→obiettivo,
  reset enigma, percorsi alternativi pietre/tronco, caduta→checkpoint.
- `tests/gut/test_systems.gd` (6 nuovi test Gut + 5 esistenti): InputMap,
  punteggi/livelli, premi unici, strumenti/puzzle, dati oggetti, salvataggio
  progressione.
- `tests/capture_playground.tscn`: 4 screenshot per QA visivo.
- Checker di progetto e compilazione (`check_godot_project.py`,
  `check_scripts_compile.gd`), smoke `village_demo` e `gameplay_playground`,
  export APK tramite `C:\llm\pod_verifica.ps1`.

## 10. Predisposizione multiplayer (senza codice di rete)

- ID stabili già presenti: `InteractiveObjectData.id`, `puzzle_id`,
  `checkpoint_id`, `content.id`, tool id.
- Stato di gioco serializzabile in `GameState` (pronto per sincronizzazione
  futura o invio al server).
- Proprietà dichiarative e manager separati dalla presentazione UI.
- Input e simulazione sono ancora locali e accoppiati nel player: l'astrazione
  comandi/eventi per l'autorità server è **[PIANIFICATO]** e documentata in
  `MULTIPLAYER_ARCHITECTURE.md`.
