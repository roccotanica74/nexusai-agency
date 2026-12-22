extends Node3D

## Territorio esteso: sentieri con boschi fitti e ponti di legno verso
## la spiaggia (a sud) e verso il Monte Pulchiana visitabile (a est/nord-est).

const SPIAGGIA := preload("res://worlds/village/spiaggia.gd")
const MONTE := preload("res://worlds/village/monte_visitabile.gd")
const TEX_TERRA := preload("res://assets/textures/ground/dirt_path.png")
const ENV_CESPUGLIO := preload("res://assets/models/env/Cespuglio_v01.glb")
const ENV_ARBUSTO := preload("res://assets/models/env/Arbusto_v01.glb")
const ENV_FELCE := preload("res://assets/models/env/Felce_v01.glb")
const ENV_PINO := preload("res://assets/models/env/Pino_v01.glb")
const ENV_QUERCIA := preload("res://assets/models/env/Quercia_v01.glb")
const ENV_ULIVO := preload("res://assets/models/env/Ulivo_v01.glb")

const BEACH_START := Vector2(2.0, -97.0)
const BEACH_END := Vector2(50.0, -223.0)
const MOUNTAIN_START := Vector2(13.0, 6.0)
const MONTE_CENTRO := Vector2(245.0, 130.0)

var village: Node = null
var _rng := RandomNumberGenerator.new()
var _mat_sentiero: StandardMaterial3D
var _mat_legno: StandardMaterial3D
var _ponti: Array = []


func _ready() -> void:
	_rng.seed = 88421
	_mat_sentiero = StandardMaterial3D.new()
	_mat_sentiero.albedo_texture = TEX_TERRA
	_mat_sentiero.albedo_color = Color(1.0, 0.94, 0.86)
	_mat_sentiero.roughness = 1.0
	_mat_sentiero.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_sentiero.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mat_legno = StandardMaterial3D.new()
	_mat_legno.albedo_color = Color(0.36, 0.24, 0.13)
	_mat_legno.roughness = 1.0

	var ambiente := village.get_node_or_null("AmbienteEsteso") if village != null else null
	var ponti: Array = []
	if ambiente != null and ambiente.has_method("punti_ponti"):
		ponti = ambiente.call("punti_ponti")
	var p_in0 := Vector2(42.0, -140.0)
	var p_out0 := Vector2(42.0, -166.0)
	var p_in1 := Vector2(136.0, 80.0)
	var p_out1 := Vector2(166.0, 84.0)
	if ponti.size() >= 2:
		p_in0 = ponti[0]["inizio"]
		p_out0 = ponti[0]["fine"]
		p_in1 = ponti[1]["inizio"]
		p_out1 = ponti[1]["fine"]
	_ponti = ponti.duplicate()

	# --- sentieri (prima della spiaggia per far evitare le piante lungo il cammino)
	var ctrl_spiaggia_a: Array = [
		BEACH_START, Vector2(9.0, -104.0), Vector2(16.0, -113.0), Vector2(21.0, -123.0),
		Vector2(28.0, -131.0), Vector2(35.0, -136.0), p_in0,
	]
	var ctrl_spiaggia_b: Array = [
		p_out0, Vector2(44.0, -177.0), Vector2(46.0, -187.0), Vector2(47.0, -198.0),
		Vector2(48.0, -208.0), Vector2(49.0, -217.0), BEACH_END,
	]
	var ctrl_monte_a: Array = [
		MOUNTAIN_START, Vector2(22.0, 10.0), Vector2(34.0, 6.0), Vector2(50.0, 8.0),
		Vector2(68.0, 4.0), Vector2(88.0, 10.0), Vector2(104.0, 28.0), Vector2(120.0, 42.0),
		Vector2(131.0, 60.0), Vector2(135.0, 73.0), p_in1,
	]
	var punto_spiaggia_a := _catmull(ctrl_spiaggia_a, 2.4)
	var punto_spiaggia_b := _catmull(ctrl_spiaggia_b, 2.4)
	var punto_monte_a := _catmull(ctrl_monte_a, 2.4)
	# punto di ritorno a 10 secondi di cammino dal ponte antico (3,6 m/s * 10 s)
	if ambiente != null and ambiente.has_method("imposta_punto_ritorno_ponte"):
		# il sentiero finisce al troncone del ponte (~6,2 m dal centro): 30 m
		# indietro = ~36 m dal ponte, circa 10 secondi di cammino
		var ritorno_ponte := _punto_a_distanza_da_fine(punto_monte_a, 30.0)
		ambiente.call("imposta_punto_ritorno_ponte", ritorno_ponte)
	var spiaggia := SPIAGGIA.new() as Node3D
	spiaggia.name = "Spiaggia"
	var sentiero_spiaggia: Array = []
	for p in punto_spiaggia_b:
		sentiero_spiaggia.append(p)
	spiaggia.set("sentiero", sentiero_spiaggia)
	add_child(spiaggia)

	var monte := MONTE.new() as Node3D
	monte.name = "MontePulchiana"
	monte.set("village", village)
	add_child(monte)
	var trailhead: Vector2 = monte.get("trailhead")
	var punto_monte_b := _catmull([p_out1, trailhead], 2.0)

	# --- occupazione e sentieri visivi
	_occupa_punti(punto_spiaggia_a, 2.1)
	_occupa_punti(punto_spiaggia_b, 2.1)
	_occupa_punti(punto_monte_a, 2.1)
	_occupa_punti(punto_monte_b, 2.1)
	_crea_sentiero_visivo("SentieroSpiaggiaA", punto_spiaggia_a, 0.036)
	_crea_sentiero_visivo("SentieroSpiaggiaB", punto_spiaggia_b, 0.068)
	_crea_sentiero_visivo("SentieroMonteA", punto_monte_a, 0.036)
	_crea_sentiero_visivo("SentieroMonteB", punto_monte_b, 0.036)

	# --- boschi molto fitti lungo i sentieri
	_foresta_lungo(punto_spiaggia_a, "BoscoSpiaggiaA", -185.0, true)
	_foresta_lungo(punto_spiaggia_b, "BoscoSpiaggiaB", -185.0, true)
	_foresta_lungo(punto_monte_a, "BoscoMonteA", -500.0, false)
	# cartelli di legno all'inizio dei sentieri
	_cartello(BEACH_START + Vector2(-1.6, 1.2), "Spiaggia")
	_cartello(MOUNTAIN_START + Vector2(-1.6, 1.2), "Monte Pulchiana")


func _occupa_punti(punti: Array, raggio: float) -> void:
	if village == null:
		return
	for p in punti:
		var v: Vector2 = p
		village.call("_occupa", Vector3(v.x, 0.0, v.y), raggio)


func _vicino_ponti(pos: Vector2, margine: float = 2.0) -> bool:
	for info in _ponti:
		var c: Vector2 = info["centro"]
		var n: Vector2 = info["normale"]
		var t: Vector2 = info["tangente"]
		var w: float = float(info["w"])
		var d := pos - c
		var lungo := absf(d.dot(n))
		var perp := absf(d.dot(t))
		if perp <= 5.0 + margine and lungo <= w + 18.0 + margine:
			return true
	return false


func _punto_a_distanza_da_fine(punti: Array, distanza: float) -> Vector2:
	var acc := 0.0
	for i in range(punti.size() - 1, 0, -1):
		var a: Vector2 = punti[i]
		var b: Vector2 = punti[i - 1]
		var seg := a.distance_to(b)
		if acc + seg >= distanza:
			var t := (distanza - acc) / maxf(seg, 0.001)
			return a.lerp(b, t)
		acc += seg
	return punti[0]


func _catmull(ctrl: Array, passo: float) -> Array:
	var pts: Array = []
	var nc := ctrl.size()
	for i in range(nc - 1):
		var p0: Vector2 = ctrl[maxi(i - 1, 0)]
		var p1: Vector2 = ctrl[i]
		var p2: Vector2 = ctrl[i + 1]
		var p3: Vector2 = ctrl[mini(i + 2, nc - 1)]
		var lung := (p2 - p1).length()
		var passi := int(maxf(2.0, roundf(lung / passo)))
		for k in range(passi):
			var t := float(k) / float(passi)
			var t2 := t * t
			var t3 := t2 * t
			var q := 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
			pts.append(q)
	pts.append(ctrl[nc - 1])
	return pts


func _crea_sentiero_visivo(nome: String, punti: Array, quota: float) -> void:
	var n := punti.size()
	if n < 2:
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var semilarg := 1.05
	var dist := 0.0
	for i in range(n - 1):
		var a2: Vector2 = punti[i]
		var b2: Vector2 = punti[i + 1]
		var seg := (b2 - a2).length()
		if seg < 0.001:
			continue
		var dirv := (b2 - a2) / seg
		var nor := Vector2(-dirv.y, dirv.x)
		var jitter_a := 1.0 + 0.10 * sin(dist * 0.23 + 1.0)
		var jitter_b := 1.0 + 0.10 * sin((dist + seg) * 0.23 + 1.0)
		var a := Vector3(a2.x - nor.x * semilarg * jitter_a, quota, a2.y - nor.y * semilarg * jitter_a)
		var b := Vector3(a2.x + nor.x * semilarg * jitter_a, quota, a2.y + nor.y * semilarg * jitter_a)
		var c := Vector3(b2.x + nor.x * semilarg * jitter_b, quota, b2.y + nor.y * semilarg * jitter_b)
		var d := Vector3(b2.x - nor.x * semilarg * jitter_b, quota, b2.y - nor.y * semilarg * jitter_b)
		var v0 := dist / 2.2
		var v1 := (dist + seg) / 2.2
		for tri in [[a, b, c, Vector2(0.0, v0), Vector2(1.0, v0), Vector2(1.0, v1)], [a, c, d, Vector2(0.0, v0), Vector2(1.0, v1), Vector2(0.0, v1)]]:
			for q in range(3):
				st.set_normal(Vector3.UP)
				st.set_uv(tri[3 + q])
				st.add_vertex(tri[q])
		dist += seg
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.mesh = st.commit()
	mi.material_override = _mat_sentiero
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _libero(x: float, z: float, r: float) -> bool:
	if village == null:
		return true
	return bool(village.call("_libero", x, z, r))


func _occupa(x: float, z: float, r: float) -> void:
	if village != null:
		village.call("_occupa", Vector3(x, 0.0, z), r)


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


func _foresta_lungo(punti: Array, prefisso: String, z_min: float, fitto: bool) -> void:
	var n := punti.size()
	if n < 2:
		return
	# lunghezza totale e passo
	var lunghezze: Array = []
	var tot := 0.0
	for i in range(n - 1):
		var a: Vector2 = punti[i]
		var b: Vector2 = punti[i + 1]
		var l := (b - a).length()
		lunghezze.append(l)
		tot += l
	var conta_alberi := 0
	var conta_sotto := 0
	var passo := 3.8 if fitto else 4.6
	var s := 2.0
	while s < tot - 1.0:
		# trova posizione e direzione lungo la polilinea
		var acc := 0.0
		var idx := 0
		for i in range(lunghezze.size()):
			var l: float = float(lunghezze[i])
			if acc + l >= s or i == lunghezze.size() - 1:
				idx = i
				break
			acc += l
		var a2: Vector2 = punti[idx]
		var b2: Vector2 = punti[idx + 1]
		var seg := (b2 - a2).length()
		var t := clampf((s - acc) / maxf(seg, 0.001), 0.0, 1.0)
		var pos := a2.lerp(b2, t)
		var dirv := (b2 - a2) / maxf(seg, 0.001)
		var nor := Vector2(-dirv.y, dirv.x)
		for lato in [-1.0, 1.0]:
			var sg: float = lato
			# un albero per lato, piu' un secondo albero ogni tanto
			var quanti := 2 if (int(s / passo) + (0 if sg > 0.0 else 1)) % 3 == 0 else 1
			for k in range(quanti):
				var off := _rng.randf_range(4.2, 9.5) + float(k) * _rng.randf_range(2.5, 4.5)
				var tx := pos.x + nor.x * sg * off + _rng.randf_range(-1.2, 1.2)
				var tz := pos.y + nor.y * sg * off + _rng.randf_range(-1.2, 1.2)
				if tz < z_min:
					continue
				if Vector2(tx, tz).distance_to(MONTE_CENTRO) < 84.0:
					continue
				if _vicino_ponti(Vector2(tx, tz), 2.0):
					continue
				if not _libero(tx, tz, 1.0):
					continue
				var sc := _rng.randf_range(1.0, 1.85)
				var scelta := _rng.randi_range(0, 2)
				var modello: PackedScene = ENV_PINO if scelta == 0 else (ENV_QUERCIA if scelta == 1 else ENV_ULIVO)
				var nodo := modello.instantiate() as Node3D
				nodo.name = "%s_Albero%d" % [prefisso, conta_alberi]
				nodo.position = Vector3(tx, 0.0, tz)
				nodo.scale = Vector3.ONE * sc
				add_child(nodo)
				_prepara_billboard(nodo)
				_occupa(tx, tz, 0.75)
				conta_alberi += 1
			# sottobosco fitto vicino al sentiero
			if (int(s / passo) + (0 if sg > 0.0 else 1)) % 2 == 0:
				var off2 := _rng.randf_range(2.6, 5.5)
				var bx := pos.x + nor.x * sg * off2 + _rng.randf_range(-0.8, 0.8)
				var bz := pos.y + nor.y * sg * off2 + _rng.randf_range(-0.8, 0.8)
				if bz >= z_min and Vector2(bx, bz).distance_to(MONTE_CENTRO) >= 84.0 and not _vicino_ponti(Vector2(bx, bz), 1.0) and _libero(bx, bz, 0.5):
					var s2 := _rng.randf_range(0.85, 1.45)
					var r := _rng.randi_range(0, 2)
					var mod2: PackedScene = ENV_CESPUGLIO if r == 0 else (ENV_ARBUSTO if r == 1 else ENV_FELCE)
					var nodo2 := mod2.instantiate() as Node3D
					nodo2.name = "%s_Sotto%d" % [prefisso, conta_sotto]
					nodo2.position = Vector3(bx, 0.0, bz)
					nodo2.scale = Vector3.ONE * s2
					nodo2.rotation.y = _rng.randf_range(0.0, TAU)
					add_child(nodo2)
					_occupa(bx, bz, 0.45)
					conta_sotto += 1
		s += passo


func _cartello(pos: Vector2, _testo: String) -> void:
	var radice := Node3D.new()
	radice.name = "Cartello"
	radice.position = Vector3(pos.x, 0.0, pos.y)
	add_child(radice)
	var palo := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.13, 1.65, 0.13)
	palo.mesh = bm
	palo.material_override = _mat_legno
	palo.position = Vector3(0.0, 0.82, 0.0)
	radice.add_child(palo)
	var asse := MeshInstance3D.new()
	var bm2 := BoxMesh.new()
	bm2.size = Vector3(0.95, 0.32, 0.08)
	asse.mesh = bm2
	asse.material_override = _mat_legno
	asse.position = Vector3(0.0, 1.42, 0.0)
	asse.rotation.y = 0.5
	radice.add_child(asse)
	_occupa(pos.x, pos.y, 0.6)
