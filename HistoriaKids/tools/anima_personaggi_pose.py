"""anima_personaggi_pose.py - animazioni per i personaggi riggati in posa
(ContadinoZappatore con zappa in mano, Tessitrice sarda al telaio).
Crea azioni e NLA tracks, esporta GLB con animazioni.

Uso:
  blender -b -P anima_personaggi_pose.py -- <rig.glb> <out.glb> <profilo> [--qa cartella]
profili: zappatore | tessitrice
Convenzioni armature space: fronte +Y, alto +Z, destra +X, sinistra -X.
Rotazione X positiva = gamba/braccio in avanti (per arti che puntano in basso).
"""
import bpy, math, sys, os
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
SRC, OUT, PROFILE = argv[0], argv[1], argv[2]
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
OSSA = [pb.name for pb in arm.pose.bones if pb.name != "neutral_bone"]
print("[anim] profilo", PROFILE, "| ossa:", len(OSSA))


def merge(*ds):
    out = {}
    for d in ds:
        out.update(d)
    return out


def smooth01(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3.0 - 2.0 * t)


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


def apply_pose(pose):
    for name in OSSA:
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


def key_pose(frame, pose):
    apply_pose(pose)
    for name in OSSA:
        pb = arm.pose.bones.get(name)
        if pb is None:
            continue
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        pb.keyframe_insert("location", frame=frame)


def make_action(name, frames):
    action = bpy.data.actions.new(name)
    arm.animation_data.action = action
    for frame, pose in frames:
        key_pose(frame, pose)
    action.use_fake_user = True
    arm.animation_data.action = None
    return action


# =================================================================== ZAPPATORE
def build_zappatore():
    actions = []

    # ---------------- idle: respiro, busto, zappa appoggiata a terra
    def idle_pose(ph):
        a = 2 * math.pi * ph
        b = math.sin(a)
        b2 = math.sin(a + 0.8)
        return {
            "Hips": {"rot": [("Z", 0.6 * b), ("Y", 0.8 * b)], "loc": (0.004 * b, 0.0, 0.004 * b)},
            "Spine": {"rot": [("X", 0.8 * b)]},
            "Chest": {"rot": [("X", 1.2 * b), ("Z", 1.2 * b2)]},
            "Neck": {"rot": [("X", -0.6 * b)]},
            "Head": {"rot": [("X", -0.8 * b2), ("Z", 2.0 * b)]},
            "ShoulderR": {"rot": [("X", 1.0 * b)]},
            "UpperArmR": {"rot": [("X", 1.5 * b), ("Z", 1.5 * b2)]},
            "LowerArmR": {"rot": [("X", 1.0 * b2)]},
            "HandR": {"rot": [("Z", 2.0 * b)]},
            "ShoulderL": {"rot": [("X", 1.5 * b)]},
            "UpperArmL": {"rot": [("X", 2.5 * b), ("Y", -1.5 * b2)]},
            "LowerArmL": {"rot": [("X", 3.0 * b2), ("Z", 2.0 * b)]},
            "HandL": {"rot": [("X", 4.0 * b2)]},
            "UpperLegL": {"rot": [("X", 0.8 * b)]},
            "UpperLegR": {"rot": [("X", -0.8 * b)]},
            "LowerLegL": {"rot": [("X", -1.5 - 0.6 * b)]},
            "LowerLegR": {"rot": [("X", -1.5 + 0.6 * b)]},
            "FootL": {"rot": [("X", 0.5 * b)]},
            "FootR": {"rot": [("X", -0.5 * b)]},
        }
    actions.append(make_action("idle", [(f, idle_pose(f / 60.0)) for f in range(0, 61, 4)]))

    # ---------------- walk: gambe in passo, braccio sinistro oscilla, zappa in mano
    def walk_pose(ph):
        a = 2 * math.pi * ph
        sw = math.sin(a)
        c2 = math.cos(2 * a)
        leg = 24.0
        knee_l = -(4.0 + 34.0 * max(0.0, math.sin(a - 1.15)))
        knee_r = -(4.0 + 34.0 * max(0.0, math.sin(a - 1.15 + math.pi)))
        bob = 0.014 * (0.5 - 0.5 * c2)
        sway = 0.012 * sw
        return {
            "Hips": {"rot": [("X", -2.0), ("Z", -4.0 * sw), ("Y", 2.2 * math.sin(a + 1.1))], "loc": (sway, 0.0, bob)},
            "Spine": {"rot": [("X", -2.0), ("Z", 2.0 * sw)]},
            "Chest": {"rot": [("X", -1.5), ("Z", 5.0 * sw), ("Y", -1.4 * math.sin(a + 1.1))]},
            "Neck": {"rot": [("X", 1.0), ("Z", -2.5 * sw)]},
            "Head": {"rot": [("X", 0.5), ("Z", -3.0 * sw), ("Y", -0.8 * math.sin(a + 1.1))]},
            "UpperLegL": {"rot": [("X", leg * sw + 1.0)]},
            "UpperLegR": {"rot": [("X", -leg * sw + 1.0)]},
            "LowerLegL": {"rot": [("X", knee_l)]},
            "LowerLegR": {"rot": [("X", knee_r)]},
            "FootL": {"rot": [("X", 9.0 * math.sin(a + 0.35))]},
            "FootR": {"rot": [("X", -9.0 * math.sin(a + 0.35))]},
            # braccio destro: tiene la zappa alzata un poco e oscilla col passo
            "ShoulderR": {"rot": [("X", 2.0 * sw)]},
            "UpperArmR": {"rot": [("X", 14.0 + 5.0 * sw), ("Y", -10.0)]},
            "LowerArmR": {"rot": [("X", 6.0 + 3.0 * sw)]},
            "HandR": {"rot": [("Z", 4.0 * sw)]},
            # braccio sinistro: oscilla in controfase (era teso in avanti/aperto)
            "ShoulderL": {"rot": [("X", -1.5 * sw)]},
            "UpperArmL": {"rot": [("X", -16.0 * sw), ("Y", 22.0), ("Z", 6.0 * sw)]},
            "LowerArmL": {"rot": [("X", 8.0 * sw), ("Z", -6.0 * sw)]},
            "HandL": {"rot": [("X", 6.0 * sw)]},
        }
    actions.append(make_action("walk", [(f, walk_pose(f / 30.0)) for f in range(0, 31, 2)]))

    # ---------------- talk: gesto con la mano sinistra (palmo aperto), testa e busto
    def talk_pose(ph):
        a = 2 * math.pi * ph
        s = math.sin(a)
        s2 = math.sin(2 * a + 0.4)
        return {
            "Hips": {"rot": [("Z", 1.0 * s)]},
            "Spine": {"rot": [("X", 0.8 * s2), ("Z", 1.5 * s)]},
            "Chest": {"rot": [("X", 1.0 * s2), ("Z", 3.5 * s)]},
            "Neck": {"rot": [("X", -1.0 - 1.2 * s2)]},
            "Head": {"rot": [("X", -1.5 - 2.0 * s2), ("Z", 5.0 * s), ("Y", 2.0 * math.cos(a))]},
            "ShoulderR": {"rot": [("X", 1.4 * s)]},
            "UpperArmR": {"rot": [("X", 2.0 * s), ("Z", 1.5 * s2)]},
            "LowerArmR": {"rot": [("X", 1.2 * s2)]},
            "HandR": {"rot": [("Z", 2.0 * s)]},
            "ShoulderL": {"rot": [("X", 2.5 * s)]},
            "UpperArmL": {"rot": [("X", 7.0 * s), ("Y", -7.0 - 4.0 * s2), ("Z", 4.0 * s)]},
            "LowerArmL": {"rot": [("X", 6.0 * s2), ("Z", 8.0 * s)]},
            "HandL": {"rot": [("X", 10.0 * s2)]},
            "UpperLegL": {"rot": [("X", 0.8)]},
            "UpperLegR": {"rot": [("X", -0.8)]},
            "LowerLegL": {"rot": [("X", -1.5)]},
            "LowerLegR": {"rot": [("X", -1.5)]},
        }
    actions.append(make_action("talk", [(f, talk_pose(f / 45.0)) for f in range(0, 46, 3)]))

    # ---------------- zappa: colpo di zappa (alzata e calata a terra)
    def zappa_pose(ph):
        a = 2 * math.pi * ph
        # 0..0.42: alza la zappa (indietro/alto); 0.42..0.72: in alto; 0.72..1: colpo a terra
        if ph < 0.42:
            up = smooth01(ph / 0.42)
        elif ph < 0.72:
            up = 1.0
        else:
            up = 1.0 - smooth01((ph - 0.72) / 0.28)
        colpo = 1.0 - up
        # ginocchia morbide nel colpo, busto in avanti
        return {
            "Hips": {"rot": [("X", -3.0 - 3.0 * colpo)], "loc": (0.0, 0.0, -0.02 * colpo)},
            "Spine": {"rot": [("X", -6.0 - 12.0 * colpo), ("Z", 5.0 * up)]},
            "Chest": {"rot": [("X", -4.0 - 8.0 * colpo), ("Z", 7.0 * up), ("Y", 2.0 * up)]},
            "Neck": {"rot": [("X", 4.0 - 3.0 * up)]},
            "Head": {"rot": [("X", 5.0 - 5.0 * up), ("Z", 4.0 * up)]},
            # braccio destro: alza la zappa sopra la spalla e la cala davanti
            "ShoulderR": {"rot": [("X", -6.0 - 8.0 * up)]},
            "UpperArmR": {"rot": [("X", 20.0 - 95.0 * up), ("Y", -22.0 - 10.0 * up), ("Z", -10.0 * up)]},
            "LowerArmR": {"rot": [("X", 8.0 + 30.0 * up), ("Z", 4.0 * up)]},
            "HandR": {"rot": [("X", -6.0 - 16.0 * up), ("Z", 4.0 * up)]},
            # braccio sinistro accompagna il movimento
            "ShoulderL": {"rot": [("X", 4.0 * colpo)]},
            "UpperArmL": {"rot": [("X", 10.0 - 26.0 * colpo), ("Y", 26.0 + 10.0 * up), ("Z", 12.0 * colpo)]},
            "LowerArmL": {"rot": [("X", 8.0 * colpo), ("Z", -10.0 * colpo)]},
            "HandL": {"rot": [("X", 8.0 * colpo)]},
            "UpperLegL": {"rot": [("X", 2.0 + 8.0 * colpo)]},
            "UpperLegR": {"rot": [("X", 2.0 + 8.0 * colpo)]},
            "LowerLegL": {"rot": [("X", -4.0 - 14.0 * colpo)]},
            "LowerLegR": {"rot": [("X", -4.0 - 14.0 * colpo)]},
            "FootL": {"rot": [("X", 2.0 + 6.0 * colpo)]},
            "FootR": {"rot": [("X", 2.0 + 6.0 * colpo)]},
        }
    # 42 frame = 1.4 s per colpo
    actions.append(make_action("zappa", [(f, zappa_pose(f / 42.0)) for f in range(0, 43, 2)]))
    return actions


# =================================================================== TESSITRICE
def build_tessitrice():
    actions = []

    def idle_pose(ph):
        a = 2 * math.pi * ph
        b = math.sin(a)
        b2 = math.sin(a + 0.7)
        return {
            "Hips": {"rot": [("Y", 1.0 * b), ("Z", 0.6 * b)], "loc": (0.008 * b, 0.0, 0.004 * math.sin(2 * a))},
            "Spine": {"rot": [("X", 0.6 * b), ("Y", -0.6 * b), ("Z", 0.8 * b)]},
            "Chest": {"rot": [("X", 1.2 * b), ("Z", 1.2 * b2)]},
            "Neck": {"rot": [("X", -0.8 * b2)]},
            "Head": {"rot": [("X", -0.8 * b2), ("Z", 1.8 * b)]},
            "ShoulderL": {"rot": [("X", 1.2 * b)]},
            "UpperArmL": {"rot": [("X", 2.0 * b2), ("Z", 1.5 * b)]},
            "LowerArmL": {"rot": [("X", 2.5 * b), ("Z", 1.5 * b2)]},
            "HandL": {"rot": [("X", 3.0 * b2)]},
            "ShoulderR": {"rot": [("X", 1.0 * b)]},
            "UpperArmR": {"rot": [("X", 1.8 * b2), ("Z", 1.2 * b)]},
            "LowerArmR": {"rot": [("X", 2.0 * b), ("Z", 1.5 * b2)]},
            "HandR": {"rot": [("X", 2.5 * b2)]},
            "UpperLegL": {"rot": [("X", 0.6 * b)]},
            "UpperLegR": {"rot": [("X", -0.6 * b)]},
            "LowerLegL": {"rot": [("X", -1.0 - 0.4 * b)]},
            "LowerLegR": {"rot": [("X", -1.0 + 0.4 * b)]},
        }
    actions.append(make_action("idle", [(f, idle_pose(f / 60.0)) for f in range(0, 61, 4)]))

    def walk_pose(ph):
        a = 2 * math.pi * ph
        sw = math.sin(a)
        bob = 0.010 * (0.5 - 0.5 * math.cos(2 * a))
        return {
            "Hips": {"rot": [("X", -1.5), ("Z", -3.0 * sw), ("Y", 2.0 * math.sin(a + 1.1))], "loc": (0.010 * sw, 0.0, bob)},
            "Spine": {"rot": [("X", -1.5), ("Z", 1.5 * sw)]},
            "Chest": {"rot": [("X", -1.0), ("Z", 3.5 * sw)]},
            "Head": {"rot": [("X", 0.5), ("Z", -2.0 * sw)]},
            "UpperLegL": {"rot": [("X", 15.0 * sw + 0.5)]},
            "UpperLegR": {"rot": [("X", -15.0 * sw + 0.5)]},
            "LowerLegL": {"rot": [("X", -(2.0 + 20.0 * max(0.0, math.sin(a - 1.15))))]},
            "LowerLegR": {"rot": [("X", -(2.0 + 20.0 * max(0.0, math.sin(a - 1.15 + math.pi))))]},
            "FootL": {"rot": [("X", 6.0 * math.sin(a + 0.35))]},
            "FootR": {"rot": [("X", -6.0 * math.sin(a + 0.35))]},
            # braccia in posizione di lavoro, oscillano appena col passo
            "ShoulderL": {"rot": [("X", -1.0 * sw)]},
            "UpperArmL": {"rot": [("X", 2.0 * sw), ("Z", -2.0 * sw)]},
            "LowerArmL": {"rot": [("X", 2.5 * sw)]},
            "HandL": {"rot": [("X", 3.0 * sw)]},
            "ShoulderR": {"rot": [("X", 1.0 * sw)]},
            "UpperArmR": {"rot": [("X", -2.0 * sw), ("Z", 2.0 * sw)]},
            "LowerArmR": {"rot": [("X", -2.0 * sw)]},
            "HandR": {"rot": [("X", -3.0 * sw)]},
        }
    actions.append(make_action("walk", [(f, walk_pose(f / 30.0)) for f in range(0, 31, 2)]))

    def talk_pose(ph):
        a = 2 * math.pi * ph
        s = math.sin(a)
        s2 = math.sin(2 * a + 0.4)
        return {
            "Hips": {"rot": [("Z", 0.8 * s)], "loc": (0.004 * s, 0.0, 0.0)},
            "Spine": {"rot": [("X", 0.8 * s2), ("Z", 1.2 * s)]},
            "Chest": {"rot": [("X", 1.0 * s2), ("Z", 2.5 * s)]},
            "Neck": {"rot": [("X", -1.0 - 1.5 * s2)]},
            "Head": {"rot": [("X", -1.0 - 2.5 * s2), ("Z", 5.0 * s), ("Y", 2.0 * math.cos(a))]},
            "ShoulderL": {"rot": [("X", 1.5 * s)]},
            "UpperArmL": {"rot": [("X", 4.0 * s), ("Z", 3.0 * s2)]},
            "LowerArmL": {"rot": [("X", 5.0 * s2), ("Z", 4.0 * s)]},
            "HandL": {"rot": [("X", 8.0 * s2)]},
            "ShoulderR": {"rot": [("X", 1.2 * s2)]},
            "UpperArmR": {"rot": [("X", 3.0 * s2), ("Z", 3.0 * s)]},
            "LowerArmR": {"rot": [("X", 4.0 * s), ("Z", 3.0 * s2)]},
            "HandR": {"rot": [("X", 6.0 * s2)]},
            "UpperLegL": {"rot": [("X", 0.6)]},
            "UpperLegR": {"rot": [("X", -0.6)]},
            "LowerLegL": {"rot": [("X", -1.0)]},
            "LowerLegR": {"rot": [("X", -1.0)]},
        }
    actions.append(make_action("talk", [(f, talk_pose(f / 45.0)) for f in range(0, 46, 3)]))

    # ---------------- tessere: lavoro al telaio (ciclo 2.4 s = 72 frame)
    # davanti al telaio: busto un po' in avanti, le braccia passano la navetta
    # e battono il filo, il peso del corpo si sposta a destra e sinistra.
    def tessere_pose(ph):
        a = 2 * math.pi * ph
        # navetta: movimento alterno delle braccia (due tempi per ciclo)
        nav = math.sin(a)
        nav2 = math.sin(a + 1.2)
        battuta = max(0.0, math.sin(2 * a + 0.6))    # battuta del pettine
        peso = math.sin(a + 0.4)
        return {
            "Hips": {"rot": [("X", -2.5), ("Y", 2.2 * peso), ("Z", 2.0 * nav)], "loc": (0.012 * peso, 0.0, -0.008 - 0.006 * battuta)},
            "Spine": {"rot": [("X", -5.0 - 2.0 * battuta), ("Z", 3.0 * nav), ("Y", -1.2 * peso)]},
            "Chest": {"rot": [("X", -4.0 - 2.0 * battuta), ("Z", 5.0 * nav), ("Y", -1.0 * peso)]},
            "Neck": {"rot": [("X", 4.0 + 1.5 * battuta), ("Z", -2.5 * nav)]},
            "Head": {"rot": [("X", 6.0 + 2.0 * battuta), ("Z", -4.0 * nav), ("Y", 1.5 * nav2)]},
            # braccio sinistro (piu' alto, tiene il filo/tela): passa avanti e indietro
            "ShoulderL": {"rot": [("X", 3.5 * nav), ("Z", -3.0 * battuta)]},
            "UpperArmL": {"rot": [("X", 6.0 + 15.0 * nav), ("Z", -9.0 * battuta), ("Y", -5.0 * nav2)]},
            "LowerArmL": {"rot": [("X", 5.0 * nav2), ("Z", 14.0 * nav - 8.0 * battuta)]},
            "HandL": {"rot": [("X", 10.0 * nav2), ("Z", 8.0 * nav)]},
            # braccio destro (piu' basso, tiene la navetta): movimenti alterni ampi
            "ShoulderR": {"rot": [("X", -3.5 * nav), ("Z", 3.0 * battuta)]},
            "UpperArmR": {"rot": [("X", 8.0 - 17.0 * nav), ("Z", 16.0 * battuta + 6.0 * nav), ("Y", 5.0 * nav2)]},
            "LowerArmR": {"rot": [("X", -5.0 * nav2), ("Z", -14.0 * nav + 12.0 * battuta)]},
            "HandR": {"rot": [("X", -10.0 * nav2), ("Z", -10.0 * nav)]},
            # gambe: leggero spostamento del peso
            "UpperLegL": {"rot": [("X", 1.0 + 2.0 * peso)]},
            "UpperLegR": {"rot": [("X", 1.0 - 2.0 * peso)]},
            "LowerLegL": {"rot": [("X", -2.0 - 3.0 * max(0.0, peso))]},
            "LowerLegR": {"rot": [("X", -2.0 - 3.0 * max(0.0, -peso))]},
            "FootL": {"rot": [("X", 0.5 * peso)]},
            "FootR": {"rot": [("X", -0.5 * peso)]},
        }
    actions.append(make_action("tessere", [(f, tessere_pose(f / 72.0)) for f in range(0, 73, 3)]))
    return actions


def build_madre():
    actions = []

    def idle_pose(ph):
        a = 2 * math.pi * ph
        b = math.sin(a)
        b2 = math.sin(a + 0.7)
        return {
            "Hips": {"rot": [("Y", 0.8 * b), ("Z", 0.5 * b)], "loc": (0.005 * b, 0.0, 0.003 * math.sin(2 * a))},
            "Spine": {"rot": [("X", 0.6 * b), ("Z", 0.6 * b2)]},
            "Chest": {"rot": [("X", 1.2 * b), ("Z", 0.8 * b2)]},
            "Neck": {"rot": [("X", -0.6 * b2)]},
            "Head": {"rot": [("X", -0.6 * b2), ("Z", 1.6 * b)]},
            "ShoulderL": {"rot": [("X", 0.8 * b)]},
            "UpperArmL": {"rot": [("X", 1.0 * b2)]},
            "LowerArmL": {"rot": [("X", 0.8 * b)]},
            "HandL": {"rot": [("X", 1.0 * b2)]},
            "ShoulderR": {"rot": [("X", 0.8 * b)]},
            "UpperArmR": {"rot": [("X", 1.0 * b2)]},
            "LowerArmR": {"rot": [("X", 0.8 * b)]},
            "HandR": {"rot": [("X", 1.0 * b2)]},
            "UpperLegL": {"rot": [("X", 0.5 * b)]},
            "UpperLegR": {"rot": [("X", -0.5 * b)]},
            "LowerLegL": {"rot": [("X", -1.0 - 0.4 * b)]},
            "LowerLegR": {"rot": [("X", -1.0 + 0.4 * b)]},
        }
    actions.append(make_action("idle", [(f, idle_pose(f / 60.0)) for f in range(0, 61, 4)]))

    def walk_pose(ph):
        a = 2 * math.pi * ph
        sw = math.sin(a)
        bob = 0.010 * (0.5 - 0.5 * math.cos(2 * a))
        return {
            "Hips": {"rot": [("X", -1.5), ("Z", -2.5 * sw), ("Y", 1.8 * math.sin(a + 1.1))], "loc": (0.008 * sw, 0.0, bob)},
            "Spine": {"rot": [("X", -1.5), ("Z", 1.5 * sw)]},
            "Chest": {"rot": [("X", -1.0), ("Z", 2.5 * sw)]},
            "Head": {"rot": [("X", 0.5), ("Z", -1.8 * sw)]},
            "UpperLegL": {"rot": [("X", 15.0 * sw + 0.5)]},
            "UpperLegR": {"rot": [("X", -15.0 * sw + 0.5)]},
            "LowerLegL": {"rot": [("X", -(2.0 + 18.0 * max(0.0, math.sin(a - 1.15))))]},
            "LowerLegR": {"rot": [("X", -(2.0 + 18.0 * max(0.0, math.sin(a - 1.15 + math.pi))))]},
            "FootL": {"rot": [("X", 6.0 * math.sin(a + 0.35))]},
            "FootR": {"rot": [("X", -6.0 * math.sin(a + 0.35))]},
            "ShoulderL": {"rot": [("X", -0.6 * sw)]},
            "UpperArmL": {"rot": [("X", 1.0 * sw)]},
            "LowerArmL": {"rot": [("X", 0.8 * sw)]},
            "HandL": {"rot": [("X", 0.8 * sw)]},
            "ShoulderR": {"rot": [("X", 0.6 * sw)]},
            "UpperArmR": {"rot": [("X", -1.0 * sw)]},
            "LowerArmR": {"rot": [("X", -0.8 * sw)]},
            "HandR": {"rot": [("X", -0.8 * sw)]},
        }
    actions.append(make_action("walk", [(f, walk_pose(f / 30.0)) for f in range(0, 31, 2)]))

    def talk_pose(ph):
        a = 2 * math.pi * ph
        s = math.sin(a)
        s2 = math.sin(2 * a + 0.4)
        return {
            "Hips": {"rot": [("Z", 0.6 * s)]},
            "Spine": {"rot": [("X", 0.6 * s2), ("Z", 1.0 * s)]},
            "Chest": {"rot": [("X", 0.8 * s2), ("Z", 2.0 * s)]},
            "Neck": {"rot": [("X", -0.8 - 1.2 * s2)]},
            "Head": {"rot": [("X", -0.8 - 2.0 * s2), ("Z", 4.0 * s), ("Y", 1.6 * math.cos(a))]},
            "ShoulderL": {"rot": [("X", 0.8 * s)]},
            "UpperArmL": {"rot": [("X", 1.4 * s), ("Z", 1.0 * s2)]},
            "LowerArmL": {"rot": [("X", 1.2 * s2)]},
            "HandL": {"rot": [("X", 1.6 * s2)]},
            "ShoulderR": {"rot": [("X", 0.8 * s2)]},
            "UpperArmR": {"rot": [("X", 1.2 * s2), ("Z", 1.0 * s)]},
            "LowerArmR": {"rot": [("X", 1.0 * s)]},
            "HandR": {"rot": [("X", 1.4 * s2)]},
            "UpperLegL": {"rot": [("X", 0.5)]},
            "UpperLegR": {"rot": [("X", -0.5)]},
            "LowerLegL": {"rot": [("X", -1.0)]},
            "LowerLegR": {"rot": [("X", -1.0)]},
        }
    actions.append(make_action("talk", [(f, talk_pose(f / 45.0)) for f in range(0, 46, 3)]))
    return actions


actions = build_zappatore() if PROFILE == "zappatore" else (build_tessitrice() if PROFILE == "tessitrice" else build_madre())
print("[anim] azioni create:", [(a.name, tuple(round(v, 1) for v in a.frame_range)) for a in actions])

# NLA tracks
arm.animation_data.action = None
for tr in list(arm.animation_data.nla_tracks):
    arm.animation_data.nla_tracks.remove(tr)
for a in actions:
    tr = arm.animation_data.nla_tracks.new()
    tr.name = a.name
    st = tr.strips.new(a.name, int(a.frame_range[0]), a)
    st.name = a.name

# QA renders
if QA:
    os.makedirs(QA, exist_ok=True)
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 12
    scene.cycles.use_denoising = False
    scene.render.resolution_x = 420
    scene.render.resolution_y = 420
    scene.render.image_settings.file_format = "PNG"
    world = bpy.data.worlds.new("W")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.62, 0.64, 1)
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
    # fronte +Y: camera davanti (a +Y) e un po' a lato
    qa_views = {
        "fronte": (Vector((0.7, 2.9, 1.0)), Vector((0, 0, 0.78))),
        "lato": (Vector((2.6, 1.3, 1.0)), Vector((0, 0, 0.78))),
    }
    for tr in arm.animation_data.nla_tracks:
        tr.mute = True
    shots = []
    if PROFILE == "zappatore":
        shots = [("idle", 15, "idle"), ("walk", 6, "walk_a"), ("walk", 14, "walk_b"),
                 ("walk", 22, "walk_c"), ("zappa", 14, "zappa_up"), ("zappa", 20, "zappa_top"),
                 ("zappa", 36, "zappa_hit"), ("talk", 10, "talk")]
    elif PROFILE == "madre":
        shots = [("idle", 15, "idle"), ("walk", 8, "walk_a"), ("walk", 16, "walk_b"), ("talk", 10, "talk")]
    else:
        shots = [("idle", 15, "idle"), ("walk", 8, "walk_a"), ("tessere", 8, "tess_a"),
                 ("tessere", 20, "tess_b"), ("tessere", 34, "tess_c"), ("tessere", 50, "tess_d"),
                 ("talk", 10, "talk")]
    for act, frame, tag in shots:
        a = bpy.data.actions[act]
        arm.animation_data.action = a
        scene.frame_set(frame)
        for vname, (cl, tg) in qa_views.items():
            if vname == "lato" and tag not in ("walk_b", "zappa_top", "tess_b", "tess_c"):
                continue
            cam.location = cl
            cam.rotation_euler = (tg - cl).to_track_quat("-Z", "Y").to_euler()
            scene.render.filepath = os.path.join(QA, tag + "_" + vname + ".png")
            bpy.ops.render.render(write_still=True)
            print("[anim] QA", tag, vname)
    arm.animation_data.action = None
    for tr in arm.animation_data.nla_tracks:
        tr.mute = False

# export
for o in scene.objects:
    o.select_set(True)
bpy.ops.export_scene.gltf(
    filepath=OUT, export_format="GLB", export_yup=True, export_apply=False,
    export_animations=True, export_animation_mode="NLA_TRACKS",
    export_skins=True, export_frame_range=False, export_optimize_animation_size=False,
)
print("[anim] esportato", OUT, os.path.getsize(OUT), "byte")
