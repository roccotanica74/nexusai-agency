# PROCEDURA — come si lavora su HistoriaKids

Documento unico e definitivo. Se una cosa non è scritta qui o nel `RUNBOOK.md`,
non è una procedura: è un esperimento. **Non si ricomincia da capo.**

Ultimo aggiornamento: 13/12/2026.

---

## 1. Chi fa cosa

| Ruolo | Dove | Perché |
|---|---|---|
| **Controllo e orchestrazione** | questo PC | comanda, scarica, versiona. Il PC non deve far girare Godot/Blender |
| **Godot 4.8** (import, test, APK) | **pod Vast** | il PC non regge l'editor; sul pod la build è riproducibile |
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

# 4. spengo: distrugge il pod e riporta il costo
powershell -NoProfile -ExecutionPolicy Bypass -File C:\llm\pod_down.ps1

# 5. backup
cd "C:\Users\Gian Mario\Documents\Progetto predefinito"
git add -A ; git commit -m "..." ; git push
```

`pod_up.ps1` è **idempotente**: se il pod esiste già si rifiuta di crearne un
secondo (mai due pod accesi insieme).

### Pre-flight: quali server si misurano

Non si misura "internet", si misurano **i server da cui si scarica in questa
procedura**. Soglie verificate il 13/12/2026 sull'host che poi ha funzionato:

| Host | Cosa scarichiamo | Soglia | Misurato |
|---|---|---|---|
| `github.com` | Godot 4.8 + export templates | ≥ 5 MB/s | 31 MB/s |
| `download.blender.org` | Blender 4.5.9 | ≥ 5 MB/s | 76 MB/s |
| `dl.google.com` | Android cmdline-tools | ≥ 5 MB/s | 38 MB/s |
| `huggingface.co` | eventuali pesi | ≥ 3 MB/s | 30 MB/s |

`download.pytorch.org` e `files.pythonhosted.org` servono solo nella pipeline
TRELLIS (non più in uso): **non usarli come test**, su alcuni host sono strozzati
anche quando il resto della rete va a 50 MB/s.

---

## 3. Cosa contiene il pod (installato da `tools/pod_setup.sh`)

| Componente | Versione | Percorso | Note |
|---|---|---|---|
| Godot | **4.8 stable** | `/usr/local/bin/godot` | renderer del progetto: GL Compatibility |
| Export templates | 4.8.stable | `~/.local/share/godot/export_templates/4.8.stable` | incluse `android_debug.apk` / `android_release.apk` |
| JDK | **17** (headless) | `/usr/lib/jvm/java-17-openjdk-amd64` | richiesto dall'export Android |
| Android SDK | build-tools **36.1.0**, platform **android-36** | `/opt/android` | `sdkmanager --licenses` già accettate |
| Keystore debug | alias `androiddebugkey`, pass `android` | `/root/debug.keystore` | **path già scritti in `export_presets.cfg`** |
| Blender | **4.5.9 LTS** | `/usr/local/bin/blender` | con libSM/X11/libGL: senza, non parte |
| Impostazioni editor Godot | SDK, JDK, keystore | `~/.config/godot/editor_settings-4.tres` | senza questo file l'export headless non trova l'SDK |
| Python | 3.12 + venv | — | per i validatori GLB |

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

37.197 triangoli, 3 texture PBR 2K, nessun rig. Da fare: decimare a ≤25.000,
portare a 1,30 m con base a terra, rig + animazioni. Scheda completa in
`docs/asset-luca/SCHEDA.md`.

---

## 5. Regole di costo

| Voce | Costo | Regola |
|---|---|---|
| Pod Vast RTX 4090 | ~0,33 $/h | accendere solo per build/render, spegnere subito dopo |
| Un asset con Rodin | pochi centesimi, ~2 min | rigenerare è più economico che ritoccare a mano |
| Prova TRELLIS self-hosted | ~1,4 $ (fatta, **fallita**) | non riprovare finché il wrapper non corregge il remesh su Blackwell |

**Prima di ogni sessione**: `stato.ps1` per credito e pod accesi.
**A fine sessione**: `pod_down.ps1` e verifica `istanze residue: 0`.

Ogni spesa va segnata qui:

| Data | Cosa | Costo |
|---|---|---|
| 13/12/2026 | pilota TRELLIS.2 (6 pod, fallito) | ~1,40 $ |
| 13/12/2026 | primo personaggio Luca (Rodin) | pochi centesimi |

---

## 6. Errori già pagati — non ripeterli

Elenco completo in `docs/RUNBOOK.md` §6. I cinque che costano di più:

1. **Niente pre-flight di banda** → 16 GB scaricati a 133 B/s. Ora `pod_up.ps1` misura PyPI e HF prima di installare.
2. **Wheel TRELLIS solo sm_120** → 4090, A6000 e H100 non funzionano. `strings *.so | grep sm_` prima di noleggiare.
3. **`price` nella creazione istanza** → pod interruptible che si spegne da solo.
4. **Due pod accesi insieme** → `pod_up.ps1` si rifiuta.
5. **Dichiarare "fatto" senza output** → serve una riga di log, un file, un conteggio.

---

## 7. Backup (obbligatorio, oggi manca)

`git status -sb` dice `ahead 9`: **nove commit, gioco compreso, esistono solo su
questo PC.** A fine sessione:

```powershell
cd "C:\Users\Gian Mario\Documents\Progetto predefinito"
git push origin main
```

⚠️ Il remote attuale contiene il **token GitHub in chiaro** dentro `.git/config`.
Va sostituito con un credential helper e il token va ruotato su GitHub.

---

## 8. Definizione di "fatto"

- [ ] c'è un output reale incollato (log, conteggio, file con dimensione)
- [ ] il percorso è stato provato **per intero**, non solo l'avvio
- [ ] il costo è stato misurato e segnato in §5
- [ ] i file sono scaricati sul PC (mai solo sul pod)
- [ ] `PROJECT_STATUS.md` aggiornato se cambia qualcosa
- [ ] pod distrutto, istanze residue = 0
