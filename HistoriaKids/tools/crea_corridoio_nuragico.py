"""crea_corridoio_nuragico.py - corridoio in pietra per i nuraghi complessi.

Ricostruzione dalle immagini di riferimento in Desktop/nuraghe (corridoio di
pietra del nuraghe Santu Antine / corridoio nuragico): passaggio stretto con
grandi conci arrotondati, volta a ogiva a corbelle, pavimento in terra battuta
e portali in pietra alle due estremita'.

Coordinate locali: pavimento a y=0.05, corridoio lungo Z (glTF/Godot) da
-L/2 a +L/2 (in Blender lungo Y, simmetrico), ingresso a -Z, uscita a +Z.

Uso:
  blender -b -P crea_corridoio_nuragico.py -- out.glb
"""
import bpy
import bmesh
import math
import random
import os
import sys
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 1:
    raise SystemExit("uso: blender -b -P crea_corridoio_nuragico.py -- out.glb")
OUT = argv[0]

TAU = math.pi * 2.0
L = 5.0
HALF_W = 0.72
FLOOR_TOP = 0.05
MATS = ["PietraA", "PietraB", "PietraC", "PietraD", "Terra", "MuroScuro"]


class Builder:
    def __init__(self, tile=1.35, seed=101):
        self.bm = bmesh.new()
        self.uv = self.bm.loops.layers.uv.new("UVMap")
        self.rng = random.Random(seed)
        self.tile = tile

    def add_box(self, dims, center, matidx, bevel=0.07, jitter=0.014, segs=2, rot=None):
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts:
            v.co.x *= dims[0]
            v.co.y *= dims[1]
            v.co.z *= dims[2]
        off = min(bevel, min(dims) * 0.38)
        try:
            bmesh.ops.bevel(bm, geom=list(bm.edges), offset=off, offset_type='OFFSET',
                            segments=segs, profile=0.5, affect='EDGES')
        except Exception:
            pass
        if jitter > 0.0:
            for v in bm.verts:
                v.co.x += self.rng.uniform(-jitter, jitter)
                v.co.y += self.rng.uniform(-jitter, jitter)
                v.co.z += self.rng.uniform(-jitter, jitter)
        bm.normal_update()
        uoff = (self.rng.uniform(0, 1), self.rng.uniform(0, 1))
        face_uvs = {}
        for f in bm.faces:
            n = f.normal
            ax = max(range(3), key=lambda i: abs(n[i]))
            uvs = []
            for l in f.loops:
                c = l.vert.co
                if ax == 0:
                    p = (c.y, c.z)
                elif ax == 1:
                    p = (c.x, c.z)
                else:
                    p = (c.x, c.y)
                uvs.append((p[0] / self.tile + uoff[0], p[1] / self.tile + uoff[1]))
            face_uvs[f.index] = uvs
        M = Matrix.Translation(Vector(center))
        if rot is not None:
            M = M @ rot
        bm.transform(M)
        bm.verts.index_update()
        vmap = {}
        for v in bm.verts:
            vmap[v.index] = self.bm.verts.new(v.co)
        for f in bm.faces:
            try:
                nf = self.bm.faces.new([vmap[v.index] for v in f.verts])
            except ValueError:
                continue
            nf.material_index = matidx
            nf.smooth = True
            for l, uv in zip(nf.loops, face_uvs[f.index]):
                l[self.uv].uv = uv
        bm.free()

    def add_plain_box(self, dims, center, matidx):
        self.add_box(dims, center, matidx, bevel=0.0, jitter=0.0, segs=1, rot=None)

    def to_object(self, name, materials):
        me = bpy.data.meshes.new(name)
        self.bm.normal_update()
        self.bm.to_mesh(me)
        self.bm.free()
        obj = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(obj)
        for m in materials:
            me.materials.append(m)
        return obj


def crea_materiali():
    colors = {
        "PietraA": (0.72, 0.66, 0.57, 1.0),
        "PietraB": (0.65, 0.56, 0.45, 1.0),
        "PietraC": (0.57, 0.51, 0.43, 1.0),
        "PietraD": (0.45, 0.39, 0.32, 1.0),
        "Terra": (0.60, 0.47, 0.33, 1.0),
        "MuroScuro": (0.10, 0.08, 0.06, 1.0),
    }
    mats = {}
    for name, col in colors.items():
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        bsdf = m.node_tree.nodes.get("Principled BSDF")
        bsdf.inputs["Base Color"].default_value = col
        bsdf.inputs["Roughness"].default_value = 0.95
        mats[name] = m
    return mats


def pick_mat(rng):
    r = rng.random()
    if r < 0.34:
        return 0
    if r < 0.62:
        return 1
    if r < 0.86:
        return 2
    return 3


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mats = crea_materiali()
    rng = random.Random(6617)
    B = Builder(tile=1.35, seed=4411)
    Bpav = Builder(tile=2.2, seed=5511)
    Bscur = Builder(tile=2.0, seed=6611)

    # pavimento in terra battuta (leggermente irregolare) e soglie
    Bpav.add_box((1.86, L + 0.35, 0.14), (0.0, 0.0, FLOOR_TOP - 0.07), 4,
                 bevel=0.02, jitter=0.004, segs=1)

    # pareti verticali a conci arrotondati
    bounds = [0.0, 0.34, 0.67, 1.00, 1.33, 1.66]
    for side in (-1.0, 1.0):
        for ci in range(len(bounds) - 1):
            z0 = bounds[ci]
            z1 = bounds[ci + 1]
            h = z1 - z0
            y_start = -(L * 0.5 + 0.28)
            y_len = L + 0.56
            n = 7
            bl = y_len / float(n)
            for j in range(n):
                yc = y_start + (j + 0.5) * bl
                protr = rng.uniform(0.0, 0.035)
                dims = (0.48, bl * 1.04, h * 1.06)
                cx = side * (HALF_W + 0.24 - protr)
                B.add_box(dims, (cx + rng.uniform(-0.008, 0.008), yc + rng.uniform(-0.012, 0.012),
                                 (z0 + z1) * 0.5 + rng.uniform(-0.008, 0.008)),
                          pick_mat(rng), bevel=rng.uniform(0.065, 0.085), jitter=0.016, segs=2)

    # volta a ogiva a corbelle (corsi che si restringono verso l'alto)
    courses = [(1.65, 1.96, 0.66, 0.42),
               (1.94, 2.22, 0.42, 0.42),
               (2.20, 2.46, 0.16, 0.46)]
    for (z0, z1, inner, thick) in courses:
        h = z1 - z0
        y_start = -(L * 0.5 + 0.26)
        y_len = L + 0.52
        n = 7
        bl = y_len / float(n)
        for side in (-1.0, 1.0):
            for j in range(n):
                yc = y_start + (j + 0.5) * bl
                protr = rng.uniform(0.0, 0.04)
                cx = side * (inner + thick * 0.5 - protr)
                B.add_box((thick, bl * 1.05, h * 1.08),
                          (cx + rng.uniform(-0.01, 0.01), yc + rng.uniform(-0.012, 0.012),
                           (z0 + z1) * 0.5 + rng.uniform(-0.01, 0.01)),
                          pick_mat(rng), bevel=rng.uniform(0.07, 0.09), jitter=0.016, segs=2)
    # conci di chiusura in sommita' della volta
    y_start = -(L * 0.5 + 0.26)
    y_len = L + 0.52
    n = 7
    bl = y_len / float(n)
    for j in range(n):
        yc = y_start + (j + 0.5) * bl
        B.add_box((1.30, bl * 1.05, 0.28),
                  (rng.uniform(-0.02, 0.02), yc, 2.52 + rng.uniform(-0.01, 0.01)),
                  pick_mat(rng), bevel=0.075, jitter=0.014, segs=2)

    # portali in pietra alle due estremita' (luce 1.06 x 1.73)
    for ye in (-(L * 0.5 - 0.12), (L * 0.5 - 0.12)):
        for side in (-1.0, 1.0):
            for zc in (0.22, 0.65, 1.08, 1.51):
                B.add_box((0.58 + rng.uniform(-0.02, 0.02), 0.50, 0.45),
                          (side * 0.82, ye + rng.uniform(-0.015, 0.015), zc),
                          pick_mat(rng), bevel=0.07, jitter=0.012, segs=2)
            # lastra di tenuta dietro il telaio
            B.add_box((0.98, 0.16, 2.30), (side * 1.00, ye, 1.15), 2,
                      bevel=0.025, jitter=0.004, segs=1)
        B.add_box((2.20, 0.60, 0.36), (0.0, ye, 1.91), 1, bevel=0.085, jitter=0.012, segs=2)
        B.add_box((1.74, 0.50, 0.56), (0.0, ye, 2.36), 2, bevel=0.07, jitter=0.012, segs=2)

    obj_pietre = B.to_object("Pietre", [mats[n] for n in MATS])
    obj_pav = Bpav.to_object("Pavimento", [mats[n] for n in MATS])

    # guscio scuro esterno
    zc = 1.32
    for side in (-1.0, 1.0):
        Bscur.add_plain_box((0.14, L + 0.9, 3.0), (side * 1.27, 0.0, zc), 0)
    Bscur.add_plain_box((2.7, L + 0.9, 0.12), (0.0, 0.0, 2.80), 0)
    Bscur.add_plain_box((2.7, L + 0.9, 0.12), (0.0, 0.0, -0.15), 0)
    for ye in (-(L * 0.5 + 0.36), (L * 0.5 + 0.36)):
        for side in (-1.0, 1.0):
            Bscur.add_plain_box((0.80, 0.12, 3.0), (side * 0.98, ye, zc), 0)
        Bscur.add_plain_box((1.30, 0.12, 0.95), (0.0, ye, 2.38), 0)
    obj_scur = Bscur.to_object("GuscioScuro", [mats[n] for n in MATS])

    tot_v = sum(len(o.data.vertices) for o in (obj_pietre, obj_pav, obj_scur))
    tot_f = sum(len(o.data.polygons) for o in (obj_pietre, obj_pav, obj_scur))
    print("[corridoio] vertici", tot_v, "facce", tot_f)
    os.makedirs(os.path.dirname(os.path.abspath(OUT)), exist_ok=True)
    for o in bpy.context.scene.objects:
        o.select_set(False)
    for o in (obj_pietre, obj_pav, obj_scur):
        o.select_set(True)
    bpy.context.view_layer.objects.active = obj_pietre
    bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", use_selection=True,
                              export_yup=True, export_apply=False, export_animations=False,
                              export_materials="EXPORT", export_texcoords=True, export_normals=True)
    print("[corridoio] esportato", OUT, os.path.getsize(OUT), "byte")


main()
