"""chiudi_varco.py - chiude un secondo varco (porta sul retro) di una capanna:
duplica un settore di parete adiacente e lo ruota attorno all'asse della capanna
fino a coprire il varco. La rotazione attorno a Z conserva curvatura, UV e stile.

Uso: blender -b -P chiudi_varco.py -- input.glb output.glb [gradi_centro_varco=90]
"""
import bpy
import bmesh
import sys
import math
import json
from mathutils import Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P chiudi_varco.py -- input.glb output.glb [centro_deg]")
SRC, OUT = argv[0], argv[1]
CENTRO = math.radians(float(argv[2]) if len(argv) > 2 else 90.0)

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
H = max(v.co.z for v in bm.verts)
R = max(math.hypot(v.co.x, v.co.y) for v in bm.verts)

# facce del muro: (angolo, z, raggio, faccia)
muro = []
for f in bm.faces:
    c = f.calc_center_median()
    r = math.hypot(c.x, c.y)
    if r > 0.70 * R and c.z < 0.62 * H:
        muro.append((math.atan2(c.y, c.x), c.z, r, f))

# 1) varco: fascia bassa del muro (sotto il tetto), griglia angolare di 2 gradi
STEP = math.radians(2.0)
band_lo, band_hi = 0.14 * H, 0.30 * H
occ = set()
for a, z, r, f in muro:
    if band_lo <= z <= band_hi:
        occ.add(int(round(a / STEP)))

k0 = int(round(CENTRO / STEP))
if k0 in occ:
    print("VARCO_JSON:" + json.dumps({"trovato": False, "motivo": "nessun buco al centro"}))
    raise SystemExit(0)
k = k0
while (k - 1) not in occ:
    k -= 1
a = (k - 0.5) * STEP
k = k0
while (k + 1) not in occ:
    k += 1
b = (k + 0.5) * STEP
width = b - a
print("varco angolare: da %.1f a %.1f deg (%.1f deg)" % (math.degrees(a), math.degrees(b), math.degrees(width)))

# 2) altezza del varco: massima z con assenza di pareti dentro [a, b]
DZ = 0.2
dentro = [z for ang, z, r, f in muro if a < ang < b]
zmax = 0.0
zb = 0.0
while zb < 0.62 * H:
    zc = zb + DZ * 0.5
    if not any(abs(z - zc) < DZ * 0.55 for z in dentro):
        zmax = zc
    zb += DZ
print("altezza varco:", round(zmax, 2))
if zmax <= 0.0:
    raise SystemExit("altezza varco non trovata")

# 3) settore sorgente subito dopo il varco (stesso cilindro: rotazione attorno a Z)
ov = math.radians(2.5)
src_lo = b - ov
src_hi = b + width + ov
z_lim = zmax + DZ * 0.5
sel = []
for ang, z, r, f in muro:
    if z > z_lim:
        continue
    x = ang
    while x < src_lo:
        x += 2 * math.pi
    if x <= src_hi:
        sel.append(f)

print("facce sorgente:", len(sel))
ret = bmesh.ops.duplicate(bm, geom=sel)
new_verts = [g for g in ret["geom"] if isinstance(g, bmesh.types.BMVert)]
bmesh.ops.transform(bm, matrix=Matrix.Rotation(-width, 4, "Z"), verts=new_verts)

bm.to_mesh(me)
bm.free()
me.update()

print("VARCO_JSON:" + json.dumps({"trovato": True, "gradi": round(math.degrees(width), 1),
                                  "z_max": round(zmax, 2), "facce_copiate": len(sel)}))
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_image_format="AUTO",
                          export_yup=True, export_apply=False, export_animations=False)
print("[varco] scritto", OUT)
