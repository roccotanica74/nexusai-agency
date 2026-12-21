# ROADMAP — HistoriaKids: Historical Online Adventure

Aggiornata al 21/12/2026. Lo stato riflette il codice e i test reali, non solo
gli obiettivi.

## Fasi e stato

| Fase | Contenuto | Stato |
|---|---|---|
| 1 | Audit del progetto, versione Godot 4.8, catalogo scene/script/modelli, checkpoint Git (`checkpoint-pre-historia-online-adventure-2026-12-21`), audit `docs/AUDIT-2026-12-21.md` | **Completata** |
| 2 | Movimento e azione: InputMap, camminata/corsa/salto con coyote/buffer, step-up, accovacciamento, rampa, camera, fallback checkpoint, scena Playground | **Implementata (primo milestone)**; arrampicata completa e animazioni dedicate da finire |
| 3 | Interazione e fisica: componenti universali, Proprietà dichiarative, trasporto, spinta/trascinamento, galleggiamento, torcia, braciere, torrente a due soluzioni, piastra/cancello, obiettivo | **Implementata (primo milestone)**; composizione di oggetti e altri enigmi da estendere |
| 4 | Strumenti e inventario: inventario visuale, sacca, Corda, Martello, Ascia, Vaso, Cesta, Tavola, Arco | **Parziale**: Torcia operativa, catalogo strumenti definito, manca UI inventario e strumenti giocabili |
| 5 | Enigmi: Puzzle Manager, contrappesi, attivatori, oggetti da posizionare, reset | **Parziale**: WeightTrigger/PressurePlate/DoorController/PuzzleManager/ObjectSocket operativi e testati; mancano TargetTrigger, SequenceTrigger, MovableObstacle generico |
| 6 | Missioni, dialoghi, NPC interattivi, obiettivi, ricompense, salvataggi | **Non iniziata** (Fase 1 ha solo NPC educativi/schede) |
| 7 | Progressione ed enciclopedia: XP, livelli, medaglie, reperti, schede, sblocco | **Parziale**: XP/livello/premi unici/salvataggio operativi; medaglie, capitoli e schede ricche da fare |
| 8 | Vertical slice *Il mistero del nuraghe* (15-20 minuti) | **Non iniziata**; il Playground fornisce torrente, torcia, grotta, enigma e obiettivo di base |
| 9 | Espansione single player: nuove missioni, monumenti, animali, eventi, zone, campagna | **Pianificata** |
| 10 | Backend online Nakama: registrazione, autenticazione, profili, classifiche, salvataggi online | **Pianificata** (vincolo: non prima dell'approvazione della slice single player) |
| 11 | Social Hub condiviso: 20 giocatori/istanza, presenza, comunicazione protetta, gruppi | **Pianificata** |
| 12 | Multiplayer cooperativo 2-4, sincronizzazione fisica, riconnessione, validazione server, test di carico | **Pianificata** |

## Primo milestone — esito

Tutti i criteri di accettazione risultano soddisfatti e verificati con test
automatici + screenshot + APK (dettaglio in `GAMEPLAY_SYSTEMS.md` §7 e
`TEST_PLAN.md`):

- avvio senza errori bloccanti, Luca e Sofia utilizzabili;
- movimento fluido, telecamera terza persona, corsa, salto;
- interazione con oggetti fisici, raccolta/trasporto, spinta/trascinamento;
- ostacolo superabile in due modi (torrente: pietre o tronco-ponte);
- ambiente interno attraversabile (grotta del Playground; restano gli interni
  Domus/Pozzo esistenti);
- enigma semplice completabile e resettabile;
- codice documentato e predisposto per estensioni.

## Prossime attività consigliate (in ordine)

1. **Inventario e strumenti (Fase 4)**: UI semplice per oggetti/strumenti,
   sacca, uso contestuale di Corda/Tavola/Ascia sul tronco e sugli ostacoli.
2. **Quest e dialoghi (Fase 6)**: `QuestManager` basato su risorse `.tres`,
   dialogo a scelte brevi, capotribù nel villaggio, prima missione "Attraversa
   il torrente e accendi il braciere".
3. **Collegare Playground e villaggio** con un sentiero/portale e un
   obiettivo narrativo; riusare lo stesso sistema per il nuraghe visitabile.
4. **Completare il controller**: arrampicata su `ClimbableComponent`,
   animazioni/stati carry/push/crouch, checkpoint salvati su file.
5. **Vertical slice (Fase 8)** e test manuale con bambini 7-10 anni.
6. Solo dopo approvazione: backend Nakama (Fase 10+).

## Debito tecnico noto

- `worlds/village/*.gd` sono script lunghi e procedurali: non vanno riscritti
  in blocco; i nuovi sistemi stanno in `systems/`.
- Export Windows non ancora configurato; Web non testato su browser reale.
- Audio narrato e foto originali dei reperti mancanti.
- Salvataggio v2 non include ancora lo stato fisico degli oggetti del mondo.
