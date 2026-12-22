"""aggiungi_saluto.py - aggiunge l'animazione "saluta" (saluto allegro con
braccio alzato, inchino e oscillazione) a un personaggio gia' riggato e animato
di HistoriaKids, preservando tutte le animazioni esistenti.

Uso (headless):
  blender -b -P aggiungi_saluto.py -- <input.glb> <output.glb> [--qa cartella]
"""
import bpy
import math
import sys
import os
import json
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P aggiungi_saluto.py -- input.glb output.glb [--qa cartella]")
SRC, OUT = argv[0], argv[1]
QA = argv[argv.index("--qa") + 1] if "--qa" in argv else None
FPS = 30

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
scene = bpy.context.scene
scene.render.fps = FPS
arm = next((o for o in scene.objects if o.type == "ARMATURE"), None)
if arm is None:
    raise SystemExit("nessuna armature in " + SRC)
arm.animation_data_create()
print("[saluto] armature:", arm.name, "| ossa:", len(arm.pose.bones))


def rest_basis(pb):
    return pb.bone.matrix_local.to_3x3()


def world_rot(pb, rots):
    R = Matrix.Identity(3)
    for axis, deg in rots:
        R = Matrix.Rotation(math.radians(deg), 3, axis) @ R
    rest = rest_basis(pb)
    local = rest.inverted() @ R @ rest
    q = local.to_quaternion()
    if q.w < 0:
        q.negate()
    pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = q


def world_loc(pb, vec):
    rest = rest_basis(pb)
    pb.location = rest.inverted() @ Vector(vec)


def apply_pose(pose, ossa):
    for name in ossa:
        pb = arm.pose.bones.get(name)
        if pb is None:
            continue
        spec = pose.get(name)
        if spec is None:
            pb.rotation_mode = "QUATERNION"
            pb.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
            pb.location = (0.0, 0.0, 0.0)
            continue
        world_rot(pb, spec.get("rot", []))
        if "loc" in spec:
            world_loc(pb, spec["loc"])
        else:
            pb.location = (0.0, 0.0, 0.0)


def key_pose(frame, pose, ossa):
    apply_pose(pose, ossa)
    for name in ossa:
        pb = arm.pose.bones.get(name)
        if pb is None:
            continue
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        pb.keyframe_insert("location", frame=frame)


OSSA = [pb.name for pb in arm.pose.bones if pb.name != "neutral_bone"]


def merge(*dicts):
    out = {}
    for d in dicts:
        for k, v in d.items():
            out[k] = v
    return out


def arms_down(spread=72.0, bend=15.0):
    return {
        "UpperArmL": {"rot": [("Y", -spread)]},
        "UpperArmR": {"rot": [("Y", spread)]},
        "LowerArmL": {"rot": [("Z", -bend)]},
        "LowerArmR": {"rot": [("Z", bend)]},
    }


def saluta_pose(ph):
    """Saluto allegro: braccio destro alzato che saluta, braccio sinistro
    aperto in segno benevolo, busto inclinato in avanti, testa inclinata e
    piccolo rimbalzo felice. Ciclo continuo e morbido (ph 0..1)."""
    a = 2 * math.pi * ph
    s = math.sin(a)
    s2 = math.sin(a + 0.8)
    c = 0.5 - 0.5 * math.cos(2 * a)
    onda = math.sin(2 * a)
    return merge({
        "Hips": {"rot": [("Z", 1.4 * s)], "loc": (0.005 * s, 0.0, 0.004 * c)},
        "Spine": {"rot": [("X", 2.2 + 1.2 * c), ("Z", 2.0 * s)]},
        "Chest": {"rot": [("X", 1.8 + 1.0 * c), ("Z", 3.0 * s)]},
        "Neck": {"rot": [("X", -1.0 - 0.8 * c)]},
        "Head": {"rot": [("X", 2.0 + 1.8 * s2), ("Z", 4.0 * s), ("Y", 2.0 * s)]},
        "ShoulderR": {"rot": [("Y", 6.0 + 2.0 * s)]},
        "UpperArmR": {"rot": [("Y", -56.0 + 7.0 * s), ("X", 14.0 + 4.0 * onda)]},
        "LowerArmR": {"rot": [("Z", 30.0 + 24.0 * s2)]},
        "HandR": {"rot": [("Z", 20.0 * s)]},
        "UpperArmL": {"rot": [("Y", -34.0 - 3.0 * s), ("X", 8.0)]},
        "LowerArmL": {"rot": [("Z", -(16.0 + 5.0 * s2))]},
        "HandL": {"rot": [("Z", -5.0)]},
        "UpperLegL": {"rot": [("X", 2.0), ("Y", -1.0 * s)]},
        "UpperLegR": {"rot": [("X", -1.5), ("Y", -1.0 * s)]},
        "LowerLegL": {"rot": [("X", -3.0 - 1.0 * c)]},
        "LowerLegR": {"rot": [("X", -3.0 - 1.0 * c)]},
        "FootL": {"rot": [("X", 1.0)]},
        "FootR": {"rot": [("X", 1.0)]},
    })


# rimuove un eventuale saluta precedente
old = bpy.data.actions.get("saluta")
if old is not None:
    bpy.data.actions.remove(old)
for tr in list(arm.animation_data.nla_tracks):
    if tr.name == "saluta":
        arm.animation_data.nla_tracks.remove(tr)

azione = bpy.data.actions.new("saluta")
arm.animation_data.action = azione
frames = []
for f in range(1, 47, 3):
    ph = (f - 1) / 45.0
    key_pose(f, saluta_pose(ph), OSSA)
    frames.append(f)
azione.use_fake_user = True
arm.animation_data.action = None

# NLA: una traccia per azione (le esistenti restano)
nomi_tracce = {tr.name for tr in arm.animation_data.nla_tracks}
for act in bpy.data.actions:
    if act.name == "saluta" or act.name in nomi_tracce:
        continue
    tr = arm.animation_data.nla_tracks.new()
    tr.name = act.name
    st = tr.strips.new(act.name, int(act.frame_range[0]), act)
    st.name = act.name
tr = arm.animation_data.nla_tracks.new()
tr.name = "saluta"
st = tr.strips.new("saluta", 1, azione)
st.name = "saluta"

if QA:
    os.makedirs(QA, exist_ok=True)
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 16
    scene.cycles.use_denoising = False
    scene.render.resolution_x = 480
    scene.render.resolution_y = 480
    scene.render.image_settings.file_format = "PNG"
    world = bpy.data.worlds.new("W")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.6, 0.6, 0.62, 1)
    scene.world = world
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", type="SUN"))
    sun.data.energy = 3.0
    sun.rotation_euler = (math.radians(50), 0, math.radians(30))
    scene.collection.objects.link(sun)
    cam_data = bpy.data.cameras.new("Cam")
    cam_data.lens = 50
    cam = bpy.data.objects.new("Cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    cam.location = Vector((1.1, 2.9, 1.05))
    target = Vector((0, 0, 0.85))
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    for t in arm.animation_data.nla_tracks:
        t.mute = True
    for frame, tag in [(1, "saluta_a"), (13, "saluta_b"), (25, "saluta_c"), (37, "saluta_d")]:
        arm.animation_data.action = azione
        scene.frame_set(frame)
        scene.render.filepath = os.path.join(QA, tag + ".png")
        bpy.ops.render.render(write_still=True)
        print("[saluto] QA", tag)
    arm.animation_data.action = None
    for t in arm.animation_data.nla_tracks:
        t.mute = False

for o in scene.objects:
    o.select_set(True)
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    export_yup=True,
    export_apply=False,
    export_animations=True,
    export_animation_mode="NLA_TRACKS",
    export_skins=True,
    export_frame_range=False,
    export_optimize_animation_size=False,
)
print("SALUTO_JSON:" + json.dumps({
    "input": os.path.basename(SRC),
    "output": os.path.basename(OUT),
    "azione": "saluta",
    "frame": frames[0] if frames else 0,
    "azioni": sorted(a.name for a in bpy.data.actions),
    "tracce": sorted(t.name for t in arm.animation_data.nla_tracks),
    "byte": os.path.getsize(OUT),
}))
print("[saluto] esportato", OUT, os.path.getsize(OUT), "byte")
