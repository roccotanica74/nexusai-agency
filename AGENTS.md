# AGENTS.md — regole vincolanti per chi lavora su questo repository

Questo file è **la prima cosa da leggere** in ogni sessione, prima di qualsiasi
comando. Non è documentazione: sono regole. Se una regola non è verificata con un
output reale, il lavoro non è fatto.

## 1. Prima di toccare qualsiasi cosa

1. Leggi `HistoriaKids/docs/PROCEDURA.md` (procedura standard completa).
2. Leggi `HistoriaKids/docs/RUNBOOK.md` §6 (errori già pagati: non si ripetono).
3. Esegui `C:\llm\stato.ps1` per sapere credito Vast e pod accesi.

## 2. Come si lavora su HistoriaKids (non si cambia)

- **Godot 4.8 e Blender 4.5.9 girano su pod Vast**, non sul PC dell'utente.
  Non proporre installazioni locali: la scelta è deliberata.
- **Gli asset 3D da immagine si generano su Replicate** (`hyper3d/rodin`), non su pod.
- **Un solo pod acceso alla volta.** Si accende con `pod_up.ps1`.
- **Vast può restare in `loading` 6-8 minuti** (pull immagine): aspettare almeno
  **9 minuti** prima di dire "non parte". Mai modificare uno script mentre è in
  esecuzione: il processo usa il codice vecchio finché non lo si ferma e rilancia.
- 🔴 **MAI distruggere il pod di iniziativa.** Prima si CHIEDE il permesso
  all'utente, ogni volta, anche se la sessione sembra finita e anche se costa.
  `pod_down.ps1` senza `-Confermo` non distrugge nulla: elenca e si ferma.
  Vale anche per "riavvio", "ricreo più economico", "libero lo storage".
- **Mai installare senza pre-flight di banda** sui server che si useranno davvero.

## 3. Comandi standard

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_up.ps1        # accende + installa
powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_verifica.ps1  # import+test+shot+APK
powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_apk.ps1       # solo APK
powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_render.ps1 -Glb <file> [-Rig]
powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_down.ps1      # spegne tutto
```

## 4. Regole di scripting (ognuna è costata un errore reale)

### PowerShell

- **Mai chiamare una funzione `Ssh`**: PowerShell non distingue maiuscole e
  `& ssh` dentro `function Ssh` richiama sé stessa → `CallDepthOverflow`.
  Usare `function RunSsh` e `& ssh.exe`.
- **Mai `2>&1` sulle chiamate a ssh/scp** con `$ErrorActionPreference = "Stop"`:
  l'avviso "Permanently added to known hosts" diventa un errore fatale e lo script
  muore a metà. Usare `2>$null` e `$ErrorActionPreference = "Continue"`.
- **Mai passare hashtable o JSON quotato a `powershell -File`**: arriva come
  stringa. Scrivere le opzioni in un file `.json` e passare `-OptionsFile`.
- **Mai `-Flag $true` a uno script lanciato con `-File`**: diventa la stringa
  `"true"` e la conversione fallisce. Usare `-Flag 1`/`-Flag 0` o `[bool]` con
  valore numerico.
- **In un hashtable PowerShell** non si scrivono comandi: `key = $f $x` dà errore
  di parsing. Usare `key = ($f $x)` o una variabile prima.

### Comandi remoti sul pod

- **Mai `scp -r` di una cartella con molti file**: misurato **1 KB/s** effettivo
  (159 file, 2 MB in 6 minuti) contro **1 MB/s** di un singolo archivio.
  Si crea un tar e si trasferisce **un solo file**:
  `tar.exe -czf proj.tgz --exclude=.godot --exclude=.import -C <cartella> .`
  poi `scp proj.tgz` e sul pod `tar xzf`. 12,7 MB in 13 secondi.
- `scp -r <cartella>:/work/` crea una **sottocartella** (`/work/<nome>`): il percorso
  del progetto sul pod è `/work/godot`, e va tenuto uguale in tutti gli script.
- Comandi complessi → **base64**: `echo <b64> | base64 -d > /root/job.sh; bash /root/job.sh`.
  Mai heredoc annidati dentro stringhe PowerShell.
- Script `.sh` scritti su Windows → togliere i `\r` prima di eseguirli.
- `pkill -f "<pattern>"` con il pattern dentro il comando uccide la propria shell:
  usare il PID o `[p]attern`.
- **Mai `POST /interrupt`** su ComfyUI durante un nodo pesante: lo manda in crash.

### Godot

- Tipi espliciti su `load()`; `data` va impostata **prima** di `add_child`.
- Interactables `layer=1 mask=0`, player `InteractionArea mask=1`.
- Ogni export: `mkdir` della cartella di destinazione, `exclude_filter="addons/gut/*"`.
- Modelli esterni: verificare **scala, base a terra e verso** con i numeri, non a occhio
  (per Luca: scala 0,759 · offset Y 0,651 · rotazione 180° sull'asse Y).

### Asset 3D

- Prima di dichiarare riuscito un asset: `glb_info.ps1` + **render** guardato.
- Le immagini per Rodin: un solo oggetto, sfondo semplice, soggetto > 50% dell'inquadratura.

## 5. Skill di sviluppo (Gamedev Agent Skills)

Installate in `.agents/skills/` (commit `b673603e9cbb12c02bf8efe8f21881bbfeeae2e5`,
Apache-2.0, `skills-lock.json` alla radice). Il pacchetto contiene 82 skill per 12
motori: caricare **solo** quelle pertinenti al compito (Godot + trasversali).
Le priorità del progetto sono in `HistoriaKids/docs/ANALISI-2026-12-15.md` §1.

Regole pratiche:

- prima di consegnare modifiche a scene/script: `check_godot_project.py`
  (percorsi `res://`) e `check_scripts_compile.gd` (compilazione), più i test
- niente `godot-multiplayer`, niente multiplayer/combattimento/RPG
- usare `game-loop` in modalità **Arcade** (max 8 cicli per attività)
- dopo ogni consegna: aggiornare `PROJECT_STATUS.md` e il documento di analisi

## 6. Definizione di "fatto"

- output reale incollato (log, conteggio, dimensione file)
- percorso provato per intero, non solo l'avvio
- costo misurato e segnato in `PROCEDURA.md` §5
- file scaricati sul PC (mai solo sul pod)
- `PROJECT_STATUS.md` aggiornato se cambia qualcosa
- pod distrutto, istanze residue = 0
