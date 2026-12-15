# Scheda asset — Guerriero_v01

```
nome:            Guerriero_v01
categoria:       NPC (figura ispirata ai bronzetti nuragici)
autore:          generato con Hyper3D Rodin Gen-2 (Replicate)
data:            15/12/2026
file:            Guerriero_v01.glb (10,2 MB) + Guerriero.glb in 2-MODELLI
riferimento:     "Guerriero nuragico con elmo cornuto.png" (Desktop\HistoriaKids-3D)
```

## Dati tecnici (misurati con `tools/glb_info.ps1`)

| Voce | Valore |
|---|---|
| Triangoli | 37.321 (da decimare a ≤ 20.000 per NPC) |
| Vertici | 22.029 |
| Materiali | 1 PBR, 3 texture PNG 2K embedded (albedo, metallic-roughness, normal) |
| Dimensioni | 1,349 × 1,768 × 0,597 m (da normalizzare: scala a ~1,55 m, base a terra) |
| Scheletro / animazioni | nessuno (statuetta statica) |

## Stato

Non ancora integrato in nessuna scena. Prossimi passi proposti:
1. decimare e normalizzare (riusando `rig_umanoide.py` in modalità senza rig,
   o Blender: decimate + normalize);
2. posizionarlo come NPC statico nel villaggio (sostituisce uno dei segnaposto);
3. eventuale rig + `idle` se diventa un personaggio animato.

Licenza: output Rodin su reference fornita dal progetto — termini Hyper3D da
verificare prima della pubblicazione (vedi `THIRD_PARTY_LICENSES.md`).
