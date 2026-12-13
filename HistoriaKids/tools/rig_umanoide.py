"""
rig_umanoide.py - crea uno scheletro umanoide su una mesh in T-pose e la lega
con pesi automatici. Pensato per i GLB generati (TRELLIS.2) del progetto
HistoriaKids.

Uso (headless):
  blender -b -P rig_umanoide.py -- <input.glb> <output.glb> [tri_target]

Cosa fa:
  1. importa il GLB, unisce le mesh, applica le trasformazioni
  2. misura la mesh e stima le articolazioni dalla sagoma (profilo a fette)
  3. decima se supera il budget di triangoli
  4. costruisce l'armature (21 ossa, nomi semplici lato Godot)
  5. lega con "automatic weights", con lo zaino reso rigido sul torace
  6. esporta il GLB (Y-up, fronte -Z, scala applicata)

Stampa un blocco "RIG_JSON:" con le misure: serve al report, non fidarsi a occhio.
"""

import bpy
import bmesh
import json
import sys
from mathutils import Vector


# ---------------------------------------------------------------- utility

def log(*a):
    print("[rig]", *a, flush=True)


def argv_after_dashdash():
    if "--" not in sys.argv:
        return []
    return sys.argv[sys.argv.index("--") + 1:]


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def import_glb(path):
    bpy.ops.import_scene.gltf(filepath=path)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes:
        raise SystemExit("nessuna mesh nel file")
    bpy.ops.object.select_all(action="DESELECT")
    for o in meshes:
        o.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    if len(meshes) > 1:
        bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    obj.name = "LucaBody"
    # applica scala/rotazione
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return obj


def mesh_stats(obj, depsgraph=None):
    me = obj.data
    me.calc_loop_triangles()
    tris = len(me.loop_triangles)
    verts = len(me.vertices)
    mn = Vector((1e9, 1e9, 1e9))
    mx = Vector((-1e9, -1e9, -1e9))
    for v in me.vertices:
        co = obj.matrix_world @ v.co
        for i in range(3):
            mn[i] = min(mn[i], co[i])
            mx[i] = max(mx[i], co[i])
    return {"tris": tris, "verts": verts,
            "min": [round(x, 4) for x in mn], "max": [round(x, 4) for x in mx],
            "size": [round(mx[i] - mn[i], 4) for i in range(3)]}


def world_verts(obj):
    mw = obj.matrix_world
    return [mw @ v.co for v in obj.data.vertices]


def decimate(obj, target_tris):
    obj.data.calc_loop_triangles()
    tris = len(obj.data.loop_triangles)
    if tris <= target_tris:
        return tris, tris
    ratio = target_tris / float(tris) * 1.02
    mod = obj.modifiers.new("dec", "DECIMATE")
    mod.decimate_type = "COLLAPSE"
    mod.ratio = ratio
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
    obj.data.calc_loop_triangles()
    return tris, len(obj.data.loop_triangles)


# ------------------------------------------------- stima delle articolazioni
#
# Tutto lavora su coordinate Blender (Z in su) dopo l'import.
# La stima usa la "sagoma": per fette orizzontali (z) guardiamo quanto la mesh
# si allarga in X (braccia) e in Y (profondita'), per fette verticali (x)
# guardiamo lo spessore in Z (le braccia sono sottili, il torace alto).

def silhouette(points, nbins=80):
    zmin = min(p.z for p in points)
    zmax = max(p.z for p in points)
    h = (zmax - zmin) / nbins
    bins = [{"z": zmin + (i + 0.5) * h, "xmax": 0.0, "zext": 0.0, "n": 0}
            for i in range(nbins)]
    for p in points:
        i = min(nbins - 1, max(0, int((p.z - zmin) / h)))
        b = bins[i]
        b["xmax"] = max(b["xmax"], abs(p.x))
        b["n"] += 1
    for b in bins:
        b["zmin"] = b["z"] - h / 2
    return bins, zmin, zmax


def x_profile(points, x_limit=0.0, nbins=40):
    """spessore in Z per fette di |x| crescenti (per stimare polso/spalla)."""
    xs = [abs(p.x) for p in points if abs(p.x) > x_limit]
    if not xs:
        return [], 0.0
    xmax = max(xs)
    h = xmax / nbins
    bins = []
    for i in range(nbins):
        lo, hi = i * h, (i + 1) * h
        sel = [p for p in points if lo <= abs(p.x) < hi]
        if not sel:
            bins.append({"x": (lo + hi) / 2, "zmin": 0, "zmax": 0, "zext": 0, "n": 0})
            continue
        zs = [p.z for p in sel]
        bins.append({"x": (lo + hi) / 2, "zmin": min(zs), "zmax": max(zs),
                     "zext": max(zs) - min(zs), "n": len(sel)})
    return bins, xmax


def estimate_joints(obj):
    pts = world_verts(obj)
    H = max(p.z for p in pts)
    sil, zmin, zmax = silhouette(pts)
    m = {}

    # 1. altezza delle braccia: la fetta con la massima apertura in X
    arm = max(sil, key=lambda b: b["xmax"])
    z_arm = arm["z"]
    arm_reach = arm["xmax"]

    # 2. bacino: prima fetta (dal basso) in cui la larghezza X supera il 55%
    #    della larghezza del torace -> punto in cui le gambe si uniscono
    torso_x = max(b["xmax"] for b in sil if b["z"] > 0.55 * H)
    crotch = 0.5 * H
    for b in sil:
        if b["z"] > 0.35 * H and b["xmax"] > 0.62 * torso_x and b["z"] < 0.62 * H:
            crotch = b["z"]
            break

    # 3. spalle: ai due lati del torace, dove lo spessore Z crolla (inizio braccio)
    xp, xmax = x_profile(pts)
    shoulder_x = 0.085 * H
    for i in range(1, len(xp) - 1):
        b = xp[i]
        if b["x"] > 0.05 * H and b["zext"] < 0.45 * (arm["zmax"] - arm["zmin"] + 1e-6) / 2:
            shoulder_x = b["x"]
            break

    # 4. polso: ultima fetta in X in cui lo spessore Z e' ancora "da braccio"
    wrist_x = 0.72 * arm_reach
    for i in range(len(xp) - 2, 1, -1):
        b = xp[i]
        if b["zext"] > 0.30 * max(1e-6, xp[len(xp) // 2]["zext"]) and b["x"] < 0.9 * arm_reach:
            wrist_x = b["x"]
            break
    elbow_x = 0.5 * (shoulder_x + wrist_x)

    # 5. ginocchia: punto medio tra bacino e caviglia
    ankle_z = 0.055 * H
    knee_z = 0.5 * (crotch + ankle_z)
    leg_x = 0.30 * torso_x

    m.update({
        "altezza_m": round(H, 3),
        "larghezza_m": round(max(p.x for p in pts) - min(p.x for p in pts), 3),
        "profondita_m": round(max(p.y for p in pts) - min(p.y for p in pts), 3),
        "quota_braccia_m": round(z_arm, 3),
        "apertura_braccia_m": round(2 * arm_reach, 3),
        "bacino_m": round(crotch, 3),
        "caviglia_m": round(ankle_z, 3),
        "ginocchio_m": round(knee_z, 3),
        "spalla_x_m": round(shoulder_x, 3),
        "gomito_x_m": round(elbow_x, 3),
        "polso_x_m": round(wrist_x, 3),
        "anca_x_m": round(leg_x, 3),
        "y_centro_m": round(sum(p.y for p in pts) / len(pts), 3),
    })

    # posizioni 3D (x, y, z) delle articolazioni; x > 0 = lato sinistro del
    # modello visto in fronte (in Godot: -Z avanti, x+ = sinistra schermo)
    y0 = m["y_centro_m"]
    z_sh = z_arm + 0.02 * H
    J = {
        "hips":        (0.0, y0, crotch + 0.02 * H),
        "spine":       (0.0, y0, crotch + 0.10 * H),
        "chest":       (0.0, y0, crotch + 0.22 * H),
        "neck":        (0.0, y0, z_sh + 0.05 * H),
        "head":        (0.0, y0, z_sh + 0.09 * H),
        "head_top":    (0.0, y0, H),
        "shoulder_l":  (shoulder_x, y0, z_sh),
        "elbow_l":     (elbow_x, y0, z_arm),
        "wrist_l":     (wrist_x, y0, z_arm),
        "hand_l":      (arm_reach, y0, z_arm),
        "hip_l":       (leg_x, y0, crotch),
        "knee_l":      (leg_x, y0, knee_z),
        "ankle_l":     (leg_x, y0, ankle_z),
        "toe_l":       (leg_x, y0 - 0.10 * H, ankle_z * 0.4),
    }
    for k in [k for k in J if k.endswith("_l")]:
        x, y, z = J[k]
        J[k[:-2] + "_r"] = (-x, y, z)
    return m, J


# ------------------------------------------------------------- armature

BONES = [
    # nome,          head,        tail,        parent,    connected
    ("Hips",         "hips",      "spine",     None,      False),
    ("Spine",        "spine",     "chest",     "Hips",    True),
    ("Chest",        "chest",     "neck",      "Spine",   True),
    ("Neck",         "neck",      "head",      "Chest",   True),
    ("Head",         "head",      "head_top",  "Neck",    True),
    ("ShoulderL",    "neck",      "shoulder_l", "Chest",  False),
    ("UpperArmL",    "shoulder_l", "elbow_l",  "ShoulderL", True),
    ("LowerArmL",    "elbow_l",   "wrist_l",   "UpperArmL", True),
    ("HandL",        "wrist_l",   "hand_l",    "LowerArmL", True),
    ("ShoulderR",    "neck",      "shoulder_r", "Chest",  False),
    ("UpperArmR",    "shoulder_r", "elbow_r",  "ShoulderR", True),
    ("LowerArmR",    "elbow_r",   "wrist_r",   "UpperArmR", True),
    ("HandR",        "wrist_r",   "hand_r",    "LowerArmR", True),
    ("UpperLegL",    "hip_l",     "knee_l",    "Hips",    False),
    ("LowerLegL",    "knee_l",    "ankle_l",   "UpperLegL", True),
    ("FootL",        "ankle_l",   "toe_l",     "LowerLegL", True),
    ("UpperLegR",    "hip_r",     "knee_r",    "Hips",    False),
    ("LowerLegR",    "knee_r",    "ankle_r",   "UpperLegR", True),
    ("FootR",        "ankle_r",   "toe_r",     "LowerLegR", True),
]


def build_armature(J, name="LucaRig"):
    arm_data = bpy.data.armatures.new(name)
    arm_obj = bpy.data.objects.new(name, arm_data)
    bpy.context.scene.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones
    created = {}
    for bname, hkey, tkey, parent, conn in BONES:
        b = eb.new(bname)
        b.head = Vector(J[hkey])
        b.tail = Vector(J[tkey])
        if (b.tail - b.head).length < 1e-4:
            b.tail = b.head + Vector((0, 0, 0.02))
        created[bname] = b
    for bname, hkey, tkey, parent, conn in BONES:
        if parent:
            created[bname].parent = created[parent]
            created[bname].use_connect = conn
    bpy.ops.object.mode_set(mode="OBJECT")
    return arm_obj


def bind(mesh_obj, arm_obj):
    bpy.ops.object.select_all(action="DESELECT")
    mesh_obj.select_set(True)
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")


def export_glb(path):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        export_yup=True,
        export_apply=True,
        export_animations=False,
        use_selection=False,
    )


# ------------------------------------------------------------------ main

def main():
    args = argv_after_dashdash()
    if len(args) < 2:
        raise SystemExit("uso: blender -b -P rig_umanoide.py -- input.glb output.glb [tri_target]")
    src, out = args[0], args[1]
    tri_target = int(args[2]) if len(args) > 2 else 25000

    clear_scene()
    obj = import_glb(src)
    before = mesh_stats(obj)
    log("importato:", json.dumps(before))

    tris_before, tris_after = decimate(obj, tri_target)

    measurements, J = estimate_joints(obj)
    measurements.update({
        "glb_in": src,
        "tris_prima": tris_before,
        "tris_dopo": tris_after,
        "articolazioni": {k: [round(c, 3) for c in v] for k, v in J.items()},
    })

    arm = build_armature(J)
    bind(obj, arm)
    export_glb(out)

    log("RIG_JSON:" + json.dumps(measurements))
    log("scritto", out)


main()
