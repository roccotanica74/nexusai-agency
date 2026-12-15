"""ottimizza_glb.py - ridimensiona le texture embedded di un GLB (es. 2048 -> 1024)
senza toccare mesh, UV, materiali o animazioni. Esporta un GLB piu' leggero.

Uso: blender -b -P ottimizza_glb.py -- input.glb output.glb [max_px=1024]
"""
import bpy
import sys
import os
import json

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P ottimizza_glb.py -- input.glb output.glb [max_px]")
SRC, OUT = argv[0], argv[1]
MAX = int(argv[2]) if len(argv) > 2 else 1024

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)

report = []
for img in bpy.data.images:
    w, h = img.size[0], img.size[1]
    if w == 0 or h == 0:
        continue
    if max(w, h) > MAX:
        r = MAX / float(max(w, h))
        nw, nh = max(1, int(round(w * r))), max(1, int(round(h * r)))
        img.scale(nw, nh)
        img.update()
        report.append({"img": img.name, "da": [w, h], "a": [nw, nh]})
    else:
        report.append({"img": img.name, "da": [w, h], "a": [w, h]})

# le immagini importate da GLB sono impacchettate: ricrea il pack dopo lo scale
for img in bpy.data.images:
    if img.size[0] > 0 and img.packed_file is not None:
        try:
            img.pack()
        except Exception:
            pass

bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    export_image_format="AUTO",
    export_yup=True,
    export_apply=False,
    export_animations=True,
    export_animation_mode="NLA_TRACKS",
    export_skins=True,
)
print("OTT_JSON:" + json.dumps({"input": os.path.basename(SRC), "immagini": report,
                                "prima": os.path.getsize(SRC), "dopo": os.path.getsize(OUT)}))
print("[ott] scritto", OUT, os.path.getsize(OUT), "byte")
