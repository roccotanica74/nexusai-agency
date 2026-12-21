"""crea_oggetti_extra.py - genera oggetti di scena e missione procedurali
stilizzati per HistoriaKids (bersaglio, ciotola offerta, fascio di grano,
fuso con lana, bronzetto nuragico). Materiali PBR a colore uniforme, Y-up,
metri, origine alla base. Non sono repliche di reperti documentati.

Uso:
  blender -b -P crea_oggetti_extra.py -- <cartella_output>
"""
import bpy
import sys
import os
import math
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUTDIR = argv[0] if argv else "/work/assets/props_extra"
os.makedirs(OUTDIR, exist_ok=True)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def material(name, color, metallic=0.0, roughness=0.7):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*color, 1.0)
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return m


def add_cylinder(name, radius, depth, loc, rot=(0, 0, 0), mat=None, vertices=24, radius_top=None):
    if radius_top is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc, rotation=rot)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=radius_top, depth=depth, location=loc, rotation=rot)
    o = bpy.context.object
    o.name = name
    if mat:
        o.data.materials.append(mat)
    return o


def add_sphere(name, radius, loc, mat=None, segments=20, rings=12, scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, radius=radius, location=loc)
    o = bpy.context.object
    o.name = name
    o.scale = scale
    if mat:
        o.data.materials.append(mat)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return o


def add_torus(name, major, minor, loc, rot=(0, 0, 0), mat=None):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, location=loc, rotation=rot, major_segments=24, minor_segments=8)
    o = bpy.context.object
    o.name = name
    if mat:
        o.data.materials.append(mat)
    return o


def add_box(name, size, loc, rot=(0, 0, 0), mat=None):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    o = bpy.context.object
    o.name = name
    o.scale = size
    if mat:
        o.data.materials.append(mat)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return o


def join_all(name):
    objs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    obj.name = name
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    # base a z=0, centro xy
    xs = [v.co.x for v in obj.data.vertices]
    ys = [v.co.y for v in obj.data.vertices]
    zs = [v.co.z for v in obj.data.vertices]
    cx = (min(xs) + max(xs)) / 2.0
    cy = (min(ys) + max(ys)) / 2.0
    zmin = min(zs)
    obj.data.transform(Matrix.Translation(Vector((-cx, -cy, -zmin))))
    obj.data.update()
    return obj


def export(name, obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    path = os.path.join(OUTDIR, name + ".glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_yup=True, export_apply=True, export_animations=False)
    print("PROP_GLB", name, os.path.getsize(path))


# ---------------------------------------------------------------- bersaglio
reset()
legno = material("Legno", (0.40, 0.25, 0.13), 0.0, 0.85)
paglia = material("Paglia", (0.76, 0.64, 0.36), 0.0, 0.95)
rosso = material("Rosso", (0.62, 0.12, 0.08), 0.0, 0.8)
bianco = material("Bianco", (0.88, 0.84, 0.72), 0.0, 0.85)
oro = material("Oro", (0.85, 0.62, 0.18), 0.3, 0.55)
# disco di paglia verticale (asse Y)
add_cylinder("Disco", 0.46, 0.11, (0.0, 0.0, 1.32), rot=(math.pi / 2, 0, 0), mat=paglia, vertices=32)
for lato in (-1, 1):
    y = lato * 0.058
    add_cylinder("FasciaBianca", 0.43, 0.012, (0.0, y, 1.32), rot=(math.pi / 2, 0, 0), mat=bianco, vertices=32)
    add_cylinder("AnelloRosso", 0.35, 0.016, (0.0, y + lato * 0.004, 1.32), rot=(math.pi / 2, 0, 0), mat=rosso, vertices=32)
    add_cylinder("AnelloBianco", 0.24, 0.018, (0.0, y + lato * 0.006, 1.32), rot=(math.pi / 2, 0, 0), mat=bianco, vertices=32)
    add_cylinder("CentroRosso", 0.12, 0.020, (0.0, y + lato * 0.008, 1.32), rot=(math.pi / 2, 0, 0), mat=rosso, vertices=24)
    add_cylinder("CentroOro", 0.045, 0.022, (0.0, y + lato * 0.010, 1.32), rot=(math.pi / 2, 0, 0), mat=oro, vertices=16)
# palo e treppiede
add_cylinder("Palo", 0.035, 1.35, (0.0, 0.0, 0.68), mat=legno, vertices=12)
for i in range(3):
    a = i * 2.0 * math.pi / 3.0 + 0.4
    bx, by = math.cos(a) * 0.46, math.sin(a) * 0.46
    # gamba inclinata dal basso verso il palo a quota 0.85
    mid = Vector((bx * 0.5, by * 0.5, 0.48))
    dx, dy, dz = -bx, -by, 0.82
    lung = math.sqrt(dx * dx + dy * dy + dz * dz)
    rot_x = math.atan2(math.sqrt(dx * dx + dy * dy), dz)
    rot_z = math.atan2(dy, dx) + math.pi / 2.0
    add_cylinder("Gamba", 0.028, lung, (mid.x, mid.y, mid.z), rot=(rot_x, 0, rot_z), mat=legno, vertices=10)
add_torus("Puntale", 0.048, 0.014, (0.0, 0.0, 1.34), rot=(math.pi / 2, 0, 0), mat=legno)
export("Bersaglio_v01", join_all("Bersaglio"))

# ---------------------------------------------------------------- ciotola offerta
reset()
bronzo = material("Bronzo", (0.58, 0.36, 0.15), 0.75, 0.38)
bronzo_scuro = material("Bronzo scuro", (0.30, 0.20, 0.10), 0.70, 0.45)
add_cylinder("Piede", 0.045, 0.025, (0.0, 0.0, 0.0125), mat=bronzo_scuro)
add_cylinder("Fusto", 0.025, 0.05, (0.0, 0.0, 0.05), mat=bronzo)
add_cylinder("CoppaEsterna", 0.055, 0.055, (0.0, 0.0, 0.105), mat=bronzo, radius_top=0.155)
add_cylinder("CoppaInterna", 0.135, 0.020, (0.0, 0.0, 0.130), mat=bronzo_scuro, radius_top=0.145)
add_torus("Bordo", 0.148, 0.009, (0.0, 0.0, 0.131), mat=bronzo)
export("Ciotola_offerta_v01", join_all("CiotolaOfferta"))

# ---------------------------------------------------------------- fascio di grano
reset()
grano = material("Grano", (0.80, 0.65, 0.28), 0.0, 0.9)
grano_scuro = material("Grano scuro", (0.62, 0.45, 0.16), 0.0, 0.9)
corda_m = material("Corda", (0.50, 0.34, 0.18), 0.0, 0.9)
for i in range(14):
    a = i * 0.77
    r = 0.045
    bx, by = math.cos(a) * r, math.sin(a) * r
    tilt_x = math.sin(a) * 0.12
    tilt_y = math.cos(a) * 0.12
    add_cylinder("Stelo", 0.007, 0.48 + (i % 3) * 0.035, (bx, by, 0.25), rot=(tilt_x, tilt_y, 0), mat=grano, vertices=6)
    # spiga in cima
    topx = bx + tilt_y * 0.50
    topy = by - tilt_x * 0.50
    add_sphere("Spiga", 0.018, (topx, topy, 0.51 + (i % 3) * 0.03), mat=grano_scuro if i % 2 else grano, segments=8, rings=6, scale=(1.0, 1.0, 2.0))
add_cylinder("Legatura", 0.062, 0.045, (0.0, 0.0, 0.22), mat=corda_m, vertices=16)
export("Fascio_grano_v01", join_all("FascioGrano"))

# ---------------------------------------------------------------- fuso con lana
reset()
legno_f = material("Legno chiaro", (0.62, 0.45, 0.25), 0.0, 0.85)
lana = material("Lana", (0.90, 0.86, 0.76), 0.0, 0.95)
add_cylinder("FustoFuso", 0.008, 0.30, (0.0, 0.0, 0.15), mat=legno_f, vertices=10)
add_cylinder("Volano", 0.055, 0.018, (0.0, 0.0, 0.045), mat=legno_f, vertices=24)
add_sphere("Gomitolo", 0.065, (0.09, 0.0, 0.065), mat=lana, segments=16, rings=10, scale=(1.0, 0.95, 0.95))
add_cylinder("Filato", 0.004, 0.18, (0.045, 0.0, 0.12), rot=(0, 0.5, 0), mat=lana, vertices=6)
export("Fuso_lana_v01", join_all("FusoLana"))

# ---------------------------------------------------------------- bronzetto nuragico stilizzato
reset()
patina = material("Bronzo nuragico", (0.36, 0.43, 0.28), 0.70, 0.42)
patina_scura = material("Bronzo scuro", (0.20, 0.24, 0.16), 0.65, 0.50)
add_cylinder("Base", 0.045, 0.012, (0.0, 0.0, 0.006), mat=patina_scura)
add_cylinder("Gambe", 0.028, 0.070, (0.0, 0.0, 0.047), mat=patina, radius_top=0.032)
add_cylinder("Tunica", 0.032, 0.090, (0.0, 0.0, 0.125), mat=patina, radius_top=0.026)
add_sphere("Testa", 0.026, (0.0, 0.0, 0.188), mat=patina, segments=14, rings=10)
add_cylinder("BraccioDx", 0.010, 0.080, (0.050, 0.0, 0.150), rot=(0, 0.55, 0), mat=patina, vertices=8)
add_cylinder("BraccioSx", 0.010, 0.080, (-0.050, 0.0, 0.150), rot=(0, -0.55, 0), mat=patina, vertices=8)
add_cylinder("Scudo", 0.032, 0.008, (0.080, 0.0, 0.158), rot=(0, math.pi / 2, 0), mat=patina_scura, vertices=16)
add_cylinder("Bastone", 0.007, 0.200, (-0.080, 0.0, 0.120), mat=patina_scura, vertices=8)
add_cylinder("Copricapo", 0.030, 0.020, (0.0, 0.0, 0.220), mat=patina_scura, radius_top=0.010)
export("Bronzetto_v01", join_all("Bronzetto"))
