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

- [ ] **1.1 Banda** — test a `download.pytorch.org` **e** `huggingface.co`
      ```bash
      timeout 15 curl -s -o /dev/null -w '%{speed_download}\n' -r 0-52428799 \
        https://download.pytorch.org/whl/cu128/torch-2.9.1%2Bcu128-cp312-cp312-linux_x86_64.whl
      timeout 15 curl -s -o /dev/null -w '%{speed_download}\n' -r 0-52428799 \
        https://huggingface.co/facebook/dinov3-vitl16-pretrain-lvd1689m/resolve/main/model.safetensors
      ```
      **Soglia: ≥ 5 MB/s su entrambi.** Sotto → distruggere e cambiare host.
- [ ] **1.2 GPU** — modello e VRAM reali (`nvidia-smi --query-gpu=name,memory.total`)
- [ ] **1.3 Architettura** — se si usano wheel precompilate, la GPU deve essere
      supportata (vedi §4: sm_86 non va, serve Ada sm_89 o Hopper sm_90)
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

1. `python3 -m venv`, `pip install torch==2.9.1 torchvision torchaudio --index-url .../cu128`
2. ComfyUI + `custom_nodes/ComfyUI-Trellis2`
3. wheel Linux **una per una con `--no-deps`** (altrimenti `ResolutionImpossible`)
   - servono anche: `trimesh`, `plyfile`, `zstandard`, `easydict`
4. pesi: `microsoft/TRELLIS.2-4B` (pubblico, 16 GB) in `models/microsoft/TRELLIS.2-4B`
5. DINOv3: **gated** su facebook → usare il mirror pubblico
   `camenduru/dinov3-vitl16-pretrain-lvd1689m` in
   `models/facebook/dinov3-vitl16-pretrain-lvd1689m`
6. patch obbligatoria `trellis2/modules/image_feature_extractor.py`
   (`transformers` 5.x non ha `rope_embeddings` → usare il forward del modello)
7. immagine di input: **RGBA** (RGB → `IndexError` in PreProcessImage)
8. workflow UI → API: il convertitore deve consumare il widget anche quando l'input
   è collegato (altrimenti i valori slittano e la validazione fallisce)
9. `Trellis2LoadModel`: `backend = sdpa` (flash_attn non installato)
10. **architettura**: su sm_86 (A6000) le wheel danno `no kernel image` → usare 4090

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

---

## 7. Regole di costo

- pod spento/inutile → **distruggere subito** (lo storage si paga anche da spento)
- prima di ogni sessione: credito disponibile e budget massimo dichiarato
- ogni operazione lunga > 10 min: chiedere conferma se il costo supera 0,50 $
