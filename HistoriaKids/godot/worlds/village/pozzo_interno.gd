extends Node3D

## Interno visitabile del Pozzo di Santa Cristina:
## scala discendente -> camera circolare a tholos -> vasca con acqua animata.

const STONE := preload("res://assets/textures/well/stone_calda.png")
const STONE_NOR := preload("res://assets/textures/well/stone_calda_normal.png")
const POOL_BOTTOM := preload("res://assets/textures/well/pool_bottom.png")
const WATER_SHADER := preload("res://worlds/village/acqua_pozzo.gdshader")

const R_CAMERA := 4.0
const Y_FLOOR := -4.4
const Y_TOP := -2.2
const Y_APEX := -1.2
const R_POOL := 2.0
const R_POOL_EXT := 2.24
const RIM_TOP := -4.24
const POOL_BOTTOM_Y := -4.92
const WATER_Y := -4.295
const OCULUS := 0.55
const TILE := 2.4

const STAIR_Z0 := -12.7
const STAIR_Z1 := -4.0
const STAIR_HALF_W := 1.1
const STAIR_TOP := 0.35

var _mat_surf: StandardMaterial3D
var _mat_pav: StandardMaterial3D
var _mat_muro: StandardMaterial3D
var _mat_gradini: StandardMaterial3D
var _mat_vasca: StandardMaterial3D
var _mat_fondo: StandardMaterial3D


func _ready() -> void:
	_mat_surf = _nuovo_materiale(0.8, 0.95)
	# pavimento: tonalita' calda per compensare la luce ambiente del cielo
	_mat_pav = _nuovo_materiale(0.8, 0.95)
	_mat_pav.albedo_color = Color(1.18, 0.97, 0.72)
	_mat_muro = _nuovo_materiale(0.8, 0.95)
	_mat_muro.uv1_scale = Vector3(3.3, 2.1, 1.0)
	_mat_gradini = _nuovo_materiale(0.8, 0.95)
	_mat_gradini.uv1_scale = Vector3(0.9, 0.28, 1.0)
	# pietra bagnata della vasca: piu' scura e liscia
	_mat_vasca = _nuovo_materiale(0.7, 0.45)
	_mat_vasca.albedo_color = Color(0.34, 0.37, 0.34)
	_mat_fondo = StandardMaterial3D.new()
	_mat_fondo.albedo_texture = POOL_BOTTOM
	_mat_fondo.albedo_color = Color(0.68, 0.78, 0.75)
	_mat_fondo.roughness = 1.0
	_mat_fondo.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_fondo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

	_costruisci_camera()
	_costruisci_scala()
	_costruisci_acqua()
	_costruisci_luci()


func _nuovo_materiale(normal_scale: float, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = STONE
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
	st.set_normal(n); st.set_uv(u1); st.add_vertex(p1)
	st.set_normal(n); st.set_uv(u2); st.add_vertex(p2)
	st.set_normal(n); st.set_uv(u3); st.add_vertex(p3)
	st.set_normal(n); st.set_uv(u1); st.add_vertex(p1)
	st.set_normal(n); st.set_uv(u3); st.add_vertex(p3)
	st.set_normal(n); st.set_uv(u4); st.add_vertex(p4)


func _aggiungi_mesh(mesh: Mesh, nome: String, mat: Material, pos := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi


func _box(pos: Vector3, size: Vector3, mat: Material, nome: String) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	return _aggiungi_mesh(bm, nome, mat, pos)


func _collider_box(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = pos
	body.add_child(cs)
	add_child(body)


# ---------------------------------------------------------------- camera a tholos
func _costruisci_camera() -> void:
	# muratura circolare con varco a sud per la scala
	var gap := asin(1.12 / R_CAMERA)
	var a_start := PI + gap
	var a_end := PI + TAU - gap
	var segs := 36
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(segs):
		var a0 := a_start + (a_end - a_start) * float(i) / float(segs)
		var a1 := a_start + (a_end - a_start) * float(i + 1) / float(segs)
		var p1 := Vector3(sin(a0) * R_CAMERA, Y_FLOOR, cos(a0) * R_CAMERA)
		var p2 := Vector3(sin(a1) * R_CAMERA, Y_FLOOR, cos(a1) * R_CAMERA)
		var p3 := Vector3(sin(a1) * R_CAMERA, Y_TOP, cos(a1) * R_CAMERA)
		var p4 := Vector3(sin(a0) * R_CAMERA, Y_TOP, cos(a0) * R_CAMERA)
		var am := (a0 + a1) * 0.5
		var n := Vector3(-sin(am), 0.0, -cos(am))
		var u0 := a0 * R_CAMERA / TILE
		var u1 := a1 * R_CAMERA / TILE
		_quad(st, p1, p2, p3, p4,
			Vector2(u0, Y_FLOOR / TILE), Vector2(u1, Y_FLOOR / TILE),
			Vector2(u1, Y_TOP / TILE), Vector2(u0, Y_TOP / TILE), n)
	_aggiungi_mesh(st.commit(), "ParetiCamera", _mat_surf)

	# cupola tholos con oculo centrale
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	var anelli := 8
	var segd := 36
	var dome_h := Y_APEX - Y_TOP
	for j in range(anelli):
		var t0 := float(j) / float(anelli)
		var t1 := float(j + 1) / float(anelli)
		var r0 := OCULUS + (R_CAMERA - OCULUS) * cos(t0 * PI * 0.5)
		var r1 := OCULUS + (R_CAMERA - OCULUS) * cos(t1 * PI * 0.5)
		var y0 := Y_TOP + dome_h * sin(t0 * PI * 0.5)
		var y1 := Y_TOP + dome_h * sin(t1 * PI * 0.5)
		for i in range(segd):
			var a0 := TAU * float(i) / float(segd)
			var a1 := TAU * float(i + 1) / float(segd)
			var p1 := Vector3(sin(a0) * r0, y0, cos(a0) * r0)
			var p2 := Vector3(sin(a1) * r0, y0, cos(a1) * r0)
			var p3 := Vector3(sin(a1) * r1, y1, cos(a1) * r1)
			var p4 := Vector3(sin(a0) * r1, y1, cos(a0) * r1)
			var am := (a0 + a1) * 0.5
			var n := Vector3(-sin(am), -0.35, -cos(am)).normalized()
			_quad(st2, p1, p2, p3, p4,
				Vector2(a0 * r0 / TILE, t0 * 2.2), Vector2(a1 * r0 / TILE, t0 * 2.2),
				Vector2(a1 * r1 / TILE, t1 * 2.2), Vector2(a0 * r1 / TILE, t1 * 2.2), n)
	_aggiungi_mesh(st2.commit(), "CupolaTholos", _mat_surf)

	# pavimento ad anello attorno alla vasca
	var st3 := SurfaceTool.new()
	st3.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(36):
		var a0 := TAU * float(i) / 36.0
		var a1 := TAU * float(i + 1) / 36.0
		var ri := R_POOL
		var ro := R_CAMERA
		var p1 := Vector3(sin(a0) * ri, Y_FLOOR, cos(a0) * ri)
		var p2 := Vector3(sin(a1) * ri, Y_FLOOR, cos(a1) * ri)
		var p3 := Vector3(sin(a1) * ro, Y_FLOOR, cos(a1) * ro)
		var p4 := Vector3(sin(a0) * ro, Y_FLOOR, cos(a0) * ro)
		_quad(st3, p1, p2, p3, p4,
			Vector2(p1.x / TILE, p1.z / TILE), Vector2(p2.x / TILE, p2.z / TILE),
			Vector2(p3.x / TILE, p3.z / TILE), Vector2(p4.x / TILE, p4.z / TILE), Vector3.UP)
	_aggiungi_mesh(st3.commit(), "PavimentoCamera", _mat_pav)

	# soglia tra la scala e il pavimento circolare (chiude lo spicchio tra cerchio e corridoio)
	var sts := SurfaceTool.new()
	sts.begin(Mesh.PRIMITIVE_TRIANGLES)
	var s_y := Y_FLOOR + 0.004
	var sx := STAIR_HALF_W + 0.05
	var sz0 := -4.35
	var sz1 := -3.2
	_quad(sts, Vector3(-sx, s_y, sz0), Vector3(sx, s_y, sz0), Vector3(sx, s_y, sz1), Vector3(-sx, s_y, sz1),
		Vector2(-sx / TILE, sz0 / TILE), Vector2(sx / TILE, sz0 / TILE),
		Vector2(sx / TILE, sz1 / TILE), Vector2(-sx / TILE, sz1 / TILE), Vector3.UP)
	_aggiungi_mesh(sts.commit(), "SogliaScala", _mat_pav)
	_collider_box(Vector3(0.0, Y_FLOOR - 0.2, -3.85), Vector3(sx * 2.0, 0.4, 1.2))

	# bordo in pietra della vasca (cima + faccia esterna + faccia interna bagnata)
	var st4 := SurfaceTool.new()
	st4.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(36):
		var a0 := TAU * float(i) / 36.0
		var a1 := TAU * float(i + 1) / 36.0
		var ri := R_POOL
		var ro := R_POOL_EXT
		# cima del bordo
		var p1 := Vector3(sin(a0) * ri, RIM_TOP, cos(a0) * ri)
		var p2 := Vector3(sin(a1) * ri, RIM_TOP, cos(a1) * ri)
		var p3 := Vector3(sin(a1) * ro, RIM_TOP, cos(a1) * ro)
		var p4 := Vector3(sin(a0) * ro, RIM_TOP, cos(a0) * ro)
		_quad(st4, p1, p2, p3, p4,
			Vector2(p1.x / TILE, p1.z / TILE), Vector2(p2.x / TILE, p2.z / TILE),
			Vector2(p3.x / TILE, p3.z / TILE), Vector2(p4.x / TILE, p4.z / TILE), Vector3.UP)
		# faccia esterna del bordo
		var o1 := Vector3(sin(a0) * ro, Y_FLOOR, cos(a0) * ro)
		var o2 := Vector3(sin(a1) * ro, Y_FLOOR, cos(a1) * ro)
		var o3 := Vector3(sin(a1) * ro, RIM_TOP, cos(a1) * ro)
		var o4 := Vector3(sin(a0) * ro, RIM_TOP, cos(a0) * ro)
		var am := (a0 + a1) * 0.5
		_quad(st4, o1, o2, o3, o4,
			Vector2(a0 * ro / TILE, Y_FLOOR / TILE), Vector2(a1 * ro / TILE, Y_FLOOR / TILE),
			Vector2(a1 * ro / TILE, RIM_TOP / TILE), Vector2(a0 * ro / TILE, RIM_TOP / TILE),
			Vector3(sin(am), 0.0, cos(am)))
	_aggiungi_mesh(st4.commit(), "BordoVasca", _mat_surf)

	# faccia interna del bordo (bagnata) + parete cilindrica della vasca fino al fondo
	var st5 := SurfaceTool.new()
	st5.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(36):
		var a0 := TAU * float(i) / 36.0
		var a1 := TAU * float(i + 1) / 36.0
		var am := (a0 + a1) * 0.5
		var n_in := Vector3(-sin(am), 0.0, -cos(am))
		var u0 := a0 * R_POOL / TILE
		var u1 := a1 * R_POOL / TILE
		# bordo interno (da Y_FLOOR a RIM_TOP)
		var q1 := Vector3(sin(a0) * R_POOL, Y_FLOOR, cos(a0) * R_POOL)
		var q2 := Vector3(sin(a1) * R_POOL, Y_FLOOR, cos(a1) * R_POOL)
		var q3 := Vector3(sin(a1) * R_POOL, RIM_TOP, cos(a1) * R_POOL)
		var q4 := Vector3(sin(a0) * R_POOL, RIM_TOP, cos(a0) * R_POOL)
		_quad(st5, q1, q2, q3, q4,
			Vector2(u0, Y_FLOOR / TILE), Vector2(u1, Y_FLOOR / TILE),
			Vector2(u1, RIM_TOP / TILE), Vector2(u0, RIM_TOP / TILE), n_in)
		# parete della vasca sotto il pavimento (da POOL_BOTTOM_Y a Y_FLOOR)
		var w1 := Vector3(sin(a0) * R_POOL, POOL_BOTTOM_Y, cos(a0) * R_POOL)
		var w2 := Vector3(sin(a1) * R_POOL, POOL_BOTTOM_Y, cos(a1) * R_POOL)
		var w3 := Vector3(sin(a1) * R_POOL, Y_FLOOR, cos(a1) * R_POOL)
		var w4 := Vector3(sin(a0) * R_POOL, Y_FLOOR, cos(a0) * R_POOL)
		_quad(st5, w1, w2, w3, w4,
			Vector2(u0, POOL_BOTTOM_Y / TILE), Vector2(u1, POOL_BOTTOM_Y / TILE),
			Vector2(u1, Y_FLOOR / TILE), Vector2(u0, Y_FLOOR / TILE), n_in)
	_aggiungi_mesh(st5.commit(), "PareteVasca", _mat_vasca)

	# fondo della vasca con sassolini (solo dentro la vasca)
	var stf := SurfaceTool.new()
	stf.begin(Mesh.PRIMITIVE_TRIANGLES)
	var yb := POOL_BOTTOM_Y
	for i in range(36):
		var a0 := TAU * float(i) / 36.0
		var a1 := TAU * float(i + 1) / 36.0
		var pm := Vector3(0.0, yb, 0.0)
		var p1 := Vector3(sin(a0) * R_POOL, yb, cos(a0) * R_POOL)
		var p2 := Vector3(sin(a1) * R_POOL, yb, cos(a1) * R_POOL)
		var u0 := Vector2(0.5, 0.5)
		var u1 := Vector2(0.5 + 0.5 * sin(a0), 0.5 + 0.5 * cos(a0))
		var u2 := Vector2(0.5 + 0.5 * sin(a1), 0.5 + 0.5 * cos(a1))
		stf.set_normal(Vector3.UP); stf.set_uv(u0); stf.add_vertex(pm)
		stf.set_normal(Vector3.UP); stf.set_uv(u1); stf.add_vertex(p1)
		stf.set_normal(Vector3.UP); stf.set_uv(u2); stf.add_vertex(p2)
	_aggiungi_mesh(stf.commit(), "FondoVasca", _mat_fondo)

	# collider pavimento camera + blocco vasca + muratura anello
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var cil := CylinderShape3D.new()
	cil.radius = R_CAMERA
	cil.height = 0.4
	cs.shape = cil
	cs.position = Vector3(0.0, Y_FLOOR - 0.2, 0.0)
	body.add_child(cs)
	add_child(body)

	var body_vasca := StaticBody3D.new()
	var cs2 := CollisionShape3D.new()
	var cil2 := CylinderShape3D.new()
	cil2.radius = R_POOL + 0.05
	cil2.height = 0.8
	cs2.shape = cil2
	cs2.position = Vector3(0.0, Y_FLOOR + 0.4, 0.0)
	body_vasca.add_child(cs2)
	add_child(body_vasca)

	var mura := StaticBody3D.new()
	var r_mid := R_CAMERA + 0.25
	var spess := 0.5
	var settori := 28
	var passo := (TAU - 2.0 * gap) / float(settori)
	for i in range(settori):
		var a0 := a_start + passo * float(i)
		var ac := a0 + passo * 0.5
		var larg := 2.0 * r_mid * sin(passo * 0.5) * 1.05
		var forma := BoxShape3D.new()
		forma.size = Vector3(larg, 3.2, spess)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(sin(ac) * r_mid, -2.8, cos(ac) * r_mid)
		col.rotation.y = ac
		mura.add_child(col)
	add_child(mura)


# ---------------------------------------------------------------- scala
func _costruisci_scala() -> void:
	var lung := STAIR_Z1 - STAIR_Z0
	var discesa := -Y_FLOOR
	var n_step := 15
	var rise := discesa / float(n_step)
	var run := lung / float(n_step)

	# pareti laterali della scala (spessore 0.4, dal piano di sotto fino a 0.35 sopra terra)
	for lato in [-1.0, 1.0]:
		var x: float = float(lato) * (STAIR_HALF_W + 0.2)
		var cx: float = x
		var cz := (STAIR_Z0 + STAIR_Z1) * 0.5
		var hy := STAIR_TOP - (-4.7)
		var cy := (-4.7 + STAIR_TOP) * 0.5
		_box(Vector3(cx, cy, cz), Vector3(0.4, hy, lung + 0.4), _mat_muro, "MuroScala")
		_collider_box(Vector3(cx, cy, cz), Vector3(0.4, hy, lung + 0.4))

	# gradini in pietra
	var y_fondo := -4.7
	for i in range(n_step):
		var top := -rise * float(i + 1)
		var z0 := STAIR_Z0 + run * float(i)
		var zc := z0 + run * 0.5
		var h := top - y_fondo
		var cy := (top + y_fondo) * 0.5
		_box(Vector3(0.0, cy, zc), Vector3(STAIR_HALF_W * 2.0, h, run + 0.025), _mat_gradini, "Gradino%d" % i)

	# collisione rampa liscia (per salire e scendere senza gradini fisici)
	var z_top := STAIR_Z0
	var z_bot := STAIR_Z1
	var y_top := 0.0
	var y_bot := Y_FLOOR
	var dz := z_bot - z_top
	var dy := y_bot - y_top
	var ramp_len := sqrt(dz * dz + dy * dy)
	var ang := atan2(y_top - y_bot, dz)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(STAIR_HALF_W * 2.0, 0.2, ramp_len)
	cs.shape = sh
	var ny := cos(ang)
	var nz := sin(ang)
	cs.position = Vector3(0.0, (y_top + y_bot) * 0.5 - 0.1 * ny, (z_top + z_bot) * 0.5 - 0.1 * nz)
	cs.rotation.x = ang
	body.add_child(cs)
	add_child(body)


# ---------------------------------------------------------------- acqua
func _costruisci_acqua() -> void:
	var y_acqua := WATER_Y
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(40):
		var a0 := TAU * float(i) / 40.0
		var a1 := TAU * float(i + 1) / 40.0
		var p0 := Vector3(0.0, y_acqua, 0.0)
		var p1 := Vector3(sin(a0) * R_POOL, y_acqua, cos(a0) * R_POOL)
		var p2 := Vector3(sin(a1) * R_POOL, y_acqua, cos(a1) * R_POOL)
		var u0 := Vector2(0.5, 0.5)
		var u1 := Vector2(0.5 + 0.5 * sin(a0), 0.5 + 0.5 * cos(a0))
		var u2 := Vector2(0.5 + 0.5 * sin(a1), 0.5 + 0.5 * cos(a1))
		st.set_normal(Vector3.UP); st.set_uv(u0); st.add_vertex(p0)
		st.set_normal(Vector3.UP); st.set_uv(u1); st.add_vertex(p1)
		st.set_normal(Vector3.UP); st.set_uv(u2); st.add_vertex(p2)
	var mesh := st.commit()
	var mat := ShaderMaterial.new()
	mat.shader = WATER_SHADER
	var mi := _aggiungi_mesh(mesh, "AcquaPozzo", mat)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ---------------------------------------------------------------- luci e oculo
func _costruisci_luci() -> void:
	# disco luminoso dell'oculo in cima alla cupola (finto cielo)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var yo := Y_APEX - 0.02
	for i in range(24):
		var a0 := TAU * float(i) / 24.0
		var a1 := TAU * float(i + 1) / 24.0
		var p0 := Vector3(0.0, yo, 0.0)
		var p1 := Vector3(sin(a0) * OCULUS, yo, cos(a0) * OCULUS)
		var p2 := Vector3(sin(a1) * OCULUS, yo, cos(a1) * OCULUS)
		st.set_normal(Vector3.DOWN); st.add_vertex(p0)
		st.set_normal(Vector3.DOWN); st.add_vertex(p1)
		st.set_normal(Vector3.DOWN); st.add_vertex(p2)
	var mat_oc := StandardMaterial3D.new()
	mat_oc.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_oc.albedo_color = Color(0.88, 0.95, 1.0)
	mat_oc.cull_mode = BaseMaterial3D.CULL_DISABLED
	_aggiungi_mesh(st.commit(), "OculoCielo", mat_oc)

	# luce dall'oculo verso l'acqua (con alone morbido sul pavimento e sulla vasca)
	var spot := SpotLight3D.new()
	spot.name = "LuceOculo"
	spot.position = Vector3(0.0, Y_APEX - 0.05, 0.0)
	spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	spot.light_color = Color(1.0, 0.94, 0.84)
	spot.light_energy = 4.6
	spot.spot_range = 8.0
	spot.spot_angle = 26.0
	spot.spot_angle_attenuation = 0.8
	spot.spot_attenuation = 1.0
	spot.shadow_enabled = false
	add_child(spot)

	var warm := OmniLight3D.new()
	warm.name = "LuceCaldaCamera"
	warm.position = Vector3(0.0, -3.1, 0.0)
	warm.light_color = Color(1.0, 0.86, 0.66)
	warm.light_energy = 2.7
	warm.omni_range = 8.5
	warm.shadow_enabled = false
	add_child(warm)

	# luci calde lungo la scala, tutte dentro il vano (nessun alone sul prato)
	for p in [Vector3(0.0, -0.55, -11.2), Vector3(0.0, -1.7, -9.4), Vector3(0.0, -3.1, -6.2)]:
		var l := OmniLight3D.new()
		l.position = p
		l.light_color = Color(1.0, 0.84, 0.64)
		l.light_energy = 0.8
		l.omni_range = 3.8
		l.shadow_enabled = false
		add_child(l)
