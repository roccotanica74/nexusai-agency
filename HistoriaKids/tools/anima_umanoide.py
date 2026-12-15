"""anima_umanoide.py - crea le animazioni per lo scheletro umanoide di HistoriaKids
e le esporta in un GLB con NLA tracks (una animazione per traccia).

Uso:
  blender -b -P anima_umanoide.py -- <rig.glb> <out.glb> [--qa <cartella>]

Animazioni (30 fps): idle, walk, run, jump, talk.
Convenzioni (armature space): personaggio rivolto verso +Y, alto +Z, destra +X,
sinistra -X.  Rotazione attorno a X positiva = gamba/braccio in avanti.
"""
import bpy
import math
import sys
import os
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P anima_umanoide.py -- rig.glb out.glb [--qa cartella]")
SRC, OUT = argv[0], argv[1]
QA = argv[argv.index("--qa") + 1] if "--qa" in argv else None
FPS = 30

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
scene = bpy.context.scene
scene.render.fps = FPS

arm = next((o for o in scene.objects if o.type == "ARMATURE"), None)
if arm is None:
    raise SystemExit("nessuna armature nel file")
meshes = [o for o in scene.objects if o.type == "MESH"]
print("[anim] armature:", arm.name, "| ossa:", len(arm.pose.bones), "| mesh:", [m.name for m in meshes])


def rest_basis(pb):
    return pb.bone.matrix_local.to_3x3()


def world_rot(pb, rots):
    """rots = lista di (asse 'X'|'Y'|'Z', gradi) applicate in spazio armature."""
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


def apply_pose(pose):
    """pose: {bone: {'rot': [('X', deg), ...], 'loc': (x,y,z)}}"""
    for name, spec in pose.items():
        pb = arm.pose.bones.get(name)
        if pb is None:
            raise SystemExit("osso mancante: " + name)
        world_rot(pb, spec.get("rot", []))
        if "loc" in spec:
            world_loc(pb, spec["loc"])
        else:
            pb.location = (0.0, 0.0, 0.0)


def key_pose(frame, pose):
    apply_pose(pose)
    for name in pose:
        pb = arm.pose.bones[name]
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        pb.keyframe_insert("location", frame=frame)


# ------------------------------------------------------------ definizioni pose
def arms_down(spread=72.0, bend=14.0):
    """braccia lungo i fianchi: sinistra -X si abbassa con Y negativo."""
    return {
        "UpperArmL": {"rot": [("Y", -spread), ("X", 0)]},
        "UpperArmR": {"rot": [("Y", spread), ("X", 0)]},
        "LowerArmL": {"rot": [("Z", -bend)]},
        "LowerArmR": {"rot": [("Z", bend)]},
    }


def merge(*dicts):
    out = {}
    for d in dicts:
        for k, v in d.items():
            out[k] = v
    return out


def make_action(name, frames):
    """frames: lista di (frame, pose_dict)"""
    action = bpy.data.actions.new(name)
    arm.animation_data_create()
    arm.animation_data.action = action
    for frame, pose in frames:
        key_pose(frame, pose)
    action.use_fake_user = True
    arm.animation_data.action = None
    return action


# ---- IDLE (60 frame = 2 s, loop) --------------------------------------------
def build_idle():
    base = merge(arms_down(72, 16), {
        "Hips": {"rot": [], "loc": (0, 0, 0)},
        "Spine": {"rot": [("X", -1)]},
        "Chest": {"rot": [("X", -1)]},
        "Head": {"rot": [("X", 1)]},
        "UpperLegL": {"rot": [("X", 2)]},
        "UpperLegR": {"rot": [("X", -2)]},
        "LowerLegL": {"rot": [("X", -3)]},
        "LowerLegR": {"rot": [("X", -1)]},
    })
    bre = merge(arms_down(69, 18), {
        "Hips": {"rot": [], "loc": (0, 0, 0.008)},
        "Spine": {"rot": [("X", 1)]},
        "Chest": {"rot": [("X", 2)]},
        "Neck": {"rot": [("X", -1)]},
        "Head": {"rot": [("X", -2)]},
        "UpperLegL": {"rot": [("X", 2)]},
        "UpperLegR": {"rot": [("X", -2)]},
        "LowerLegL": {"rot": [("X", -3)]},
        "LowerLegR": {"rot": [("X", -1)]},
    })
    return make_action("idle", [(0, base), (30, bre), (60, base)])


# ---- WALK (30 frame = 1 s, loop) -------------------------------------------
def walk_pose(phase):
    """phase 0..1 (0 = gamba sinistra avanti)"""
    a = 2 * math.pi * phase
    sw = math.sin(a)          # +1 al contatto sinistro avanti
    # gambe
    leg_l = 24 * sw
    leg_r = -24 * sw
    # ginocchia: piegate durante lo swing (quando la gamba va indietro/avanti)
    knee_l = -(6 + 42 * max(0.0, math.sin(a - 0.9)))
    knee_r = -(6 + 42 * max(0.0, math.sin(a - 0.9 + math.pi)))
    # braccia opposte alle gambe, lungo i fianchi
    arm_l = -18 * sw
    arm_r = 18 * sw
    bob = 0.017 * abs(math.cos(a))
    torso = 4.5 * sw            # torsione del busto (spalle in controfase)
    return merge(arms_down(74, 18), {
        "Hips": {"rot": [("Z", -2.5 * sw)], "loc": (0, 0, bob)},
        "Spine": {"rot": [("Z", torso * 0.4), ("X", -2)]},
        "Chest": {"rot": [("Z", torso), ("X", -2)]},
        "Neck": {"rot": [("Z", -torso * 0.4)]},
        "Head": {"rot": [("Z", -torso * 0.3), ("X", 2)]},
        "UpperLegL": {"rot": [("X", leg_l)]},
        "UpperLegR": {"rot": [("X", leg_r)]},
        "LowerLegL": {"rot": [("X", knee_l)]},
        "LowerLegR": {"rot": [("X", knee_r)]},
        "FootL": {"rot": [("X", -8 * sw)]},
        "FootR": {"rot": [("X", 8 * sw)]},
        "UpperArmL": {"rot": [("Y", -74), ("X", arm_l)]},
        "UpperArmR": {"rot": [("Y", 74), ("X", arm_r)]},
        "LowerArmL": {"rot": [("Z", -20)]},
        "LowerArmR": {"rot": [("Z", 20)]},
    })


def build_walk():
    frames = [(f, walk_pose(f / 30.0)) for f in range(0, 31, 3)]
    return make_action("walk", frames)


# ---- RUN (18 frame = 0,6 s, loop) ------------------------------------------
def run_pose(phase):
    a = 2 * math.pi * phase
    sw = math.sin(a)
    leg_l = 42 * sw
    leg_r = -42 * sw
    knee_l = -(15 + 70 * max(0.0, math.sin(a - 1.0)))
    knee_r = -(15 + 70 * max(0.0, math.sin(a - 1.0 + math.pi)))
    arm_l = -36 * sw
    arm_r = 36 * sw
    bob = 0.035 * abs(math.cos(a))
    return merge(arms_down(66, 0), {
        "Hips": {"rot": [("Z", -4 * sw), ("X", -6)], "loc": (0, 0, bob)},
        "Spine": {"rot": [("Z", 3 * sw), ("X", -7)]},
        "Chest": {"rot": [("Z", 6 * sw), ("X", -6)]},
        "Neck": {"rot": [("X", 4)]},
        "Head": {"rot": [("X", 6)]},
        "UpperLegL": {"rot": [("X", leg_l)]},
        "UpperLegR": {"rot": [("X", leg_r)]},
        "LowerLegL": {"rot": [("X", knee_l)]},
        "LowerLegR": {"rot": [("X", knee_r)]},
        "FootL": {"rot": [("X", -12 * sw)]},
        "FootR": {"rot": [("X", 12 * sw)]},
        "UpperArmL": {"rot": [("Y", -66), ("X", arm_l)]},
        "UpperArmR": {"rot": [("Y", 66), ("X", arm_r)]},
        "LowerArmL": {"rot": [("Z", -85)]},
        "LowerArmR": {"rot": [("Z", 85)]},
    })


def build_run():
    frames = [(f, run_pose(f / 18.0)) for f in range(0, 19, 2)]
    return make_action("run", frames)


# ---- JUMP (24 frame = 0,8 s, one-shot) --------------------------------------
def build_jump():
    stand = merge(arms_down(72, 16), {
        "Hips": {"rot": [], "loc": (0, 0, 0)},
    })
    crouch = merge(arms_down(70, 20), {
        "Hips": {"rot": [("X", -10)], "loc": (0, 0, -0.10)},
        "Spine": {"rot": [("X", -14)]},
        "Chest": {"rot": [("X", -8)]},
        "UpperLegL": {"rot": [("X", 42)]},
        "UpperLegR": {"rot": [("X", 42)]},
        "LowerLegL": {"rot": [("X", -78)]},
        "LowerLegR": {"rot": [("X", -78)]},
        "FootL": {"rot": [("X", 26)]},
        "FootR": {"rot": [("X", 26)]},
        "UpperArmL": {"rot": [("Y", -70), ("X", -38)]},
        "UpperArmR": {"rot": [("Y", 70), ("X", -38)]},
    })
    launch = merge({
        "Hips": {"rot": [("X", 4)], "loc": (0, 0, 0.06)},
        "Spine": {"rot": [("X", 4)]},
        "Chest": {"rot": [("X", 4)]},
        "Head": {"rot": [("X", -4)]},
        "UpperLegL": {"rot": [("X", -6)]},
        "UpperLegR": {"rot": [("X", -6)]},
        "LowerLegL": {"rot": [("X", -4)]},
        "LowerLegR": {"rot": [("X", -4)]},
        "FootL": {"rot": [("X", -22)]},
        "FootR": {"rot": [("X", -22)]},
        "UpperArmL": {"rot": [("Y", -30), ("X", 120)]},
        "UpperArmR": {"rot": [("Y", 30), ("X", 120)]},
        "LowerArmL": {"rot": [("Z", -20)]},
        "LowerArmR": {"rot": [("Z", 20)]},
    })
    apex = merge({
        "Hips": {"rot": [("X", -4)], "loc": (0, 0, 0.05)},
        "Spine": {"rot": [("X", -4)]},
        "Chest": {"rot": [("X", -4)]},
        "UpperLegL": {"rot": [("X", 24)]},
        "UpperLegR": {"rot": [("X", 10)]},
        "LowerLegL": {"rot": [("X", -52)]},
        "LowerLegR": {"rot": [("X", -30)]},
        "UpperArmL": {"rot": [("Y", 55), ("X", 25)]},
        "UpperArmR": {"rot": [("Y", -55), ("X", 25)]},
        "LowerArmL": {"rot": [("Z", -35)]},
        "LowerArmR": {"rot": [("Z", 35)]},
    })
    land = merge(arms_down(70, 20), {
        "Hips": {"rot": [("X", -8)], "loc": (0, 0, -0.07)},
        "Spine": {"rot": [("X", -12)]},
        "Chest": {"rot": [("X", -6)]},
        "UpperLegL": {"rot": [("X", 34)]},
        "UpperLegR": {"rot": [("X", 34)]},
        "LowerLegL": {"rot": [("X", -64)]},
        "LowerLegR": {"rot": [("X", -64)]},
        "FootL": {"rot": [("X", 20)]},
        "FootR": {"rot": [("X", 20)]},
        "UpperArmL": {"rot": [("Y", -70), ("X", -12)]},
        "UpperArmR": {"rot": [("Y", 70), ("X", -12)]},
    })
    return make_action("jump", [(0, stand), (5, crouch), (10, launch), (16, apex), (20, stand), (24, land)])


# ---- TALK (45 frame = 1,5 s, loop) -----------------------------------------
def build_talk():
    def pose(gesture, nod):
        return merge(arms_down(72, 16), {
            "Hips": {"rot": [], "loc": (0, 0, 0)},
            "Spine": {"rot": [("X", -1)]},
            "Chest": {"rot": [("X", -1), ("Z", 3 * gesture)]},
            "Neck": {"rot": [("X", nod)]},
            "Head": {"rot": [("X", 4 + nod), ("Z", 4 * gesture)]},
            "UpperLegL": {"rot": [("X", 1)]},
            "UpperLegR": {"rot": [("X", -1)]},
            # braccio destro che gesticola (la mano sale davanti al petto)
            "UpperArmR": {"rot": [("Y", 62 - 8 * gesture), ("X", 26 + 10 * gesture)]},
            "LowerArmR": {"rot": [("Z", 55 + 35 * gesture)]},
            "UpperArmL": {"rot": [("Y", -72), ("X", 0)]},
            "LowerArmL": {"rot": [("Z", -16)]},
        })
    return make_action("talk", [
        (0, pose(0.2, 0)),
        (12, pose(1.0, -3)),
        (24, pose(0.3, 2)),
        (34, pose(0.9, -2)),
        (45, pose(0.2, 0)),
    ])


actions = [build_idle(), build_walk(), build_run(), build_jump(), build_talk()]
print("[anim] azioni create:", [(a.name, tuple(round(v, 1) for v in a.frame_range)) for a in actions])

# --- NLA tracks (una per animazione) ---------------------------------------
arm.animation_data.action = None
# rimuove tracce eventualmente presenti
for tr in list(arm.animation_data.nla_tracks):
    arm.animation_data.nla_tracks.remove(tr)
for a in actions:
    tr = arm.animation_data.nla_tracks.new()
    tr.name = a.name
    st = tr.strips.new(a.name, int(a.frame_range[0]), a)
    st.name = a.name

# --- QA: render di alcune pose ---------------------------------------------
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
    cam.location = Vector((1.1, 2.9, 0.95))
    target = Vector((0, 0, 0.68))
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()

    for tr in arm.animation_data.nla_tracks:
        tr.mute = True
    for act, frame, tag in [("walk", 4, "walk_a"), ("walk", 12, "walk_b"),
                            ("run", 2, "run_a"), ("run", 8, "run_b"),
                            ("jump", 5, "jump_crouch"), ("jump", 10, "jump_launch"),
                            ("talk", 12, "talk"), ("idle", 30, "idle")]:
        a = bpy.data.actions[act]
        arm.animation_data.action = a
        scene.frame_set(frame)
        scene.render.filepath = os.path.join(QA, tag + ".png")
        bpy.ops.render.render(write_still=True)
        print("[anim] QA", tag)
    arm.animation_data.action = None
    for tr in arm.animation_data.nla_tracks:
        tr.mute = False

# --- export ----------------------------------------------------------------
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
print("[anim] esportato", OUT, os.path.getsize(OUT), "byte")
