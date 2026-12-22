"""anima_quadrupede.py - animazioni per gli animali quadrupedi di HistoriaKids.

Uso (headless):
  blender -b -P anima_quadrupede.py -- <rig.glb> <out.glb> [specie] [--qa cartella]

Azioni create (30 fps, loop morbidi):
  idle   - respirazione, testa vigile, coda e piccoli spostamenti di peso
  graze  - bruca l'erba: collo e testa in basso, piccoli movimenti di bocca
  walk   - passo in sequenza laterale a 4 tempi (post. sx, ant. sx, post. dx, ant. dx)
  trot   - trotto a 2 tempi con coppie diagonali
  run    - galoppo veloce per la fuga (collana flessa/estensione, coda alta)

Convenzioni (spazio armature): animale rivolto verso +Y, alto +Z, destra +X.
Rotazione attorno a X positiva = zampa in avanti; LowerLeg negativa = ginocchio
piegato (zoccolo sollevato); Neck/Head negative = testa in basso.
"""
import bpy
import math
import os
import sys
import json
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P anima_quadrupede.py -- rig.glb out.glb [specie] [--qa cartella]")
SRC, OUT = argv[0], argv[1]
specie = argv[2].lower() if len(argv) > 2 and not argv[2].startswith("--") else os.path.basename(SRC).lower()
QA = argv[argv.index("--qa") + 1] if "--qa" in argv else None
FPS = 30

CFG = {
    "sheep": {"walk_amp": 21.0, "walk_knee": 26.0, "trot_amp": 29.0, "trot_knee": 40.0, "run_amp": 36.0, "run_knee": 52.0},
    "pecora": {"walk_amp": 21.0, "walk_knee": 26.0, "trot_amp": 29.0, "trot_knee": 40.0, "run_amp": 36.0, "run_knee": 52.0},
    "mouflon": {"walk_amp": 21.0, "walk_knee": 26.0, "trot_amp": 29.0, "trot_knee": 40.0, "run_amp": 36.0, "run_knee": 52.0},
    "muflone": {"walk_amp": 21.0, "walk_knee": 26.0, "trot_amp": 29.0, "trot_knee": 40.0, "run_amp": 36.0, "run_knee": 52.0},
    "boar": {"walk_amp": 19.0, "walk_knee": 24.0, "trot_amp": 27.0, "trot_knee": 36.0, "run_amp": 34.0, "run_knee": 48.0},
    "cinghiale": {"walk_amp": 19.0, "walk_knee": 24.0, "trot_amp": 27.0, "trot_knee": 36.0, "run_amp": 34.0, "run_knee": 48.0},
    "deer": {"walk_amp": 23.0, "walk_knee": 29.0, "trot_amp": 32.0, "trot_knee": 44.0, "run_amp": 40.0, "run_knee": 58.0},
    "cervo": {"walk_amp": 23.0, "walk_knee": 29.0, "trot_amp": 32.0, "trot_knee": 44.0, "run_amp": 40.0, "run_knee": 58.0},
}
cfg = {"walk_amp": 21.0, "walk_knee": 26.0, "trot_amp": 29.0, "trot_knee": 40.0, "run_amp": 36.0, "run_knee": 52.0}
for k in CFG:
    if k in specie:
        cfg = CFG[k]
        break

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
scene = bpy.context.scene
scene.render.fps = FPS
arm = next((o for o in scene.objects if o.type == "ARMATURE"), None)
if arm is None:
    raise SystemExit("nessuna armature in " + SRC)
if arm.animation_data is None:
    arm.animation_data_create()
print("[anim_quad] armature:", arm.name, "| ossa:", [b.name for b in arm.pose.bones])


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


OSSA = [pb.name for pb in arm.pose.bones if pb.name != "Root"]


def merge(*dicts):
    out = {}
    for d in dicts:
        for k, v in d.items():
            out[k] = v
    return out


def make_action(name, frames):
    old = bpy.data.actions.get(name)
    if old is not None:
        bpy.data.actions.remove(old)
    action = bpy.data.actions.new(name)
    arm.animation_data.action = action
    for frame, pose in frames:
        key_pose(frame, pose, OSSA)
    action.use_fake_user = True
    arm.animation_data.action = None
    return action


def clamp(v, a=0.0, b=1.0):
    return max(a, min(b, v))


# ---------------------------------------------------------------- IDLE
def idle_pose(ph):
    a = 2 * math.pi * ph
    b = math.sin(a)
    b2 = math.sin(a + 0.9)
    c = 0.5 - 0.5 * math.cos(2 * a)
    return {
        "Spine": {"rot": [("X", 0.8 * b)]},
        "Neck": {"rot": [("X", 1.6 * b), ("Z", 2.5 * b2)]},
        "Head": {"rot": [("X", -1.4 * b2), ("Z", 3.5 * b), ("Y", 1.2 * b)]},
        "Tail": {"rot": [("Z", 13.0 * b2), ("X", -3.0 - 2.0 * c)]},
        "UpperLegFL": {"rot": [("X", 0.8 * b)]},
        "UpperLegFR": {"rot": [("X", -0.8 * b)]},
        "UpperLegHL": {"rot": [("X", -0.6 * b)]},
        "UpperLegHR": {"rot": [("X", 0.6 * b)]},
    }


def build_idle():
    return make_action("idle", [(f, idle_pose((f - 1) / 75.0)) for f in range(1, 77, 3)])


# ---------------------------------------------------------------- GRAZE
def graze_pose(ph):
    a = 2 * math.pi * ph
    b = math.sin(a)
    b2 = math.sin(a + 0.7)
    c = math.sin(2 * a)
    return {
        "Hips": {"rot": [("X", 1.0)]},
        "Spine": {"rot": [("X", -2.0 + 1.2 * b)]},
        "Neck": {"rot": [("X", -38.0 + 2.5 * b), ("Z", 3.0 * b2)]},
        "Head": {"rot": [("X", -26.0 + 4.0 * c + 1.5 * b2), ("Z", 4.0 * b)]},
        "Tail": {"rot": [("Z", 15.0 * b2), ("X", -4.0)]},
        "UpperLegFL": {"rot": [("X", 2.0)]},
        "UpperLegFR": {"rot": [("X", 2.0)]},
        "LowerLegFL": {"rot": [("X", -1.5)]},
        "LowerLegFR": {"rot": [("X", -1.5)]},
    }


def build_graze():
    return make_action("graze", [(f, graze_pose((f - 1) / 120.0)) for f in range(1, 122, 4)])


# ---------------------------------------------------------------- ANDATURE
def leg_pose(nome, ph, off, amp, knee_amp, hoof_amp, lift_power=1.25, knee_base=2.0):
    ang = 2 * math.pi * (ph - off)
    s = math.sin(ang)
    c = math.cos(ang)
    lift = max(0.0, c) ** lift_power
    # durante la spinta (gamba indietro) il ginocchio resta quasi disteso
    upper = amp * s + 1.0
    lower = -(knee_base + knee_amp * lift)
    hoof = hoof_amp * math.sin(ang + 0.5) - 0.28 * lower
    return {
        "UpperLeg" + nome: {"rot": [("X", upper)]},
        "LowerLeg" + nome: {"rot": [("X", lower)]},
        "Hoof" + nome: {"rot": [("X", hoof)]},
    }


def gait_pose(ph, offsets, amp, knee_amp, hoof_amp, body, lift_power=1.25):
    a = 2 * math.pi * ph
    out = {}
    for nome, off in offsets.items():
        out.update(leg_pose(nome, ph, off, amp, knee_amp, hoof_amp, lift_power))
    s = math.sin(a)
    s2 = math.sin(a + 0.8)
    bob = body.get("bob", 0.008) * (0.5 - 0.5 * math.cos(2 * a))
    roll = body.get("roll", 2.0) * s
    yaw = body.get("yaw", 1.8) * s
    pitch = body.get("pitch", 0.0) + body.get("pitch_amp", 1.5) * math.sin(2 * a)
    neck_bob = body.get("neck", 3.0) * math.sin(2 * a + 0.5)
    out.update({
        "Hips": {"rot": [("X", pitch * 0.4), ("Z", -yaw * 0.7), ("Y", roll)],
                 "loc": (0.0, 0.0, bob)},
        "Spine": {"rot": [("X", pitch), ("Z", yaw), ("Y", -roll * 0.4)]},
        "Neck": {"rot": [("X", neck_bob + body.get("neck_base", 0.0)), ("Z", -yaw * 1.1), ("Y", -roll * 0.5)]},
        "Head": {"rot": [("X", -neck_bob * 0.7 + body.get("head_base", 0.0)), ("Z", yaw * 1.2), ("Y", roll * 0.4)]},
        "Tail": {"rot": [("Z", body.get("tail", 10.0) * s2), ("X", body.get("tail_lift", -4.0))]},
    })
    return out


OFF_WALK = {"HL": 0.0, "FL": 0.25, "HR": 0.5, "FR": 0.75}
OFF_TROT = {"FL": 0.0, "HR": 0.0, "FR": 0.5, "HL": 0.5}
# galoppo: posteriori quasi insieme, anteriori quasi insieme
OFF_RUN = {"HL": 0.0, "HR": 0.09, "FL": 0.50, "FR": 0.59}


def build_walk():
    body = {"bob": 0.006, "roll": 2.4, "yaw": 2.0, "pitch": 0.0, "pitch_amp": 1.2,
            "neck": 2.6, "neck_base": 1.0, "head_base": -1.0, "tail": 11.0, "tail_lift": -4.0}
    return make_action("walk", [(f, gait_pose((f - 1) / 40.0, OFF_WALK, cfg["walk_amp"], cfg["walk_knee"], 9.0, body)) for f in range(1, 42, 2)])


def build_trot():
    body = {"bob": 0.010, "roll": 1.4, "yaw": 1.0, "pitch": 1.5, "pitch_amp": 2.0,
            "neck": 2.0, "neck_base": -1.0, "head_base": 1.0, "tail": 8.0, "tail_lift": -8.0}
    return make_action("trot", [(f, gait_pose((f - 1) / 24.0, OFF_TROT, cfg["trot_amp"], cfg["trot_knee"], 11.0, body, 1.15)) for f in range(1, 26, 2)])


def run_pose(ph):
    a = 2 * math.pi * ph
    out = gait_pose(ph, OFF_RUN, cfg["run_amp"], cfg["run_knee"], 13.0,
                    {"bob": 0.014, "roll": 1.0, "yaw": 1.2, "pitch": 4.0, "pitch_amp": 4.5,
                     "neck": 3.0, "neck_base": -6.0, "head_base": -2.0, "tail": 7.0, "tail_lift": -16.0}, 1.0)
    # flessione/estensione della colonna nel galoppo
    flex = math.sin(a + 0.6)
    out["Spine"] = {"rot": [("X", 4.0 + 5.0 * flex), ("Z", 1.2 * math.sin(a))]}
    out["Neck"] = {"rot": [("X", -6.0 + 4.0 * flex), ("Z", 0.0)]}
    return out


def build_run():
    return make_action("run", [(f, run_pose((f - 1) / 22.0)) for f in range(1, 24, 2)])


actions = [build_idle(), build_graze(), build_walk(), build_trot(), build_run()]
print("[anim_quad] azioni:", [(a.name, tuple(round(v, 1) for v in a.frame_range)) for a in actions])

# --- NLA tracks
arm.animation_data.action = None
for tr in list(arm.animation_data.nla_tracks):
    arm.animation_data.nla_tracks.remove(tr)
for a in actions:
    tr = arm.animation_data.nla_tracks.new()
    tr.name = a.name
    st = tr.strips.new(a.name, int(a.frame_range[0]), a)
    st.name = a.name

# --- QA render (opzionale)
if QA:
    os.makedirs(QA, exist_ok=True)
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 12
    scene.cycles.use_denoising = False
    scene.render.resolution_x = 480
    scene.render.resolution_y = 480
    scene.render.image_settings.file_format = "PNG"
    world = bpy.data.worlds.new("W")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.64, 0.66, 1)
    scene.world = world
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", type="SUN"))
    sun.data.energy = 3.0
    sun.rotation_euler = (math.radians(48), 0, math.radians(35))
    scene.collection.objects.link(sun)
    # bbox per inquadrare
    meshes = [o for o in scene.objects if o.type == "MESH"]
    mn = Vector((1e9, 1e9, 1e9))
    mx = Vector((-1e9, -1e9, -1e9))
    for o in meshes:
        for c in o.bound_box:
            w = o.matrix_world @ Vector(c)
            for i in range(3):
                mn[i] = min(mn[i], w[i])
                mx[i] = max(mx[i], w[i])
    center = (mn + mx) * 0.5
    size = max((mx - mn)[i] for i in range(3))
    cam_data = bpy.data.cameras.new("Cam")
    cam_data.lens = 55
    cam = bpy.data.objects.new("Cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    # vista laterale (dal lato +X) per vedere chiaramente le zampe
    cam.location = center + Vector((size * 2.1, -size * 0.15, size * 0.12))
    cam.rotation_euler = (center - cam.location).to_track_quat("-Z", "Y").to_euler()
    for tr in arm.animation_data.nla_tracks:
        tr.mute = True
    for act, frame, tag in [("idle", 20, "idle"), ("graze", 31, "graze"),
                            ("walk", 11, "walk_a"), ("walk", 31, "walk_b"),
                            ("trot", 7, "trot_a"), ("trot", 19, "trot_b"),
                            ("run", 7, "run_a"), ("run", 17, "run_b")]:
        arm.animation_data.action = bpy.data.actions[act]
        scene.frame_set(frame)
        scene.render.filepath = os.path.join(QA, tag + ".png")
        bpy.ops.render.render(write_still=True)
        print("[anim_quad] QA", tag)
    arm.animation_data.action = None
    for tr in arm.animation_data.nla_tracks:
        tr.mute = False

# --- export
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
print("ANIM_QUAD_JSON:" + json.dumps({
    "input": os.path.basename(SRC),
    "output": os.path.basename(OUT),
    "specie": specie,
    "azioni": sorted(a.name for a in bpy.data.actions),
    "byte": os.path.getsize(OUT),
}))
print("[anim_quad] esportato", OUT, os.path.getsize(OUT), "byte")
