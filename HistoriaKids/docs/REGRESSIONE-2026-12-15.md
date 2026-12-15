# Test di regressione Fase 1 — 15/12/2026

Pod Vast: RTX 4090, Francia (`ssh7.vast.ai:34024`), 0,483 $/h.
Ambiente: Godot `4.8.stable.official.6b1d9928d`, Blender 4.5.9 LTS, JDK 17.0.21.1,
Android SDK build-tools 36.1.0 / android-36.
Codice testato: `HistoriaKids/godot` al commit `730f172` (= Fase 1 + Luca statico + AGENTS/PROCEDURA).

## Esiti

| # | Verifica | Comando | Esito reale |
|---|---|---|---|
| 1 | upload tar | `tar czf` + `scp` 12,7 MB | `PROGETTO-OK` |
| 2 | import | `godot --headless --path /work/godot --import` | `[ DONE ] loading_editor_layout` (nessun errore) |
| 3 | **checker skill `godot-nodes-scenes`** | `python3 check_godot_project.py /work/godot` | **0 errors, 1 warnings in 286 files checked** (exit 0) |
| 4 | **checker skill `godot-gdscript`** | `godot --headless --script check_scripts_compile.gd` | **scripts checked: 102, broken: 0** |
| 5 | test Gut | `gut_cmdln.gd -gdir=res://tests/gut -gexit` | **All tests passed!** |
| 6 | test nativo Fase 1 | `res://tests/test_phase1.tscn` | **TEST_RESULT: PASS - 7 gruppi di verifica superati** |
| 7 | smoke run scena principale | `godot --headless --fixed-fps 60 --quit-after 300 res://ui/main_menu.tscn` | `exit=0`, nessuna riga `SCRIPT ERROR` |
| 8 | screenshot con Luca | `xvfb-run godot --rendering-driver opengl3 res://tests/capture_player.tscn` | ❌ **non prodotto su questo host** (vedi P10) |
| 9 | export APK | `godot --headless --export-debug "Android" /work/build/historia.apk` | **APK 41.985.507 byte (40,0 MB)**, firmato, scaricato in `Desktop\HistoriaKids-test-20261215.apk` |

## L'unico warning del checker

```
WARNING addons/gut/menu_manager.gd.uid:1: UID file has no source file res://addons/gut/menu_manager.gd.
Summary: 0 errors, 1 warnings in 286 files checked
```

File `.uid` orfano dentro l'addon Gut (una versione precedente di Gut aveva quel file).
Correzione proposta: cancellare `godot/addons/gut/menu_manager.gd.uid` (non è codice nostro).

## P10 — screenshot non riproducibile su questo host

- `xvfb-run -a godot ... --rendering-driver opengl3 res://tests/capture_player.tscn`
  resta bloccato senza scrivere una riga di log (timeout 120 s).
- Anche `xvfb-run -a glxinfo -B` resta bloccato: il problema è **Xvfb su questo host**,
  non Godot.
- Con Xvfb avviato a mano su `:77` (`Xvfb :77 -screen 0 1280x720x24 -nolisten tcp`)
  il processo Xvfb vive, ma `DISPLAY=:77 glxinfo -B` non risponde.
- Il 13/12 la stessa identica sequenza aveva funzionato su un altro host (4090 in
  Svezia) producendo `docs/screenshot-luca-in-gioco.png`.
- Conclusione: **difetto dell'host**, non del progetto. Lo screenshot resta non
  verificato in questa sessione; i test funzionali sono tutti verdi.
- Da provare su un host diverso o con un display virtuale alternativo (es. `Xvfb` con
  `-shmem` o `x11vnc`/`Xorg dummy`), oppure accettare lo screenshot come verifica
  manuale.
