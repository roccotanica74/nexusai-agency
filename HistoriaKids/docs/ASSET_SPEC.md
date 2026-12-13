# ASSET_SPEC — Specifica di consegna modelli 3D

Per lo Studio di produzione HistoriaKids. Ogni modello che non rispetta questi
punti viene segnalato e **non integrato** finché non è corretto.

## Formato e struttura

| Voce | Requisito |
|---|---|
| Formato | **.glb** (embedded) — accettato anche .gltf + textures |
| Unità | **metri** (1 unità Blender = 1 m), scala applicata (`Ctrl+A`) |
| Up axis | **Y** (standard glTF) |
| Origine | al **centro della base**, `y = 0` a terra |
| Facing | il "davanti" del modello verso **-Z** |
| Nome file | `<categoria>_<nome>_v01.glb` (es. `nuraghe_monotorre_v01.glb`) |
| Oggetti | un solo nodo radice per asset, nomi parlanti |

## Budget tecnici (target: telefono medio, 60 fps)

| Categoria | Triangoli | Texture |
|---|---|---|
| Personaggio giocabile | ≤ 25.000 | 1K albedo + normal |
| NPC | ≤ 20.000 | 1K |
| Monumento (nuraghe, tomba, pozzo) | ≤ 60.000 | 2K |
| Capanna / laboratorio | ≤ 15.000 | 1K |
| Reperto (collezionabile) | ≤ 5.000 | 512 / 1K |
| Vegetazione (albero) | ≤ 8.000 | 512 |

Regole:
- una sola UV map, nessun overlap non intenzionale
- normali corrette (non invertite), niente facce degenerate
- PBR: albedo + normal + roughness (metallic solo se serve)
- niente texture > 2048 px
- materiali: massimo 3 per asset (idealmente 1-2)

## Animazioni

| Voce | Requisito |
|---|---|
| Formato | animazioni dentro il .glb |
| Nomi | `idle`, `walk`, `run`, `jump`, `talk`, `work` (se applicabili) |
| Loop | `idle`, `walk`, `run`, `work` cicliche; `jump` una tantum |
| FPS | 30 |
| Root motion | **no** (il movimento lo gestisce Godot) |

Per la Fase 2 servono come minimo: `idle` e `talk` per gli NPC, `idle/walk/run/jump`
per Luca e Sofia.

## Collisioni

Non serve includere collisioni nel GLB. Indicare nella scheda di consegna:
- se l'asset è **calpestabile** (terreno, gradini)
- se è **solido** (muri, rocce): useremo una forma semplificata (box/capsula)
- se è **solo decorativo** (nessuna collisione)

Per i monumenti visitabili serve anche una indicazione dell'**ingresso**
(posizione approssimativa in coordinate locali) e se l'interno è percorribile.

## Scheda di consegna (obbligatoria, un file .md o .txt per asset)

```
nome:            nuraghe_monotorre
autore:          ...
licenza:         (es. CC-BY 4.0, proprietaria, generata con ...)
fonte/riferimenti: foto, rilievi, fonti archeologiche
scala reale:     altezza 13.5 m
collisione:      solido + interno percorribile
ingresso:        x=0, y=0, z=+3.6 (locale)
animazioni:      nessuna
note:            ...
```

Senza licenza dichiarata l'asset **non entra nel gioco**.

## Accuratezza

Nessuna ricostruzione "inventata": ogni modello deve citare il riferimento usato
(foto, rilievo, fonte bibliografica). In assenza di riferimento approvato si usa
un segnaposto e si segnala.

## Controllo automatico

Ogni consegna passa da:

```bash
tools/valida_modello.sh /percorso/modello.glb
```

che produce un report JSON e due render di controllo (fronte e prospettiva).
Il report verifica: triangoli, dimensioni, base a terra, centratura, orientamento,
materiali, texture e UV. Gli esiti vengono riportati allo Studio con la lista dei
problemi da correggere.
