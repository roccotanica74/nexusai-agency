"""ripara_capanna2.py - chiude lo spacco residuo sul retro di Capanna2_v01.

Dopo `chiudi_varco.py` (che aveva rimosso il varco posteriore principale)
restava un piccolo spacco verticale tra i conci sul retro (circa 80-82 gradi).
Questo script duplica un settore di parete sano (angolo 88-128 gradi),
lo ruota di -18 gradi e ne riduce leggermente il raggio (0.97) per coprire
lo spacco dall'interno, senza z-fighting con la parete esterna.

Uso: blender -b -P ripara_capanna2.py -- input.glb output.glb
"""
import bpy
import bmesh
import sys
import math
from mathutils import Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P ripara_capanna2.py -- input.glb output.glb")
SRC, OUT = argv[0], argv[1]

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
for o in bpy.context.scene.objects:
    o.select_set(False)
for o in meshes:
    o.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
if len(meshes) > 1:
    bpy.ops.object.join()
obj = bpy.context.view_layer.objects.active
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

me = obj.data
bm = bmesh.new()
bm.from_mesh(me)
xs = [v.co.x for v in bm.verts]
ys = [v.co.y for v in bm.verts]
zs = [v.co.z for v in bm.verts]
cx = (min(xs) + max(xs)) * 0.5
cy = (min(ys) + max(ys)) * 0.5
H = max(zs)
R = max(math.hypot(v.co.x - cx, v.co.y - cy) for v in bm.verts)

target = []
lo = math.radians(88.0)
hi = math.radians(128.0)
for f in bm.faces:
    c = f.calc_center_median()
    r = math.hypot(c.x - cx, c.y - cy)
    a = math.atan2(c.y - cy, c.x - cx)
    if a < 0:
        a += 2.0 * math.pi
    if r > 0.70 * R and 0.35 <= c.z <= 1.18 and lo <= a <= hi:
        target.append(f)

print("facce sorgente:", len(target))
ret = bmesh.ops.duplicate(bm, geom=target)
new_verts = [g for g in ret["geom"] if isinstance(g, bmesh.types.BMVert)]
T = (Matrix.Translation((cx, cy, 0.0))
     @ Matrix.Rotation(math.radians(-18.0), 4, "Z")
     @ Matrix.Diagonal((0.97, 0.97, 1.0, 1.0))
     @ Matrix.Translation((-cx, -cy, 0.0)))
bmesh.ops.transform(bm, matrix=T, verts=new_verts)

bm.to_mesh(me)
bm.free()
me.update()
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_image_format="AUTO",
                          export_yup=True, export_apply=False, export_animations=False)
print("[ripara_capanna2] scritto", OUT)
