"""pulizia_asset.py - importa un gltf/glb (es. Poly Haven), unisce le mesh,
decima a un budget di triangoli ed esporta un GLB singolo con texture embedded.

Uso: blender -b -P pulizia_asset.py -- input.gltf output.glb [max_tris]
"""
import bpy
import sys
import json
import os

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P pulizia_asset.py -- input.gltf output.glb [max_tris]")
SRC, OUT = argv[0], argv[1]
TARGET = int(argv[2]) if len(argv) > 2 else 0

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
if not meshes:
    raise SystemExit("nessuna mesh in " + SRC)
for o in bpy.context.scene.objects:
    o.select_set(False)
for o in meshes:
    o.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
if len(meshes) > 1:
    bpy.ops.object.join()
obj = bpy.context.view_layer.objects.active
obj.name = "Asset"
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
me = obj.data
me.calc_loop_triangles()
tb = len(me.loop_triangles)
if TARGET > 0 and tb > TARGET:
    mod = obj.modifiers.new("dec", "DECIMATE")
    mod.decimate_type = "COLLAPSE"
    mod.ratio = TARGET / float(tb) * 1.005
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
me.calc_loop_triangles()
ta = len(me.loop_triangles)
xs = [v.co.x for v in me.vertices]
ys = [v.co.y for v in me.vertices]
zs = [v.co.z for v in me.vertices]
info = {
    "input": os.path.basename(SRC),
    "mesh_originali": len(meshes),
    "tris_prima": tb,
    "tris_dopo": ta,
    "dimensioni_m": [round(max(xs) - min(xs), 3), round(max(ys) - min(ys), 3), round(max(zs) - min(zs), 3)],
    "z_min": round(min(zs), 3),
}
print("ASSET_JSON:" + json.dumps(info))
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    export_yup=True,
    export_apply=False,
    export_animations=False,
)
print("[pulizia] scritto", OUT, os.path.getsize(OUT), "byte")
