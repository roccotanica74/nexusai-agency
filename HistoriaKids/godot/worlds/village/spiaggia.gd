extends Node3D

## Spiaggia con sabbia, rocce erose, mare realistico, piante costiere, lagune e fenicotteri.
## Occupa il lato sud del mondo, oltre il fiume (z < -180 circa).

const MARE_SHADER := preload("res://worlds/village/mare.gdshader")
const LAGUNA_SHADER := preload("res://worlds/village/laguna.gdshader")
const FENICOTTERI := preload("res://worlds/village/fenicotteri.gd")
const TEX_SABBIA := preload("res://assets/textures/spiaggia/sabbia.jpg")
const TEX_SABBIA_NOR := preload("res://assets/textures/spiaggia/sabbia_normal.jpg")
const TEX_SABBIA_R := preload("res://assets/textures/spiaggia/sabbia_rough.jpg")
const TEX_ROCCIA := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const TEX_ROCCIA_NOR := preload("res://assets/textures/spiaggia/roccia_rosata_normal.jpg")
const TEX_ROCCIA_R := preload("res://assets/textures/spiaggia/roccia_rosata_rough.jpg")

const ENV_SASSO := preload("res://assets/models/env/Sasso_v01.glb")
const ENV_BOULDER := preload("res://assets/models/env/Boulder_v01.glb")
const ENV_CESPUGLIO := preload("res://assets/models/env/Cespuglio_v01.glb")
const ENV_ARBUSTO := preload("res://assets/models/env/Arbusto_v01.glb")
const ENV_FELCE := preload("res://assets/models/env/Felce_v01.glb")
const ENV_FIORE := preload("res://assets/models/env/Fiore_v01.glb")
const ENV_PINO := preload("res://assets/models/env/Pino_v01.glb")
const ENV_QUERCIA := preload("res://assets/models/env/Quercia_v01.glb")
const ENV_ULIVO := preload("res://assets/models/env/Ulivo_v01.glb")

const X_MAX := 640.0
const PROFONDITA_MARE := 900.0
const SABBIA_LARGHEZZA := 44.0
const QUOTA_MARE := 0.055
const ALTEZZA_DUNA := 0.16
const CRESTA_T := 0.55
const LAGUNE := [
	{"c": Vector3(-95.0, 0.0, -191.0), "rx": 24.0, "rz": 13.0},
	{"c": Vector3(140.0, 0.0, -176.0), "rx": 18.0, "rz": 9.5},
]

var sentiero: Array = []
var _rng := RandomNumberGenerator.new()
var _mat_roccia: StandardMaterial3D
var _mat_sabbia: StandardMaterial3D
var _mat_mare: ShaderMaterial
var _mat_laguna: ShaderMaterial
var _corpi_roccia: StaticBody3D


func z_shore(x: float) -> float:
	return -238.0 + 10.0 * sin(x * 0.017 + 0.5) + 4.0 * sin(x * 0.045 + 1.7) - 0.006 * pow(minf(maxf(absf(x) - 200.0, 0.0), 105.0), 2.0)


func z_back(x: float) -> float:
	return z_shore(x) + SABBIA_LARGHEZZA


func _profilo_sabbia(t: float) -> float:
	# duna dolce: dal prato (0) sale al cordone sabbioso (0.16 m) e scende in acqua (0.012 m)
	if t <= CRESTA_T:
		return ALTEZZA_DUNA * sin(clampf(t / CRESTA_T, 0.0, 1.0) * PI * 0.5)
	var u := clampf((t - CRESTA_T) / (1.0 - CRESTA_T), 0.0, 1.0)
	return 0.012 + (ALTEZZA_DUNA - 0.012) * cos(u * PI * 0.5)


func _quota_sabbia(x: float, z: float) -> float:
	var zb := z_back(x)
	var zs := z_shore(x)
	var t := clampf((zb - z) / maxf(zb - zs, 0.001), 0.0, 1.0)
	return _profilo_sabbia(t) + 0.010 * sin(x * 0.09 + t * 5.0) * sin(t * PI) * (1.0 - t)


func _ready() -> void:
	_rng.seed = 60421
	_mat_sabbia = StandardMaterial3D.new()
	_mat_sabbia.albedo_texture = TEX_SABBIA
	_mat_sabbia.albedo_color = Color(0.80, 0.76, 0.68)
	_mat_sabbia.normal_enabled = true
	_mat_sabbia.normal_texture = TEX_SABBIA_NOR
	_mat_sabbia.normal_scale = 0.9
	_mat_sabbia.roughness_texture = TEX_SABBIA_R
	_mat_sabbia.roughness = 1.0
	_mat_sabbia.vertex_color_use_as_albedo = true
	_mat_sabbia.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_sabbia.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mat_roccia = StandardMaterial3D.new()
	_mat_roccia.albedo_texture = TEX_ROCCIA
	_mat_roccia.albedo_color = Color(0.62, 0.51, 0.44)
	_mat_roccia.normal_enabled = true
	_mat_roccia.normal_texture = TEX_ROCCIA_NOR
	_mat_roccia.normal_scale = 1.2
	_mat_roccia.roughness_texture = TEX_ROCCIA_R
	_mat_roccia.roughness = 1.0
	_mat_roccia.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_corpi_roccia = StaticBody3D.new()
	_corpi_roccia.name = "CollisioneRocce"
	_corpi_roccia.collision_layer = 1
	_corpi_roccia.collision_mask = 0
	add_child(_corpi_roccia)
	_costruisci_mare()
	_costruisci_sabbia()
	_costruisci_scogliera()
	_costruisci_rocce()
	_costruisci_vegetazione()
	_costruisci_lagune()
	_costruisci_barriera_riva()
	var fen := FENICOTTERI.new() as Node3D
	fen.name = "Fenicotteri"
	fen.set("lagune", LAGUNE)
	add_child(fen)


# ---------------------------------------------------------------- mare
func _costruisci_mare() -> void:
	var cols := 72
	var rows := 56
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var verts: Array = []
	var uvs: Array = []
	var cols_v: Array = []
	for j in range(rows + 1):
		var fj := float(j) / float(rows)
		var depth := 0.25 + pow(fj, 1.8) * PROFONDITA_MARE
		for i in range(cols + 1):
			var x := lerpf(-X_MAX, X_MAX, float(i) / float(cols))
			var z := z_shore(x) - depth + 0.7
			verts.append(Vector3(x, QUOTA_MARE, z))
			uvs.append(Vector2(x / 24.0, depth / 24.0))
			var shallow := clampf(exp(-depth / 46.0) * 1.05, 0.0, 1.0)
			var riva := clampf(1.0 - depth / 6.5, 0.0, 1.0)
			cols_v.append(Color(shallow, riva, 0.0, 1.0))
	var riga := cols + 1
	for j in range(rows):
		for i in range(cols):
			var i0 := j * riga + i
			var i1 := i0 + 1
			var i2 := i0 + riga
			var i3 := i2 + 1
			for k in [i0, i2, i1, i1, i2, i3]:
				st.set_normal(Vector3.UP)
				st.set_uv(uvs[k])
				st.set_color(cols_v[k])
				st.add_vertex(verts[k])
	var mat := ShaderMaterial.new()
	mat.shader = MARE_SHADER
	_mat_mare = mat
	var mi := MeshInstance3D.new()
	mi.name = "Mare"
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


# ---------------------------------------------------------------- spiaggia di sabbia
func _costruisci_sabbia() -> void:
	var cols := 176
	var rows := 12
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var verts: Array = []
	var uvs: Array = []
	var cols_v: Array = []
	for j in range(rows + 1):
		var t := float(j) / float(rows)
		for i in range(cols + 1):
			var x := lerpf(-392.0, 392.0, float(i) / float(cols))
			var zb := z_back(x)
			var zs := z_shore(x)
			var z := lerpf(zb, zs, t)
			var y := _quota_sabbia(x, z)
			if j == 0:
				y = 0.0
			verts.append(Vector3(x, y, z))
			uvs.append(Vector2(x / 4.5, z / 4.5))
			var bagnata := smoothstep(0.86, 1.0, t)
			var secco := 0.86 + 0.04 * sin(x * 0.21 + z * 0.17)
			var c := Color(secco, secco * 0.99, secco * 0.96).lerp(Color(0.54, 0.49, 0.42), bagnata)
			cols_v.append(c)
	var riga := cols + 1
	for j in range(rows):
		for i in range(cols):
			var i0 := j * riga + i
			var i1 := i0 + 1
			var i2 := i0 + riga
			var i3 := i2 + 1
			for k in [i0, i2, i1, i1, i2, i3]:
				st.set_normal(Vector3.UP)
				st.set_uv(uvs[k])
				st.set_color(cols_v[k])
				st.add_vertex(verts[k])
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = "SabbiaSpiaggia"
	mi.mesh = mesh
	mi.material_override = _mat_sabbia
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	# collisione della spiaggia (per camminare sulla sabbia)
	var corpo := StaticBody3D.new()
	corpo.name = "CollisioneSabbia"
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	var forma := mesh.create_trimesh_shape()
	forma.backface_collision = true
	var col := CollisionShape3D.new()
	col.shape = forma
	corpo.add_child(col)
	add_child(corpo)


# ---------------------------------------------------------------- scogliera / rocce
func _crea_roccia_mesh(seme: int, rx: float, ry: float, rz: float) -> ArrayMesh:
	var anelli := 12
	var seg := 20
	var riga := seg + 1
	var pos: Array = []
	var nrm: Array = []
	var uvs: Array = []
	var sx := float(seme) * 1.173
	for j in range(anelli + 1):
		var v := float(j) / float(anelli)
		var lat := (v - 0.5) * PI
		var cl := cos(lat)
		var sl := sin(lat)
		for i in range(riga):
			var u := float(i) / float(seg)
			var lon := u * TAU
			var dx := cl * cos(lon)
			var dz := cl * sin(lon)
			var nz := 0.17 * sin(dx * 3.2 + sx) * cos(dz * 2.8 - sx * 0.4)
			nz += 0.11 * sin(sl * 4.1 + sx * 1.6) * cos(dx * 3.7 - dz * 2.3 + sx * 0.8)
			nz += 0.065 * sin(dx * 7.1 + sl * 5.3 + sx * 2.2) * sin(dz * 6.3 - sx * 1.1)
			nz += 0.04 * sin((dx + dz) * 9.0 + sl * 6.0 + sx)
			var r := 1.0 + nz
			var p := Vector3(dx * rx * r, sl * ry * r, dz * rz * r)
			var fondo := -ry * 0.42
			if p.y < fondo:
				p.y = fondo + (p.y - fondo) * 0.12
			pos.append(p)
			nrm.append(Vector3.ZERO)
			uvs.append(Vector2(u * 1.8, v * 1.25))
	var tris: Array = []
	for j in range(anelli):
		for i in range(seg):
			var a := j * riga + i
			var b := a + 1
			var c := a + riga
			var d := c + 1
			for tri in [[a, b, c], [b, d, c]]:
				tris.append(tri)
				var p0: Vector3 = pos[int(tri[0])]
				var p1: Vector3 = pos[int(tri[1])]
				var p2: Vector3 = pos[int(tri[2])]
				var fn := (p2 - p0).cross(p1 - p0)
				nrm[int(tri[0])] = (nrm[int(tri[0])] as Vector3) + fn
				nrm[int(tri[1])] = (nrm[int(tri[1])] as Vector3) + fn
				nrm[int(tri[2])] = (nrm[int(tri[2])] as Vector3) + fn
	for j in range(anelli + 1):
		for i in range(riga):
			var idx := j * riga + i
			var n := (nrm[idx] as Vector3).normalized()
			if n == Vector3.ZERO:
				n = Vector3.UP
			nrm[idx] = n
		# cucitura: stessa normale del primo meridiano
		nrm[j * riga + seg] = nrm[j * riga]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tri in tris:
		for k in tri:
			var idx := int(k)
			st.set_normal(nrm[idx])
			st.set_uv(uvs[idx])
			st.add_vertex(pos[idx])
	return st.commit()


func _roccia(x: float, z: float, rx: float, ry: float, rz: float, seme: int, collide: bool = true, y_base: float = 0.0) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "RocciaSpiaggia"
	mi.mesh = _crea_roccia_mesh(seme, rx, ry, rz)
	mi.material_override = _mat_roccia
	var base_y := y_base
	if collide and y_base == 0.0:
		base_y = _quota_sabbia(x, z) - 0.25
	mi.position = Vector3(x, base_y + ry * 0.34, z)
	mi.rotation.y = _rng.randf_range(0.0, TAU)
	add_child(mi)
	if collide:
		var forma := CylinderShape3D.new()
		forma.radius = maxf(rx, rz) * 0.66
		forma.height = maxf(ry * 1.5, 1.0)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(x, base_y + forma.height * 0.5, z)
		_corpi_roccia.add_child(col)


func _costruisci_scogliera() -> void:
	# promontori rocciosi ai due lati della baia
	for lato in [-1.0, 1.0]:
		var sg: float = lato
		var cx := sg * 272.0
		for i in range(9):
			var x := cx + sg * _rng.randf_range(-34.0, 26.0)
			var z := z_shore(x) + _rng.randf_range(-6.0, 28.0)
			var rx := _rng.randf_range(7.0, 16.0)
			var ry := _rng.randf_range(5.0, 12.0)
			var rz := _rng.randf_range(7.0, 15.0)
			_roccia(x, z, rx, ry, rz, 100 + i + (0 if sg < 0.0 else 50), true, -1.2)
		# massi più piccoli attorno
		for i in range(8):
			var x := cx + sg * _rng.randf_range(-40.0, 34.0)
			var z := z_shore(x) + _rng.randf_range(2.0, 38.0)
			_roccia(x, z, _rng.randf_range(1.5, 3.8), _rng.randf_range(1.2, 3.0), _rng.randf_range(1.5, 3.6), 300 + i + (0 if sg < 0.0 else 40), false, 0.0)


func _costruisci_rocce() -> void:
	# rocce caratteristiche sulla spiaggia (come nel riferimento)
	var gruppi: Array = [
		[62.0, -207.0, 5.0, 7.2, 4.2, 12],
		[71.0, -210.0, 3.4, 5.2, 3.0, 13],
		[54.0, -210.0, 2.8, 3.6, 2.8, 14],
		[-46.0, -211.0, 4.2, 5.8, 3.8, 15],
		[-38.0, -207.0, 2.6, 3.4, 2.4, 16],
		[168.0, -202.0, 3.8, 4.8, 3.2, 17],
		[-160.0, -215.0, 3.6, 4.4, 3.0, 18],
		[224.0, -212.0, 4.8, 6.2, 4.0, 19],
	]
	for g in gruppi:
		_roccia(float(g[0]), float(g[1]), float(g[2]), float(g[3]), float(g[4]), int(g[5]), true, 0.0)
	# massi e sassi sparsi (modelli esistenti)
	for i in range(34):
		var x := _rng.randf_range(-240.0, 240.0)
		var t := _rng.randf_range(0.02, 0.80)
		var z := lerpf(z_back(x), z_shore(x), t)
		if _vicino_sentiero(x, z, 3.2):
			continue
		if _in_laguna(x, z, 1.1):
			continue
		var sc := _rng.randf_range(0.25, 0.75)
		var yq := _quota_sabbia(x, z)
		_piazza_modello(ENV_BOULDER if i % 4 == 0 else ENV_SASSO, x, z, sc, _rng.randf_range(0.0, TAU), false, yq - 0.03)


# ---------------------------------------------------------------- vegetazione costiera
func _in_laguna(x: float, z: float, fattore: float = 1.0) -> bool:
	for l in LAGUNE:
		var c: Vector3 = l["c"]
		var dx := (x - c.x) / (float(l["rx"]) * fattore)
		var dz := (z - c.z) / (float(l["rz"]) * fattore)
		if dx * dx + dz * dz < 1.0:
			return true
	return false


func _vicino_sentiero(x: float, z: float, d: float) -> bool:
	if sentiero.size() < 2:
		return false
	var p := Vector2(x, z)
	for i in range(sentiero.size() - 1):
		var a: Vector2 = sentiero[i]
		var b: Vector2 = sentiero[i + 1]
		var ab := b - a
		var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		if p.distance_to(a + ab * t) < d:
			return true
	return false


func _piazza_modello(scena: PackedScene, x: float, z: float, scala: float, yaw: float, billboard: bool = false, y: float = 0.0) -> void:
	var n := scena.instantiate() as Node3D
	n.position = Vector3(x, y, z)
	n.scale = Vector3.ONE * scala
	n.rotation.y = yaw
	add_child(n)
	if billboard:
		_prepara_billboard(n)


func _prepara_billboard(n: Node3D) -> void:
	var lista: Array = []
	if n is MeshInstance3D:
		lista.append(n)
	lista.append_array(n.find_children("*", "MeshInstance3D", true, false))
	for nodo in lista:
		var mi := nodo as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.get_active_material(s)
			if mat is StandardMaterial3D:
				var m := mat as StandardMaterial3D
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				m.alpha_scissor_threshold = 0.35
				m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
				m.billboard_keep_scale = true
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				m.albedo_color = Color(1.0, 1.0, 1.0)


func _crea_ciuffo(quanti: int, nome: String, col_bassa: Color, col_alta: Color, h_min: float, h_max: float, zone_x: Array, zone_t: Array, escludi_laguna: bool, raggio_esclusione: float, seme: int) -> void:
	# MultiMesh di ciuffi d'erba dorata / canne
	var rng := RandomNumberGenerator.new()
	rng.seed = seme
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(7):
		var ang := TAU * float(k) / 7.0 + rng.randf_range(-0.3, 0.3)
		var dirv := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-dirv.z, 0.0, dirv.x)
		var h := rng.randf_range(h_min, h_max)
		var w := 0.035
		var piega := dirv * rng.randf_range(0.05, 0.30)
		var base := dirv * rng.randf_range(0.0, 0.08)
		var a := base - side * w
		var b := base + side * w
		var c := base + Vector3(0.0, h, 0.0) + piega
		for v in [[a, col_bassa], [b, col_bassa], [c, col_alta]]:
			st.set_color(v[1])
			st.set_normal(Vector3.UP)
			var vv: Vector3 = v[0]
			st.add_vertex(vv)
	mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var pos: Array = []
	var col: Array = []
	for tentativo in quanti * 8:
		if pos.size() >= quanti:
			break
		var x := rng.randf_range(float(zone_x[0]), float(zone_x[1]))
		var t := rng.randf_range(float(zone_t[0]), float(zone_t[1]))
		var z := lerpf(z_back(x), z_shore(x), t)
		if escludi_laguna and _in_laguna(x, z, 1.03):
			continue
		if _vicino_sentiero(x, z, raggio_esclusione):
			continue
		if z > z_back(x) - 0.3:
			continue
		if t > 0.82:
			continue
		var sc := rng.randf_range(0.75, 1.5)
		var bas := Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * sc)
		pos.append(Transform3D(bas, Vector3(x, _quota_sabbia(x, z) - 0.01, z)))
		var g := rng.randf_range(0.78, 1.08)
		col.append(Color(g, g, g))
	mm.instance_count = pos.size()
	for i in range(pos.size()):
		mm.set_instance_transform(i, pos[i])
		mm.set_instance_color(i, col[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nome
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


func _crea_canneto_lagune() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 843
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(6):
		var ang := TAU * float(k) / 6.0 + rng.randf_range(-0.3, 0.3)
		var dirv := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-dirv.z, 0.0, dirv.x)
		var h := rng.randf_range(1.0, 1.75)
		var w := 0.04
		var piega := dirv * rng.randf_range(0.08, 0.35)
		var a := -side * w
		var b := side * w
		var c := Vector3(0.0, h, 0.0) + piega
		var col_b := Color(0.20, 0.32, 0.14)
		var col_a := Color(0.58, 0.62, 0.28)
		for v in [[a, col_b], [b, col_b], [c, col_a]]:
			st.set_color(v[1])
			st.set_normal(Vector3.UP)
			var vv: Vector3 = v[0]
			st.add_vertex(vv)
	mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var pos: Array = []
	var col: Array = []
	for tentativo in 1600:
		if pos.size() >= 340:
			break
		var l: Dictionary = LAGUNE[rng.randi_range(0, LAGUNE.size() - 1)]
		var c: Vector3 = l["c"]
		var a := rng.randf_range(0.0, TAU)
		var rr := rng.randf_range(0.96, 1.20)
		var px := c.x + sin(a) * float(l["rx"]) * rr
		var pz := c.z + cos(a) * float(l["rz"]) * rr
		if _vicino_sentiero(px, pz, 1.8):
			continue
		var sc := rng.randf_range(0.8, 1.45)
		var bas := Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * sc)
		pos.append(Transform3D(bas, Vector3(px, 0.04, pz)))
		var g := rng.randf_range(0.82, 1.15)
		col.append(Color(g, g, g))
	mm.instance_count = pos.size()
	for i in range(pos.size()):
		mm.set_instance_transform(i, pos[i])
		mm.set_instance_color(i, col[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "CannetoLagune"
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


func _costruisci_vegetazione() -> void:
	# erba dorata delle dune e canneto delle lagune
	_crea_ciuffo(1100, "ErbaDune", Color(0.55, 0.47, 0.20), Color(0.86, 0.76, 0.40), 0.22, 0.52, [-290.0, 290.0], [0.03, 0.78], true, 2.6, 841)
	_crea_canneto_lagune()
	# piante e alberi costieri lungo il retrospiaggia
	var tipi_albero: Array = [ENV_PINO, ENV_ULIVO, ENV_QUERCIA]
	var n_alb := 0
	for tentativo in 260:
		if n_alb >= 26:
			break
		var x := _rng.randf_range(-250.0, 250.0)
		var z := z_back(x) + _rng.randf_range(1.0, 13.0)
		if _in_laguna(x, z, 1.25) or _vicino_sentiero(x, z, 4.2):
			continue
		var sc := _rng.randf_range(0.95, 1.7)
		var scelta := _rng.randi_range(0, 2)
		var modello: PackedScene = tipi_albero[scelta]
		_piazza_modello(modello, x, z, sc, 0.0, true, 0.02)
		n_alb += 1
	# cespugli, arbusti, felci e fiori marini
	var n_cesp := 0
	for tentativo in 520:
		if n_cesp >= 64:
			break
		var x := _rng.randf_range(-260.0, 260.0)
		var t := _rng.randf_range(0.02, 0.90)
		var z := lerpf(z_back(x), z_shore(x), t)
		if _in_laguna(x, z, 1.05) or _vicino_sentiero(x, z, 2.8):
			continue
		var sc := _rng.randf_range(0.75, 1.45)
		var yq := _quota_sabbia(x, z)
		var r := _rng.randi_range(0, 3)
		if r == 0:
			_piazza_modello(ENV_CESPUGLIO, x, z, sc, _rng.randf_range(0.0, TAU), false, yq - 0.02)
		elif r == 1:
			_piazza_modello(ENV_ARBUSTO, x, z, sc, _rng.randf_range(0.0, TAU), false, yq - 0.02)
		elif r == 2:
			_piazza_modello(ENV_FELCE, x, z, sc, _rng.randf_range(0.0, TAU), false, yq - 0.02)
		else:
			_piazza_modello(ENV_FIORE, x, z, sc * 0.9, _rng.randf_range(0.0, TAU), false, yq - 0.02)
		n_cesp += 1


# ---------------------------------------------------------------- lagune
func _costruisci_lagune() -> void:
	for li in range(LAGUNE.size()):
		var l: Dictionary = LAGUNE[li]
		var c: Vector3 = l["c"]
		var rx: float = float(l["rx"])
		var rz: float = float(l["rz"])
		# specchio d'acqua ellittico
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var seg := 40
		for i in range(seg):
			var a0 := TAU * float(i) / float(seg)
			var a1 := TAU * float(i + 1) / float(seg)
			var p0 := Vector3(0.0, 0.052, 0.0)
			var p1 := Vector3(sin(a0) * rx, 0.052, cos(a0) * rz)
			var p2 := Vector3(sin(a1) * rx, 0.052, cos(a1) * rz)
			var u0 := Vector2(0.5, 0.5)
			var u1 := Vector2(0.5 + 0.5 * sin(a0), 0.5 + 0.5 * cos(a0))
			var u2 := Vector2(0.5 + 0.5 * sin(a1), 0.5 + 0.5 * cos(a1))
			for v in [[p0, u0], [p2, u2], [p1, u1]]:
				st.set_normal(Vector3.UP)
				var uv: Vector2 = v[1]
				st.set_uv(uv)
				var pt: Vector3 = v[0]
				st.add_vertex(pt)
		var mat := ShaderMaterial.new()
		mat.shader = LAGUNA_SHADER
		if _mat_laguna == null:
			_mat_laguna = mat
		var mi := MeshInstance3D.new()
		mi.name = "Laguna%d" % li
		mi.mesh = st.commit()
		mi.material_override = mat
		mi.position = Vector3(c.x, 0.0, c.z)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		# bordo di terra/giunco scuro attorno
		var st2 := SurfaceTool.new()
		st2.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(seg):
			var a0 := TAU * float(i) / float(seg)
			var a1 := TAU * float(i + 1) / float(seg)
			var q1 := Vector3(sin(a0) * rx, 0.043, cos(a0) * rz)
			var q2 := Vector3(sin(a1) * rx, 0.043, cos(a1) * rz)
			var q3 := Vector3(sin(a1) * rx * 1.16, 0.038, cos(a1) * rz * 1.16)
			var q4 := Vector3(sin(a0) * rx * 1.16, 0.038, cos(a0) * rz * 1.16)
			var col1 := Color(0.62, 0.55, 0.42)
			var col2 := Color(0.80, 0.74, 0.60)
			for v in [[q1, Vector2(q1.x / 5.0, q1.z / 5.0), col1], [q2, Vector2(q2.x / 5.0, q2.z / 5.0), col1], [q3, Vector2(q3.x / 5.0, q3.z / 5.0), col2],
					[q1, Vector2(q1.x / 5.0, q1.z / 5.0), col1], [q3, Vector2(q3.x / 5.0, q3.z / 5.0), col2], [q4, Vector2(q4.x / 5.0, q4.z / 5.0), col2]]:
				st2.set_normal(Vector3.UP)
				var uv2: Vector2 = v[1]
				var colv: Color = v[2]
				var pv: Vector3 = v[0]
				st2.set_uv(uv2)
				st2.set_color(colv)
				st2.add_vertex(pv)
		var mi2 := MeshInstance3D.new()
		mi2.name = "BordoLaguna%d" % li
		mi2.mesh = st2.commit()
		mi2.material_override = _mat_sabbia
		mi2.position = Vector3(c.x, 0.0, c.z)
		mi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi2)
		# canne e cespugli attorno alla laguna
		for k in range(26):
			var a := _rng.randf_range(0.0, TAU)
			var rr := _rng.randf_range(1.03, 1.20)
			var px := c.x + sin(a) * rx * rr
			var pz := c.z + cos(a) * rz * rr
			if _vicino_sentiero(px, pz, 2.0):
				continue
			if k % 3 == 0:
				_piazza_modello(ENV_ARBUSTO, px, pz, _rng.randf_range(1.0, 1.5), _rng.randf_range(0.0, TAU), false, 0.04)
			elif k % 3 == 1:
				_piazza_modello(ENV_CESPUGLIO, px, pz, _rng.randf_range(0.9, 1.4), _rng.randf_range(0.0, TAU), false, 0.04)
			else:
				_piazza_modello(ENV_FELCE, px, pz, _rng.randf_range(0.9, 1.3), _rng.randf_range(0.0, TAU), false, 0.04)


func _costruisci_barriera_riva() -> void:
	# barriera invisibile (layer 2) sulla battigia: non si entra in mare
	var corpo := StaticBody3D.new()
	corpo.name = "BarrieraRiva"
	corpo.collision_layer = 2
	corpo.collision_mask = 0
	var x := -385.0
	while x <= 385.0:
		var forma := BoxShape3D.new()
		forma.size = Vector3(10.6, 2.4, 1.0)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(x, 1.2, z_shore(x) + 1.5)
		corpo.add_child(col)
		x += 10.0
	add_child(corpo)
