"""prep_oggetti2.py - prepara i modelli 3D generati da Desktop\\oggetti2:
importa il GLB di Rodin, unisce le mesh, applica trasformazioni, normalizza
dimensioni e origine (base a terra, centro XZ), decima, riduce le texture a
1024 px, salva il file .blend sorgente ed esporta il GLB per il gioco.

Uso:
  blender -b -P prep_oggetti2.py -- input.glb output.glb output.blend tipo [max_tris]
tipo: corda | tavola | torcia | vaso | ponte
"""
import bpy
import sys
import os
import json

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 4:
    raise SystemExit("uso: prep_oggetti2.py -- input.glb output.glb output.blend tipo [max_tris]")
SRC, OUT_GLB, OUT_BLEND, TIPO = argv[0], argv[1], argv[2], argv[3].lower()
MAX_TRIS = int(argv[4]) if len(argv) > 4 else ({ "ponte": 28000 }.get(TIPO, 14000))

TARGET = {
    # tipo: (asse, dimensione_target_m)
    "corda": ("max_horiz", 0.55),
    "tavola": ("max_horiz", 1.80),
    "torcia": ("height", 0.95),
    "vaso": ("height", 0.42),
    "ponte": ("max_dim", 1.0),
}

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
obj.name = "Asset_" + TIPO
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

me = obj.data
me.calc_loop_triangles()
tris_before = len(me.loop_triangles)

# dimensioni e normalizzazione
xs = [v.co.x for v in me.vertices]
ys = [v.co.y for v in me.vertices]
zs = [v.co.z for v in me.vertices]
dx, dy, dz = max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs)
kind, target = TARGET.get(TIPO, ("max_dim", 1.0))
if kind == "height":
    s = target / max(dz, 1e-6)
elif kind == "max_horiz":
    s = target / max(dx, dy, 1e-6)
else:
    s = target / max(dx, dy, dz, 1e-6)
obj.scale = (s, s, s)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

# base a terra (Z=0), centro XZ in (0,0)
me = obj.data
xs = [v.co.x for v in me.vertices]
ys = [v.co.y for v in me.vertices]
zs = [v.co.z for v in me.vertices]
cx = (min(xs) + max(xs)) * 0.5
cy = (min(ys) + max(ys)) * 0.5
zmin = min(zs)
for v in me.vertices:
    v.co.x -= cx
    v.co.y -= cy
    v.co.z -= zmin
me.update()

# decimazione se necessario
me.calc_loop_triangles()
if MAX_TRIS > 0 and len(me.loop_triangles) > MAX_TRIS:
    mod = obj.modifiers.new("dec", "DECIMATE")
    mod.decimate_type = "COLLAPSE"
    mod.ratio = MAX_TRIS / float(len(me.loop_triangles)) * 1.005
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)

# texture massimo 1024 px, impacchettate nel .blend
for img in bpy.data.images:
    if img.size[0] == 0 or img.size[1] == 0:
        continue
    if max(img.size[0], img.size[1]) > 1024:
        r = 1024.0 / float(max(img.size[0], img.size[1]))
        img.scale(max(1, int(round(img.size[0] * r))), max(1, int(round(img.size[1] * r))))
        img.update()
    try:
        if img.packed_file is not None:
            img.pack()
    except Exception:
        pass

os.makedirs(os.path.dirname(OUT_GLB), exist_ok=True)
os.makedirs(os.path.dirname(OUT_BLEND), exist_ok=True)

# salva il .blend sorgente (testo + mesh + materiali + texture)
bpy.ops.wm.save_as_mainfile(filepath=OUT_BLEND)

# esporta GLB per Godot
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(
    filepath=OUT_GLB,
    export_format="GLB",
    export_image_format="AUTO",
    export_yup=True,
    export_apply=False,
    export_animations=False,
)

me = obj.data
me.calc_loop_triangles()
xs = [v.co.x for v in me.vertices]
ys = [v.co.y for v in me.vertices]
zs = [v.co.z for v in me.vertices]
print("OGGETTO2_JSON:" + json.dumps({
    "tipo": TIPO,
    "input": os.path.basename(SRC),
    "tris_prima": tris_before,
    "tris_dopo": len(me.loop_triangles),
    "dimensioni_m": [round(max(xs) - min(xs), 3), round(max(ys) - min(ys), 3), round(max(zs) - min(zs), 3)],
    "glb": OUT_GLB, "glb_byte": os.path.getsize(OUT_GLB),
    "blend": OUT_BLEND, "blend_byte": os.path.getsize(OUT_BLEND),
}))
