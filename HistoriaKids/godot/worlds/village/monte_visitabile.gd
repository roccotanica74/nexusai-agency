extends Node3D

## Monte Pulchiana visitabile: cupola di granito rosato percorribile a piedi,
## sentiero a tornanti scavato nel terreno fino alla vetta, rocce, pareti rocciose,
## cespugli e macchia mediterranea. Il terreno ha collisione trimesh.

const TERRENO_SHADER := preload("res://worlds/village/monte_terreno.gdshader")
const TEX_TERRA := preload("res://assets/textures/ground/dirt_path.png")
const TEX_ERBA := preload("res://assets/textures/ground/grass_ground_diff_1k.jpg")
const TEX_ROCCIA := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const ENV_SASSO := preload("res://assets/models/env/Sasso_v01.glb")
const ENV_BOULDER := preload("res://assets/models/env/Boulder_v01.glb")
const ENV_CESPUGLIO := preload("res://assets/models/env/Cespuglio_v01.glb")
const ENV_ARBUSTO := preload("res://assets/models/env/Arbusto_v01.glb")
const ENV_FELCE := preload("res://assets/models/env/Felce_v01.glb")
const ENV_FIORE := preload("res://assets/models/env/Fiore_v01.glb")
const ENV_PINO := preload("res://assets/models/env/Pino_v01.glb")
const ENV_QUERCIA := preload("res://assets/models/env/Quercia_v01.glb")
const ENV_ULIVO := preload("res://assets/models/env/Ulivo_v01.glb")

const CENTRO := Vector2(245.0, 130.0)
const RAGGIO := 78.0
const ALTEZZA := 64.0
const PUNTI_SENTIERO := 112
const ANG_START := -2.115
const GIRI := 1.35

var village: Node = null
var trailhead := Vector2.ZERO
var sentiero_xz: Array = []

var _rng := RandomNumberGenerator.new()
var _sentiero: Array = []   # {x,z,h,t}
var _mat_terreno: ShaderMaterial
var _mat_roccia: ShaderMaterial
var _fisica: StaticBody3D
var _mat_sentiero: StandardMaterial3D


func _ready() -> void:
	_rng.seed = 55221
	_mat_terreno = ShaderMaterial.new()
	_mat_terreno.shader = TERRENO_SHADER
	_mat_terreno.set_shader_parameter("tex_erba", TEX_ERBA)
	_mat_terreno.set_shader_parameter("tex_roccia", TEX_ROCCIA)
	_mat_roccia = ShaderMaterial.new()
	_mat_roccia.shader = TERRENO_SHADER
	_mat_roccia.set_shader_parameter("tex_erba", TEX_ERBA)
	_mat_roccia.set_shader_parameter("tex_roccia", TEX_ROCCIA)
	_mat_roccia.set_shader_parameter("forza_roccia", 1.0)
	_mat_sentiero = StandardMaterial3D.new()
	_mat_sentiero.albedo_texture = TEX_TERRA
	_mat_sentiero.albedo_color = Color(0.68, 0.58, 0.45)
	_mat_sentiero.roughness = 1.0
	_mat_sentiero.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_sentiero.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_fisica = StaticBody3D.new()
	_fisica.name = "CollisioneMonte"
	_fisica.collision_layer = 1
	_fisica.collision_mask = 0
	add_child(_fisica)
	_costruisci_sentiero_dati()
	_costruisci_terreno()
	_costruisci_sentiero_visivo()
	_costruisci_rocce_e_piante()
	_costruisci_vetta()
	if village != null:
		for p in _sentiero:
			village.call("_occupa", Vector3(float(p["x"]), 0.0, float(p["z"])), 2.4)


# ---------------------------------------------------------------- dati sentiero
func _h_sentiero(t: float) -> float:
	var s := t * t * (3.0 - 2.0 * t)
	return ALTEZZA * s


func _costruisci_sentiero_dati() -> void:
	_sentiero = []
	for i in range(PUNTI_SENTIERO + 1):
		var t := float(i) / float(PUNTI_SENTIERO)
		var ang := ANG_START + TAU * GIRI * t
		var r := RAGGIO * (1.0 - 0.93 * t)
		var x := CENTRO.x + sin(ang) * r
		var z := CENTRO.y + cos(ang) * r
		_sentiero.append({"x": x, "z": z, "h": _h_sentiero(minf(t, 1.0)), "t": t})
		if i < PUNTI_SENTIERO:
			sentiero_xz.append(Vector2(x, z))
	trailhead = Vector2(float(_sentiero[0]["x"]), float(_sentiero[0]["z"]))


func _dist_sentiero(x: float, z: float) -> float:
	var migliore := 1.0e9
	for i in range(_sentiero.size()):
		var p: Dictionary = _sentiero[i]
		var dx := x - float(p["x"])
		var dz := z - float(p["z"])
		var d := dx * dx + dz * dz
		if d < migliore:
			migliore = d
	return sqrt(migliore)


func _altezza(x: float, z: float) -> float:
	var dx := x - CENTRO.x
	var dz := z - CENTRO.y
	var r := sqrt(dx * dx + dz * dz)
	var u := r / RAGGIO
	if u >= 1.0:
		return -0.10
	var ang := atan2(dx, dz)
	# cupola di granito con creste e irregolarita'
	var base := ALTEZZA * pow(cos(u * PI * 0.5), 1.25)
	var rumore := (sin(ang * 5.0 + u * 8.0) * 0.55 + sin(ang * 9.0 - u * 6.0 + 1.3) * 0.32) * 2.6 * sin(u * PI)
	var creste := 1.0 + 0.07 * sin(ang * 4.0 + 0.6) * sin(u * PI)
	var h := maxf(0.0, base * creste + rumore)
	# sentiero scavato/rilevato fino alla vetta
	var migliore := 1.0e9
	var h_sent := 0.0
	for i in range(_sentiero.size()):
		var p: Dictionary = _sentiero[i]
		var ddx := x - float(p["x"])
		var ddz := z - float(p["z"])
		var d2 := ddx * ddx + ddz * ddz
		if d2 < migliore:
			migliore = d2
			h_sent = float(p["h"])
	var d_s := sqrt(migliore)
	var w := 1.0 - smoothstep(4.5, 9.0, d_s)
	h = lerpf(h, h_sent, w)
	if u > 0.985:
		h = lerpf(h, -0.10, smoothstep(0.985, 1.0, u))
	return h


func _normale(x: float, z: float) -> Vector3:
	var e := 0.7
	var hl := _altezza(x - e, z)
	var hr := _altezza(x + e, z)
	var hd := _altezza(x, z - e)
	var hu := _altezza(x, z + e)
	var dx := (hr - hl) / (2.0 * e)
	var dz := (hu - hd) / (2.0 * e)
	return Vector3(-dx, 1.0, -dz).normalized()


# ---------------------------------------------------------------- mesh terreno
func _costruisci_terreno() -> void:
	var ns := 120
	var nr := 36
	var verts: Array = []
	var norms: Array = []
	var uvs: Array = []
	for j in range(nr + 1):
		var rr := RAGGIO * float(j) / float(nr)
		for i in range(ns):
			var ang := TAU * float(i) / float(ns)
			var x := CENTRO.x + sin(ang) * rr
			var z := CENTRO.y + cos(ang) * rr
			var y := _altezza(x, z)
			if j == nr:
				y = -0.12
			if j == 0:
				y = ALTEZZA
			verts.append(Vector3(x, y, z))
			norms.append(Vector3.UP if j == 0 else _normale(x, z))
			uvs.append(Vector2(x / 10.0, z / 10.0))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var riga := ns
	# centro: triangoli a ventaglio dal centro ripetuto (j=0) al primo anello (j=1)
	for i in range(ns):
		var i1 := (i + 1) % ns
		for k in [0, 1 * riga + i1, 1 * riga + i]:
			st.set_normal(norms[k] if k != 0 else Vector3.UP)
			st.set_uv(uvs[k])
			st.add_vertex(verts[k])
	for j in range(1, nr):
		for i in range(ns):
			var i1 := (i + 1) % ns
			var a := j * riga + i
			var b := j * riga + i1
			var c := (j + 1) * riga + i
			var d := (j + 1) * riga + i1
			for k in [a, b, c, b, d, c]:
				st.set_normal(norms[k])
				st.set_uv(uvs[k])
				st.add_vertex(verts[k])
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = "TerrenoMonte"
	mi.mesh = mesh
	mi.material_override = _mat_terreno
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)
	var forma := mesh.create_trimesh_shape()
	forma.backface_collision = true
	var col := CollisionShape3D.new()
	col.shape = forma
	_fisica.add_child(col)


# ---------------------------------------------------------------- sentiero visivo
func _costruisci_sentiero_visivo() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var semilarg := 1.15
	for i in range(_sentiero.size() - 1):
		var p0: Dictionary = _sentiero[i]
		var p1: Dictionary = _sentiero[i + 1]
		var x0: float = float(p0["x"])
		var z0: float = float(p0["z"])
		var h0: float = float(p0["h"]) + 0.17
		var x1: float = float(p1["x"])
		var z1: float = float(p1["z"])
		var h1: float = float(p1["h"]) + 0.17
		var t0x := x1 - x0
		var t0z := z1 - z0
		var ln := sqrt(t0x * t0x + t0z * t0z)
		if ln < 0.0001:
			continue
		var nx := t0z / ln
		var nz := -t0x / ln
		var a := Vector3(x0 - nx * semilarg, h0, z0 - nz * semilarg)
		var b := Vector3(x0 + nx * semilarg, h0, z0 + nz * semilarg)
		var c := Vector3(x1 + nx * semilarg, h1, z1 + nz * semilarg)
		var d := Vector3(x1 - nx * semilarg, h1, z1 - nz * semilarg)
		var v0: float = float(p0["t"]) * 130.0
		var v1: float = float(p1["t"]) * 130.0
		var uvs := [Vector2(0.0, v0), Vector2(1.0, v0), Vector2(1.0, v1), Vector2(0.0, v1), Vector2(0.0, v0), Vector2(1.0, v1), Vector2(0.0, v1)]
		for k in [a, b, c, a, c, d, a, d]:
			pass
		for tri in [[a, b, c, Vector2(0.0, v0), Vector2(1.0, v0), Vector2(1.0, v1)], [a, c, d, Vector2(0.0, v0), Vector2(1.0, v1), Vector2(0.0, v1)]]:
			for q in range(3):
				st.set_normal(Vector3.UP)
				st.set_uv(tri[3 + q])
				st.add_vertex(tri[q])
	var mi := MeshInstance3D.new()
	mi.name = "SentieroMonte"
	mi.mesh = st.commit()
	mi.material_override = _mat_sentiero
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


# ---------------------------------------------------------------- rocce, pareti e piante
func _crea_roccia_mesh(seme: int, rx: float, ry: float, rz: float) -> ArrayMesh:
	# masso di granito con deformazione continua e normali morbide
	var anelli := 13
	var seg := 22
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
			var nz := 0.18 * sin(dx * 3.1 + sx) * cos(dz * 2.7 - sx * 0.4)
			nz += 0.12 * sin(sl * 4.3 + sx * 1.6) * cos(dx * 3.6 - dz * 2.2 + sx * 0.8)
			nz += 0.07 * sin(dx * 6.8 + sl * 5.2 + sx * 2.2) * sin(dz * 6.1 - sx * 1.1)
			nz += 0.045 * sin((dx + dz) * 8.5 + sl * 5.7 + sx)
			var r := 1.0 + nz
			var p := Vector3(dx * rx * r, sl * ry * r, dz * rz * r)
			var fondo := -ry * 0.46
			if p.y < fondo:
				p.y = fondo + (p.y - fondo) * 0.10
			pos.append(p)
			nrm.append(Vector3.ZERO)
			uvs.append(Vector2(u * 2.0, v * 1.4))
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


func _roccia_monte(x: float, z: float, rx: float, ry: float, rz: float, seme: int, collide: bool = true) -> void:
	var y0 := _altezza(x, z)
	var mi := MeshInstance3D.new()
	mi.name = "RocciaMonte"
	mi.mesh = _crea_roccia_mesh(seme, rx, ry, rz)
	mi.material_override = _mat_roccia
	mi.position = Vector3(x, y0 + ry * 0.20, z)
	mi.rotation.y = _rng.randf_range(0.0, TAU)
	add_child(mi)
	if collide:
		var forma := CylinderShape3D.new()
		forma.radius = maxf(rx, rz) * 0.58
		forma.height = maxf(ry * 1.3, 1.0)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(x, y0 + forma.height * 0.36, z)
		_fisica.add_child(col)


func _piazza_modello(scena: PackedScene, x: float, z: float, scala: float, yaw: float, billboard: bool = false) -> void:
	var y := _altezza(x, z)
	if y < -0.05:
		return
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


func _costruisci_rocce_e_piante() -> void:
	# pareti rocciose e grossi massi sparsi sui fianchi (lontani dal sentiero)
	var grandi: Array = [
		[-0.35, 0.58, 12.0, 6.2, 9.0], [0.42, 0.68, 10.0, 5.2, 8.0], [1.18, 0.54, 11.0, 5.8, 8.5],
		[1.92, 0.70, 9.5, 5.0, 7.5], [2.62, 0.54, 12.0, 6.4, 9.0], [3.42, 0.64, 10.0, 5.2, 8.0],
		[4.22, 0.72, 9.0, 4.8, 7.5], [4.92, 0.58, 10.5, 5.6, 8.0], [5.62, 0.74, 8.5, 4.6, 7.0],
		[0.12, 0.84, 6.5, 3.8, 5.5], [2.25, 0.86, 6.0, 3.6, 5.0],
	]
	var sidx := 0
	for g in grandi:
		var ang: float = float(g[0])
		var u: float = float(g[1])
		var x := CENTRO.x + sin(ang) * RAGGIO * u
		var z := CENTRO.y + cos(ang) * RAGGIO * u
		var rx_g: float = float(g[2])
		var ry_g: float = float(g[3])
		var rz_g: float = float(g[4])
		if _dist_sentiero(x, z) < maxf(rx_g, rz_g) * 0.95 + 2.5:
			continue
		_roccia_monte(x, z, rx_g, ry_g, rz_g, 500 + sidx, true)
		sidx += 1
	# massi e sassi vicino al sentiero e sui pendii
	for i in range(70):
		var ang := _rng.randf_range(0.0, TAU)
		var u := _rng.randf_range(0.12, 0.97)
		var x := CENTRO.x + sin(ang) * RAGGIO * u
		var z := CENTRO.y + cos(ang) * RAGGIO * u
		var ds := _dist_sentiero(x, z)
		if ds < 2.2:
			continue
		if i % 9 == 0 and ds > 3.0:
			_roccia_monte(x, z, _rng.randf_range(1.2, 2.6), _rng.randf_range(1.0, 2.4), _rng.randf_range(1.2, 2.4), 600 + i, false)
		else:
			var sc := _rng.randf_range(0.3, 1.1)
			_piazza_modello(ENV_BOULDER if i % 5 == 0 else ENV_SASSO, x, z, sc, _rng.randf_range(0.0, TAU), false)
	# cespugli, arbusti, felci, fiori e alberi sui pendii piu' dolci
	for i in range(150):
		var ang := _rng.randf_range(0.0, TAU)
		var u := _rng.randf_range(0.30, 0.93)
		var x := CENTRO.x + sin(ang) * RAGGIO * u
		var z := CENTRO.y + cos(ang) * RAGGIO * u
		if _dist_sentiero(x, z) < 2.3:
			continue
		var nrm := _normale(x, z)
		var pendio := 1.0 - nrm.y
		if pendio > 0.42:
			continue
		var sc := _rng.randf_range(0.8, 1.5)
		var r := _rng.randi_range(0, 5)
		if r <= 1:
			_piazza_modello(ENV_CESPUGLIO, x, z, sc, _rng.randf_range(0.0, TAU), false)
		elif r == 2:
			_piazza_modello(ENV_ARBUSTO, x, z, sc, _rng.randf_range(0.0, TAU), false)
		elif r == 3:
			_piazza_modello(ENV_FELCE, x, z, sc, _rng.randf_range(0.0, TAU), false)
		elif r == 4:
			_piazza_modello(ENV_FIORE, x, z, sc * 0.9, _rng.randf_range(0.0, TAU), false)
		else:
			var tipi: Array = [ENV_PINO, ENV_QUERCIA, ENV_ULIVO]
			_piazza_modello(tipi[_rng.randi_range(0, 2)], x, z, _rng.randf_range(0.9, 1.5), 0.0, true)


func _costruisci_vetta() -> void:
	# ometto di pietre sulla cima (punto di arrivo)
	var h_c := _altezza(CENTRO.x, CENTRO.y)
	var corpo := StaticBody3D.new()
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	add_child(corpo)
	for k in range(4):
		var sfera := SphereMesh.new()
		sfera.radius = 0.42 - float(k) * 0.07
		sfera.height = 0.30
		sfera.radial_segments = 8
		sfera.rings = 4
		var mi := MeshInstance3D.new()
		mi.name = "OmettoVetta%d" % k
		mi.mesh = sfera
		mi.material_override = _mat_roccia
		mi.position = Vector3(CENTRO.x + 1.6, h_c + 0.16 + float(k) * 0.24, CENTRO.y + 1.2)
		add_child(mi)
	var forma := CylinderShape3D.new()
	forma.radius = 0.55
	forma.height = 1.4
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(CENTRO.x + 1.6, h_c + 0.7, CENTRO.y + 1.2)
	corpo.add_child(col)
	if village != null:
		village.call("_occupa", Vector3(CENTRO.x + 1.6, 0.0, CENTRO.y + 1.2), 1.4)
