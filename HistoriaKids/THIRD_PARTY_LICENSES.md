# THIRD_PARTY_LICENSES

Registro delle componenti di terze parti valutate e utilizzate.
Ultimo aggiornamento: 13/12/2026.

## Ambiente

| Componente | Versione | Licenza | Note |
|---|---|---|---|
| Godot Engine | **4.8 stable** (`4.8.stable.official.6b1d9928d`) | MIT | renderer usato: **GL Compatibility** |
| Blender (pipeline asset) | 4.5.9 LTS | GPL | usato solo per generare GLB, non distribuito |

## Componenti installate nel progetto

| Componente | Versione / commit | Licenza | Dove | Motivo |
|---|---|---|---|---|
| **Gut** (Godot Unit Test) | **9.6.1**, commit `cf45f66` | **MIT** (`addons/gut/LICENSE.md`) | `godot/addons/gut/` | test automatici richiesti dalle istruzioni |

Esclusa dall'export dei pacchetti tramite `exclude_filter="addons/gut/*"`:
verificato che l'APK non contenga file dell'addon.

## Repository analizzati (non installati)

| Repository | Commit | Licenza | Compatibilità | Decisione |
|---|---|---|---|---|
| `Jeh3no/Godot-Third-Person-Controller` | `380d949` | MIT | GDScript, Godot 4, nessun vincolo di renderer | **Non integrato**: il controller nativo già implementato copre camminata/corsa/salto/terza persona. Sostituirlo violerebbe "non sovrascrivere il codice funzionante" |
| `gdquest-demos/godot-4-3d-third-person-controller` | — (non clonato, 398 MB) | **MIT per il codice, CC-BY-NC-SA per gli asset** | Godot 4 | **Rifiutato**: gli asset sono **non commerciali**, incompatibili con un gioco pubblicabile. Il codice non aggiunge nulla al nostro |
| `SummerEngine/template-3d-open-world-explore-tps` | — (non clonato) | "Other" (non standard) | Richiede **Summer Engine**, non Godot standard | **Rifiutato**: incompatibile con Godot e licenza non chiara |
| `nathanhoad/godot_dialogue_manager` | — | MIT | Godot 4 | **Non integrato**: le spiegazioni sono lineari, una UI nativa è più semplice (come indicato nelle istruzioni) |
| `CodingQuests/godot-save-system` | `bbc37a0` | MIT | Godot 4, import senza errori | **Non integrato**: il nostro salvataggio JSON è più corto e già testato |
| `godotengine/godot-demo-projects` | — | MIT | Godot 4 | **Riferimento**: non clonato (436 MB), consultato come documentazione |
| `TokisanGames/Terrain3D` | v1.1.0 | MIT | GDExtension: Android/desktop sì, **web no** (verificato: dlink non inizializza) | **Fase 2**, non installato ora |
| `Zylann/godot_heightmap_plugin` | — | "Other" (custom) | GDScript, progetto datato | **Non selezionato**: alternativa a Terrain3D ma meno mantenuta |
| `HungryProton/scatter` | `7198cc0` | MIT | GDScript, import senza errori | **Fase 2** (vegetazione), non installato ora |
| `fstxz/scene_tools` | `03800bf` | MIT | plugin editor-only | **Non necessario** in questa fase |
| `ramokz/phantom-camera` | `83f3b1a` | MIT | GDScript, Godot 4 | **Fase 2** (telecamere cinematiche); la camera nativa basta per il prototipo |
| `paulriordanfb/stylized-water` | — | **nessun file di licenza** | dichiara GL Compatibility (Godot 4.6+) | **Rifiutato**: licenza assente, non utilizzabile |

## Policy sull'uso di AI

- Nei README esaminati (Gut, GDQuest, Summer Engine, stylized-water) **non è
  presente alcuna clausola specifica** sull'uso di AI generativa.
- Per i repository non esaminati in dettaglio la verifica resta da fare **prima**
  di una eventuale integrazione.
- Nota: gli asset del prototipo sono **geometrie generate proceduralmente** in
  GDScript (capsule, cilindri, coni): nessun asset di terzi è incluso nel gioco.

## Dipendenze

Il progetto non ha dipendenze esterne obbligatorie oltre a Godot.
Gut è l'unica dipendenza aggiunta e serve solo in sviluppo/test.

## Come riprodurre la verifica

```bash
# cloni in cartella separata (non nel progetto)
mkdir -p thirdparty && cd thirdparty
git clone --depth 1 https://github.com/bitwes/Gut.git
git clone --depth 1 https://github.com/Jeh3no/Godot-Third-Person-Controller.git
# ... ecc.

# test di import per ogni progetto con project.godot
godot --headless --path gut --import
```

Esito reale: `gut` 0 errori, `scatter` 0 errori, `save-system` 0 errori.
