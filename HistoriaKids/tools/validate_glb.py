import bpy, sys, os, json, math
from mathutils import Vector

## Validatore GLB per HistoriaKids.
## Uso: blender -b -P validate_glb.py -- /path/model.glb /outdir

argv = sys.argv
args = argv[argv.index("--") + 1:] if "--" in argv else []
SRC = args[0] if len(args) > 0 else ""
OUTDIR = args[1] if len(args) > 1 else "/tmp/validate"

report = {"file": os.path.basename(SRC) if SRC else "", "ok": False, "problems": [], "warnings": []}

if not SRC or not os.path.exists(SRC):
    report["problems"].append("file non trovato")
    print("REPORT_JSON=" + json.dumps(report))
    raise SystemExit(1)

os.makedirs(OUTDIR, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
try:
    bpy.ops.import_scene.gltf(filepath=SRC)
except Exception as e:
    report["problems"].append("import fallito: " + str(e)[:120])
    print("REPORT_JSON=" + json.dumps(report))
    raise SystemExit(1)

meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
if not meshes:
    report["problems"].append("nessuna mesh nel file")
    print("REPORT_JSON=" + json.dumps(report))
    raise SystemExit(1)

def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)

total = sum(tris(o) for o in meshes)
report["oggetti"] = len(meshes)
report["triangoli"] = total
report["materiali"] = len({m.name for o in meshes for m in o.data.materials if m})
report["mesh_senza_uv"] = [o.name for o in meshes if len(o.data.uv_layers) == 0]

# bounding box complessiva
pts = []
for o in meshes:
    pts.extend([o.matrix_world @ Vector(c) for c in o.bound_box])
mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
size = mx - mn
report["dimensioni_m"] = {"x": round(size.x, 3), "y": round(size.y, 3), "z": round(size.z, 3)}
report["base_a_terra"] = round(mn.z, 3)
report["centro_xy"] = {"x": round((mn.x + mx.x) / 2, 3), "y": round((mn.y + mx.y) / 2, 3)}

# texture
imgs = []
for i in bpy.data.images:
    if i.size[0] > 0:
        imgs.append({"nome": i.name, "w": i.size[0], "h": i.size[1]})
report["texture"] = imgs

# controlli
if total > 80000:
    report["problems"].append("troppi triangoli: %d (max consigliato 60k per monumenti)" % total)
elif total > 60000:
    report["warnings"].append("triangoli alti: %d" % total)

if abs(mn.z) > 0.05:
    report["warnings"].append("base non a y=0 (offset %.3f m)" % mn.z)

cx = (mn.x + mx.x) / 2
cy = (mn.y + mx.y) / 2
if abs(cx) > 0.05 or abs(cy) > 0.05:
    report["warnings"].append("origine non centrata (x=%.2f, y=%.2f)" % (cx, cy))

if size.z < 0.05 or size.z > 60:
    report["problems"].append("altezza sospetta: %.2f m (controlla la scala)" % size.z)

if report["mesh_senza_uv"]:
    report["problems"].append("mesh senza UV: " + ", ".join(report["mesh_senza_uv"][:3]))

for im in imgs:
    if max(im["w"], im["h"]) > 2048:
        report["warnings"].append("texture oltre 2K: " + im["nome"])

# render di controllo
try:
    scn = bpy.context.scene
    scn.render.engine = 'CYCLES'
    scn.cycles.device = 'CPU'
    scn.cycles.samples = 24
    scn.render.resolution_x = 800
    scn.render.resolution_y = 700
    world = bpy.data.worlds.new("W"); scn.world = world; world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    bg.inputs[0].default_value = (0.5, 0.62, 0.82, 1); bg.inputs[1].default_value = 1.3
    sd = bpy.data.lights.new("sun", 'SUN'); sd.energy = 4.0
    sun = bpy.data.objects.new("sun", sd); scn.collection.objects.link(sun)
    sun.rotation_euler = (math.radians(55), 0, math.radians(-40))
    cd = bpy.data.cameras.new("cam"); cd.lens = 40
    cam = bpy.data.objects.new("cam", cd); scn.collection.objects.link(cam); scn.camera = cam
    c = (mn + mx) * 0.5
    dist = max(size.x, size.y, size.z) * 1.8
    for name, ang in (("fronte", -90.0), ("prospettiva", -55.0)):
        a = math.radians(ang)
        cam.location = Vector((c.x + dist * math.cos(a), c.y + dist * math.sin(a), c.z + size.z * 0.35))
        cam.rotation_euler = (c - cam.location).to_track_quat('-Z', 'Y').to_euler()
        scn.render.filepath = os.path.join(OUTDIR, "prev_" + name + ".png")
        bpy.ops.render.render(write_still=True)
    report["render"] = ["prev_fronte.png", "prev_prospettiva.png"]
except Exception as e:
    report["warnings"].append("render non riuscito: " + str(e)[:80])

report["ok"] = len(report["problems"]) == 0
print("REPORT_JSON=" + json.dumps(report))
