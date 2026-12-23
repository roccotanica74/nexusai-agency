"""ottimizza_import.py - comprime le texture importate da Godot per ridurre
APK e memoria su Android (eseguito sul pod DOPO il primo `godot --import` e
PRIMA del secondo import/export).

Uso:
  python3 ottimizza_import.py <cartella_progetto> [limite_default=512] [limite_eroi=1024]

Cosa fa su tutti i file *.import di texture (esclusi i .glb.import):
  - compress/mode=2 (VRAM compressa: S3TC su desktop, ETC2/ASTC su Android)
  - compress/normal_map=1 per le normal map (compressione RG dedicata)
  - process/size_limit: 1024 px per i modelli principali, 512 px per il resto
"""
import os
import re
import sys

PROJ = sys.argv[1] if len(sys.argv) > 1 else "/work/godot"
LIMIT = int(sys.argv[2]) if len(sys.argv) > 2 else 512
HERO_LIMIT = int(sys.argv[3]) if len(sys.argv) > 3 else 1024

HERO_KEYWORDS = (
    "nuraghe", "santu", "losa", "pozzo", "tomba", "capanna", "casapastore",
    "pavimento_v01", "ground", "grass_ground", "sabbia", "spiaggia",
    "roccia_rosata", "cielo", "sky", "terreno", "monte",
    "luca_v01", "sofia_v01", "capotribu_nuragico", "contadinozappatore",
    "tessitrice_sarda_rig", "madrebambino",
)

root = os.path.join(PROJ, "assets")
n = 0
n_norm = 0
n_hero = 0
for dp, dn, fn in os.walk(root):
    for f in fn:
        if not f.endswith(".import") or f.endswith(".glb.import"):
            continue
        p = os.path.join(dp, f)
        try:
            txt = open(p, encoding="utf-8", errors="ignore").read()
        except Exception:
            continue
        if "compress/mode=" not in txt:
            continue
        low = f.lower()
        is_norm = ("normal" in low or "_nor_" in low or "nor_gl" in low)
        hero = any(k in low for k in HERO_KEYWORDS)
        limit = HERO_LIMIT if hero else LIMIT
        txt = re.sub(r"compress/mode=\d+", "compress/mode=2", txt)
        if is_norm:
            txt = re.sub(r"compress/normal_map=\d+", "compress/normal_map=1", txt)
            n_norm += 1
        if re.search(r"process/size_limit=\d+", txt):
            txt = re.sub(r"process/size_limit=\d+", "process/size_limit=%d" % limit, txt)
        else:
            txt = txt.rstrip() + "\nprocess/size_limit=%d\n" % limit
        if hero:
            n_hero += 1
        open(p, "w", encoding="utf-8").write(txt)
        n += 1
print("OTTIMIZZA_IMPORT:", n, "texture |", n_hero, "a", HERO_LIMIT, "px |", (n - n_hero), "a", LIMIT, "px |", n_norm, "normal map | compress/mode=2")
