# RUNBOOK OPERATIVO — HistoriaKids / pod GPU

Documento da **rileggere prima di ogni operazione su pod**. Se un passo non è
verificato con un output reale, non è fatto.

---

## 0. Regola d'oro

> **Prima la banda. Poi il disco. Poi la GPU. Solo alla fine si installa.**

Un host con 130 B/s sembra funzionante (SSH risponde, GPU c'è) ma brucia 20 minuti
e dollari. Il test costa 15 secondi.

---

## 1. CHECKLIST PRE-FLIGHT (obbligatoria, ogni nuovo pod)

- [ ] **1.1 Banda** — testare **i server da cui si scarica davvero**:
      `files.pythonhosted.org` (PyPI) e `huggingface.co`.
      ```bash
      timeout 15 curl -sL -o /dev/null -w 'PYPI %{speed_download}\n' -r 0-52428799 <url wheel torch su files.pythonhosted.org>
      timeout 15 curl -sL -o /dev/null -w 'HF %{speed_download}\n' -r 0-52428799 \
        https://huggingface.co/camenduru/dinov3-vitl16-pretrain-lvd1689m/resolve/main/model.safetensors
      ```
      **Soglia: ≥ 5 MB/s su PyPI, ≥ 3 MB/s su HF.** Sotto → distruggere e cambiare host.
      **Non** usare `download.pytorch.org` come unico test: su 3 host 5090 è risultato
      a 500-1400 B/s mentre HF andava a 46-76 MB/s (CDN strozzata, non è la rete
      dell'host). Per questo torch si installa **da PyPI**: `torch==2.9.1` porta già
      CUDA 12.8 (`nvidia-*-cu12==12.8.x`), 858 MB.
- [ ] **1.2 GPU** — modello e VRAM reali (`nvidia-smi --query-gpu=name,memory.total`)
- [ ] **1.3 Architettura** — se si usano wheel precompilate, l'architettura deve
      combaciare con quella dentro i `.so` (vedi §4.10: per TRELLIS.2 **sm_120**,
      quindi RTX 5090; NON 4090, NON A6000, NON H100)
- [ ] **1.4 Disco** — libero ≥ dimensione dei pesi + 15 GB (`df -h /`)
- [ ] **1.5 Istanza on-demand** — `is_bid = false` (mai passare `price` nella creazione)
- [ ] **1.6 Python** — versione compatibile con le wheel (3.12 per Trellis cp312)

Se uno dei punti fallisce → **distruggere il pod subito**, non "provare lo stesso".

---

## 2. Creazione pod (Vast)

- immagine: `vastai/base-image:cuda-12.9.2-auto` (tag esplicito, `latest` non esiste)
- corpo richiesta: `client_id, image, disk, runtype=ssh, label, onstart` — **senza `price`**
- disco: ≥ 80 GB (TRELLIS: 16 GB pesi + 10 GB torch + resto)
- dopo la creazione verifica `is_bid == false`
- attesa `running` con polling ogni 6 s, max 5 min; se `exited`/`error` → distruggi

---

## 3. Comandi remoti (evitare gli errori di quoting)

- comandi complessi → **base64**: `echo <b64> | base64 -d > /root/job.sh; bash /root/job.sh`
- script locali `.sh` → converte CRLF in LF prima di eseguirli (`-replace "`r",""`)
- **mai** `pkill -f "<pattern>"` se il pattern compare nel comando stesso
  (uccide la propria shell): usare PID, oppure `pkill -f "[p]attern"` con il comando
  che non contiene la stringa letterale
- max 1 connessione ogni 2-3 minuti; un comando per sessione con tutto dentro
- `timeout` su ogni operazione lunga

---

## 4. TRELLIS.2 su pod (procedura verificata a metà, con trappole)

1. `python3 -m venv`, pip install `torch==2.9.1 torchvision torchaudio` **da PyPI**
   (non dall'indice pytorch: vedi §1.1)
2. ComfyUI + `custom_nodes/ComfyUI-Trellis2`
3. wheel Linux **una per una con `--no-deps`** (altrimenti `ResolutionImpossible`)
   - servono anche: `trimesh`, `plyfile`, `zstandard`, `easydict`
4. pesi: `microsoft/TRELLIS.2-4B` (pubblico, 16 GB) in `models/microsoft/TRELLIS.2-4B`
5. DINOv3: repo **ufficiale** `facebook/dinov3-vitl16-pretrain-lvd1689m`
   (gated: accesso approvato, token in `/root/.hf_token`, **mai** nel repository)
   in `models/facebook/dinov3-vitl16-pretrain-lvd1689m`.
   Senza token: mirror `camenduru/dinov3-vitl16-pretrain-lvd1689m`
6. patch obbligatoria `trellis2/modules/image_feature_extractor.py`
   (`transformers` 5.x non ha `rope_embeddings` → usare il forward del modello)
7. immagine di input: **RGBA** (RGB → `IndexError` in PreProcessImage)
8. workflow UI → API: il convertitore deve consumare il widget anche quando l'input
   è collegato (altrimenti i valori slittano e la validazione fallisce)
9. `Trellis2LoadModel`: `backend = sdpa` (flash_attn non installato)
10. **architettura — verifica obbligatoria, 10 secondi**:
    ```bash
    for so in $(find venv -name "*.so" | grep -iE "o_voxel|flex_gemm|cumesh|nvdiffrast"); do
      echo "$so -> $(strings $so | grep -oE 'sm_[0-9]+' | sort -u | tr '\n' ' ')"
    done
    ```
    Esito reale delle wheel `wheels/Linux/Torch291` (13/12/2026):

    | estensione | architetture dentro il binario | note |
    |---|---|---|
    | `o_voxel/_C` | **sm_120** | "Fast Tiled Decoding" |
    | `flex_gemm/kernels/cuda` | **sm_120** | convoluzioni sparse |
    | `nvdiffrast` | **sm_120**, sm_20/30/70 | rasterizzazione |
    | `cumesh/_C` | **sm_86** | remesh: **rotto su Blackwell**, il repo ha `blackwell_fix.py` (usato da `nodes.py:6094`) |
    | `cumesh/_cubvh`, `custom_rasterizer` | sm_35…sm_90 | ok |

    **Conclusione: le wheel sono per Blackwell (sm_120).** Servono
    **RTX 5090 / 5080 / 5070** (32 GB di VRAM sulla 5090). Su 4090 (sm_89),
    A6000 (sm_86) e anche H100 (sm_90) si ottiene `no kernel image`
    **non è un problema di configurazione: è il binario.**
    Da qui: 24 GB non bastano e su Blackwell il remesh va in fallback CPU.
11. **`conv_backend`**: con le wheel sm_120 usare `flex_gemm` (default).
    `spconv` serve solo se si compila per altre architetture.
12. **`low_vram = True`** obbligatorio su 24 GB: con la cascata HR il decoder va in
    `torch.OutOfMemoryError` dopo ~25 minuti (memoria sprecata).
13. **Non usare `POST /interrupt`** su un nodo pesante: manda in crash ComfyUI
    (il server sparisce, poi ogni chiamata dà `Connection refused`). Per fermare un
    job: `pkill -9 -f "trellis_run.py"` **e** riavvio pulito del server.
14. Prima di ogni generazione: verifica `health=200` **e** `pkill -9` di eventuali
    istanze zombie; avviare con `PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True`
15. Un crash del server **non** si vede dal pod: `nvidia-smi` a 0 % e 200 MiB è il
    sintomo. Controllare sempre `nvidia-smi` insieme a `health`.

---

## 5. Definizione di "fatto"

Prima di dire che qualcosa funziona:

- [ ] ho un **output reale** incollato (JSON, log, dimensione file, fps)
- [ ] ho provato il **percorso completo**, non solo l'avvio
- [ ] ho misurato il **costo** sostenuto
- [ ] ho salvato i file sul PC (mai solo sul pod)
- [ ] ho aggiornato `PROJECT_STATUS.md` / `HANDOFF.md` se cambia qualcosa

Mai dire "dovrebbe funzionare", "installato", "pronto" senza la riga di output.

---

## 6. Errori già fatti (non ripetere)

| # | Errore | Regola |
|---|---|---|
| 1 | installato 16 GB su host da 133 B/s | **banda prima** |
| 2 | wheel su A6000 (sm_86) | verificare architettura vs wheel |
| 3 | `pkill -f "serve.py"` che uccide la shell | PID o `[s]erve.py` senza stringa letterale |
| 4 | `var x := load(...)` in GDScript 4.8 | tipi espliciti |
| 5 | `data` impostata dopo `add_child` | impostare prima |
| 6 | layer/mask Area3D incoerenti | layer 1 oggetti, mask 1 player |
| 7 | export senza `mkdir` della cartella | creare sempre la directory |
| 8 | Gut incluso nell'APK | `exclude_filter` |
| 9 | screenshot con `--headless` | xvfb + `call_deferred` |
| 10 | Terrain3D su web | GDExtension non supportata |
| 11 | immagine RGB a Trellis | convertire in RGBA |
| 12 | `price` nella creazione istanza | rende l'istanza interruptible |
| 13 | due GPU accese insieme | distruggere quella vecchia prima |
| 14 | affermare "fatto" senza output | §5 |
| 15 | `POST /interrupt` durante un nodo pesante | uccide ComfyUI: `pkill -9` del runner + riavvio |
| 16 | cercare di far girare TRELLIS su 4090/A6000/H100 | le wheel sono **solo sm_120**: serve **RTX 5090** |
| 17 | lanciare il runner senza verificare `health=200` | health + `nvidia-smi` prima di ogni prompt |
| 18 | attendere un job nuraghe mentre l'utente chiede Luca | il job sostituibile si ferma, si esegue la richiesta |
| 19 | 3 pod sbagliati di fila senza leggere cosa c'è dentro le wheel | `strings *.so \| grep sm_` **prima** di noleggiare |
| 20 | dichiarare "asset prodotto" senza guardare il render | aprire sempre il render: la prima mesh era a schegge |
| 21 | provare solo la propria immagine | prima l'immagine di esempio ufficiale del repo: separa errore nostro da modello rotto |
| 22 | `function Ssh { & ssh ... }` | PowerShell è case-insensitive: la funzione chiama sé stessa → `CallDepthOverflow`. Nome `RunSsh`, comando `& ssh.exe` |
| 23 | `2>&1` su ssh con `ErrorActionPreference="Stop"` | l'avviso known-hosts diventa errore fatale: `2>$null` + `Continue` |
| 24 | `-Options @{...}` a `powershell -File` | arriva come stringa: usare `-OptionsFile file.json` |
| 25 | `-Flag $true` a `powershell -File` | diventa `"true"`: usare `-Flag 1` |
| 26 | pre-flight su host che non si usano (PyPI/pytorch) | misurare solo GitHub/Blender/Google/HF, cioè ciò che si scarica davvero |
| 27 | modello GLB messo in scena a occhio | calcolare scala/offset/rotazione dal bbox e verificare con uno screenshot |
| 28 | attendere solo 4,5 min che Vast passi da `loading` a `running` | il pull dell'immagine può durare 6-8 min: aspettare **9 min** prima di dichiarare "non parte". Tre host (DE, IE, IE) sono stati distrutti mentre stavano per partire |
| 29 | modificare uno script mentre è in esecuzione | la modifica vale solo per la prossima esecuzione: il processo già avviato usa il codice vecchio. Per cambiare davvero: fermare il processo e rilanciare |
| 30 | `pod_up.ps1` lanciato in background con timeout del comando troppo corto | il processo viene ucciso e l'istanza resta `created` senza `pod.json` né setup: usare timeout ≥ 30 min oppure `pod_resume.ps1`; controllare sempre `status_msg` |
| 31 | host Vast con errore `unresolvable CDI devices` (container non parte) | non è l'immagine: la macchina è guasta. Se `status_msg` contiene `Error response`/`CDI` non aspettare i 9 minuti; chiedere permesso, distruggere e aggiungere il `machine_id` a `pod_hosts_bad.txt` (escluso da `pod_up.ps1`) |
| 32 | CORS R2 con chiavi S3 "Object Read & Write" | `PutBucketCors` dà 403: la CORS Policy si imposta dal dashboard Cloudflare; verificare con GET + `Origin` e preflight OPTIONS (`Access-Control-Allow-Origin`, `Access-Control-Allow-Methods: GET, HEAD`) |

---

## 7. Regole di costo

- pod spento/inutile → **distruggere subito** (lo storage si paga anche da spento)
- prima di ogni sessione: credito disponibile e budget massimo dichiarato
- ogni operazione lunga > 10 min: chiedere conferma se il costo supera 0,50 $
