# MULTIPLAYER_ARCHITECTURE — Predisposizione futura

**Stato**: nessuna funzionalità multiplayer è implementata o installata. Il
single player funziona completamente offline. Questo documento fissa i vincoli
e le scelte già rispettate nel codice per non dover riscrivere i sistemi nelle
fasi 10-12. Non iniziare Social Hub o multiplayer prima dell'approvazione della
vertical slice single player.

## 1. Architettura di riferimento

- **Godot 4.x** client (richiesta: funzionare su Windows, Web, Android).
- **Nakama** come backend (autenticazione, account, profili, classifiche,
  salvataggi online, gruppi, presenza, comunicazione moderata, matchmaking,
  sessioni) + **PostgreSQL** per la persistenza + **Docker** per
  l'infrastruttura.
- Riferimenti da valutare (licenze/compatibilità/manutenzione da verificare
  prima di adottarli, nessuna dipendenza aggiunta ora):
  - https://github.com/heroiclabs/nakama
  - https://github.com/heroiclabs/nakama-godot
  - https://github.com/heroiclabs/nakama-godot-demo
  - https://github.com/CodingQuests/godot-multiplayer-starter
  - https://github.com/Jableeto/multiplayer-framework
  - https://heroiclabs.com/docs/
- Le demo Godot 3 sono solo riferimento, non vanno importate.
- Per il Web usare un trasporto compatibile col browser (WebSocket).
- Valutare in seguito un processo **Godot Headless** come simulazione
  autoritativa del mondo 3D e della fisica.

## 2. Cosa è già predisposto nel codice

| Requisito | Implementazione attuale |
|---|---|
| Identificativi univoci oggetti | `InteractiveObjectData.id` (es. `pg_tronco`, `pg_pietra`) |
| Identificativi enigmi/checkpoint/contenuti | `PuzzleManager.puzzle_id`, `CheckpointComponent.checkpoint_id`, `EducationalContent.id`, tool id in `ToolCatalog` |
| Missioni e obiettivi | `QuestData.id`, `QuestObjective.id/type/target_id`, progresso serializzabile in `GameState.quest_progress` |
| Personaggi/NPC | `QuestNPC.npc_id`, dialoghi e missioni da risorse `.tres` |
| Proprietà dichiarative | `InteractiveObjectData` (Resource) separata da presentazione e scena |
| Stato serializzabile | `GameState` con campi tipizzati e `save_game()/load_game()` versione 2 |
| Separazione logica/UI | `systems/` senza dipendenze dalla UI salvo toast/schede; player e UI separati |
| Eventi | segnali Godot (`state_changed`, `object_placed`, `puzzle_solved`, `checkpoint_reached`, `goal_completed`, `progression_changed`) |
| Fisica locale | `CharacterBody3D` + `RigidBody3D` + `Area3D`; stati di prop e socket espliciti |

## 3. Gap da colmare prima del multiplayer

1. **Separazione input/simulazione**: oggi `PlayerController` legge `Input` e
   `Ui` direttamente; in futuro input → comandi (`MoveCommand`, `InteractCommand`,
   `DropCommand`) applicati da una simulazione locale o dal server.
2. **Stato fisico replicabile**: posa/velocità del tronco e della pietra non
   sono ancora salvate in `GameState`; serve uno snapshot serializzabile per
   `InteractiveProp` (id, transform, velocity, socket/carried owner).
3. **Autorità sugli oggetti**: stabilire chi possiede pietra, tronco, cancello
   (server headless o host) e come validare trasporto/spinta/piastra.
4. **Missioni individuali vs condivise**: stato quest per giocatore e stato
   mondo condiviso; ricompense individuali.
5. **Riconnessione e sincronizzazione**: riconciliazione stato locale/server,
   checkpoint, puzzle già risolti, oggetti in mano.
6. **Persistenza indipendente dall'interfaccia**: salvataggio server-side via
   Nakama storage; i salvataggi locali restano per offline/ospite.

## 4. Sicurezza e protezione dei bambini (vincolante)

La componente online è pensata per minorenni:

- nickname senza dati personali, controlli genitoriali, segnalazione e blocco,
  moderazione, visibilità configurabile, gestione sicura account, rispetto delle
  normative applicabili (es. GDPR, COPPA) prima della pubblicazione;
- **nessuna chat privata, chat vocale o comunicazione libera non moderata**:
  solo frasi predefinite, emoticon e inviti alle missioni;
- classifiche con partecipazione facoltativa;
- nessuna monetizzazione manipolativa, loot box o penalizzazione per assenza.

## 5. Obiettivi futuri

- Social Hub: villaggio condiviso, profilo, scelta personaggio, presenza,
  classifica, bacheca missioni, gruppi, inviti; obiettivo iniziale 20 giocatori
  per istanza da validare con test di carico.
- Missioni cooperative 2-4 giocatori; ogni missione principale resta
  completabile in single player.
- Sessioni, sincronizzazione fisica, ricompense individuali, riconnessione,
  validazione lato server, test di carico (Fase 12).
