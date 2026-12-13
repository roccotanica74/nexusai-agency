# HANDOFF — HistoriaKids Games

Documento per l'agente che prosegue lo sviluppo.
Autore: sessione del 13/12/2026 · Commit di riferimento: **`1349697`**

---

## 1. Contesto e obiettivo

**I Piccoli Esploratori del Tempo — Alla scoperta dei Nuragici**
Videogioco educativo 3D per bambini **7-10 anni**. Esplorazione, raccolta di reperti,
NPC narranti, enciclopedia. Nessun combattimento, crafting, economia o missioni ramificate.

Tre aree previste: **villaggio** (Fase 2), **monumenti** (Fase 3), **costa** (Fase 4).
La Fase 1 (prototipo tecnico) è **completata e testata**.

Requisito trasversale: **accuratezza archeologica**. I testi vanno rivisti da un esperto;
nei contesti funerari/religiosi usare "scoperta" o copie virtuali, mai l'idea di rimuovere reperti.

---

## 2. Stato attuale — cosa funziona davvero

- menu principale, selezione Luca/Sofia, "Continua"
- controller terza persona: camminata, corsa, salto, camera con SpringArm (mouse + touch)
- interazione con NPC → scheda educativa con blocco movimento
- raccolta reperto → scheda + inserimento in collezione
- collezione con trovati/da scoprire e contatori
- enciclopedia "Conosciamo i Nuragici" (3 argomenti)
- menu di pausa (continua, collezione, enciclopedia, salva, torna al menu)
- salvataggio JSON locale e ripristino
- controlli touch: D-pad, SALTA, PARLA
- test automatici: **Gut 5/5** + test nativo 7 gruppi
- APK Android funzionante (26 MB)

Personaggi e ambiente sono **segnaposto geometrici**. Nessun audio.

---

## 3. Ambiente e versioni

| Voce | Valore |
|---|---|
| Godot | **4.8 stable** (`4.8.stable.official.6b1d9928d`) |
| Renderer | **GL Compatibility** (scelta deliberata per Android; verificato 30+ fps su telefono) |
| Blender | 4.5.9 LTS (pipeline GLB, non distribuito) |
| Plugin | **solo Gut 9.6.1** (MIT), escluso dall'export |
| Export | Android (APK firmato con keystore debug); preset Web presente, **non testato** |

Il PC dell'utente (**ThinkPad T420, 6 GB RAM, Intel HD 3000**) **non può eseguire Godot 4**
(serve OpenGL 3.3 / Vulkan). Tutto lo sviluppo e i test girano su un pod Linux con GPU
(Vast.ai, on-demand, ~0,09 $/h) e l'utente prova gli APK sul telefono.

Percorsi sul pod usati finora: progetto in `/work/historia/godot`, Godot in
`/usr/local/bin/godot`, SDK Android in `/opt/android`, keystore `/root/debug.keystore`.

---

## 4. Struttura

```text
HistoriaKids/
├── godot/
│   ├── project.godot            autoload: GameState, Ui
│   ├── core/
│   │   ├── game_state/game_state.gd
│   │   ├── save_system/save_system.gd
│   │   └── catalog.gd
│   ├── player/controller/       player.tscn + player.gd
│   ├── components/
│   │   ├── interactable/interactable.gd
│   │   ├── collectible/         .tscn + .gd + collectible_data.gd
│   │   └── educational_npc/     .tscn + .gd + educational_npc_data.gd
│   ├── education/content/       educational_content.gd
│   ├── resources/               collectibles/ content/ npcs/
│   ├── ui/                      ui.tscn (autoload) + main_menu
│   ├── worlds/village/          village_demo.tscn + .gd
│   ├── assets/models/           nuraghe_monotorre.glb (Fase 2, non usato)
│   ├── tests/                   test_phase1.tscn, capture.tscn, gut/test_core.gd
│   └── addons/gut/
├── build/historia-fase1.apk
├── docs/screenshot-village.png
├── THIRD_PARTY_LICENSES.md
└── PROJECT_STATUS.md
```

---

## 5. Architettura e flusso

Due autoload:

1. **`GameState`** (`core/game_state/game_state.gd`) — dati puri: personaggio, area,
   progressi, impostazioni, salvataggio. Emette `collection_changed`, `content_heard`,
   `character_changed`.
2. **`Ui`** (`ui/ui.tscn` → `ui/ui.gd`, CanvasLayer) — tutta la presentazione: HUD,
   prompt, schede, collezione, enciclopedia, pausa, controlli touch. Costruisce i
   controlli **da codice** in `_ready` (la scena è solo un CanvasLayer vuoto).

Flusso di interazione:

```text
Player (InteractionArea, mask 1)
  → area_entered su Interactable (layer 1, monitoring)
  → sceglie il più vicino, Ui.set_prompt()
  → tasto E / pulsante PARLA / Ui.consume_interact()
  → Interactable.interact()
      Collectible      → GameState.collect(id) + Ui.show_item_card(data) + save
      EducationalNPC   → GameState.mark_heard(id) + Ui.show_education(content, npc)
```

`Ui._freeze(true)` cerca il nodo nel gruppo **"player"** e imposta `frozen = true`.

---

## 6. Contratti dati

### CollectibleData (`components/collectible/collectible_data.gd`)
`id, display_name, description, category, historical_period, model_scene, thumbnail,
narration_audio, area_id, source_references`

**Convenzione id:** `<area_id>.<nome>` (es. `village.bronzetto`). Il test Gut verifica
che ogni id inizi con la propria `area_id`.

### EducationalNPCData
`id, display_name, character_model, portrait, idle_animation, work_animation,
talk_animation, narration_content: EducationalContent, role`

### EducationalContent
`id, title, category, thumbnail, description, narrator_id, narration_audio, subtitles,
images, model_scene, video, source_references, historical_period, area_id`

Stessa risorsa usata da NPC **e** enciclopedia: non duplicare i testi.

### Salvataggio
File `user://historiakids_save.json`:

```json
{
  "version": 1,
  "character": "luca",
  "area": "village",
  "checkpoint": "start",
  "collected": ["village.bronzetto"],
  "heard": ["content.bronzetti"],
  "settings": {"music": 0.8, "sfx": 0.8, "touch_controls": true}
}
```

`SaveSystem`: `exists()`, `write(data)`, `read()`, `erase()` (statici).

---

## 7. API pubbliche

### GameState
`new_game(char_id)`, `reset_progress()`, `set_character(id)`, `collect(id) -> bool`,
`is_collected(id)`, `mark_heard(id)`, `has_heard(id)`, `collected_count(area_id="")`,
`save_game() -> bool`, `load_game() -> bool`, `has_save()`

### Ui
`show_hud()`, `hide_all()`, `update_counter()`, `set_prompt(t)`, `clear_prompt()`,
`show_toast(t)`, `show_education(content, npc=null)`, `show_item_card(data)`,
`close_popup()`, `open_collection()`, `close_collection()`, `open_encyclopedia()`,
`close_encyclopedia()`, `open_pause()`, `close_pause()`, `consume_jump()`, `consume_interact()`

Proprietà per il player: `move_vector: Vector2`, `run_held: bool`

### Interactable
`prompt_text`, `enabled`, `can_interact()`, `get_prompt()`, `interact()`

### PlayerController
`frozen`, `yaw`, `pitch`; costanti `SPEED`, `RUN_SPEED`, `JUMP_FORCE`, `GRAVITY`

---

## 8. Ricette operative

### Aggiungere un reperto
1. crea `resources/collectibles/<nome>.tres` (script `CollectibleData`), id `<area>.<nome>`
2. aggiungi il preload in `core/catalog.gd` → `COLLECTIBLES`
3. nella scena dell'area:
   ```gdscript
   var item := COL_SCENE.instantiate()
   item.position = Vector3(x, 0, z)
   item.set("data", ITEM_DATA)   # PRIMA di add_child
   add_child(item)
   ```
4. (opzionale) thumbnail 256×256 e `narration_audio`

### Aggiungere un NPC
1. `resources/npcs/<nome>.tres` con `narration_content` che punta a un `EducationalContent`
2. istanzia `educational_npc.tscn`, imposta `data` prima di `add_child`

### Aggiungere un contenuto enciclopedico
1. `resources/content/<nome>.tres`
2. preload in `Catalog.CONTENT`

### Aggiungere una nuova area
Crea `worlds/<area>/<area>.tscn` (Node3D + script) sul modello di `village_demo.gd`:
sky, ground con collisione, decorazioni, player (`add_to_group("player")`), NPC, reperti,
poi `Ui.show_hud()` e `GameState.current_area = "<area>"`.

---

## 9. Comandi (ambiente Linux con Godot 4.8)

```bash
cd /work/historia/godot

# import (dopo ogni modifica ad asset/scene)
godot --headless --import

# test Gut
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/gut -gexit -glog=1

# test nativo (ciclo completo)
godot --headless res://tests/test_phase1.tscn

# screenshot reale (serve Xvfb + mesa)
xvfb-run -a -s "-screen 0 1280x720x24" \
  godot --audio-driver Dummy --rendering-driver opengl3 res://tests/capture.tscn

# APK (la cartella di destinazione deve esistere!)
mkdir -p build
godot --headless --export-debug "Android" "$PWD/build/historia.apk"
```

Requisiti export Android già installati sul pod: JDK 17, SDK `/opt/android` con
`build-tools;36.1.0` e `platforms;android-36`, `import_etc2_astc=true` nel progetto,
keystore debug `/root/debug.keystore` (alias `androiddebugkey`, password `android`).

---

## 10. Trappole già pagate (non ripeterle)

1. **GDScript 4.8 è severo sull'inferenza**: `var x := load(...)` e
   `var v := Ui.prop` danno *"Cannot infer the type"*. Usa annotazioni esplicite:
   `var x: Resource = load(...)`, `var v: Vector2 = Ui.move_vector`.
2. **Dipendenza circolare**: `player.gd` usa `Ui` (autoload) e `ui.gd` usa
   `PlayerController` (class_name). Tipizzare la variabile risolve.
3. **`get_meta("x", null)`** genera errori ogni frame: usa un campo booleano.
4. **Layer di collisione**: Interactable → `collision_layer = 1`, `collision_mask = 0`;
   InteractionArea del player → `collision_layer = 2`, `collision_mask = 1`.
5. **`data` va impostata prima di `add_child`** su NPC e Collectible, altrimenti `_ready`
   gira con `data == null`.
6. **Il player deve stare nel gruppo `"player"`**, altrimenti `Ui._freeze()` non lo trova.
7. **File `.tres`**: header `[gd_resource type="Resource" script_class="..." ...]` con
   `[ext_resource type="Script" path="..." id="..."]` e `script = ExtResource("...")`.
8. **Export**: aggiungi `exclude_filter="addons/gut/*"` per non spedire i test.
9. **Export**: la directory di output deve esistere, altrimenti `rc=1` senza messaggi utili.
10. **Screenshot headless**: `--headless` non renderizza. Serve `xvfb-run` + `--rendering-driver opengl3`
    e `add_child.call_deferred()` quando si aggiunge una scena dentro `_ready`.
11. **Terrain3D è una GDExtension**: funziona su Android/desktop ma **non sul web**
    (provato anche il build `dlink`: il motore non inizializza). Se serve l'export web,
    niente estensioni native.
12. **Texture importate**: `get_image()` su una texture compressa nel pacchetto esportato
    non è affidabile; per le heightmap usa un file `.raw` letto con `FileAccess`.
13. **Esposizione**: con GL Compatibility il tonemap Filmic e valori alti bruciano tutto.
    Configurazione attuale: ACES, `tonemap_exposure = 0.72`, sole 0.95, ambient 0.30.

---

## 11. Asset e pipeline Blender

Regole GLB (già applicate agli asset esistenti):
metri, base a `y = 0`, origine al centro, **glTF Y-up**, texture ≤ 2K, PBR
(albedo + normal + roughness), niente animazioni richieste per la Fase 1.

Asset pronto per la Fase 2:
`godot/assets/models/nuraghe_monotorre.glb` — nuraghe monotorre, **150.000 triangoli**
(dopo decimazione da 870k), altezza normalizzata **13,5 m**, 8 materiali, 4,7 MB.
Proviene da generazione image-to-3D (Meshy) dell'utente.

⚠️ **Verifica licenza prima della pubblicazione**: i piani gratuiti dei servizi
image-to-3D spesso vietano l'uso commerciale. Va controllato e documentato in
`THIRD_PARTY_LICENSES.md` prima di distribuire il gioco.

Alternativa già disponibile e con licenza pulita: la scansione **Nuraghe Piscu**
(Sketchfab, **CC-BY**, autore Teravista), presente in `C:\llm\assets\piscu`.

---

## 12. Contenuti attuali

| Tipo | id | Titolo |
|---|---|---|
| Collectible | `village.bronzetto` | Bronzetto del guerriero |
| Collectible | `village.ceramica` | Vaso a colletto |
| Collectible | `village.fuso` | Fuso per la lana |
| Content | `content.nuraghe` | I nuraghi |
| Content | `content.bronzetti` | I bronzetti |
| Content | `content.vita` | La vita quotidiana |
| NPC | `npc.bronzista` | Tani, il bronzista |

Solo `village.bronzetto` è piazzato nella scena demo; gli altri due esistono per mostrare
la collezione con voci "da scoprire".

---

## 13. Cosa NON fare

- non sovrascrivere il controller, il salvataggio o la UI esistenti: funzionano e sono testati
- non introdurre combattimento, crafting, economia, inventari complessi, quest framework
- non installare plugin che duplicano funzioni native (controller, save, dialoghi)
- non aggiungere GDExtension se serve l'export Web
- non modificare i testi storici senza revisione e senza aggiornare `source_references`
- non committare credenziali o chiavi

---

## 14. Prossimi passi (Fase 2, non iniziati)

1. **Sostituire il nuraghe segnaposto** con `assets/models/nuraghe_monotorre.glb`
   (o la scansione CC-BY) e verificare scala/origine.
2. **Modellare in Blender**: capanne circolari, laboratorio del bronzista, laboratorio del
   ceramista, arredi, animali domestici. Budget: ≤ 30k triangoli per asset, 1K/2K texture.
3. **Vegetazione mediterranea**: Scatter (MIT) o MultiMesh; attenzione alle performance
   (il target è un telefono medio, non un PC).
4. **Audio**: registrare le narrazioni in italiano, tono adatto a 7-10 anni; assegnare
   `narration_audio` nei `.tres`. Prevedere sottotitoli (`subtitles`).
5. **8 reperti per area** con thumbnail coerenti e testi brevi (max ~3 righe a schermo).
6. **Revisione archeologica** dei testi con un esperto; citare le fonti.
7. **Accessibilità**: font grande, contrasto alto, linguaggio semplice, nessun testo che
   scorre automaticamente.
8. **Export Web**: ora possibile (nessuna estensione nativa); da testare e decidere se
   supportarlo come piattaforma.

### Decisioni aperte per l'agente successivo
- piattaforma prioritaria: **Android** o anche **Web**?
- stile artistico: segnaposto stilizzati vs fotorealistico (scansioni)
- chi produce l'audio e in quante lingue
- se usare Terrain3D (solo Android) o un terreno mesh (compatibile ovunque)

---

## 15. Riferimenti

- `PROJECT_STATUS.md` — stato, checklist, risultati dei test
- `THIRD_PARTY_LICENSES.md` — repository valutati, licenze, commit, decisioni
- `docs/screenshot-village.png` — screenshot reale della demo
- Commit `1349697` — Fase 1 completa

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

