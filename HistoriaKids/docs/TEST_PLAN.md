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
3. Torcia: raccolta con E, equipaggiamento, accensione (luce visibile).
4. Grotta: attraversamento della porta e `is_inside_interior` vero.
5. Stele: target corretto, scheda popup visibile, `pg.stele` ascoltato,
   `content.acqua_nuragica` sbloccato, +50 XP; chiusura popup.
6. Braciere: non si accende senza torcia; si accende con torcia e luce visibile.
7. Personaggi e missione: NPC capotribù/pastore/contadino/artigiana (e gli
   altri personaggi), modelli e animazioni, dialogo con pulsante "Accetta la
   missione", missione `prova_capotribu` attiva; dialogo con il pastore.
8. Torcia, grotta, stele, braciere; vaso al torrente e spegnimento braciere.
9. Inventario: raccolta dei 9 strumenti, griglia con icone, equipaggiamento,
   apertura/chiusura con freeze; arco che colpisce il bersaglio (+100 XP);
   ciotola osservabile con scheda (+50 XP).
10. Pietra: raccolta/trasporto; rilascio sulla piastra; piastra attiva; enigma
    risolto; cancello completamente aperto; +200 XP; stato in GameState.
11. Reset enigma: cancello chiuso e stato revocato; rivalutazione con pietra
    ancora sulla piastra → enigma risolto di nuovo.
12. Cancello attraversato (z<-10.5); obiettivo raggiunto; +100 XP.
13. Percorso alternativo 1 (pietre): sponda nord raggiunta, checkpoint attivo.
14. Percorso alternativo 2 (tronco): presa E, spinta fino all'aggancio in
    `PonteTronco` a (0, 0.02, -1.0), presa rilasciata, attraversamento a piedi
    fino a z<-2.5.
15. Caduta voluta nel torrente: recupero automatico al checkpoint senza perdita
    di XP.
16. Attività 6B: Martello (staccionata), pecora/pastore, Ascia (legna),
    Cesta (grano), secondo colpo Arco, Fuso/Bronzetto, Tavola (ponte a x=4.8
    attraversato), Sacca (apre/chiude inventario), enciclopedia progressiva,
    medaglie 5/6, capitolo 1.
17. Missione `prova_capotribu` completata (+500 XP), capitolo 1 (+1000 XP),
    contenuto enciclopedico sbloccato, dialogo finale del capotribù.

Output atteso: `TEST_PLAYGROUND_OK`, exit code 0.

### `tests/gut/test_core.gd` (5 test) + `tests/gut/test_systems.gd` (10 test)

Catalogo, raccolta anti-duplicati, salvataggio/ripristino, contenuti con testo,
collectible con area; InputMap, punteggi/livelli, premi unici, strumenti/puzzle
+ revoca, catalogo 9 strumenti con icone/modelli tutti implementati, dati
dichiarativi tronco/pietra, missione `prova_capotribu` (+1500 XP con capitolo,
medaglie), logica delle 6 missioni secondarie, risorse/medaglie/capitoli e
sblocco enciclopedia, salvataggio progressione/missioni/risorse v4.
Output atteso: `Tests 15 / Passing Tests 15 / All tests passed!`.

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
- [ ] Passare il cancello e raggiungere la colonna luminosa.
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
