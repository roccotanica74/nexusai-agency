"""rig_quadrupede.py - crea uno scheletro quadrupede su un animale GLB
(pecora, muflone, cinghiale, cervo) preparato con prep_quadrupede.py.

Uso (headless):
  blender -b -P rig_quadrupede.py -- <input.glb> <output.glb> [specie]

Scheletro (ossa deformanti):
  Hips, Spine, Neck, Head, Tail
  UpperLegFL/LowerLegFL/HoofFL, UpperLegFR/..., UpperLegHL/..., UpperLegHR/...
Pesi calcolati analiticamente dalla posizione dei vertici (niente bone heat),
cosi' il rig e' riproducibile anche su mesh con corna/antenne/pelo.

Stampa "QUAD_RIG_JSON:" con misure e posizioni delle articolazioni.
"""
import bpy
import json
import math
import os
import sys
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    raise SystemExit("uso: blender -b -P rig_quadrupede.py -- input.glb output.glb [specie]")
SRC, OUT = argv[0], argv[1]
specie = argv[2].lower() if len(argv) > 2 else os.path.basename(SRC).lower()

# parametri per specie: quota inizio collo/testa lungo y (frazione tra zampe ant. e muso)
CFG = {
    "sheep": {"neck": 0.10, "head": 0.45, "leg_r": 0.060, "swing": 22.0},
    "pecora": {"neck": 0.10, "head": 0.45, "leg_r": 0.060, "swing": 22.0},
    "mouflon": {"neck": 0.10, "head": 0.42, "leg_r": 0.060, "swing": 22.0},
    "muflone": {"neck": 0.10, "head": 0.42, "leg_r": 0.060, "swing": 22.0},
    "boar": {"neck": 0.14, "head": 0.26, "leg_r": 0.055, "swing": 20.0},
    "cinghiale": {"neck": 0.14, "head": 0.26, "leg_r": 0.055, "swing": 20.0},
    "deer": {"neck": 0.08, "head": 0.44, "leg_r": 0.040, "swing": 23.0},
    "cervo": {"neck": 0.08, "head": 0.44, "leg_r": 0.040, "swing": 23.0},
}
cfg = {"neck": 0.10, "head": 0.40, "leg_r": 0.095, "swing": 22.0}
for k in CFG:
    if k in specie:
        cfg = CFG[k]
        break


def clamp(v, a=0.0, b=1.0):
    return max(a, min(b, v))


def smooth(a, b, x):
    """smoothstep: 0 per x<=a, 1 per x>=b."""
    if b <= a:
        return 1.0 if x >= b else 0.0
    t = clamp((x - a) / (b - a))
    return t * t * (3.0 - 2.0 * t)


def log(*a):
    print("[quadrig]", *a, flush=True)


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
if not meshes:
    raise SystemExit("nessuna mesh")
bpy.ops.object.select_all(action="DESELECT")
for o in meshes:
    o.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
if len(meshes) > 1:
    bpy.ops.object.join()
obj = bpy.context.view_layer.objects.active
obj.name = "Animale"
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

me = obj.data
verts = [v.co.copy() for v in me.vertices]
xs = [v.x for v in verts]
ys = [v.y for v in verts]
zs = [v.z for v in verts]
x0, x1 = min(xs), max(xs)
y0, y1 = min(ys), max(ys)
z0, z1 = min(zs), max(zs)
W = x1 - x0
L = y1 - y0
H = z1 - z0
cx = (x0 + x1) * 0.5

# --- zampe: cluster dei vertici bassi (sotto il 32% dell'altezza)
low = [v for v in verts if v.z < z0 + 0.32 * H]
ym_low = sum(v.y for v in low) / max(len(low), 1)
legs = {}
for nome, xsgn, dir_y in [("FL", 1, 1), ("FR", -1, 1), ("HL", 1, -1), ("HR", -1, -1)]:
    sel = [v for v in low if (v.x - cx) * xsgn > 0 and (v.y - ym_low) * dir_y > 0]
    if not sel:
        # fallback: quadrante meno rigido
        sel = [v for v in low if (v.y - ym_low) * dir_y > 0]
    gx = sum(v.x for v in sel) / len(sel)
    gy = sum(v.y for v in sel) / len(sel)
    legs[nome] = {"x": gx, "y": gy, "n": len(sel)}
log("bbox W,L,H", round(W, 3), round(L, 3), round(H, 3), "legs", {k: (round(v["x"], 3), round(v["y"], 3)) for k, v in legs.items()})

front_y = (legs["FL"]["y"] + legs["FR"]["y"]) * 0.5
hind_y = (legs["HL"]["y"] + legs["HR"]["y"]) * 0.5
body_cy = (front_y + hind_y) * 0.5
torso_half = 0.16 * L

# stima dorso/pancia nella fascia centrale del torso: stretta in x per non
# includere le zampe (che stanno ai lati) ne' coda/corna
torso_band = [v for v in verts
              if abs(v.y - body_cy) < 0.14 * L and abs(v.x - cx) < 0.09 * W]
if not torso_band:
    torso_band = [v for v in verts if abs(v.y - body_cy) < torso_half]
body_top = max(v.z for v in torso_band) if torso_band else z1 * 0.8
body_bottom = min(v.z for v in torso_band if v.z > 0.12 * H) if torso_band else 0.45 * H
body_thick = max(body_top - body_bottom, 0.18 * H)
z_shoulder = body_bottom + 0.34 * body_thick
z_knee = z_shoulder * 0.48
z_fetlock = z_shoulder * 0.15
z_hoof = max(0.015, 0.018 * H)

# collo / testa
nose_band = [v for v in verts if v.y > y1 - 0.06 * L]
nose_z = sum(v.z for v in nose_band) / max(len(nose_band), 1)
head_start = front_y + cfg["head"] * (y1 - front_y)
neck_start = front_y + cfg["neck"] * (y1 - front_y)
head_top_band = [v for v in verts if v.y > head_start and v.z > body_top]
z_head = sum(v.z for v in head_top_band) / max(len(head_top_band), 1) if head_top_band else body_top + 0.15 * H
z_head = max(z_head, body_top + 0.06 * H)
z_neck_tail = z_head * 0.98
z_chest = body_top * 0.92

# coda
tail_start = body_cy - 0.30 * L
tail_base_z = body_bottom + 0.55 * body_thick
tail_end_y = y0 + 0.01 * L
tail_end_z = max(0.2 * H, tail_base_z - 0.35 * body_thick)

# ---- posizioni delle articolazioni
J = {}
J["root_head"] = (cx, body_cy, 0.0)
J["root_tail"] = (cx, body_cy, 0.16 * H)
J["hips_head"] = (cx, hind_y - 0.04 * L, z_shoulder + 0.10 * body_thick)
J["hips_tail"] = (cx, body_cy, z_shoulder + 0.10 * body_thick)
J["spine_head"] = J["hips_tail"]
J["spine_tail"] = (cx, front_y, z_shoulder + 0.10 * body_thick)
J["neck_head"] = (cx, neck_start, z_chest)
J["neck_tail"] = (cx, head_start, z_neck_tail)
J["head_head"] = J["neck_tail"]
J["head_tail"] = (cx, y1 - 0.015 * L, nose_z)
J["tail_head"] = (cx, tail_start, tail_base_z)
J["tail_tail"] = (cx, tail_end_y, tail_end_z)

for nome in ["FL", "FR", "HL", "HR"]:
    lx = legs[nome]["x"]
    ly = legs[nome]["y"]
    bend = 0.035 * H if nome.startswith("H") else -0.02 * H
    J[nome + "_hip"] = (lx, ly, z_shoulder)
    J[nome + "_knee"] = (lx, ly + bend, z_knee)
    J[nome + "_fetlock"] = (lx, ly, z_fetlock)
    J[nome + "_toe"] = (lx, ly + 0.055 * L, z_hoof)

# ---- armature
arm_data = bpy.data.armatures.new("QuadRigData")
arm = bpy.data.objects.new("QuadRig", arm_data)
bpy.context.scene.collection.objects.link(arm)
arm.location = (0.0, 0.0, 0.0)
bpy.context.view_layer.objects.active = arm
bpy.context.view_layer.objects.active = arm
arm.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
eb = arm_data.edit_bones

BONES = [
    ("Root", "root_head", "root_tail", None, False, False),
    ("Hips", "hips_head", "hips_tail", "Root", False, True),
    ("Spine", "spine_head", "spine_tail", "Hips", True, True),
    ("Neck", "neck_head", "neck_tail", "Spine", False, True),
    ("Head", "head_head", "head_tail", "Neck", True, True),
    ("Tail", "tail_head", "tail_tail", "Hips", False, True),
]
for nome in ["FL", "FR", "HL", "HR"]:
    parent_upper = "Spine" if nome.startswith("F") else "Hips"
    BONES += [
        ("UpperLeg" + nome, nome + "_hip", nome + "_knee", parent_upper, False, True),
        ("LowerLeg" + nome, nome + "_knee", nome + "_fetlock", "UpperLeg" + nome, True, True),
        ("Hoof" + nome, nome + "_fetlock", nome + "_toe", "LowerLeg" + nome, True, True),
    ]

created = {}
for bname, hkey, tkey, parent, conn, deform in BONES:
    b = eb.new(bname)
    b.head = Vector(J[hkey])
    b.tail = Vector(J[tkey])
    if (b.tail - b.head).length < 1e-4:
        b.tail = b.head + Vector((0.0, 0.02, 0.0))
    b.use_deform = deform
    created[bname] = b
for bname, hkey, tkey, parent, conn, deform in BONES:
    if parent:
        created[bname].parent = created[parent]
        created[bname].use_connect = conn
bpy.ops.object.mode_set(mode="OBJECT")

# ---- pesi analitici
for vg in list(obj.vertex_groups):
    obj.vertex_groups.remove(vg)
groups = {}
for bname, _, _, _, _, deform in BONES:
    if deform:
        groups[bname] = obj.vertex_groups.new(name=bname)

leg_axes = {}
for nome in ["FL", "FR", "HL", "HR"]:
    leg_axes[nome] = (J[nome + "_hip"][0], J[nome + "_hip"][1])
leg_radius = cfg["leg_r"] * L
blend_knee = 0.07 * z_shoulder
blend_fet = 0.06 * z_shoulder
blend_body = 0.12 * body_thick
antler_z = body_top + 0.06 * (z1 - body_top)

for vi, v in enumerate(verts):
    x, y, z = v.x - cx, v.y, v.z
    # --- corpo (catena Hips -> Spine -> Neck -> Head)
    a_hs = smooth(body_cy - 0.16 * L, body_cy + 0.16 * L, y)
    w_hips = 1.0 - a_hs
    w_spine = a_hs
    a_n = smooth(front_y - 0.10 * L, front_y + 0.06 * L, y)
    w_neck = w_spine * a_n
    w_spine *= (1.0 - a_n)
    a_h = smooth(head_start - 0.08 * L, head_start + 0.08 * L, y)
    w_head = w_neck * a_h
    w_neck *= (1.0 - a_h)
    # corna / antenne / sommita' della testa -> Head
    if z > antler_z and y > front_y + 0.02 * L:
        tot = w_head + w_neck + w_spine + w_hips
        if tot > 0:
            w_head, w_neck, w_spine, w_hips = 1.0, 0.0, 0.0, 0.0
    # coda
    a_tail = 1.0 - smooth(tail_start - 0.04 * L, tail_start + 0.04 * L, y)
    if z > 0.18 * H:
        w_tail = w_hips * a_tail
        w_hips *= (1.0 - a_tail)
    else:
        w_tail = 0.0
    body_w = {"Hips": w_hips, "Spine": w_spine, "Neck": w_neck, "Head": w_head, "Tail": w_tail}

    # --- zampe: influenza ellittica (piu' lunga in y vicino allo zoccolo,
    # per includere tutto il piede/zoccolo quando la zampa si flette)
    z_top_fade = 1.0 - smooth(z_shoulder - blend_body, z_shoulder + blend_body, z)
    basso = 1.0 - smooth(z_knee, z_shoulder, z)
    ry_leg = 1.15 * leg_radius * (1.0 - basso) + 0.105 * L * basso
    rx_leg = max(leg_radius, 0.001)
    best_leg = None
    best_w = 0.0
    for nome in ["FL", "FR", "HL", "HR"]:
        lx, ly = leg_axes[nome]
        dn = math.sqrt(((x - lx) / rx_leg) ** 2 + ((y - ly) / ry_leg) ** 2)
        w_in = (1.0 - smooth(0.55, 1.15, dn)) * z_top_fade
        if w_in > best_w:
            best_w = w_in
            best_leg = nome
    weights = dict(body_w)
    if best_leg is not None and best_w > 0.001:
        leg = best_leg
        # catena zampa: Upper -> Lower -> Hoof
        w_lower_frac = 1.0 - smooth(z_knee - blend_knee, z_knee + blend_knee, z)
        w_hoof_frac = 1.0 - smooth(z_fetlock - blend_fet, z_fetlock + blend_fet, z)
        w_upper = 1.0 - w_lower_frac
        w_lower = w_lower_frac * (1.0 - w_hoof_frac)
        w_hoof = w_lower_frac * w_hoof_frac
        for k in list(body_w.keys()):
            weights[k] = body_w[k] * (1.0 - best_w)
        weights["UpperLeg" + leg] = weights.get("UpperLeg" + leg, 0.0) + w_upper * best_w
        weights["LowerLeg" + leg] = weights.get("LowerLeg" + leg, 0.0) + w_lower * best_w
        weights["Hoof" + leg] = weights.get("Hoof" + leg, 0.0) + w_hoof * best_w

    tot = sum(weights.values())
    if tot <= 1e-7:
        weights = {"Hips": 1.0}
        tot = 1.0
    for bname, w in weights.items():
        if w > 0.0005 and bname in groups:
            groups[bname].add([vi], w / tot, "REPLACE")

mod = obj.modifiers.new("Armature", "ARMATURE")
mod.object = arm
obj.parent = arm
obj.matrix_parent_inverse = arm.matrix_world.inverted()

# --- report
report = {
    "specie": specie,
    "input": os.path.basename(SRC),
    "output": os.path.basename(OUT),
    "dimensioni_m": {"W": round(W, 3), "L": round(L, 3), "H": round(H, 3)},
    "dorso_braccio": [round(body_bottom, 3), round(body_top, 3)],
    "z_shoulder": round(z_shoulder, 3),
    "ossa": [b.name for b in arm.data.bones],
    "giunti": {k: [round(c, 3) for c in v] for k, v in J.items()},
    "legs": {k: [round(v["x"], 3), round(v["y"], 3)] for k, v in legs.items()},
}
log("creato rig:", json.dumps({"ossa": len(report["ossa"]), "z_shoulder": report["z_shoulder"], "head_start": round(head_start, 3)}))

bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    export_yup=True,
    export_apply=False,
    export_animations=False,
    use_selection=False,
)
report["byte"] = os.path.getsize(OUT)
print("QUAD_RIG_JSON:" + json.dumps(report))
log("scritto", OUT, os.path.getsize(OUT), "byte")
