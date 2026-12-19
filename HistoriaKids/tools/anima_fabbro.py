"""anima_fabbro.py - animazioni per il fabbro della capanna visitabile.
Azioni (30 fps): idle (fermo in piedi), work (martella il bronzo davanti al fuoco).
Uso: blender -b -P anima_fabbro.py -- <rig.glb> <out.glb> [--qa cartella]
"""
import bpy, math, sys, os
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P anima_fabbro.py -- rig.glb out.glb [--qa cartella]")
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


def make_action(name, frames):
    action = bpy.data.actions.new(name)
    arm.animation_data_create()
    arm.animation_data.action = action
    for frame, pose in frames:
        key_pose(frame, pose, OSSA)
    action.use_fake_user = True
    arm.animation_data.action = None
    return action


# ---------------------------------------------------------------- IDLE (2 s)
def idle_pose(ph):
    a = 2 * math.pi * ph
    b = math.sin(a)
    b2 = math.sin(a + 0.9)
    return merge(arms_down(71.0 - 1.3 * b, 15.0 + 2.0 * b), {
        "Hips": {"rot": [("Z", 0.5 * b)], "loc": (0.0, 0.0, 0.005 * b)},
        "Spine": {"rot": [("X", -1.0 + 1.4 * b)]},
        "Chest": {"rot": [("X", -0.8 + 1.9 * b)]},
        "Neck": {"rot": [("X", -0.4 * b)]},
        "Head": {"rot": [("X", 1.0 - 1.5 * b), ("Z", 1.6 * b2)]},
        "ShoulderL": {"rot": [("Y", -1.4 * b)]},
        "ShoulderR": {"rot": [("Y", 1.4 * b)]},
        "UpperLegL": {"rot": [("X", 2.0)]},
        "UpperLegR": {"rot": [("X", -1.5)]},
        "LowerLegL": {"rot": [("X", -3.0 - 0.8 * b)]},
        "LowerLegR": {"rot": [("X", -1.5 - 0.8 * b)]},
        "FootL": {"rot": [("X", 1.0 + 0.5 * b)]},
        "FootR": {"rot": [("X", -0.5 + 0.5 * b)]},
    })


def build_idle():
    frames = [(f, idle_pose(f / 60.0)) for f in range(0, 61, 4)]
    return make_action("idle", frames)


# ---------------------------------------------------------------- WORK (1,5 s)
def work_pose(ph):
    """Martella il bronzo: braccio destro su/giu', sinistro tiene le pinze,
    busto leggermente piegato verso il fuoco."""
    a = 2 * math.pi * ph
    s = 0.5 - 0.5 * math.cos(a)          # 0 = martello alzato, 1 = colpo in basso
    s2 = math.sin(a)
    return merge({
        "Hips": {"rot": [("X", -4.0), ("Z", 1.2 * s2)], "loc": (0.004 * s2, 0.0, -0.008 * s)},
        "Spine": {"rot": [("X", -6.0 - 4.0 * s), ("Z", -1.5 * s2)]},
        "Chest": {"rot": [("X", -4.0 - 2.5 * s), ("Z", -1.0 * s2)]},
        "Neck": {"rot": [("X", 2.0)]},
        "Head": {"rot": [("X", 6.0 + 4.0 * s), ("Z", 1.5 * s2)]},
        "ShoulderR": {"rot": [("Y", 3.0 + 4.0 * s)]},
        "ShoulderL": {"rot": [("Y", -2.0)]},
        "UpperArmR": {"rot": [("Y", 42.0 + 16.0 * s), ("X", 26.0 + 45.0 * s)]},
        "LowerArmR": {"rot": [("Z", 108.0 - 82.0 * s)]},
        "HandR": {"rot": [("Z", -18.0 + 32.0 * s)]},
        "UpperArmL": {"rot": [("Y", -56.0), ("X", 30.0 + 4.0 * math.sin(a + 0.7))]},
        "LowerArmL": {"rot": [("Z", -(68.0 + 8.0 * math.sin(a + 0.7)))]},
        "HandL": {"rot": [("Z", -8.0)]},
        "UpperLegL": {"rot": [("X", 4.0)]},
        "UpperLegR": {"rot": [("X", -3.0)]},
        "LowerLegL": {"rot": [("X", -5.0 - 1.5 * s)]},
        "LowerLegR": {"rot": [("X", -4.0 - 1.5 * s)]},
        "FootL": {"rot": [("X", 1.0)]},
        "FootR": {"rot": [("X", -1.0)]},
    })


def build_work():
    frames = [(f, work_pose(f / 45.0)) for f in range(0, 46, 3)]
    return make_action("work", frames)


actions = [build_idle(), build_work()]
print("[anim] azioni create:", [(a.name, tuple(round(v, 1) for v in a.frame_range)) for a in actions])

arm.animation_data.action = None
for tr in list(arm.animation_data.nla_tracks):
    arm.animation_data.nla_tracks.remove(tr)
for a in actions:
    tr = arm.animation_data.nla_tracks.new()
    tr.name = a.name
    st = tr.strips.new(a.name, int(a.frame_range[0]), a)
    st.name = a.name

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
    for act, frame, tag in [("work", 0, "work_up"), ("work", 22, "work_down"), ("idle", 20, "idle")]:
        arm.animation_data.action = bpy.data.actions[act]
        scene.frame_set(frame)
        scene.render.filepath = os.path.join(QA, tag + ".png")
        bpy.ops.render.render(write_still=True)
        print("[anim] QA", tag)
    arm.animation_data.action = None
    for tr in arm.animation_data.nla_tracks:
        tr.mute = False

for o in scene.objects:
    o.select_set(True)
bpy.ops.export_scene.gltf(
    filepath=OUT, export_format="GLB", export_yup=True, export_apply=False,
    export_animations=True, export_animation_mode="NLA_TRACKS", export_skins=True,
    export_frame_range=False, export_optimize_animation_size=False,
)
print("[anim] esportato", OUT, os.path.getsize(OUT), "byte")
