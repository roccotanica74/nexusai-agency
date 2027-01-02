# PROCEDURA â€” come si lavora su HistoriaKids

Documento unico e definitivo. Se una cosa non Ã¨ scritta qui o nel `RUNBOOK.md`,
non Ã¨ una procedura: Ã¨ un esperimento. **Non si ricomincia da capo.**

Ultimo aggiornamento: 13/12/2026 (sera).

---

## 0. Checklist di inizio sessione (obbligatoria)

Da eseguire **prima** di qualsiasi comando, ogni volta:

- [ ] ho letto `AGENTS.md` (regole vincolanti) e questo file
- [ ] ho letto `RUNBOOK.md` Â§6 (errori giÃ  pagati)
- [ ] `C:\llm\stato.ps1` â†’ credito, pod accesi, costo proiettivo
- [ ] se serve Godot/Blender: **un solo pod**, `pod_up.ps1` (si rifiuta di crearne un secondo)
- [ ] se serve un asset 3D: prima l'immagine nella cartella, poi `converti_cartella.ps1`
- [ ] so giÃ  **quale sarÃ  la riga di output** che dimostra il successo

## 0.bis Fine sessione

- [ ] file scaricati sul PC
- [ ] costo segnato in Â§5
- [ ] commit (+ `git push` quando autorizzato)
- [ ] ðŸ”´ **chiedo all'utente il permesso di spegnere il pod**; solo dopo:
      `pod_down.ps1 -Confermo`. Senza `-Confermo` lo script mostra solo lo stato
      e il costo, **non distrugge niente**.

---

## 1. Chi fa cosa

| Ruolo | Dove | PerchÃ© |
|---|---|---|
| **Controllo e orchestrazione** | questo PC | comanda, scarica, versiona. Il PC non deve far girare Godot/Blender |
| **Godot 4.8** (import, test, APK) | **pod Vast** | il PC non regge l'editor; sul pod la build Ã¨ riproducibile |
| **Blender 4.5.9** (decimazione, rig, animazioni, render) | **pod Vast** | idem, e i file restano vicini agli asset |
| **Asset 3D da immagine** | **Replicate** (`hyper3d/rodin`) | 2 minuti e pochi centesimi, nessuna GPU nostra |
| **Backup del codice** | GitHub (`origin`) | unica copia di sicurezza: **push a fine sessione** |
| Documenti e lezioni imparate | `HistoriaKids\docs\` | non si riscoprono le stesse trappole |

**Regola d'oro:** il pod si accende solo quando serve Godot o Blender, e si
**distrugge** appena finito. Lo storage si paga anche da spento.

---

## 2. Ciclo di sessione standard

```powershell
# 1. accendo il pod (pre-flight: banda PyPI+HF, GPU, disco) e installo tutto
powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_up.ps1

# 2. lavoro (scegli quello che serve)
powershell ... -File C:\llm\pod_apk.ps1                       # APK Android
powershell ... -File C:\llm\pod_render.ps1 -Glb "C:\...\Luca_v01.glb"   # validazione + render
powershell ... -File C:\llm\pod_render.ps1 -Glb "..." -Rig     # + rig automatico
powershell ... -File C:\llm\converti_cartella.ps1              # immagini -> 3D (Replicate)

# 3. scarico tutto sul PC (gli script lo fanno da soli)

# 4. spengo SOLO dopo il permesso dell utente: pod_down.ps1 -Confermo
powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_down.ps1 -Confermo

# 5. backup
cd "C:\Users\Gian Mario\Documents\Progetto predefinito"
git add -A ; git commit -m "..." ; git push
```

`pod_up.ps1` Ã¨ **idempotente**: se il pod esiste giÃ  si rifiuta di crearne un
secondo (mai due pod accesi insieme).

### Dopo ogni modifica al gioco: un solo comando

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_verifica.ps1
```

Esegue in fila, fermandosi al primo errore evidente:

| # | Passo | Output che dimostra il successo |
|---|---|---|
| 1 | upload del progetto in `/work/godot` | `PROGETTO-OK` |
| 2 | `godot --headless --import` | nessuna riga `ERROR` |
| 3 | test Gut | `Passing` con il numero di asserzioni |
| 4 | test nativo Fase 1 | i gruppi di test `PASS` |
| 5 | screenshot 3D (`xvfb` + `capture_player.tscn`) | `SHOT_RESULT: 0`, `MODELLO_PRESENTE: true`, file `/work/shot_luca.png` |
| 6 | export APK | `APK: ... MB` sul Desktop, `APK NON PRODOTTO` non compare |

**Attenzione al caricamento**: `scp -r <cartella>` crea una **sottocartella** sul
pod (`/work/godot/...`), non ne copia il contenuto. Per questo il percorso usato
dagli script Ã¨ `/work/godot` e non `/work/project`: se si cambia, si aggiorna
la variabile `$remote` in tutti gli script.

### Pre-flight: quali server si misurano

Non si misura "internet", si misurano **i server da cui si scarica in questa
procedura**. Soglie verificate il 13/12/2026 sull'host che poi ha funzionato:

| Host | Cosa scarichiamo | Soglia | Misurato |
|---|---|---|---|
| `github.com` | Godot 4.8 + export templates | â‰¥ 5 MB/s | 31 MB/s |
| `download.blender.org` | Blender 4.5.9 | â‰¥ 5 MB/s | 76 MB/s |
| `dl.google.com` | Android cmdline-tools | â‰¥ 5 MB/s | 38 MB/s |
| `huggingface.co` | eventuali pesi | â‰¥ 3 MB/s | 30 MB/s |

`download.pytorch.org` e `files.pythonhosted.org` servono solo nella pipeline
TRELLIS (non piÃ¹ in uso): **non usarli come test**, su alcuni host sono strozzati
anche quando il resto della rete va a 50 MB/s.

---

## 3. Cosa contiene il pod (installato da `tools/pod_setup.sh`)

| Componente | Versione | Percorso | Note |
|---|---|---|---|
| Godot | **4.8 stable** | `/usr/local/bin/godot` | renderer del progetto: GL Compatibility |
| Export templates | 4.8.stable | `~/.local/share/godot/export_templates/4.8.stable` | incluse `android_debug.apk` / `android_release.apk` |
| JDK | **17** (headless) | `/usr/lib/jvm/java-17-openjdk-amd64` | richiesto dall'export Android |
| Android SDK | build-tools **36.1.0**, platform **android-36** | `/opt/android` | `sdkmanager --licenses` giÃ  accettate |
| Keystore debug | alias `androiddebugkey`, pass `android` | `/root/debug.keystore` | **path giÃ  scritti in `export_presets.cfg`** |
| Blender | **4.5.9 LTS** | `/usr/local/bin/blender` | con libSM/X11/libGL: senza, non parte |
| Impostazioni editor Godot | SDK, JDK, keystore | `~/.config/godot/editor_settings-4.tres` | senza questo file l'export headless non trova l'SDK |
| Python | 3.12 + venv | â€” | per i validatori GLB |

Cartelle di lavoro sul pod: `/work/project` (copia del progetto), `/work/build`
(APK), `/work/render` (render), `/work/assets` (GLB da validare).

### Comandi esatti (dentro il pod)

```bash
# import (primo avvio: 1-3 minuti)
godot --headless --path /work/project --import

# APK di test (la cartella di destinazione DEVE esistere)
mkdir -p /work/build
godot --headless --path /work/project --export-debug "Android" /work/build/historia.apk

# test
godot --headless --path /work/project -s addons/gut/gut_cmdln.gd -gdir=res://tests/gut -gexit -glog=1
godot --headless --path /work/project res://tests/test_phase1.tscn

# render di controllo di un asset
blender -b -P /root/validate_glb.py -- /work/assets/X.glb /work/render/X
blender -b -P /root/preview_glb.py  -- /work/assets/X.glb /work/render/X 700
```

---

## 4. Pipeline asset 3D (da immagine a GLB)

```powershell
# metti le immagini in Desktop\HistoriaKids-3D\1-IMMAGINI
# (opzionale: stesso nome + .txt con la descrizione = prompt per il modello)
powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\converti_cartella.ps1
```

- modello: `hyper3d/rodin` con `tapose=true` per i personaggi, `mesh_mode=Quad`,
  `material=PBR`, `quality=medium`
- output: GLB + render in `2-MODELLI`, immagini spostate in `3-COMPLETATI`
- verifica senza Blender: `powershell ... -File C:\llm\glb_info.ps1 -Path file.glb`
  (triangoli, texture, UV, dimensioni, scheletro)

### Stato di Luca (13/12/2026)

37.197 triangoli, 3 texture PBR 2K, nessun rig. Da fare: decimare a â‰¤25.000,
portare a 1,30 m con base a terra, rig + animazioni. Scheda completa in
`docs/asset-luca/SCHEDA.md`.

---

## 5. Regole di costo

| Voce | Costo | Regola |
|---|---|---|
| Pod Vast RTX 4090 | ~0,33 $/h | accendere solo per build/render, spegnere subito dopo |
| Un asset con Rodin | pochi centesimi, ~2 min | rigenerare Ã¨ piÃ¹ economico che ritoccare a mano |
| Prova TRELLIS self-hosted | ~1,4 $ (fatta, **fallita**) | non riprovare finchÃ© il wrapper non corregge il remesh su Blackwell |

**Prima di ogni sessione**: `stato.ps1` per credito e pod accesi.
**A fine sessione**: `pod_down.ps1` e verifica `istanze residue: 0`.

Ogni spesa va segnata qui:

| Data | Cosa | Costo |
|---|---|---|
| 13/12/2026 | pilota TRELLIS.2 (6 pod, fallito) | ~1,40 $ |
| 13/12/2026 | primo personaggio Luca (Rodin) | pochi centesimi |
| 17/12/2026 | 2 nuraghi Santu Antine + Losa (Rodin) + pod Godot 60 GB | ~0,24 $ Vast (15:24-16:00) + pochi centesimi Replicate |
| 17/12/2026 | Capanna visitabile (4 modelli Rodin + Blender) + pod Godot | ~0,45 $ Vast (15:24-16:40) + pochi centesimi Replicate |
| 17/12/2026 | Fucina, scaffale, fuoco animato, nuraghi ingranditi in blocchi | 1,20 $ Replicate + ~0,95 $ Vast (15:24-17:45) |
| 19/12/2026 | Santu Antine e Losa +30% con pietre del Nuraghe 2 + verifica/APK | ~0,12 $ Vast (22:12-22:40), nessun costo Replicate |
| 19/12/2026 | Fabbro animato + Tomba dei giganti + verifica/APK | 0,80 $ Replicate + ~0,15 $ Vast |
| 19/12/2026 | Nuraghi +20% e distanze +30% + verifica/APK | ~0,15 $ Vast, nessun costo Replicate |
| 20/12/2026 | Nuraghe 12 + Pozzo Su Tempiesu + Tomba 12 + bosco + verifica/APK | 1,20 $ Replicate + ~0,15 $ Vast |
| 20/12/2026 | Partenza nel bosco con sentiero + Pozzo Su Tempiesu +30% + verifica/APK | ~0,15 $ Vast, nessun costo Replicate |
| 20/12/2026 | Sacerdote al posto di Tani + Pozzo Santa Cristina + collisioni oggetti + verifica/APK | 0,80 $ Replicate + ~0,15 $ Vast |
| 20/12/2026 | Alberi Pino/Quercia/Ulivo (Poly Haven CC0) + verifica/APK | 1,60 $ Replicate (tentativi Rodin scartati) + ~0,44 $ Vast |
| 20/12/2026 | Interno visitabile Pozzo Santa Cristina (scala, tholos, vasca, acqua animata) + verifica/APK | nessun costo Replicate + ~0,32 $ Vast |
| 20/12/2026 | Revisione interno Pozzo Santa Cristina (ingresso frontale, pietra fedele, camera confinata) + verifica/APK | nessun costo Replicate + ~0,14 $ Vast (nuovo pod 66993809) |
| 20/12/2026 | Correzioni Pozzo Santa Cristina (uscita, pietra nuraghi, visuale/personaggio) + verifica/APK | nessun costo Replicate + ~0,15 $ Vast |
| 20/12/2026 | Nuraghe +30%/+40% + montagne e fiumi al perimetro + verifica/APK | nessun costo Replicate + ~0,30 $ Vast (stima) |
| 20/12/2026 | Cielo dinamico + ciclo giorno/notte + uccelli/aquile + falÃ² + verifica/APK | nessun costo Replicate + ~0,27 $ Vast |
| 27/12/2026 | Aree Torres, Arborea e Calari, mappa per Giudicato, visita, prima persona, inventario, Capanna2 + build 1.4.0, 1.5.0 e 1.6.0 (pod 68302802 0,10 USD/h) | ~0,70 $ Vast finora (credito 2,37 USD) |


---

## 6. Errori giÃ  pagati â€” non ripeterli

Elenco tecnico completo in `docs/RUNBOOK.md` Â§6. Qui solo quelli **di oggi**,
quelli che ci hanno fatto perdere tempo due volte:

| Errore | Regola |
|---|---|
| funzione PowerShell chiamata `Ssh` che usa `& ssh` | si richiama da sola (case-insensitive) â†’ `CallDepthOverflow`. Nome `RunSsh` e `& ssh.exe` |
| `2>&1` su ssh con `$ErrorActionPreference="Stop"` | l'avviso known-hosts diventa fatale e lo script muore a metÃ . `2>$null` + `Continue` |
| hashtable / JSON quotato a `powershell -File` | arriva come stringa: usare `-OptionsFile` con un `.json` |
| `-AsJson $true` a `powershell -File` | diventa `"true"` e la conversione fallisce: `-AsJson 1` |
| `key = $f $x` dentro un hashtable | errore di parsing: `key = ($f $x)` |
| pre-flight su PyPI/pytorch quando serve GitHub/Blender/Google | si misura **solo** ciÃ² che si scarica in quella sessione |
| `POST /interrupt` su ComfyUI | crash del server: `pkill -9` del runner e riavvio |
| modello GLB inserito senza numeri | scala, offset Y e rotazione 180Â° calcolati dal bbox, non a occhio |
| dichiarare "fatto" senza render | aprire sempre l'immagine prima di consegnare un asset |

I cinque errori storici (banda, sm_120, `price`, due pod, "fatto" senza output)
restano in `RUNBOOK.md` Â§6 e valgono ancora.

---

## 7. Backup (obbligatorio, oggi manca)

`git status -sb` dice `ahead 9`: **nove commit, gioco compreso, esistono solo su
questo PC.** A fine sessione:

```powershell
cd "C:\Users\Gian Mario\Documents\Progetto predefinito"
git push origin main
```

âš ï¸ Il remote attuale contiene il **token GitHub in chiaro** dentro `.git/config`.
Va sostituito con un credential helper e il token va ruotato su GitHub.

---

## 8. Definizione di "fatto"

- [ ] c'Ã¨ un output reale incollato (log, conteggio, file con dimensione)
- [ ] il percorso Ã¨ stato provato **per intero**, non solo l'avvio
- [ ] il costo Ã¨ stato misurato e segnato in Â§5
- [ ] i file sono scaricati sul PC (mai solo sul pod)
- [ ] `PROJECT_STATUS.md` aggiornato se cambia qualcosa
- [ ] pod distrutto, istanze residue = 0
| 21/12/2026 | Spiaggia/mare/fenicotteri + boschi con 2 ponti + Monte Pulchiana visitabile + verifica/APK | nessun costo Replicate + ~0,33 $ Vast (credito 6,06 -> 5,73 $; pod 66993809 distrutto) |
| 21/12/2026 | Fix piedi sentiero + vegetazione fitta + 5 Domus de Janas sul Monte Pulchiana + verifica/APK | nessun costo Replicate + ~0,29 $ Vast (credito 5,71 -> 5,42 $; pod 67100405 acceso) |
| 21/12/2026 | Fix alberi sui 2 ponti + 3 Domus de Janas 3D (Rodin + Hunyuan 3.1, pulizia Blender) + verifica/APK | 2,50 $ Replicate (5 Rodin + 1 Hunyuan) + ~1,09 $ Vast (credito 5,71 -> 4,62 $; pod 67100405 acceso) |
| 21/12/2026 | Domus de Janas inglobate nella roccia del monte + colori allineati + verifica/APK | nessun nuovo costo Replicate + ~0,22 $ Vast (credito 4,62 -> 4,40 $; pod 67100405 acceso) |
| 21/12/2026 | Interno camera sepolcrale seconda Domus + ingresso/uscita strisciando + verifica/APK | nessun costo Replicate + ~0,14 $ Vast (credito 4,13 -> 3,99 $; pod 67100405 acceso) |
| 21/12/2026 | Prima persona nella Domus + simboli alto rilievo + travi rosse/nere + verifica/APK | nessun costo Replicate + ~0,22 $ Vast (credito 3,99 -> 3,77 $; pod 67100405 acceso) |
| 21/12/2026 | Correzione soffitto camera sepolcrale (travi fitte rosse/nere + trave centrale) + verifica/APK | nessun costo Replicate + ~0,07 $ Vast (credito 3,77 -> 3,70 $; pod 67100405 acceso) |
| 21/12/2026 | Interno prima tomba (Tomba nuragica) con tunnel, prima persona, spirali rosse, seconda cella + verifica/APK | nessun costo Replicate + ~0,39 $ Vast (credito 3,70 -> 3,31 $; pod 67100405 acceso) |
| 21/12/2026 | Audit Fase 1 + Fase 2-3: InputMap, controller potenziato, sistema interazione/fisica, enigmi, progressione, Gameplay Playground + test/APK | nessun costo Replicate + ~0,11 $ Vast (credito 3,25 -> 3,14 $; pod 67100405 acceso) |
| 21/12/2026 | Fase 4 avanzata + Fase 6 avviata: 9 strumenti/icone, 4 animali/icone, inventario/equipaggiamento, usi Torcia/Vaso/Corda/Arco, 10 personaggi (Rodin+Blender), 5 props extra, Quest Manager/dialoghi/missione 'La prova del capotribu' + verifica/APK | ~4,00 $ Replicate (10 run Rodin) + ~0,25 $ Vast (spesa -17,03 -> -17,28 $; pod 67100405 acceso) |
| 21/12/2026 | Fase 4-6B: usi Martello/Ascia/Cesta/Tavola/Sacca, risorse legna/grano, 6 missioni secondarie, animali meet, medaglie 6, capitolo 1, enciclopedia progressiva, pausa con missioni + verifica/APK | nessun costo Replicate + ~0,09 $ Vast (spesa -17,28 -> -17,37 $; pod 67100405 acceso) |
| 22/12/2026 | Sistema audio completo: 94 OGG CC0+originali, 8 bus, musiche dinamiche, ambienti, passi, audio 3D con priorita', riverbero, componenti animali/interazione, impostazioni audio, AUDIO_SYSTEM.md + verifica/APK | nessun costo Replicate + ~0,19 $ Vast (spesa -17,37 -> -17,56 $; pod 67100405 acceso) |
| 22/12/2026 | Personaggi nel villaggio + scelta prima/terza persona + telefono in orizzontale + joystick virtuale semitrasparente + verifica/APK | nessun costo Replicate + ~0,32 $ Vast (credito 7,26 -> 6,94 $; nuovo pod 67295400 acceso) |
| 22/12/2026 | 4 animali realistici da animali2 (Rodin Gen-2 + rig quadrupede 18 ossa + animazioni idle/graze/walk/trot/run + icone) + movimento realistico AnimalActor + saluto personaggi (saluta riggati + procedurale statici) + verifica/APK | ~1,60 $ Replicate (4 run Rodin) + ~0,36 $ Vast (credito 6,94 -> 6,58 $; pod 67295400 acceso) |
| 22/12/2026 | Revisione prima missione 'Il mistero della sorgente perduta': macchina a stati, HUD tracker/suggerimenti/ricompense, grotta nord + cinghiale, sorgente provvisoria, vaso EMPTY/FULL, scorciatoia, consegna al Capotribu, distintivo Custode della sorgente + verifica/APK | nessun costo Replicate + ~0,34 $ Vast (credito 6,58 -> 6,25 $; pod 67295400 acceso) |
| 22/12/2026 | Missione 1 nel villaggio reale: menu rinominato, capanna con Capotribu seduto + animazione seduto + fumo, oggetti con pulsante MANO animato, torrente/grotta/enigma/sorgente/scorciatoia nel paesaggio, test dedicato + verifica/APK | nessun costo Replicate + ~0,63 $ Vast (credito 6,25 -> 5,61 $; pod 67295400 acceso) |
| 22/12/2026 | Missione 1 con elementi esistenti: seconda domus + fuoco per torcia + grotta interna + Pozzo Santa Cristina in vetta al sentiero; pulsante AZIONE; scelta vista obbligatoria; verifica/APK | nessun costo Replicate + ~0,25 $ Vast (credito 5,41 -> 5,16 $; pod 67295400 acceso) |

| 22/12/2026 | Terza revisione Missione 1: fuoco Pozzo sempre acceso, fuoco domus giorno/notte, vaso in camera seconda domus, bastone (10 strumenti), 5 cinghiali/2 mufloni/2 cervi, ponte antico rotto con tavola, Capotribu si alza e guarda; verifica/APK | nessun costo Replicate + ~0,44 $ Vast (credito 5,16 -> 4,72 $; pod 67295400 acceso) |

| 22/12/2026 | Quarta revisione: animali su sentiero/terreno con fuga e sguardo, 13 fuochi su 6 zone (4 sempre accesi ~31%), torcia da tutti i fuochi, Capotribu con gambe/piedi visibili, asset 3D+blend da oggetti2 (corda, tavola, torcia, vaso, ponte antico) + verifica/APK | ~2,00 $ Replicate (5 run Rodin, stima) + ~0,57 $ Vast (credito 4,72 -> 4,15 $; pod 67295400 acceso) |

| 22/12/2026 | Quinta revisione: ponte antico solo modello 3D senza rampe, salto per salire, varco 5,6 m con tavola 6,2 m, caduta in acqua e ritorno a 10 s dal ponte, Capotribu in piedi davanti al fuoco che si gira/muove/parla + verifica/APK | nessun nuovo costo Replicate + ~0,40 $ Vast (credito 4,15 -> 3,75 $; pod 67295400 acceso) |

| 22/12/2026 | Sesta revisione: casa del pastore 3D + 5 pecore, domus buie con torcia, ponte antico fedele all'immagine (fiume ristretto, niente stiramenti), camminata 3,0 -> 4,3 m/s dopo 4 s con headbob, mano 3D realistica (bracciale in pelle/pelliccia) che tiene l'oggetto + verifica/APK | ~0,80 $ Replicate (2 run Rodin, stima: casa + mano) + ~0,38 $ Vast (credito 3,75 -> 3,37 $; pod 67295400 acceso) |

| 22/12/2026 | Settima revisione: interno casa pastore visitabile + fumo + madre/bambino + contadino con zappa e 'Chi è?', Pozzo notte buio con luna piena dall'oculo, fuochi notturni sulle torri, Santu Antine e Losa +30%%, HUD con barra Energia/avviso/audio drammatico, pulsante MAPPA con mappa fullscreen e obiettivi lampeggianti, STRUMENTI piu' grande, versione/FPS sotto joystick, barra di caricamento dal menu + verifica/APK | ~0,40 $ Replicate (1 run Rodin, stima: madre con bambino) + ~0,74 $ Vast (credito 3,37 -> 2,63 $; pod 67295400 acceso) |

| 23/12/2026 | Ottava revisione: contadino con zappa da immagine Desktop (ContadinoZappa.glb, 8 animazioni incl. zappa), barra di caricamento fluida (niente blocco al 25%%) + verifica/APK | ~0,40 $ Replicate (1 run Rodin, stima) + ~0,45 $ Vast (credito 2,57 -> 2,12 $; pod 67498894 acceso) |


| 23/12/2026 | Nona revisione: nuraghe monotorre visitabile (camera a tholos con lastre, portale, finestrino, nicchie, scala in pietra 25 gradini, terrazza sommitale con merli e panorama), ritocchi contadino/zappa, pecore in piano, Energia -15%/-25%, chiusura automatica inventario + verifica/APK 275,2 MB | 0 \$ Replicate + ~0,78 \$ Vast (credito 2,12 -> 1,34 \$; pod 67498894 acceso) |

| 23/12/2026 | Decima revisione: interni visitabili per Nuraghe 2 e 12 (cloni monotorre) e per Santu Antine (4 camere, 3 corridoi, scale, terrazza grande) e Losa (2 camere, scala, terrazza grande) + verifica/APK 277,6 MB | 0 $ Replicate + ~0,65 $ Vast (spesa totale -23,66 -> -24,31 $; pod 67498894 acceso) |

| 23/12/2026 | Undicesima revisione: ingresso Santu Antine/Losa sulla porta vera del modello, salto doppio (doppio tocco, altezza doppia), nuovo contadino con zappa (`ContadinoZappatore.glb`) + "Aiuto contadino" in piazza, 6 oggetti 3D della casa del pastore al posto dei vecchi procedurali, fumo capanna potenziato senza colonna/fiamma gialla, prima camera Santu Antine ocra con 6 spirali bianche + verifica/APK 306,8 MB | ~3,20 $ Replicate (8 run Rodin riusciti: 2 contadino + 6 oggetti; falliti E003 non addebitati; stima ~0,40 $/run) + ~1,21 $ Vast (spesa totale -24,31 -> -25,52 $; credito 4,48 $; pod 67498894 distrutto, istanze residue 0) |

| 23/12/2026 | Dodicesima revisione: contadino e tessitrice riggati/animati (walk/zappa/tessere), madre reattiva dentro casa, contadino di notte al fuoco + pecore nascoste, 2 tavoli con 4 cibi raccoglibili in inventario, giaciglio per dormire, 5 vasi in angolo, Santu Antine con cortile all'aperto e 2 corridoi al piano terra / camere singole ai piani, trasparenza uscite casa-nuraghi-domus, erba secca alta e cespugli lontano + verifica/APK 337,5 MB | ~3,60 $ Replicate (9 run Rodin: 7 cibo + 2 T-pose scartati) + ~0,80 $ Vast (spesa totale -25,52 -> -26,32 $; credito 3,68 $; pod 67572043 acceso) |

| 23/12/2026 | Tredicesima revisione (fix crash telefono): ottimizzazione import texture (VRAM ETC2/S3TC, 68 a 1024 px + 187 a 512 px, normal map compresse: 248,5 -> 93,4 MB), griglia spaziale occupazione e meno tentativi erba/cespugli (avvio 21,3 -> 7,15 s, picco RAM 1136 -> 394 MB), export release + verifica/APK 181,0 MB | 0 $ Replicate + ~0,47 $ Vast (spesa totale -26,32 -> -26,79 $; credito 3,21 $; pod 67572043 acceso) |
| 23/12/2026 | Quattordicesima revisione: energia -9%/-16%, riposo 10 s +20% con cooldown 5 min, cibo +70%, giaciglio 100%, reset a 0%; torcia solo a fuochi accesi; pickup capanna torcia+vaso e nuraghe tavola+pagnotta; clone casa pastore vicino fiume/Nuraghe 12 con recinto 8 pecore + 5 fuori; 6 pecore in villaggio e 15 cinghiali notturni con 15 percorsi ad anello sul perimetro; cinghiale seconda domus (-5%/10 s, torcia/bastone, focolare in casa); collisione muri Pozzo; nuova madre riggata; audio notte pauroso e ambiente senza uccellini; 3 fonti nuragiche 3D (+30% cliccando); focolai esterni con modello 3D FocolareRustico; suggerimenti aggiornati + verifica/APK 184,2 MB | ~1,20 $ Replicate (3 run Rodin: madre, fonte, focolare; stima ~0,40 $/run) + ~0,84 $ Vast (spesa totale -26,79 -> -27,63 $; credito 3,21 -> 2,37 $; pod 67572043 acceso) |
| 26/12/2026 | Pubblicazione 1.0.0: export Web HTML5 single-thread + APK release firmato `it.historiakids.game` (keystore nuova), upload su R2 bucket `historia-app` con CORS verificato, test Web live in Chrome headless 0 errori | ~0,27 $ Vast (credito 5,57 -> 5,31 $; include 2 pod guasti distrutti; pod 68146205 acceso) |
| 26/12/2026 | Qualità grafica Web Prestazioni/Normale (solo Web): niente ombre, cielo leggero, culling distanza, luci attenuate, erba dimezzata, scala 3D 0,68; test + export Web 191 MB e upload R2 | ~0,27 $ Vast (credito 5,10 -> 4,83 $; include vari tentativi pod falliti; pod 68159437 acceso a 0,467 $/h) |
| 26/12/2026 | Seconda ottimizzazione Web Prestazioni: scala 3D 0,55 + max 30 FPS, culling 24-95 m, luci raggio 4-5 m, particelle 35%, niente uccelli, cinghiali 5, ciclo a 2 Hz, radiance 32 px, niente riflessi/nebbia/riverberi; GUT 43/43 + export Web caricato su R2. Diagnosi PC utente: Chrome usa Microsoft Basic Render Driver (software) | pod 68159437 acceso (~0,44-0,47 $/h) |
| 26/12/2026 | Modalità Ultra-compatibile Web con auto-rilevamento renderer software + avviso nel menu: scala 3D 0,35 + max 20 FPS, culling 16-48 m, erba 18%, particelle 15%, luci 1,5-2 m, niente nuvole/uccelli, 3 cinghiali; test GUT verdi + export Web caricato su R2 | pod 68159437 acceso (~0,44-0,47 $/h) |
| 26/12/2026 | Visita Divulgativa (?modo=visita Web + voce menu APK 1.1.0): 12 guide ai monumenti, HUD visita, audio pronto; APK 1.1.0 firmato 193,4 MB + Web 191 MB; portale `/visita` con login obbligatorio su `/gioca`, `/scarica`, `/visita` | pod 68159437 acceso (~0,44-0,47 $/h) |
| 27/12/2026 | Build 1.2.0: Android default prima persona, niente scelta vista all'avvio missione, Visita con scelta Luca/Sofia e 12 guide animate che si girano e salutano; APK 1.2.0 (versionCode 3) + Web caricati su R2; test GUT 43/43 e TEST_VISITA_OK 25 controlli | pod 68219757 RTX 5060 Ti acceso (0,095 $/h) |
| 27/12/2026 | Build 1.5.0: area Arborea (due montagne ai lati opposti, 8 domus, 2 nuraghi in vetta, insediamento, case, fonti, orizzonte dedicato, mappa); Web zip 137.772.278 byte + APK 193.628.239 byte versionCode 14; upload R2, portale `.env` 1.5.0; test GUT 44/44, test_arborea 59 controlli, test_torres 36, test_visita 33, test_missione_villaggio OK | ~0,10 $ Vast aggiuntivi (credito 2,63 -> 2,53 USD; pod 68302802 acceso, da spegnere solo su permesso) |
| 27/12/2026 | Build 1.6.0: area Calari (Monte Calari a mesa, 1 sentiero, 2 domus visitabili, 2 fonti +30% energia, Pozzo di Santa Cristina, Nuraghe 12 in vetta, insediamento, 28 capanne, case, 3 fonti, orizzonte dedicato, mappa); Web zip 138.492.778 byte + APK 194.309.947 byte versionCode 15; upload R2, portale `.env` 1.6.0; test GUT 44/44 (730 asserzioni), test_calari 51, test_arborea 59, test_torres 36, test_visita 33, test_missione_villaggio OK | ~0,16 $ Vast aggiuntivi (credito 2,53 -> 2,37 USD; pod 68302802 acceso, da spegnere solo su permesso) |
| 27/12/2026 | Build 1.7.0: Calari completa (Nuraghe Losa visitabile in vetta, 2 fuochi sempre accesi + capanna visitabile all'ingresso, 2 fiumi sul sentiero: doppio salto il primo, Tavola il secondo, 5 cinghiali aggressivi in giro, animali di montagna) + fauna/torcia/bastone allineati alla Gallura in Torres, Arborea e Calari; fix uscita domus; Web zip 137.917.230 byte + APK 193.782.119 byte versionCode 17; upload R2, portale `.env` 1.7.0 (commit `9aa8935`); test GUT 44/44 (730 asserzioni), test_calari 65, test_fauna_aree 27, test_arborea 59, test_torres 36, test_visita 33, test_missione_villaggio OK | ~0,11 $ Vast aggiuntivi (credito 2,29 -> 2,18 USD; pod 68302802 acceso, da spegnere solo su permesso) |
| 27/12/2026 | Build 1.8.0: avvio rapido e caricamento reale progressivo (barra 0-85% loader reale + 85-100% costruzione mondo a fasi), ottimizzazione terreni/sentieri/vegetazione (Torres 11,9->0,63 s, Arborea 22,6->1,19 s, Calari 20,7->1,45 s, Gallura 3,36->1,38 s), fuochi spostati in vetta all'ingresso di Losa, tavolino con bastone e pane nella capanna d'ingresso, torcia+fuoco fuori dalla prima domus, 5 cinghiali Calari con inseguimento max 5 s; Web zip 137.941.245 byte + APK 193.811.360 byte versionCode 18; upload R2, portale `.env` 1.8.0 (commit `c481a4b`); test GUT 44/44 (730 asserzioni), test_phase1 13 gruppi, test_caricamento OK, test_calari 68, test_fauna_aree 28, test_arborea 59, test_torres 36, test_visita 33, test_missione_villaggio OK, test_santu_ingresso OK | ~0,18 $ Vast aggiuntivi (credito 2,18 -> 2,00 USD; pod 68302802 acceso, da spegnere solo su permesso) |
| 27/12/2026 | Build 1.9.0: sistema unico Monete del Tempo (`coins_earned`, ricompense una tantum, migrazione salvataggi), 1 distintivo per missione (`MedalCatalog.BADGE_BY_QUEST`) + sezione Distintivi in Collezione, 16 nuove missioni (5 Torres, 5 Arborea, 5 Calari, 1 Gallura spiaggia) con NPC/oggetti/punti interattivi, suggerimenti progressivi hint1-3 + tracker HUD secondarie + report_struggle con testo esplicito dopo errori ripetuti; Web zip 138.000.955 byte + APK 193.873.393 byte versionCode 19; upload R2, portale `.env` 1.9.0 (commit `bf8bf2a`); test GUT 44/44 (730 asserzioni), test_phase1 13 gruppi, test_caricamento OK, test_visita 33, test_torres 36, test_arborea 59, test_calari 68, test_fauna_aree 28, test_missioni_aree 11, test_playground OK, test_santu_ingresso OK, test_missione_villaggio OK | ~0,07 $ Vast aggiuntivi (credito 1,84 -> 1,77 USD; spesa totale -33,16 -> -33,23 USD; pod 68302802 acceso, da spegnere solo su permesso) |
| 27/12/2026 | Build 2.0.0: voce Help nel menu iniziale (spiegazione completa di missioni, monete, punteggi, distintivi, suggerimenti, comandi, energia + progressi), Percorso 5 missioni sequenziali 1->5 in ogni Giudicato (Missione 1 automatica, blocco e sblocco successiva, principale Gallura = Missione 5), missioni completate mostrate in HUD/pausa/Collezione/Help (X/20 + riepilogo per area); Web zip 138.010.252 byte + APK 193.885.681 byte versionCode 20; upload R2, portale `.env` 2.0.0 (commit `7e16c69`); test GUT 44/44 (730 asserzioni), test_phase1 13 gruppi, test_caricamento OK, test_visita 33, test_torres 36, test_arborea 59, test_calari 68, test_fauna_aree 28, test_missioni_aree 18, test_playground OK, test_santu_ingresso OK, test_missione_villaggio OK | ~0,06 $ Vast aggiuntivi (credito 1,77 -> 1,71 USD; spesa totale -33,23 -> -33,29 USD; pod 68302802 acceso, da spegnere solo su permesso) |
| 01/01/2027 | Build 2.1.1: riquadro missione con SCOPO DELLA MISSIONE + OBIETTIVO ATTUALE + COSA FARE (passi espliciti `[x]`/`>`/`[ ]`) + suggerimento + ricompensa; frecce guida dorate nel mondo dopo 120 s sullo stesso passo (o 2 s dopo 2 errori) con distanza e colonna luminosa; oggetti delle missioni storiche Gallura aggiunti nel villaggio; FIX INTERNO POZZO DI SANTA CRISTINA A CALARI (foro ruotato nel prato/collisione, prima coperto dal piano a y=0); Web zip 138.036.783 byte + APK 193.910.432 byte versionCode 22; upload R2, portale `.env` 2.1.1 (commit `b93404d`); test checker 0 errori/1 warning (1008 file), compile 220 script/0 rotti, GUT 44/44 (730 asserzioni), test_missioni_aree 25, test_playground OK, test_missione_villaggio OK, test_caricamento OK, test_visita 33, test_torres 36, test_arborea 59, test_calari 68, test_fauna_aree 28, test_phase1 13, test_santu_ingresso OK | ~0,24 $ Vast (credito 6,70 -> 6,46 USD; spesa totale -33,30 -> -33,54 USD; pod 69426119 acceso, da spegnere solo su permesso) |

| 01/01/2027 | Build 2.2.0: 332 suoni Kenney CC0 + 10 musiche/5 ambienti/12 rumori generati; musica dinamica per area/zona/scena e rumori ambientali 3D; rinomina costruzioni (Nuraghe Monotorre 1/2/12, Nuraghe Trilobato, Nuraghe Quadrilobato, Capanna 1/2, Casa del Pastore, Pozzo Sacro Cristina, Pozzo Tempiesu); monumenti mancanti aggiunti in Torres, Arborea e Calari (tombe dei giganti 1/2, pozzi, Nuraghe Trilobato, Nuraghe Monotorre 1/12, Domus necropoli); Web zip 142.435.360 byte + APK 199.623.464 byte versionCode 23; upload R2, portale .env 2.2.0 (commit  72b055); test checker 0 errori/1 warning (1369 file), compile 221 script/0 rotti, GUT 44/44 (947 asserzioni), test_phase1 13, test_missioni_aree 25, test_playground OK, test_missione_villaggio OK, test_caricamento OK, test_visita 33, test_torres 37, test_arborea 59, test_calari 69, test_fauna_aree 28, test_santu_ingresso OK | ~0,22 $ Vast (credito 6,46 -> 6,24 USD; spesa totale -33,54 -> -33,76 USD; pod 69426119 acceso, da spegnere solo su permesso) |

| 01/01/2027 | Build 2.2.3: freccia guida piccola gialla e testo ridotto; energia 0 e cadute nel fiume riportano al punto di partenza senza azzerare la missione e con oggetti (grano, strumenti, ponti) reinseriti; salvataggio su chiusura/pausa e pulsante Continua; Pintadere 3D collezionabili (Torres 33, Arborea 33, Calari 36, Gallura 52) con icona e contatore HUD e salvataggio; pioggia dinamica ogni ~13 min di giorno (-5% energia ogni 5 s allo scoperto, riparo negli interni, amb/mus pioggia); Web zip 144.208.687 byte + APK 201.407.424 byte versionCode 26; upload R2, portale .env 2.2.3 (commit 8a3b3a); test checker 0 errori/1 warning (1382 file), compile 224 script/0 rotti, GUT 44/44 (949 asserzioni), test_phase1 PASS, test_missioni_aree 38, test_playground OK, test_missione_villaggio OK, test_caricamento OK, test_visita 33, test_torres 37, test_arborea 59, test_calari 69, test_fauna_aree 28, test_santu_ingresso OK | ~0,32 $ Vast (credito 6,24 -> 5,92 USD; spesa totale -33,76 -> -34,08 USD; pod 69426119 acceso, da spegnere solo su permesso) |

| 01/01/2027 | Build 2.2.4: missioni con qualunque oggetto posseduto in tutte le aree (`collect_tool` sincronizzato con inventario, `azioni_fatte` salvate e riconosciute, azioni riutilizzabili, effetti sul Vaso, FonteNuragica con acqua per R/E); fix rimosso MassoRetroCasaPastore sul monte in Gallura; +200 Pintadere sparse per area (Torres 233, Arborea 233, Calari 236, Gallura 252); Web zip 143.504.291 byte + APK 200.920.020 byte versionCode 27; upload R2, portale .env 2.2.4 (commit ff34aeb); test checker 0 errori/1 warning (1382 file), compile 224 script/0 rotti, GUT 44/44 (949 asserzioni), test_phase1 PASS, test_missioni_aree 44, test_playground OK, test_missione_villaggio OK, test_caricamento OK, test_visita 33, test_torres 37, test_arborea 59, test_calari 69, test_fauna_aree 28, test_santu_ingresso OK | ~0,27 $ Vast (credito 5,92 -> 5,65 USD; spesa totale -34,08 -> -34,35 USD; pod 69426119 acceso, da spegnere solo su permesso) |

| 02/01/2027 | Build 2.3.0: ambienti e musiche distinti per i 4 Giudicati (`AreaAmbiente`, pioggia Torres 420 s / Arborea 660 s / Calari 780 s / Gallura 1080 s, Torres bosco fitto + erba alta verde + 2 fiumi e suono torrente, Arborea prati verde-oro e chiome autunnali, Calari prato secco giallo-ocra, Gallura nuova musica villaggio); pintadere ruotate con disegno verso l'alto; fix braciere grigio accanto ai focolari di Torres/Gallura; Web zip 143.749.036 byte + APK 201.170.293 byte versionCode 29; upload R2, portale .env 2.3.0 (commit 137c1eb); test checker 0 errori/1 warning (1385 file), compile 225 script/0 rotti, GUT 44/44 (950 asserzioni), test_phase1 PASS, test_missioni_aree 49, test_torres 37, test_arborea 59, test_calari 69, test_fauna_aree 28, test_visita 33, test_playground/test_caricamento/test_missione_villaggio/test_santu_ingresso OK | ~0,31 $ Vast (credito 5,65 -> 5,34 USD; spesa totale -34,35 -> -34,66 USD; pod 69576708 acceso, da spegnere solo su permesso) |

| 02/01/2027 | Build 2.3.2: +100 Pintadere per Giudicato e 3 per monumento (nuraghi con 3 stanza + 3 scala + 3 terrazza), punto luminoso obiettivo sulla mappa, bussola HUD a sinistra di MAPPA, autosalvataggio immediato su ogni avanzamento di punteggi/missioni/inventario/pintadere, sincronizzazione punteggi e missioni nell'account online (Supabase user_metadata + game_scores, pannello in gioco e portale); Web zip 143.778.212 byte + APK 201.195.191 byte versionCode 31; upload R2, portale .env 2.3.2 (commit 87e835d); test checker 0 errori/1 warning (1389 file), compile 227 script/0 rotti, GUT 44/44 (954 asserzioni), test_phase1 PASS, test_missioni_aree 55, test_missione_villaggio OK, test_torres 37, test_arborea 59, test_calari 69, test_fauna_aree 28, test_visita 33, test_playground/test_caricamento/test_santu_ingresso OK | ~0,33 $ Vast (credito 5,34 -> 5,01 USD; spesa totale -34,66 -> -34,99 USD; pod 69576708 acceso, da spegnere solo su permesso) |
