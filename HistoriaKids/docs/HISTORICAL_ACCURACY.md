# HISTORICAL_ACCURACY — Dati documentati, ricostruzioni e invenzioni di gioco

## 1. Principio

HistoriaKids è un gioco, non una pubblicazione scientifica. Ogni contenuto deve
distinguere:

1. **Dati documentati** (fonti archeologiche/istituzionali).
2. **Ricostruzioni dichiaratamente ispirate** (es. modelli 3D semplificati,
   ambienti interni procedurali non rilievi metrici).
3. **Elementi narrativi inventati per il gioco** (enigmi, personaggi, oggetti
   di missione, stele dipinte del Playground).

I monumenti reali (Santu Antine, Losa, Santa Cristina, Su Tempiesu, ecc.) sono
trattati come luoghi distinti; le Domus de Janas sono ispirate ai siti reali e
non pretendono di riprodurre un singolo scavo.

## 2. Contenuti educativi attuali

| ID | Titolo | Stato |
|---|---|---|
| `content.nuraghe` | I nuraghi | Esistente, fonti Soprintendenza/Museo Archeologico Nazionale di Cagliari |
| `content.bronzetti` | I bronzetti nuragici | Esistente |
| `content.vita` | La vita nel villaggio | Esistente |
| `content.acqua_nuragica` | L'acqua e la vita nuragica | Nuovo nel Playground: descrive l'importanza di torrenti, sorgenti e pozzi sacri; dichiara che torrente/ponte sono un enigma narrativo inventato |

## 3. Distinzione per gli ambienti interni

- **Interni Domus de Janas** (`domus_interno.gd`, `domus_interno_1.gd`):
  ricostruzioni artistiche ispirate alle immagini di riferimento fornite dallo
  Studio (sala con pilastro, nicchie, travi dipinte, spirali ocra/rosse,
  bacino). Non sono rilievi archeologici: colori, decori e proporzioni sono
  interpretazioni di gioco.
- **Interno Pozzo Santa Cristina** (`pozzo_interno.gd`): ricostruzione
  semplificata con scala, tholos, vasca e acqua animata.
- **Capanna del bronzista**: modello GLB composito con arredi e fucina.

## 4. Playground: elementi inventati dichiarati

Nel Gameplay Playground sono esplicitamente **invenzioni di game design**:

- la grotta con braciere e stele dipinta (la scheda mostrata al giocatore dice:
  "Elemento narrativo inventato per il gioco ... non riproduce un reperto reale
  specifico");
- la piastra a pressione, il cancello e il meccanismo di apertura;
- il ponte di tronco e il tronco galleggiante come enigma;
- il segnale luminoso dell'obiettivo e il sistema di XP;
- il bersaglio per l'arco, la missione "La prova del capotribù", le 6 missioni
  secondarie (staccionata, raccolto, legna, tiro con l'arco, fuso, offerta),
  i dialoghi e le battute dei personaggi;
- gli oggetti di scena procedurali (ciotola di offerta, fascio di grano, fuso
  con lana, bronzetto stilizzato): le relative schede dichiarano che sono
  ricostruzioni stilizzate e non repliche di reperti specifici.

## 4.bis Pacchetti asset forniti dallo Studio (21/12/2026)

- **Strumenti** (`Pacchetto B`): modelli procedurali stilizzati; il catalogo
  originale dichiara "interpretazioni generiche, non repliche di reperti
  documentati. Validare con riferimenti archeologici prima dell'uso didattico".
- **Animali**: modelli stilizzati, non anatomici/scientifici, senza rig; le
  dimensioni sono indicative e non misure archeozoologiche.
- **Personaggi** (4+6 generati da Rodin su immagini di riferimento dello
  Studio): ricostruzioni artistiche semplificate, non ritratti o costumi
  documentati metro per metro.
- **Props procedurali** (`crea_oggetti_extra.py`): forme generiche dichiarate
  nel codice come non repliche archeologiche.

Nessuno di questi elementi va presentato come caratteristica archeologica
documentata dei nuraghi o delle domus.

## 5. Fonti e prossimi obblighi editoriali

- Le schede esistenti citano Soprintendenza Archeologia Belle Arti e Paesaggio
  e Museo Archeologico Nazionale di Cagliari.
- **[PIANIFICATO]** per ogni nuova scheda: datazione, provenienza, materiale,
  descrizione semplificata, approfondimento, audio, fonti precise (pubblicazioni
  o siti istituzionali) e separazione visiva tra "documentato" e "ipotesi".
- Prima della pubblicazione: revisione con un esperto di archeologia nuragica e
  verifica dei diritti delle immagini (foto originali solo se licenziate o
  prodotte dallo Studio).
- Evitare di suggerire la rimozione di reperti dai siti reali: la collezione è
  virtuale e educativa.

## 6. Punteggi e progressione

XP, punteggi e classifiche sono meccaniche di gioco; i futuri punteggi online
verificati dal server saranno separati dai progressi locali e non avranno
valore storico/scientifico.

## 7. Revisione 22/12/2026 - animali realistici e missione della sorgente

- **Animali realistici** (pecora, muflone, cinghiale, cervo): generati da
  immagini di riferimento dello Studio (Rodin Gen-2) e riggati in Blender. Sono
  ricostruzioni visive realistiche per il gioco, non modelli scientifici o
  archeozoologici certificati; proporzioni e mantelli vanno considerati
  indicativi.
- **Missione "Il mistero della sorgente perduta"**: l'importanza dell'acqua,
  dei torrenti, delle sorgenti e dei pozzi sacri nella Sardegna nuragica e'
  documentata; la sorgente oltre il torrente, il passaggio bloccato, la piastra
  a pressione, il cancello, il ponte di tronco e la stele dipinta sono enigmi
  narrativi inventati per il gioco e non riproducono reperti o strutture
  archeologiche specifiche. La scheda `content.acqua_nuragica` lo dichiara
  esplicitamente.