"""anima_umanoide.py - crea le animazioni per lo scheletro umanoide di HistoriaKids
e le esporta in un GLB con NLA tracks (una animazione per traccia).

Uso:
  blender -b -P anima_umanoide.py -- <rig.glb> <out.glb> [--qa <cartella>]

Animazioni (30 fps): idle, walk, run, jump, talk, pickup (v2: cicli campionati
fittamente con funzioni continue + oscillazioni secondarie, pieghe dei gomiti,
fasi di appoggio/volo, presa oggetto con braccio destro e busto).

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
print("[anim] armature:", arm.name, "| ossa:", len(arm.pose.bones))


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


def apply_pose(pose, ossa_tutte):
    """pose: {bone: {'rot': [('X', deg), ...], 'loc': (x,y,z)}}.
    Le ossa non citate tornano a riposo (evita residui tra azioni)."""
    for name in ossa_tutte:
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


def key_pose(frame, pose, ossa_tutte):
    apply_pose(pose, ossa_tutte)
    for name in ossa_tutte:
        pb = arm.pose.bones.get(name)
        if pb is None:
            continue
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        pb.keyframe_insert("location", frame=frame)


# ossa animate (tutte tranne neutral_bone)
OSSA = [pb.name for pb in arm.pose.bones if pb.name != "neutral_bone"]


def merge(*dicts):
    out = {}
    for d in dicts:
        for k, v in d.items():
            out[k] = v
    return out


def arms_down(spread=72.0, bend=15.0):
    """braccia lungo i fianchi: sinistra (-X) scende con Y negativo."""
    return {
        "UpperArmL": {"rot": [("Y", -spread)]},
        "UpperArmR": {"rot": [("Y", spread)]},
        "LowerArmL": {"rot": [("Z", -bend)]},
        "LowerArmR": {"rot": [("Z", bend)]},
    }


def make_action(name, frames):
    """frames: lista di (frame, pose_dict)."""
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
    b = math.sin(a)                 # respiro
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
    # campionato ogni 4 frame (16 chiavi): movimento continuo e morbido
    frames = [(f, idle_pose(f / 60.0)) for f in range(0, 61, 4)]
    return make_action("idle", frames)


# ---------------------------------------------------------------- ANDATURE
def gait_pose(ph, p):
    """p: dict parametri. Ciclo completo in 0..1 (gamba sinistra avanti a ph=0.25)."""
    a = 2 * math.pi * ph
    sw = math.sin(a)                 # +1: gamba sinistra avanti
    # gambe
    leg_l = p["leg"] * sw + p["hip_bias"]
    leg_r = -p["leg"] * sw + p["hip_bias"]
    # ginocchia: piega nella fase di richiamo (gamba che torna avanti)
    knee_l = -(p["knee_base"] + p["knee_amp"] * max(0.0, math.sin(a - 1.15)))
    knee_r = -(p["knee_base"] + p["knee_amp"] * max(0.0, math.sin(a - 1.15 + math.pi)))
    # caviglie: punta in su al contatto, giu' a fine spinta
    foot_l = p["foot"] * math.sin(a + 0.35)
    foot_r = -p["foot"] * math.sin(a + 0.35)
    # braccia in controfase, gomito piu' piegato quando il braccio va avanti
    arm_l = -p["arm"] * sw
    arm_r = p["arm"] * sw
    elbow_l = p["elbow"] + p["elbow_amp"] * max(0.0, -sw)
    elbow_r = p["elbow"] + p["elbow_amp"] * max(0.0, sw)
    # bacino: due rimbalzi per ciclo, oscillazione laterale sul piede d'appoggio
    bob = p["bob"] * (0.5 - 0.5 * math.cos(2 * a))
    sway = p["sway"] * math.sin(a)
    return merge({
        "Hips": {"rot": [("X", p["lean_hips"]), ("Z", -p["yaw_hips"] * sw), ("Y", p["roll_hips"] * math.sin(a + 1.2))],
                 "loc": (sway, 0.0, bob)},
        "Spine": {"rot": [("X", p["lean_spine"]), ("Z", p["yaw_chest"] * 0.45 * sw)]},
        "Chest": {"rot": [("X", p["lean_chest"]), ("Z", p["yaw_chest"] * sw), ("Y", -p["roll_chest"] * math.sin(a + 1.2))]},
        "Neck": {"rot": [("X", p["head"] * 0.4), ("Z", -p["yaw_chest"] * 0.6 * sw)]},
        "Head": {"rot": [("X", p["head"]), ("Z", -p["yaw_chest"] * 0.55 * sw),
                         ("Y", -p["roll_chest"] * 0.5 * math.sin(a + 1.2))]},
        "ShoulderL": {"rot": [("Y", -p["shoulder"] * sw)]},
        "ShoulderR": {"rot": [("Y", -p["shoulder"] * sw)]},
        "UpperLegL": {"rot": [("X", leg_l)]},
        "UpperLegR": {"rot": [("X", leg_r)]},
        "LowerLegL": {"rot": [("X", knee_l)]},
        "LowerLegR": {"rot": [("X", knee_r)]},
        "FootL": {"rot": [("X", foot_l)]},
        "FootR": {"rot": [("X", foot_r)]},
        "UpperArmL": {"rot": [("Y", -p["spread"]), ("X", arm_l)]},
        "UpperArmR": {"rot": [("Y", p["spread"]), ("X", arm_r)]},
        "LowerArmL": {"rot": [("Z", -elbow_l)]},
        "LowerArmR": {"rot": [("Z", elbow_r)]},
        "HandL": {"rot": [("Z", -6.0 * sw)]},
        "HandR": {"rot": [("Z", -6.0 * sw)]},
    })


WALK = dict(leg=27.0, hip_bias=1.0, knee_base=6.0, knee_amp=46.0, foot=10.0,
            arm=23.0, elbow=16.0, elbow_amp=14.0, bob=0.016, sway=0.012,
            spread=73.0, lean_hips=-1.0, lean_spine=-1.5, lean_chest=-1.0,
            yaw_hips=4.5, yaw_chest=6.5, roll_hips=2.0, roll_chest=1.2,
            shoulder=1.2, head=2.0)

# corsa: busto inclinato, gomiti a 85 gradi, ginocchia alte, volo tra i passi
RUN = dict(leg=40.0, hip_bias=7.0, knee_base=18.0, knee_amp=76.0, foot=16.0,
           arm=42.0, elbow=82.0, elbow_amp=14.0, bob=0.030, sway=0.010,
           spread=64.0, lean_hips=-6.0, lean_spine=-7.0, lean_chest=-6.0,
           yaw_hips=7.0, yaw_chest=10.0, roll_hips=2.5, roll_chest=1.8,
           shoulder=2.2, head=7.0)


def build_walk():
    # 30 frame, una chiave ogni 2 frame -> 16 chiavi per ciclo
    frames = [(f, gait_pose(f / 30.0, WALK)) for f in range(0, 31, 2)]
    return make_action("walk", frames)


def build_run():
    # 18 frame, una chiave ogni frame -> 19 chiavi per ciclo
    frames = [(f, gait_pose(f / 18.0, RUN)) for f in range(0, 19, 1)]
    return make_action("run", frames)


# ---------------------------------------------------------------- SALTO
def build_jump():
    def gambe(ul, ll, ft):
        return {
            "UpperLegL": {"rot": [("X", ul)]}, "UpperLegR": {"rot": [("X", ul)]},
            "LowerLegL": {"rot": [("X", ll)]}, "LowerLegR": {"rot": [("X", ll)]},
            "FootL": {"rot": [("X", ft)]}, "FootR": {"rot": [("X", ft)]},
        }

    def braccia(spread, x, bend):
        return {
            "UpperArmL": {"rot": [("Y", -spread), ("X", x)]},
            "UpperArmR": {"rot": [("Y", spread), ("X", x)]},
            "LowerArmL": {"rot": [("Z", -bend)]},
            "LowerArmR": {"rot": [("Z", bend)]},
        }

    def busto(x, z=0.0):
        return {"Hips": {"rot": [("X", x)], "loc": (0.0, 0.0, z)},
                "Spine": {"rot": [("X", x * 1.1)]}, "Chest": {"rot": [("X", x * 0.7)]}}

    stand = merge(gambe(1.0, -2.0, 0.5), braccia(72, 0, 15), busto(0, 0),
                  {"Head": {"rot": [("X", 1)]}})
    # 1. anticipo: piccolo accenno verso l'alto prima di caricare
    antic = merge(gambe(6.0, -10.0, 2.0), braccia(70, 10, 18), busto(2, 0.015),
                  {"Head": {"rot": [("X", -2)]}})
    # 2. caricamento (squat): ginocchia piegate, busto in avanti, braccia indietro
    crouch = merge(gambe(40.0, -76.0, 26.0), braccia(68, -42, 22), busto(-13, -0.105),
                   {"Head": {"rot": [("X", 8)]}})
    # 3. stacco: gambe distese, punte in giu', braccia in alto
    launch = merge(gambe(-6.0, -3.0, -24.0), braccia(68, 0, 22), busto(4, 0.075),
                   {"Head": {"rot": [("X", -4)]}})
    # braccia in alto allo stacco: ruotate sopra la testa
    launch["UpperArmL"] = {"rot": [("Y", 68), ("X", 22)]}
    launch["UpperArmR"] = {"rot": [("Y", -68), ("X", 22)]}
    launch["LowerArmL"] = {"rot": [("Z", -28)]}
    launch["LowerArmR"] = {"rot": [("Z", 28)]}
    # 4. apice: gambe raccolte asimmetriche, braccia aperte in equilibrio
    apex = merge(gambe(0, 0, 0), busto(-3, 0.045),
                 {"Head": {"rot": [("X", 2)]}})
    apex.update({
        "UpperLegL": {"rot": [("X", 26)]}, "UpperLegR": {"rot": [("X", 10)]},
        "LowerLegL": {"rot": [("X", -56)]}, "LowerLegR": {"rot": [("X", -32)]},
        "FootL": {"rot": [("X", -10)]}, "FootR": {"rot": [("X", -8)]},
        "UpperArmL": {"rot": [("Y", 30), ("X", 22)]},
        "UpperArmR": {"rot": [("Y", -30), ("X", 22)]},
        "LowerArmL": {"rot": [("Z", -34)]}, "LowerArmR": {"rot": [("Z", 34)]},
    })
    # 5. discesa: gambe distese verso il basso, braccia avanti per l'equilibrio
    discend = merge(gambe(10.0, -16.0, 8.0), braccia(70, 28, 20), busto(-3, 0.02),
                    {"Head": {"rot": [("X", 3)]}})
    # 6. atterraggio: ginocchia morbide, busto in avanti, braccia avanti in basso
    land = merge(gambe(36.0, -68.0, 22.0), braccia(69, -16, 22), busto(-11, -0.085),
                 {"Head": {"rot": [("X", 7)]}})
    # 7. assestamento e ritorno
    settle = merge(gambe(12.0, -22.0, 6.0), braccia(71, -4, 16), busto(-3, -0.02),
                   {"Head": {"rot": [("X", 2)]}})
    return make_action("jump", [
        (0, stand), (3, antic), (6, crouch), (9, launch), (13, apex),
        (17, discend), (20, land), (23, settle), (26, stand),
    ])


# ---------------------------------------------------------------- SALUTO/DISCORSO
def talk_pose(ph):
    a = 2 * math.pi * ph
    s = math.sin(a)
    s2 = math.sin(2 * a + 0.5)
    # braccio destro gesticola, sinistro accompagna piu' piccolo
    return merge(arms_down(72.0, 15.0), {
        "Hips": {"rot": [("Z", 1.2 * s)], "loc": (0.006 * s, 0.0, 0.003 * s2)},
        "Spine": {"rot": [("X", -0.5 + 0.8 * s2), ("Z", 1.5 * s)]},
        "Chest": {"rot": [("X", -0.5 + 1.2 * s2), ("Z", 3.0 * s)]},
        "Neck": {"rot": [("X", 1.0 + 1.5 * s2)]},
        "Head": {"rot": [("X", 3.0 + 2.8 * s2), ("Z", 5.0 * s), ("Y", 2.0 * math.cos(a))]},
        "ShoulderR": {"rot": [("Y", 2.5 * s)]},
        "ShoulderL": {"rot": [("Y", 1.0 * s)]},
        "UpperLegL": {"rot": [("X", 1.5)]},
        "UpperLegR": {"rot": [("X", -1.5)]},
        "LowerLegL": {"rot": [("X", -2.5)]},
        "LowerLegR": {"rot": [("X", -2.0)]},
        "UpperArmR": {"rot": [("Y", 60.0 - 5.0 * s), ("X", 26.0 + 11.0 * s)]},
        "LowerArmR": {"rot": [("Z", 58.0 + 30.0 * max(0.0, s) + 8.0 * s2)]},
        "HandR": {"rot": [("Z", 12.0 * s2)]},
        "UpperArmL": {"rot": [("Y", -71.0), ("X", 6.0 + 4.0 * s)]},
        "LowerArmL": {"rot": [("Z", -(20.0 + 8.0 * max(0.0, -s)))]},
    })


def build_talk():
    frames = [(f, talk_pose(f / 45.0)) for f in range(0, 46, 3)]
    return make_action("talk", frames)


# ---------------------------------------------------------------- PRESA OGGETTO
def build_pickup():
    """Allunga il braccio destro in basso/avanti, si china e afferra. 22 frame (0,73 s)."""
    def corpo(spine, chest, hips_x, hips_z, head):
        return {
            "Hips": {"rot": [("X", hips_x)], "loc": (0.0, 0.0, hips_z)},
            "Spine": {"rot": [("X", spine)]},
            "Chest": {"rot": [("X", chest)]},
            "Neck": {"rot": [("X", head * 0.4)]},
            "Head": {"rot": [("X", head)]},
        }

    def gambe(ul, ll, ft):
        return {
            "UpperLegL": {"rot": [("X", ul)]}, "UpperLegR": {"rot": [("X", ul)]},
            "LowerLegL": {"rot": [("X", ll)]}, "LowerLegR": {"rot": [("X", ll)]},
            "FootL": {"rot": [("X", ft)]}, "FootR": {"rot": [("X", ft)]},
        }

    idle_b = merge(arms_down(72, 15), corpo(0, 0, 0, 0, 1), gambe(1.0, -2.0, 0.5))
    # 1. anticipo: si raddrizza e porta il braccio destro avanti
    pre = merge(corpo(2.5, 1.5, 2.0, 0.008, -2.0), gambe(0.0, -2.0, 0.0),
                {"UpperArmL": {"rot": [("Y", -72), ("X", -4)]}, "LowerArmL": {"rot": [("Z", -15)]},
                 "UpperArmR": {"rot": [("Y", 66), ("X", 34)]}, "LowerArmR": {"rot": [("Z", 22)]},
                 "HandR": {"rot": [("Z", 0)]}})
    # 2. si china in avanti e allunga il braccio destro verso l'oggetto
    reach = merge(corpo(-26.0, -14.0, -16.0, -0.045, 14.0), gambe(26.0, -48.0, 16.0),
                  {"UpperArmL": {"rot": [("Y", -66), ("X", -26)]}, "LowerArmL": {"rot": [("Z", -20)]},
                   "UpperArmR": {"rot": [("Y", 58), ("X", 62)]}, "LowerArmR": {"rot": [("Z", 18)]},
                   "HandR": {"rot": [("Z", -16)]}})
    # 3. presa: piccola chiusura della mano, stesso assetto
    grab = merge(corpo(-29.0, -15.0, -18.0, -0.055, 16.0), gambe(29.0, -52.0, 17.0),
                 {"UpperArmL": {"rot": [("Y", -66), ("X", -28)]}, "LowerArmL": {"rot": [("Z", -20)]},
                  "UpperArmR": {"rot": [("Y", 58), ("X", 66)]}, "LowerArmR": {"rot": [("Z", 22)]},
                  "HandR": {"rot": [("Z", 18)]}})
    # 4. risale tenendo l'oggetto
    rise = merge(corpo(-10.0, -5.0, -6.0, -0.015, 6.0), gambe(10.0, -18.0, 5.0),
                 {"UpperArmL": {"rot": [("Y", -70), ("X", -10)]}, "LowerArmL": {"rot": [("Z", -16)]},
                  "UpperArmR": {"rot": [("Y", 62), ("X", 50)]}, "LowerArmR": {"rot": [("Z", 62)]},
                  "HandR": {"rot": [("Z", 22)]}})
    # 5. mostra l'oggetto davanti a se'
    show = merge(corpo(-1.5, 0.0, 0.0, 0.0, 6.0), gambe(1.0, -2.0, 0.5),
                 {"UpperArmL": {"rot": [("Y", -71), ("X", 0)]}, "LowerArmL": {"rot": [("Z", -15)]},
                  "UpperArmR": {"rot": [("Y", 62), ("X", 40)]}, "LowerArmR": {"rot": [("Z", 78)]},
                  "HandR": {"rot": [("Z", 24)]}})
    fine = idle_b
    return make_action("pickup", [
        (0, idle_b), (3, pre), (8, reach), (11, grab), (15, rise), (18, show), (22, fine),
    ])


actions = [build_idle(), build_walk(), build_run(), build_jump(), build_talk(), build_pickup()]
print("[anim] azioni create:", [(a.name, tuple(round(v, 1) for v in a.frame_range)) for a in actions])

# --- NLA tracks (una per animazione) ---------------------------------------
arm.animation_data.action = None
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
                            ("jump", 6, "jump_crouch"), ("jump", 9, "jump_launch"),
                            ("jump", 13, "jump_apex"), ("jump", 20, "jump_land"),
                            ("talk", 12, "talk"), ("pickup", 8, "pickup_reach"),
                            ("pickup", 11, "pickup_grab"), ("pickup", 18, "pickup_show"),
                            ("idle", 30, "idle")]:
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
