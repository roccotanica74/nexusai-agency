extends Node3D

## Interno della seconda Domus de Janas (Tomba delle Fate):
## camera sepolcrale scolpita nella roccia, ricostruita dalla foto di riferimento:
## sala rettangolare con pilastro centrale, soffitto a travi e pannelli dipinti,
## falsa porta sulla parete di fondo, falsa porta incorniciata sulla parete destra,
## nicchia alta a destra, pavimento con bacino circolare a gradoni concentrici.
## Ingresso/uscita: tunnel basso (strisciando) dal portello rettangolare a destra.

const TEX_ROCCIA := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const TEX_ROCCIA_NOR := preload("res://assets/textures/spiaggia/roccia_rosata_normal.jpg")
const TEX_ROCCIA_R := preload("res://assets/textures/spiaggia/roccia_rosata_rough.jpg")

const X0 := -3.6
const X1 := 3.6
const Z0 := -4.4
const Z1 := 4.4
const H := 2.9
const TUN_X := -2.3
const TUN_W := 1.15
const TUN_H := 0.90
const TUN_Z1 := 6.4
const TUN_X0 := TUN_X - TUN_W * 0.5
const TUN_X1 := TUN_X + TUN_W * 0.5
const BACINO_X := 0.55
const BACINO_Z := 1.9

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
var _mat_rilievo: StandardMaterial3D
var _mat_pannello_rosso: StandardMaterial3D
var _mat_pannello_scuro: StandardMaterial3D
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
	_fisica.name = "CollisioneInternoDomus"
	_fisica.collision_layer = 1
	_fisica.collision_mask = 0
	add_child(_fisica)
	_costruisci_pavimento()
	_costruisci_muri()
	_costruisci_soffitto()
	_costruisci_pilastro()
	_costruisci_stele()
	_costruisci_falsa_porta_destra()
	_costruisci_nicchia()
	_costruisci_panca()
	_costruisci_rilievi()
	_costruisci_tunnel()
	_costruisci_involucro()
	PintadereMondo.popola_interno(self, [
		Vector3(-2.4, 0.05, -2.4),
		Vector3(2.6, 0.05, -3.0),
		Vector3(-2.4, 0.05, 1.6),
	])
	# Nessuna luce fissa: la camera e' buia e serve la torcia accesa per vedere.


func _muro_materials() -> void:
	_mat_muro = _mat(Color(0.62, 0.43, 0.27), 1.0)
	_mat_muro_scuro = _mat(Color(0.30, 0.24, 0.18), 1.0)
	_mat_pietra = _mat(Color(0.74, 0.53, 0.33), 1.0)
	_mat_pietra_scura = _mat(Color(0.42, 0.32, 0.24), 1.0)
	_mat_pav = _mat(Color(0.72, 0.63, 0.51), 1.0)
	_mat_pav.vertex_color_use_as_albedo = true
	_mat_soffitto = _mat(Color(0.34, 0.27, 0.21), 1.0)
	_mat_trave = _mat(Color(0.58, 0.40, 0.24), 1.0)
	_mat_trave_rosso = _mat(Color(0.55, 0.15, 0.09), 1.0)
	_mat_trave_nero = _mat(Color(0.095, 0.082, 0.074), 1.0)
	_mat_rilievo = _mat(Color(0.86, 0.67, 0.43), 1.0)
	_mat_pannello_rosso = _mat(Color(0.52, 0.20, 0.13), 1.0)
	_mat_pannello_scuro = _mat(Color(0.28, 0.21, 0.17), 1.0)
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
	# orienta automaticamente i vertici in modo che la faccia frontale (Godot) guardi lungo n
	var cr := (p1 - p0).cross(p2 - p0)
	if cr.dot(n) < 0.0:
		var tmp := p1
		p1 = p3
		p3 = tmp
	var u0: Vector2 = _uv_auto(p0, n, scala)
	var u1: Vector2 = _uv_auto(p1, n, scala)
	var u2: Vector2 = _uv_auto(p2, n, scala)
	var u3: Vector2 = _uv_auto(p3, n, scala)
	# inversione per l'avvolgimento orario di Godot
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


func _col_box(centro: Vector3, size: Vector3, genitore: Node = null) -> void:
	var f := BoxShape3D.new()
	f.size = size
	var cs := CollisionShape3D.new()
	cs.shape = f
	cs.position = centro
	var par: Node = genitore if genitore != null else _fisica
	par.add_child(cs)


# ================================================================ pavimento e bacino
func _costruisci_pavimento() -> void:
	var st := _st()
	var seg := 56
	var colori_anelli: Array = [
		Color(0.90, 0.84, 0.74), Color(0.72, 0.66, 0.56), Color(0.84, 0.77, 0.65),
		Color(0.58, 0.52, 0.43), Color(0.70, 0.64, 0.53), Color(0.42, 0.38, 0.32),
	]
	var raggi: Array = [1.55, 1.36, 1.15, 0.92, 0.68, 0.42, 0.25]
	var quote: Array = [0.0, -0.045, -0.09, -0.14, -0.19, -0.25, -0.27]
	var cbase := Vector2(BACINO_X, BACINO_Z)
	# fascia esterna: dal bordo del bacino al perimetro della stanza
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
	# anelli concentrici del bacino (leggeri pendii percorribili)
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
	# fondo del pozzetto centrale, chiuso e scuro (nessun foro verso l'esterno)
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
	# collisione piana del tunnel antistante
	_col_box(Vector3(TUN_X, -0.15, (Z1 + TUN_Z1) * 0.5), Vector3(TUN_W + 0.4, 0.3, TUN_Z1 - Z1 + 0.2))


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


# ================================================================ muri, fasce e zoccolo scuro
func _costruisci_muri() -> void:
	var st := _st()
	# parete sinistra
	_quad(st, Vector3(X0, 0, Z0), Vector3(X0, 0, Z1), Vector3(X0, H, Z1), Vector3(X0, H, Z0), Vector3(1, 0, 0))
	# parete destra con foro per la nicchia alta (z 2.10..2.95, y 1.55..2.35)
	var nz0 := 2.10
	var nz1 := 2.95
	var ny0 := 1.55
	var ny1 := 2.35
	_quad(st, Vector3(X1, 0, Z0), Vector3(X1, 0, nz0), Vector3(X1, H, nz0), Vector3(X1, H, Z0), Vector3(-1, 0, 0))
	_quad(st, Vector3(X1, 0, nz1), Vector3(X1, 0, Z1), Vector3(X1, H, Z1), Vector3(X1, H, nz1), Vector3(-1, 0, 0))
	_quad(st, Vector3(X1, 0, nz0), Vector3(X1, 0, nz1), Vector3(X1, ny0, nz1), Vector3(X1, ny0, nz0), Vector3(-1, 0, 0))
	_quad(st, Vector3(X1, ny1, nz0), Vector3(X1, ny1, nz1), Vector3(X1, H, nz1), Vector3(X1, H, nz0), Vector3(-1, 0, 0))
	# parete di fondo
	_quad(st, Vector3(X0, 0, Z0), Vector3(X1, 0, Z0), Vector3(X1, H, Z0), Vector3(X0, H, Z0), Vector3(0, 0, 1))
	# parete antistante con apertura del tunnel (x TUN_X0..TUN_X1, y 0..TUN_H)
	_quad(st, Vector3(X0, 0, Z1), Vector3(TUN_X0, 0, Z1), Vector3(TUN_X0, H, Z1), Vector3(X0, H, Z1), Vector3(0, 0, -1))
	_quad(st, Vector3(TUN_X1, 0, Z1), Vector3(X1, 0, Z1), Vector3(X1, H, Z1), Vector3(TUN_X1, H, Z1), Vector3(0, 0, -1))
	_quad(st, Vector3(TUN_X0, TUN_H, Z1), Vector3(TUN_X1, TUN_H, Z1), Vector3(TUN_X1, H, Z1), Vector3(TUN_X0, H, Z1), Vector3(0, 0, -1))
	_aggiungi(st, "MuriCamera", _mat_muro)
	# zoccolo/fascia scura in basso (come nella foto)
	var stz := _st()
	var hz := 0.92
	_quad(stz, Vector3(X0 + 0.012, 0.05, Z0), Vector3(X0 + 0.012, 0.05, Z1), Vector3(X0 + 0.012, hz, Z1), Vector3(X0 + 0.012, hz, Z0), Vector3(1, 0, 0), 0.5, Color(0.75, 0.7, 0.65))
	_quad(stz, Vector3(X1 - 0.012, 0.05, Z0), Vector3(X1 - 0.012, 0.05, nz0), Vector3(X1 - 0.012, hz, nz0), Vector3(X1 - 0.012, hz, Z0), Vector3(-1, 0, 0), 0.5, Color(0.75, 0.7, 0.65))
	_quad(stz, Vector3(X1 - 0.012, 0.05, nz1), Vector3(X1 - 0.012, 0.05, Z1), Vector3(X1 - 0.012, hz, Z1), Vector3(X1 - 0.012, hz, nz1), Vector3(-1, 0, 0), 0.5, Color(0.75, 0.7, 0.65))
	_quad(stz, Vector3(X0 + 0.012, 0.05, Z0 + 0.012), Vector3(X1 - 0.012, 0.05, Z0 + 0.012), Vector3(X1 - 0.012, hz, Z0 + 0.012), Vector3(X0 + 0.012, hz, Z0 + 0.012), Vector3(0, 0, 1), 0.5, Color(0.75, 0.7, 0.65))
	_quad(stz, Vector3(X0 + 0.012, 0.05, Z1 - 0.012), Vector3(TUN_X0, 0.05, Z1 - 0.012), Vector3(TUN_X0, hz, Z1 - 0.012), Vector3(X0 + 0.012, hz, Z1 - 0.012), Vector3(0, 0, -1), 0.5, Color(0.75, 0.7, 0.65))
	_quad(stz, Vector3(TUN_X1, 0.05, Z1 - 0.012), Vector3(X1 - 0.012, 0.05, Z1 - 0.012), Vector3(X1 - 0.012, hz, Z1 - 0.012), Vector3(TUN_X1, hz, Z1 - 0.012), Vector3(0, 0, -1), 0.5, Color(0.75, 0.7, 0.65))
	var mz := _mat_muro_scuro.duplicate() as StandardMaterial3D
	mz.vertex_color_use_as_albedo = true
	_aggiungi(stz, "ZoccoloScuro", mz, false)
	# fasce orizzontali scavate sulle pareti
	var stb := _st()
	for yb in [1.55, 1.72, 1.89, 2.06]:
		_box(stb, Vector3(0.0, float(yb), Z0 + 0.05), Vector3(X1 - X0 - 0.1, 0.06, 0.10))
	for yb in [1.68, 1.86, 2.04, 2.22]:
		_box(stb, Vector3(X1 - 0.05, float(yb), 0.0), Vector3(0.10, 0.06, Z1 - Z0 - 0.15))
		_box(stb, Vector3(X0 + 0.05, float(yb), 0.0), Vector3(0.10, 0.06, Z1 - Z0 - 0.15))
	_aggiungi(stb, "FascePareti", _mat_pietra, false)
	# collisioni muri, soffitto, terreno stanza
	_col_box(Vector3(X0 - 0.2, H * 0.5, 0.0), Vector3(0.4, H + 0.4, Z1 - Z0 + 0.8))
	_col_box(Vector3(X1 + 0.2, H * 0.5, 0.0), Vector3(0.4, H + 0.4, Z1 - Z0 + 0.8))
	_col_box(Vector3(0.0, H * 0.5, Z0 - 0.2), Vector3(X1 - X0 + 0.8, H + 0.4, 0.4))
	_col_box(Vector3(0.0, H + 0.15, 0.0), Vector3(X1 - X0 + 0.8, 0.3, Z1 - Z0 + 0.8))
	# parete antistante a segmenti attorno al tunnel
	var sx := TUN_X0 - X0
	_col_box(Vector3((X0 + TUN_X0) * 0.5, H * 0.5, Z1 + 0.2), Vector3(sx, H + 0.4, 0.4))
	var dx := X1 - TUN_X1
	_col_box(Vector3((TUN_X1 + X1) * 0.5, H * 0.5, Z1 + 0.2), Vector3(dx, H + 0.4, 0.4))
	_col_box(Vector3(TUN_X, (TUN_H + H) * 0.5, Z1 + 0.2), Vector3(TUN_W, H - TUN_H, 0.4))


# ================================================================ soffitto a travi e pannelli
func _costruisci_soffitto() -> void:
	# soffitto a travi fitte secondo la foto del tetto:
	# una trave centrale longitudinale (lungo Z) e tante travi trasversali vicine,
	# alternate ROSSE e NERE, su entrambi i lati della trave centrale.
	var st := _st()
	_quad(st, Vector3(X0, H, Z0), Vector3(X1, H, Z0), Vector3(X1, H, Z1), Vector3(X0, H, Z1), Vector3(0, -1, 0), 0.5)
	_aggiungi(st, "SoffittoBase", _mat_soffitto)
	var st_centrale := _st()
	var st_rossa := _st()
	var st_nera := _st()
	# trave centrale in pietra/legno scuro, sporgente e continua dal fondo all'ingresso
	_box(st_centrale, Vector3(0.0, H - 0.14, 0.0), Vector3(0.34, 0.28, Z1 - Z0 - 0.12), 0.6)
	_box(st_centrale, Vector3(0.0, H - 0.04, Z0 + 0.38), Vector3(0.62, 0.14, 0.42), 0.6)
	_box(st_centrale, Vector3(0.0, H - 0.04, Z1 - 0.38), Vector3(0.62, 0.14, 0.42), 0.6)
	_aggiungi(st_centrale, "TraveCentrale", _mat_pietra_scura)
	# travi trasversali fitte (~0,58 m), spezzate a sinistra e destra della centrale
	var mezzi := 0.17
	var larghezza_lato := (X1 - X0) * 0.5 - 0.12 - mezzi
	var n_travi := 13
	var passo := (Z1 - Z0 - 0.9) / float(n_travi - 1)
	for i in range(n_travi):
		var zt := Z0 + 0.45 + float(i) * passo
		var dst := st_rossa if i % 2 == 0 else st_nera
		var x_sx := (X0 + 0.12 + (-mezzi)) * 0.5
		var x_dx := (mezzi + X1 - 0.12) * 0.5
		_box(dst, Vector3(x_sx, H - 0.09, zt), Vector3(larghezza_lato, 0.18, 0.17), 0.6)
		_box(dst, Vector3(x_dx, H - 0.09, zt), Vector3(larghezza_lato, 0.18, 0.17), 0.6)
	# cornice perimetrale
	var st_cornice := _st()
	_box(st_cornice, Vector3(0.0, H - 0.08, Z0 + 0.12), Vector3(X1 - X0, 0.16, 0.26), 0.55)
	_box(st_cornice, Vector3(0.0, H - 0.08, Z1 - 0.12), Vector3(X1 - X0, 0.16, 0.26), 0.55)
	_box(st_cornice, Vector3(X0 + 0.12, H - 0.08, 0.0), Vector3(0.26, 0.16, Z1 - Z0), 0.55)
	_box(st_cornice, Vector3(X1 - 0.12, H - 0.08, 0.0), Vector3(0.26, 0.16, Z1 - Z0), 0.55)
	_aggiungi(st_cornice, "CorniceSoffitto", _mat_trave_nero)
	_aggiungi(st_rossa, "TraviRosse", _mat_trave_rosso)
	_aggiungi(st_nera, "TraviNere", _mat_trave_nero)


# ================================================================ pilastro centrale
func _costruisci_pilastro() -> void:
	var st := _st()
	var px := 0.0
	var pz := -0.15
	_box(st, Vector3(px, 1.34, pz), Vector3(0.62, 2.68, 0.62), 0.6)
	_box(st, Vector3(px, 0.09, pz), Vector3(0.86, 0.18, 0.86), 0.6)
	_box(st, Vector3(px, 2.58, pz), Vector3(0.82, 0.22, 0.82), 0.6)
	_aggiungi(st, "Pilastro", _mat_pietra)
	var sts := _st()
	_box(sts, Vector3(px, 0.86, pz), Vector3(0.635, 0.62, 0.635), 0.6)
	_aggiungi(sts, "PilastroMacchia", _mat_pietra_scura, false)
	_col_box(Vector3(px, 1.35, pz), Vector3(0.72, 2.7, 0.72))


# ================================================================ stele / falsa porta di fondo
func _cornice_4(st: SurfaceTool, centro: Vector3, larghezza: float, altezza: float, buco_w: float, buco_h: float, piano: String, spessore: float, coord: float) -> void:
	# piano "z": cornice parallela a XY, sporge lungo Z fino a coord
	# piano "x": cornice parallela a ZY, sporge lungo X fino a coord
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


func _costruisci_stele() -> void:
	var st := _st()
	var cx := -1.25
	var cy := 1.18
	# tre cornici concentriche digradanti verso l'interno
	_cornice_4(st, Vector3(cx, cy, Z0), 2.0, 2.16, 1.35, 1.42, "z", 0.20, Z0 + 0.08)
	_cornice_4(st, Vector3(cx, cy, Z0), 1.62, 1.80, 1.02, 1.10, "z", 0.20, Z0 + 0.14)
	_cornice_4(st, Vector3(cx, cy, Z0), 1.28, 1.48, 0.72, 0.80, "z", 0.20, Z0 + 0.20)
	# panca/zoccolo alla base
	_box(st, Vector3(cx, 0.08, Z0 + 0.24), Vector3(2.1, 0.16, 0.48))
	_box(st, Vector3(cx, 0.22, Z0 + 0.10), Vector3(1.55, 0.12, 0.24))
	_aggiungi(st, "SteleFondo", _mat_pietra)
	# nicchia scura interna
	var stn := _st()
	_quad(stn, Vector3(cx - 0.38, cy - 0.42, Z0 + 0.21), Vector3(cx + 0.38, cy - 0.42, Z0 + 0.21), Vector3(cx + 0.38, cy + 0.42, Z0 + 0.21), Vector3(cx - 0.38, cy + 0.42, Z0 + 0.21), Vector3(0, 0, 1))
	_aggiungi(stn, "SteleNicchiaScura", _mat_buio, false)


# ================================================================ falsa porta sulla parete destra
func _costruisci_falsa_porta_destra() -> void:
	var st := _st()
	var cz := 0.45
	var cy := 1.16
	_cornice_4(st, Vector3(X1, cy, cz), 2.0, 2.12, 1.34, 1.38, "x", 0.20, X1 - 0.08)
	_cornice_4(st, Vector3(X1, cy, cz), 1.64, 1.78, 1.0, 1.06, "x", 0.20, X1 - 0.14)
	_cornice_4(st, Vector3(X1, cy, cz), 1.28, 1.46, 0.70, 0.78, "x", 0.20, X1 - 0.20)
	# soglia sporgente
	_box(st, Vector3(X1 - 0.20, 0.07, cz), Vector3(0.42, 0.14, 1.95))
	_box(st, Vector3(X1 - 0.08, 0.20, cz), Vector3(0.24, 0.12, 1.5))
	_aggiungi(st, "FalsaPortaDestra", _mat_pietra)
	# pannello interno (porta bloccata) leggermente rientrato e piu' scuro
	var stp := _st()
	_box(stp, Vector3(X1 - 0.27, cy, cz), Vector3(0.08, 0.80, 0.74))
	_aggiungi(stp, "PannelloPortaDestra", _mat_pietra_scura)


# ================================================================ nicchia alta a destra
func _costruisci_nicchia() -> void:
	var st := _st()
	var nz0 := 2.10
	var nz1 := 2.95
	var ny0 := 1.55
	var ny1 := 2.35
	var xb := X1 + 0.46
	# pareti interne della nicchia
	_quad(st, Vector3(xb, ny0, nz0), Vector3(xb, ny0, nz1), Vector3(xb, ny1, nz1), Vector3(xb, ny1, nz0), Vector3(-1, 0, 0), 0.7, Color(0.82, 0.78, 0.72))
	_quad(st, Vector3(X1, ny0, nz0), Vector3(xb, ny0, nz0), Vector3(xb, ny0, nz1), Vector3(X1, ny0, nz1), Vector3(0, 1, 0), 0.7, Color(0.95, 0.9, 0.82))
	_quad(st, Vector3(X1, ny1, nz0), Vector3(xb, ny1, nz0), Vector3(xb, ny1, nz1), Vector3(X1, ny1, nz1), Vector3(0, -1, 0), 0.7, Color(0.65, 0.6, 0.55))
	_quad(st, Vector3(X1, ny0, nz0), Vector3(xb, ny0, nz0), Vector3(xb, ny1, nz0), Vector3(X1, ny1, nz0), Vector3(0, 0, 1), 0.7, Color(0.78, 0.72, 0.65))
	_quad(st, Vector3(X1, ny0, nz1), Vector3(xb, ny0, nz1), Vector3(xb, ny1, nz1), Vector3(X1, ny1, nz1), Vector3(0, 0, -1), 0.7, Color(0.78, 0.72, 0.65))
	var mn := _mat_muro.duplicate() as StandardMaterial3D
	mn.vertex_color_use_as_albedo = true
	mn.albedo_color = Color(0.62, 0.50, 0.38)
	_aggiungi(st, "NicchiaAlta", mn)
	# cornice e davanzale della nicchia
	var stc := _st()
	_box(stc, Vector3(X1 - 0.10, ny0 - 0.05, (nz0 + nz1) * 0.5), Vector3(0.28, 0.10, nz1 - nz0 + 0.24))
	_box(stc, Vector3(X1 - 0.08, ny1 + 0.05, (nz0 + nz1) * 0.5), Vector3(0.22, 0.10, nz1 - nz0 + 0.24))
	_box(stc, Vector3(X1 - 0.08, (ny0 + ny1) * 0.5, nz0 - 0.06), Vector3(0.22, ny1 - ny0, 0.12))
	_box(stc, Vector3(X1 - 0.08, (ny0 + ny1) * 0.5, nz1 + 0.06), Vector3(0.22, ny1 - ny0, 0.12))
	_aggiungi(stc, "CorniceNicchia", _mat_pietra)


# ================================================================ panca/banco sulla sinistra
func _costruisci_panca() -> void:
	var st := _st()
	_box(st, Vector3(X0 + 0.34, 0.26, 1.1), Vector3(0.68, 0.52, 4.4), 0.65)
	_aggiungi(st, "BancoSinistra", _mat_muro)
	_col_box(Vector3(X0 + 0.34, 0.26, 1.1), Vector3(0.7, 0.52, 4.4))


# ================================================================ tunnel di ingresso/uscita
func _costruisci_tunnel() -> void:
	var st := _st()
	var zc := (Z1 + TUN_Z1) * 0.5
	var lz := TUN_Z1 - Z1
	# pareti laterali, soffitto basso e fondo chiuso del tunnel
	_quad(st, Vector3(TUN_X0, 0, Z1), Vector3(TUN_X0, 0, TUN_Z1), Vector3(TUN_X0, TUN_H, TUN_Z1), Vector3(TUN_X0, TUN_H, Z1), Vector3(1, 0, 0), 0.7)
	_quad(st, Vector3(TUN_X1, 0, Z1), Vector3(TUN_X1, 0, TUN_Z1), Vector3(TUN_X1, TUN_H, TUN_Z1), Vector3(TUN_X1, TUN_H, Z1), Vector3(-1, 0, 0), 0.7)
	_quad(st, Vector3(TUN_X0, TUN_H, Z1), Vector3(TUN_X1, TUN_H, Z1), Vector3(TUN_X1, TUN_H, TUN_Z1), Vector3(TUN_X0, TUN_H, TUN_Z1), Vector3(0, -1, 0), 0.7)
	# pavimento del tunnel
	_quad(st, Vector3(TUN_X0, 0.0, Z1), Vector3(TUN_X1, 0.0, Z1), Vector3(TUN_X1, 0.0, TUN_Z1), Vector3(TUN_X0, 0.0, TUN_Z1), Vector3.UP, 0.6, Color(0.70, 0.64, 0.55))
	var mt := _mat_muro.duplicate() as StandardMaterial3D
	mt.vertex_color_use_as_albedo = true
	mt.albedo_color = Color(0.48, 0.37, 0.27, 1.0)
	_aggiungi(st, "TunnelBasso", mt)
	# fondo del tunnel separato e trasparente vicino all'uscita (non un pannello fisso)
	var mp := mt.duplicate() as StandardMaterial3D
	mp.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_uscita_domus(mp)
	var stp := _st()
	_quad(stp, Vector3(TUN_X0, 0, TUN_Z1), Vector3(TUN_X1, 0, TUN_Z1), Vector3(TUN_X1, TUN_H, TUN_Z1), Vector3(TUN_X0, TUN_H, TUN_Z1), Vector3(0, 0, -1), 0.7)
	_pannello_uscita = _aggiungi(stp, "PannelloUscitaTunnel", mp)
	# cornice in pietra attorno all'imbocco del tunnel nella stanza
	var stc := _st()
	_box(stc, Vector3(TUN_X0 - 0.09, TUN_H * 0.5, Z1 - 0.30), Vector3(0.18, TUN_H + 0.18, 0.62))
	_box(stc, Vector3(TUN_X1 + 0.09, TUN_H * 0.5, Z1 - 0.30), Vector3(0.18, TUN_H + 0.18, 0.62))
	_box(stc, Vector3(TUN_X, TUN_H + 0.09, Z1 - 0.30), Vector3(TUN_W + 0.36, 0.18, 0.62))
	_aggiungi(stc, "CorniceTunnel", _mat_pietra)
	# collisioni tunnel
	var cx := (TUN_X0 + TUN_X1) * 0.5
	_col_box(Vector3(TUN_X0 - 0.1, 1.0, zc), Vector3(0.2, 2.2, lz + 0.5))
	_col_box(Vector3(TUN_X1 + 0.1, 1.0, zc), Vector3(0.2, 2.2, lz + 0.5))
	_col_box(Vector3(TUN_X, TUN_H + 0.1, zc), Vector3(TUN_W + 0.6, 0.2, lz + 0.5))
	_col_box(Vector3(TUN_X, 1.0, TUN_Z1 + 0.15), Vector3(TUN_W + 0.6, 2.2, 0.3))


# ================================================================ simboli ad alto rilievo sulle pareti
func _rilievo_segmento(st: SurfaceTool, a: Vector3, b: Vector3, n: Vector3, larghezza: float, altezza: float) -> void:
	var d := b - a
	if d.length() < 0.0005:
		return
	var dir := d.normalized()
	var side := dir.cross(n).normalized()
	if side.length() < 0.001:
		side = Vector3.RIGHT
	var hw := larghezza * 0.5
	var off := n * 0.006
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


func _polilinea_rilievo(st: SurfaceTool, punti: Array, n: Vector3, larghezza: float, altezza: float) -> void:
	for i in range(punti.size() - 1):
		var a: Vector3 = punti[i]
		var b: Vector3 = punti[i + 1]
		_rilievo_segmento(st, a, b, n, larghezza, altezza)


func _spirale_rilievo(st: SurfaceTool, base: Vector3, uax: Vector3, n: Vector3, cu: float, cv: float, raggio: float, giri: float, larg: float = 0.085, alt: float = 0.075) -> void:
	var passi := int(giri * 26.0)
	var punti: Array = []
	for k in range(passi + 1):
		var t := float(k) / float(passi)
		var ang := t * giri * TAU
		var r := raggio * (0.10 + 0.90 * t)
		punti.append(base + uax * (cu + cos(ang) * r) + Vector3.UP * (cv + sin(ang) * r))
	_polilinea_rilievo(st, punti, n, larg, alt)
	# borchia centrale
	var c := base + uax * cu + Vector3.UP * cv
	for k in range(8):
		var a0 := TAU * float(k) / 8.0
		var a1 := TAU * float(k + 1) / 8.0
		var p0 := c
		var p1 := c + uax * cos(a0) * raggio * 0.10 + Vector3.UP * sin(a0) * raggio * 0.10
		var p2 := c + uax * cos(a1) * raggio * 0.10 + Vector3.UP * sin(a1) * raggio * 0.10
		_rilievo_segmento(st, p0, p1, n, 0.07, alt)
		_rilievo_segmento(st, p1, p2, n, 0.07, alt)


func _segno_x_rilievo(st: SurfaceTool, base: Vector3, uax: Vector3, n: Vector3, cu: float, cv: float, w: float, h: float, larg: float = 0.09, alt: float = 0.075) -> void:
	# motivo a "X" con estremita' ricurve, come nella foto dei simboli rupestri
	for verso in [-1.0, 1.0]:
		var sg: float = verso
		var punti: Array = []
		for k in range(15):
			var t := float(k) / 14.0
			var u := lerpf(-w * 0.5, w * 0.5, t)
			var v := lerpf(h * 0.5, -h * 0.5, t) + sg * 0.10 * h * sin(t * PI)
			# leggera curvatura verso l'alto alle estremita'
			v += 0.06 * h * pow(absf(t - 0.5) * 2.0, 2.0)
			punti.append(base + uax * (cu + u * sg) + Vector3.UP * (cv + v))
		_polilinea_rilievo(st, punti, n, larg, alt)
		# archetti terminali
		for est in [-1.0, 1.0]:
			var se: float = est
			var arc: Array = []
			var cxu := cu + se * w * 0.5 * sg
			var cvv := cv + se * h * 0.5
			for k in range(7):
				var a := deg_to_rad(-70.0 + 140.0 * float(k) / 6.0)
				arc.append(base + uax * (cxu + cos(a) * w * 0.12 * sg) + Vector3.UP * (cvv + sin(a) * h * 0.10))
			_polilinea_rilievo(st, arc, n, larg * 0.75, alt * 0.9)


func _fregio_occhi_rilievo(st: SurfaceTool, base: Vector3, uax: Vector3, n: Vector3, cu: float, cv: float, larghezza: float, altezza: float) -> void:
	# motivo a doppia spirale/occhi semisferici affiancati con fascia inferiore
	for lato in [-1.0, 1.0]:
		var sg: float = lato
		var cxu := cu + sg * larghezza * 0.24
		for gi in range(3):
			var rr := larghezza * 0.21 * (1.0 - float(gi) * 0.27)
			var arco: Array = []
			for k in range(25):
				var a := PI * float(k) / 24.0
				arco.append(base + uax * (cxu + cos(a) * rr) + Vector3.UP * (cv + sin(a) * rr * (altezza / larghezza) * 1.7))
			_polilinea_rilievo(st, arco, n, 0.075, 0.07)
		# coppella centrale
		var cc := base + uax * cxu + Vector3.UP * (cv + altezza * 0.10)
		for k in range(9):
			var a0 := TAU * float(k) / 8.0
			var a1 := TAU * float(k + 1) / 8.0
			var p0 := cc + uax * cos(a0) * larghezza * 0.055 + Vector3.UP * sin(a0) * larghezza * 0.055
			var p1 := cc + uax * cos(a1) * larghezza * 0.055 + Vector3.UP * sin(a1) * larghezza * 0.055
			_rilievo_segmento(st, p0, p1, n, 0.07, 0.07)
	# fascia orizzontale sotto i due motivi
	_rilievo_segmento(st, base + uax * (cu - larghezza * 0.55) + Vector3.UP * (cv - altezza * 0.08), base + uax * (cu + larghezza * 0.55) + Vector3.UP * (cv - altezza * 0.08), n, 0.085, 0.07)


func _costruisci_rilievi() -> void:
	var st := _st()
	# parete sinistra (normale +X): segno a X e doppia spirale
	var bl := Vector3(X0 + 0.008, 0.0, 0.0)
	var ul := Vector3(0.0, 0.0, 1.0)
	var nl := Vector3(1.0, 0.0, 0.0)
	_segno_x_rilievo(st, bl, ul, nl, -3.15, 1.62, 0.82, 0.86)
	_spirale_rilievo(st, bl, ul, nl, -2.05, 1.62, 0.38, 2.6)
	_spirale_rilievo(st, bl, ul, nl, -1.15, 1.62, 0.38, 2.6)
	_fregio_occhi_rilievo(st, bl, ul, nl, 1.30, 2.05, 2.0, 0.78)
	# parete di fondo (normale +Z): spirale e segno a X a destra della stele
	var bb := Vector3(0.0, 0.0, Z0 + 0.008)
	var ub := Vector3(1.0, 0.0, 0.0)
	var nb := Vector3(0.0, 0.0, 1.0)
	_spirale_rilievo(st, bb, ub, nb, 0.72, 1.62, 0.37, 2.6)
	_segno_x_rilievo(st, bb, ub, nb, 2.15, 1.62, 0.82, 0.86)
	# parete destra (normale -X): fregio a doppio semicerchio verso il fondo
	var bd := Vector3(X1 - 0.008, 0.0, 0.0)
	var ud := Vector3(0.0, 0.0, 1.0)
	var nd := Vector3(-1.0, 0.0, 0.0)
	_fregio_occhi_rilievo(st, bd, ud, nd, -2.55, 1.92, 2.1, 0.80)
	_spirale_rilievo(st, bd, ud, nd, -1.15, 1.62, 0.36, 2.4)
	# parete antistante (normale -Z): doppia spirale a destra del tunnel
	var bf := Vector3(0.0, 0.0, Z1 - 0.008)
	var uf := Vector3(1.0, 0.0, 0.0)
	var nf := Vector3(0.0, 0.0, -1.0)
	_spirale_rilievo(st, bf, uf, nf, 0.15, 1.72, 0.40, 2.7)
	_spirale_rilievo(st, bf, uf, nf, 1.15, 1.72, 0.40, 2.7)
	_segno_x_rilievo(st, bf, uf, nf, 2.35, 1.70, 0.80, 0.86)
	_aggiungi(st, "SimboliAltoRilievo", _mat_rilievo)


# ================================================================ guscio esterno (blocca la luce solare)
func _costruisci_involucro() -> void:
	var st := _st()
	var mc := (Z1 + TUN_Z1) * 0.5
	var lz := TUN_Z1 - Z1
	# tetto spesso sopra il soffitto
	_box(st, Vector3(0.0, H + 0.25, 0.0), Vector3(X1 - X0 + 1.0, 0.4, Z1 - Z0 + 1.0))
	# pareti esterne spesse
	_box(st, Vector3(X0 - 0.35, H * 0.5, 0.0), Vector3(0.4, H + 0.8, Z1 - Z0 + 1.0))
	_box(st, Vector3(X1 + 0.35, H * 0.5, 0.0), Vector3(0.4, H + 0.8, Z1 - Z0 + 1.0))
	_box(st, Vector3(0.0, H * 0.5, Z0 - 0.35), Vector3(X1 - X0 + 1.0, H + 0.8, 0.4))
	# parete antistante esterna, a segmenti attorno al tunnel
	var sx := (TUN_X0 - 0.05) - (X0 - 0.5)
	_box(st, Vector3((X0 - 0.5 + TUN_X0 - 0.05) * 0.5, H * 0.5, Z1 + 0.34), Vector3(sx, H + 0.8, 0.45))
	var dx := (X1 + 0.5) - (TUN_X1 + 0.05)
	_box(st, Vector3((TUN_X1 + 0.05 + X1 + 0.5) * 0.5, H * 0.5, Z1 + 0.34), Vector3(dx, H + 0.8, 0.45))
	var y_top := (TUN_H + H + 0.5) * 0.5
	_box(st, Vector3(TUN_X, y_top, Z1 + 0.34), Vector3(TUN_W + 0.16, H + 0.5 - TUN_H, 0.45))
	# guscio del tunnel basso
	_box(st, Vector3(TUN_X, TUN_H + 0.30, mc), Vector3(TUN_W + 1.0, 0.4, lz + 1.0))
	_box(st, Vector3(TUN_X0 - 0.36, 0.75, mc), Vector3(0.4, 1.6, lz + 1.0))
	_box(st, Vector3(TUN_X1 + 0.36, 0.75, mc), Vector3(0.4, 1.6, lz + 1.0))
	# niente tappo dietro l'uscita del tunnel: la vista resta trasparente
	var m := _mat(Color(0.16, 0.13, 0.10))
	_aggiungi(st, "InvolucroEsterno", m)


func mat_uscita_domus(mp: StandardMaterial3D) -> void:
	_mat_uscita = mp


func _aggiorna_pannello_uscita() -> void:
	if _mat_uscita == null or _pannello_uscita == null or _player == null or not is_instance_valid(_player):
		return
	var lp := to_local(_player.global_position + Vector3(0.0, 0.8, 0.0))
	var d := lp.distance_to(Vector3(TUN_X, TUN_H * 0.5, TUN_Z1))
	var a := clampf((d - 0.9) / 1.6, 0.0, 1.0)
	_mat_uscita.albedo_color.a = a
	_pannello_uscita.visible = a > 0.02


# ================================================================ camera / ingresso-uscita
func contiene_player(pos_globale: Vector3) -> bool:
	var p := to_local(pos_globale)
	return p.x > X0 - 0.6 and p.x < X1 + 0.8 and p.z > Z0 - 0.6 and p.z < TUN_Z1 + 0.5 and p.y > -1.5 and p.y < H + 1.0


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
		var dist := sqrt(dx * dx + dz * dz)
		# questo interno gestisce il giocatore solo se e' vicino alla propria tomba
		if absf(signed) > 4.5 or laterale > 4.5 or absf(pp.y - esterno_y) > 3.0:
			return
		if not crawling:
			if _cooldown <= 0.0 and laterale < 1.1 and signed > -0.2 and signed < 1.45 and absf(pp.y - esterno_y) < 0.8:
				_player.call("imposta_strisciamento", true)
		else:
			if _cooldown <= 0.0 and laterale < 0.75 and signed > -0.25 and signed < 0.75:
				_entra_nel_tunnel()
			elif signed > 2.1 or signed < -1.0:
				_player.call("imposta_strisciamento", false)
		return
	# il giocatore e' nell'ambiente interno
	var lp := to_local(_player.global_position)
	if not crawling:
		# avvicinandosi all'imbocco basso del tunnel si sdraia automaticamente
		if lp.z > 3.55 and absf(lp.x - TUN_X) < 0.95 and _cooldown <= 0.0:
			_player.call("imposta_strisciamento", true)
	else:
		if lp.z > TUN_Z1 - 0.62 and _cooldown <= 0.0:
			_esci_fuori()
		elif lp.z < 3.45 and not (absf(lp.x - TUN_X) < 0.8 and lp.z > 3.2 and false):
			# uscito dal tunnel nella sala: si rialza in piedi
			_player.call("imposta_strisciamento", false)


func _entra_nel_tunnel() -> void:
	_cooldown = 0.9
	_dentro = true
	var pos := to_global(Vector3(TUN_X, 0.06, TUN_Z1 - 0.65))
	_player.global_position = pos
	_player.velocity = Vector3.ZERO
	_orienta_player(Vector2(0.0, -1.0))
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
