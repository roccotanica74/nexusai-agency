"""prep_quadrupede.py - prepara un animale GLB generato da Rodin per HistoriaKids.

  - unisce le mesh, applica le trasformazioni
  - orienta il muso verso +Y di Blender (= -Z in Godot / glTF)
  - ridimensiona le texture a max_px (default 1024)
  - scala all'altezza voluta (default 1.0 m), base a z=0, centrato in x/y
  - decima se oltre max_tris
  - esporta GLB

Uso (headless):
  blender -b -P prep_quadrupede.py -- input.glb output.glb altezza_m max_tris max_px
"""
import bpy
import sys
import json
import os
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P prep_quadrupede.py -- input.glb output.glb altezza_m max_tris max_px")
SRC = argv[0]
OUT = argv[1]
TARGET_H = float(argv[2]) if len(argv) > 2 else 1.0
TARGET_TRIS = int(argv[3]) if len(argv) > 3 else 30000
MAX_PX = int(argv[4]) if len(argv) > 4 else 1024

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
if not meshes:
    raise SystemExit("nessuna mesh")
bpy.ops.object.select_all(action="DESELECT")
for o in meshes:
    o.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
if len(meshes) > 1:
    bpy.ops.object.join()
obj = bpy.context.view_layer.objects.active
obj.name = "Animale"
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

# texture: riduci a MAX_PX e impacchetta
tex_report = []
for img in bpy.data.images:
    w, h = img.size[0], img.size[1]
    if w == 0 or h == 0:
        continue
    if max(w, h) > MAX_PX:
        r = MAX_PX / float(max(w, h))
        nw, nh = max(1, int(round(w * r))), max(1, int(round(h * r)))
        img.scale(nw, nh)
        img.update()
        tex_report.append({"img": img.name, "da": [w, h], "a": [nw, nh]})
    if img.packed_file is not None:
        try:
            img.pack()
        except Exception:
            pass

me = obj.data
# Rodin esce con muso verso -Y di Blender (profilo a sinistra): ruota 180 su Z -> muso +Y
me.transform(Matrix.Rotation(3.141592653589793, 4, "Z"))
me.update()


def bbox():
    xs = [v.co.x for v in me.vertices]
    ys = [v.co.y for v in me.vertices]
    zs = [v.co.z for v in me.vertices]
    return min(xs), max(xs), min(ys), max(ys), min(zs), max(zs)


x0, x1, y0, y1, z0, z1 = bbox()
h = z1 - z0
if h <= 1e-6:
    raise SystemExit("altezza nulla")
s = TARGET_H / h
me.transform(Matrix.Scale(s, 4))
me.update()
x0, x1, y0, y1, z0, z1 = bbox()
me.transform(Matrix.Translation(Vector((-(x0 + x1) / 2.0, -(y0 + y1) / 2.0, -z0))))
me.update()

me.calc_loop_triangles()
tris_before = len(me.loop_triangles)
if tris_before > TARGET_TRIS:
    mod = obj.modifiers.new("dec", "DECIMATE")
    mod.decimate_type = "COLLAPSE"
    mod.ratio = TARGET_TRIS / float(tris_before) * 1.005
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
me.calc_loop_triangles()
tris_after = len(me.loop_triangles)

x0, x1, y0, y1, z0, z1 = bbox()
stats = {
    "input": os.path.basename(SRC),
    "tris_prima": tris_before,
    "tris_dopo": tris_after,
    "dimensioni_m": {
        "larghezza_x": round(x1 - x0, 3),
        "lunghezza_y": round(y1 - y0, 3),
        "altezza_z": round(z1 - z0, 3),
    },
    "bbox": [round(v, 3) for v in (x0, x1, y0, y1, z0, z1)],
    "scala": round(s, 5),
    "texture": tex_report,
    "prima_byte": os.path.getsize(SRC),
}
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    export_image_format="AUTO",
    export_yup=True,
    export_apply=False,
    export_animations=False,
)
stats["dopo_byte"] = os.path.getsize(OUT)
print("ANIM_PREP_JSON:" + json.dumps(stats))
print("[prep_anim] scritto", OUT, os.path.getsize(OUT), "byte")
