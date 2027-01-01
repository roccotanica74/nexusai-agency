extends Node3D

## Interno visitabile del Pozzo Sacro Cristina (coordinate locali del modello):
## ingresso dall'apertura frontale (+Z) -> scala discendente -> camera circolare a tholos
## con corone di pietra, oculo, vasca con acqua turchese e sassi sul fondo.
## Costruzione fedele alle immagini di riferimento: blocchi rustici caldi, tholos a
## corbelle, cornice di lastre attorno alla vasca, scala in pietra.

const STONE := preload("res://assets/textures/well/pietra_nuraghe.png")
const STONE_NOR := preload("res://assets/textures/well/pietra_nuraghe_normal.png")
const POOL_BOTTOM := preload("res://assets/textures/well/pool_bottom.png")
const WATER_SHADER := preload("res://worlds/village/acqua_pozzo.gdshader")
const SHAFT_SHADER := preload("res://worlds/village/raggio_pozzo.gdshader")

# --- camera a tholos (sotto la torre del modello, centro locale z = -3.44)
const CH_Z := -3.44
const R_CH := 2.75
const Y_FLOOR := -4.4
const Y_SPRING := -2.25
const Y_APEX := -0.55
const OCULUS := 0.55
const Y_OPEN := -2.42
const APERTURA_HALF_BOTTOM := 0.80
const APERTURA_HALF_TOP := 0.58

# --- vasca
const R_POOL := 1.35
const R_POOL_EXT := 1.58
const RIM_TOP := -4.26
const POOL_BOTTOM_Y := -4.95
const WATER_Y := -4.30
const TILE := 2.2
const TILE_PAV := 1.9

# --- scala (dalla soglia del portale frontale giu' fino alla camera)
const Z_TOP := 4.62
const Y_TOP := 0.03
const Z_BOT := -0.69
const Y_BOT := -4.4
const CORR_HALF_W := 0.75
const CORR_WALL_T := 0.30
const N_STEP := 16
const STEP_FONDO := -4.85

var _mat_muro: StandardMaterial3D
var _mat_pav: StandardMaterial3D
var _mat_vasca: StandardMaterial3D
var _mat_fondo: StandardMaterial3D
var _mat_oculo: StandardMaterial3D
var _fisica: StaticBody3D
var _tex_oculo_giorno: ImageTexture = null
var _tex_oculo_notte: ImageTexture = null
var _luce_oculo: SpotLight3D = null
var _luce_calda: OmniLight3D = null
var _luce_portale: OmniLight3D = null
var _luci_scala: Array = []
var _mat_raggio: ShaderMaterial = null
var _raggio: MeshInstance3D = null
var _ciclo: Node = null
var _notte := 0.0
var _notte_oculo := -1.0


func _ready() -> void:
	add_to_group("limite_camera_pozzo")
	# stessa pietra dei nuraghi (colore e muschio/lichene), senza tinte aggiuntive
	_mat_muro = _nuovo_materiale(0.6, 0.95, Color(1.0, 1.0, 1.0))
	_mat_pav = _nuovo_materiale(0.5, 1.0, Color(0.86, 0.86, 0.84))
	_mat_vasca = _nuovo_materiale(0.45, 0.5, Color(0.58, 0.62, 0.58))
	_mat_fondo = StandardMaterial3D.new()
	_mat_fondo.albedo_texture = POOL_BOTTOM
	_mat_fondo.albedo_color = Color(0.95, 1.0, 0.96)
	_mat_fondo.roughness = 1.0
	_mat_fondo.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_fondo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mat_oculo = StandardMaterial3D.new()
	_mat_oculo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_oculo.albedo_color = Color(1.0, 1.0, 1.0)
	_mat_oculo.cull_mode = BaseMaterial3D.CULL_DISABLED
	# cielo dell'oculo: azzurro di giorno, stellato con luna piena di notte
	_tex_oculo_giorno = _crea_tex_oculo(true)
	_tex_oculo_notte = _crea_tex_oculo(false)
	_mat_oculo.albedo_texture = _tex_oculo_giorno

	_fisica = StaticBody3D.new()
	_fisica.name = "FisicaPozzo"
	_fisica.collision_layer = 1
	_fisica.collision_mask = 0
	add_child(_fisica)

	_costruisci_camera()
	_costruisci_scala()
	_costruisci_vasca()
	_costruisci_fonte_acqua()
	_costruisci_luci()
	PintadereMondo.popola_interno(self, [
		Vector3(1.95, Y_FLOOR + 0.05, CH_Z),
		Vector3(-1.95, Y_FLOOR + 0.05, CH_Z + 0.35),
		Vector3(0.0, Y_TOP + 0.05, 3.9),
	])


func _nuovo_materiale(normal_scale: float, rough: float, tinta: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = STONE
	m.albedo_color = tinta
	m.normal_enabled = true
	m.normal_texture = STONE_NOR
	m.normal_scale = normal_scale
	m.roughness = rough
	m.metallic = 0.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


# ---------------------------------------------------------------- helper mesh
func _quad(st: SurfaceTool, p1: Vector3, p2: Vector3, p3: Vector3, p4: Vector3,
		u1: Vector2, u2: Vector2, u3: Vector2, u4: Vector2, n: Vector3) -> void:
	# in Godot la faccia frontale e' oraria: garantisco che la normale della mesh
	# coincida con quella richiesta (altrimenti le luci interne non illuminano)
	if (p2 - p1).cross(p4 - p1).dot(n) > 0.0:
		var tp := p2
		p2 = p4
		p4 = tp
		var tu := u2
		u2 = u4
		u4 = tu
	st.set_normal(n); st.set_uv(u1); st.add_vertex(p1)
	st.set_normal(n); st.set_uv(u2); st.add_vertex(p2)
	st.set_normal(n); st.set_uv(u3); st.add_vertex(p3)
	st.set_normal(n); st.set_uv(u1); st.add_vertex(p1)
	st.set_normal(n); st.set_uv(u3); st.add_vertex(p3)
	st.set_normal(n); st.set_uv(u4); st.add_vertex(p4)


func _uv_asse(p: Vector3, n: Vector3, tile: float) -> Vector2:
	if absf(n.y) > 0.5:
		return Vector2(p.x / tile, p.z / tile)
	if absf(n.x) > 0.5:
		return Vector2(p.z / tile, p.y / tile)
	return Vector2(p.x / tile, p.y / tile)


func _quad_asse(st: SurfaceTool, p1: Vector3, p2: Vector3, p3: Vector3, p4: Vector3, n: Vector3, tile: float) -> void:
	_quad(st, p1, p2, p3, p4,
		_uv_asse(p1, n, tile), _uv_asse(p2, n, tile),
		_uv_asse(p3, n, tile), _uv_asse(p4, n, tile), n)


func _box_pietra(st: SurfaceTool, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, tile: float) -> void:
	# faccia alto (+Y)
	_quad_asse(st, Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3.UP, tile)
	# faccia basso (-Y)
	_quad_asse(st, Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x0, y0, z0), Vector3.DOWN, tile)
	# faccia fronte (+Z)
	_quad_asse(st, Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3(0.0, 0.0, 1.0), tile)
	# faccia retro (-Z)
	_quad_asse(st, Vector3(x1, y0, z0), Vector3(x0, y0, z0), Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(0.0, 0.0, -1.0), tile)
	# faccia destra (+X)
	_quad_asse(st, Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(1.0, 0.0, 0.0), tile)
	# faccia sinistra (-X)
	_quad_asse(st, Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x0, y1, z0), Vector3(-1.0, 0.0, 0.0), tile)


func _aggiungi_mesh(mesh: Mesh, nome: String, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.mesh = mesh
	mi.material_override = mat
	add_child(mi)
	return mi


func _col_box(px: float, py: float, pz: float, sx: float, sy: float, sz: float, yaw: float = 0.0) -> void:
	var forma := BoxShape3D.new()
	forma.size = Vector3(sx, sy, sz)
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(px, py, pz)
	col.rotation.y = yaw
	_fisica.add_child(col)


func _col_cil(px: float, py: float, pz: float, raggio: float, altezza: float) -> void:
	var forma := CylinderShape3D.new()
	forma.radius = raggio
	forma.height = altezza
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(px, py, pz)
	_fisica.add_child(col)


# ---------------------------------------------------------------- pareti e cupola
func _halfw_apertura(y: float) -> float:
	var t := clampf((y - Y_FLOOR) / (Y_OPEN - Y_FLOOR), 0.0, 1.0)
	return lerpf(APERTURA_HALF_BOTTOM, APERTURA_HALF_TOP, t)


func _punto_cil(a: float, r: float, y: float) -> Vector3:
	return Vector3(sin(a) * r, y, CH_Z + cos(a) * r)


func _costruisci_camera() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stj := SurfaceTool.new()
	stj.begin(Mesh.PRIMITIVE_TRIANGLES)
	# fasce verticali della muratura: apertura trapezoidale verso la scala (+Z)
	var n_bande := 5
	for bi in range(n_bande + 1):
		var ya: float
		var yb: float
		if bi < n_bande:
			ya = lerpf(Y_FLOOR, Y_OPEN, float(bi) / float(n_bande))
			yb = lerpf(Y_FLOOR, Y_OPEN, float(bi + 1) / float(n_bande))
		else:
			ya = Y_OPEN
			yb = Y_SPRING
		var gap := 0.0
		if ya < Y_OPEN - 0.001:
			var hm := (_halfw_apertura(ya) + _halfw_apertura(minf(yb, Y_OPEN))) * 0.5
			gap = asin(clampf(hm / R_CH, 0.0, 0.99))
		var a_start := gap
		var a_end := TAU - gap
		var segs := 40
		for i in range(segs):
			var a0 := a_start + (a_end - a_start) * float(i) / float(segs)
			var a1 := a_start + (a_end - a_start) * float(i + 1) / float(segs)
			var p1 := _punto_cil(a0, R_CH, ya)
			var p2 := _punto_cil(a1, R_CH, ya)
			var p3 := _punto_cil(a1, R_CH, yb)
			var p4 := _punto_cil(a0, R_CH, yb)
			var am := (a0 + a1) * 0.5
			var n := Vector3(-sin(am), 0.0, -cos(am))
			_quad(st, p1, p2, p3, p4,
				Vector2(a0 * R_CH / TILE, ya / TILE), Vector2(a1 * R_CH / TILE, ya / TILE),
				Vector2(a1 * R_CH / TILE, yb / TILE), Vector2(a0 * R_CH / TILE, yb / TILE), n)
		# stipiti dell'apertura (spessore del muro)
		if gap > 0.001:
			var r_out := R_CH + 0.45
			var n0 := Vector3(-cos(a_start), 0.0, sin(a_start))
			_quad(stj, _punto_cil(a_start, R_CH, ya), _punto_cil(a_start, r_out, ya),
				_punto_cil(a_start, r_out, yb), _punto_cil(a_start, R_CH, yb),
				Vector2(R_CH / TILE, ya / TILE), Vector2(r_out / TILE, ya / TILE),
				Vector2(r_out / TILE, yb / TILE), Vector2(R_CH / TILE, yb / TILE), n0)
			var n1 := Vector3(cos(a_end), 0.0, -sin(a_end))
			_quad(stj, _punto_cil(a_end, r_out, ya), _punto_cil(a_end, R_CH, ya),
				_punto_cil(a_end, R_CH, yb), _punto_cil(a_end, r_out, yb),
				Vector2(r_out / TILE, ya / TILE), Vector2(R_CH / TILE, ya / TILE),
				Vector2(R_CH / TILE, yb / TILE), Vector2(r_out / TILE, yb / TILE), n1)
	_aggiungi_mesh(st.commit(), "ParetiCamera", _mat_muro)
	_aggiungi_mesh(stj.commit(), "StipitiApertura", _mat_muro)

	# cupola a corbelle (anelli concentrici) con oculo
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	var anelli := 7
	var segd := 40
	var pr: Array[float] = []
	var py: Array[float] = []
	var pv: Array[float] = []
	var arco := 0.0
	for j in range(anelli + 1):
		var t := float(j) / float(anelli)
		var rr := OCULUS + (R_CH - OCULUS) * cos(t * PI * 0.5)
		var yy := Y_SPRING + (Y_APEX - Y_SPRING) * sin(t * PI * 0.5)
		if j > 0:
			arco += Vector2(rr - pr[j - 1], yy - py[j - 1]).length()
		pr.append(rr)
		py.append(yy)
		pv.append(arco / TILE)
	for j in range(anelli):
		var r0: float = pr[j]
		var r1: float = pr[j + 1]
		var y0: float = py[j]
		var y1: float = py[j + 1]
		var v0: float = pv[j]
		var v1: float = pv[j + 1]
		var dr := r1 - r0
		var dy := y1 - y0
		var ln := sqrt(dr * dr + dy * dy)
		var out_r := dy / ln
		var out_y := -dr / ln
		var ravg := (r0 + r1) * 0.5
		for i in range(segd):
			var a0 := TAU * float(i) / float(segd)
			var a1 := TAU * float(i + 1) / float(segd)
			var p1 := _punto_cil(a0, r0, y0)
			var p2 := _punto_cil(a1, r0, y0)
			var p3 := _punto_cil(a1, r1, y1)
			var p4 := _punto_cil(a0, r1, y1)
			var am := (a0 + a1) * 0.5
			var n := Vector3(-sin(am) * out_r, -out_y, -cos(am) * out_r).normalized()
			var u0 := a0 * ravg / TILE
			var u1 := a1 * ravg / TILE
			_quad(st2, p1, p2, p3, p4,
				Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1), n)
	var mesh_cupola := st2.commit()
	_aggiungi_mesh(mesh_cupola, "CupolaTholos", _mat_muro)
	# collisione della cupola (serve alla SpringArm per restare dentro la camera)
	var forma_cupola := mesh_cupola.create_trimesh_shape()
	forma_cupola.backface_collision = true
	var col_cupola := CollisionShape3D.new()
	col_cupola.shape = forma_cupola
	_fisica.add_child(col_cupola)

	# oculo: disco luminoso (cielo di giorno, luna piena di notte) in cima alla cupola
	var st3 := SurfaceTool.new()
	st3.begin(Mesh.PRIMITIVE_TRIANGLES)
	var yo := Y_APEX + 0.015
	var r_oc := OCULUS + 0.03
	for i in range(28):
		var a0 := TAU * float(i) / 28.0
		var a1 := TAU * float(i + 1) / 28.0
		var p0 := _punto_cil(a0, r_oc, yo)
		var p1 := _punto_cil(a1, r_oc, yo)
		st3.set_normal(Vector3.DOWN)
		st3.set_uv(Vector2(0.5, 0.5))
		st3.add_vertex(Vector3(0.0, yo, CH_Z))
		st3.set_normal(Vector3.DOWN)
		st3.set_uv(Vector2(0.5 + p0.x / (2.0 * r_oc) * 0.98, 0.5 + (p0.z - CH_Z) / (2.0 * r_oc) * 0.98))
		st3.add_vertex(p0)
		st3.set_normal(Vector3.DOWN)
		st3.set_uv(Vector2(0.5 + p1.x / (2.0 * r_oc) * 0.98, 0.5 + (p1.z - CH_Z) / (2.0 * r_oc) * 0.98))
		st3.add_vertex(p1)
	_aggiungi_mesh(st3.commit(), "OculoCielo", _mat_oculo)

	# pavimento ad anello attorno alla vasca
	var st4 := SurfaceTool.new()
	st4.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg_pav := 44
	for i in range(seg_pav):
		var a0 := TAU * float(i) / float(seg_pav)
		var a1 := TAU * float(i + 1) / float(seg_pav)
		var p1 := _punto_cil(a0, R_POOL_EXT, Y_FLOOR)
		var p2 := _punto_cil(a1, R_POOL_EXT, Y_FLOOR)
		var p3 := _punto_cil(a1, R_CH, Y_FLOOR)
		var p4 := _punto_cil(a0, R_CH, Y_FLOOR)
		_quad(st4, p1, p2, p3, p4,
			Vector2(p1.x / TILE_PAV, p1.z / TILE_PAV), Vector2(p2.x / TILE_PAV, p2.z / TILE_PAV),
			Vector2(p3.x / TILE_PAV, p3.z / TILE_PAV), Vector2(p4.x / TILE_PAV, p4.z / TILE_PAV), Vector3.UP)
	_aggiungi_mesh(st4.commit(), "PavimentoCamera", _mat_pav)

	# raccordo tra fondo scala e pavimento circolare (chiude lo spicchio ai lati del corridoio)
	var st5 := SurfaceTool.new()
	st5.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sy := Y_FLOOR + 0.004
	_quad_asse(st5, Vector3(-CORR_HALF_W - 0.2, sy, Z_BOT - 0.42), Vector3(CORR_HALF_W + 0.2, sy, Z_BOT - 0.42),
		Vector3(CORR_HALF_W + 0.2, sy, Z_BOT + 0.15), Vector3(-CORR_HALF_W - 0.2, sy, Z_BOT + 0.15), Vector3.UP, TILE_PAV)
	_aggiungi_mesh(st5.commit(), "RaccordoCamera", _mat_pav)

	# collisione muratura ad anelli (con varco per la scala)
	var gap_col := asin(clampf(0.84 / R_CH, 0.0, 0.99))
	var settori := 28
	var passo := (TAU - 2.0 * gap_col) / float(settori)
	var r_mid := R_CH + 0.25
	var h_col := 3.0
	for i in range(settori):
		var a0 := gap_col + passo * float(i)
		var ac := a0 + passo * 0.5
		var larg := 2.0 * r_mid * sin(passo * 0.5) * 1.06
		_col_box(sin(ac) * r_mid, Y_FLOOR + h_col * 0.5, CH_Z + cos(ac) * r_mid, larg, h_col, 0.5, ac)
	# pavimento camera e raccordo
	_col_cil(0.0, Y_FLOOR - 0.2, CH_Z, R_CH, 0.4)
	_col_box(0.0, Y_FLOOR - 0.2, Z_BOT - 0.14, (CORR_HALF_W + 0.2) * 2.0, 0.4, 0.6)


# ---------------------------------------------------------------- scala
func _ramp_y(z: float) -> float:
	return Y_TOP + (z - Z_TOP) * (Y_BOT - Y_TOP) / (Z_BOT - Z_TOP)


func _costruisci_scala() -> void:
	# gradini in pietra
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rise := (Y_TOP - Y_BOT) / float(N_STEP)
	var run := (Z_TOP - Z_BOT) / float(N_STEP)
	for i in range(N_STEP):
		var top := Y_TOP - rise * float(i + 1)
		var z0 := Z_TOP - run * float(i + 1) - 0.015
		var z1 := Z_TOP - run * float(i) + 0.015
		_box_pietra(st, -CORR_HALF_W - 0.02, CORR_HALF_W + 0.02, STEP_FONDO, top, z0, z1, TILE)
	_aggiungi_mesh(st.commit(), "Gradini", _mat_pav)

	# pareti laterali del vano scala (alte fino al solaio della casa: niente vista sull'esterno)
	var stc := SurfaceTool.new()
	stc.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z_wall0 := Z_BOT - 0.2
	var z_wall1 := Z_TOP + 0.14
	var top_wall := 2.75
	var x_out := CORR_HALF_W + CORR_WALL_T
	# sinistra (-X) faccia interna
	_quad_asse(stc, Vector3(-CORR_HALF_W, STEP_FONDO, z_wall1), Vector3(-CORR_HALF_W, STEP_FONDO, z_wall0),
		Vector3(-CORR_HALF_W, top_wall, z_wall0), Vector3(-CORR_HALF_W, top_wall, z_wall1), Vector3(1.0, 0.0, 0.0), TILE)
	# destra (+X) faccia interna
	_quad_asse(stc, Vector3(CORR_HALF_W, STEP_FONDO, z_wall0), Vector3(CORR_HALF_W, STEP_FONDO, z_wall1),
		Vector3(CORR_HALF_W, top_wall, z_wall1), Vector3(CORR_HALF_W, top_wall, z_wall0), Vector3(-1.0, 0.0, 0.0), TILE)
	# cime dei muri
	_quad_asse(stc, Vector3(-x_out, top_wall, z_wall0), Vector3(-CORR_HALF_W, top_wall, z_wall0),
		Vector3(-CORR_HALF_W, top_wall, z_wall1), Vector3(-x_out, top_wall, z_wall1), Vector3.UP, TILE)
	_quad_asse(stc, Vector3(CORR_HALF_W, top_wall, z_wall0), Vector3(x_out, top_wall, z_wall0),
		Vector3(x_out, top_wall, z_wall1), Vector3(CORR_HALF_W, top_wall, z_wall1), Vector3.UP, TILE)
	# soletta di copertura del vano scala (sotto il tetto della casa)
	var y_soff := 2.66
	_quad_asse(stc, Vector3(-x_out, y_soff, z_wall0), Vector3(x_out, y_soff, z_wall0),
		Vector3(x_out, y_soff, z_wall1), Vector3(-x_out, y_soff, z_wall1), Vector3.DOWN, TILE)
	# chiusura del vano sopra l'apertura della camera (niente vista oltre la cupola)
	_quad_asse(stc, Vector3(-x_out, Y_OPEN, Z_BOT), Vector3(x_out, Y_OPEN, Z_BOT),
		Vector3(x_out, y_soff, Z_BOT), Vector3(-x_out, y_soff, Z_BOT), Vector3(0.0, 0.0, 1.0), TILE)
	# facce interne dei muri verso il corridoio sopra il piano di calpestio
	# (chiudono lo spessore del muro verso il vano scala)
	_quad_asse(stc, Vector3(-x_out, top_wall, z_wall0), Vector3(-x_out, top_wall, z_wall1),
		Vector3(-x_out, y_soff, z_wall1), Vector3(-x_out, y_soff, z_wall0), Vector3(1.0, 0.0, 0.0), TILE)
	# soglia del portale (lastra in pietra alla quota del cortile)
	var z_sog0 := Z_TOP - 0.03
	var z_sog1 := 5.38
	_quad_asse(stc, Vector3(-CORR_HALF_W - 0.22, Y_TOP + 0.004, z_sog0), Vector3(CORR_HALF_W + 0.22, Y_TOP + 0.004, z_sog0),
		Vector3(CORR_HALF_W + 0.22, Y_TOP + 0.004, z_sog1), Vector3(-CORR_HALF_W - 0.22, Y_TOP + 0.004, z_sog1), Vector3.UP, TILE_PAV)
	_aggiungi_mesh(stc.commit(), "MuriScala", _mat_muro)

	# collisione muri laterali del corridoio
	var zc := (z_wall0 + z_wall1) * 0.5
	var zl := z_wall1 - z_wall0
	var y_c := (STEP_FONDO + top_wall) * 0.5
	var h_y := top_wall - STEP_FONDO
	_col_box(-(CORR_HALF_W + CORR_WALL_T * 0.5), y_c, zc, CORR_WALL_T, h_y, zl)
	_col_box(CORR_HALF_W + CORR_WALL_T * 0.5, y_c, zc, CORR_WALL_T, h_y, zl)
	# rampa liscia di collisione
	var dz := Z_BOT - Z_TOP
	var dy := Y_BOT - Y_TOP
	var ramp_len := sqrt(dz * dz + dy * dy)
	var ang := atan2(Y_TOP - Y_BOT, Z_TOP - Z_BOT)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3((CORR_HALF_W + 0.05) * 2.0, 0.2, ramp_len)
	cs.shape = sh
	var ny := cos(ang)
	var nz := sin(ang)
	cs.position = Vector3(0.0, (Y_TOP + Y_BOT) * 0.5 - 0.1 * ny, (Z_TOP + Z_BOT) * 0.5 + 0.1 * nz)
	cs.rotation.x = -ang
	body.add_child(cs)
	add_child(body)
	# stipiti del portale frontale (passaggio libero 1,24 m).
	# Nessun collider sopraelevato sulla soglia: la rampa si innesta sul prato a quota 0
	# (un gradino di 3 cm creava uno spigolo che bloccava il giocatore in uscita).
	_col_box(-0.96, 1.5, 4.92, 0.68, 3.0, 0.62)
	_col_box(0.96, 1.5, 4.92, 0.68, 3.0, 0.62)
	# tappo del vano scala per la telecamera: soffitto e chiusura sopra l'apertura
	_col_box(0.0, y_soff + 0.08, zc, x_out * 2.0, 0.16, zl)
	_col_box(0.0, (Y_OPEN + y_soff) * 0.5, Z_BOT, x_out * 2.0, y_soff - Y_OPEN, 0.2)


# ---------------------------------------------------------------- vasca e acqua
func _costruisci_vasca() -> void:
	# cornice in lastre attorno alla vasca
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 44
	var r_mid := (R_POOL + R_POOL_EXT) * 0.5
	for i in range(seg):
		var a0 := TAU * float(i) / float(seg)
		var a1 := TAU * float(i + 1) / float(seg)
		# cima della cornice
		var p1 := _punto_cil(a0, R_POOL, RIM_TOP)
		var p2 := _punto_cil(a1, R_POOL, RIM_TOP)
		var p3 := _punto_cil(a1, R_POOL_EXT, RIM_TOP)
		var p4 := _punto_cil(a0, R_POOL_EXT, RIM_TOP)
		_quad(st, p1, p2, p3, p4,
			Vector2(a0 * r_mid / TILE_PAV, (R_POOL - R_POOL) / TILE_PAV), Vector2(a1 * r_mid / TILE_PAV, 0.0),
			Vector2(a1 * r_mid / TILE_PAV, (R_POOL_EXT - R_POOL) / TILE_PAV + 0.16), Vector2(a0 * r_mid / TILE_PAV, (R_POOL_EXT - R_POOL) / TILE_PAV + 0.16), Vector3.UP)
		# faccia esterna della cornice
		var o1 := _punto_cil(a0, R_POOL_EXT, Y_FLOOR)
		var o2 := _punto_cil(a1, R_POOL_EXT, Y_FLOOR)
		var o3 := _punto_cil(a1, R_POOL_EXT, RIM_TOP)
		var o4 := _punto_cil(a0, R_POOL_EXT, RIM_TOP)
		var am := (a0 + a1) * 0.5
		var n_out := Vector3(sin(am), 0.0, cos(am))
		_quad(st, o1, o2, o3, o4,
			Vector2(a0 * R_POOL_EXT / TILE_PAV, Y_FLOOR / TILE_PAV), Vector2(a1 * R_POOL_EXT / TILE_PAV, Y_FLOOR / TILE_PAV),
			Vector2(a1 * R_POOL_EXT / TILE_PAV, RIM_TOP / TILE_PAV), Vector2(a0 * R_POOL_EXT / TILE_PAV, RIM_TOP / TILE_PAV), n_out)
	_aggiungi_mesh(st.commit(), "CorniceVasca", _mat_pav)

	# parete interna bagnata della vasca (dal bordo fino al fondo)
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(seg):
		var a0 := TAU * float(i) / float(seg)
		var a1 := TAU * float(i + 1) / float(seg)
		var am := (a0 + a1) * 0.5
		var n_in := Vector3(-sin(am), 0.0, -cos(am))
		var q1 := _punto_cil(a0, R_POOL, POOL_BOTTOM_Y)
		var q2 := _punto_cil(a1, R_POOL, POOL_BOTTOM_Y)
		var q3 := _punto_cil(a1, R_POOL, RIM_TOP)
		var q4 := _punto_cil(a0, R_POOL, RIM_TOP)
		_quad(st2, q1, q2, q3, q4,
			Vector2(a0 * R_POOL / TILE, POOL_BOTTOM_Y / TILE), Vector2(a1 * R_POOL / TILE, POOL_BOTTOM_Y / TILE),
			Vector2(a1 * R_POOL / TILE, RIM_TOP / TILE), Vector2(a0 * R_POOL / TILE, RIM_TOP / TILE), n_in)
	_aggiungi_mesh(st2.commit(), "PareteVasca", _mat_vasca)

	# fondo della vasca (sassi arrotondati)
	var stf := SurfaceTool.new()
	stf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(seg):
		var a0 := TAU * float(i) / float(seg)
		var a1 := TAU * float(i + 1) / float(seg)
		var pm := Vector3(0.0, POOL_BOTTOM_Y, CH_Z)
		var p1 := _punto_cil(a0, R_POOL, POOL_BOTTOM_Y)
		var p2 := _punto_cil(a1, R_POOL, POOL_BOTTOM_Y)
		var u0 := Vector2(0.5, 0.5)
		var u1 := Vector2(0.5 + 0.5 * sin(a0), 0.5 + 0.5 * cos(a0))
		var u2 := Vector2(0.5 + 0.5 * sin(a1), 0.5 + 0.5 * cos(a1))
		stf.set_normal(Vector3.UP); stf.set_uv(u0); stf.add_vertex(pm)
		stf.set_normal(Vector3.UP); stf.set_uv(u1); stf.add_vertex(p1)
		stf.set_normal(Vector3.UP); stf.set_uv(u2); stf.add_vertex(p2)
	_aggiungi_mesh(stf.commit(), "FondoVasca", _mat_fondo)

	# superficie dell'acqua
	var sta := SurfaceTool.new()
	sta.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(seg):
		var a0 := TAU * float(i) / float(seg)
		var a1 := TAU * float(i + 1) / float(seg)
		var pm := Vector3(0.0, WATER_Y, CH_Z)
		var p1 := _punto_cil(a0, R_POOL, WATER_Y)
		var p2 := _punto_cil(a1, R_POOL, WATER_Y)
		var u0 := Vector2(0.5, 0.5)
		var u1 := Vector2(0.5 + 0.5 * sin(a0), 0.5 + 0.5 * cos(a0))
		var u2 := Vector2(0.5 + 0.5 * sin(a1), 0.5 + 0.5 * cos(a1))
		sta.set_normal(Vector3.UP); sta.set_uv(u0); sta.add_vertex(pm)
		sta.set_normal(Vector3.UP); sta.set_uv(u1); sta.add_vertex(p1)
		sta.set_normal(Vector3.UP); sta.set_uv(u2); sta.add_vertex(p2)
	var mat_acqua := ShaderMaterial.new()
	mat_acqua.shader = WATER_SHADER
	var mi := _aggiungi_mesh(sta.commit(), "AcquaPozzo", mat_acqua)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# blocco vasca (non si cammina nell'acqua)
	_col_cil(0.0, Y_FLOOR + 0.4, CH_Z, R_POOL + 0.06, 0.8)


func _costruisci_fonte_acqua() -> void:
	# L'acqua della vasca e' la sorgente della missione: il vaso si riempie qui.
	var fonte := WaterSourceComponent.new()
	fonte.name = "AcquaVascaPozzo"
	fonte.water_name = "Pozzo Sacro Cristina"
	fonte.is_spring = true
	fonte.action_target = "calari_riempi_vaso_pozzo"
	fonte.position = Vector3(0.0, Y_FLOOR + 0.55, CH_Z)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var forma := CylinderShape3D.new()
	forma.radius = R_POOL_EXT + 0.15
	forma.height = 1.4
	cs.shape = forma
	fonte.add_child(cs)
	add_child(fonte)


func nella_camera_vasca(pos_globale: Vector3) -> bool:
	# true quando il giocatore e' sul fondo della camera a tholos, vicino alla vasca
	var p := to_local(pos_globale)
	if p.y > Y_FLOOR + 1.6:
		return false
	return Vector2(p.x, p.z - CH_Z).length() <= R_CH


# ---------------------------------------------------------------- luci e raggio
func _costruisci_luci() -> void:
	# raggio morbido dall'oculo verso la vasca
	var cono := CylinderMesh.new()
	cono.top_radius = OCULUS * 0.95
	cono.bottom_radius = 1.50
	cono.height = 3.45
	cono.radial_segments = 24
	cono.rings = 1
	var mat_raggio := ShaderMaterial.new()
	mat_raggio.shader = SHAFT_SHADER
	var raggio := MeshInstance3D.new()
	raggio.name = "RaggioOculo"
	raggio.mesh = cono
	raggio.material_override = mat_raggio
	raggio.position = Vector3(0.0, (Y_APEX + Y_FLOOR + 0.2) * 0.5, CH_Z)
	raggio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(raggio)
	_raggio = raggio
	_mat_raggio = mat_raggio

	var spot := SpotLight3D.new()
	spot.name = "LuceOculo"
	spot.position = Vector3(0.0, Y_APEX - 0.04, CH_Z)
	spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	spot.light_color = Color(1.0, 0.92, 0.80)
	spot.light_energy = 4.6
	spot.spot_range = 8.5
	spot.spot_angle = 27.0
	spot.spot_angle_attenuation = 0.85
	spot.spot_attenuation = 1.0
	spot.shadow_enabled = false
	add_child(spot)
	_luce_oculo = spot

	var calda := OmniLight3D.new()
	calda.name = "LuceCaldaCamera"
	calda.position = Vector3(0.0, -3.25, CH_Z)
	calda.light_color = Color(1.0, 0.80, 0.56)
	calda.light_energy = 2.0
	calda.omni_range = 8.0
	calda.shadow_enabled = false
	add_child(calda)
	_luce_calda = calda

	# luce diurna che entra dal portale frontale
	var giorno := OmniLight3D.new()
	giorno.name = "LucePortale"
	giorno.position = Vector3(0.0, 1.55, 4.1)
	giorno.light_color = Color(1.0, 0.95, 0.86)
	giorno.light_energy = 0.9
	giorno.omni_range = 4.0
	giorno.shadow_enabled = false
	add_child(giorno)
	_luce_portale = giorno

	# luci calde lungo la scala
	var indice_l := 0
	for p in [Vector3(0.0, -0.35, 3.55), Vector3(0.0, -1.95, 1.75), Vector3(0.0, -3.25, 0.25)]:
		var l := OmniLight3D.new()
		l.name = "LuceScala%d" % indice_l
		indice_l += 1
		l.position = p
		l.light_color = Color(1.0, 0.80, 0.58)
		l.light_energy = 0.75
		l.omni_range = 3.6
		l.shadow_enabled = false
		add_child(l)
		_luci_scala.append(l)


func _crea_tex_oculo(giorno: bool) -> ImageTexture:
	# 256x256: cielo azzurro di giorno; cielo notturno con stelle e luna piena
	# (spostata in alto a sinistra, visibile guardando l'oculo dal basso).
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	for y in range(size):
		for x in range(size):
			var dx := (float(x) + 0.5) / float(size) * 2.0 - 1.0
			var dy := (float(y) + 0.5) / float(size) * 2.0 - 1.0
			var r := sqrt(dx * dx + dy * dy)
			if giorno:
				var c := Color(0.56, 0.78, 1.0).lerp(Color(0.94, 0.98, 1.0), clampf(1.0 - r, 0.0, 1.0))
				img.set_pixel(x, y, c)
			else:
				var base := Color(0.008, 0.014, 0.042).lerp(Color(0.030, 0.050, 0.130), clampf(1.0 - r, 0.0, 1.0))
				img.set_pixel(x, y, base)
	if not giorno:
		var rng := RandomNumberGenerator.new()
		rng.seed = 8842
		for i in range(110):
			var sx := rng.randi_range(4, size - 5)
			var sy := rng.randi_range(4, size - 5)
			var dxs := (float(sx) + 0.5) / float(size) * 2.0 - 1.0
			var dys := (float(sy) + 0.5) / float(size) * 2.0 - 1.0
			if dxs * dxs + dys * dys > 0.88:
				continue
			var br := rng.randf_range(0.55, 1.0)
			img.set_pixel(sx, sy, Color(br, br, minf(1.0, br * 1.06)))
		var mx := int(float(size) * 0.60)
		var my := int(float(size) * 0.40)
		var mr := int(float(size) * 0.115)
		# alone lunare morbido
		var raggio_alone := int(float(size) * 0.26)
		for y in range(maxi(0, my - raggio_alone), mini(size, my + raggio_alone + 1)):
			for x in range(maxi(0, mx - raggio_alone), mini(size, mx + raggio_alone + 1)):
				var d := Vector2(float(x - mx), float(y - my)).length()
				if d < float(mr) * 2.2:
					var a := clampf(1.0 - (d - float(mr)) / (float(mr) * 1.2), 0.0, 1.0)
					var old := img.get_pixel(x, y)
					var glow := Color(0.55, 0.68, 0.96)
					img.set_pixel(x, y, old.lerp(glow, 0.30 * a * a))
				if d <= float(mr):
					var shade := 0.88 + 0.08 * sin(atan2(float(y - my), float(x - mx)) * 3.0 + d * 0.10)
					img.set_pixel(x, y, Color(shade, shade, minf(1.0, shade * 1.03)))
		# crateri della luna piena
		var crateri := [Vector2(-0.28, 0.18), Vector2(0.22, -0.26), Vector2(0.34, 0.28), Vector2(-0.08, -0.42), Vector2(-0.42, -0.18), Vector2(0.04, 0.34)]
		for cr_v in crateri:
			var cp: Vector2 = cr_v
			var ccx := mx + int(cp.x * float(mr))
			var ccy := my + int(cp.y * float(mr))
			var rr := maxf(2.0, float(mr) * 0.17)
			for yy in range(ccy - int(rr) - 1, ccy + int(rr) + 2):
				for xx in range(ccx - int(rr) - 1, ccx + int(rr) + 2):
					if xx >= 0 and yy >= 0 and xx < size and yy < size and Vector2(float(xx - ccx), float(yy - ccy)).length() <= rr:
						img.set_pixel(xx, yy, Color(0.64, 0.66, 0.71))
	return ImageTexture.create_from_image(img)


func _process(delta: float) -> void:
	if _ciclo == null or not is_instance_valid(_ciclo):
		_ciclo = get_tree().root.find_child("CicloGiornoNotte", true, false)
	if _ciclo != null and _ciclo.has_method("grado_notte"):
		_notte = clampf(float(_ciclo.call("grado_notte")), 0.0, 1.0)
	else:
		_notte = 0.0
	_aggiorna_luci_notte(_notte)


func _aggiorna_luci_notte(n: float) -> void:
	# Di giorno l'oculo e le luci calde illuminano la camera; di notte tutte le
	# luci fisse si spengono (serve la torcia), resta solo un debole raggio
	# lunare bluastro dall'oculo e la luna piena nel cielo dell'oculo.
	var k := smoothstep(0.25, 0.75, n)
	if _luce_oculo != null:
		_luce_oculo.light_energy = lerpf(4.6, 0.0, k)
		_luce_oculo.light_color = Color(1.0, 0.92, 0.80).lerp(Color(0.62, 0.74, 1.0), k)
	if _luce_calda != null:
		_luce_calda.light_energy = lerpf(2.0, 0.0, k)
	if _luce_portale != null:
		_luce_portale.light_energy = lerpf(0.9, 0.03, k)
	for l_v in _luci_scala:
		var l := l_v as OmniLight3D
		if l != null:
			l.light_energy = lerpf(0.75, 0.0, k)
	if _mat_raggio != null:
		_mat_raggio.set_shader_parameter("colore", Color(1.0, 0.90, 0.74, 1.0).lerp(Color(0.55, 0.68, 1.0, 1.0), k))
		_mat_raggio.set_shader_parameter("intensita", lerpf(0.10, 0.035, k))
	if _mat_oculo != null:
		var notte_oculo := 1.0 if n > 0.5 else 0.0
		if not is_equal_approx(notte_oculo, _notte_oculo):
			_notte_oculo = notte_oculo
			_mat_oculo.albedo_texture = _tex_oculo_notte if n > 0.5 else _tex_oculo_giorno


# ---------------------------------------------------------------- camera (limiti interni)
func contiene_player(player_world: Vector3) -> bool:
	var p := to_local(player_world)
	var rel := Vector2(p.x, p.z - CH_Z)
	if rel.length() <= R_CH + 0.05 and p.y < 0.4:
		return true
	if absf(p.x) <= CORR_HALF_W + 0.12 and p.z >= Z_BOT - 0.25 and p.z <= Z_TOP + 0.18 and p.y < 0.6:
		return true
	return false


func _dome_y(r: float) -> float:
	if r <= OCULUS:
		return Y_APEX
	var c := clampf((r - OCULUS) / (R_CH - OCULUS), 0.0, 1.0)
	var t := acos(c)
	return Y_SPRING + (Y_APEX - Y_SPRING) * sin(t * PI * 0.5)


func limita_camera(cam_world: Vector3, player_world: Vector3) -> Vector3:
	var c := to_local(cam_world)
	var pl := to_local(player_world)
	# volume 1: camera a tholos
	var rel := Vector2(c.x, c.z - CH_Z)
	var rr := rel.length()
	var rmax := R_CH - 0.48
	var rc := minf(rr, rmax)
	var dr := rel / maxf(rr, 0.0001)
	var cy := clampf(c.y, Y_FLOOR + 0.42, _dome_y(rc) - 0.28)
	var c1 := Vector3(dr.x * rc, cy, CH_Z + dr.y * rc)
	# se la camera e' troppo addosso al giocatore (angolo stretto vicino al muro),
	# la tiro verso il centro della camera per non finire contro la pietra
	if c1.distance_to(pl) < 1.25:
		c1 = c1.lerp(Vector3(0.0, c1.y, CH_Z), 0.40)
		var rel2 := Vector2(c1.x, c1.z - CH_Z)
		if rel2.length() > rmax:
			rel2 = rel2.normalized() * rmax
			c1 = Vector3(rel2.x, c1.y, CH_Z + rel2.y)
	# volume 2: vano scala
	var zc := clampf(c.z, Z_BOT + 0.02, Z_TOP + 0.10)
	var ry := _ramp_y(zc)
	var xmax := CORR_HALF_W - 0.24
	var c2 := Vector3(clampf(c.x, -xmax, xmax), clampf(c.y, ry + 0.36, ry + 1.95), zc)
	var d1 := c1.distance_to(c)
	var d2 := c2.distance_to(c)
	return to_global(c1 if d1 <= d2 else c2)
