"""preview_glb.py - render di controllo con inquadratura calcolata a mano.

Uso: blender -b -P preview_glb.py -- modello.glb cartella_out [risoluzione]
Produce 4 viste: fronte, lato, retro, tre quarti.
Non usa operatori di viewport (in background non funzionano): calcola la camera
dalla bounding box e la punta sul centro.
"""

import sys
import math
import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P preview_glb.py -- modello.glb cartella_out [res]")
SRC, OUT = argv[0], argv[1]
RES = int(argv[2]) if len(argv) > 2 else 700

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)

meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
if not meshes:
    raise SystemExit("nessuna mesh")

mn = Vector((1e9, 1e9, 1e9))
mx = Vector((-1e9, -1e9, -1e9))
for o in meshes:
    for c in o.bound_box:
        w = o.matrix_world @ Vector(c)
        for i in range(3):
            mn[i] = min(mn[i], w[i])
            mx[i] = max(mx[i], w[i])
center = (mn + mx) / 2
size = max((mx - mn)[i] for i in range(3))
print("[preview] bbox", [round(v, 4) for v in mn], [round(v, 4) for v in mx],
      "centro", [round(v, 4) for v in center], "dimensione", round(size, 4))

# luci
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", type="SUN"))
sun.data.energy = 3.0
sun.rotation_euler = (math.radians(55), 0, math.radians(35))
bpy.context.scene.collection.objects.link(sun)

fill = bpy.data.objects.new("Fill", bpy.data.lights.new("Fill", type="AREA"))
fill.data.energy = 300 * size * size + 50
fill.location = center + Vector((-2.0, -2.0, 1.5)) * size
bpy.context.scene.collection.objects.link(fill)

world = bpy.data.worlds.new("W")
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.6, 0.6, 0.62, 1)
world.node_tree.nodes["Background"].inputs[1].default_value = 1.0
bpy.context.scene.world = world

cam_data = bpy.data.cameras.new("Cam")
cam_data.lens = 60
cam = bpy.data.objects.new("Cam", cam_data)
bpy.context.scene.collection.objects.link(cam)
bpy.context.scene.camera = cam

scene = bpy.context.scene
scene.render.resolution_x = RES
scene.render.resolution_y = RES
scene.render.film_transparent = False
scene.render.image_settings.file_format = "PNG"
# Cycles su CPU: in modalita' headless l'engine EEVEE puo' bloccarsi se non c'e' un contesto GL
scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = 24
scene.cycles.use_denoising = False

# distanza per inquadrare: fov verticale della lente 60 mm su sensore 36 mm
fov = 2 * math.atan(36 / (2 * 60))
dist = (size * 0.62) / math.tan(fov / 2) * 2.0

viste = {
    "fronte": Vector((0, -1, 0.05)),
    "lato": Vector((1, 0, 0.05)),
    "retro": Vector((0, 1, 0.05)),
    "quarti": Vector((0.75, -0.75, 0.35)),
}
for nome, direzione in viste.items():
    d = direzione.normalized()
    cam.location = center + d * dist
    # punta la camera verso il centro
    direzione_vista = (center - cam.location)
    cam.rotation_euler = direzione_vista.to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = f"{OUT}/{nome}.png"
    bpy.ops.render.render(write_still=True)
    print("[preview] scritto", scene.render.filepath)
