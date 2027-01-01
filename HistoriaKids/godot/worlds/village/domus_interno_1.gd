extends Node3D

## Interno della prima Domus de Janas (Tomba nuragica):
## sala sepolcrale ricostruita dalle immagini di riferimento:
## pilastro centrale, soffitto a travi fitte rosse/nere con trave centrale e pannelli
## rossi/scuri, nicchia incorniciata sulla parete di fondo, grande porta rettangolare
## sulla destra verso una seconda cella, bacino circolare a gradoni sul pavimento,
## pannello dipinto con spirali rosse su fondo ocra sulla parete sinistra.
## Ingresso/uscita: tunnel basso sulla parete sinistra (strisciando).

const TEX_ROCCIA := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const TEX_ROCCIA_NOR := preload("res://assets/textures/spiaggia/roccia_rosata_normal.jpg")
const TEX_ROCCIA_R := preload("res://assets/textures/spiaggia/roccia_rosata_rough.jpg")

const X0 := -3.7
const X1 := 3.7
const Z0 := -4.4
const Z1 := 4.4
const H := 2.95
const TUN_Z := 2.6
const TUN_W := 1.10
const TUN_H := 0.90
const TUN_X_EXT := -5.7
const TUN_Z0 := TUN_Z - TUN_W * 0.5
const TUN_Z1 := TUN_Z + TUN_W * 0.5
const BACINO_X := -0.15
const BACINO_Z := 1.78
# seconda cella oltre la porta sulla destra
const SX0 := X1
const SX1 := 6.9
const SZ0 := -1.55
const SZ1 := 2.65
const SH := 2.35
const DZ0 := -0.35
const DZ1 := 1.75
const DY1 := 2.20

# configurazione esterna (impostata da monte_visitabile prima di add_child)
var esterno_x := 0.0
var esterno_z := 0.0
var esterno_y := 0.0
var esterno_fx := 0.0
var esterno_fz := 1.0

var _mat_muro: StandardMaterial3D
var _mat_muro_scuro: StandardMaterial3D
var _mat_pietra: StandardMaterial3D
var _mat_pietra_scura: StandardMaterial3D
var _mat_pav: StandardMaterial3D
var _mat_soffitto: StandardMaterial3D
var _mat_trave: StandardMaterial3D
var _mat_trave_rosso: StandardMaterial3D
var _mat_trave_nero: StandardMaterial3D
var _mat_pannello_rosso: StandardMaterial3D
var _mat_pannello_scuro: StandardMaterial3D
var _mat_pannello_giallo: StandardMaterial3D
var _mat_pittura_rossa: StandardMaterial3D
var _mat_buio: StandardMaterial3D
var _fisica: StaticBody3D
var _player: CharacterBody3D = null
var _dentro := false
var _cooldown := 0.0
var _pannello_uscita: MeshInstance3D = null
var _mat_uscita: StandardMaterial3D = null


func _ready() -> void:
	add_to_group("limite_camera_domus")
	_muro_materials()
	_fisica = StaticBody3D.new()
	_fisica.name = "CollisioneInternoDomus1"
	_fisica.collision_layer = 1
	_fisica.collision_mask = 0
	add_child(_fisica)
	_costruisci_pavimento()
	_costruisci_muri()
	_costruisci_seconda_cella()
	_costruisci_soffitto()
	_costruisci_pilastro()
	_costruisci_nicchia_fondo()
	_costruisci_porta_destra()
	_costruisci_pannello_spirali()
	_costruisci_tunnel()
	_costruisci_involucro()
	PintadereMondo.popola_interno(self, [
		Vector3(-2.5, 0.05, -2.6),
		Vector3(2.5, 0.05, -3.0),
		Vector3(5.1, 0.05, 0.7),
	])
	# Nessuna luce fissa: la camera e' buia e serve la torcia accesa per vedere.


func _muro_materials() -> void:
	_mat_muro = _mat(Color(0.66, 0.49, 0.33), 1.0)
	_mat_muro_scuro = _mat(Color(0.30, 0.24, 0.18), 1.0)
	_mat_pietra = _mat(Color(0.76, 0.57, 0.38), 1.0)
	_mat_pietra_scura = _mat(Color(0.42, 0.33, 0.25), 1.0)
	_mat_pav = _mat(Color(0.72, 0.64, 0.53), 1.0)
	_mat_pav.vertex_color_use_as_albedo = true
	_mat_soffitto = _mat(Color(0.32, 0.25, 0.20), 1.0)
	_mat_trave = _mat(Color(0.58, 0.40, 0.24), 1.0)
	_mat_trave_rosso = _mat(Color(0.55, 0.15, 0.09), 1.0)
	_mat_trave_nero = _mat(Color(0.095, 0.082, 0.074), 1.0)
	_mat_pannello_rosso = _mat(Color(0.52, 0.20, 0.13), 1.0)
	_mat_pannello_scuro = _mat(Color(0.22, 0.17, 0.14), 1.0)
	_mat_pannello_giallo = _mat(Color(0.84, 0.62, 0.28), 1.0)
	_mat_pittura_rossa = _mat(Color(0.70, 0.19, 0.08), 1.0)
	_mat_buio = StandardMaterial3D.new()
	_mat_buio.albedo_color = Color(0.018, 0.015, 0.012)
	_mat_buio.roughness = 1.0
	_mat_buio.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_buio.cull_mode = BaseMaterial3D.CULL_DISABLED


func _mat(tinta: Color, normal_s: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = TEX_ROCCIA
	m.albedo_color = tinta
	m.normal_enabled = true
	m.normal_texture = TEX_ROCCIA_NOR
	m.normal_scale = normal_s
	m.roughness_texture = TEX_ROCCIA_R
	m.roughness = 1.0
	m.metallic = 0.0
	m.metallic_specular = 0.15
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


# ================================================================ geometria
func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, col: Color = Color(1, 1, 1)) -> void:
	for v in [[a, ua], [b, ub], [c, uc]]:
		var p: Vector3 = v[0]
		var uv: Vector2 = v[1]
		st.set_normal(n)
		st.set_uv(uv)
		st.set_color(col)
		st.add_vertex(p)


func _uv_auto(p: Vector3, n: Vector3, scala: float) -> Vector2:
	if absf(n.y) >= absf(n.x) and absf(n.y) >= absf(n.z):
		return Vector2(p.x * scala, p.z * scala)
	if absf(n.x) >= absf(n.z):
		return Vector2(p.z * scala, p.y * scala)
	return Vector2(p.x * scala, p.y * scala)


func _quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n: Vector3, scala: float = 0.55, col: Color = Color(1, 1, 1)) -> void:
	var cr := (p1 - p0).cross(p2 - p0)
	if cr.dot(n) < 0.0:
		var tmp := p1
		p1 = p3
		p3 = tmp
	var u0: Vector2 = _uv_auto(p0, n, scala)
	var u1: Vector2 = _uv_auto(p1, n, scala)
	var u2: Vector2 = _uv_auto(p2, n, scala)
	var u3: Vector2 = _uv_auto(p3, n, scala)
	_tri(st, p0, p2, p1, n, u0, u2, u1, col)
	_tri(st, p0, p3, p2, n, u0, u3, u2, col)


func _box(st: SurfaceTool, centro: Vector3, size: Vector3, scala: float = 0.55, col: Color = Color(1, 1, 1)) -> void:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	var cx := centro.x
	var cy := centro.y
	var cz := centro.z
	_quad(st, Vector3(cx - hx, cy - hy, cz + hz), Vector3(cx + hx, cy - hy, cz + hz), Vector3(cx + hx, cy + hy, cz + hz), Vector3(cx - hx, cy + hy, cz + hz), Vector3(0, 0, 1), scala, col)
	_quad(st, Vector3(cx + hx, cy - hy, cz - hz), Vector3(cx - hx, cy - hy, cz - hz), Vector3(cx - hx, cy + hy, cz - hz), Vector3(cx + hx, cy + hy, cz - hz), Vector3(0, 0, -1), scala, col)
	_quad(st, Vector3(cx + hx, cy - hy, cz + hz), Vector3(cx + hx, cy - hy, cz - hz), Vector3(cx + hx, cy + hy, cz - hz), Vector3(cx + hx, cy + hy, cz + hz), Vector3(1, 0, 0), scala, col)
	_quad(st, Vector3(cx - hx, cy - hy, cz - hz), Vector3(cx - hx, cy - hy, cz + hz), Vector3(cx - hx, cy + hy, cz + hz), Vector3(cx - hx, cy + hy, cz - hz), Vector3(-1, 0, 0), scala, col)
	_quad(st, Vector3(cx - hx, cy + hy, cz + hz), Vector3(cx + hx, cy + hy, cz + hz), Vector3(cx + hx, cy + hy, cz - hz), Vector3(cx - hx, cy + hy, cz - hz), Vector3(0, 1, 0), scala, col)
	_quad(st, Vector3(cx - hx, cy - hy, cz - hz), Vector3(cx + hx, cy - hy, cz - hz), Vector3(cx + hx, cy - hy, cz + hz), Vector3(cx - hx, cy - hy, cz + hz), Vector3(0, -1, 0), scala, col)


func _aggiungi(st: SurfaceTool, nome: String, mat: Material, ombra: bool = true) -> MeshInstance3D:
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _col_box(centro: Vector3, size: Vector3) -> void:
	var f := BoxShape3D.new()
	f.size = size
	var cs := CollisionShape3D.new()
	cs.shape = f
	cs.position = centro
	_fisica.add_child(cs)


# ================================================================ pavimento e bacino
func _costruisci_pavimento() -> void:
	var st := _st()
	var seg := 56
	var colori_anelli: Array = [
		Color(0.90, 0.84, 0.74), Color(0.72, 0.66, 0.56), Color(0.84, 0.77, 0.65),
		Color(0.58, 0.52, 0.43), Color(0.70, 0.64, 0.53), Color(0.42, 0.38, 0.32),
	]
	var raggi: Array = [1.45, 1.27, 1.07, 0.85, 0.62, 0.39, 0.23]
	var quote: Array = [0.0, -0.04, -0.08, -0.13, -0.18, -0.23, -0.25]
	var cbase := Vector2(BACINO_X, BACINO_Z)
	for i in range(seg):
		var a0 := TAU * float(i) / float(seg)
		var a1 := TAU * float(i + 1) / float(seg)
		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		var in0 := cbase + d0 * float(raggi[0])
		var in1 := cbase + d1 * float(raggi[0])
		var out0 := cbase + d0 * _t_perimetro(cbase, d0)
		var out1 := cbase + d1 * _t_perimetro(cbase, d1)
		var cc := Color(0.88 + 0.08 * sin(a0 * 3.0 + 1.4), 0.82 + 0.06 * sin(a0 * 5.0), 0.72)
		_quad(st, Vector3(in0.x, 0.0, in0.y), Vector3(out0.x, 0.0, out0.y), Vector3(out1.x, 0.0, out1.y), Vector3(in1.x, 0.0, in1.y), Vector3.UP, 0.42, cc)
	for k in range(raggi.size() - 1):
		var ro: float = float(raggi[k])
		var ri: float = float(raggi[k + 1])
		var yo: float = float(quote[k])
		var yi: float = float(quote[k + 1])
		var col: Color = colori_anelli[k]
		for i in range(seg):
			var a0 := TAU * float(i) / float(seg)
			var a1 := TAU * float(i + 1) / float(seg)
			var po0 := Vector3(cbase.x + cos(a0) * ro, yo, cbase.y + sin(a0) * ro)
			var po1 := Vector3(cbase.x + cos(a1) * ro, yo, cbase.y + sin(a1) * ro)
			var pi0 := Vector3(cbase.x + cos(a0) * ri, yi, cbase.y + sin(a0) * ri)
			var pi1 := Vector3(cbase.x + cos(a1) * ri, yi, cbase.y + sin(a1) * ri)
			_quad(st, po0, po1, pi1, pi0, Vector3.UP, 0.5, col)
	var yf: float = float(quote[quote.size() - 1])
	var rf: float = float(raggi[raggi.size() - 1])
	var centro := Vector3(cbase.x, yf, cbase.y)
	for i in range(seg):
		var a0 := TAU * float(i) / float(seg)
		var a1 := TAU * float(i + 1) / float(seg)
		var p0 := centro
		var p1 := Vector3(cbase.x + cos(a0) * rf, yf, cbase.y + sin(a0) * rf)
		var p2 := Vector3(cbase.x + cos(a1) * rf, yf, cbase.y + sin(a1) * rf)
		_tri(st, p0, p2, p1, Vector3.UP, _uv_auto(p0, Vector3.UP, 0.5), _uv_auto(p2, Vector3.UP, 0.5), _uv_auto(p1, Vector3.UP, 0.5), Color(0.16, 0.14, 0.12))
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = "PavimentoBacino"
	mi.mesh = mesh
	mi.material_override = _mat_pav
	add_child(mi)
	var forma := mesh.create_trimesh_shape()
	forma.backface_collision = true
	var col := CollisionShape3D.new()
	col.shape = forma
	_fisica.add_child(col)
	# collisione piana del tunnel e delle soglie
	_col_box(Vector3((TUN_X_EXT + X0) * 0.5, -0.15, TUN_Z), Vector3(X0 - TUN_X_EXT + 0.3, 0.3, TUN_W + 0.5))
	_col_box(Vector3((X1 + SX1) * 0.5, -0.15, (SZ0 + SZ1) * 0.5), Vector3(SX1 - X1 + 0.4, 0.3, SZ1 - SZ0 + 0.4))


func _t_perimetro(c: Vector2, d: Vector2) -> float:
	var t := 1.0e9
	if d.x > 0.0001:
		t = minf(t, (X1 - c.x) / d.x)
	elif d.x < -0.0001:
		t = minf(t, (X0 - c.x) / d.x)
	if d.y > 0.0001:
		t = minf(t, (Z1 - c.y) / d.y)
	elif d.y < -0.0001:
		t = minf(t, (Z0 - c.y) / d.y)
	return maxf(t, 0.1)


# ================================================================ muri
func _costruisci_muri() -> void:
	var st := _st()
	# parete sinistra con apertura del tunnel (z TUN_Z0..TUN_Z1, y 0..TUN_H)
	_quad(st, Vector3(X0, 0, Z0), Vector3(X0, 0, TUN_Z0), Vector3(X0, H, TUN_Z0), Vector3(X0, H, Z0), Vector3(1, 0, 0))
	_quad(st, Vector3(X0, 0, TUN_Z1), Vector3(X0, 0, Z1), Vector3(X0, H, Z1), Vector3(X0, H, TUN_Z1), Vector3(1, 0, 0))
	_quad(st, Vector3(X0, TUN_H, TUN_Z0), Vector3(X0, TUN_H, TUN_Z1), Vector3(X0, H, TUN_Z1), Vector3(X0, H, TUN_Z0), Vector3(1, 0, 0))
	# parete destra con porta verso la seconda cella (z DZ0..DZ1, y 0..DY1)
	_quad(st, Vector3(X1, 0, Z0), Vector3(X1, 0, DZ0), Vector3(X1, H, DZ0), Vector3(X1, H, Z0), Vector3(-1, 0, 0))
	_quad(st, Vector3(X1, 0, DZ1), Vector3(X1, 0, Z1), Vector3(X1, H, Z1), Vector3(X1, H, DZ1), Vector3(-1, 0, 0))
	_quad(st, Vector3(X1, DY1, DZ0), Vector3(X1, DY1, DZ1), Vector3(X1, H, DZ1), Vector3(X1, H, DZ0), Vector3(-1, 0, 0))
	# parete di fondo e parete antistante
	_quad(st, Vector3(X0, 0, Z0), Vector3(X1, 0, Z0), Vector3(X1, H, Z0), Vector3(X0, H, Z0), Vector3(0, 0, 1))
	_quad(st, Vector3(X0, 0, Z1), Vector3(X1, 0, Z1), Vector3(X1, H, Z1), Vector3(X0, H, Z1), Vector3(0, 0, -1))
	_aggiungi(st, "MuriCamera", _mat_muro)
	# zoccolo scuro
	var stz := _st()
	var hz := 0.95
	_quad(stz, Vector3(X0 + 0.012, 0.05, Z0), Vector3(X0 + 0.012, 0.05, TUN_Z0), Vector3(X0 + 0.012, hz, TUN_Z0), Vector3(X0 + 0.012, hz, Z0), Vector3(1, 0, 0), 0.5, Color(0.75, 0.7, 0.65))
	_quad(stz, Vector3(X0 + 0.012, 0.05, TUN_Z1), Vector3(X0 + 0.012, 0.05, Z1), Vector3(X0 + 0.012, hz, Z1), Vector3(X0 + 0.012, hz, TUN_Z1), Vector3(1, 0, 0), 0.5, Color(0.75, 0.7, 0.65))
	_quad(stz, Vector3(X1 - 0.012, 0.05, Z0), Vector3(X1 - 0.012, 0.05, DZ0), Vector3(X1 - 0.012, hz, DZ0), Vector3(X1 - 0.012, hz, Z0), Vector3(-1, 0, 0), 0.5, Color(0.75, 0.7, 0.65))
	_quad(stz, Vector3(X1 - 0.012, 0.05, DZ1), Vector3(X1 - 0.012, 0.05, Z1), Vector3(X1 - 0.012, hz, Z1), Vector3(X1 - 0.012, hz, DZ1), Vector3(-1, 0, 0), 0.5, Color(0.75, 0.7, 0.65))
	_quad(stz, Vector3(X0 + 0.012, 0.05, Z0 + 0.012), Vector3(X1 - 0.012, 0.05, Z0 + 0.012), Vector3(X1 - 0.012, hz, Z0 + 0.012), Vector3(X0 + 0.012, hz, Z0 + 0.012), Vector3(0, 0, 1), 0.5, Color(0.75, 0.7, 0.65))
	_quad(stz, Vector3(X0 + 0.012, 0.05, Z1 - 0.012), Vector3(X1 - 0.012, 0.05, Z1 - 0.012), Vector3(X1 - 0.012, hz, Z1 - 0.012), Vector3(X0 + 0.012, hz, Z1 - 0.012), Vector3(0, 0, -1), 0.5, Color(0.75, 0.7, 0.65))
	var mz := _mat_muro_scuro.duplicate() as StandardMaterial3D
	mz.vertex_color_use_as_albedo = true
	_aggiungi(stz, "ZoccoloScuro", mz, false)
	# fasce orizzontali
	var stb := _st()
	for yb in [1.55, 1.72, 1.89, 2.06]:
		_box(stb, Vector3(0.0, float(yb), Z0 + 0.05), Vector3(X1 - X0 - 0.1, 0.06, 0.10))
		_box(stb, Vector3(0.0, float(yb), Z1 - 0.05), Vector3(X1 - X0 - 0.1, 0.06, 0.10))
	for yb in [1.55, 1.72, 1.89, 2.06]:
		_box(stb, Vector3(X1 - 0.05, float(yb), 0.0), Vector3(0.10, 0.06, Z1 - Z0 - 0.15))
		_box(stb, Vector3(X0 + 0.05, float(yb), 0.0), Vector3(0.10, 0.06, Z1 - Z0 - 0.15))
	_aggiungi(stb, "FascePareti", _mat_pietra, false)
	# collisioni (la parete sinistra e' a segmenti per lasciare aperto il tunnel)
	_col_box(Vector3((X0 + X1) * 0.5, H * 0.5, Z0 - 0.2), Vector3(X1 - X0 + 0.8, H + 0.4, 0.4))
	_col_box(Vector3((X0 + X1) * 0.5, H * 0.5, Z1 + 0.2), Vector3(X1 - X0 + 0.8, H + 0.4, 0.4))
	_col_box(Vector3((X0 + X1) * 0.5, H + 0.15, 0.0), Vector3(X1 - X0 + 0.8, 0.3, Z1 - Z0 + 0.8))
	# parete sinistra a segmenti attorno al tunnel
	var zl := TUN_Z0 - Z0
	_col_box(Vector3(X0 - 0.2, H * 0.5, (Z0 + TUN_Z0) * 0.5), Vector3(0.4, H + 0.4, zl))
	var zr := Z1 - TUN_Z1
	_col_box(Vector3(X0 - 0.2, H * 0.5, (TUN_Z1 + Z1) * 0.5), Vector3(0.4, H + 0.4, zr))
	_col_box(Vector3(X0 - 0.2, (TUN_H + H) * 0.5, TUN_Z), Vector3(0.4, H - TUN_H, TUN_W))
	# parete destra a segmenti attorno alla porta
	_col_box(Vector3(X1 + 0.2, H * 0.5, (Z0 + DZ0) * 0.5), Vector3(0.4, H + 0.4, DZ0 - Z0))
	_col_box(Vector3(X1 + 0.2, H * 0.5, (DZ1 + Z1) * 0.5), Vector3(0.4, H + 0.4, Z1 - DZ1))
	_col_box(Vector3(X1 + 0.2, (DY1 + H) * 0.5, (DZ0 + DZ1) * 0.5), Vector3(0.4, H - DY1, DZ1 - DZ0))


# ================================================================ seconda cella a destra
func _costruisci_seconda_cella() -> void:
	var st := _st()
	# parete di ritorno della seconda cella (lato x=X1) attorno alla porta
	_quad(st, Vector3(X1, 0, SZ0), Vector3(X1, 0, DZ0), Vector3(X1, SH, DZ0), Vector3(X1, SH, SZ0), Vector3(1, 0, 0))
	_quad(st, Vector3(X1, 0, DZ1), Vector3(X1, 0, SZ1), Vector3(X1, SH, SZ1), Vector3(X1, SH, DZ1), Vector3(1, 0, 0))
	_quad(st, Vector3(X1, DY1, DZ0), Vector3(X1, DY1, DZ1), Vector3(X1, SH, DZ1), Vector3(X1, SH, DZ0), Vector3(1, 0, 0))
	# parete di fondo, laterali, soffitto e pavimento della seconda cella
	_quad(st, Vector3(SX1, 0, SZ0), Vector3(SX1, 0, SZ1), Vector3(SX1, SH, SZ1), Vector3(SX1, SH, SZ0), Vector3(-1, 0, 0))
	_quad(st, Vector3(X1, 0, SZ0), Vector3(SX1, 0, SZ0), Vector3(SX1, SH, SZ0), Vector3(X1, SH, SZ0), Vector3(0, 0, 1))
	_quad(st, Vector3(X1, 0, SZ1), Vector3(SX1, 0, SZ1), Vector3(SX1, SH, SZ1), Vector3(X1, SH, SZ1), Vector3(0, 0, -1))
	_quad(st, Vector3(X1, SH, SZ0), Vector3(SX1, SH, SZ0), Vector3(SX1, SH, SZ1), Vector3(X1, SH, SZ1), Vector3(0, -1, 0))
	_quad(st, Vector3(X1, 0.0, SZ0), Vector3(SX1, 0.0, SZ0), Vector3(SX1, 0.0, SZ1), Vector3(X1, 0.0, SZ1), Vector3.UP, 0.5, Color(0.8, 0.75, 0.65))
	var m2 := _mat_muro.duplicate() as StandardMaterial3D
	m2.vertex_color_use_as_albedo = true
	m2.albedo_color = Color(0.72, 0.56, 0.38)
	_aggiungi(st, "SecondaCella", m2)
	# piccola nicchia sulla parete di fondo della seconda cella
	var stn := _st()
	_box(stn, Vector3(SX1 - 0.05, 1.35, 0.55), Vector3(0.10, 0.8, 1.0))
	_aggiungi(stn, "CorniceNicchia2", _mat_pietra)
	var stb := _st()
	_quad(stb, Vector3(SX1 - 0.11, 1.05, 0.18), Vector3(SX1 - 0.11, 1.05, 0.92), Vector3(SX1 - 0.11, 1.65, 0.92), Vector3(SX1 - 0.11, 1.65, 0.18), Vector3(-1, 0, 0))
	_aggiungi(stb, "Nicchia2Scura", _mat_buio, false)
	# collisioni seconda cella
	_col_box(Vector3(SX1 + 0.2, SH * 0.5, (SZ0 + SZ1) * 0.5), Vector3(0.4, SH + 0.4, SZ1 - SZ0 + 0.8))
	_col_box(Vector3((X1 + SX1) * 0.5, SH * 0.5, SZ0 - 0.2), Vector3(SX1 - X1 + 0.8, SH + 0.4, 0.4))
	_col_box(Vector3((X1 + SX1) * 0.5, SH * 0.5, SZ1 + 0.2), Vector3(SX1 - X1 + 0.8, SH + 0.4, 0.4))
	_col_box(Vector3((X1 + SX1) * 0.5, SH + 0.15, (SZ0 + SZ1) * 0.5), Vector3(SX1 - X1 + 0.8, 0.3, SZ1 - SZ0 + 0.8))
	# tappo parete per il tratto fuori dalla seconda cella (x=X1, z fuori SZ0..SZ1)
	_col_box(Vector3(X1 + 0.2, H * 0.5, (Z0 + SZ0) * 0.5), Vector3(0.4, H + 0.4, SZ0 - Z0))
	_col_box(Vector3(X1 + 0.2, H * 0.5, (SZ1 + Z1) * 0.5), Vector3(0.4, H + 0.4, Z1 - SZ1))


# ================================================================ soffitto con travi fitte rosse/nere e trave centrale
func _costruisci_soffitto() -> void:
	var st := _st()
	_quad(st, Vector3(X0, H, Z0), Vector3(X1, H, Z0), Vector3(X1, H, Z1), Vector3(X0, H, Z1), Vector3(0, -1, 0), 0.5)
	_aggiungi(st, "SoffittoBase", _mat_soffitto)
	var st_centrale := _st()
	var st_rossa := _st()
	var st_nera := _st()
	_box(st_centrale, Vector3(0.0, H - 0.14, 0.0), Vector3(0.34, 0.28, Z1 - Z0 - 0.12), 0.6)
	_box(st_centrale, Vector3(0.0, H - 0.04, Z0 + 0.38), Vector3(0.62, 0.14, 0.42), 0.6)
	_box(st_centrale, Vector3(0.0, H - 0.04, Z1 - 0.38), Vector3(0.62, 0.14, 0.42), 0.6)
	_aggiungi(st_centrale, "TraveCentrale", _mat_pietra_scura)
	var mezzi := 0.17
	var larghezza_lato := (X1 - X0) * 0.5 - 0.12 - mezzi
	var n_travi := 13
	var passo := (Z1 - Z0 - 0.9) / float(n_travi - 1)
	var z_travi: Array = []
	for i in range(n_travi):
		var zt := Z0 + 0.45 + float(i) * passo
		z_travi.append(zt)
		var dst := st_rossa if i % 2 == 0 else st_nera
		var x_sx := (X0 + 0.12 - mezzi) * 0.5
		var x_dx := (mezzi + X1 - 0.12) * 0.5
		_box(dst, Vector3(x_sx, H - 0.09, zt), Vector3(larghezza_lato, 0.18, 0.17), 0.6)
		_box(dst, Vector3(x_dx, H - 0.09, zt), Vector3(larghezza_lato, 0.18, 0.17), 0.6)
	var st_cornice := _st()
	_box(st_cornice, Vector3(0.0, H - 0.08, Z0 + 0.12), Vector3(X1 - X0, 0.16, 0.26), 0.55)
	_box(st_cornice, Vector3(0.0, H - 0.08, Z1 - 0.12), Vector3(X1 - X0, 0.16, 0.26), 0.55)
	_box(st_cornice, Vector3(X0 + 0.12, H - 0.08, 0.0), Vector3(0.26, 0.16, Z1 - Z0), 0.55)
	_box(st_cornice, Vector3(X1 - 0.12, H - 0.08, 0.0), Vector3(0.26, 0.16, Z1 - Z0), 0.55)
	_aggiungi(st_cornice, "CorniceSoffitto", _mat_trave_nero)
	_aggiungi(st_rossa, "TraviRosse", _mat_trave_rosso)
	_aggiungi(st_nera, "TraviNere", _mat_trave_nero)
	# pannelli del soffitto alternati rossi/scuri tra le travi (come nella foto)
	var st_pr := _st()
	var st_ps := _st()
	for i in range(n_travi - 1):
		var za: float = float(z_travi[i]) + 0.10
		var zb: float = float(z_travi[i + 1]) - 0.10
		var zc := (za + zb) * 0.5
		var szz := zb - za
		var dstp := st_pr if i % 2 == 0 else st_ps
		var xsx := (X0 + 0.12 - 0.18) * 0.5
		var xdx := (0.18 + X1 - 0.12) * 0.5
		_box(dstp, Vector3(xsx, H - 0.028, zc), Vector3(larghezza_lato, 0.045, szz), 0.45)
		_box(dstp, Vector3(xdx, H - 0.028, zc), Vector3(larghezza_lato, 0.045, szz), 0.45)
	_aggiungi(st_pr, "PannelliSoffittoRossi", _mat_pannello_rosso, false)
	_aggiungi(st_ps, "PannelliSoffittoScari", _mat_pannello_scuro, false)


# ================================================================ pilastro centrale
func _costruisci_pilastro() -> void:
	var st := _st()
	var px := -0.50
	var pz := -0.10
	_box(st, Vector3(px, 1.40, pz), Vector3(0.62, 2.80, 0.62), 0.6)
	_box(st, Vector3(px, 0.09, pz), Vector3(0.86, 0.18, 0.86), 0.6)
	_box(st, Vector3(px, 2.72, pz), Vector3(0.80, 0.18, 0.80), 0.6)
	_aggiungi(st, "Pilastro", _mat_pietra)
	var sts := _st()
	_box(sts, Vector3(px, 0.90, pz), Vector3(0.635, 0.66, 0.635), 0.6)
	_aggiungi(sts, "PilastroMacchia", _mat_pietra_scura, false)
	_col_box(Vector3(px, 1.42, pz), Vector3(0.72, 2.85, 0.72))


# ================================================================ nicchia incorniciata di fondo
func _cornice_4(st: SurfaceTool, centro: Vector3, larghezza: float, altezza: float, buco_w: float, buco_h: float, piano: String, spessore: float, coord: float) -> void:
	var sp_meta := spessore * 0.5
	if piano == "z":
		var zc := coord - sp_meta
		var fascia_l := (larghezza - buco_w) * 0.5
		var fascia_h := (altezza - buco_h) * 0.5
		_box(st, Vector3(centro.x - (buco_w * 0.5 + fascia_l * 0.5), centro.y, zc), Vector3(fascia_l, altezza, spessore))
		_box(st, Vector3(centro.x + (buco_w * 0.5 + fascia_l * 0.5), centro.y, zc), Vector3(fascia_l, altezza, spessore))
		_box(st, Vector3(centro.x, centro.y + (buco_h * 0.5 + fascia_h * 0.5), zc), Vector3(buco_w, fascia_h, spessore))
		_box(st, Vector3(centro.x, centro.y - (buco_h * 0.5 + fascia_h * 0.5), zc), Vector3(buco_w, fascia_h, spessore))
	else:
		var xc := coord + sp_meta
		var fascia_l2 := (larghezza - buco_w) * 0.5
		var fascia_h2 := (altezza - buco_h) * 0.5
		_box(st, Vector3(xc, centro.y, centro.z - (buco_w * 0.5 + fascia_l2 * 0.5)), Vector3(spessore, altezza, fascia_l2))
		_box(st, Vector3(xc, centro.y, centro.z + (buco_w * 0.5 + fascia_l2 * 0.5)), Vector3(spessore, altezza, fascia_l2))
		_box(st, Vector3(xc, centro.y + (buco_h * 0.5 + fascia_h2 * 0.5), centro.z), Vector3(spessore, fascia_h2, buco_w))
		_box(st, Vector3(xc, centro.y - (buco_h * 0.5 + fascia_h2 * 0.5), centro.z), Vector3(spessore, fascia_h2, buco_w))


func _costruisci_nicchia_fondo() -> void:
	var st := _st()
	var cx := -1.35
	var cy := 1.58
	_cornice_4(st, Vector3(cx, cy, Z0), 1.42, 1.22, 0.86, 0.72, "z", 0.20, Z0 + 0.08)
	_cornice_4(st, Vector3(cx, cy, Z0), 1.12, 0.96, 0.60, 0.52, "z", 0.20, Z0 + 0.15)
	_box(st, Vector3(cx, 0.84, Z0 + 0.18), Vector3(1.5, 0.14, 0.36))
	_aggiungi(st, "NicchiaFondo", _mat_pietra)
	var stn := _st()
	_quad(stn, Vector3(cx - 0.28, cy - 0.24, Z0 + 0.17), Vector3(cx + 0.28, cy - 0.24, Z0 + 0.17), Vector3(cx + 0.28, cy + 0.24, Z0 + 0.17), Vector3(cx - 0.28, cy + 0.24, Z0 + 0.17), Vector3(0, 0, 1))
	_aggiungi(stn, "NicchiaFondoScura", _mat_buio, false)


# ================================================================ cornice della porta a destra
func _costruisci_porta_destra() -> void:
	var st := _st()
	var zc := (DZ0 + DZ1) * 0.5
	var lz := DZ1 - DZ0
	# stipiti e architrave in pietra
	_box(st, Vector3(X1 - 0.10, DY1 * 0.5, DZ0 - 0.11), Vector3(0.28, DY1, 0.22))
	_box(st, Vector3(X1 - 0.10, DY1 * 0.5, DZ1 + 0.11), Vector3(0.28, DY1, 0.22))
	_box(st, Vector3(X1 - 0.10, DY1 + 0.11, zc), Vector3(0.30, 0.22, lz + 0.44))
	# soglia
	_box(st, Vector3(X1 - 0.22, 0.045, zc), Vector3(0.50, 0.09, lz + 0.3))
	_aggiungi(st, "CornicePortaDestra", _mat_pietra)


# ================================================================ pannello dipinto con spirali rosse (parete sinistra)
func _rilievo_segmento(st: SurfaceTool, a: Vector3, b: Vector3, n: Vector3, larghezza: float, altezza: float) -> void:
	var d := b - a
	if d.length() < 0.0005:
		return
	var dir := d.normalized()
	var side := dir.cross(n).normalized()
	if side.length() < 0.001:
		side = Vector3.RIGHT
	var hw := larghezza * 0.5
	var off := n * 0.004
	var al := a - side * hw + off
	var ar := a + side * hw + off
	var bl := b - side * hw + off
	var br := b + side * hw + off
	var up := n * altezza
	var tal := al + up
	var tar := ar + up
	var tbl := bl + up
	var tbr := br + up
	_quad(st, tal, tar, tbr, tbl, n, 0.9)
	_quad(st, ar, br, tbr, tar, side, 0.9)
	_quad(st, al, bl, tbl, tal, -side, 0.9)
	_quad(st, al, ar, tar, tal, -dir, 0.9)
	_quad(st, bl, br, tbr, tbl, dir, 0.9)


func _spirale_dipinta(st: SurfaceTool, base: Vector3, uax: Vector3, n: Vector3, cu: float, cv: float, raggio: float, giri: float, larg: float = 0.055, alt: float = 0.028, verso: float = 1.0) -> void:
	var passi := int(giri * 24.0)
	var punti: Array = []
	for k in range(passi + 1):
		var t := float(k) / float(passi)
		var ang := t * giri * TAU * verso
		var r := raggio * (0.08 + 0.92 * t)
		punti.append(base + uax * (cu + cos(ang) * r) + Vector3.UP * (cv + sin(ang) * r))
	for i in range(punti.size() - 1):
		var a: Vector3 = punti[i]
		var b: Vector3 = punti[i + 1]
		_rilievo_segmento(st, a, b, n, larg, alt)


func _costruisci_pannello_spirali() -> void:
	# pannello ocra sulla parete sinistra con 4 spirali rosse e linea ondulata (foto 1)
	var zc := -1.70
	var yc := 1.62
	var largh := 2.35
	var altp := 0.96
	var stp := _st()
	_box(stp, Vector3(X0 + 0.035, yc, zc), Vector3(0.07, altp, largh), 0.55)
	_aggiungi(stp, "PannelloOcraSpirali", _mat_pannello_giallo)
	var stbord := _st()
	_box(stbord, Vector3(X0 + 0.035, yc + altp * 0.5 + 0.04, zc), Vector3(0.085, 0.08, largh + 0.16), 0.55)
	_box(stbord, Vector3(X0 + 0.035, yc - altp * 0.5 - 0.04, zc), Vector3(0.085, 0.08, largh + 0.16), 0.55)
	_box(stbord, Vector3(X0 + 0.035, yc, zc - largh * 0.5 - 0.04), Vector3(0.085, altp + 0.16, 0.08), 0.55)
	_box(stbord, Vector3(X0 + 0.035, yc, zc + largh * 0.5 + 0.04), Vector3(0.085, altp + 0.16, 0.08), 0.55)
	_aggiungi(stbord, "CornicePannelloSpirali", _mat_pietra_scura)
	var st := _st()
	var base := Vector3(X0 + 0.082, 0.0, 0.0)
	var uax := Vector3(0.0, 0.0, 1.0)
	var n := Vector3(1.0, 0.0, 0.0)
	# quattro spirali: piccola, grande, piccola, grande, leggermente sfalsate in altezza
	_spirale_dipinta(st, base, uax, n, zc - 0.83, yc + 0.02, 0.20, 2.3, 0.05, 0.026, 1.0)
	_spirale_dipinta(st, base, uax, n, zc - 0.36, yc - 0.02, 0.31, 2.7, 0.055, 0.028, -1.0)
	_spirale_dipinta(st, base, uax, n, zc + 0.16, yc + 0.04, 0.23, 2.4, 0.05, 0.026, 1.0)
	_spirale_dipinta(st, base, uax, n, zc + 0.74, yc - 0.02, 0.31, 2.7, 0.055, 0.028, -1.0)
	# linea ondulata di collegamento tra la seconda e la quarta spirale
	var onda: Array = []
	for k in range(25):
		var t := float(k) / 24.0
		var u := lerpf(zc - 0.05, zc + 0.42, t)
		var v := yc + 0.12 * sin(t * PI * 2.0) - 0.02
		onda.append(base + uax * u + Vector3.UP * v)
	for i in range(onda.size() - 1):
		var a: Vector3 = onda[i]
		var b: Vector3 = onda[i + 1]
		_rilievo_segmento(st, a, b, n, 0.05, 0.026)
	# fascia verticale rossa e linee orizzontali ocra/rosse
	_rilievo_segmento(st, base + uax * (zc - 0.62) + Vector3.UP * (yc - 0.36), base + uax * (zc - 0.62) + Vector3.UP * (yc + 0.36), n, 0.085, 0.024)
	_rilievo_segmento(st, base + uax * (zc - largh * 0.42) + Vector3.UP * (yc + 0.36), base + uax * (zc + largh * 0.42) + Vector3.UP * (yc + 0.36), n, 0.06, 0.022)
	_rilievo_segmento(st, base + uax * (zc - largh * 0.42) + Vector3.UP * (yc - 0.36), base + uax * (zc + largh * 0.42) + Vector3.UP * (yc - 0.36), n, 0.06, 0.022)
	_aggiungi(st, "SpiraliRosse", _mat_pittura_rossa, false)


# ================================================================ tunnel sulla parete sinistra
func _costruisci_tunnel() -> void:
	var st := _st()
	var zc := TUN_Z
	# pareti laterali, soffitto basso, fondo chiuso e pavimento
	_quad(st, Vector3(TUN_X_EXT, 0, TUN_Z0), Vector3(X0, 0, TUN_Z0), Vector3(X0, TUN_H, TUN_Z0), Vector3(TUN_X_EXT, TUN_H, TUN_Z0), Vector3(0, 0, 1), 0.7)
	_quad(st, Vector3(TUN_X_EXT, 0, TUN_Z1), Vector3(X0, 0, TUN_Z1), Vector3(X0, TUN_H, TUN_Z1), Vector3(TUN_X_EXT, TUN_H, TUN_Z1), Vector3(0, 0, -1), 0.7)
	_quad(st, Vector3(TUN_X_EXT, TUN_H, TUN_Z0), Vector3(X0, TUN_H, TUN_Z0), Vector3(X0, TUN_H, TUN_Z1), Vector3(TUN_X_EXT, TUN_H, TUN_Z1), Vector3(0, -1, 0), 0.7)
	_quad(st, Vector3(TUN_X_EXT, 0.0, TUN_Z0), Vector3(X0, 0.0, TUN_Z0), Vector3(X0, 0.0, TUN_Z1), Vector3(TUN_X_EXT, 0.0, TUN_Z1), Vector3.UP, 0.6, Color(0.70, 0.64, 0.55))
	var mt := _mat_muro.duplicate() as StandardMaterial3D
	mt.vertex_color_use_as_albedo = true
	mt.albedo_color = Color(0.50, 0.39, 0.29, 1.0)
	_aggiungi(st, "TunnelBasso", mt)
	# fondo del tunnel separato e trasparente vicino all'uscita (non un pannello fisso)
	var mp := mt.duplicate() as StandardMaterial3D
	mp.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_uscita = mp
	var stp := _st()
	_quad(stp, Vector3(TUN_X_EXT, 0, TUN_Z0), Vector3(TUN_X_EXT, 0, TUN_Z1), Vector3(TUN_X_EXT, TUN_H, TUN_Z1), Vector3(TUN_X_EXT, TUN_H, TUN_Z0), Vector3(1, 0, 0), 0.7)
	_pannello_uscita = _aggiungi(stp, "PannelloUscitaTunnel", mp)
	# cornice in pietra attorno all'imbocco del tunnel nella stanza
	var stc := _st()
	_box(stc, Vector3(X0 + 0.16, TUN_H * 0.5, TUN_Z0 - 0.09), Vector3(0.36, TUN_H + 0.18, 0.18))
	_box(stc, Vector3(X0 + 0.16, TUN_H * 0.5, TUN_Z1 + 0.09), Vector3(0.36, TUN_H + 0.18, 0.18))
	_box(stc, Vector3(X0 + 0.16, TUN_H + 0.09, zc), Vector3(0.36, 0.18, TUN_W + 0.36))
	_aggiungi(stc, "CorniceTunnel", _mat_pietra)
	# collisioni tunnel
	_col_box(Vector3((TUN_X_EXT + X0) * 0.5, 0.55, TUN_Z0 - 0.1), Vector3(X0 - TUN_X_EXT + 0.3, 1.3, 0.2))
	_col_box(Vector3((TUN_X_EXT + X0) * 0.5, 0.55, TUN_Z1 + 0.1), Vector3(X0 - TUN_X_EXT + 0.3, 1.3, 0.2))
	_col_box(Vector3((TUN_X_EXT + X0) * 0.5, TUN_H + 0.1, zc), Vector3(X0 - TUN_X_EXT + 0.3, 0.2, TUN_W + 0.5))
	_col_box(Vector3(TUN_X_EXT - 0.15, 0.55, zc), Vector3(0.3, 1.3, TUN_W + 0.5))


# ================================================================ guscio esterno (blocca la luce solare)
func _costruisci_involucro() -> void:
	var st := _st()
	# tetto spesso della camera e della seconda cella
	_box(st, Vector3(0.0, H + 0.25, 0.0), Vector3(X1 - X0 + 1.0, 0.4, Z1 - Z0 + 1.0))
	_box(st, Vector3((X1 + SX1) * 0.5, SH + 0.25, (SZ0 + SZ1) * 0.5), Vector3(SX1 - X1 + 1.0, 0.4, SZ1 - SZ0 + 1.0))
	# parete di fondo e parete antistante esterne
	_box(st, Vector3(0.0, H * 0.5, Z0 - 0.35), Vector3(X1 - X0 + 1.0, H + 0.8, 0.4))
	_box(st, Vector3(0.0, H * 0.5, Z1 + 0.35), Vector3(X1 - X0 + 1.0, H + 0.8, 0.4))
	# parete sinistra esterna a segmenti attorno al tunnel
	_box(st, Vector3(X0 - 0.5, H * 0.5, (Z0 - 0.5 + TUN_Z0 - 0.05) * 0.5), Vector3(0.4, H + 0.8, TUN_Z0 - 0.05 - (Z0 - 0.5)))
	_box(st, Vector3(X0 - 0.5, H * 0.5, (TUN_Z1 + 0.05 + Z1 + 0.5) * 0.5), Vector3(0.4, H + 0.8, Z1 + 0.5 - TUN_Z1 - 0.05))
	_box(st, Vector3(X0 - 0.5, (TUN_H + H + 0.5) * 0.5, TUN_Z), Vector3(0.4, H + 0.5 - TUN_H, TUN_W + 0.1))
	# guscio tunnel
	var tcx := (TUN_X_EXT + X0) * 0.5
	_box(st, Vector3(tcx, TUN_H + 0.30, TUN_Z), Vector3(X0 - TUN_X_EXT + 0.8, 0.4, TUN_W + 1.0))
	_box(st, Vector3(tcx, 0.75, TUN_Z0 - 0.36), Vector3(X0 - TUN_X_EXT + 0.8, 1.6, 0.4))
	_box(st, Vector3(tcx, 0.75, TUN_Z1 + 0.36), Vector3(X0 - TUN_X_EXT + 0.8, 1.6, 0.4))
	# niente tappo dietro l'uscita del tunnel: la vista resta trasparente
	# guscio seconda cella (parete di fondo e laterali) e tamponi esterni della parete destra
	_box(st, Vector3(SX1 + 0.35, SH * 0.5, (SZ0 + SZ1) * 0.5), Vector3(0.4, SH + 0.8, SZ1 - SZ0 + 1.0))
	_box(st, Vector3((X1 + SX1) * 0.5, SH * 0.5, SZ0 - 0.35), Vector3(SX1 - X1 + 1.0, SH + 0.8, 0.4))
	_box(st, Vector3((X1 + SX1) * 0.5, SH * 0.5, SZ1 + 0.35), Vector3(SX1 - X1 + 1.0, SH + 0.8, 0.4))
	_box(st, Vector3(X1 + 0.35, H * 0.5, (Z0 - 0.5 + SZ0 - 0.05) * 0.5), Vector3(0.4, H + 0.8, SZ0 - 0.05 - (Z0 - 0.5)))
	_box(st, Vector3(X1 + 0.35, H * 0.5, (SZ1 + 0.05 + Z1 + 0.5) * 0.5), Vector3(0.4, H + 0.8, Z1 + 0.5 - SZ1 - 0.05))
	var m := _mat(Color(0.16, 0.13, 0.10))
	_aggiungi(st, "InvolucroEsterno", m)


# ================================================================ prima persona / ingresso-uscita
func _aggiorna_pannello_uscita() -> void:
	if _mat_uscita == null or _pannello_uscita == null or _player == null or not is_instance_valid(_player):
		return
	var lp := to_local(_player.global_position + Vector3(0.0, 0.8, 0.0))
	var d := lp.distance_to(Vector3(TUN_X_EXT, TUN_H * 0.5, TUN_Z))
	var a := clampf((d - 0.9) / 1.6, 0.0, 1.0)
	_mat_uscita.albedo_color.a = a
	_pannello_uscita.visible = a > 0.02


func contiene_player(pos_globale: Vector3) -> bool:
	var p := to_local(pos_globale)
	return p.x > TUN_X_EXT - 0.7 and p.x < SX1 + 0.9 and p.z > Z0 - 0.7 and p.z < Z1 + 0.7 and p.y > -1.5 and p.y < H + 1.2


func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
		if _player == null:
			return
	_aggiorna_pannello_uscita()
	var crawling := bool(_player.get("crawling"))
	var front := Vector2(esterno_fx, esterno_fz)
	if not _dentro:
		var pp := _player.global_position
		var dx := pp.x - esterno_x
		var dz := pp.z - esterno_z
		var signed := dx * front.x + dz * front.y
		var laterale := absf(dx * (-front.y) + dz * front.x)
		# questo interno gestisce il giocatore solo se e' vicino alla propria tomba
		if absf(signed) > 4.5 or laterale > 4.5 or absf(pp.y - esterno_y) > 3.0:
			return
		if not crawling:
			if _cooldown <= 0.0 and laterale < 1.25 and signed > -0.2 and signed < 1.45 and absf(pp.y - esterno_y) < 0.8:
				_player.call("imposta_strisciamento", true)
		else:
			if _cooldown <= 0.0 and laterale < 0.90 and signed > -0.25 and signed < 0.80:
				_entra_nel_tunnel()
			elif signed > 2.1 or signed < -1.0:
				_player.call("imposta_strisciamento", false)
		return
	var lp := to_local(_player.global_position)
	if not crawling:
		if lp.x < X0 + 0.95 and absf(lp.z - TUN_Z) < 0.95 and _cooldown <= 0.0:
			_player.call("imposta_strisciamento", true)
	else:
		if lp.x < TUN_X_EXT + 0.55 and _cooldown <= 0.0:
			_esci_fuori()
		elif lp.x > X0 + 0.68:
			_player.call("imposta_strisciamento", false)


func _entra_nel_tunnel() -> void:
	_cooldown = 0.9
	_dentro = true
	_player.global_position = to_global(Vector3(TUN_X_EXT + 0.75, 0.06, TUN_Z))
	_player.velocity = Vector3.ZERO
	_orienta_player(Vector2(1.0, 0.0))
	_player.call("imposta_strisciamento", true)
	_player.call("imposta_prima_persona", true)


func _esci_fuori() -> void:
	_cooldown = 0.9
	_dentro = false
	var front := Vector3(esterno_fx, 0.0, esterno_fz)
	_player.global_position = Vector3(esterno_x, esterno_y + 0.08, esterno_z) + front * 1.15
	_player.velocity = Vector3.ZERO
	_orienta_player(Vector2(esterno_fx, esterno_fz))
	_player.call("imposta_prima_persona", false)
	_player.call("imposta_strisciamento", true)


func _orienta_player(dir: Vector2) -> void:
	var yaw := atan2(-dir.x, -dir.y)
	_player.set("yaw", yaw)
	var piv := _player.get_node_or_null("CameraPivot") as Node3D
	if piv != null:
		piv.rotation.y = yaw
	var vis := _player.get_node_or_null("Visual") as Node3D
	if vis != null:
		vis.rotation.y = yaw
