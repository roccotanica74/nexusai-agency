"""rig_pose_umanoide.py - crea uno scheletro umanoide su un personaggio
HistoriaKids gia' in posa (non T-pose) con giunti misurati sul modello e
pesi calcolati per regione (non automatici), opzionalmente unendo la zappa
al corpo come parte rigida della mano destra.

Uso:
  blender -b -P rig_pose_umanoide.py -- <input.glb> <output.glb> <profilo> [hoe.glb]
profili: zappatore | tessitrice
Stampa RIG_JSON con misure.
"""
import bpy, bmesh, sys, json, math
from mathutils import Vector, Matrix

def argv_after():
    return sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []

def smooth(t):
    t = max(0.0, min(1.0, t))
    return t*t*(3.0-2.0*t)

def seg_dist(p, a, b):
    ab = b - a
    l2 = ab.length_squared
    if l2 < 1e-12:
        return (p - a).length
    t = max(0.0, min(1.0, (p - a).dot(ab) / l2))
    return (p - (a + ab * t)).length

def seg_param(p, a, b):
    ab = b - a
    l2 = ab.length_squared
    if l2 < 1e-12:
        return 0.0
    return max(0.0, min(1.0, (p - a).dot(ab) / l2))

BONES = [
    ("Hips", "hips", "spine", None, False),
    ("Spine", "spine", "chest", "Hips", True),
    ("Chest", "chest", "neck", "Spine", True),
    ("Neck", "neck", "head", "Chest", True),
    ("Head", "head", "head_top", "Neck", True),
    ("ShoulderL", "clav_l", "shoulder_l", "Chest", False),
    ("UpperArmL", "shoulder_l", "elbow_l", "ShoulderL", True),
    ("LowerArmL", "elbow_l", "wrist_l", "UpperArmL", True),
    ("HandL", "wrist_l", "hand_l", "LowerArmL", True),
    ("ShoulderR", "clav_r", "shoulder_r", "Chest", False),
    ("UpperArmR", "shoulder_r", "elbow_r", "ShoulderR", True),
    ("LowerArmR", "elbow_r", "wrist_r", "UpperArmR", True),
    ("HandR", "wrist_r", "hand_r", "LowerArmR", True),
    ("UpperLegL", "hip_l", "knee_l", "Hips", False),
    ("LowerLegL", "knee_l", "ankle_l", "UpperLegL", True),
    ("FootL", "ankle_l", "toe_l", "LowerLegL", True),
    ("UpperLegR", "hip_r", "knee_r", "Hips", False),
    ("LowerLegR", "knee_r", "ankle_r", "UpperLegR", True),
    ("FootR", "ankle_r", "toe_r", "LowerLegR", True),
]

# ------------------------------------------------------------------ profili
# Coordinate in spazio Blender del modello importato (fronte +Y, alto +Z, destra +X).
# "shift": traslazione applicata a mesh e giunti per centrare il personaggio.
PROFILES = {
    "zappatore": {
        "shift": Vector((0.15, 0.20, 0.0)),
        "height": 1.55,
        "center_x": -0.15,
        "walk_z_min": 0.45,        # sotto: gambe (tunica fino a ~0.47)
        "back_y": -0.13,           # dietro: mantello -> busto
        "head_start_z": 1.35,
        "neck_z": 1.28,
        "arm_radius": 0.095,
        "arm_z_min": 0.86,
        "leg_radius": 0.13,
        "has_hoe": True,
        "J": {
            "hips": (-0.15, -0.19, 0.86),
            "spine": (-0.15, -0.19, 0.98),
            "chest": (-0.15, -0.19, 1.10),
            "neck": (-0.15, -0.20, 1.28),
            "head": (-0.15, -0.22, 1.36),
            "head_top": (-0.15, -0.22, 1.54),
            "clav_l": (-0.20, -0.18, 1.20),
            "clav_r": (-0.09, -0.18, 1.20),
            "shoulder_l": (-0.29, -0.14, 1.21),
            "elbow_l": (-0.42, -0.10, 1.10),
            "wrist_l": (-0.43, 0.09, 1.16),
            "hand_l": (-0.42, 0.22, 1.24),
            "shoulder_r": (-0.01, -0.14, 1.21),
            "elbow_r": (0.06, -0.12, 1.06),
            "wrist_r": (0.00, -0.07, 0.98),
            "hand_r": (-0.007, -0.05, 0.93),
            "hip_l": (-0.26, -0.19, 0.82),
            "knee_l": (-0.31, -0.19, 0.45),
            "ankle_l": (-0.34, -0.19, 0.09),
            "toe_l": (-0.35, -0.03, 0.03),
            "hip_r": (-0.05, -0.19, 0.82),
            "knee_r": (-0.03, -0.19, 0.45),
            "ankle_r": (-0.01, -0.19, 0.09),
            "toe_r": (0.00, -0.03, 0.03),
        },
    },
    "madre": {
        "shift": Vector((0.0, 0.0, 0.0)),
        "height": 1.30,
        "center_x": 0.0,
        "walk_z_min": 0.20,
        "back_y": -0.12,
        "head_start_z": 1.16,
        "neck_z": 1.10,
        "arm_radius": 0.085,
        "arm_z_min": 0.70,
        "leg_radius": 0.09,
        "has_hoe": False,
        "J": {
            "hips": (0.0, -0.04, 0.62),
            "spine": (0.0, -0.04, 0.74),
            "chest": (0.0, -0.04, 0.88),
            "neck": (0.0, -0.04, 1.10),
            "head": (0.0, -0.05, 1.16),
            "head_top": (0.0, -0.05, 1.29),
            "clav_l": (-0.07, -0.03, 1.03),
            "clav_r": (0.07, -0.03, 1.03),
            "shoulder_l": (-0.15, -0.03, 1.02),
            "elbow_l": (-0.20, 0.03, 0.86),
            "wrist_l": (-0.12, 0.17, 0.78),
            "hand_l": (-0.05, 0.20, 0.77),
            "shoulder_r": (0.15, -0.03, 1.02),
            "elbow_r": (0.20, 0.02, 0.86),
            "wrist_r": (0.05, 0.16, 0.80),
            "hand_r": (-0.03, 0.19, 0.79),
            "hip_l": (-0.08, -0.04, 0.60),
            "knee_l": (-0.09, -0.04, 0.33),
            "ankle_l": (-0.095, -0.04, 0.11),
            "toe_l": (-0.095, 0.07, 0.02),
            "hip_r": (0.08, -0.04, 0.60),
            "knee_r": (0.09, -0.04, 0.33),
            "ankle_r": (0.095, -0.04, 0.11),
            "toe_r": (0.095, 0.07, 0.02),
        },
    },
    "tessitrice": {
        "shift": Vector((0.0, 0.09, 0.0)),
        "height": 1.52,
        "center_x": 0.0,
        "walk_z_min": 0.25,
        "back_y": -0.15,
        "head_start_z": 1.18,
        "neck_z": 1.14,
        "arm_radius": 0.075,
        "arm_z_min": 0.80,
        "leg_radius": 0.085,
        "has_hoe": False,
        "J": {
            "hips": (0.0, -0.09, 0.76),
            "spine": (0.0, -0.09, 0.90),
            "chest": (0.0, -0.09, 1.03),
            "neck": (0.0, -0.11, 1.14),
            "head": (0.0, -0.12, 1.22),
            "head_top": (0.0, -0.12, 1.50),
            "clav_l": (-0.07, -0.09, 1.08),
            "clav_r": (0.07, -0.09, 1.08),
            "shoulder_l": (-0.16, -0.09, 1.07),
            "elbow_l": (-0.25, -0.04, 0.95),
            "wrist_l": (-0.26, 0.08, 0.99),
            "hand_l": (-0.25, 0.17, 1.03),
            "shoulder_r": (0.16, -0.09, 1.07),
            "elbow_r": (0.22, -0.05, 0.92),
            "wrist_r": (0.17, 0.04, 0.88),
            "hand_r": (0.13, 0.10, 0.87),
            "hip_l": (-0.10, -0.09, 0.72),
            "knee_l": (-0.11, -0.09, 0.42),
            "ankle_l": (-0.12, -0.10, 0.15),
            "toe_l": (-0.12, 0.02, 0.03),
            "hip_r": (0.10, -0.09, 0.72),
            "knee_r": (0.11, -0.09, 0.42),
            "ankle_r": (0.12, -0.10, 0.15),
            "toe_r": (0.12, 0.02, 0.03),
        },
    },
}

def build_armature(J, name):
    arm_data = bpy.data.armatures.new(name)
    arm_obj = bpy.data.objects.new(name, arm_data)
    bpy.context.scene.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones
    created = {}
    for bname, hk, tk, parent, conn in BONES:
        b = eb.new(bname)
        b.head = Vector(J[hk])
        b.tail = Vector(J[tk])
        if (b.tail - b.head).length < 1e-4:
            b.tail = b.head + Vector((0, 0, 0.03))
        created[bname] = b
    for bname, hk, tk, parent, conn in BONES:
        if parent:
            created[bname].parent = created[parent]
            created[bname].use_connect = conn
    bpy.ops.object.mode_set(mode="OBJECT")
    return arm_obj

def compute_weights(p, prof, J):
    """Ritorna dict bone->peso (non normalizzato) per il vertice p."""
    w = {}
    cx = prof["center_x"]
    arm_r = prof["arm_radius"]
    arm_zmin = prof["arm_z_min"]
    neck_z = prof["neck_z"]
    head_start = prof["head_start_z"]
    back_y = prof["back_y"]
    shift_applied = False  # p e J gia' shiftati
    # ---- testa/collo
    if p.z >= head_start:
        t = smooth((p.z - head_start) / 0.06 + 0.5)
        w["Head"] = 1.0 + t
        w["Neck"] = max(0.0, 1.0 - t) * 0.8
        return w
    # ---- mantello/schiena: segue il busto
    if p.y < back_y and p.z < head_start + 0.05:
        if p.z > J["neck"][2] - 0.03:
            w["Neck"] = 0.6; w["Head"] = 0.2; w["Chest"] = 0.6
        elif p.z > J["chest"][2] + 0.02:
            t = smooth((p.z - J["chest"][2]) / 0.12)
            w["Chest"] = 0.6 + 0.8 * t; w["Spine"] = 0.6 * (1.0 - t) + 0.2
        elif p.z > J["spine"][2] - 0.06:
            t = smooth((p.z - J["spine"][2]) / 0.14 + 0.3)
            w["Spine"] = 0.7 + 0.6 * t; w["Chest"] = 0.4 * t; w["Hips"] = 0.5 * (1.0 - t)
        else:
            t = smooth((p.z - max(0.2, J["hips"][2] - 0.25)) / 0.35)
            w["Hips"] = 0.7 + 0.5 * t; w["Spine"] = 0.6 * t
        if p.z > neck_z - 0.02 and p.y < back_y - 0.05 and p.z > head_start - 0.04:
            pass
        return w
    # ---- braccia (catene)
    chains = {
        "L": ("UpperArmL", "LowerArmL", "HandL", J["shoulder_l"], J["elbow_l"], J["wrist_l"], J["hand_l"]),
        "R": ("UpperArmR", "LowerArmR", "HandR", J["shoulder_r"], J["elbow_r"], J["wrist_r"], J["hand_r"]),
    }
    best_arm = None
    best_d = 1e9
    for side, ch in chains.items():
        up, lo, ha, ps, pe, pw, ph = ch
        d = min(seg_dist(p, Vector(ps), Vector(pe)),
                seg_dist(p, Vector(pe), Vector(pw)),
                seg_dist(p, Vector(pw), Vector(ph)))
        if d < best_d:
            best_d = d
            best_arm = side
    if best_arm is not None and best_d < arm_r and p.z > arm_zmin:
        side = best_arm
        ch = chains[side]
        up, lo, ha, ps, pe, pw, ph = ch
        # non catturare il busto vicino alla spalla oltre il gomito
        # se il vertice e' vicino alla spalla ed e' dentro il busto, lascia al torso
        # pesi per segmento (inverso della distanza^3)
        d_up = seg_dist(p, Vector(ps), Vector(pe))
        d_lo = seg_dist(p, Vector(pe), Vector(pw))
        d_ha = seg_dist(p, Vector(pw), Vector(ph))
        inv = lambda d: 1.0 / (d**4 + 1e-6)
        w[up] = inv(d_up) * (0.35 if d_up > arm_r else 1.0)
        w[lo] = inv(d_lo)
        w[ha] = inv(d_ha)
        # vicino alla spalla: mescola con Chest/Shoulder
        t_sh = seg_param(p, Vector(ps), Vector(pe))
        if t_sh < 0.25 and seg_dist(p, Vector(ps), Vector(pe)) < 0.10:
            k = 1.0 - smooth(t_sh / 0.25)
            tot = sum(w.values()) + 1e-9
            wn = {k2: v / tot for k2, v in w.items()}
            w = {k2: v * (1.0 - 0.55 * k) for k2, v in wn.items()}
            w["Chest"] = w.get("Chest", 0.0) + 0.40 * k
            w["Shoulder" + side] = w.get("Shoulder" + side, 0.0) + 0.15 * k
        tot = sum(w.values()) + 1e-9
        return {k2: v / tot for k2, v in w.items()}
    # ---- gambe / gonna / tunica
    if p.z < J["hips"][2] + 0.04:
        side = "L" if p.x < cx else "R"
        if side == "L":
            hip, knee, ankle, toe = Vector(J["hip_l"]), Vector(J["knee_l"]), Vector(J["ankle_l"]), Vector(J["toe_l"])
        else:
            hip, knee, ankle, toe = Vector(J["hip_r"]), Vector(J["knee_r"]), Vector(J["ankle_r"]), Vector(J["toe_r"])
        d_up = seg_dist(p, hip, knee)
        d_lo = seg_dist(p, knee, ankle)
        d_ft = seg_dist(p, ankle, toe)
        dmin = min(d_up, d_lo, d_ft)
        leg_r = prof["leg_radius"]
        if dmin < leg_r or p.z < prof["walk_z_min"]:
            inv = lambda d: 1.0 / (d**4 + 1e-6)
            w["UpperLeg" + side] = inv(d_up)
            w["LowerLeg" + side] = inv(d_lo)
            w["Foot" + side] = inv(d_ft)
            # blend con Hips per la parte alta (anca)
            t_hip = smooth((p.z - (hip.z - 0.10)) / 0.18)
            if t_hip > 0.0:
                tot = sum(w.values()) + 1e-9
                w = {k2: v / tot for k2, v in w.items()}
                k = t_hip * 0.45
                w = {k2: v * (1.0 - k) for k2, v in w.items()}
                w["Hips"] = w.get("Hips", 0.0) + k
            tot = sum(w.values()) + 1e-9
            return {k2: v / tot for k2, v in w.items()}
        # gonna/tunica lontana dalle gambe: segue anche le cosce per lato
        zt = smooth((p.z - prof["walk_z_min"]) / (J["hips"][2] - prof["walk_z_min"] + 1e-6))
        leg_w = 0.42 * (1.0 - zt)   # piu' gambe in basso, piu' bacino in alto
        w["Hips"] = 1.0 - leg_w
        w["UpperLeg" + side] = leg_w
        if p.z < J["hips"][2] - 0.35:
            # orlo basso: mescola anche l'altra gamba per non strappare sul davanti
            w["UpperLeg" + side] *= 0.75
            other = "R" if side == "L" else "L"
            w["UpperLeg" + other] = w.get("UpperLeg" + other, 0.0) + leg_w * 0.25
        return w
    # ---- busto
    z = p.z
    hz, sz, cz, nz = J["hips"][2], J["spine"][2], J["chest"][2], J["neck"][2]
    if z < sz:
        t = smooth((z - hz) / max(0.05, sz - hz) + 0.35)
        w["Hips"] = 1.0 - 0.6 * t
        w["Spine"] = 0.6 * t + 0.25
    elif z < cz:
        t = smooth((z - sz) / max(0.05, cz - sz))
        w["Spine"] = 0.75 - 0.35 * t
        w["Chest"] = 0.25 + 0.65 * t
        w["Hips"] = 0.15 * (1.0 - t)
    elif z < neck_z:
        t = smooth((z - cz) / max(0.05, neck_z - cz))
        w["Chest"] = 0.9 - 0.25 * t
        w["Neck"] = 0.25 * t
        w["ShoulderL"] = 0.12 * (1.0 - t) if p.x < cx else 0.0
        w["ShoulderR"] = 0.12 * (1.0 - t) if p.x >= cx else 0.0
    else:
        t = smooth((z - neck_z) / max(0.03, head_start - neck_z))
        w["Neck"] = 0.8 * (1.0 - t) + 0.15
        w["Head"] = 0.6 * t
        w["Chest"] = 0.25 * (1.0 - t)
    return w

def main():
    args = argv_after()
    if len(args) < 3:
        raise SystemExit("uso: blender -b -P rig_pose_umanoide.py -- input.glb output.glb profilo [hoe.glb]")
    src, out, prof_name = args[0], args[1], args[2]
    hoe_path = args[3] if len(args) > 3 else None
    prof = PROFILES[prof_name]
    shift = prof["shift"]
    J = {k: tuple(Vector(v) + shift) for k, v in prof["J"].items()}

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    bpy.context.view_layer.update()
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes:
        raise SystemExit("nessuna mesh")
    # separa la zappa (se presente) dalle mesh corpo
    hoe_obj = None
    body_objs = []
    for o in meshes:
        if o.name.lower() == "zappa" or o.name.lower().startswith("zappa"):
            hoe_obj = o
        else:
            body_objs.append(o)
    for o in bpy.context.scene.objects:
        o.select_set(False)
    for o in body_objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = body_objs[0]
    if len(body_objs) > 1:
        bpy.ops.object.join()
    body = bpy.context.view_layer.objects.active
    body.name = "Corpo"
    for o in bpy.context.scene.objects:
        o.select_set(False)
    body.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    # shift del corpo per centrare
    body.data.transform(Matrix.Translation(shift))
    body.data.update()

    # ---- zappa: importa a parte, uniscila al corpo dopo averla posizionata
    hoe_verts_count = 0
    if prof.get("has_hoe") and hoe_obj is not None:
        zobj = hoe_obj
        # applica la trasformazione e lo shift, poi unisci al corpo
        bpy.ops.object.select_all(action="DESELECT")
        zobj.select_set(True)
        bpy.context.view_layer.objects.active = zobj
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        zobj.data.transform(Matrix.Translation(shift))
        zobj.data.update()
        hoe_verts_count = len(zobj.data.vertices)
        # unisci: il corpo e' l'oggetto attivo
        bpy.ops.object.select_all(action="DESELECT")
        body.select_set(True)
        zobj.select_set(True)
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.join()

    me = body.data
    nverts = len(me.vertices)
    body_vert_count = nverts - hoe_verts_count
    print("[rigp] vertici corpo:", body_vert_count, "zappa:", hoe_verts_count)

    # ---- armature
    arm = build_armature(J, "Rig" + prof_name.capitalize())
    # ---- pesi
    groups = {}
    for bname, *_ in BONES:
        groups[bname] = body.vertex_groups.new(name=bname)
    # zappa: tutti i vertici oltre body_vert_count -> HandR
    for vi in range(body_vert_count, nverts):
        groups["HandR"].add([vi], 1.0, "REPLACE")
    for vi in range(body_vert_count):
        co = me.vertices[vi].co
        w = compute_weights(co, prof, J)
        tot = sum(w.values())
        if tot <= 1e-9:
            w = {"Hips": 1.0}; tot = 1.0
        # tieni i 4 pesi maggiori
        items = sorted(w.items(), key=lambda kv: -kv[1])[:4]
        s2 = sum(v for _, v in items)
        for bname, v in items:
            if bname in groups and v > 1e-4:
                groups[bname].add([vi], v / s2, "REPLACE")
    mod = body.modifiers.new("Armature", "ARMATURE")
    mod.object = arm
    body.parent = arm
    # ---- export
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=out, export_format="GLB", export_yup=True,
        export_apply=False, export_animations=False, use_selection=True,
    )
    xs = [v.co.x for v in me.vertices]; ys = [v.co.y for v in me.vertices]; zs = [v.co.z for v in me.vertices]
    info = {"profilo": prof_name, "vertici": nverts, "zappa_vertici": hoe_verts_count,
            "bbox": [round(min(xs),3), round(max(xs),3), round(min(ys),3), round(max(ys),3), round(min(zs),3), round(max(zs),3)],
            "ossa": [b[0] for b in BONES], "glb_byte": __import__("os").path.getsize(out)}
    print("RIG_JSON:" + json.dumps(info))

main()
