# Pilota TRELLIS.2 — esito: NON utilizzabile

Data: 13/12/2026. Costo sostenuto: circa 1,4 $ su Vast.ai. Pod **distrutto**, nessuna
risorsa attiva.

## Verdetto in una riga

La pipeline ComfyUI + TRELLIS.2 funziona end-to-end (5 minuti per modello, GPU
Blackwell), ma **la geometria che produce è rotta**: la mesh esce come migliaia di
triangoli sconnessi, non come un solido. **Non dipende dall'immagine di input.**

## Le prove

1. Prima generazione con la reference di Luca (T-pose, sfondo bianco):
   `.glb` da 19.304 triangoli, texture 2048² corrette nei colori, geometria a schegge.
2. Seconda generazione con l'**immagine di esempio ufficiale del repository
   Microsoft** (una corona, `assets/example_image/`): stesso risultato.
   Input e output sono in questa cartella:
   - `esempio_ufficiale_input.png` — la corona di input
   - `esempio_ufficiale_output.png` — l'output: schegge viola/oro, nessun solido
   - `luca_render_rotto.png` — l'output su Luca

Se anche l'immagine con cui gli autori hanno validato il modello produce schegge,
il difetto è nel codice/binari, non nel nostro input.

## Causa tecnica

| Elemento | Dato reale |
|---|---|
| Wheel precompilate | compilate **solo per sm_120** (`o_voxel`, `flex_gemm`, `nvdiffrast`); `cumesh/_C` è **sm_86** |
| GPU usata | RTX 5090 (sm_120), 32 GB — l'unica compatibile con quelle wheel |
| Estrazione mesh | `cumesh` (remesh) è **rotto su Blackwell**: il repo lo dichiara e fornisce `blackwell_fix.py` |
| Cosa fa il workaround | `nodes.py:6094` sostituisce `to_glb()` con marching cubes su **CPU** partendo dai voxel: è la strada che produce le schegge |

Quindi: i pesi vengono caricati, la diffusione gira, la texture si proietta
correttamente, ma il passaggio **voxel → superficie** è difettoso in questa build.

## Cosa abbiamo imparato e va tenuto

- Le wheel `wheels/Linux/Torch291` richiedono **sm_120**: 4090, A6000 e H100 **non**
  possono funzionare. Verifica in 10 secondi con `strings *.so | grep sm_`.
- `download.pytorch.org` è strozzato su molti host di noleggio (500-1400 B/s):
  torch va installato **da PyPI** (porta già CUDA 12.8).
- Il decoder "tiled" **non è disattivabile**: senza, la pipeline si blocca.
- `POST /interrupt` durante un nodo pesante manda in crash ComfyUI.
- La texture pipeline è buona: colori corretti, UV presenti, 2 texture 2048²,
  19.304 triangoli (dentro il nostro budget di 25.000). Se un domani la geometria
  funzionasse, il resto sarebbe già a posto.

## Alternative possibili (da decidere)

| Opzione | Costo indicativo | Tempo | Rischio |
|---|---|---|---|
| **A. API ospitata** (fal.ai / Replicate: TRELLIS, Hunyuan3D, Tripo) | 0,02-0,10 $ per modello | minuti | basso: nessuna infrastruttura |
| **B. Meshy a pagamento** (già usato per il nuraghe, piano free bloccava il download) | ~20 $/mese o crediti | minuti | basso, include rig e animazioni |
| **C. Repository ufficiale `microsoft/TRELLIS.2`** compilato per la GPU locale | 0,5-1 $ di pod + 1 h di lavoro | 1-2 h | medio: potrebbe ripetere lo stesso difetto |
| **D. Studio di produzione** (piano originale Fase 2): modellazione in Blender | a preventivo | giorni | basso, qualità controllata |

Raccomandazione: **A** per i pochi asset "eroe" (Luca, Sofia, nuraghe, 2-3 reperti),
tenendo D per il resto. Il self-hosting si può riprovare quando il wrapper avrà
corretto il remesh su Blackwell.
