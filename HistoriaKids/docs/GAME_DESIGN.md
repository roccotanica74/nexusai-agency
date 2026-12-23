# GAME_DESIGN — HistoriaKids: I Piccoli Esploratori del Tempo

> Documento di game design allineato allo stato reale del progetto al 21/12/2026.
> Le parti marcate **[PIANIFICATO]** non sono ancora implementate e non vanno
> presentate come funzionalità esistenti. Progetto: *Il segreto dei Nuraghi*,
> primo episodio della serie *I Piccoli Esploratori del Tempo*.

## 1. Visione

**Genere**: Historical Online Adventure in terza persona.
**Pubblico**: bambini 7-10 anni, interessante anche per ragazzi e adulti.
**Piattaforme attuali**: Android (APK di verifica), Web (preset presente),
Windows (da aggiungere ai preset). Renderer: **GL Compatibility** di Godot 4.8.

Il gioco non è un museo virtuale: la storia si impara **esplorando, agendo e
risolvendo problemi**. Il mondo nuragico è un luogo di avventura con regole
sistemiche semplici e riutilizzabili:

- il legno galleggia e può diventare un ponte;
- le pietre pesanti attivano meccanismi e si possono trasportare;
- il fuoco (torcia) illumina e accende bracieri;
- il peso, l'acqua e i dislivelli cambiano le possibilità di movimento.

Nessun combattimento violento obbligatorio, nessuna monetizzazione manipolativa,
nessun loot box, nessuna penalizzazione per l'assenza.

## 2. Principi guida

1. **Esplorazione guidata dalla curiosità**: landmark visivi (nuraghi, torri,
   grotte, fiumi, ponti, luci) invece di frecce continue.
2. **Un problema, molte soluzioni**: nel Gameplay Playground il torrente si
   supera con le pietre di passaggio oppure spingendo il tronco fino a farne un
   ponte; la piastra a pressione accetta qualsiasi oggetto fisico abbastanza
   pesante (pietra o tronco).
3. **Gameplay moltiplicativo**: un solo componente `InteractiveProp` guidato da
   risorse `InteractiveObjectData` descrive tronco, pietra e oggetti futuri.
4. **Il paesaggio è gameplay**: dislivelli, rampa, gradino, torrente, grotta
   attraversabile, rocce e barriere.
5. **Apprendimento attraverso l'azione**: la grotta contiene una stele
   osservabile che apre una scheda; il braciere richiede la torcia.
6. **Fallire senza punizione**: caduta nel torrente → ritorno immediato
   all'ultimo checkpoint, nessuna perdita di progressi.

## 3. Loop di gioco

1. Osservare il paesaggio e scegliere un punto di interesse.
2. Muoversi (camminata, corsa, salto, passo su piccoli ostacoli, accovacciamento).
3. Interagire con oggetti fisici (raccogliere, trasportare, spingere, tirare).
4. Usare strumenti (nel prototipo: Torcia) per sbloccare luci e interazioni.
5. Risolvere un enigma ambientale (piastra a pressione → cancello → obiettivo).
6. Scoprire contenuti educativi e guadagnare XP locale.
7. **[PIANIFICATO]** missioni, dialoghi, enciclopedia progressiva, capitoli e
   vertical slice *Il mistero del nuraghe*.

## 4. Stato attuale del prototipo

### Implementato e verificato

- Villaggio nuragico, nuraghi (Santu Antine, Losa, monotorre, Nuraghe 12),
  capanne, capanna visitabile, laboratorio del bronzista, pozzo interno Santa
  Cristina, pozzo Su Tempiesu, tombe dei giganti, 3 Domus de Janas con interni
  visitabili (prima e seconda tomba), sentiero, spiaggia, mare, lagune,
  fenicotteri, vegetazione, cielo dinamico e ciclo giorno/notte.
- **PlayerController** con camminata, corsa, salto (coyote time + buffer),
  piccolo scalino automatico, accovacciamento, telecamera terza persona con
  SpringArm e collisioni, crawling/prima persona negli interni.
- **Sistema di interazione universale** con componenti riusabili e proprietà
  dichiarative.
- **Trasporto, spinta, trascinamento, galleggiamento**.
- **Inventario e strumenti**: 9 strumenti con modelli GLB e icone UI
  (torcia, corda, martello, ascia, vaso, cesta, tavola, arco, sacca),
  pannello inventario (`I` / pulsante STRUMENTI / menu pausa), equipaggiamento
  visuale sul personaggio. Uso contestuale operativo con `R` per **tutti**:
  Torcia (luce/bracieri), Vaso (acqua/spegne il fuoco), Corda (portata presa),
  Arco (bersaglio), Martello (ripara staccionata), Ascia (legna), Cesta (grano),
  Tavola (ponte sul torrente), Sacca (apre l'inventario).
- **Enigma ambientale** con piastra a pressione, cancello, reset e stato
  persistente.
- **Animali ambientali**: pecora, muflone, cinghiale e cervo nel Playground,
  con vagabondaggio dolce e reazione al giocatore.
- **NPC e missioni (Fase 6 avanzata)**: 10 personaggi (5 riggati/animati,
  5 statici) che salutano quando il giocatore si avvicina; Quest Manager
  data-driven con missione principale *La prova del capotribù – Il mistero
  della sorgente perduta* (macchina a stati, tracker HUD con un obiettivo alla
  volta, suggerimenti progressivi, +500 XP, capitolo +1000 XP, +100 XP
  scoperta, distintivo Custode della sorgente) e 6 missioni secondarie da
  250 XP; animali realistici che reagiscono all'avvicinamento; progressione con
  7 medaglie, pannello pausa con missioni/risorse ed enciclopedia progressiva.
  Dettagli in `docs/MISSIONE_SORGENTE.md`.
- **Oggetti di scena e missione** procedurali: bersaglio per l'arco, ciotola
  di offerta, fascio di grano, fuso con lana, bronzetto stilizzato.
- **Sistema audio**: 94 file OGG (~2 MB) con bus dedicati, musica dinamica
  (esplorazione, villaggio, mistero, pericolo, ricompensa, silenzio), ambienti
  naturali, passi per superficie, versi animali 3D, suoni UI/missioni/strumenti,
  riverbero negli interni, priorità e limiti di voci, impostazioni audio
  salvate (8 slider). Dettagli in `docs/AUDIO_SYSTEM.md` e `AUDIO_LICENSES.csv`.
- **Gameplay Playground** completo dei requisiti del primo milestone e arricchito:
  terreno pianeggiante, rocce, rampa, piattaforma, gradino, torrente, tronco
  spostabile, pietra trasportabile, torcia, grotta attraversabile, piastra a
  pressione, obiettivo con due percorsi alternativi, banco strumenti, villaggio
  con NPC e animali.

### Parzialmente implementato / predisposto

- `ClimbableComponent`: dati e gruppo esposti, arrampicata non ancora collegata
  al controller.
- Enciclopedia: pannello esistente con 4 contenuti; lo sblocco progressivo e le
  schede complete con foto/modello 3D ruotabile sono **[PIANIFICATO]**.
- Progressione: XP e livelli locali funzionanti con punteggi centralizzati;
  medaglie, strumenti sbloccabili e capitoli sono **[PIANIFICATO]**.

### Non ancora implementato

- Uso contestuale dedicato per Martello, Ascia, Cesta, Tavola e Sacca (sono
  già raccoglibili/equipaggiabili con modello e icona, ma l'uso in R e' generico).
- Missioni secondarie complete, NPC con NavigationAgent3D e routine quotidiane,
  animali interattivi (salvataggio/segui).
- Vertical slice *Il mistero del nuraghe* (15-20 minuti).
- Backend Nakama, PostgreSQL, Docker, Social Hub, multiplayer cooperativo.

## 5. Vertical slice futura: *Il mistero del nuraghe*

Sequenza narrativa prevista (per ora solo progettata):

1. Luca o Sofia arrivano nel villaggio e incontrano il capotribù.
2. Ricevono una missione e individuano un nuraghe in lontananza.
3. Attraversano un percorso roccioso.
4. Superano un torrente con soluzioni alternative.
5. Entrano nel nuraghe e usano una torcia per esplorare camera e nicchie.
6. Risolvono un enigma ambientale, recuperano un oggetto di missione.
7. Tornano al villaggio: XP, ricompensa e scheda enciclopedica.

Il Gameplay Playground attuale è la base tecnica di questa slice: contiene già
il torrente a soluzioni multiple, la torcia, la grotta, l'enigma e l'obiettivo.

## 6. Identità e riferimenti

I principi di **multiplicative/systemic gameplay, environmental puzzles,
triangle design, player agency ed environmental storytelling** sono studiati
come riferimenti di design (GDC 2017, *Breaking Conventions with The Legend of
Zelda: Breath of the Wild*) senza copiare personaggi, asset, interfacce o
contenuti proprietari. Il futuro Social Hub prende da Roblox l'idea di spazio
sociale condiviso, non il modello grafico.

## 7. Controlli attuali

| Azione | Tastiera | Gamepad | Touch |
|---|---|---|---|
| Muoversi | WASD / frecce | stick sinistro | D-pad a schermo |
| Correre | Shift | RB | — |
| Saltare | Spazio | A | pulsante SALTA |
| Interagire / raccogliere / afferrare | E | X | pulsante PARLA/INTERAGISCI |
| Accovacciarsi (toggle) | Ctrl / C | B | — |
| Lasciare l'oggetto | G / Q (oppure E senza bersaglio) | Y | — |
| Torcia accesa/spenta | F | LB | — |
| Usa strumento equipaggiato (vaso, corda, arco...) | R | D-pad su | — |
| Apri/chiudi inventario e strumenti | I / Tab | Back | pulsante STRUMENTI |
| Ruotare telecamera | mouse | — | trascinamento schermo |

Le azioni sono registrate in `InputMap` da `core/input/input_actions.gd`
(`physical_keycode` per compatibilità con layout non QWERTY).

### Aggiornamento 22/12/2026 - Missione 1 nel villaggio

La prima missione e' ambientata nel villaggio/paesaggio reale (village_demo):
ricerca della capanna del Capotribu (con aiuto dopo 50 s), Capotribu seduto
vicino al fuoco che si alza e spiega, fumo dal tetto e oggetti da prendere con
il pulsante MANO animato.
Dopo la revisione del 22/12/2026 la missione usa **solo elementi esistenti**:
seconda domus sul Monte Pulchiana, fuoco accanto alla domus per accendere la
torcia, grotta = interno visitabile della seconda domus, Pozzo di Santa Cristina
in cima al sentiero del monte (vasca come sorgente), ritorno e consegna al
Capotribu. Rimossi torrente, barriere, grotta a cubi, conca, cancello, sorgente
provvisoria, scorciatoia e cinghiale inventati.
Il menu richiede sempre la scelta prima/terza persona prima di iniziare,
continuare o avviare la Missione 1; su touch il nuovo pulsante **AZIONE** sopra
**MANO** sostituisce F/R per torcia e strumenti.

Terza revisione (22/12/2026): fuoco sempre acceso vicino al Pozzo di Santa
Cristina; fuoco della seconda domus spento di giorno e acceso di notte; vaso
nuragico spostato nell'angolo della camera della seconda domus; nuovo strumento
**bastone** raccoglibile vicino alla prima domus; 5 cinghiali, 2 mufloni e 2
cervi indipendenti lungo il sentiero del monte; ponte est antico e rotto al
centro da attraversare solo con la Tavola; Capotribu si alza e guarda il
giocatore quando entra. Dettagli in docs/MISSIONE_SORGENTE.md.
### Quarta revisione (22/12/2026)

Animali del monte vincolati a sentiero/bordi e terreno con reazione al passaggio del giocatore (fuga breve + sguardo); sistema fuochi con 2+ fuochi per zona e ~30% sempre accesi, torcia accendibile da tutti i fuochi; Capotribu seduto davanti alla porta con gambe/piedi visibili; nuovi modelli 3D e file Blender da `Desktop\oggetti2` per corda, tavola, torcia, vaso e ponte antico.

### Quinta revisione (22/12/2026)

Ponte antico ripulito dalle rampe procedurali: resta solo il modello da `oggetti2` in due tronconi, con piano rialzato da raggiungere saltando, varco centrale allargato a 5,6 m e tavola da 6,2 m obbligatoria; chi cade in acqua torna sul sentiero a 10 secondi dal ponte. Capotribu in piedi davanti al fuoco, si gira a guardare il giocatore, si muove e parla.

### Sesta revisione (22/12/2026)

Casa del pastore con 5 pecore vicino alla prima domus; domus interne al buio che richiedono la torcia accesa; ponte antico ricostruito fedele all'immagine (pietra e legno riconoscibili, fiume ristretto attorno al ponte, stesso gameplay di salto/varco/tavola/caduta); camminata piu' lenta che accelera dopo 4 s di avanti con camera che oscilla leggermente; mano 3D realistica con bracciale in pelle e pelliccia che impugna l'oggetto e segue il passo.

### Settima revisione (22/12/2026)

Casa del pastore visitabile all'interno (focolare, pilastro dipinto, panche, mensole) con fumo dal tetto, madre con bambino e contadino che zappa/entra/esce e reagisce al giocatore; Pozzo di Santa Cristina buio di notte con la luna piena visibile dall'oculo; fuochi notturni sulle torri dei nuraghi; Santu Antine e Losa +30%%; barra Energia con avviso e musica drammatica al 30%%; pulsante e mappa di tutto il gioco con obiettivi lampeggianti; versione/FPS sotto il joystick; barra di caricamento dal menu.


---

### Nona revisione (23/12/2026)

Nuraghe monotorre visitabile: camera a tholos con lastre di pietra, portale, finestrino e nicchie con panche; scala in pietra senza corridoi che porta alla terrazza sommitale lastricata con parapetto merlato, portale della scala e panorama del mondo dall'alto; discesa e uscita; luci giorno/notte. In Missione 1: niente piano di terra zappata, contadino con zappa animato, pecore nel cortile pianeggiante, Energia -15%/-25% ogni 5 s, inventario che si chiude alla selezione.


---

### Decima revisione (23/12/2026)

Tutti i nuraghi sono visitabili: Nuraghe 1, 2 e 12 con camera a tholos, scala e terrazza sommitale con panorama; Santu Antine con 4 camere collegate da 3 corridoi in pietra, scale verso il primo e secondo piano e terrazza sommitale; Losa con 2 camere, scala e terrazza sommitale esterna.


---

### Undicesima revisione (23/12/2026)

Ingresso del Santu Antine corretto sulla porta vera (bastione sinistro verso la capanna del Capotribu), con scalino superabile camminando o saltando; salto doppio con doppio tocco ravvicinato (altezza doppia, anche su touch). Nuovo contadino con zappa generato da due immagini e animato proceduralmente davanti alla casa del pastore; il vecchio contadino e' ora l'"Aiuto contadino" in piazza. La casa del pastore ha 6 oggetti 3D nuovi (focolare nuragico, baule, vaso grande, vaso decorato, macina, telaio) al posto dei vecchi oggetti procedurali bianchi. Capanna del Capotribu: rimossa la fiamma/colonna gialla sul tetto, fumo piu' visibile. Prima camera del Santu Antine con pietre rosso ocra e spirali neolitiche bianche.


---

### Dodicesima revisione (23/12/2026)

Contadino con zappa e madre con bambino ora riggati e animati con movimenti fluidi; il contadino di notte resta in casa davanti al fuoco e si gira verso chi entra, e le pecore del cortile spariscono di notte. In casa: tessitrice sarda che tesse davanti al telaio, due tavoli con sopra banchetto, pagnotta, borraccia e formaggio (tutti raccoglibili in Strumenti e inventario per il futuro), cinque vasi in terracotta nell'angolo e un giaciglio per dormire (di notte porta al mattino). Santu Antine ridisegnato: al piano terra la scala sale al primo piano e due corridoi portano ad un cortile all'aperto; primo e secondo piano hanno solo una camera con scala (nessun corridoio) fino alla terrazza. Ingressi e uscite non mostrano piu' pannelli opachi: i pannelli sfumano in trasparenza avvicinandosi. Lontano da nuraghi e case l'erba e' secca, alta e giallina con cespugli.
