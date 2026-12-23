"""crea_nuraghe_interno.py - nuraghe monotorre visitabile: camera, scala e terrazza.

Ricostruzione fedele alle immagini di riferimento in Desktop/nuraghe:
- camera circolare a tholos (grandi conci arrotondati, pavimento a lastre);
- porta bassa con architrave monolitico e finestrino soprastante;
- due nicchie laterali con panca in pietra;
- scala in pietra che sale dalla camera alla sommita' (senza corridoi);
- terrazza sommitale lastricata con parapetto in pietra, merli e porta della scala.

Coordinate: origine al centro del pavimento della camera, +Z glTF/Godot = porta.
In Blender il fronte e' -Y; la scala sale verso +Y (che diventa -Z in Godot).
La terrazza e' esportata in un secondo GLB con origine al centro del pavimento.

Uso:
  blender -b -P crea_nuraghe_interno.py -- interno.glb terrazza.glb [qa_dir] [tex_dir]
"""
import bpy
import bmesh
import math
import random
import os
import sys
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 3:
    raise SystemExit("uso: blender -b -P crea_nuraghe_interno.py -- interno.glb terrazza.glb terrazza_grande.glb [qa_dir] [tex_dir]")
OUT = argv[0]
OUT_TERR = argv[1]
OUT_TERR_GRANDE = argv[2]
QA = argv[3] if len(argv) > 3 else ""
TEXDIR = argv[4] if len(argv) > 4 else "/work/godot/assets/textures"

TAU = math.pi * 2.0

# ------------------------------------------------------------------ proporzioni camera
R_FLOOR = 2.85
Y_SPRING = 2.20
R_SPRING = 2.74
Y_APEX = 5.18
DOOR_HALF = 1.10
NICHE_HALF = 0.98
NICHE_PHI = math.radians(58.0)
WIN_HALF = 0.36
R_DOOR = 2.795
MATS_PIETRA = ["PietraA", "PietraB", "PietraC", "PietraD"]
ALL_MATS = ["PietraA", "PietraB", "PietraC", "PietraD", "Terra", "MuroScuro"]

# ------------------------------------------------------------------ proporzioni scala (senza corridoi)
STAIR_HALF_W = 0.55
STAIR_OPEN_TOP = 2.20
STAIR_S0 = 3.25            # primo gradino oltre lo spessore della parete della camera
STAIR_RISE = 0.19
STAIR_TREAD = 0.30
STAIR_N = 25
STAIR_H = STAIR_RISE * STAIR_N          # 4.75 m
STAIR_S_END = STAIR_S0 + STAIR_TREAD * STAIR_N  # 10.05 m
STAIR_S_BACK = STAIR_S_END + 1.15       # fondo pianerottolo 11.20 m
STAIR_WALL_TOP = STAIR_H + 2.15         # 6.90 m
STAIR_SLIT_Y0 = 4.40
STAIR_SLIT_Y1 = 4.62
STAIR_SLIT_Z0 = 1.65
STAIR_SLIT_Z1 = 2.25

# ------------------------------------------------------------------ proporzioni terrazza
TERR_R = 3.95
TERR_PARA_R = 3.72
TERR_PARA_DEPTH = 0.44
TERR_OPEN_HALF = 0.56
TERR_PORTAL_H = 1.82


def R_in(y: float) -> float:
    if y <= Y_SPRING:
        return R_FLOOR - (R_FLOOR - R_SPRING) * (y / Y_SPRING)
    t = min(1.0, max(0.0, (y - Y_SPRING) / (Y_APEX - Y_SPRING)))
    return R_SPRING * (math.cos(t * math.pi * 0.5) ** 0.80)


def wrap_angle(a: float) -> float:
    return (a + math.pi) % TAU - math.pi


# ------------------------------------------------------------------ costruttore mesh
class Builder:
    def __init__(self, tile: float = 1.35, seed: int = 4217):
        self.bm = bmesh.new()
        self.uv = self.bm.loops.layers.uv.new("UVMap")
        self.rng = random.Random(seed)
        self.tile = tile

    def _copy(self, bm, matidx, face_uvs, matrix, smooth=True):
        bm.transform(matrix)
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
            nf.smooth = smooth
            for l, uv in zip(nf.loops, face_uvs[f.index]):
                l[self.uv].uv = uv

    def add_box(self, dims, matrix, matidx, bevel=0.065, jitter=0.012,
                segs=2, smooth=True, uv_off=None, tile=None):
        dx, dy, dz = dims
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts:
            v.co.x *= dx
            v.co.y *= dy
            v.co.z *= dz
        off = min(bevel, min(dx, dy, dz) * 0.38)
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
        tile = tile if tile is not None else self.tile
        uoff = uv_off if uv_off is not None else (self.rng.uniform(0.0, 1.0), self.rng.uniform(0.0, 1.0))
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
                uvs.append((p[0] / tile + uoff[0], p[1] / tile + uoff[1]))
            face_uvs[f.index] = uvs
        self._copy(bm, matidx, face_uvs, matrix, smooth)
        bm.free()

    def add_blob(self, center, scale, matidx, jitter=0.018, seeds=(16, 10),
                 rot_z=0.0, flat_uv=1.0):
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=seeds[0], v_segments=seeds[1], radius=1.0)
        for v in bm.verts:
            k = 1.0 + self.rng.uniform(-jitter, jitter) * 2.0
            v.co.x *= scale[0] * k
            v.co.y *= scale[1] * k
            v.co.z *= scale[2] * k
        if abs(rot_z) > 1e-6:
            bmesh.ops.rotate(bm, cent=(0.0, 0.0, 0.0), matrix=Matrix.Rotation(rot_z, 3, 'Z'),
                             verts=bm.verts)
        bm.normal_update()
        uoff = (self.rng.uniform(0.0, 1.0), self.rng.uniform(0.0, 1.0))
        face_uvs = {}
        for f in bm.faces:
            uvs = []
            for l in f.loops:
                c = l.vert.co
                if flat_uv > 1.0:
                    # proiezione dall'alto per lastre piane
                    uvs.append((c.x / flat_uv + uoff[0], c.y / flat_uv + uoff[1]))
                else:
                    lon = math.atan2(c.y, c.x)
                    lat = math.acos(max(-1.0, min(1.0, c.z / max(1e-4, scale[2]))))
                    uvs.append((lon / TAU * 1.4 + uoff[0], lat / math.pi * 0.8 + uoff[1]))
            face_uvs[f.index] = uvs
        M = Matrix.Translation(Vector(center))
        self._copy(bm, matidx, face_uvs, M, True)
        bm.free()

    def add_disk(self, center, radius, matidx, y_bottom=0.0, y_top=0.02, segs=48, tile=2.3):
        bm = bmesh.new()
        uv = bm.loops.layers.uv.new("UVMap")
        top = []
        bot = []
        for i in range(segs):
            a = TAU * float(i) / float(segs)
            x = center[0] + math.cos(a) * radius
            y = center[1] + math.sin(a) * radius
            top.append(bm.verts.new((x, y, center[2] + y_top)))
            bot.append(bm.verts.new((x, y, center[2] + y_bottom)))
        ct = bm.verts.new((center[0], center[1], center[2] + y_top))
        cb = bm.verts.new((center[0], center[1], center[2] + y_bottom))
        for i in range(segs):
            i1 = (i + 1) % segs
            f1 = bm.faces.new([ct, top[i], top[i1]])
            f1.material_index = matidx
            for l in f1.loops:
                l[uv].uv = (l.vert.co.x / tile, l.vert.co.y / tile)
            f2 = bm.faces.new([cb, bot[i1], bot[i]])
            f2.material_index = matidx
            for l in f2.loops:
                l[uv].uv = (l.vert.co.x / tile, l.vert.co.y / tile)
            f3 = bm.faces.new([bot[i], bot[i1], top[i1], top[i]])
            f3.material_index = matidx
            for l in f3.loops:
                l[uv].uv = (l.vert.co.x / tile, l.vert.co.y / tile)
        bm.normal_update()
        face_uvs = {}
        for f in bm.faces:
            face_uvs[f.index] = [tuple(l[uv].uv) for l in f.loops]
        self._copy(bm, matidx, face_uvs, Matrix.Identity(4), True)
        bm.free()

    def add_plain_box(self, dims, center, matidx, rot_z=0.0):
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts:
            v.co.x *= dims[0]
            v.co.y *= dims[1]
            v.co.z *= dims[2]
        bm.normal_update()
        face_uvs = {f.index: [(0.0, 0.0)] * len(f.loops) for f in bm.faces}
        M = Matrix.Translation(Vector(center)) @ Matrix.Rotation(rot_z, 4, 'Z')
        self._copy(bm, matidx, face_uvs, M, False)
        bm.free()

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


def tangent_matrix(phi, yc, Rbase, offset_t=0.0, protrude=0.0, depth=0.6, tilt=False):
    er = Vector((math.sin(phi), -math.cos(phi), 0.0))
    et = Vector((math.cos(phi), math.sin(phi), 0.0))
    up = Vector((0.0, 0.0, 1.0))
    if tilt:
        dR = (R_in(yc + 0.05) - R_in(yc - 0.05)) / 0.10
        n = Vector((er.x, er.y, -dR)).normalized()
        up_t = n.cross(et).normalized()
    else:
        n = er
        up_t = up
    center = er * Rbase + up * yc + et * offset_t + n * (depth * 0.5 - protrude)
    return Matrix((
        (et.x, up_t.x, n.x, center.x),
        (et.y, up_t.y, n.y, center.y),
        (et.z, up_t.z, n.z, center.z),
        (0.0, 0.0, 0.0, 1.0),
    ))


def pick_mat(rng):
    r = rng.random()
    if r < 0.34:
        return 0
    if r < 0.62:
        return 1
    if r < 0.86:
        return 2
    return 3


# ------------------------------------------------------------------ materiali (placeholder per export)
def crea_materiali_export():
    colors = {
        "PietraA": (0.72, 0.66, 0.57, 1.0),
        "PietraB": (0.65, 0.56, 0.45, 1.0),
        "PietraC": (0.57, 0.51, 0.43, 1.0),
        "PietraD": (0.45, 0.39, 0.32, 1.0),
        "Terra": (0.34, 0.27, 0.20, 1.0),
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


# ================================================================== CAMERA A THOLOS
def intervalli_liberi(y0, y1, Rc):
    bloccati = []
    if y0 < Y_SPRING - 1e-4:
        wd = math.asin(min(0.999, DOOR_HALF / Rc))
        bloccati.append((-wd, wd))
        ws = math.asin(min(0.999, 1.10 / Rc))
        bloccati.append((math.pi - ws, math.pi + ws))
        wn = math.asin(min(0.999, NICHE_HALF / Rc))
        bloccati.append((NICHE_PHI - wn, NICHE_PHI + wn))
        bloccati.append((-NICHE_PHI - wn, -NICHE_PHI + wn))
    if y0 >= 2.50 - 1e-4 and y1 <= 3.40 + 1e-4:
        ww = math.asin(min(0.999, WIN_HALF / Rc))
        bloccati.append((-ww, ww))
    if not bloccati:
        return [(0.0, TAU)]
    pezzi = []
    for a, b in bloccati:
        a = a % TAU
        b = b % TAU
        if a <= b:
            pezzi.append((a, b))
        else:
            pezzi.append((a, TAU))
            pezzi.append((0.0, b))
    pezzi.sort()
    uniti = []
    for a, b in pezzi:
        if uniti and a <= uniti[-1][1] + 1e-5:
            uniti[-1] = (uniti[-1][0], max(uniti[-1][1], b))
        else:
            uniti.append((a, b))
    liberi = []
    cur = 0.0
    for a, b in uniti:
        if a > cur + 1e-4:
            liberi.append((cur, a))
        cur = max(cur, b)
    if cur < TAU - 1e-4:
        liberi.append((cur, TAU))
    return liberi


def costruisci_muratura(B, rng):
    bounds = [0.0, 0.35, 0.66, 0.97, 1.28, 1.59, 1.90, 2.20,
              2.50, 2.80, 3.10, 3.40, 3.70, 3.98, 4.24, 4.48, 4.70, 4.90, 5.07]
    n_blocchi = 0
    for ci in range(len(bounds) - 1):
        y0 = bounds[ci]
        y1 = bounds[ci + 1]
        h = y1 - y0
        yc = (y0 + y1) * 0.5
        Rc = R_in(yc)
        target_w = 0.82 if y0 < 2.50 else 0.74
        for (fa, fb) in intervalli_liberi(y0, y1, Rc):
            arco = (fb - fa) * Rc
            if arco < 0.16:
                continue
            N = max(1, int(round(arco / target_w)))
            slot = (fb - fa) / float(N)
            for i in range(N):
                phi = fa + (i + 0.5) * slot + rng.uniform(-0.01, 0.01)
                chord = 2.0 * Rc * math.sin(slot * 0.5)
                W = chord * rng.uniform(1.02, 1.11)
                H = h * rng.uniform(1.06, 1.13)
                D = rng.uniform(0.56, 0.70)
                protrude = rng.uniform(0.0, 0.10)
                mat = pick_mat(rng)
                bevel = rng.uniform(0.075, 0.105)
                tilt = y0 >= Y_SPRING - 1e-4
                yb = yc + rng.uniform(-0.007, 0.007)
                M = tangent_matrix(phi, yb, R_in(yc), 0.0, protrude, D, tilt)
                B.add_box((W, H, D), M, mat, bevel=bevel, jitter=0.018, segs=3)
                n_blocchi += 1
    B.add_blob((0.0, 0.0, 5.06), (0.66, 0.66, 0.30), 2, jitter=0.05)
    n_blocchi += 1
    return n_blocchi


def costruisci_portale(B, rng):
    for side in (-1.0, 1.0):
        for yc in (0.22, 0.65, 1.08, 1.51):
            W = 0.58 + rng.uniform(-0.025, 0.025)
            H = 0.442 + rng.uniform(-0.01, 0.01)
            D = 0.72 + rng.uniform(-0.03, 0.03)
            M = tangent_matrix(0.0, yc, R_DOOR, side * 0.82, 0.03 + rng.uniform(0, 0.018), D)
            B.add_box((W, H, D), M, pick_mat(rng), bevel=0.07, jitter=0.012, segs=3)
    M = tangent_matrix(0.0, 1.9675, R_DOOR, 0.0, 0.05, 0.86)
    B.add_box((2.20, 0.465, 0.86), M, 1, bevel=0.09, jitter=0.012, segs=2)
    for side in (-1.0, 1.0):
        M = tangent_matrix(0.0, 0.90, R_DOOR + 0.52, side * 0.60, 0.0, 1.12)
        B.add_box((0.16, 1.76, 1.12), M, 2, bevel=0.04, jitter=0.008, segs=2)
    M = tangent_matrix(0.0, 1.85, R_DOOR + 0.52, 0.0, 0.0, 1.12)
    B.add_box((1.40, 0.18, 1.12), M, 2, bevel=0.04, jitter=0.008, segs=2)


def costruisci_finestra(B, rng):
    M = tangent_matrix(0.0, 2.59, R_in(2.59), 0.0, 0.04, 0.98, tilt=True)
    B.add_box((0.72, 0.18, 0.98), M, 0, bevel=0.04, jitter=0.008, segs=2)
    M = tangent_matrix(0.0, 3.28, R_in(3.28), 0.0, 0.04, 0.98, tilt=True)
    B.add_box((0.72, 0.24, 0.98), M, 1, bevel=0.05, jitter=0.01, segs=2)
    for side in (-1.0, 1.0):
        M = tangent_matrix(0.0, 2.92, R_in(2.92), side * 0.255, 0.035, 0.98, tilt=True)
        B.add_box((0.21, 0.48, 0.98), M, pick_mat(rng), bevel=0.045, jitter=0.009, segs=2)


def costruisci_nicchie(B, rng):
    for pn in (NICHE_PHI, -NICHE_PHI):
        for off in (-0.47, 0.47):
            M = tangent_matrix(pn, 0.17, R_in(0.17), off, 0.03, 0.68)
            B.add_box((0.96, 0.34, 0.68), M, pick_mat(rng), bevel=0.07, jitter=0.012, segs=2)
        M = tangent_matrix(pn, 0.45, R_in(0.45), 0.0, 0.38, 1.02)
        B.add_box((1.96, 0.24, 1.02), M, 1, bevel=0.075, jitter=0.012, segs=2)
        for side in (-1.0, 1.0):
            for yc, hh in ((0.77, 0.42), (1.17, 0.40), (1.57, 0.41)):
                M = tangent_matrix(pn, yc, R_in(yc), side * 0.785, 0.02, 0.96)
                B.add_box((0.42, hh, 0.96), M, pick_mat(rng), bevel=0.06, jitter=0.011, segs=2)
        for off in (-0.28, 0.28):
            for yc, hh in ((0.88, 0.61), (1.47, 0.61)):
                M = tangent_matrix(pn, yc, R_in(yc) + 0.58, off, 0.0, 0.22)
                B.add_box((0.57, hh, 0.22), M, pick_mat(rng), bevel=0.05, jitter=0.009, segs=2)
        M = tangent_matrix(pn, 1.98, R_in(1.98), 0.0, 0.04, 1.06)
        B.add_box((1.96, 0.45, 1.06), M, 0, bevel=0.085, jitter=0.012, segs=2)


def costruisci_ingresso_scala(B, rng):
    # stipiti della scala sul fondo della camera (phi = pi, -Z Godot)
    for side in (-1.0, 1.0):
        for yc in (0.23, 0.67, 1.11, 1.55):
            W = 0.58 + rng.uniform(-0.022, 0.022)
            H = 0.452 + rng.uniform(-0.01, 0.01)
            D = 0.74 + rng.uniform(-0.025, 0.025)
            M = tangent_matrix(math.pi, yc, R_DOOR, side * 0.82, 0.03 + rng.uniform(0, 0.018), D)
            B.add_box((W, H, D), M, pick_mat(rng), bevel=0.07, jitter=0.012, segs=3)
    # architrave della scala (2.02..2.20)
    M = tangent_matrix(math.pi, 2.11, R_DOOR, 0.0, 0.05, 0.82)
    B.add_box((2.20, 0.18, 0.82), M, 1, bevel=0.05, jitter=0.01, segs=2)
    # conci di raccordo dietro gli stipiti (chiudono ogni fessura verso la muratura)
    for side in (-1.0, 1.0):
        M = tangent_matrix(math.pi, 1.12, R_DOOR, side * 0.96, -0.06, 0.92)
        B.add_box((0.88, 2.24, 0.92), M, pick_mat(rng), bevel=0.05, jitter=0.01, segs=2)
        # lastra di pietra a perfetta tenuta dietro il telaio del vano scala
        B.add_box((0.98, 0.14, 2.28), Matrix.Translation(Vector((side * 1.00, 2.84, 1.13))),
                  2, bevel=0.025, jitter=0.004, segs=1)
    # spallette del passaggio nello spessore della parete
    for side in (-1.0, 1.0):
        M = tangent_matrix(math.pi, 1.01, R_DOOR + 0.44, side * 0.60, 0.0, 0.95)
        B.add_box((0.16, 2.02, 0.95), M, 2, bevel=0.04, jitter=0.008, segs=2)
    M = tangent_matrix(math.pi, 2.11, R_DOOR + 0.44, 0.0, 0.0, 0.95)
    B.add_box((1.40, 0.18, 0.95), M, 2, bevel=0.04, jitter=0.008, segs=2)


# ================================================================== PAVIMENTO A LASTRE
def lastre_cerchio(B, rng, r_max, center=(0.0, 0.0), z_top=0.055):
    """Lastre di pietra irregolari (blob appiattiti) disposte ad anelli."""
    rings = []
    if r_max <= 3.2:
        rings = [(0.0, 1, 0.62, 0.62),
                 (0.72, 6, 0.47, 0.40),
                 (1.38, 9, 0.52, 0.44),
                 (2.02, 12, 0.54, 0.42),
                 (2.62, 16, 0.53, 0.34)]
    elif r_max <= 6.0:
        # terrazza media (Nuraghe 2 / Nuraghe 12)
        rings = [(0.0, 1, 0.72, 0.72)]
        rr = 0.86
        while rr < r_max - 0.22:
            n = max(5, int(round(TAU * rr / 1.05)))
            rx = min(0.68, math.pi * rr / float(n) * 1.05)
            rings.append((rr, n, rx, 0.44))
            rr += 0.66
    else:
        # terrazza grande dei complessi (Santu Antine / Losa)
        rings = [(0.0, 1, 0.85, 0.85)]
        rr = 1.02
        while rr < r_max - 0.28:
            n = max(5, int(round(TAU * rr / 1.42)))
            rx = min(0.92, math.pi * rr / float(n) * 1.05)
            rings.append((rr, n, rx, 0.48))
            rr += 0.82
    for (rr, n, rx, ry) in rings:
        for i in range(n):
            if rr == 0.0:
                a = rng.uniform(0.0, TAU)
                cx = center[0]
                cy = center[1]
            else:
                a = TAU * float(i) / float(n) + (0.0 if int(rr / 0.3) % 2 == 0 else 0.5 * TAU / float(n))
                a += rng.uniform(-0.03, 0.03)
                cx = center[0] + math.cos(a) * rr + rng.uniform(-0.04, 0.04)
                cy = center[1] + math.sin(a) * rr + rng.uniform(-0.04, 0.04)
            sx = rx * rng.uniform(0.94, 1.06)
            sy = ry * rng.uniform(0.94, 1.06)
            zt = z_top + rng.uniform(-0.008, 0.008)
            mat = pick_mat(rng)
            seeds = (10, 6) if r_max <= 6.0 else (8, 5)
            B.add_blob((cx, cy, zt - 0.042), (sx, sy, 0.042), mat,
                       jitter=0.055, seeds=seeds, rot_z=a + rng.uniform(-0.25, 0.25),
                       flat_uv=1.3)


def costruisci_pavimento_camera(mats):
    B_pav = Builder(tile=2.3, seed=911)
    rng = random.Random(4411)
    # base scura di terra sotto le lastre + soglia del portale
    B_pav.add_disk((0.0, 0.0, 0.0), 3.44, 4, y_bottom=-0.02, y_top=0.012, segs=48)
    lastre_cerchio(B_pav, rng, 2.86, z_top=0.055)
    # soglia/passaggio porta verso l'esterno (terra battuta con due lastre)
    B_pav.add_plain_box((1.30, 1.36, 0.05), (0.0, -3.38, 0.0), 4)
    for sy in (-3.0, -3.65):
        B_pav.add_blob((0.0, sy, 0.022), (0.47, 0.36, 0.036), pick_mat(rng),
                       jitter=0.05, seeds=(10, 6), flat_uv=1.3)
    return B_pav.to_object("Pavimento", [mats[n] for n in ALL_MATS])


# ================================================================== SCALA
def box_ax(B, dims, center, matidx, bevel=0.075, jitter=0.014, segs=2):
    B.add_box(dims, Matrix.Translation(Vector(center)), matidx, bevel=bevel, jitter=jitter, segs=segs)


def costruisci_scala(B, rng):
    # gradini in pietra: N gradini, alzata 0.19, pedata 0.30
    for i in range(STAIR_N):
        top = (i + 1) * STAIR_RISE
        sc = STAIR_S0 + (i + 0.5) * STAIR_TREAD
        dims = (1.16 + rng.uniform(-0.015, 0.015),
                STAIR_TREAD * 1.04,
                STAIR_RISE + 0.27)
        c = (rng.uniform(-0.008, 0.008), sc, top - dims[2] * 0.5)
        box_ax(B, dims, c, 0 if rng.random() < 0.55 else 1,
               bevel=0.045, jitter=0.009, segs=2)
    # pianerottolo in cima
    box_ax(B, (1.34, STAIR_S_BACK - STAIR_S_END + 0.12, 0.24),
           (0.0, (STAIR_S_END + STAIR_S_BACK) * 0.5 - 0.02, STAIR_H - 0.12),
           1, bevel=0.04, jitter=0.008, segs=2)

    # pareti laterali del vano scala (conci arrotondati)
    s_wall0 = 2.82
    s_wall1 = STAIR_S_BACK + 0.26
    courses = []
    zc = 0.0
    while zc < STAIR_WALL_TOP - 0.02:
        hh = 0.42 if STAIR_WALL_TOP - zc > 0.5 else (STAIR_WALL_TOP - zc)
        courses.append((zc, zc + hh))
        zc += hh
    for side in (-1.0, 1.0):
        for (z0, z1) in courses:
            length = s_wall1 - s_wall0
            n = max(2, int(round(length / 0.82)))
            bl = length / float(n)
            for j in range(n):
                yc = s_wall0 + (j + 0.5) * bl
                h = z1 - z0
                protr = rng.uniform(0.0, 0.035)
                dx = 0.52
                cx = side * (STAIR_HALF_W + dx * 0.5 - protr)
                dims = (dx, bl * 1.035, h * 1.05)
                c = (cx + rng.uniform(-0.008, 0.008), yc + rng.uniform(-0.012, 0.012),
                     (z0 + z1) * 0.5 + rng.uniform(-0.008, 0.008))
                box_ax(B, dims, c, pick_mat(rng), bevel=rng.uniform(0.065, 0.085),
                       jitter=0.014, segs=2)
    # cornice in rilievo della feritoia sulla parete sinistra (finestra a fessura)
    xf = -(STAIR_HALF_W + 0.07)
    zc_f = (STAIR_SLIT_Z0 + STAIR_SLIT_Z1) * 0.5
    yc_f = (STAIR_SLIT_Y0 + STAIR_SLIT_Y1) * 0.5
    box_ax(B, (0.16, 0.22, 0.86), (xf, STAIR_SLIT_Y0 - 0.11, zc_f), 0, bevel=0.04, jitter=0.008, segs=2)
    box_ax(B, (0.16, 0.22, 0.86), (xf, STAIR_SLIT_Y1 + 0.11, zc_f), pick_mat(rng), bevel=0.04, jitter=0.008, segs=2)
    box_ax(B, (0.16, 0.30, 0.13), (xf, yc_f, STAIR_SLIT_Z0 - 0.065),
           1, bevel=0.03, jitter=0.006, segs=2)
    box_ax(B, (0.16, 0.30, 0.13), (xf, yc_f, STAIR_SLIT_Z1 + 0.065),
           pick_mat(rng), bevel=0.03, jitter=0.006, segs=2)

    # parete di testa sopra l'ingresso della scala (chiude il vano verso la camera)
    y_testa = 3.02
    zc = STAIR_OPEN_TOP
    rows = 0
    while zc < STAIR_WALL_TOP - 0.05:
        hh = min(0.44, STAIR_WALL_TOP - zc)
        for side in (-1.0, 1.0):
            box_ax(B, (0.78, 0.46, hh * 1.04),
                   (side * 0.40, y_testa + rng.uniform(-0.015, 0.015),
                    zc + hh * 0.5 + rng.uniform(-0.008, 0.008)),
                   pick_mat(rng), bevel=0.07, jitter=0.013, segs=2)
        zc += hh
        rows += 1
    # architrave sopra la porta della scala verso il pianerottolo (solo oltre 2.0 m)
    for side in (-1.0, 1.0):
        box_ax(B, (0.62, 0.46, 1.4), (side * 0.92, STAIR_S_BACK + 0.24, STAIR_H + 1.1),
               pick_mat(rng), bevel=0.07, jitter=0.012, segs=2)
    box_ax(B, (1.9, 0.48, 0.46), (0.0, STAIR_S_BACK + 0.25, STAIR_H + 1.98),
           1, bevel=0.08, jitter=0.012, segs=2)


# ================================================================== GUSCIO SCURO
def costruisci_guscio(mats):
    B = Builder(tile=2.0, seed=717)
    # guscio della camera a tholos (con aperture per porta, finestrino, nicchie e scala)
    bm = bmesh.new()
    segs = 64
    ys = [-0.35, 0.0, 0.35, 0.66, 0.97, 1.28, 1.59, 1.90, 2.20, 2.50, 2.80, 3.10,
          3.40, 3.70, 4.00, 4.30, 4.60, 4.90, 5.15, 5.42, 5.62]
    rings = []
    for y in ys:
        rr = R_in(max(0.0, y)) + 0.56
        ring = []
        for i in range(segs):
            a = TAU * float(i) / float(segs)
            ring.append(bm.verts.new((math.sin(a) * rr, -math.cos(a) * rr, y)))
        rings.append(ring)
    top = bm.verts.new((0.0, 0.0, 5.68))

    def salta(cx, cy, z):
        if abs(cx) < 0.70 and cy < -2.2 and z < 2.08:
            return True
        if abs(cx) < 0.30 and cy < -2.2 and 2.56 < z < 3.26:
            return True
        if abs(cx) < 0.70 and cy > 2.2 and z < 2.15:
            return True
        if 0.0 < z < 2.16:
            a = math.atan2(cx, -cy)
            ar = R_in(max(0.0, z))
            for pn in (NICHE_PHI, -NICHE_PHI):
                if abs(wrap_angle(a - pn)) * ar < 0.86:
                    return True
        return False

    for ri in range(len(rings) - 1):
        ra = rings[ri]
        rb = rings[ri + 1]
        for i in range(segs):
            i1 = (i + 1) % segs
            quad = [ra[i], ra[i1], rb[i1], rb[i]]
            cx = sum(v.co.x for v in quad) / 4.0
            cy = sum(v.co.y for v in quad) / 4.0
            cz = sum(v.co.z for v in quad) / 4.0
            if salta(cx, cy, cz):
                continue
            try:
                f = bm.faces.new(quad)
                f.material_index = 0
            except ValueError:
                pass
    for i in range(segs):
        i1 = (i + 1) % segs
        quad = [rings[-1][i], rings[-1][i1], top]
        cx = sum(v.co.x for v in quad) / 3.0
        cy = sum(v.co.y for v in quad) / 3.0
        if salta(cx, cy, 5.65):
            continue
        try:
            f = bm.faces.new(quad)
            f.material_index = 0
        except ValueError:
            pass
    me = bpy.data.meshes.new("GuscioScuro")
    bm.normal_update()
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new("GuscioScuro", me)
    bpy.context.scene.collection.objects.link(obj)
    me.materials.append(mats["MuroScuro"])
    # guscio del vano scala (pareti laterali, fondo, testata, tetto)
    y0 = 3.42  # inizia oltre lo spessore della parete della camera (non sporge in camera)
    y0_fondo = 2.55
    y1 = STAIR_S_BACK + 0.70
    zc = (STAIR_WALL_TOP + 0.4) * 0.5
    for side in (-1.0, 1.0):
        B.add_plain_box((0.12, y1 - y0, STAIR_WALL_TOP + 0.6), (side * 1.17, (y0 + y1) * 0.5, zc), 0)
    B.add_plain_box((2.5, 0.12, STAIR_WALL_TOP + 0.6), (0.0, y1, zc), 0)
    B.add_plain_box((2.5, y1 - y0_fondo, 0.12), (0.0, (y0_fondo + y1) * 0.5, -0.26), 0)
    B.add_plain_box((2.5, y1 - y0, 0.12), (0.0, (y0 + y1) * 0.5, STAIR_WALL_TOP + 0.70), 0)
    guscio_scala = B.to_object("GuscioScala", [mats["MuroScuro"]])
    return obj, guscio_scala


# ================================================================== TERRRAZZA SOMMITALE
def costruisci_terrazza(mats, r_terr=3.95, r_para=3.72, seed=77219):
    rng = random.Random(seed)
    B_pav = Builder(tile=2.3, seed=1201)
    B_mura = Builder(tile=1.35, seed=1299)
    grande = r_terr > 6.0
    # base scura + lastre
    B_pav.add_disk((0.0, 0.0, 0.0), r_terr + 0.07, 4, y_bottom=-0.16, y_top=-0.005, segs=64)
    lastre_cerchio(B_pav, rng, r_terr - 0.53, z_top=0.052)
    # soglia della porta della scala sul fondo (+Y Blender = -Z Godot)
    B_pav.add_plain_box((1.30, 1.2, 0.06), (0.0, r_para - 0.20, 0.0), 4)

    # parapetto circolare con merli, interrotto sul fondo per il portale della scala
    gap_half = math.asin(min(0.999, 1.28 / r_para))
    target_base = 0.64 if not grande else 0.74
    target_cap = 0.80 if not grande else 0.92
    for (z0, z1, depth, target, cap) in [(0.0, 0.38, 0.44, target_base, False),
                                         (0.37, 0.70, 0.42, target_base, False),
                                         (0.69, 0.87, 0.52, target_cap, True)]:
        for (fa, fb) in _intervalli_anello(math.pi, gap_half):
            arco = (fb - fa) * r_para
            if arco < 0.12:
                continue
            N = max(1, int(round(arco / target)))
            slot = (fb - fa) / float(N)
            for i in range(N):
                phi = fa + (i + 0.5) * slot + rng.uniform(-0.008, 0.008)
                chord = 2.0 * r_para * math.sin(slot * 0.5)
                W = chord * (1.03 if not cap else 0.93) * rng.uniform(0.96, 1.04)
                H = (z1 - z0) * rng.uniform(1.03, 1.08)
                D = depth * rng.uniform(0.94, 1.06)
                M = tangent_matrix(phi, (z0 + z1) * 0.5, r_para, 0.0, rng.uniform(0.0, 0.03), D)
                B_mura.add_box((W, H, D), M, pick_mat(rng),
                               bevel=rng.uniform(0.05, 0.075), jitter=0.012, segs=2)
    # merli rialzati distribuiti lungo il parapetto
    n_merli = 12 if grande else 6
    for k in range(n_merli):
        phi = -math.pi + (float(k) + 0.5) * TAU / float(n_merli)
        if abs(wrap_angle(phi - math.pi)) < gap_half + 0.12:
            continue
        M = tangent_matrix(phi, 0.96, r_para, 0.0, 0.02, 0.48)
        B_mura.add_box((0.58, 0.20, 0.48), M, pick_mat(rng), bevel=0.05, jitter=0.01, segs=2)
        M = tangent_matrix(phi, 1.10, r_para, 0.0, 0.025, 0.54)
        B_mura.add_box((0.68, 0.10, 0.54), M, 1, bevel=0.045, jitter=0.008, segs=2)

    # portale della scala sul fondo: grossi stipiti a blocchi e architrave monolitico
    R_AP = r_para
    for side in (-1.0, 1.0):
        for yc in (0.22, 0.67, 1.12, 1.56):
            M = tangent_matrix(math.pi, yc, R_AP, side * 0.90, 0.04 + rng.uniform(0, 0.02), 0.88)
            B_mura.add_box((0.64, 0.46, 0.88), M, pick_mat(rng), bevel=0.075, jitter=0.012, segs=3)
    M = tangent_matrix(math.pi, 1.83, R_AP, 0.0, 0.06, 0.98)
    B_mura.add_box((2.62, 0.46, 0.98), M, 1, bevel=0.095, jitter=0.013, segs=2)
    # gradini scuri che scendono dentro l'apertura (solo visivi)
    for i in range(4):
        zc = r_para - 0.14 + float(i) * 0.30
        yc = -0.14 - float(i) * 0.19
        B_mura.add_plain_box((1.1, 0.32, 0.16), (0.0, zc, yc), 3)
    obj_pav = B_pav.to_object("TerrazzaPavimento", [mats[n] for n in ALL_MATS])
    obj_mura = B_mura.to_object("TerrazzaMura", [mats[n] for n in ALL_MATS])
    return obj_pav, obj_mura


def _intervalli_anello(centro, half_gap):
    # intervallo [centro+half_gap, centro+TAU-half_gap] normalizzato
    a = (centro + half_gap) % TAU
    b = (centro + TAU - half_gap) % TAU
    if a <= b:
        return [(a, b)]
    return [(a, TAU), (0.0, b)]


# ================================================================== QA rendering
def prepara_materiali_qa():
    alb = os.path.join(TEXDIR, "spiaggia", "roccia_rosata.jpg")
    nor = os.path.join(TEXDIR, "spiaggia", "roccia_rosata_normal.jpg")
    if not os.path.exists(alb):
        return
    img = bpy.data.images.load(alb)
    imgn = bpy.data.images.load(nor)
    imgn.colorspace_settings.name = "Non-Color"
    tints = {
        "PietraA": (1.08, 1.02, 0.92),
        "PietraB": (1.05, 0.94, 0.80),
        "PietraC": (0.95, 0.87, 0.77),
        "PietraD": (0.80, 0.73, 0.64),
        "Terra": (0.45, 0.36, 0.27),
        "MuroScuro": (0.14, 0.11, 0.085),
    }
    for name, tint in tints.items():
        m = bpy.data.materials.get(name)
        if m is None:
            continue
        nt = m.node_tree
        bsdf = nt.nodes.get("Principled BSDF")
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = img
        mix = nt.nodes.new("ShaderNodeMixRGB")
        mix.blend_type = 'MULTIPLY'
        mix.inputs[0].default_value = 1.0
        mix.inputs[1].default_value = (1, 1, 1, 1)
        mix.inputs[2].default_value = (tint[0], tint[1], tint[2], 1.0)
        nt.links.new(tex.outputs["Color"], mix.inputs[1])
        nt.links.new(mix.outputs["Color"], bsdf.inputs["Base Color"])
        if name != "MuroScuro":
            ntex = nt.nodes.new("ShaderNodeTexImage")
            ntex.image = imgn
            nmap = nt.nodes.new("ShaderNodeNormalMap")
            nmap.inputs["Strength"].default_value = 0.75
            nt.links.new(ntex.outputs["Color"], nmap.inputs["Color"])
            nt.links.new(nmap.outputs["Normal"], bsdf.inputs["Normal"])
        bsdf.inputs["Roughness"].default_value = 0.93
        bsdf.inputs["Specular IOR Level"].default_value = 0.25


def _luce_area(scn, name, pos, target, size, energy, color):
    ld = bpy.data.lights.new(name, type='AREA')
    ld.shape = 'RECTANGLE'
    ld.size = size[0]
    ld.size_y = size[1]
    ld.energy = energy
    ld.color = color
    ob = bpy.data.objects.new(name, ld)
    scn.collection.objects.link(ob)
    ob.location = Vector(pos)
    ob.rotation_euler = (Vector(target) - Vector(pos)).to_track_quat('-Z', 'Y').to_euler()
    return ob


def _quad_emissivo(scn, nome, pos, size, colore, emission=2.0):
    mat = bpy.data.materials.new(nome)
    mat.use_nodes = True
    b = mat.node_tree.nodes.get("Principled BSDF")
    b.inputs["Base Color"].default_value = (colore[0], colore[1], colore[2], 1)
    b.inputs["Emission Color"].default_value = (colore[0], colore[1], colore[2], 1)
    b.inputs["Emission Strength"].default_value = emission
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= size[0]
        v.co.y *= size[1]
        v.co.z *= size[2]
    me = bpy.data.meshes.new(nome)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(nome, me)
    scn.collection.objects.link(ob)
    ob.location = Vector(pos)
    me.materials.append(mat)
    return ob


def render_qa_interno():
    os.makedirs(QA, exist_ok=True)
    prepara_materiali_qa()
    scn = bpy.context.scene
    scn.render.engine = 'CYCLES'
    scn.cycles.device = 'CPU'
    scn.cycles.samples = 24
    scn.cycles.use_denoising = True
    scn.render.resolution_x = 960
    scn.render.resolution_y = 640
    scn.render.image_settings.file_format = 'PNG'
    scn.view_settings.view_transform = 'AgX'
    scn.view_settings.look = 'AgX - Medium High Contrast'
    world = bpy.data.worlds.new("W")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.02, 0.025, 0.035, 1.0)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.5
    scn.world = world
    _luce_area(scn, "LucePorta", (0.0, -4.6, 1.5), (0.0, 0.0, 1.4), (1.8, 2.2), 240.0, (1.0, 0.93, 0.80))
    _luce_area(scn, "LuceFinestra", (0.0, -3.6, 3.1), (0.0, 0.2, 1.0), (0.7, 0.7), 110.0, (0.92, 0.96, 1.0))
    _luce_area(scn, "Rimbalzo", (0.0, 0.2, 4.6), (0.0, 0.0, 0.5), (2.6, 2.6), 70.0, (1.0, 0.87, 0.70))
    _luce_area(scn, "LuceScala", (0.0, 7.0, STAIR_WALL_TOP - 0.2), (0.0, 3.0, 1.0),
               (1.4, 1.4), 160.0, (0.90, 0.95, 1.0))
    _quad_emissivo(scn, "DietroPorta", (0.0, -4.9, 1.9), (3.2, 0.05, 3.4), (0.85, 0.9, 1.0), 2.2)
    _quad_emissivo(scn, "DietroFinestra", (0.0, -3.65, 2.95), (1.4, 0.05, 1.4), (0.88, 0.93, 1.0), 2.2)
    _quad_emissivo(scn, "FondoScala", (0.0, STAIR_S_BACK + 0.65, STAIR_H + 1.1),
                   (1.3, 0.05, 2.1), (0.85, 0.9, 1.0), 2.0)
    _quad_emissivo(scn, "TettoScala", (0.0, (2.6 + STAIR_S_BACK) * 0.5, STAIR_WALL_TOP + 0.06),
                   (1.9, STAIR_S_BACK - 2.4, 0.05), (0.85, 0.9, 1.0), 1.8)
    _quad_emissivo(scn, "Feritoia", (-0.525, 4.51, 1.95), (0.03, 0.22, 0.60), (0.9, 0.94, 1.0), 2.2)
    cd = bpy.data.cameras.new("Cam")
    cd.lens = 12.5
    cd.sensor_width = 36.0
    cam = bpy.data.objects.new("Cam", cd)
    scn.collection.objects.link(cam)
    scn.camera = cam
    viste = [
        ("qa_nuraghe_porta.png", (0.0, 1.85, 1.55), (0.0, -2.8, 1.45)),
        ("qa_nuraghe_scala.png", (0.0, -0.9, 1.5), (0.0, 4.5, 2.4)),
        ("qa_nuraghe_scala_su.png", (0.0, 3.1, 1.05), (0.0, 9.0, 4.3)),
    ]
    for nome, pos, tgt in viste:
        cam.location = Vector(pos)
        cam.rotation_euler = (Vector(tgt) - Vector(pos)).to_track_quat('-Z', 'Y').to_euler()
        scn.render.filepath = os.path.join(QA, nome)
        bpy.ops.render.render(write_still=True)
        print("[nuraghe] QA", nome)


def render_qa_terrazza():
    if not QA:
        return
    os.makedirs(QA, exist_ok=True)
    scn = bpy.context.scene
    scn.render.engine = 'CYCLES'
    scn.cycles.device = 'CPU'
    scn.cycles.samples = 20
    scn.cycles.use_denoising = True
    scn.render.resolution_x = 960
    scn.render.resolution_y = 640
    scn.render.image_settings.file_format = 'PNG'
    scn.view_settings.view_transform = 'AgX'
    world = bpy.data.worlds.new("W")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.72, 0.95, 1.0)
    world.node_tree.nodes["Background"].inputs[1].default_value = 1.0
    scn.world = world
    sun = bpy.data.objects.new("Sole", bpy.data.lights.new("Sole", type='SUN'))
    sun.data.energy = 3.5
    sun.rotation_euler = (0.75, 0.0, 0.55)
    scn.collection.objects.link(sun)
    cd = bpy.data.cameras.new("CamT")
    cd.lens = 17.0
    cam = bpy.data.objects.new("CamT", cd)
    scn.collection.objects.link(cam)
    scn.camera = cam
    viste = [
        ("qa_terrazza.png", (1.9, -2.6, 1.65), (-0.4, 1.6, 0.7)),
    ]
    for nome, pos, tgt in viste:
        cam.location = Vector(pos)
        cam.rotation_euler = (Vector(tgt) - Vector(pos)).to_track_quat('-Z', 'Y').to_euler()
        scn.render.filepath = os.path.join(QA, nome)
        bpy.ops.render.render(write_still=True)
        print("[nuraghe] QA", nome)


def _esporta(nome_file, oggetti):
    os.makedirs(os.path.dirname(os.path.abspath(nome_file)), exist_ok=True)
    for o in bpy.context.scene.objects:
        o.select_set(False)
    for o in oggetti:
        o.select_set(True)
    bpy.context.view_layer.objects.active = oggetti[0]
    bpy.ops.export_scene.gltf(
        filepath=nome_file, export_format="GLB", use_selection=True, export_yup=True,
        export_apply=False, export_animations=False, export_materials="EXPORT",
        export_texcoords=True, export_normals=True)
    print("[nuraghe] esportato", nome_file, os.path.getsize(nome_file), "byte")


def main():
    # ---------------- interno (camera + scala)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mats = crea_materiali_export()
    rng = random.Random(88123)
    B_pietre = Builder(tile=1.35, seed=4217)
    n_blocchi = costruisci_muratura(B_pietre, rng)
    costruisci_portale(B_pietre, rng)
    costruisci_finestra(B_pietre, rng)
    costruisci_nicchie(B_pietre, rng)
    costruisci_ingresso_scala(B_pietre, rng)
    costruisci_scala(B_pietre, rng)
    obj_pietre = B_pietre.to_object("Pietre", [mats[n] for n in ALL_MATS])
    obj_pav = costruisci_pavimento_camera(mats)
    obj_guscio, obj_guscio_scala = costruisci_guscio(mats)
    tot_v = sum(len(o.data.vertices) for o in (obj_pietre, obj_pav, obj_guscio, obj_guscio_scala))
    tot_f = sum(len(o.data.polygons) for o in (obj_pietre, obj_pav, obj_guscio, obj_guscio_scala))
    print("[nuraghe] interno: conci", n_blocchi, "vertici", tot_v, "facce", tot_f)
    _esporta(OUT, [obj_pietre, obj_pav, obj_guscio, obj_guscio_scala])
    if QA:
        render_qa_interno()

    # ---------------- terrazza sommitale standard (monotorre)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mats2 = crea_materiali_export()
    obj_tp, obj_tm = costruisci_terrazza(mats2, 3.95, 3.72, 77219)
    tot_v2 = sum(len(o.data.vertices) for o in (obj_tp, obj_tm))
    tot_f2 = sum(len(o.data.polygons) for o in (obj_tp, obj_tm))
    print("[nuraghe] terrazza: vertici", tot_v2, "facce", tot_f2)
    _esporta(OUT_TERR, [obj_tp, obj_tm])
    if QA:
        prepara_materiali_qa()
        render_qa_terrazza()

    # ---------------- terrazza sommitale grande (Santu Antine / Losa)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mats3 = crea_materiali_export()
    obj_gp, obj_gm = costruisci_terrazza(mats3, 12.90, 12.55, 88117)
    tot_v3 = sum(len(o.data.vertices) for o in (obj_gp, obj_gm))
    tot_f3 = sum(len(o.data.polygons) for o in (obj_gp, obj_gm))
    print("[nuraghe] terrazza grande: vertici", tot_v3, "facce", tot_f3)
    _esporta(OUT_TERR_GRANDE, [obj_gp, obj_gm])


main()
