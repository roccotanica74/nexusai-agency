extends Node3D

## Uccelli del cielo: stormi in formazione, uccelli singoli a varie altezze e
## due aquile che volteggiano in alto in zone diverse. Ali animate nello shader.

const UCCELLO_SHADER := preload("res://worlds/village/uccello.gdshader")

## Centro dell'area in cui volano gli uccelli (impostato prima di add_child).
## Default (0,0,0) per il villaggio della Gallura; per Torres si imposta il
## centro della montagna/insediamento.
var centro := Vector3.ZERO

var _tempo := 0.0
var _notte := 0.0
var _visibile := true
var _gruppi: Array = []
var _mesh: ArrayMesh
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 77031
	_mesh = _crea_mesh_uccello()
	# --- stormi
	_crea_stormo("Stormo1", 11, 0.0, -38.0, 40.0, 31.0, 0.048, 0.0, 0.58, Color(0.12, 0.12, 0.15), 7.4)
	_crea_stormo("Stormo2", 9, 62.0, 20.0, 46.0, 38.0, -0.042, 1.8, 0.52, Color(0.15, 0.14, 0.16), 7.8)
	_crea_stormo("Stormo3", 7, -58.0, -34.0, 36.0, 45.0, 0.055, 3.4, 0.60, Color(0.11, 0.11, 0.13), 7.0)
	# --- uccelli singoli a varie altezze e in zone diverse
	_crea_sciolti(10)
	# --- due aquile che volteggiano in alto
	_crea_aquile()
	_process(0.0)


func _crea_mesh_uccello() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris: Array = [
		# corpo
		[Vector3(0.0, 0.0, -0.50), Vector3(-0.10, 0.0, 0.02), Vector3(0.0, 0.02, 0.06)],
		[Vector3(0.0, 0.0, -0.50), Vector3(0.0, 0.02, 0.06), Vector3(0.10, 0.0, 0.02)],
		[Vector3(0.0, 0.02, 0.06), Vector3(-0.10, 0.0, 0.02), Vector3(0.0, 0.01, 0.44)],
		[Vector3(0.0, 0.02, 0.06), Vector3(0.0, 0.01, 0.44), Vector3(0.10, 0.0, 0.02)],
		# ala sinistra
		[Vector3(-0.07, 0.0, -0.14), Vector3(-1.08, 0.04, 0.10), Vector3(-0.56, 0.0, 0.28)],
		[Vector3(-0.07, 0.0, -0.14), Vector3(-0.56, 0.0, 0.28), Vector3(-0.07, 0.0, 0.18)],
		# ala destra
		[Vector3(0.07, 0.0, -0.14), Vector3(0.56, 0.0, 0.28), Vector3(1.08, 0.04, 0.10)],
		[Vector3(0.07, 0.0, -0.14), Vector3(0.07, 0.0, 0.18), Vector3(0.56, 0.0, 0.28)],
	]
	for t in tris:
		for p in t:
			st.set_normal(Vector3.UP)
			st.add_vertex(p)
	return st.commit()


func _nuovo_gruppo(nome: String, quanti: int, colore: Color, velocita: float, ampiezza: float, materiale: ShaderMaterial = null) -> MultiMesh:
	var mat := materiale
	if mat == null:
		mat = ShaderMaterial.new()
		mat.shader = UCCELLO_SHADER
		mat.set_shader_parameter("colore", colore)
		mat.set_shader_parameter("velocita_alettata", velocita)
		mat.set_shader_parameter("ampiezza", ampiezza)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _mesh
	mm.instance_count = quanti
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nome
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mm


func _crea_stormo(nome: String, quanti: int, cx: float, cz: float, raggio: float, alt: float, vel: float, fase: float, scala: float, colore: Color, battito: float) -> void:
	var mm := _nuovo_gruppo(nome, quanti, colore, battito, 0.60)
	for i in range(quanti):
		var ph := _rng.randf_range(0.0, TAU)
		mm.set_instance_custom_data(i, Color(ph, _rng.randf_range(0.72, 0.95), 0.0, 0.0))
	_gruppi.append({
		"mm": mm, "tipo": "stormo", "n": quanti, "cx": cx + centro.x, "cz": cz + centro.z,
		"raggio": raggio, "alt": alt, "vel": vel, "fase": fase, "scala": scala,
	})


func _crea_sciolti(quanti: int) -> void:
	var mm := _nuovo_gruppo("Sciolti", quanti, Color(0.14, 0.13, 0.14), 7.6, 0.58)
	var dati: Array = []
	for i in range(quanti):
		var ph := _rng.randf_range(0.0, TAU)
		mm.set_instance_custom_data(i, Color(ph, _rng.randf_range(0.7, 0.95), 0.0, 0.0))
		dati.append({
			"cx": _rng.randf_range(-95.0, 95.0) + centro.x,
			"cz": _rng.randf_range(-95.0, 95.0) + centro.z,
			"raggio": _rng.randf_range(45.0, 110.0), "alt": _rng.randf_range(16.0, 58.0),
			"vel": _rng.randf_range(0.022, 0.050) * (1.0 if i % 2 == 0 else -1.0),
			"fase": ph, "scala": _rng.randf_range(0.42, 0.66),
		})
	_gruppi.append({"mm": mm, "tipo": "sciolto", "n": quanti, "dati": dati})


func _crea_aquile() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = UCCELLO_SHADER
	mat.set_shader_parameter("colore", Color(0.22, 0.15, 0.09))
	mat.set_shader_parameter("velocita_alettata", 1.9)
	mat.set_shader_parameter("ampiezza", 0.42)
	var mm := _nuovo_gruppo("Aquile", 2, Color(0.22, 0.15, 0.09), 1.9, 0.42, mat)
	var dati: Array = [
		{"cx": -42.0 + centro.x, "cz": 18.0 + centro.z, "raggio": 34.0, "alt": 52.0, "vel": 0.095, "fase": 0.4, "scala": 2.6},
		{"cx": 48.0 + centro.x, "cz": -22.0 + centro.z, "raggio": 42.0, "alt": 60.0, "vel": -0.082, "fase": 2.3, "scala": 2.85},
	]
	for i in range(2):
		mm.set_instance_custom_data(i, Color(float(i) * 2.7, 0.30, 0.0, 0.0))
	_gruppi.append({"mm": mm, "tipo": "aquila", "n": 2, "dati": dati})


func imposta_notte(notte: float) -> void:
	_notte = notte
	var attivo := notte < 0.72
	if attivo != _visibile:
		_visibile = attivo
		visible = attivo


func _process(delta: float) -> void:
	_tempo += delta
	if not _visibile:
		return
	for g in _gruppi:
		var mm: MultiMesh = g["mm"] as MultiMesh
		var tipo: String = String(g["tipo"])
		if tipo == "stormo":
			_aggiorna_stormo(g, mm)
		elif tipo == "sciolto":
			_aggiorna_sciolti(g, mm)
		else:
			_aggiorna_aquile(g, mm)


func _trasforma(pos: Vector3, dir: Vector3, scala: float, roll: float) -> Transform3D:
	var b := Basis.looking_at(dir, Vector3.UP)
	b = b * Basis(Vector3(0.0, 0.0, 1.0), roll)
	return Transform3D(b.scaled(Vector3.ONE * scala), pos)


func _aggiorna_stormo(g: Dictionary, mm: MultiMesh) -> void:
	var n: int = int(g["n"])
	var cx: float = float(g["cx"])
	var cz: float = float(g["cz"])
	var raggio: float = float(g["raggio"])
	var alt: float = float(g["alt"])
	var vel: float = float(g["vel"])
	var fase: float = float(g["fase"])
	var scala: float = float(g["scala"])
	var ang := fase + _tempo * vel
	var centro := Vector3(cx + cos(ang) * raggio, alt + sin(_tempo * 0.23 + fase) * 2.4, cz + sin(ang) * raggio)
	var dirv := Vector3(-sin(ang) * vel, 0.0, cos(ang) * vel)
	if dirv.length() < 0.0001:
		dirv = Vector3(0.0, 0.0, 1.0)
	var dir := dirv.normalized()
	var right := Vector3.UP.cross(dir).normalized()
	for i in range(n):
		var along := 0.0
		var lateral := 0.0
		if i > 0:
			var k := (i + 1) / 2
			var side := 1.0 if (i % 2 == 1) else -1.0
			along = -float(k) * 1.65
			lateral = side * (0.6 + float(k) * 1.05)
		var wob := Vector3(0.0, sin(_tempo * 1.1 + float(i) * 1.7 + fase) * 0.35, 0.0)
		var pos := centro + dir * along + right * lateral + wob
		var roll := sin(_tempo * 0.6 + float(i) * 0.9 + fase) * 0.14
		mm.set_instance_transform(i, _trasforma(pos, dir, scala, roll))


func _aggiorna_sciolti(g: Dictionary, mm: MultiMesh) -> void:
	var n: int = int(g["n"])
	var dati: Array = g["dati"]
	for i in range(n):
		var d: Dictionary = dati[i]
		var cx: float = float(d["cx"])
		var cz: float = float(d["cz"])
		var raggio: float = float(d["raggio"])
		var alt: float = float(d["alt"])
		var vel: float = float(d["vel"])
		var ph: float = float(d["fase"])
		var scala: float = float(d["scala"])
		var ang := ph + _tempo * vel
		var pos := Vector3(cx + cos(ang) * raggio, alt + sin(_tempo * 0.35 + ph) * 2.2, cz + sin(ang) * raggio)
		var dirv := Vector3(-sin(ang) * vel, cos(_tempo * 0.35 + ph) * 0.05, cos(ang) * vel)
		if dirv.length() < 0.0001:
			dirv = Vector3(0.0, 0.0, 1.0)
		var roll := 0.18 * signf(vel)
		mm.set_instance_transform(i, _trasforma(pos, dirv.normalized(), scala, roll))


func _aggiorna_aquile(g: Dictionary, mm: MultiMesh) -> void:
	var dati: Array = g["dati"]
	for i in range(2):
		var d: Dictionary = dati[i]
		var cx: float = float(d["cx"])
		var cz: float = float(d["cz"])
		var raggio: float = float(d["raggio"])
		var alt: float = float(d["alt"])
		var vel: float = float(d["vel"])
		var ph: float = float(d["fase"])
		var scala: float = float(d["scala"])
		var ang := ph + _tempo * vel
		# traiettoria ampia e ondulata: volteggio lento in quota
		var r_ond := raggio * (1.0 + 0.12 * sin(_tempo * 0.11 + ph))
		var pos := Vector3(cx + cos(ang) * r_ond, alt + sin(_tempo * 0.17 + ph) * 4.0, cz + sin(ang) * r_ond)
		var dirv := Vector3(-sin(ang) * vel, cos(_tempo * 0.17 + ph) * 0.55, cos(ang) * vel)
		if dirv.length() < 0.0001:
			dirv = Vector3(0.0, 0.0, 1.0)
		var roll := 0.34 * signf(vel)
		mm.set_instance_transform(i, _trasforma(pos, dirv.normalized(), scala, roll))
