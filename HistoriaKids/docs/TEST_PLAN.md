# TEST_PLAN — Come si verifica HistoriaKids

## 1. Comandi

Tutto gira sul pod Vast (Godot 4.8); vedi `PROCEDURA.md`.

```powershell
# verifica completa: upload, import, checker, GUT, test nativo Fase 1, smoke village,
# screenshot player, export APK
powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_verifica.ps1
```

Comandi diretti sul pod (`/work/godot`):

```bash
godot --headless --path /work/godot --import
python3 /root/check_godot_project.py /work/godot
godot --headless --path /work/godot --script /root/check_scripts_compile.gd
godot --headless --path /work/godot -s addons/gut/gut_cmdln.gd -gdir=res://tests/gut -gexit -glog=1
godot --headless --path /work/godot res://tests/test_phase1.tscn
godot --headless --path /work/godot res://tests/test_playground.tscn
godot --headless --path /work/godot --fixed-fps 60 --quit-after 120 res://worlds/village/village_demo.tscn
godot --headless --path /work/godot --fixed-fps 60 --quit-after 120 res://worlds/nuragic_age/gameplay_playground.tscn
xvfb-run -a godot --path /work/godot --rendering-driver opengl3 res://tests/capture_playground.tscn
```

## 2. Test automatici esistenti

### `tests/test_phase1.tscn` — 13 gruppi

Gruppi 1-12 invariati (catalogo, NPC, collectible, anti-duplicati, salvataggio,
enciclopedia, collezione, player Luca/Sofia + animazioni, nuraghi, capanne e
asset ambiente, capanna visitabile, fabbro/tombe/pozzi).
Gruppo 13 (nuovo): esistenza di tutti gli script e risorse Fase 2-3, InputMap
completa, coerenza dati tronco/pietra, punteggi progressione, contenuto
enciclopedico del Playground.
Output atteso: `TEST_RESULT: PASS - 13 gruppi di verifica superati`.

### `tests/test_playground.tscn` — test end-to-end del Playground

Verifica reale su scena giocata, con fisica e input:

1. Scena, tutti i nodi richiesti, InputMap, cambio Luca ↔ Sofia, AnimationTree,
   Camera3D/SpringArm3D e rotazione camera; scelta prima/terza persona,
   SpringArm 4.2 m vs 0.04 m, modello nascosto in prima persona, vista forzata
   dagli interni e ritorno alla preferita.
2. Camminata (3.60 m/s, >0.8 m in 0.5 s), corsa (6.50 m/s > camminata),
   salto (vy>0.5, quota max >0.45, ritorno a terra), accovacciamento
   (capsula 0.96 ↔ 1.60), gradino 0.28 m, rampa fino a quota >0.55.
3. Personaggi e missione: 10 NPC, animazioni/saluto, dialogo Capotribu senza
   soluzioni in anticipo, pulsante "Accetta la missione", tracker HUD con un solo
   obiettivo, avanzamento 1/7, suggerimento progressivo dopo attesa; missione
   `prova_capotribu` attiva e stato `ACCEPTED`; dialogo con il pastore.
4. Torcia: raccolta con E, equipaggiamento, accensione (luce visibile).
5. Grotta nord: attraversamento della porta e `is_inside_interior` vero.
6. Stele: target, scheda popup, `pg.stele` ascoltato, obiettivo facoltativo
   `osserva_stele`, `content.acqua_nuragica`, +50 XP; chiusura popup.
7. Braciere: rifiutato senza torcia; acceso con torcia, luce visibile e rampa
   graduale, evento missione registrato.
8. Vaso: raccolta/equipaggiamento; riempito al torrente (stato FULL ma NON da
   sorgente, nessun progresso `riempi_vaso`), usato per spegnere il braciere
   (stato EMPTY); obiettivi torcia/vaso registrati.
9. Inventario: 9 strumenti con icone/modelli, equipaggiamento, freeze e
   chiusura; arco sul bersaglio (+100 XP); ciotola osservabile (+50 XP).
10. Pietra: raccolta/trasporto; rilascio sulla piastra; piastra attiva; enigma
    risolto; cancello aperto; +200 XP; stato `PUZZLE_SOLVED`; scorciatoia a est
    aperta (visibile e collisione attiva).
11. Reset enigma: cancello chiuso e stato revocato; rivalutazione con pietra
    ancora sulla piastra -> enigma risolto di nuovo.
12. Cancello attraversato fino alla sorgente: `goal_reached`, obiettivo
    `scopri_sorgente`, stato `SPRING_DISCOVERED`, +100 XP, contenuto
    enciclopedico, stinger musica di scoperta, banner ricompensa.
13. Vaso alla sorgente: stato `FULL` + `vaso_da_sorgente`, obiettivo
    `riempi_vaso`, stato `WATER_COLLECTED`, consegna disponibile.
14. Scorciatoia: ponte a est attraversato a piedi dal nord al sud.
15. Consegna al Capotribu: dialogo con pulsante "Consegna il vaso", missione
    `COMPLETED`, obiettivo `consegna_vaso`, vaso svuotato, distintivo Custode
    della sorgente, capitolo 1, +500 XP missione.
16. Percorso alternativo 1 (pietre): sponda nord raggiunta, checkpoint attivo.
17. Percorso alternativo 2 (tronco): presa E, spinta fino all'aggancio in
    `PonteTronco` a (0, 0.02, -1.0), presa rilasciata, attraversamento a piedi
    fino a z<-2.5.
18. Caduta voluta nel torrente: recupero automatico al checkpoint senza perdita
    di XP.
19. Attivita 6B: Martello (staccionata), pecora/pastore, Ascia (legna),
    Cesta (grano), secondo colpo Arco, Fuso/Bronzetto, Tavola (ponte a x=4.8
    attraversato), Sacca (apre/chiude inventario), enciclopedia progressiva,
    medaglie 6/7, capitolo 1.
20. Verifica finale: missione completata, stato `COMPLETED`, dialogo finale del
    Capotribu, contenuto enciclopedico, capitolo 1 e distintivo Custode della
    sorgente.

Output atteso: `TEST_PLAYGROUND_OK`, exit code 0.

### Test Gut (5 script, 33 test, 566 assert)

`test_core.gd`, `test_systems.gd`, `test_audio.gd`, `test_controls.gd`,
`test_animali_personaggi.gd`: catalogo, raccolta anti-duplicati, salvataggio/
ripristino, InputMap, punteggi/livelli, premi unici, strumenti/puzzle, catalogo
9 strumenti, dati dichiarativi, macchina a stati `prova_capotribu` (stati,
suggerimenti progressivi, obiettivi facoltativi separati, consegna, +1600 XP,
medaglie, nessuna duplicazione), azioni in anticipo e salvataggio stato
missione/vaso, 6 missioni secondarie, risorse/medaglie/capitoli/enciclopedia,
audio, controlli prima/terza persona/joystick, animali realistici e saluto NPC.
Output atteso: `All tests passed!` con 35 test superati.

### `tests/gut/test_audio.gd` (8 test)

Bus audio e riverbero interni, esistenza di tutti i file audio, volumi slider
con muto a 0 e salvataggio/ripristino, musica dinamica per zona/orario/stato
(esplorazione, villaggio, mistero, pericolo, nessuna, stinger ricompensa),
ambienti e passi per superficie, priorità/limite delle 16 voci 3D,
`AnimalAudioComponent` e `InteractionAudioComponent`, suoni UI e missioni.
Verifica layout con `godot --headless --path . --script check_audio_buses.gd`.
Output Gut complessivo: `Tests 23 / Passing Tests 23 / All tests passed!`.

### Screenshot e smoke

- `capture_player.tscn` (pipeline APK): `SHOT_RESULT: 0`, modello Luca presente.
- `capture_playground.tscn`: 6 PNG (overview, villaggio/NPC, animali, player,
  grotta, enigma) in `/work/`; QA visivo manuale (ispezionati il 21/12/2026).
- Smoke headless 120 frame di `village_demo.tscn` e
  `gameplay_playground.tscn`: exit 0, nessuna riga `SCRIPT ERROR`/`ERROR:`.
- Compatibilità interni: test automatico di ingresso nel tunnel della prima e
  seconda Domus (`crawling=true`, `prima_persona=true`, modello nascosto,
  atterraggio `floor=true`).

## 3. Test manuali consigliati su APK/desktop

- [ ] Avvio dal menu → "Gameplay Playground (prototipo)".
- [ ] Muoversi con tastiera, mouse per ruotare, salto e corsa.
- [ ] Raccogliere la torcia, accenderla con F, entrare nella grotta buia e
      accendere il braciere.
- [ ] Osservare la stele e chiudere la scheda.
- [ ] Raccogliere la pietra, portarla sulla piastra, vedere il cancello aprirsi.
- [ ] Provare entrambi i percorsi del torrente e la caduta in acqua.
- [ ] Passare il cancello, scoprire la sorgente, riempire il vaso alla sorgente.
- [ ] Tornare dal Capotribù tramite la scorciatoia a est e consegnare il vaso.
- [ ] Verificare che il villaggio principale, i due interni Domus e il pozzo
      funzionino come prima.

## 4. Test futuri (non ancora automatici)

- Export Windows e Web (browser con WebGL2/GL Compatibility).
- Test su dispositivo Android fisico in orizzontale: joystick virtuale
  semitrasparente (multi-touch con trascinamento camera a destra), SALTA,
  PARLA/INTERAGISCI; aggiungere pulsanti touch per torcia, corsa, inventario e
  rilascio oggetto. Verificare anche la scelta prima/terza persona dal menu,
  dalle impostazioni e dalla pausa.
- Test di carico Nakama (20 giocatori/istanza) e co-op 2-4.
- Accessibilità: rimappatura tasti, dimensioni testo, contrasto, lettura
  facilitata.

## 5. Definizione di superato per una modifica

1. `check_godot_project.py` senza errori (warning uid Gut noto e accettato).
2. `check_scripts_compile.gd` con 0 script rotti.
3. GUT verde, `test_phase1` PASS, `test_playground` OK.
4. Smoke village e playground exit 0 senza errori.
5. Screenshot guardato quando cambia la grafica.
6. APK prodotto e scaricato sul PC; `PROJECT_STATUS.md` e costi aggiornati.

## Test Missione 1 nel villaggio (22/12/2026)

Comando: `godot --headless --path /work/godot res://tests/test_missione_villaggio.tscn`

Verifica: tracker `FIND_HUT`, 50 s con indicatore luminoso, Capotribu seduto ->
in piedi/dialogo, missione accettata, pulsanti AZIONE/MANO con gerarchia e
animazione mano, presa di torcia/vaso/corda/tavola, assenza delle vecchie
geometrie inventate, fuoco accanto alla seconda domus (FaloNuragico acceso +
punto accensione), torcia spenta lontano dal fuoco e accesa al fuoco con
AZIONE, grotta = `DomusInterno` della seconda domus, Pozzo di Santa Cristina in
vetta con sorgente nella vasca, scoperta acqua, vaso FULL, consegna al
Capotribu, `COMPLETED` e distintivo Custode della sorgente.
Output atteso: `TEST_MISSIONE_VILLAGGIO_OK`.

Verifiche UI/menu (GUT): scelta vista obbligatoria per nuova partita, Continua
e Missione 1; pulsante AZIONE sopra MANO/PARLA/SALTA e coda azione.

Terza revisione (22/12/2026): il test verifica inoltre fuoco domus spento di
giorno/acceso di notte, fuoco del Pozzo sempre acceso, vaso nella camera della
seconda domus, bastone vicino alla prima domus, 5 cinghiali + 2 mufloni + 2
cervi indipendenti sul monte, ponte antico rotto attraversato solo dopo aver
posato la Tavola con AZIONE, Capotribu in piedi e rivolto al giocatore.
Screenshot di verifica in `C:\\llm\\out\\vis\\` (domus/fuoco giorno e notte,
Pozzo con fuoco, ponte rotto, bastone, vaso in camera, animale).

## Quarta revisione Missione 1 (22/12/2026)

Verifiche aggiunte: animali del monte entro il corridoio del sentiero e sulla quota del terreno, movimento indipendente, fuga e sguardo al giocatore; 13 fuochi su 6 zone con almeno 2 per zona e ~30% sempre accesi; punto accensione torcia su ogni fuoco e sulla fucina; Capotribu lontano dal forno; nuovi modelli corda/tavola/torcia/vaso/ponte e file `.blend`; ponte antico attraversabile solo dopo la tavola. Output atteso: `TEST_MISSIONE_VILLAGGIO_OK`.

## Quinta revisione (22/12/2026)

Test aggiornati: assenza rampe sul ponte antico, salto obbligatorio per salire, caduta camminando e saltando nel varco con ritorno a 10 secondi dal ponte, traversata solo con la tavola, Capotribu in piedi davanti al fuoco con animazione talk attiva. Output atteso: `TEST_MISSIONE_VILLAGGIO_OK`.

## Sesta revisione (22/12/2026)

Test aggiunti: casa del pastore vicino alla prima domus con modello 3D, collisione e 5 pecore attorno (pascolo, allontanamento e sguardo verso il giocatore); domus buie senza OmniLight/SpotLight fisse, luce ambiente ridotta dentro e ripristinata fuori, torcia accesa necessaria; ponte antico con tronconi a scala 1 e proporzioni 2,6x2,05x3,4 m, salto obbligatorio, caduta in acqua e traversata con tavola; camminata 3,00 m/s base e 4,30 m/s dopo 4 s, headbob camera e mano con oggetto mossa dal passo. Output atteso: `TEST_MISSIONE_VILLAGGIO_OK`.

## Settima revisione (22/12/2026)

Test aggiunti in `test_missione_villaggio`: interno casa pastore (focolare, pilastro, panche, mensole, ingresso/uscita), vita casa pastore (fumo, madre con bambino verso il fuoco, contadino zappa/entra/esce/Chi è?), Pozzo notte (camera buia, luci spente, torcia necessaria, oculo con cielo notturno e luna), fuochi torri (piccoli monotorre, medio Santu Antine, grande Losa, scale 1,82), HUD (MAPPA fullscreen con marker e obiettivi lampeggianti, energia -3%%/-5%%/+5%%, avviso e audio pericolo al 30%%, versione/FPS, STRUMENTI ingrandito, barra caricamento). Nuovo test `test_caricamento.tscn`: caricamento threaded del villaggio dal menu con overlay e barra fino al 100%%. Output attesi: `TEST_MISSIONE_VILLAGGIO_OK`, `TEST_CARICAMENTO_OK`.


### Nona revisione (23/12/2026)

Test aggiunti in `test_missione_villaggio`: scena del contadino con `ContadinoZappa.glb` e animazione `zappa`; pecore vincolate al piano del cortile (anche in fuga); rimozione del riquadro `TerraZappata`/`Solco*`; consumi Energia 85% dopo 5 s di camminata e 75% dopo 5 s di corsa massima; **nuraghe monotorre visitabile**: modello `NuragheInterno_v01.glb` + `NuragheTerrazza_v01.glb`, materiali (`PietraA-D`, `Terra`, `MuroScuro`), geometria (Pietre, terrazza), nodi finestrino/fondo porta/tetto scala/feritoia/fondo scala/luci, collisione esterna ad anello senza cilindro, ingresso dalla porta, **salita a piedi con input reale lungo la scala**, arrivo in terrazza (quota > 12,5 m, `contiene_player` falso, prima persona), discesa dalla terrazza sul pianerottolo, uscita dalla porta, luci diurne/notturne. `test_playground`: selezione strumento in inventario con chiusura automatica del pannello. Output attesi: `TEST_MISSIONE_VILLAGGIO_OK`, `TEST_PLAYGROUND_OK`, `TEST_CARICAMENTO_OK`.


### Decima revisione (23/12/2026)

Test aggiunti in `test_missione_villaggio`: `nuraghi monotorre 2 e 12` (modello interno e terrazza, quote sommita', collisione ad anello, ingresso, passaggio terrazza, discesa, uscita, prima persona); `complessi visitabili` per Santu Antine (`NuragheSantuAntine`: 4 camere, 3 corridoi, terrazza grande, modello corridoio con geometria, luci per zona, ingresso/uscita camera1, percorso completo camera1 -> corridoio1 -> camera2 -> corridoio2 -> camera3 -> corridoio3 -> camera4 -> terrazza, discesa, ritorno camera2 -> corridoio1 -> camera1) e Losa (`NuragheLosa`: 2 camere, terrazza grande, collisione sul profilo, ingresso/uscita, percorso camera1 -> camera2 -> terrazza, discesa, luci giorno/notte). Output attesi: `TEST_MISSIONE_VILLAGGIO_OK`; `test_phase1` PASS 13 gruppi; `test_playground` OK; `test_caricamento` OK.


### Undicesima revisione (23/12/2026)

Test aggiunti in `test_missione_villaggio`:
- `salto doppio`: salto singolo (atteso 0,50-1,15 m) e doppio tocco ravvicinato entro 0,32 s (atteso 1,40-2,30 m e almeno 1,55 volte il singolo); misurato 0,89 m contro 1,64 m.
- `casa pastore`: fumo del tetto denso (`amount >= 80`, `lifetime >= 8 s`, scala massima >= 2,0); indicatore capanna visibile dopo 50 s senza nodo `ColonnaLuce`; nuovo contadino `ContadinoZappatore.glb` con nodo `Zappa` separato e riferimento `_cont_zappa`; NPC `Personaggio_AiutoContadino` con nome "Aiuto contadino", modello `AiutoContadino.glb` e posizione nel centro del villaggio (9, 0, 9); comportamento invariato (zappa/entra/esce, "Chi e'?", si gira verso il giocatore).
- `casa pastore interno`: presenza di `FocolareNuragico`, `BauleLegnoBronzo`, `VasoGrandeTerracotta`, `VasoDecoratoTerracotta`, `MacinaGranito`, `TelaioLegno` con mesh; assenza dei vecchi oggetti procedurali (`PietraFocolare*`, `CenereFocolare`, `Pentola*`, `PellePanca`, `VasoMensola*`, `Cesta*`, `CiotolaLegno`, `FascioErbe`, `StuoiaPaglia`, `Anfora*`); panche in legno (`GambaPanca_*`, `TronchettoPanca_*`, `TelaioPanca_*`).
- `complessi visitabili`: per Santu Antine, prima camera con almeno 6 mesh `Spirale_*` e materiale bianco, e pietre della camera con override materiale rosso ocra.
- Nuovo test `tests/test_santu_ingresso.tscn` (`test_santu_ingresso.gd`): ingresso reale camminando dall'esterno (6 m davanti alla porta, input `move_forward`) in Santu Antine e in Losa; output `TEST_INGRESSO Santu entrato=true ...` e `TEST_INGRESSO Losa entrato=true ...`.
- Nuovo strumento di cattura `tests/capture_novita.tscn` (`capture_novita.gd`): screenshot di casa con i 6 oggetti, contadino (fronte, zappa alzata, zappa a terra), Aiuto contadino, capanna con fumo, prima camera Santu Antine (davanti, retro, lato).

Output attesi: `TEST_MISSIONE_VILLAGGIO_OK`, `TEST_INGRESSO Santu entrato=true`, `TEST_INGRESSO Losa entrato=true`, `TEST_PLAYGROUND_OK`, `TEST_CARICAMENTO_OK`, `test_phase1` PASS 13 gruppi, GUT tutti verdi, smoke `village_demo` exit=0.


### Dodicesima revisione (23/12/2026)

Test aggiornati/aggiunti in `test_missione_villaggio`:
- `casa pastore`: contadino riggato (`Skeleton3D` + animazioni `walk`/`zappa`/`idle`/`talk`), usa `walk` mentre cammina verso casa; comparsa/scomparsa animazioni; reazione esterna invariata.
- `casa notte`: madre interna animata con `AnimationPlayer`, si muove e si gira verso il giocatore entrato; di notte le 5 pecore del cortile (`AnimaleMontagna_Pecora*`) non sono visibili; il contadino rientra in casa, resta davanti al fuoco (`< 2.8 m`), si gira verso il giocatore entrato e al mattino esce; pecore di nuovo visibili di giorno.
- `casa pastore interno`: 2 tavoli (`TavoloNuragico`, `TavolinoRustico`), 4 cibi (`CiboTavolo_Banchetto/Pagnotta/Borraccia/Formaggio`) come `ToolComponent` con `ToolCatalog` (icona+modello), modello 3D poggiato sul piano del tavolo, raccolta che aggiunge a Strumenti e inventario e slot `Slot_<id>` presenti in griglia; tessitrice `Tessitrice_sarda_rig.glb` davanti al telaio con `tessere` in riproduzione e rivolta verso il telaio; 5 vasi `VasoAngolo1..5` nell'angolo sud-ovest; `GiaciglioInteragibile` che di notte porta al mattino; trasparenza del pannello porta vicino all'uscita.
- `trasparenza uscite`: pannelli `PannelloUscitaTunnel` di `DomusInterno` e `DomusInternoInizio` trasparenti vicino all'uscita e opachi lontano (test con logica domus/missione sospesa per evitare trigger di ingresso).
- `nuraghe monotorre visitabile` e `complessi visitabili`: `FondoPorta` trasparente vicino all'uscita e opaco lontano; nuovo Santu Antine: 3 camere, 2 corridoi, 1 cortile all'aperto (pavimento, muro, merli, `VanoCortile_1/2`, collisione, quota > 20), `PortaCorridoio1/2` in camera1, nessun corridoio/porta corridoio in camera2 e camera3, catena camera1→camera2→camera3→terrazza, discesa terrazza→camera3→camera2→camera1, cortile raggiunto da entrambi i corridoi e ritorno a camera1 da entrambi i portali.
- `phase1`/GUT: `ToolCatalog` con 14 voci (10 strumenti operativi + 4 cibi senza uso contestuale); test risorse/strumenti aggiornato a 14.
- Catture `tests/capture_novita.gd`: tavolo grande/tavolino, tessitrice, giaciglio, vasi angolo, contadino zappa/cammina, capanna, Santu camera1/porte corridoi/cortile, notte contadino al fuoco, erba secca.

Output attesi: `TEST_MISSIONE_VILLAGGIO_OK` (28 `MV_OK`), `TEST_INGRESSO Santu/Losa entrato=true`, `TEST_RESULT: PASS - 13 gruppi`, GUT verdi, checker 0 errori, smoke exit=0.

### Quattordicesima revisione (23/12/2026) - Energia/riposo, torcia, oggetti, clone casa, fauna, cinghiali, audio notte, Pozzo

Test aggiornati/aggiunti in `test_missione_villaggio` (34 `MV_OK`):
- **Energia**: camminata -9%/5 s (91%), corsa massima -16%/5 s (84%); da fermo 10 s = +20% (29 -> 49) con blocco prima di 10 s e cooldown di 5 minuti; test dedicato `_test_energia_riposo_e_zero` con 5 minuti + 10 s da fermo, azzeramento conteggio muovendosi, energia a 0% -> missione azzerata (`FIND_HUT`), strumenti rimossi, torcia in capanna di nuovo raccoglibile, player al punto di inizio gioco ed energia 100%. Cibo in inventario (+70%, tetto 100%, consumo e slot "Non posseduto", nessun consumo a energia piena) e giaciglio (100% + mattino).
- **Torcia**: non si accende lontano dai fuochi ne' a un falo spento (ne' con AZIONE ne' con interazione diretta); si accende a un falo acceso; il fuoco della seconda domus resta spento di giorno/acceso di notte.
- **Oggetti**: capanna con torcia+vaso (no tavola/corda), camera del nuraghe monotorre con tavola+pagnotta raccolte con MANO; nessun vaso nella domus.
- **Clone casa fiume**: `CasaPastoreFiume` a `(62,-112)` vicino a fiume e Nuraghe 12, interno `CasaPastoreInternoFiume` con 15 oggetti (focolare, baule, vasi, macina, telaio, tessitrice, tavoli, 4 cibi, giaciglio, luci), recinto `RecintoPecoreFiume` con collisione, 8 pecore dentro (restano dentro), 5 fuori attorno alla casa, nascoste di notte e visibili di giorno, ingresso/uscita dalla porta.
- **Fauna villaggio**: 6 pecore sparse nel villaggio in tutti i quadranti (visibili di giorno, nascoste e ferme di notte), 15 cinghiali notturni con 15 percorsi ad anello distinti che coprono tutto il perimetro (verifica movimento e vicinanza al proprio percorso), nascosti e disattivati di giorno.
- **Cinghiale seconda domus**: vicino a `Domus_fate`, tocco -5% energia (80 -> 75), attesa 10 s (nessun tocco prima, secondo tocco a 70%), torcia accesa e bastone equipaggiato lo allontanano senza toccare; `AccensioneTorciaFocolare` accende la torcia con AZIONE dentro la casa del pastore.
- **Pozzo muri esterni**: 7 avvicinamenti reali (retro, angoli, lati, spalle) contro torre e casa-vestibolo: il giocatore avanza, sbatte e resta fuori dal contorno sagomato.
- **Fonti nuragiche**: 3 fonti (`FonteNuragica_Nuraghe12`, `FonteNuragica_Losa` a ovest fuori dall'ingombro del complesso, `FonteNuragica_FiumeNO`) con modello 3D, collisione, interazione `FonteInteragibile` (`FonteNuragica`, gruppo `fonti_nuragiche`, prompt +30%), posizioni vicine a Nuraghe 12 / Nuraghe Losa / fiume nord-ovest; ricarica reale con pulsante MANO (40% -> 70%), seconda ricarica a 100%, tetto 100% e nessun eccesso; avviso HUD e riga `SuggerimentoEnergia` verificati.
- **Focolari esterni**: tutti i focolari (`FaloNuragico`, gruppo `fuochi`) hanno `ModelloFocolare` (mesh 3D `FocolareRustico.glb`), nessun vecchio nodo procedurale `PietraFalo*`/`Ciocco*`/`Cenere`, e mantengono `FiammaFalo` e `AccensioneTorcia`.
- **Audio/GUT** (`test_audio.gd`): di notte stato musica `notte`, ambienza `notte` al posto di `prato` (niente uccellini), ritorno a `prato`/musica giorno di giorno; catalogo verifica esistenza di `mus_notte.ogg` e `amb_notte.ogg`.
- Catture QA `tests/capture_novita3.gd/.tscn`: casa clone esterno/recinto/pecore fuori/interno/notte, nuova madre fuori e in casa, capanna con torcia+vaso, camera nuraghe con tavola+pagnotta.

Output verificati: `TEST_MISSIONE_VILLAGGIO_OK` (34 `MV_OK`), GUT tutti verdi, `TEST_RESULT: PASS - 13 gruppi`, 183 script/0 rotti.

### Tredicesima revisione (23/12/2026) - Ottimizzazione risorse

Pipeline di verifica aggiornata: dopo il primo import viene eseguito `tools/ottimizza_import.py` (texture VRAM compresse + 512/1024 px), secondo import e export release. Misure: avvio `village_demo` 21,3 -> 7,15 s, picco RAM 1136 -> 394 MB, texture 248,5 -> 93,4 MB, APK 337,5 -> 181,0 MB. Tutti i test restano verdi: `TEST_MISSIONE_VILLAGGIO_OK`, `TEST_INGRESSO Santu/Losa entrato=true`, `TEST_RESULT: PASS - 13 gruppi`, GUT 36/36, checker 0 errori/1 warning su 896 file, 178 script/0 rotti, smoke exit=0, screenshot `SHOT_RESULT: 0`. Catture di confronto qualità in `C:\llm\out\vis\novita_opt\`.
