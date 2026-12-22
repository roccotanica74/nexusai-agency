"""aggiungi_seduto.py - aggiunge l'animazione "seduto" (Capotribu seduto
vicino al fuoco, respirazione e piccolo movimento della testa) a un
personaggio riggato di HistoriaKids, preservando le animazioni esistenti.

Uso (headless):
  blender -b -P aggiungi_seduto.py -- <input.glb> <output.glb> [--qa cartella]
"""
import bpy
import math
import sys
import os
import json
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P aggiungi_seduto.py -- input.glb output.glb [--qa cartella]")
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

# misure delle gambe per calcolare l'abbassamento del bacino
bones = {}
for n in ["Hips", "UpperLegL", "LowerLegL", "FootL", "UpperLegR", "LowerLegR", "FootR"]:
    b = arm.data.bones.get(n)
    if b is not None:
        bones[n] = b
head_z = bones["Hips"].head_local.z
knee_z = bones["UpperLegL"].head_local.z
ankle_z = bones["UpperLegL"].tail_local.z
toe_z = bones["FootL"].tail_local.z
thigh_len = abs(knee_z - ankle_z)
shin_len = abs(ankle_z - toe_z) if abs(ankle_z - toe_z) > 0.1 else abs(bones["LowerLegL"].length)
# lunghezza effettiva delle ossa
thigh_len = bones["UpperLegL"].length
shin_len = bones["LowerLegL"].length
foot_len = bones["FootL"].length
drop = thigh_len * 0.93
print("[seduto] thigh=%.3f shin=%.3f foot=%.3f drop=%.3f" % (thigh_len, shin_len, foot_len, drop))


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


def seduto_pose(ph):
    a = 2 * math.pi * ph
    b = math.sin(a)
    b2 = math.sin(a + 0.8)
    return {
        "Hips": {"rot": [("X", -2.0 + 0.6 * b)], "loc": (0.0, 0.0, -drop)},
        "Spine": {"rot": [("X", -4.0 + 1.0 * b)]},
        "Chest": {"rot": [("X", -2.0 + 1.4 * b)]},
        "Neck": {"rot": [("X", 2.0 + 0.8 * b)]},
        "Head": {"rot": [("X", 3.0 - 1.2 * b2), ("Z", 3.0 * b)]},
        "UpperLegL": {"rot": [("X", 84.0)]},
        "UpperLegR": {"rot": [("X", 84.0)]},
        "LowerLegL": {"rot": [("X", -84.0)]},
        "LowerLegR": {"rot": [("X", -84.0)]},
        "FootL": {"rot": [("X", 0.0)]},
        "FootR": {"rot": [("X", 0.0)]},
        "ShoulderL": {"rot": [("Y", -3.0 * b)]},
        "ShoulderR": {"rot": [("Y", 3.0 * b)]},
        "UpperArmL": {"rot": [("Y", -66.0 + 1.5 * b), ("X", 12.0)]},
        "UpperArmR": {"rot": [("Y", 66.0 - 1.5 * b), ("X", 12.0)]},
        "LowerArmL": {"rot": [("Z", -38.0 + 2.0 * b2)]},
        "LowerArmR": {"rot": [("Z", 38.0 - 2.0 * b2)]},
        "HandL": {"rot": [("X", 10.0)]},
        "HandR": {"rot": [("X", 10.0)]},
    }


old = bpy.data.actions.get("seduto")
if old is not None:
    bpy.data.actions.remove(old)
for tr in list(arm.animation_data.nla_tracks):
    if tr.name == "seduto":
        arm.animation_data.nla_tracks.remove(tr)
azione = bpy.data.actions.new("seduto")
arm.animation_data.action = azione
frames = []
for f in range(1, 91, 4):
    ph = (f - 1) / 90.0
    key_pose(f, seduto_pose(ph), OSSA)
    frames.append(f)
azione.use_fake_user = True
arm.animation_data.action = None

nomi_tracce = {tr.name for tr in arm.animation_data.nla_tracks}
for act in bpy.data.actions:
    if act.name == "seduto" or act.name in nomi_tracce:
        continue
    tr = arm.animation_data.nla_tracks.new()
    tr.name = act.name
    st = tr.strips.new(act.name, int(act.frame_range[0]), act)
    st.name = act.name
tr = arm.animation_data.nla_tracks.new()
tr.name = "seduto"
st = tr.strips.new("seduto", 1, azione)
st.name = "seduto"

if QA:
    os.makedirs(QA, exist_ok=True)
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 16
    scene.cycles.use_denoising = False
    scene.render.resolution_x = 520
    scene.render.resolution_y = 520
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
    cam.location = Vector((2.5, 2.7, 1.25))
    target = Vector((0, 0, 0.55))
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    for t in arm.animation_data.nla_tracks:
        t.mute = True
    arm.animation_data.action = azione
    scene.frame_set(1)
    scene.render.filepath = os.path.join(QA, "seduto_a.png")
    bpy.ops.render.render(write_still=True)
    scene.frame_set(45)
    scene.render.filepath = os.path.join(QA, "seduto_b.png")
    bpy.ops.render.render(write_still=True)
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
print("SEDUTO_JSON:" + json.dumps({
    "output": os.path.basename(OUT), "azione": "seduto", "drop": round(drop, 3),
    "azioni": sorted(a.name for a in bpy.data.actions), "byte": os.path.getsize(OUT),
}))
print("[seduto] esportato", OUT, os.path.getsize(OUT), "byte")
