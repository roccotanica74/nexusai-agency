# Scheda asset — Luca_v01

```
nome:            Luca_v01
categoria:       personaggio giocabile
autore:          generato con Hyper3D Rodin Gen-2 (Replicate), supervisione HistoriaKids
licenza:         servizio commerciale Replicate — termini di Rodin da confermare in
                 fase di pubblicazione (output generato su input nostro)
data:            13/12/2026
file:            Luca_v01.glb (9 MB) + 4 render di controllo
riferimento:     "Luca, Esploratore in T-Pose.png" (reference approvata)
```

## Dati tecnici misurati (`tools/glb_info.ps1`)

| Voce | Valore | Requisito (`docs/ASSET_SPEC.md`) | Esito |
|---|---|---|---|
| Triangoli | **37.197** | ≤ 25.000 | ❌ da decimare |
| Vertici | 20.529 | — | — |
| Materiali | 1 | max 3 | ✅ |
| Texture | 3 × PNG embedded: albedo, metallic-roughness, normal | albedo + normal + roughness | ✅ |
| UV | presenti (TEXCOORD_0) | 1 UV map | ✅ |
| Dimensioni | 1,42 × 1,71 × 0,60 m | altezza bambino ~1,30 m | ⚠️ da riscalare (−24%) |
| Origine | centro geometrico a metà altezza | base a y=0 | ❌ da riportare a terra |
| Faccia | −Z | −Z | ✅ da confermare |
| Scheletro / animazioni | **nessuno** | idle, walk, run, jump, talk | ❌ da riggare |

## Qualità visiva

Buona: volto leggibile, capelli ricci, maglietta arancione, gilet beige con tasche,
zaino verde con spallacci, pantaloni cargo, scarpe blu con lacci arancioni.
Posa a T corretta, arti distinti, dita abbozzate ma separate.
Difetti: proporzioni da ragazzo più grande che da bambino di 9 anni; decine di
triangoli attorno alle dita; lo zaino è fuso col corpo (un solo pezzo, non separabile).

## Lavoro residuo prima di Godot

1. decimare a ≤ 25.000 triangoli (Blender: Decimate collapse, poi controllo dei tratti del volto)
2. riscalare a 1,30 m e portare la base a y = 0
3. creare lo scheletro umanoide (19-21 ossa) e i pesi
4. animazioni `idle`, `walk`, `run`, `jump`, `talk` a 30 fps, senza root motion
5. riesportare il GLB e ripassare il validatore

Sofia seguirà lo stesso flusso con la sua reference.

## Render di controllo

- `Luca_v01_fronte.png`, `Luca_v01_lato.png`, `Luca_v01_retro.png`, `Luca_v01_quarti.png`
