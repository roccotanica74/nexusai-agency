# ROADMAP — HistoriaKids: Historical Online Adventure

Aggiornata al 22/12/2026. Lo stato riflette il codice e i test reali, non solo
gli obiettivi.

## Fasi e stato

| Fase | Contenuto | Stato |
|---|---|---|
| 1 | Audit del progetto, versione Godot 4.8, catalogo scene/script/modelli, checkpoint Git (`checkpoint-pre-historia-online-adventure-2026-12-21`), audit `docs/AUDIT-2026-12-21.md` | **Completata** |
| 2 | Movimento e azione: InputMap, camminata/corsa/salto con coyote/buffer, step-up, accovacciamento, rampa, camera, fallback checkpoint, scena Playground | **Implementata (primo milestone)**; arrampicata completa e animazioni dedicate da finire |
| 3 | Interazione e fisica: componenti universali, Proprietà dichiarative, trasporto, spinta/trascinamento, galleggiamento, torcia, braciere, torrente a due soluzioni, piastra/cancello, obiettivo | **Implementata (primo milestone)**; composizione di oggetti e altri enigmi da estendere |
| 4 | Strumenti e inventario: inventario visuale, sacca, Corda, Martello, Ascia, Vaso, Cesta, Tavola, Arco | **Completata (prototipo)**: 9 strumenti con GLB e icone, inventario, equipaggiamento, uso contestuale con R per tutti (Torcia, Vaso, Corda, Arco, Martello, Ascia, Cesta, Tavola, Sacca); animazioni dedicate carry/push/crouch opzionali |
| 5 | Enigmi: Puzzle Manager, contrappesi, attivatori, oggetti da posizionare, reset | **Parziale**: WeightTrigger/PressurePlate/DoorController/PuzzleManager/ObjectSocket/TargetComponent/PlankBridgeSlot operativi e testati; mancano SequenceTrigger, MovableObstacle generico e ObjectSocket multi-oggetto |
| 6 | Missioni, dialoghi, NPC interattivi, obiettivi, ricompense, salvataggi | **Avanzata**: Quest Manager data-driven, 10 QuestNPC, dialoghi con accettazione, missione principale e 6 missioni secondarie (250 XP ciascuna), animali che reagiscono all'avvicinamento; mancano NavigationAgent3D, routine quotidiane e dialoghi a scelte multiple |
| 7 | Progressione ed enciclopedia: XP, livelli, medaglie, reperti, schede, sblocco | **Parziale/avanzata**: XP/livelli/premi unici, 7 medaglie (incluso Custode della sorgente), capitolo 1 (+1000 XP), pausa con riepilogo missioni/risorse, enciclopedia progressiva con schede bloccate/sbloccate, salvataggio v5; mancano schede ricche con foto/modello 3D ruotabile e altre medaglie/capitoli |
| 8 | Vertical slice *Il mistero del nuraghe* (15-20 minuti) | **Non iniziata**; il Playground fornisce torrente, torcia, grotta nord, enigma, missione narrativa della sorgente con stati, tracker HUD e ritorno al Capotribu |
| 9 | Espansione single player: nuove missioni, monumenti, animali, eventi, zone, campagna | **Pianificata** |
| 10 | Backend online Nakama: registrazione, autenticazione, profili, classifiche, salvataggi online | **Pianificata** (vincolo: non prima dell'approvazione della slice single player) |
| 11 | Social Hub condiviso: 20 giocatori/istanza, presenza, comunicazione protetta, gruppi | **Pianificata** |
| 12 | Multiplayer cooperativo 2-4, sincronizzazione fisica, riconnessione, validazione server, test di carico | **Pianificata** |

## Sistema audio (trasversale) — **Completato**

- `AudioManager` autoload, 8 bus, `MusicManager` crossfade (esplorazione,
  villaggio, mistero, pericolo, nessuna, ricompensa), `AmbienceManager`
  (prato/torrente/grotta), `FootstepManager` (erba/pietra/legno/terra),
  `AnimalAudioComponent`, `InteractionAudioComponent`, audio 3D con priorità e
  limite (16 voci), riverbero interni, 8 slider salvati.
- 94 file OGG (~2 MB): Kenney CC0 + audio originali generati; licenze in
  `AUDIO_LICENSES.csv`, documentazione in `docs/AUDIO_SYSTEM.md`.
- Verifica: 23/23 test Gut, `test_phase1` 13 gruppi, `test_playground` OK,
  bus check 8/8 bus, APK 222,2 MB.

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

1. **Vertical slice "Il mistero del nuraghe" (Fase 8, domani)**: collegare
   Playground e villaggio, interno del nuraghe monotorre, sequenza di 15-20
   minuti, test manuale con bambini 7-10 anni.
2. **Rifiniture Fase 6**: dialoghi a scelte brevi, NavigationAgent3D e routine
   quotidiane degli NPC, missione del bronzista, salvataggio checkpoint su file.
3. **Rifiniture Fase 4/7**: animazioni dedicate carry/push/crouch, schede
   enciclopediche con foto/modello 3D ruotabile e fonti, altre medaglie/capitoli.
4. **Asset grafici**: ottimizzare Cesta (110k tris) e frammenti della zappa del
   Contadino; eventualmente generare gli ultimi personaggi di riferimento
   (Custode, Navigatore, Artigiano, Madre+bambino) se servono alla slice.
5. **Controller**: arrampicata su `ClimbableComponent`, animali con stati
   salvataggio/segui.
6. Solo dopo approvazione: backend Nakama (Fase 10+).

## Debito tecnico noto

- `worlds/village/*.gd` sono script lunghi e procedurali: non vanno riscritti
  in blocco; i nuovi sistemi stanno in `systems/`.
- Export Windows non ancora configurato; Web non testato su browser reale.
- Audio narrato e foto originali dei reperti mancanti.
- Salvataggio v2 non include ancora lo stato fisico degli oggetti del mondo.
