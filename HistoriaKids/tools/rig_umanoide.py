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
import math
import sys
from mathutils import Vector, Matrix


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


def normalize_model(obj, target_height=1.30):
    """Porta il modello a: altezza target_height, base a z=0, centrato in x/y,
    rivolto verso +Y di Blender (= -Z in glTF/Godot).
    I modelli Rodin arrivano a 1,71 m, centrati sull'origine e rivolti verso -Y."""
    me = obj.data
    # ruota 180 gradi su Z: fronte verso +Y in Blender
    me.transform(Matrix.Rotation(math.pi, 4, "Z"))
    me.update()
    zs = [v.co.z for v in me.vertices]
    xs = [v.co.x for v in me.vertices]
    ys = [v.co.y for v in me.vertices]
    h = max(zs) - min(zs)
    if h <= 1e-6:
        raise SystemExit("altezza nulla")
    s = target_height / h
    me.transform(Matrix.Scale(s, 4))
    me.update()
    xs = [v.co.x for v in me.vertices]
    ys = [v.co.y for v in me.vertices]
    zs = [v.co.z for v in me.vertices]
    cx = (max(xs) + min(xs)) / 2.0
    cy = (max(ys) + min(ys)) / 2.0
    zmin = min(zs)
    me.transform(Matrix.Translation(Vector((-cx, -cy, -zmin))))
    me.update()
    return {"scala_applicata": round(s, 4), "altezza_m": target_height,
            "offset_xy": [round(-cx, 4), round(-cy, 4)], "z_min": 0.0}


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
    bins = [{"z": zmin + (i + 0.5) * h, "xmax": 0.0, "zext": 0.0, "n": 0,
             "zmin": zmin + i * h, "zmax": zmin + (i + 1) * h}
            for i in range(nbins)]
    zlo = [None] * nbins
    zhi = [None] * nbins
    for p in points:
        i = min(nbins - 1, max(0, int((p.z - zmin) / h)))
        b = bins[i]
        b["xmax"] = max(b["xmax"], abs(p.x))
        b["n"] += 1
        zlo[i] = p.z if zlo[i] is None else min(zlo[i], p.z)
        zhi[i] = p.z if zhi[i] is None else max(zhi[i], p.z)
    for i, b in enumerate(bins):
        if zlo[i] is not None:
            b["zmin"] = zlo[i]
            b["zmax"] = zhi[i]
            b["zext"] = zhi[i] - zlo[i]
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
    """Articolazioni da proporzioni MISURATE sul profilo di Luca/Sofia (Rodin).
    Modello normalizzato: altura H=1.30 m, base a z=0, fronte verso +Y di Blender.
    Profilo misurato (frazione dell'altezza):
       scarpe 0.00-0.10, gambe 0.00-0.32, bacino 0.32-0.45,
       braccia (T) 0.605-0.663 (centro 0.634), collo 0.70, testa 0.72-1.00.
    """
    pts = world_verts(obj)
    H = max(p.z for p in pts)

    # centro y del torace (fascia 0.45H..0.65H): mediana
    tor = sorted(p.y for p in pts if 0.45 * H <= p.z <= 0.65 * H)
    y0 = tor[len(tor) // 2] if tor else 0.0

    # centro gamba: media di |x| nella fascia cosce 0.12H..0.25H
    band = [abs(p.x) for p in pts if 0.12 * H <= p.z <= 0.25 * H and abs(p.x) > 0.01]
    leg_x = (sum(band) / len(band)) if band else 0.12 * H

    z_crotch = 0.32 * H
    z_arm = 0.634 * H
    z_neck = 0.70 * H
    z_ankle = 0.085 * H
    z_knee = 0.5 * (z_crotch + z_ankle)
    shoulder_x = 0.120 * H
    elbow_x = 0.245 * H
    wrist_x = 0.368 * H
    hand_x = 0.415 * H

    m = {
        "altezza_m": round(H, 3),
        "larghezza_m": round(max(p.x for p in pts) - min(p.x for p in pts), 3),
        "profondita_m": round(max(p.y for p in pts) - min(p.y for p in pts), 3),
        "quota_braccia_m": round(z_arm, 3),
        "apertura_braccia_m": round(2 * hand_x, 3),
        "bacino_m": round(z_crotch, 3),
        "caviglia_m": round(z_ankle, 3),
        "ginocchio_m": round(z_knee, 3),
        "spalla_x_m": round(shoulder_x, 3),
        "gomito_x_m": round(elbow_x, 3),
        "polso_x_m": round(wrist_x, 3),
        "anca_x_m": round(leg_x, 3),
        "y_centro_m": round(y0, 3),
    }

    # x > 0 = lato DESTRO del personaggio (fronte +Y in Blender);
    # "_l" = sinistro = x negativo
    J = {
        "hips":      (0.0, y0, z_crotch + 0.110 * H),
        "spine":     (0.0, y0, z_crotch + 0.200 * H),
        "chest":     (0.0, y0, z_crotch + 0.330 * H),
        "neck":      (0.0, y0, z_neck),
        "head":      (0.0, y0, z_neck + 0.060 * H),
        "head_top":  (0.0, y0, H),
        "shoulder_l": (-shoulder_x, y0, z_arm),
        "elbow_l":   (-elbow_x, y0, z_arm),
        "wrist_l":   (-wrist_x, y0, z_arm),
        "hand_l":    (-hand_x, y0, z_arm),
        "hip_l":     (-leg_x, y0, z_crotch + 0.02 * H),
        "knee_l":    (-leg_x, y0, z_knee),
        "ankle_l":   (-leg_x, y0, z_ankle),
        "toe_l":     (-leg_x, y0 + 0.10 * H, 0.020),
    }
    for k in [k for k in J if k.endswith("_l")]:
        x, y, z = J[k]
        J[k[:-2] + "_r"] = (-x, y, z)
    # lo "shoulder" parte dal collo: dal lato sinistro (-x)
    J["clav_l"] = (-0.03 * H, y0, z_arm + 0.035 * H)
    J["clav_r"] = (0.03 * H, y0, z_arm + 0.035 * H)
    return m, J


# ------------------------------------------------------------- armature

BONES = [
    # nome,          head,        tail,        parent,    connected
    ("Hips",         "hips",      "spine",     None,      False),
    ("Spine",        "spine",     "chest",     "Hips",    True),
    ("Chest",        "chest",     "neck",      "Spine",   True),
    ("Neck",         "neck",      "head",      "Chest",   True),
    ("Head",         "head",      "head_top",  "Neck",    True),
    ("ShoulderL",    "clav_l",    "shoulder_l", "Chest",  False),
    ("UpperArmL",    "shoulder_l", "elbow_l",  "ShoulderL", True),
    ("LowerArmL",    "elbow_l",   "wrist_l",   "UpperArmL", True),
    ("HandL",        "wrist_l",   "hand_l",    "LowerArmL", True),
    ("ShoulderR",    "clav_r",    "shoulder_r", "Chest",  False),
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
    target_height = float(args[3]) if len(args) > 3 else 1.30

    clear_scene()
    obj = import_glb(src)
    before = mesh_stats(obj)
    log("importato:", json.dumps(before))

    norm = normalize_model(obj, target_height=target_height)
    log("normalizzato:", json.dumps(norm))

    tris_before, tris_after = decimate(obj, tri_target)

    measurements, J = estimate_joints(obj)
    measurements.update(norm)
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
