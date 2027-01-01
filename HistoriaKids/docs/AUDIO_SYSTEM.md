# AUDIO_SYSTEM — Sistema audio di HistoriaKids

Implementato il 22/12/2026. Obiettivo: pacchetto audio essenziale per la prima
avventura, modulare e pronto per Web/Android, senza modificare il gameplay
esistente. Tutti i file sono **OGG Vorbis** in `res://assets/audio/` (94 file,
~2 MB): UI/SFX/passi Kenney CC0 + musica, ambienti, versi animali e alcuni SFX
originali generati con `tools/genera_audio.py`.

## 1. Architettura

```text
AudioManager (autoload, systems/audio/audio_manager.gd)
  ├── MusicManager      (systems/audio/music_manager.gd)
  ├── AmbienceManager   (systems/audio/ambience_manager.gd)
  ├── FootstepManager   (systems/audio/footstep_manager.gd)
  ├── pool UI (6 AudioStreamPlayer su bus UI)
  ├── pool SFX (8 AudioStreamPlayer su bus SFX)
  └── pool 3D (16 AudioStreamPlayer3D con priorità)
components/audio/
  ├── AnimalAudioComponent      (versi animali in audio 3D)
  └── InteractionAudioComponent (suoni oggetti/strumenti in audio 3D)
systems/audio/audio_bank.gd     (registro id → file OGG, musica, ambienti, passi)
default_bus_layout.tres          (8 bus)
```

## 2. Bus audio

Layout in `default_bus_layout.tres` (verificato con `check_audio_buses.gd`:
`buses in layout: Master, Music, Ambience, SFX, Animals, Footsteps, UI, Voice;
unknown bus references: 0`).

| Bus | Send | Uso | Slider (default) |
|---|---|---|---|
| Master | — | uscita finale | `master` 0.90 |
| Music | Master | musica dinamica e stinger | `music` 0.80 |
| Ambience | Master | ambienti naturali in loop | `ambience` 0.75 |
| SFX | Master | effetti di gioco e oggetti | `sfx` 0.85 |
| Animals | Master | versi animali | `animals` 0.75 |
| Footsteps | Master | passi per superficie | `footsteps` 0.75 |
| UI | Master | click, pannelli, missioni, ricompense | `ui` 0.80 |
| Voice | Master | voce NPC / dialoghi (segnaposto) | `voice` 0.85 |

- I valori 0..1 vengono elevati al quadrato e convertiti con
  `AudioServer.set_bus_volume_linear()`; a 0 il bus viene mutato (`set_bus_mute`).
- **Riverbero interni**: `AudioEffectReverb` aggiunto a runtime su `SFX`,
  `Footsteps`, `Ambience`. All'aperto `wet = 0.0`, `dry = 1.0`; negli interni
  (grotta, Domus, Pozzo) `wet = 0.30`, `room_size = 0.55`, `damping = 0.45`,
  `predelay_msec = 24`. `AudioManager.set_interno(bool)` è chiamato dal
  `PlayerController` (gruppi `limite_camera_pozzo`, `limite_camera_domus`,
  `interno_ambienti`) e dal Playground per la grotta.

## 3. Musica dinamica (`MusicManager`)

Due player su bus Music con crossfade (2,2 s; 1,5 s verso l'interno) e uno
stinger temporaneo che abbassa la musica di -14 dB e poi la ripristina.

| Stato | File | Quando |
|---|---|---|
| `esplorazione` | `mus_esplorazione.ogg` (32 s loop) | zone `playground`/`foresta`/`costa` di giorno (6-20) |
| `villaggio` | `mus_villaggio.ogg` (24 s loop) | zona `villaggio` di giorno |
| `mistero` | `mus_mistero.ogg` (32 s loop) | zona `mistero`/`nuraghe` di giorno |
| `notte` | `mus_notte.ogg` (32 s loop, sintetizzata da `tools/genera_audio.py`) | di notte all'aperto (drone grave, accordi dissonanti, rintocchi lontani, battito lento): piu' paurosa |
| `pericolo` | `mus_pericolo.ogg` (16 s loop) | `AudioManager.flash_pericolo()` (es. caduta nel torrente) o energia <= 30% |
| `nessuna` | — | ambienti interni (`set_interno(true)`): resta solo l'ambiente con riverbero |
| `ricompensa` | `mus_ricompensa.ogg` (5,2 s stinger) | completamento missione (`Quests`) |

- **Zona**: `AudioManager.set_zone("playground"|"villaggio"|"mistero"|"foresta"|"costa"|"nuraghe"|"silenzio")`.
  Il Playground sceglie in base alla posizione: villaggio (z > 11), esplorazione
  (centro), mistero (oltre il torrente, z < -2.2), interno (grotta).
- **Orario**: `AudioManager.set_time_of_day(ora)`; `ciclo_giorno_notte.gd`
  aggiorna l'ora continuamente (giorno 6-18, tramonto 18-20, notte 20-6) e
  chiama `AudioManager.set_notte(notte > 0.52)` per allineare audio e notte visiva.
- **Notte**: musica `notte` (`mus_notte.ogg`, piu' paurosa) e ambiente `notte`
  (`amb_notte.ogg`: grilli, vento notturno, gufi lontani) al posto di `prato`
  (che contiene gli uccellini); nessun suono di uccellini di notte. Gli interni
  restano senza musica (`nessuna`) e con ambienza `grotta`.
- **Missione/ricompensa**: `Quests` chiama `play_music_stinger("ricompensa")`
  alla chiusura di una missione.
- **Stato del giocatore**: caduta nel torrente → `flash_pericolo(1.8)`;
  ingresso in interni → `nessuna` + riverbero.

## 4. Ambienti naturali (`AmbienceManager`)

Crossfade tra due player sul bus Ambience (loop OGG):

| Id | File | Uso |
|---|---|---|
| `prato` | `amb_prato.ogg` (24 s) | esterno di giorno, villaggio (con uccellini) |
| `torrente` | `amb_torrente.ogg` (20 s) | vicino al torrente del Playground |
| `grotta` | `amb_grotta.ogg` (20 s) | interno grotta / Domus / Pozzo |
| `notte` | `amb_notte.ogg` (24 s) | di notte al posto di `prato` (grilli, vento, gufi; niente uccellini) |

## 5. Passi (`FootstepManager`)

Pool di 4 player sul bus Footsteps, passo ogni 1,55 m (2,0 m corsa, 1,15 m
accovacciato), atterraggio con +3 dB. Variazione casuale: pitch ±6%,
volume ±1,5 dB, nessuna variante immediatamente ripetuta.

| Superficie | File | Note |
|---|---|---|
| `erba` | `footsteps/footstep_grass_000..004.ogg` | terreno/erba (default) |
| `pietra` | `footsteps/footstep_concrete_000..004.ogg` | rocce, rampe, piattaforme, muri, grotta |
| `legno` | `footsteps/footstep_wood_000..004.ogg` | tronco-ponte, ponte di tavola, banco |
| `terra` | `footsteps/dirt_00..05.ogg` | sentieri/sabbia |

La superficie è letta dal collider del pavimento (`meta "superficie_audio"`,
impostata in `_solid_box` del Playground, su tronco e ponte di tavola) con
raycast di riserva; default `erba`.

## 6. Audio 3D, priorità e limiti

- `AudioManager.play_sfx_3d(id, pos, bus, priority, pitch_jitter, volume_db)`:
  pool fisso di **16 `AudioStreamPlayer3D`** (bus variabile, `max_distance=26`,
  `unit_size=4`, attenuazione inversa).
- **Gestione priorità**: a pool pieno una richiesta con priorità inferiore alla
  voce più bassa viene scartata (`sfx_3d_skipped`), una con priorità uguale o
  superiore ruba la voce più bassa. Priorità: animali 1, oggetti/strumenti 2,
  eventi importanti 3-5.
- **Limiti simultanei**: 6 player UI, 8 player SFX, 16 voci 3D, 4 passi, 2+1
  player musica, 2 player ambiente; nessun nodo creato a runtime per ogni suono.
- **Variazioni controllate**: pool di varianti per id (es. 2-5 file), scelta
  senza ripetizione immediata, pitch ±2-8%, volume ±0,8-1,5 dB.

## 7. Componenti

- **`AnimalAudioComponent`** (`components/audio/animal_audio_component.gd`):
  agganciato automaticamente da `AnimalActor`; emette `animal_pecora`,
  `animal_muflone`, `animal_cinghiale`, `animal_cervo` sul bus Animals ogni
  6-12 s se il giocatore è entro 18 m (2 varianti per animale).
- **`InteractionAudioComponent`** (`components/audio/interaction_audio_component.gd`):
  componente riusabile con `sound_id`, bus, priorità, cooldown e jitter; usato
  da `QuestNPC` (suono dialogo sul bus Voice) e dal bersaglio del Playground
  (`target_hit`), oltre a chiamate dirette di `AudioManager.play_sfx_3d`.

## 8. Agganci a gameplay, UI, missioni

- **UI**: click/back/open/close/confirm/error, libri e pagine, inventario,
  collezione, enciclopedia, pausa, dialoghi (`Ui` e `main_menu.gd`).
- **Inventario/strumenti**: raccolta, equipaggiamento, rilascio, torcia
  (accensione/spegnimento), vaso (riempimento/versamento), corda, arco (tiro),
  martello (3 colpi + riparazione), ascia (legno), cesta (grano), tavola
  (posa ponte), sacca (apertura inventario).
- **Enigmi/mondo**: piastra/cancello, cancello scorrevole, checkpoint,
  braciere (accensione/spegnimento), bersaglio, oggetti osservabili.
- **Missioni e ricompense**: accettazione, progresso obiettivo, completamento,
  capitolo, medaglia, stinger musicale di ricompensa.
- **Impostazioni**: `AudioManager.set_volume(key, 0..1)` aggiorna
  `GameState.settings` e salva (`GameState.save_game()`); il menu principale ha
  8 slider (generale, musica, ambienti, effetti, passi, animali, interfaccia,
  voci). `GameState.load_game()` emette `settings_changed` e AudioManager
  riapplica i volumi. I salvataggi precedenti vengono migrati con i default.

## 9. Asset e licenze

- **94 file OGG** (~2,0 MB): 16 UI, 36 SFX Kenney + 5 SFX sintetizzati, 21
  passi, 5 musiche, 3 ambienti, 8 animali.
- **Kenney CC0**: *Interface Sounds*, *Impact Sounds*, *RPG Audio*; testi
  licenza in `assets/audio/licenses/`.
- **Originali** (`tools/genera_audio.py`, numpy + ffmpeg): musiche, ambienti,
  versi animali, `sfx_fire_ignite/out`, `sfx_water_fill/pour`, `sfx_bow_shot`.
- Dettaglio per file in **`AUDIO_LICENSES.csv`** (nome, autore, URL originale,
  licenza, attribuzione, data 2026-12-22).
- Nessun audio estratto da videogiochi commerciali.

## 10. Compatibilità, prestazioni, memoria

- Tutti i file sono **OGG Vorbis** (supportato da Godot su Windows, Android e
  Web); nessun MP3/WAV pesante.
- **Web**: verificato nelle impostazioni di progetto
  `audio/general/default_playback_type.web = 1` (Stream), quindi gli effetti di
  bus (riverbero) non vengono saltati dalla riproduzione Web Audio "Sample";
  costo: latenza leggermente maggiore. Da validare su browser reale.
- **Memoria**: stream caricati in cache lazy e condivisi; cache svuotata in
  uscita; pool a dimensione fissa (nessuna allocazione per suono); impronta
  audio ~2 MB.
- **Livelli misurati** con `ffmpeg volumedetect` sui file generati: picchi tra
  -1,7 e -6,4 dBFS, nessun clipping; musiche con media -15,9/-18,6 dB, ambienti
  -19/-22,9 dB. I bus applicano ulteriore headroom (slider^2).
- **Nota headless**: con driver audio Dummy, se si esce mentre un OGG è in
  riproduzione Godot stampa `resources still in use at exit` (warning noto,
  exit code 0). Non si verifica come errore bloccante; su dispositivo reale
  l'uscita dal gioco ferma l'audio.
- Non misurata ancora la loudness integrata LUFS su sessione completa né
  testata la riproduzione su browser/telefono reali.

## 11. Verifiche eseguite

- `check_audio_buses.gd`: tutti gli 8 bus presenti, 0 riferimenti sconosciuti.
- `tests/gut/test_audio.gd` (8 test): bus/riverbero, catalogo file, volumi e
  salvataggio, musica dinamica/silenzio/pericolo/stinger, ambienti/passi, audio
  3D priorità/limite, componenti animale/interazione, UI e missioni.
- `test_phase1`: 13 gruppi PASS (include bus audio, catalogo e file campione).
- `test_playground`: `TEST_PLAYGROUND_OK` con audio attivo.
- `tests/gut` totale: **23/23 test passati**.
- Pipeline completa (`pod_verifica.ps1`): import ok, checker 0 errori/1 warning
  su 735 file, 160 script 0 rotti, APK 222,2 MB.

## 12. Sviluppi futuri

- Narrazione audio italiana per NPC/schede (bus Voice già pronto).
- Musica a layer/segmenti sincronizzati su battuta (`AudioStreamInteractive`)
  e dissolvenze su cambi di battuta.
- Riverbero con zone/Area3D per stanze diverse.
- Misura LUFS e test d'ascolto su Web/Android reali.

---

## Aggiornamento 2.2.0 (01/01/2027) - Audio per area, zona e scena

- **Brani**: `mus_menu`, `mus_gallura`, `mus_torres`, `mus_torres_villaggio`, `mus_arborea`, `mus_arborea_villaggio`, `mus_calari`, `mus_calari_villaggio`, `mus_spiaggia`, `mus_pozzo` oltre a `mus_esplorazione`, `mus_villaggio`, `mus_mistero`, `mus_pericolo`, `mus_notte`, `mus_ricompensa`.
- **Ambienti**: `amb_mare`, `amb_vento`, `amb_bosco`, `amb_villaggio`, `amb_pozzo` oltre a `amb_prato`, `amb_torrente`, `amb_grotta`, `amb_notte`.
- **Stati musica** (`AudioManager._calcola_stato_musica`): pericolo/energia bassa -> `pericolo`; menu -> `menu`; interni -> `pozzo` (Pozzo Sacro Cristina) o `mistero` (domus/nuraghe/grotta); notte -> `notte`; di giorno `villaggio` -> tema villaggio dell'area (`villaggio` per Gallura, `torres_villaggio`, `arborea_villaggio`, `calari_villaggio`); `spiaggia`/`costa` -> `spiaggia`; `montagna`/`foresta`/`bosco`/`torrente`/`esplorazione` -> tema dell'area (`gallura`, `torres`, `arborea`, `calari`); `nuraghe`/`mistero`/`pozzo` esterno -> `mistero`.
- **Regia nel mondo**: `worlds/shared/audio_zone_director.gd` (gruppo `audio_zone_director`) aggiorna ogni 0,35 s `AudioManager.set_area`, `set_zone` e `set_ambience` in base alla posizione del giocatore. Zone per area:
  - Gallura: villaggio, foresta, montagna (Monte Pulchiana), spiaggia, nuraghe (monumenti isolati);
  - Torres: villaggio, montagna, nuraghe, esplorazione;
  - Arborea: villaggio, montagna (due montagne), foresta, nuraghe;
  - Calari: villaggio (insediamento e borgo), montagna, foresta, pozzo (Pozzo Sacro Cristina), nuraghe, esplorazione.
  - Interni: il player chiama `AudioManager.set_interno(true, "pozzo"|"mistero"|"grotta")` e `set_interno(false)` all'uscita; l'ambiente esterno viene ripristinato da `_ambiente_desiderato()`.
- **Rumori ambientali**: `AudioManager.play_rumore_ambiente(zona)` sceglie un IDs da `AudioBank.rumori_zona(zona)` e lo riproduce in 3D attorno al giocatore ogni 4,5-9,5 s (disattivato in menu, `silenzio` e Prestazioni Web). Pool per zona in `AudioBank.RUMORI_ZONA` (villaggio, foresta/bosco, montagna, spiaggia, nuraghe/mistero/pozzo, torrente, esplorazione, playground).
- **Suoni Kenney aggiuntivi**: 332 OGG CC0 in `assets/audio/kenney/{impacts,ui,notifications,rpg}/` con licenze in `AUDIO_LICENSES.csv`; `AudioBank.UI_FILES`/`SFX_FILES` ampliati con varianti (click, open/close/back/select/error/confirm, rollover, scroll, switch, tick, question, coins, creack, metalPot, doorOpen/Close, bell, impact, ecc.).
- **Test**: `test_phase1` verifica esistenza di tutti i file AudioBank, musiche per stato, ambienti, rumori per zona, `AudioZoneDirector.zona_per_posizione`/`ambiente_per_zona` e transizioni di stato di `AudioManager`; GUT `test_audio` aggiornato ai nuovi stati interni (`mistero`/`pozzo`).
---

## Aggiornamento 2.2.3 (01/01/2027) - Pioggia e audio della pioggia

- Nuovi file generati da `tools/genera_audio.py`: `assets/audio/ambience/amb_pioggia.ogg` (pioggia con gocce e tuoni lontani, 24 s loop) e `assets/audio/music/mus_pioggia.ogg` (28 s loop malinconico in minore).
- `AudioBank`: aggiunti `"pioggia"` in `MUSIC_FILES` e `AMBIENCE_FILES`.
- `AudioManager`: `set_pioggia(true/false)` e `is_pioggia()`; con pioggia attiva `_calcola_stato_musica()` restituisce `"pioggia"` (dopo pericolo/menu) e `_ambiente_desiderato()` restituisce `"pioggia"` all'aperto, mentre negli interni resta l'ambiente interno (pozzo/grotta).
- `worlds/shared/pioggia.gd`: dopo 780 s di gioco, se e' giorno (ora 6-20 e non notte), avvia 60 s di pioggia con CPUParticles3D; danno 5% energia ogni 5 s allo scoperto tramite `Ui.danneggia_energia(5.0)`, esposizione azzerata quando il player e' dentro un riparo (`limite_camera_domus`, `limite_camera_pozzo`, `interno_ambienti`, `riparo_pioggia`). Aggiunti `contiene_player` a `lotto_capanna.gd` e gruppo `riparo_pioggia` a `casa_pastore_interno.gd`.