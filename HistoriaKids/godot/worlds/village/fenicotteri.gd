extends Node3D

## Fenicotteri nelle lagune costiere: alcuni camminano/becchettano nell'acqua bassa,
## altri volano in coppia sopra le lagune e la spiaggia con ali animate.

const SHADER_FENICOTTERO := preload("res://worlds/village/fenicottero.gdshader")

var lagune: Array = []
var _rng := RandomNumberGenerator.new()
var _nuotatori: Array = []
var _volatori: Array = []
var _tempo := 0.0

const ROSA := Color(0.94, 0.58, 0.62)
const ROSA_SCURO := Color(0.88, 0.36, 0.46)
const ROSA_CHIARO := Color(0.98, 0.84, 0.84)
const NERO := Color(0.07, 0.07, 0.08)
const BECCO := Color(0.95, 0.80, 0.76)
const ZAMPE := Color(0.78, 0.55, 0.55)


func _ready() -> void:
	_rng.seed = 2027
	if lagune.is_empty():
		return
	# --- fenicotteri a terra / nell'acqua bassa
	for li in range(lagune.size()):
		var l: Dictionary = lagune[li]
		var c: Vector3 = l["c"]
		var rx: float = float(l["rx"])
		var rz: float = float(l["rz"])
		for k in range(3):
			var nodo := Node3D.new()
			nodo.name = "FenicotteroLaguna%d_%d" % [li, k]
			var mi := MeshInstance3D.new()
			mi.mesh = _crea_mesh_terra()
			var mat := ShaderMaterial.new()
			mat.shader = SHADER_FENICOTTERO
			mat.set_shader_parameter("fase", 0.0)
			mat.set_shader_parameter("velocita", 0.0)
			mat.set_shader_parameter("ampiezza", 0.0)
			mi.material_override = mat
			nodo.add_child(mi)
			add_child(nodo)
			var raggio_f := _rng.randf_range(0.25, 0.62)
			var ang := _rng.randf_range(0.0, TAU)
			var vel := _rng.randf_range(0.012, 0.028) * (1.0 if k % 2 == 0 else -1.0)
			_nuotatori.append({
				"nodo": nodo, "c": c, "rx": rx, "rz": rz, "rf": raggio_f,
				"ang": ang, "vel": vel, "fase": _rng.randf_range(0.0, TAU),
				"scala": _rng.randf_range(1.08, 1.26),
			})
	# --- fenicotteri in volo (2 coppie)
	var coppie: Array = [
		{"c": Vector3(-62.0, 0.0, -192.0), "rx": 44.0, "rz": 28.0, "alt": 9.0, "vel": 0.062, "fase": 0.3, "base": 0.0},
		{"c": Vector3(132.0, 0.0, -192.0), "rx": 50.0, "rz": 32.0, "alt": 12.0, "vel": -0.055, "fase": 2.2, "base": 0.0},
	]
	for ci in range(coppie.size()):
		var cop: Dictionary = coppie[ci]
		for k in range(2):
			var nodo := Node3D.new()
			nodo.name = "FenicotteroVolo%d_%d" % [ci, k]
			var mi := MeshInstance3D.new()
			mi.mesh = _crea_mesh_volo()
			var mat := ShaderMaterial.new()
			mat.shader = SHADER_FENICOTTERO
			mat.set_shader_parameter("fase", _rng.randf_range(0.0, TAU))
			mat.set_shader_parameter("velocita", 5.2)
			mat.set_shader_parameter("ampiezza", 0.75)
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			nodo.add_child(mi)
			add_child(nodo)
			_volatori.append({
				"nodo": nodo, "c": cop["c"], "rx": float(cop["rx"]) + float(k) * 7.0,
				"rz": float(cop["rz"]) + float(k) * 5.0, "alt": float(cop["alt"]) + float(k) * 2.8,
				"vel": float(cop["vel"]), "fase": float(cop["fase"]) + float(k) * 0.38 + ci * 1.7,
				"scala": _rng.randf_range(1.85, 2.15), "k": k,
			})


# ---------------------------------------------------------------- mesh procedurale
func _add_vertis(st: SurfaceTool, pos: Vector3, nrm: Vector3, col: Color) -> void:
	st.set_normal(nrm)
	st.set_color(col)
	st.add_vertex(pos)


func _sfera(st: SurfaceTool, centro: Vector3, raggi: Vector3, col: Color, seg: int = 10, anelli: int = 7) -> void:
	for j in range(anelli):
		var t0 := float(j) / float(anelli)
		var t1 := float(j + 1) / float(anelli)
		var la0 := (t0 - 0.5) * PI
		var la1 := (t1 - 0.5) * PI
		for i in range(seg):
			var lo0 := TAU * float(i) / float(seg)
			var lo1 := TAU * float(i + 1) / float(seg)
			var p00 := _pt_sfera(centro, raggi, la0, lo0)
			var p01 := _pt_sfera(centro, raggi, la0, lo1)
			var p10 := _pt_sfera(centro, raggi, la1, lo0)
			var p11 := _pt_sfera(centro, raggi, la1, lo1)
			for p in [p00, p01, p11, p00, p11, p10]:
				_add_vertis(st, p, _nr_sfera(centro, raggi, p), col)


func _pt_sfera(centro: Vector3, raggi: Vector3, lat: float, lon: float) -> Vector3:
	return centro + Vector3(cos(lat) * cos(lon) * raggi.x, sin(lat) * raggi.y, cos(lat) * sin(lon) * raggi.z)


func _nr_sfera(centro: Vector3, raggi: Vector3, p: Vector3) -> Vector3:
	var d := p - centro
	return Vector3(d.x / (raggi.x * raggi.x), d.y / (raggi.y * raggi.y), d.z / (raggi.z * raggi.z)).normalized()


func _tubo(st: SurfaceTool, pts: Array, raggi: Array, col: Color, seg: int = 7) -> void:
	for k in range(pts.size() - 1):
		var a: Vector3 = pts[k]
		var b: Vector3 = pts[k + 1]
		var r0: float = float(raggi[k])
		var r1: float = float(raggi[k + 1])
		var dirv := (b - a).normalized()
		var ref := Vector3(0.0, 0.0, 1.0) if absf(dirv.z) < 0.9 else Vector3(1.0, 0.0, 0.0)
		var u := dirv.cross(ref).normalized()
		var v := dirv.cross(u).normalized()
		for i in range(seg):
			var a0 := TAU * float(i) / float(seg)
			var a1 := TAU * float(i + 1) / float(seg)
			var n0 := u * cos(a0) + v * sin(a0)
			var n1 := u * cos(a1) + v * sin(a1)
			var p0 := a + n0 * r0
			var p1 := a + n1 * r0
			var p2 := b + n1 * r1
			var p3 := b + n0 * r1
			for vv in [[p0, n0], [p1, n1], [p2, n1], [p0, n0], [p2, n1], [p3, n0]]:
				_add_vertis(st, vv[0], vv[1], col)


func _crea_mesh_terra() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# corpo
	_sfera(st, Vector3(0.0, 1.02, 0.0), Vector3(0.21, 0.25, 0.42), ROSA)
	# ali ripiegate
	_sfera(st, Vector3(0.19, 1.06, 0.03), Vector3(0.07, 0.19, 0.34), ROSA_SCURO)
	_sfera(st, Vector3(-0.19, 1.06, 0.03), Vector3(0.07, 0.19, 0.34), ROSA_SCURO)
	# collo a S
	_tubo(st, [Vector3(0.0, 1.14, -0.28), Vector3(0.0, 1.34, -0.35), Vector3(0.0, 1.52, -0.29), Vector3(0.0, 1.64, -0.36), Vector3(0.0, 1.71, -0.47)],
		[0.085, 0.060, 0.052, 0.050, 0.056], ROSA_CHIARO)
	# testa e becco
	_sfera(st, Vector3(0.0, 1.72, -0.50), Vector3(0.075, 0.075, 0.085), ROSA_CHIARO, 8, 6)
	_tubo(st, [Vector3(0.0, 1.71, -0.55), Vector3(0.0, 1.65, -0.68), Vector3(0.0, 1.58, -0.79)], [0.040, 0.032, 0.010], BECCO)
	_tubo(st, [Vector3(0.0, 1.61, -0.735), Vector3(0.0, 1.58, -0.79)], [0.026, 0.008], NERO)
	# occhi
	_sfera(st, Vector3(0.060, 1.74, -0.54), Vector3(0.014, 0.014, 0.014), NERO, 6, 4)
	_sfera(st, Vector3(-0.060, 1.74, -0.54), Vector3(0.014, 0.014, 0.014), NERO, 6, 4)
	# zampe
	_tubo(st, [Vector3(0.075, 0.86, 0.04), Vector3(0.075, 0.45, 0.0), Vector3(0.075, 0.05, 0.02)], [0.032, 0.024, 0.020], ZAMPE, 5)
	_tubo(st, [Vector3(-0.075, 0.86, 0.04), Vector3(-0.075, 0.45, 0.0), Vector3(-0.075, 0.05, 0.02)], [0.032, 0.024, 0.020], ZAMPE, 5)
	return st.commit()


func _crea_mesh_volo() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# corpo orizzontale (muso verso -Z)
	_sfera(st, Vector3(0.0, 0.0, 0.0), Vector3(0.18, 0.16, 0.46), ROSA)
	# coda
	_tubo(st, [Vector3(0.0, 0.02, 0.40), Vector3(0.0, 0.02, 0.62)], [0.07, 0.02], ROSA_SCURO)
	# collo disteso in avanti
	_tubo(st, [Vector3(0.0, 0.04, -0.34), Vector3(0.0, 0.07, -0.58), Vector3(0.0, 0.03, -0.86), Vector3(0.0, 0.02, -1.06)],
		[0.080, 0.058, 0.050, 0.050], ROSA_CHIARO)
	_sfera(st, Vector3(0.0, 0.02, -1.10), Vector3(0.068, 0.068, 0.078), ROSA_CHIARO, 8, 6)
	_tubo(st, [Vector3(0.0, 0.01, -1.15), Vector3(0.0, -0.02, -1.28), Vector3(0.0, -0.05, -1.38)], [0.036, 0.028, 0.009], BECCO)
	_tubo(st, [Vector3(0.0, -0.03, -1.33), Vector3(0.0, -0.05, -1.38)], [0.023, 0.007], NERO)
	# zampe penzolanti all'indietro
	_tubo(st, [Vector3(0.07, -0.04, 0.34), Vector3(0.07, -0.06, 0.78), Vector3(0.07, -0.06, 1.10)], [0.022, 0.018, 0.014], ZAMPE, 5)
	_tubo(st, [Vector3(-0.07, -0.04, 0.34), Vector3(-0.07, -0.06, 0.78), Vector3(-0.07, -0.06, 1.10)], [0.022, 0.018, 0.014], ZAMPE, 5)
	# ali distese con punte nere
	for lato in [-1.0, 1.0]:
		var sg: float = lato
		var sA := Vector3(sg * 0.12, 0.07, -0.14)
		var sB := Vector3(sg * 0.12, 0.06, 0.30)
		var mA := Vector3(sg * 0.62, 0.06, -0.20)
		var mB := Vector3(sg * 0.62, 0.05, 0.38)
		for tri in [[sA, sB, mB], [sA, mB, mA]]:
			for p in tri:
				_add_vertis(st, p, Vector3.UP, ROSA_SCURO)
		var tip := Vector3(sg * 1.10, 0.05, 0.10)
		for p in [mA, mB, tip]:
			_add_vertis(st, p, Vector3.UP, NERO)
	return st.commit()


# ---------------------------------------------------------------- movimento
func _process(delta: float) -> void:
	_tempo += delta
	for d in _nuotatori:
		var nodo: Node3D = d["nodo"]
		var c: Vector3 = d["c"]
		var rx: float = float(d["rx"])
		var rz: float = float(d["rz"])
		var rf: float = float(d["rf"])
		var ang: float = float(d["ang"]) + _tempo * float(d["vel"])
		var px := c.x + sin(ang) * rx * rf
		var pz := c.z + cos(ang) * rz * rf
		nodo.position = Vector3(px, 0.018 + sin(_tempo * 1.3 + float(d["fase"])) * 0.02, pz)
		var dirv := Vector3(cos(ang) * rx, 0.0, -sin(ang) * rz) * (1.0 if float(d["vel"]) >= 0.0 else -1.0)
		if dirv.length() > 0.001:
			nodo.rotation.y = atan2(-dirv.x, -dirv.z)
		# becca di tanto in tanto chinando il collo in avanti
		nodo.rotation.x = maxf(0.0, sin(_tempo * 0.55 + float(d["fase"]))) * -0.28
		var sc: float = float(d["scala"])
		nodo.scale = Vector3.ONE * sc
	for d in _volatori:
		var nodo2: Node3D = d["nodo"]
		var c2: Vector3 = d["c"]
		var rx2: float = float(d["rx"])
		var rz2: float = float(d["rz"])
		var alt: float = float(d["alt"])
		var ang := float(d["fase"]) + _tempo * float(d["vel"])
		var px := c2.x + cos(ang) * rx2
		var pz := c2.z + sin(ang) * rz2
		var py := alt + sin(_tempo * 0.35 + float(d["fase"])) * 1.6
		nodo2.position = Vector3(px, py, pz)
		var dirv := Vector3(-sin(ang) * rx2 * float(d["vel"]), 0.0, cos(ang) * rz2 * float(d["vel"]))
		if dirv.length() > 0.001:
			nodo2.rotation.y = atan2(-dirv.x, -dirv.z)
		nodo2.rotation.z = 0.22 * signf(float(d["vel"]))
		var sc2: float = float(d["scala"])
		nodo2.scale = Vector3.ONE * sc2
