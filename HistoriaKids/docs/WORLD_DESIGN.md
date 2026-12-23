# WORLD_DESIGN — Mondo nuragico e zone

## 1. Stato del mondo esistente

Il mondo attuale è costruito proceduralmente in `worlds/village/` ed è
visitabile in `village_demo.tscn`:

- **Villaggio nuragico centrale** con capanne, capanna delle riunioni, laboratorio
  del bronzista (capanna visitabile con fabbro animato), sacerdote educativo,
  falò, cielo dinamico con ciclo giorno/notte, uccelli/aquile.
- **Nuraghi**: monotorre (`Nuraghe_v01`, `Nuraghe2_v01`, `Nuraghe12_v01`),
  complessi `SantuAntine_v01` e `Losa_v01`.
- **Luoghi di culto**: `PozzoSantaCristina_v01` con interno visitabile
  (scala, tholos, vasca, acqua animata) e `PozzoTempiesu_v01`.
- **Monumenti funerari**: `TombaGiganti_v01`, `TombaGiganti2_v01`, tre Domus de
  Janas (`DomusNuragica`, `DomusDelleFate`, `DomusNecropoli`) con due interni
  visitabili (prima e seconda tomba) e ingresso/uscita strisciando.
- **Monte Pulchiana** con sentiero visitabile, domus, vegetazione fitta.
- **Area costiera**: spiaggia, mare, scogliere, lagune, fenicotteri.
- **Ambiente esteso**: montagne al perimetro, fiumi, due ponti pedonali senza
  alberi sopra.
- **Nuovo Gameplay Playground** (`worlds/nuragic_age/`): area di test isolata e
  modulare, non ancora collegata al villaggio, con villaggio NPC, banco
  strumenti, animali, bersaglio e oggetti osservabili.

## 2. Zone previste dal documento di design

| Zona | Contenuto previsto | Stato |
|---|---|---|
| 01 Villaggio nuragico centrale | Hub sociale, capotribù, missioni, Bacheca | Base 3D presente; quest/NPC/social **[PIANIFICATO]** |
| 02 Area agricola e pastorale | Campi, greggi, pastore, animali dispersi | **[PIANIFICATO]** |
| 03 Bosco e paesaggio naturale | Sentieri, orientamento, risorse legno | Bosco/sentiero esistenti; missioni **[PIANIFICATO]** |
| 04 Nuraghe monotorre | Esplorazione interna camera a tholos, scala, terrazza con panorama, torcia | **Interno visitabile completo** (`NuragheInterno_v01.glb` + `NuragheTerrazza_v01.glb`) |
| 05 Complessi nuragici | Santu Antine (4 camere, 3 corridoi, scale, terrazza) / Losa (2 camere, scala, terrazza) | **Interni visitabili completi** (23/12/2026) |
| 06 Area religiosa e sorgenti | Pozzi sacri Santa Cristina e Su Tempiesu | Santa Cristina esterno + interno; Su Tempiesu esterno |
| 07 Monumenti funerari | Tombe dei giganti, Domus de Janas | Esterni + 2 interni visitabili |
| 08 Area costiera | Spiaggia, mare, lagune, animali | Presente |
| 09 Ambienti prenuragici | Viaggio nel tempo, abitazioni prenuragiche | **[PIANIFICATO]** (nessun GLB dedicato) |

Ogni zona, a regime, dovrà avere: punto di interesse principale, percorsi
alternativi, oggetti interattivi, una missione/obiettivo, una scoperta educativa
e una ricompensa. Il Playground è il modello di riferimento per questa struttura.

## 3. Principi di level design

- **Triangle design**: landmark visibili da lontano (nuraghe, torre, luce
  dell'obiettivo, fumo/braciere) per orientare senza frecce.
- **Percorsi alternativi leggibili**: nel Playground il torrente è un taglio
  netto nel terreno; a ovest le pietre chiare, al centro il tronco, a est la
  rampa come varietà verticale.
- **Zona aperta + zona compressa**: prato aperto → sponda stretta del torrente →
  corridoio del cancello → area obiettivo; grotta come ambiente chiuso da
  illuminare.
- **Dislivelli come gameplay**: rampa e piattaforma, gradino basso, banchine
  del torrente, buco nel letto del fiume.
- **Feedback ambientale**: piastra che cambia colore, cancello che scorre,
  braciere che si accende, colonna luminosa dell'obiettivo, HUD con XP.

## 4. Playground: scheda tecnica

- File scena: `res://worlds/nuragic_age/gameplay_playground.tscn`.
- Costruzione: `_ready()` di `gameplay_playground.gd`; ambiente con cielo
  procedurale, sole direzionale con ombre, nebbia leggera.
- Terreno: tre solidi scatolari (sponda sud, sponda nord, letto torrente) con
  texture erba/roccia esistenti; muri perimetrali alti 2.4 m.
- Acqua: `PlaneMesh` 2.4×32 con `worlds/village/fiume.gdshader`, quota -0.42.
- Rocce: 6 GLB esistenti (`Boulder_v01`, `Sasso_v01`) con collider cilindrico.
- Nuraghe lontano: `Nuraghe_v01.glb` oltre il muro nord, solo visivo.
- Grotta: volume interno 4×4×2.8 m, porta 1.2×2.05 m, tetto e muri spessi;
  braciere e stele all'interno.
- Enigma: piastra a (2.2,-6.8), muro/cancello a z=-9, obiettivo a (0,-13.5).
- Checkpoint: iniziale allo spawn; `CheckpointSpondaNord` a z=-3.2.
- **Angolo del villaggio** (lato sud, z 13-15): banco strumenti a (-2.9,10.3),
  Capotribù a (-2.4,8.4), Pastore (-7.8,12.4), Contadino (7.0,13.8), Artigiana
  (-5.0,13.8), Pellegrino (1.6,15.1), Arciere (8.8,13.6), Tessitrice
  (-8.8,14.4), più Sacerdotessa, Suonatore e Donna offerente; oggetti
  osservabili (ciotola, fascio di grano, fuso, bronzetto) e bersaglio a
  (4.5,14.6).
- **Fauna**: pecora (8.4,7.2), muflone (9.4,9.2), cinghiale (-6.8,1.6), cervo
  (9.6,-4.9), con vagabondaggio attorno al punto di origine e notifica quando
  il giocatore si avvicina.
- **Attività 6B**: ceppo di legna (Ascia) a (-4.2,12.4), covone di grano
  (Cesta) a (8.2,12.6), staccionata rotta (Martello) a (7.6,9.8), punto per il
  ponte di Tavola sul torrente a (4.8,-1.0); 6 missioni secondarie affidate
  dagli NPC del villaggio.
- **Nota storica**: la grotta, la stele dipinta, la piastra a pressione, il
  cancello, il bersaglio e gli oggetti di scena sono elementi di gameplay
  inventati o stilizzati per il prototipo, non caratteristiche archeologiche
  documentate. Le schede mostrate al giocatore lo dichiarano esplicitamente.

## 5. Prossimi passi di world design

1. Collegare il Playground al villaggio come area raggiungibile (portale o
   sentiero) e aggiungere un obiettivo narrativo del capotribù.
2. ~~Costruire il **nuraghe monotorre visitabile** (interno a tholos, scala e terrazza con panorama)~~ **Fatto** (23/12/2026): camera a tholos con lastre, portale, finestrino, nicchie con panche, scala in pietra senza corridoi e terrazza sommitale con parapetto merlato e panorama. I corridoi restano per un nuraghe successivo.
   - **Undicesima revisione (23/12/2026)**: ingresso di Santu Antine e Losa spostato sulla porta reale del modello (Santu Antine sul bastione sinistro verso la capanna del Capotribu); prima camera di Santu Antine con pietre rosso ocra e 6 spirali neolitiche bianche. Nuovo contadino con zappa davanti alla casa del pastore; "Aiuto contadino" in piazza a (9, 0, 9); capanna del Capotribu senza colonna/fiamma gialla sul tetto e con fumo piu' visibile.
   - **Dodicesima revisione (23/12/2026)**: Santu Antine con piano terra (camera1) collegato da scala al primo piano (camera2) e da due corridoi al cortile all'aperto (zona `Zona_cortile` dedicata, muri in pietra con merli e due portali); primo piano solo camera2 con scala al secondo piano (camera3); secondo piano solo camera3 con scala alla terrazza. Casa del pastore con due tavoli e cibo, tessitrice al telaio, giaciglio per dormire, 5 vasi nell'angolo; pecore del cortile nascoste di notte. Nelle zone lontane da nuraghi e case erba secca alta giallina e cespugli/arbusti.
3. Trasformare il torrente del Playground in un ostacolo del mondo principale
   (zona 03/04) con gli stessi componenti.
4. Definire le zone 02, 05, 09 con almeno una missione e una scoperta ciascuna.
5. Aggiungere animali selvatici non violenti (avvistamento, salvataggio) e
   eventi meteorologici.
