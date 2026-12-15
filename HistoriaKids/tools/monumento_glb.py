"""monumento_glb.py - prepara un modello di monumento per il gioco:
  scala a un'altezza in metri, base a terra (z=0), centro xy in (0,0),
  decima al budget di triangoli, esporta GLB. Nessuna rotazione: il fronte
  resta verso +Z glTF (in Godot: verso il giocatore che arriva dal +Z).

Uso:
  blender -b -P monumento_glb.py -- input.glb output.glb [altezza_m] [max_tris] [rot_deg]
"""
import bpy
import sys
import math
import json
import os
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P monumento_glb.py -- input.glb output.glb [altezza_m] [max_tris] [rot_deg]")
SRC, OUT = argv[0], argv[1]
TARGET_H = float(argv[2]) if len(argv) > 2 else 11.0
TARGET_TRIS = int(argv[3]) if len(argv) > 3 else 60000
ROT_DEG = float(argv[4]) if len(argv) > 4 else 0.0

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
if not meshes:
    raise SystemExit("nessuna mesh")
for o in bpy.context.scene.objects:
    o.select_set(False)
for o in meshes:
    o.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
if len(meshes) > 1:
    bpy.ops.object.join()
obj = bpy.context.view_layer.objects.active
obj.name = "Monumento"
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
me = obj.data

if abs(ROT_DEG) > 1e-3:
    me.transform(Matrix.Rotation(math.radians(ROT_DEG), 4, "Z"))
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
wx, wy, wz = x1 - x0, y1 - y0, z1 - z0
stats = {
    "input": SRC,
    "tris_prima": tris_before,
    "tris_dopo": tris_after,
    "dimensioni_m": {"x": round(wx, 3), "y": round(wy, 3), "z": round(wz, 3)},
    "base_xy_centro": [round((x0 + x1) / 2.0, 4), round((y0 + y1) / 2.0, 4)],
    "z_min": round(z0, 4),
    "raggio_ingombro_m": round(max(wx, wy) / 2.0, 3),
    "scala": round(s, 5),
    "rotazione_deg": ROT_DEG,
}
print("MONUMENTO_JSON:" + json.dumps(stats))
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    export_yup=True,
    export_apply=False,
    export_animations=False,
)
print("[monumento] scritto", OUT, os.path.getsize(OUT), "byte")
