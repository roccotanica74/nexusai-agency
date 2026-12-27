extends Node3D

## Monte Pulchiana visitabile: cupola di granito rosato percorribile a piedi,
## sentiero a tornanti scavato nel terreno fino alla vetta, rocce, pareti rocciose,
## Domus de Janas lungo il percorso, bosco di pini/querce/ulivi, macchia,
## erba alta e bassa e fiori. Il terreno ha collisione trimesh.

const TERRENO_SHADER := preload("res://worlds/village/monte_terreno.gdshader")
const TEX_TERRA := preload("res://assets/textures/ground/dirt_path.png")
const TEX_ERBA := preload("res://assets/textures/ground/grass_ground_diff_1k.jpg")
const TEX_ROCCIA := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const DOMUS_NURAGICA := preload("res://assets/models/domus/DomusNuragica.glb")
const DOMUS_FATE := preload("res://assets/models/domus/DomusDelleFate.glb")
const DOMUS_NECROPOLI := preload("res://assets/models/domus/DomusNecropoli.glb")
const DOMUS_INTERNO := preload("res://worlds/village/domus_interno.gd")
const DOMUS_INTERNO_1 := preload("res://worlds/village/domus_interno_1.gd")
const ENV_SASSO := preload("res://assets/models/env/Sasso_v01.glb")
const ENV_BOULDER := preload("res://assets/models/env/Boulder_v01.glb")
const ENV_CESPUGLIO := preload("res://assets/models/env/Cespuglio_v01.glb")
const ENV_ARBUSTO := preload("res://assets/models/env/Arbusto_v01.glb")
const ENV_FELCE := preload("res://assets/models/env/Felce_v01.glb")
const ENV_FIORE := preload("res://assets/models/env/Fiore_v01.glb")
const ENV_PINO := preload("res://assets/models/env/Pino_v01.glb")
const ENV_QUERCIA := preload("res://assets/models/env/Quercia_v01.glb")
const ENV_ULIVO := preload("res://assets/models/env/Ulivo_v01.glb")
const ANIMALE_CINGHIALE := preload("res://assets/models/animali/ANI003_boar.glb")
const ANIMALE_MUFLONE := preload("res://assets/models/animali/ANI002_mouflon.glb")
const ANIMALE_CERVO := preload("res://assets/models/animali/ANI004_deer.glb")
const ANIMALE_PECORA := preload("res://assets/models/animali/ANI001_sheep.glb")
const CASA_PASTORE := preload("res://assets/models/env/CasaPastore_v01.glb")
const CASA_PASTORE_INTERNO := preload("res://worlds/village/casa_pastore_interno.gd")
const CASA_PASTORE_VITA := preload("res://worlds/village/casa_pastore_vita.gd")
const FALO := preload("res://worlds/village/falo_nuragico.gd")
## Casa del pastore (da immagine Desktop): posizione calcolata lungo il sentiero
## subito dopo la prima domus; 5 pecore pascolano attorno.
const CASA_PASTORE_DIM := Vector3(8.5, 4.646, 6.926)
const CASA_PASTORE_T := 0.076
const CASA_PASTORE_OFF_FACCIATA := 3.4

const CENTRO := Vector2(245.0, 130.0)
const RAGGIO := 78.0
const ALTEZZA := 64.0
const PUNTI_SENTIERO := 112
const ANG_START := -2.115
const GIRI := 1.35
## Pozzo di Santa Cristina in cima al sentiero del monte (fine del percorso).
const POZZO_VETTA_POS := Vector3(245.0, 64.0, 130.0)
const POZZO_VETTA_ROT_DEG := 0.0
## Foro nel terreno per la scala interna del pozzo (coordinate locali, +Z = porta).
const POZZO_FORO_HALF_X := 0.95
const POZZO_FORO_Z0 := -0.95
const POZZO_FORO_Z1 := 4.62
const VETTA_PIANA_R := 11.5
const VETTA_PIANA_BLEND := 4.5
const VETTA_ESCLUSIONE_R := 12.5
const OMETTO_OFFSET := Vector2(6.8, -4.0)

var village: Node = null
var trailhead := Vector2.ZERO
var sentiero_xz: Array = []
var domus_specs: Array = []
var casa_pastore_spec: Dictionary = {}
## Posizione/orientamento del Pozzo di Santa Cristina in vetta (letti da village_demo).
var pozzo_vetta_pos: Vector3 = POZZO_VETTA_POS
var pozzo_vetta_rot_deg: float = POZZO_VETTA_ROT_DEG

var _rng := RandomNumberGenerator.new()
var _sentiero: Array = []   # {x,z,h,t}
var _mat_terreno: ShaderMaterial
var _mat_roccia: ShaderMaterial
var _fisica: StaticBody3D
var _mat_sentiero: StandardMaterial3D
var _mat_tappo: StandardMaterial3D
var _piazzole: Array = []
var _domus_zone: Array = []
var _rocce_pos: Array = []
var _griglia_y: Array = []
var _terreno_ns := 240
var _terreno_nr := 72
var _pecore_casa: Array = []
var _ciclo_notte: Node = null
var _ultimo_stato_notte := -1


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
	_mat_tappo = StandardMaterial3D.new()
	_mat_tappo.albedo_texture = TEX_ROCCIA
	_mat_tappo.albedo_color = Color(0.17, 0.13, 0.10)
	_mat_tappo.roughness = 1.0
	_mat_tappo.metallic = 0.0
	_mat_tappo.metallic_specular = 0.1
	_fisica = StaticBody3D.new()
	_fisica.name = "CollisioneMonte"
	_fisica.collision_layer = 1
	_fisica.collision_mask = 0
	add_child(_fisica)
	_costruisci_sentiero_dati()
	_costruisci_piazzole_domus()
	_costruisci_terreno()
	_costruisci_piano_pozzo()
	_costruisci_sentiero_visivo()
	_costruisci_domus()
	_costruisci_casa_pastore()
	_costruisci_fuochi_montagna()
	_costruisci_rocce_e_piante()
	_costruisci_vetta()
	_costruisci_animali_montagna()
	if not GameState.modo_visita:
		_costruisci_cinghiale_domus_fate()
	if village != null:
		for p in _sentiero:
			village.call("_occupa", Vector3(float(p["x"]), 0.0, float(p["z"])), 2.4)


# ---------------------------------------------------------------- dati sentiero
func _h_sentiero(t: float) -> float:
	var s := t * t * (3.0 - 2.0 * t)
	return ALTEZZA * s


func _costruisci_sentiero_dati() -> void:
	_sentiero = []
	sentiero_xz = []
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


func _candidato_vicino_sentiero(rng: RandomNumberGenerator, raggio_min: float, raggio_max: float) -> Vector2:
	var i := rng.randi_range(1, PUNTI_SENTIERO - 1)
	var p: Dictionary = _sentiero[i]
	var prev: Dictionary = _sentiero[maxi(0, i - 1)]
	var nxt: Dictionary = _sentiero[mini(PUNTI_SENTIERO, i + 1)]
	var tx: float = float(nxt["x"]) - float(prev["x"])
	var tz: float = float(nxt["z"]) - float(prev["z"])
	var l := sqrt(tx * tx + tz * tz)
	if l < 0.0001:
		return Vector2(float(p["x"]), float(p["z"]))
	tx /= l
	tz /= l
	# normale interna (verso il centro del monte) come nel codice del sentiero
	var nx := tz
	var nz := -tx
	var lato := 1.0 if rng.randf() < 0.5 else -1.0
	var d := rng.randf_range(raggio_min, raggio_max) * lato
	return Vector2(float(p["x"]) + nx * d, float(p["z"]) + nz * d)


func _candidato_casuale(rng: RandomNumberGenerator, u_min: float, u_max: float) -> Vector2:
	var ang := rng.randf_range(0.0, TAU)
	var u := sqrt(rng.randf_range(u_min * u_min, u_max * u_max))
	return Vector2(CENTRO.x + sin(ang) * RAGGIO * u, CENTRO.y + cos(ang) * RAGGIO * u)


func _in_domus(x: float, z: float, margine: float) -> bool:
	for dz in _domus_zone:
		var dx := x - float(dz["x"])
		var dz2 := z - float(dz["z"])
		var rr := float(dz["r"]) + margine
		if dx * dx + dz2 * dz2 < rr * rr:
			return true
	return false


func _in_roccia(x: float, z: float, margine: float) -> bool:
	for rp in _rocce_pos:
		var dx := x - float(rp["x"])
		var dz := z - float(rp["z"])
		var rr := float(rp["r"]) + margine
		if dx * dx + dz * dz < rr * rr:
			return true
	return false


func _in_casa_pastore(x: float, z: float, margine: float) -> bool:
	if casa_pastore_spec.is_empty():
		return false
	var dx := x - float(casa_pastore_spec["x"])
	var dz := z - float(casa_pastore_spec["z"])
	var rr := 7.2 + margine
	return dx * dx + dz * dz < rr * rr


# ---------------------------------------------------------------- piazzole e Domus de Janas
func _costruisci_piazzole_domus() -> void:
	_piazzole = []
	_domus_zone = []
	domus_specs = []
	# modelli 3D fedeli alle immagini (preparati in Blender: base a terra, fronte +Z)
	# posizioni lungo il sentiero: inizio (~38 m), ~20 s (72 m), ~40 s (144 m) a 3,6 m/s
	var defs: Array = [
		{"tipo": "inizio", "t": 0.055, "modello": DOMUS_NURAGICA, "dim": Vector3(8.086, 4.2, 1.966), "dy": 0.0, "piazza": true, "fuori": false, "zona": 5.3, "r0": 5.8, "r1": 9.2, "tappo": true, "masso_retro": true},
		{"tipo": "fate", "t": 0.118, "modello": DOMUS_FATE, "dim": Vector3(8.577, 2.5, 3.825), "dy": 0.0, "piazza": true, "fuori": false, "zona": 5.8, "r0": 6.4, "r1": 9.8, "tappo": false, "masso_retro": false},
		{"tipo": "necropoli", "t": 0.250, "modello": DOMUS_NECROPOLI, "dim": Vector3(8.327, 3.0, 8.563), "dy": 0.0, "piazza": true, "fuori": false, "zona": 6.6, "r0": 7.2, "r1": 10.8, "tappo": false, "masso_retro": false},
	]
	for d in defs:
		var t: float = float(d["t"])
		var idx := clampi(int(round(t * float(PUNTI_SENTIERO))), 0, PUNTI_SENTIERO)
		var p: Dictionary = _sentiero[idx]
		var i0 := clampi(idx - 1, 0, PUNTI_SENTIERO)
		var i1 := clampi(idx + 1, 0, PUNTI_SENTIERO)
		if i1 == i0:
			i1 = mini(PUNTI_SENTIERO, i0 + 1)
		var prev: Dictionary = _sentiero[i0]
		var nxt: Dictionary = _sentiero[i1]
		var tx: float = float(nxt["x"]) - float(prev["x"])
		var tz: float = float(nxt["z"]) - float(prev["z"])
		var tl := sqrt(tx * tx + tz * tz)
		if tl > 0.0001:
			tx /= tl
			tz /= tl
		var nin := Vector2(tz, -tx)
		var punto := Vector2(float(p["x"]), float(p["z"]))
		var fuori: bool = bool(d["fuori"])
		var dim: Vector3 = d["dim"]
		# distanza della facciata dal centro del sentiero: 4,9 m, piu' meta' profondita'
		var off: float = 4.9 + dim.z * 0.5
		var centro := punto + nin * off
		if fuori:
			centro = punto - nin * off
		var front := (punto - centro)
		if front.length() < 0.001:
			front = -nin
		front = front.normalized()
		var yaw := atan2(front.x, front.y)
		var base_y: float = float(p["h"]) + float(d["dy"])
		if fuori:
			base_y = 0.0
		var spec := {
			"tipo": String(d["tipo"]), "x": centro.x, "z": centro.y, "y": base_y, "yaw": yaw, "front": front,
			"modello": d["modello"], "dim": dim, "tappo": bool(d["tappo"]),
			"masso_retro": bool(d.get("masso_retro", false)),
		}
		domus_specs.append(spec)
		_domus_zone.append({"x": centro.x, "z": centro.y, "r": float(d["zona"])})
		if bool(d["piazza"]):
			# piazzola orientata: lastrico solo davanti/attorno alla facciata;
			# subito dietro il corpo della domus il terreno risale e la ingloba.
			_piazzole.append({
				"x": centro.x, "z": centro.y, "fx": front.x, "fz": front.y,
				"hw": dim.x * 0.5 + 0.40,
				"ab": -(dim.z * 0.5 + 0.08),
				"af": dim.z * 0.5 + 4.4,
				"blend": 1.5, "h": base_y,
			})
	_costruisci_piazzola_casa_pastore()


func _costruisci_piazzola_casa_pastore() -> void:
	# Casa del pastore: subito dopo la prima domus lungo il sentiero del monte,
	# sul lato del monte, con una spianata (cortile) per la casa e le 5 pecore.
	var idxf := CASA_PASTORE_T * float(PUNTI_SENTIERO)
	var i0 := clampi(int(floor(idxf)), 0, PUNTI_SENTIERO)
	var i1 := clampi(i0 + 1, 0, PUNTI_SENTIERO)
	var fr := idxf - float(i0)
	var p0: Dictionary = _sentiero[i0]
	var p1: Dictionary = _sentiero[i1]
	var punto := Vector2(lerpf(float(p0["x"]), float(p1["x"]), fr), lerpf(float(p0["z"]), float(p1["z"]), fr))
	var h_path := lerpf(float(p0["h"]), float(p1["h"]), fr)
	var tx := float(p1["x"]) - float(p0["x"])
	var tz := float(p1["z"]) - float(p0["z"])
	var tl := sqrt(tx * tx + tz * tz)
	if tl > 0.0001:
		tx /= tl
		tz /= tl
	var nin := Vector2(tz, -tx)
	var dim := CASA_PASTORE_DIM
	var centro := punto + nin * (CASA_PASTORE_OFF_FACCIATA + dim.z * 0.5)
	var front := -nin
	var yaw := atan2(front.x, front.y)
	var base_y := h_path + 0.04
	casa_pastore_spec = {
		"x": centro.x, "z": centro.y, "y": base_y, "yaw": yaw,
		"front": front, "lat": Vector2(front.y, -front.x), "dim": dim,
	}
	# Spianata ampia attorno alla casa per il pascolo delle pecore: "forza"
	# evita che il taglio del sentiero annulli lo spianamento davanti alla casa,
	# cosi' il gregge resta sempre su terreno piano e non sale sui pendii.
	_piazzole.append({
		"x": centro.x, "z": centro.y, "fx": front.x, "fz": front.y,
		"hw": dim.x * 0.5 + 3.55,
		"ab": -(dim.z * 0.5 + 2.65),
		"af": dim.z * 0.5 + 4.90,
		"blend": 2.4, "h": base_y, "forza": true,
	})


func _costruisci_casa_pastore() -> void:
	if casa_pastore_spec.is_empty():
		return
	var x: float = float(casa_pastore_spec["x"])
	var z: float = float(casa_pastore_spec["z"])
	var y: float = float(casa_pastore_spec["y"])
	var yaw: float = float(casa_pastore_spec["yaw"])
	var dim: Vector3 = casa_pastore_spec["dim"]
	var radice := Node3D.new()
	radice.name = "CasaPastore"
	radice.position = Vector3(x, y - 0.04, z)
	radice.rotation.y = yaw
	add_child(radice)
	var modello := CASA_PASTORE.instantiate() as Node3D
	modello.name = "Modello"
	radice.add_child(modello)
	# materiali naturali opachi mantenendo albedo, normal e orm originali
	for nodo_m in modello.find_children("*", "MeshInstance3D", true, false):
		var mi := nodo_m as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for si in range(mi.mesh.get_surface_count()):
			var mat := mi.get_active_material(si) as BaseMaterial3D
			if mat != null:
				var m2 := mat.duplicate() as BaseMaterial3D
				m2.metallic = 0.0
				m2.roughness = 0.92
				m2.metallic_specular = 0.22
				mi.set_surface_override_material(si, m2)
	# masso dietro la casa per raccordarla alla parete rocciosa del monte
	var mr := MeshInstance3D.new()
	mr.name = "MassoRetroCasaPastore"
	mr.mesh = _crea_roccia_mesh(1123, dim.x * 0.72, 5.0, 2.6)
	mr.material_override = _mat_roccia
	mr.position = Vector3(0.0, 1.7, -(dim.z * 0.5) - 2.05)
	mr.rotation.y = 0.28
	radice.add_child(mr)
	# collisione scatolare della casa
	var corpo := StaticBody3D.new()
	corpo.name = "CollisioneCasaPastore"
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	radice.add_child(corpo)
	var forma := BoxShape3D.new()
	forma.size = Vector3(dim.x * 0.93, 4.2, dim.z * 0.92)
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(0.0, forma.size.y * 0.5, 0.0)
	corpo.add_child(col)
	# luce calda del focolare visibile nell'ingresso rotondo
	var luce := OmniLight3D.new()
	luce.name = "LuceIngressoCasaPastore"
	luce.position = Vector3(2.85, 1.65, dim.z * 0.5 + 0.25)
	luce.light_color = Color(1.0, 0.62, 0.30)
	luce.light_energy = 1.1
	luce.omni_range = 5.0
	luce.omni_attenuation = 1.4
	luce.shadow_enabled = false
	radice.add_child(luce)
	# Interno visitabile della casa del pastore (dall'immagine del focolare):
	# si entra avvicinandosi alla porta del portico rotondo.
	var porta_w := radice.to_global(Vector3(2.7, 0.0, dim.z * 0.5 + 0.10))
	var fronte_w := radice.global_transform.basis.z
	var interno_casa := CASA_PASTORE_INTERNO.new() as Node3D
	interno_casa.name = "CasaPastoreInterno"
	interno_casa.set("esterno_x", porta_w.x)
	interno_casa.set("esterno_z", porta_w.z)
	interno_casa.set("esterno_y", y)
	interno_casa.set("esterno_fx", fronte_w.x)
	interno_casa.set("esterno_fz", fronte_w.z)
	interno_casa.position = Vector3(x, -28.0, z)
	add_child(interno_casa)
	# fumo dal tetto, madre con bambino e contadino nuragico davanti a casa
	var vita := CASA_PASTORE_VITA.new() as Node3D
	vita.name = "VitaCasaPastore"
	vita.set("interno", interno_casa)
	radice.add_child(vita)


func _costruisci_domus() -> void:
	for s in domus_specs:
		var tipo: String = String(s["tipo"])
		var x: float = float(s["x"])
		var z: float = float(s["z"])
		var y: float = float(s["y"])
		var yaw: float = float(s["yaw"])
		var dim: Vector3 = s["dim"]
		var radice := Node3D.new()
		radice.name = "Domus_" + tipo
		radice.position = Vector3(x, y - 0.04, z)
		radice.rotation.y = yaw
		add_child(radice)
		var scena: PackedScene = s["modello"]
		var modello := scena.instantiate() as Node3D
		modello.name = "Modello"
		radice.add_child(modello)
		# materiale roccioso opaco e senza lucido metallico, come la roccia del monte
		for nodo_m in modello.find_children("*", "MeshInstance3D", true, false):
			var mi_m := nodo_m as MeshInstance3D
			if mi_m == null or mi_m.mesh == null:
				continue
			for si in range(mi_m.mesh.get_surface_count()):
				var mat_m := mi_m.get_active_material(si) as StandardMaterial3D
				if mat_m != null:
					mat_m.metallic = 0.0
					mat_m.metallic_texture = null
					mat_m.roughness = 0.96
					mat_m.roughness_texture = null
					mat_m.metallic_specular = 0.16
					if tipo == "inizio":
						mat_m.albedo_color = Color(0.60, 0.50, 0.42)
					elif tipo == "fate":
						mat_m.albedo_color = Color(0.56, 0.46, 0.38)
					else:
						mat_m.albedo_color = Color(0.60, 0.48, 0.39)
		# massa rocciosa dietro la facciata per incastonare la domus nella roccia del monte
		if bool(s.get("masso_retro", false)):
			var mr := MeshInstance3D.new()
			mr.name = "MassoRetro"
			mr.mesh = _crea_roccia_mesh(777, dim.x * 0.48, 2.8, 1.9)
			mr.material_override = _mat_roccia
			mr.position = Vector3(0.0, 1.0, -(dim.z * 0.5) - 2.35)
			mr.rotation.y = 0.35
			radice.add_child(mr)
		# massi di raccordo ai lati e sul retro: la domus emerge dalla parete rocciosa
		var sr := Vector3(dim.x * 0.17, dim.y * 0.46, maxf(1.2, dim.z * 0.38))
		var sx := dim.x * 0.5 - 0.35 + sr.x * 1.15
		var sz := -dim.z * 0.08
		var sy := dim.y * 0.38
		for lato in [-1.0, 1.0]:
			var sg: float = lato
			var mr_s := MeshInstance3D.new()
			mr_s.name = "RocciaIngloboLato%d" % (0 if sg < 0.0 else 1)
			mr_s.mesh = _crea_roccia_mesh(910 + (0 if sg < 0.0 else 17), sr.x, sr.y, sr.z)
			mr_s.material_override = _mat_roccia
			mr_s.position = Vector3(sg * sx, sy, sz)
			mr_s.rotation.y = 0.4 + (0.7 if sg > 0.0 else 0.0)
			radice.add_child(mr_s)
		if not bool(s.get("masso_retro", false)):
			var cr := Vector3(dim.x * 0.27, dim.y * 0.44, maxf(1.5, dim.z * 0.22))
			for lato in [-1.0, 1.0]:
				var sg2: float = lato
				var mr_c := MeshInstance3D.new()
				mr_c.name = "RocciaIngloboRetro%d" % (0 if sg2 < 0.0 else 1)
				mr_c.mesh = _crea_roccia_mesh(940 + (0 if sg2 < 0.0 else 23), cr.x, cr.y, cr.z)
				mr_c.material_override = _mat_roccia
				mr_c.position = Vector3(sg2 * dim.x * 0.24, dim.y * 0.52, -(dim.z * 0.5) - cr.z * 1.05)
				mr_c.rotation.y = 0.9 if sg2 > 0.0 else 0.2
				radice.add_child(mr_c)
		# collisione scatolare che segue l'ingombro del monumento
		var corpo := StaticBody3D.new()
		corpo.name = "CollisioneDomus"
		corpo.collision_layer = 1
		corpo.collision_mask = 0
		radice.add_child(corpo)
		var forma := BoxShape3D.new()
		forma.size = Vector3(dim.x * 0.82, dim.y * 0.92, dim.z * 0.86)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(0.0, forma.size.y * 0.5, -dim.z * 0.05)
		corpo.add_child(col)
		for lato in [-1.0, 1.0]:
			var sg3: float = lato
			var cil := CylinderShape3D.new()
			cil.radius = maxf(sr.x, sr.z) * 0.62
			cil.height = sr.y * 1.4
			var ccs := CollisionShape3D.new()
			ccs.shape = cil
			ccs.position = Vector3(sg3 * sx, sr.y * 0.55, sz)
			corpo.add_child(ccs)
		# fondo scuro interno per le aperture passanti (Tomba nuragica cava)
		if bool(s["tappo"]):
			var bm := BoxMesh.new()
			bm.size = Vector3(dim.x * 0.62, dim.y * 0.66, 0.08)
			var mi := MeshInstance3D.new()
			mi.name = "FondoScuro"
			mi.mesh = bm
			mi.material_override = _mat_tappo
			# dietro la facciata incassata (le aperture passanti mostrano il fondo scuro)
			mi.position = Vector3(0.0, dim.y * 0.33, -(dim.z * 0.5) - 0.10)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			radice.add_child(mi)
		if village != null:
			village.call("_occupa", Vector3(x, 0.0, z), maxf(dim.x * 0.5, dim.z * 0.5) + 1.3)
		# ambiente interno visitabile nella seconda tomba (Tomba delle Fate):
		# si entra strisciando dal portello rettangolare a destra della facciata
		if tipo == "fate" or tipo == "inizio":
			var fdir: Vector2 = s["front"]
			var rr_lat := Vector2(fdir.y, -fdir.x)
			var lx_porta := 1.30 if tipo == "fate" else 2.75
			var door_w := Vector2(x, z) + rr_lat * lx_porta + fdir * (dim.z * 0.5)
			var interno: Node3D
			if tipo == "fate":
				interno = DOMUS_INTERNO.new() as Node3D
				interno.name = "DomusInterno"
			else:
				interno = DOMUS_INTERNO_1.new() as Node3D
				interno.name = "DomusInternoInizio"
			interno.set("esterno_x", door_w.x)
			interno.set("esterno_z", door_w.y)
			interno.set("esterno_y", y)
			interno.set("esterno_fx", fdir.x)
			interno.set("esterno_fz", fdir.y)
			interno.position = Vector3(x, -28.0, z)
			add_child(interno)


# ---------------------------------------------------------------- altezza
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
	# spianata in cima per il Pozzo di Santa Cristina, alla fine del sentiero
	var d_vetta := sqrt(dx * dx + dz * dz)
	if d_vetta < VETTA_PIANA_R + VETTA_PIANA_BLEND:
		var wv := 1.0 - smoothstep(VETTA_PIANA_R, VETTA_PIANA_R + VETTA_PIANA_BLEND, d_vetta)
		h = lerpf(h, ALTEZZA, wv)
	# piazzole pianeggianti per le Domus de Janas (senza deformare il sentiero)
	if not _piazzole.is_empty():
		var w_sent := 1.0 - smoothstep(3.2, 5.8, d_s)
		for pz in _piazzole:
			var px: float = float(pz["x"])
			var pz2: float = float(pz["z"])
			var pfx: float = float(pz["fx"])
			var pfz: float = float(pz["fz"])
			var hw: float = float(pz["hw"])
			var ab: float = float(pz["ab"])
			var af: float = float(pz["af"])
			var bl: float = float(pz["blend"])
			var dxp := x - px
			var dzp := z - pz2
			var along := dxp * pfx + dzp * pfz
			var lat := dxp * (-pfz) + dzp * pfx
			var fuori := maxf(maxf(absf(lat) - hw, along - af), ab - along)
			if fuori < bl:
				var wp := 1.0 - smoothstep(0.0, bl, maxf(fuori, 0.0))
				var peso_piazzola := wp if bool(pz.get("forza", false)) else wp * (1.0 - w_sent)
				h = lerpf(h, float(pz["h"]), peso_piazzola)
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


func _normale_rete(x: float, z: float) -> Vector3:
	# Normale veloce dalla griglia del terreno gia' calcolata.
	var e := 0.9
	var hl := _altezza_rete(x - e, z)
	var hr := _altezza_rete(x + e, z)
	var hd := _altezza_rete(x, z - e)
	var hu := _altezza_rete(x, z + e)
	return Vector3(-(hr - hl) / (2.0 * e), 1.0, -(hu - hd) / (2.0 * e)).normalized()


# ---------------------------------------------------------------- mesh terreno
func _costruisci_terreno() -> void:
	# Quote in un solo passaggio, normali dai vicini della griglia e mesh
	# indicizzata (stesso foro del pozzo, avvio molto piu' rapido).
	var ns := _terreno_ns
	var nr := _terreno_nr
	var dr := RAGGIO / float(nr)
	var da := TAU / float(ns)
	var totale := (nr + 1) * ns
	_griglia_y = []
	for j in range(nr + 1):
		var rr := RAGGIO * float(j) / float(nr)
		var riga_y: Array = []
		riga_y.resize(ns)
		for i in range(ns):
			var ang := TAU * float(i) / float(ns)
			var x := CENTRO.x + sin(ang) * rr
			var z := CENTRO.y + cos(ang) * rr
			var y := _altezza(x, z)
			if j == nr:
				y = -0.12
			if j == 0:
				y = ALTEZZA
			riga_y[i] = y
		_griglia_y.append(riga_y)
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	verts.resize(totale)
	norms.resize(totale)
	uvs.resize(totale)
	for j in range(nr + 1):
		var rr := RAGGIO * float(j) / float(nr)
		var riga_y: Array = _griglia_y[j]
		for i in range(ns):
			var ang := TAU * float(i) / float(ns)
			var sin_a := sin(ang)
			var cos_a := cos(ang)
			var x := CENTRO.x + sin_a * rr
			var z := CENTRO.y + cos_a * rr
			var y: float = float(riga_y[i])
			var idx := j * ns + i
			verts[idx] = Vector3(x, y, z)
			uvs[idx] = Vector2(x / 10.0, z / 10.0)
			if j <= 0 or j >= nr:
				norms[idx] = Vector3.UP
			else:
				var riga_su: Array = _griglia_y[j + 1]
				var riga_giu: Array = _griglia_y[j - 1]
				var dhdr := (float(riga_su[i]) - float(riga_giu[i])) / (2.0 * dr)
				var h_ap: float = float(riga_y[(i + 1) % ns])
				var h_am: float = float(riga_y[(i - 1 + ns) % ns])
				var r_qui := maxf(rr, 0.001)
				var dhda := (h_ap - h_am) / (2.0 * r_qui * da)
				var dhdx := dhdr * sin_a + (dhda / r_qui) * cos_a
				var dhdz := dhdr * cos_a - (dhda / r_qui) * sin_a
				norms[idx] = Vector3(-dhdx, 1.0, -dhdz).normalized()
	var idxs := PackedInt32Array()
	for i in range(ns):
		var i1 := (i + 1) % ns
		var a0 := 0
		var b0 := ns + i1
		var c0 := ns + i
		if not _tri_nel_foro_pozzo(verts[a0], verts[b0], verts[c0]):
			idxs.append(a0)
			idxs.append(b0)
			idxs.append(c0)
	for j in range(1, nr):
		for i in range(ns):
			var i1 := (i + 1) % ns
			var a := j * ns + i
			var b := j * ns + i1
			var c := (j + 1) * ns + i
			var d := (j + 1) * ns + i1
			if not _tri_nel_foro_pozzo(verts[a], verts[b], verts[c]):
				idxs.append(a)
				idxs.append(b)
				idxs.append(c)
			if not _tri_nel_foro_pozzo(verts[b], verts[d], verts[c]):
				idxs.append(b)
				idxs.append(d)
				idxs.append(c)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idxs
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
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


func _in_area_pozzo_vetta(x: float, z: float, margine: float = 0.0) -> bool:
	var dx := x - POZZO_VETTA_POS.x
	var dz := z - POZZO_VETTA_POS.z
	var r := VETTA_ESCLUSIONE_R + margine
	return dx * dx + dz * dz < r * r


func _tri_rett_overlap(ax: float, az: float, bx: float, bz: float, cx: float, cz: float, x0: float, z0: float, x1: float, z1: float) -> bool:
	# SAT tra triangolo e rettangolo allineato agli assi (piano XZ)
	var tri := [[ax, az], [bx, bz], [cx, cz]]
	var rect := [[x0, z0], [x1, z0], [x1, z1], [x0, z1]]
	var axes := [[1.0, 0.0], [0.0, 1.0],
		[-(bz - az), bx - ax], [-(cz - bz), cx - bx], [-(az - cz), ax - cx]]
	for axv in axes:
		var nx: float = float(axv[0])
		var nz: float = float(axv[1])
		if absf(nx) + absf(nz) < 1e-9:
			continue
		var tmin := 1.0e9
		var tmax := -1.0e9
		for p in tri:
			var d: float = float(p[0]) * nx + float(p[1]) * nz
			tmin = minf(tmin, d)
			tmax = maxf(tmax, d)
		var rmin := 1.0e9
		var rmax := -1.0e9
		for p in rect:
			var d2: float = float(p[0]) * nx + float(p[1]) * nz
			rmin = minf(rmin, d2)
			rmax = maxf(rmax, d2)
		if tmax < rmin or rmax < tmin:
			return false
	return true


func _tri_nel_foro_pozzo(a: Vector3, b: Vector3, c: Vector3) -> bool:
	# coordinate mondo (rotazione pozzo 0): +Z = porta, foro = scala interna
	var x0 := POZZO_VETTA_POS.x - POZZO_FORO_HALF_X - 0.03
	var x1 := POZZO_VETTA_POS.x + POZZO_FORO_HALF_X + 0.03
	var z0 := POZZO_VETTA_POS.z + POZZO_FORO_Z0 - 0.03
	var z1 := POZZO_VETTA_POS.z + POZZO_FORO_Z1 + 0.03
	# scarto rapido con l'AABB del triangolo prima del test SAT
	if maxf(a.x, maxf(b.x, c.x)) < x0 or minf(a.x, minf(b.x, c.x)) > x1:
		return false
	if maxf(a.z, maxf(b.z, c.z)) < z0 or minf(a.z, minf(b.z, c.z)) > z1:
		return false
	return _tri_rett_overlap(a.x, a.z, b.x, b.z, c.x, c.z, x0, z0, x1, z1)


func _costruisci_piano_pozzo() -> void:
	# solaio di collisione della spianata attorno al foro della scala del pozzo:
	# lascia libero solo il vano scala (x +-1.02, z -0.89..4.64 in locali pozzo).
	var hx := 7.0
	var hz0 := -10.0
	var hz1 := 10.0
	var buco_x := 1.02
	var buco_z0 := -0.89
	var buco_z1 := 4.64
	var spessori := [
		# [x0, x1, z0, z1]
		[-hx, -buco_x, hz0, hz1],
		[buco_x, hx, hz0, hz1],
		[-buco_x, buco_x, hz0, buco_z0],
		[-buco_x, buco_x, buco_z1, hz1],
	]
	for r in spessori:
		var x0: float = float(r[0])
		var x1: float = float(r[1])
		var z0: float = float(r[2])
		var z1: float = float(r[3])
		var varco := StaticBody3D.new()
		varco.name = "PianoPozzo"
		varco.collision_layer = 1
		varco.collision_mask = 0
		add_child(varco)
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(x1 - x0, 0.40, z1 - z0)
		cs.shape = box
		cs.position = Vector3(
			POZZO_VETTA_POS.x + (x0 + x1) * 0.5,
			ALTEZZA - 0.20,
			POZZO_VETTA_POS.z + (z0 + z1) * 0.5)
		varco.add_child(cs)


func _altezza_rete(x: float, z: float) -> float:
	# altezza esatta della mesh/collisione del terreno (interpolazione lineare sui triangoli)
	if _griglia_y.is_empty():
		return _altezza(x, z)
	var dx := x - CENTRO.x
	var dz := z - CENTRO.y
	var r := sqrt(dx * dx + dz * dz)
	if r >= RAGGIO:
		return -0.12
	var ang := atan2(dx, dz)
	if ang < 0.0:
		ang += TAU
	var dr := RAGGIO / float(_terreno_nr)
	var da := TAU / float(_terreno_ns)
	var rf := r / dr
	var af := ang / da
	var j0 := int(floor(rf))
	if j0 >= _terreno_nr:
		j0 = _terreno_nr - 1
	var fr := rf - float(j0)
	var fa := af - floorf(af)
	var i0 := int(floorf(af)) % _terreno_ns
	var i1 := (i0 + 1) % _terreno_ns
	var row0: Array = _griglia_y[j0]
	var row1: Array = _griglia_y[j0 + 1]
	var ha: float = float(row0[i0])
	var hb: float = float(row0[i1])
	var hc: float = float(row1[i0])
	var hd: float = float(row1[i1])
	if j0 == 0:
		return lerpf(ha, lerpf(hc, hd, fa), fr)
	if fa + fr <= 1.0:
		return ha + fa * (hb - ha) + fr * (hc - ha)
	return hb * (1.0 - fr) + hd * (fa + fr - 1.0) + hc * (1.0 - fa)


# ---------------------------------------------------------------- sentiero visivo
func _costruisci_sentiero_visivo() -> void:
	# striscia di terra battuta aderente alla mesh/collisione del terreno:
	# i piedi del giocatore restano sempre visibili sopra il sentiero.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var semilarg := 1.15
	var colonne := 4
	var quota_extra := 0.026
	for i in range(_sentiero.size() - 1):
		var p0: Dictionary = _sentiero[i]
		var p1: Dictionary = _sentiero[i + 1]
		var x0: float = float(p0["x"])
		var z0: float = float(p0["z"])
		var x1: float = float(p1["x"])
		var z1: float = float(p1["z"])
		var tx := x1 - x0
		var tz := z1 - z0
		var ln := sqrt(tx * tx + tz * tz)
		if ln < 0.0001:
			continue
		var nx := tz / ln
		var nz := -tx / ln
		var spts: Array = []
		var epts: Array = []
		for k in range(colonne):
			var f := float(k) / float(colonne - 1)
			var off := (f * 2.0 - 1.0) * semilarg
			var sx := x0 + nx * off
			var sz := z0 + nz * off
			var ex := x1 + nx * off
			var ez := z1 + nz * off
			spts.append(Vector3(sx, _altezza_rete(sx, sz) + quota_extra, sz))
			epts.append(Vector3(ex, _altezza_rete(ex, ez) + quota_extra, ez))
		var v0: float = float(p0["t"]) * 130.0
		var v1: float = float(p1["t"]) * 130.0
		for k in range(colonne - 1):
			var s0: Vector3 = spts[k]
			var s1: Vector3 = spts[k + 1]
			var e1: Vector3 = epts[k + 1]
			var e0: Vector3 = epts[k]
			var u0 := float(k) / float(colonne - 1)
			var u1 := float(k + 1) / float(colonne - 1)
			for tri in [[s0, Vector2(u0, v0)], [s1, Vector2(u1, v0)], [e1, Vector2(u1, v1)], [s0, Vector2(u0, v0)], [e1, Vector2(u1, v1)], [e0, Vector2(u0, v1)]]:
				var pp: Vector3 = tri[0]
				var uu: Vector2 = tri[1]
				st.set_normal(Vector3.UP)
				st.set_uv(uu)
				st.add_vertex(pp)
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
	var y0 := _altezza_rete(x, z)
	var mi := MeshInstance3D.new()
	mi.name = "RocciaMonte"
	mi.mesh = _crea_roccia_mesh(seme, rx, ry, rz)
	mi.material_override = _mat_roccia
	mi.position = Vector3(x, y0 + ry * 0.20, z)
	mi.rotation.y = _rng.randf_range(0.0, TAU)
	add_child(mi)
	if rx >= 1.0:
		_rocce_pos.append({"x": x, "z": z, "r": maxf(rx, rz) * 0.66})
	if collide:
		var forma := CylinderShape3D.new()
		forma.radius = maxf(rx, rz) * 0.58
		forma.height = maxf(ry * 1.3, 1.0)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(x, y0 + forma.height * 0.36, z)
		_fisica.add_child(col)


func _piazza_modello(scena: PackedScene, x: float, z: float, scala: float, yaw: float, billboard: bool = false, forza_y: float = -999.0) -> void:
	var y := forza_y
	if y < -900.0:
		y = _altezza_rete(x, z)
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
	_costruisci_rocce()
	_costruisci_vegetazione()


func _costruisci_rocce() -> void:
	# pareti rocciose e grossi massi sparsi sui fianchi (lontani dal sentiero e dalle domus)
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
		if _in_domus(x, z, maxf(rx_g, rz_g) * 0.85 + 1.8):
			continue
		if _in_casa_pastore(x, z, maxf(rx_g, rz_g) * 0.85 + 1.5):
			continue
		if _in_area_pozzo_vetta(x, z, maxf(rx_g, rz_g) * 0.85):
			continue
		_roccia_monte(x, z, rx_g, ry_g, rz_g, 500 + sidx, true)
		sidx += 1
	# massi e sassi vicino al sentiero e sui pendii
	for i in range(95):
		var ang := _rng.randf_range(0.0, TAU)
		var u := _rng.randf_range(0.10, 0.96)
		var x := CENTRO.x + sin(ang) * RAGGIO * u
		var z := CENTRO.y + cos(ang) * RAGGIO * u
		var ds := _dist_sentiero(x, z)
		if ds < 2.3:
			continue
		if _in_domus(x, z, 1.6):
			continue
		if _in_casa_pastore(x, z, 1.7):
			continue
		if _in_area_pozzo_vetta(x, z, 0.6):
			continue
		if _in_roccia(x, z, 0.8):
			continue
		if i % 9 == 0 and ds > 3.2:
			_roccia_monte(x, z, _rng.randf_range(1.2, 2.6), _rng.randf_range(1.0, 2.4), _rng.randf_range(1.2, 2.4), 600 + i, false)
		else:
			var sc := _rng.randf_range(0.3, 1.1)
			_piazza_modello(ENV_BOULDER if i % 5 == 0 else ENV_SASSO, x, z, sc, _rng.randf_range(0.0, TAU), false)


# ---------------------------------------------------------------- vegetazione fitta
func _costruisci_vegetazione() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 88421
	var domus_inizio: Dictionary = {}
	for s in domus_specs:
		if String(s["tipo"]) == "inizio":
			domus_inizio = s
			break

	# --- alberi: soprattutto molti pini, poi querce e ulivi (billboard economici)
	var tipi_albero: Array = [
		{"scena": ENV_PINO, "quanti": 130, "smin": 0.95, "smax": 1.8},
		{"scena": ENV_QUERCIA, "quanti": 58, "smin": 0.9, "smax": 1.65},
		{"scena": ENV_ULIVO, "quanti": 48, "smin": 0.85, "smax": 1.45},
	]
	for t in tipi_albero:
		var scena: PackedScene = t["scena"]
		var quanti: int = int(t["quanti"])
		var smin: float = float(t["smin"])
		var smax: float = float(t["smax"])
		var posati := 0
		var tentativi := 0
		while posati < quanti and tentativi < quanti * 14:
			tentativi += 1
			var p: Vector2
			if tentativi % 3 != 0:
				p = _candidato_vicino_sentiero(rng, 3.4, 17.0)
			else:
				p = _candidato_casuale(rng, 0.10, 0.94)
			if p.distance_to(CENTRO) < RAGGIO * 0.07 or p.distance_to(CENTRO) > RAGGIO * 0.945:
				continue
			if _in_area_pozzo_vetta(p.x, p.y):
				continue
			if _dist_sentiero(p.x, p.y) < 2.9:
				continue
			if _in_domus(p.x, p.y, 2.3):
				continue
			if _in_casa_pastore(p.x, p.y, 2.0):
				continue
			if _in_roccia(p.x, p.y, 0.7):
				continue
			if _normale_rete(p.x, p.y).y < 0.56:
				continue
			var yq := _altezza_rete(p.x, p.y)
			if yq < 0.15:
				continue
			_piazza_modello(scena, p.x, p.y, rng.randf_range(smin, smax), 0.0, true, yq)
			posati += 1
	# alberi attorno alla domus all'inizio (come nella foto, chiome sopra la roccia),
	# lontani dal ponte est e dal sentiero che porta al trailhead
	if not domus_inizio.is_empty():
		var ox: float = float(domus_inizio["x"])
		var oz: float = float(domus_inizio["z"])
		var f: Vector2 = domus_inizio["front"]
		var rr := Vector2(-f.y, f.x)
		var ponti_amb: Array = []
		if village != null:
			var amb := village.get_node_or_null("AmbienteEsteso")
			if amb != null and amb.has_method("punti_ponti"):
				ponti_amb = amb.call("punti_ponti")
		for q in [
			[ox + rr.x * 7.6 + f.x * 1.0, oz + rr.y * 7.6 + f.y * 1.0, ENV_QUERCIA, 1.55],
			[ox - rr.x * 7.8 - f.x * 1.2, oz - rr.y * 7.8 - f.y * 1.2, ENV_QUERCIA, 1.35],
			[ox - rr.x * 5.6 - f.x * 6.8, oz - rr.y * 5.6 - f.y * 6.8, ENV_ULIVO, 1.25],
			[ox + rr.x * 6.2 - f.x * 7.2, oz + rr.y * 6.2 - f.y * 7.2, ENV_ULIVO, 1.1],
		]:
			var tx: float = float(q[0])
			var tz: float = float(q[1])
			var pt := Vector2(tx, tz)
			if pt.distance_to(CENTRO) <= RAGGIO + 2.0 or pt.distance_to(Vector2(ox, oz)) <= 5.5:
				continue
			if pt.distance_to(trailhead) < 12.0:
				continue
			if _in_casa_pastore(tx, tz, 2.2):
				continue
			var vicino_ponte := false
			for info in ponti_amb:
				var pc: Vector2 = info["centro"]
				var pn: Vector2 = info["normale"]
				var ptg: Vector2 = info["tangente"]
				var pw: float = float(info["w"])
				var dd := pt - pc
				if absf(dd.dot(ptg)) <= 6.5 and absf(dd.dot(pn)) <= pw + 21.0:
					vicino_ponte = true
					break
			if vicino_ponte:
				continue
			var scena2: PackedScene = q[2]
			_piazza_modello(scena2, tx, tz, float(q[3]), 0.0, true, 0.0)

	# --- cespugli, arbusti, felci e fiori 3D esistenti, fitti vicino al sentiero
	var tipi_sotto: Array = [
		{"scena": ENV_CESPUGLIO, "quanti": 95, "smin": 0.8, "smax": 1.55, "ds": 1.75, "vico": 10.5},
		{"scena": ENV_ARBUSTO, "quanti": 80, "smin": 0.8, "smax": 1.5, "ds": 1.8, "vico": 11.0},
		{"scena": ENV_FELCE, "quanti": 60, "smin": 0.85, "smax": 1.55, "ds": 1.6, "vico": 9.0},
		{"scena": ENV_FIORE, "quanti": 85, "smin": 0.8, "smax": 1.45, "ds": 1.5, "vico": 8.5},
	]
	for t in tipi_sotto:
		var scena: PackedScene = t["scena"]
		var quanti: int = int(t["quanti"])
		var smin: float = float(t["smin"])
		var smax: float = float(t["smax"])
		var ds_min: float = float(t["ds"])
		var vico: float = float(t["vico"])
		var posati := 0
		var tentativi := 0
		while posati < quanti and tentativi < quanti * 16:
			tentativi += 1
			var p: Vector2
			if tentativi % 4 != 0:
				p = _candidato_vicino_sentiero(rng, 2.0, vico)
			else:
				p = _candidato_casuale(rng, 0.10, 0.93)
			if p.distance_to(CENTRO) < RAGGIO * 0.08 or p.distance_to(CENTRO) > RAGGIO * 0.94:
				continue
			if _in_area_pozzo_vetta(p.x, p.y):
				continue
			if _dist_sentiero(p.x, p.y) < ds_min:
				continue
			if _in_domus(p.x, p.y, 0.6):
				continue
			if _in_casa_pastore(p.x, p.y, 0.8):
				continue
			if _in_roccia(p.x, p.y, 0.25):
				continue
			if _normale_rete(p.x, p.y).y < 0.52:
				continue
			var yq := _altezza_rete(p.x, p.y)
			if yq < 0.15:
				continue
			_piazza_modello(scena, p.x, p.y, rng.randf_range(smin, smax), rng.randf_range(0.0, TAU), false, yq - 0.02)
			posati += 1

	# --- prato: erba bassa, alta e dorata in MultiMesh
	var mat_erba := StandardMaterial3D.new()
	mat_erba.vertex_color_use_as_albedo = true
	mat_erba.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_erba.roughness = 1.0
	mat_erba.normal_enabled = false
	var mesh_bassa := _mesh_ciuffo_erba(12, 0.22, 0.46, 0.020, 0.035, Color(0.18, 0.30, 0.10), Color(0.42, 0.64, 0.24))
	var mesh_alta := _mesh_ciuffo_erba(15, 0.48, 0.98, 0.022, 0.038, Color(0.20, 0.30, 0.09), Color(0.58, 0.66, 0.28))
	var mesh_dorata := _mesh_ciuffo_erba(13, 0.42, 0.85, 0.022, 0.036, Color(0.38, 0.34, 0.14), Color(0.78, 0.68, 0.36))
	_crea_erba_monte("ErbaBassaMonte", mesh_bassa, 5200, rng, 0.75, 1.7, mat_erba)
	_crea_erba_monte("ErbaAltaMonte", mesh_alta, 2600, rng, 0.75, 1.5, mat_erba)
	_crea_erba_monte("ErbaDorataMonte", mesh_dorata, 1500, rng, 0.75, 1.45, mat_erba)

	# --- tantissimi fiori: 4 MultiMesh di mazzetti colorati
	_crea_fiori_multi("FioriBianchi", Color(0.96, 0.94, 0.86), 260, rng)
	_crea_fiori_multi("FioriGialli", Color(0.97, 0.82, 0.20), 250, rng)
	_crea_fiori_multi("FioriRosa", Color(0.90, 0.48, 0.64), 230, rng)
	_crea_fiori_multi("FioriRossi", Color(0.84, 0.24, 0.18), 180, rng)


func _crea_erba_monte(nome: String, mesh: ArrayMesh, quanti: int, rng: RandomNumberGenerator, scala_min: float, scala_max: float, mat: StandardMaterial3D) -> void:
	if OS.has_feature("web") and GameState.web_performance_attiva():
		var fatt := 0.18 if GameState.es_ultra_compatibile() else 0.35
		quanti = maxi(0, int(round(float(quanti) * fatt)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var posizioni: Array[Transform3D] = []
	var colori: Array[Color] = []
	var tentativi := 0
	while posizioni.size() < quanti and tentativi < quanti * 18:
		tentativi += 1
		var p: Vector2
		if tentativi % 3 != 0:
			p = _candidato_vicino_sentiero(rng, 1.55, 18.0)
		else:
			p = _candidato_casuale(rng, 0.06, 0.94)
		if p.distance_to(CENTRO) < RAGGIO * 0.06 or p.distance_to(CENTRO) > RAGGIO * 0.955:
			continue
		if _in_area_pozzo_vetta(p.x, p.y):
			continue
		if _dist_sentiero(p.x, p.y) < 1.5:
			continue
		if _in_domus(p.x, p.y, 0.35):
			continue
		if _in_casa_pastore(p.x, p.y, -1.6):
			continue
		if _in_roccia(p.x, p.y, 0.15):
			continue
		if _normale_rete(p.x, p.y).y < 0.48:
			continue
		var yq := _altezza_rete(p.x, p.y)
		if yq < 0.12:
			continue
		var s := rng.randf_range(scala_min, scala_max)
		var b := Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * s)
		posizioni.append(Transform3D(b, Vector3(p.x, yq - 0.01, p.y)))
		var g := rng.randf_range(0.78, 1.16)
		colori.append(Color(g, g, g))
	mm.instance_count = posizioni.size()
	for i in range(posizioni.size()):
		mm.set_instance_transform(i, posizioni[i])
		mm.set_instance_color(i, colori[i])
	var inst := MultiMeshInstance3D.new()
	inst.name = nome
	inst.multimesh = mm
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)


func _mesh_ciuffo_erba(n_fili: int, h_min: float, h_max: float, w_min: float, w_max: float, c_bassa: Color, c_alta: Color) -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = 11
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(n_fili):
		var ang := r.randf_range(0.0, TAU)
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-dir.z, 0.0, dir.x)
		var h := r.randf_range(h_min, h_max)
		var w := r.randf_range(w_min, w_max)
		var base := dir * r.randf_range(0.0, 0.07)
		var piega := dir * r.randf_range(0.04, 0.20)
		var a := base - side * w
		var b := base + side * w
		var e := base + Vector3(0.0, h, 0.0) + piega
		st.set_normal(Vector3.UP)
		st.set_color(c_bassa)
		st.add_vertex(a)
		st.set_normal(Vector3.UP)
		st.set_color(c_bassa)
		st.add_vertex(b)
		st.set_normal(Vector3.UP)
		st.set_color(c_alta)
		st.add_vertex(e)
	return st.commit()


func _crea_fiori_multi(nome: String, colore: Color, quanti: int, rng: RandomNumberGenerator) -> void:
	if OS.has_feature("web") and GameState.web_performance_attiva():
		var fatt := 0.18 if GameState.es_ultra_compatibile() else 0.35
		quanti = maxi(0, int(round(float(quanti) * fatt)))
	var mesh := _mesh_mazzetto_fiori(colore)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.9
	mat.normal_enabled = false
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	var posizioni: Array[Transform3D] = []
	var tentativi := 0
	while posizioni.size() < quanti and tentativi < quanti * 18:
		tentativi += 1
		var p: Vector2
		if tentativi % 5 != 0:
			p = _candidato_vicino_sentiero(rng, 1.55, 12.0)
		else:
			p = _candidato_casuale(rng, 0.08, 0.94)
		if p.distance_to(CENTRO) < RAGGIO * 0.06 or p.distance_to(CENTRO) > RAGGIO * 0.955:
			continue
		if _in_area_pozzo_vetta(p.x, p.y):
			continue
		if _dist_sentiero(p.x, p.y) < 1.45:
			continue
		if _in_domus(p.x, p.y, 0.3):
			continue
		if _in_casa_pastore(p.x, p.y, -1.6):
			continue
		if _in_roccia(p.x, p.y, 0.15):
			continue
		if _normale_rete(p.x, p.y).y < 0.5:
			continue
		var yq := _altezza_rete(p.x, p.y)
		if yq < 0.12:
			continue
		var s := rng.randf_range(0.8, 1.35)
		var b := Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * s)
		posizioni.append(Transform3D(b, Vector3(p.x, yq, p.y)))
	mm.instance_count = posizioni.size()
	for i in range(posizioni.size()):
		mm.set_instance_transform(i, posizioni[i])
	var inst := MultiMeshInstance3D.new()
	inst.name = nome
	inst.multimesh = mm
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)


func _mesh_mazzetto_fiori(colore: Color) -> ArrayMesh:
	# mazzetto di 3 fiorellini con stelo e petali (vertici colorati)
	var r := RandomNumberGenerator.new()
	r.seed = 37
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var col_stelo := Color(0.22, 0.36, 0.14)
	var col_centro := Color(0.96, 0.78, 0.20)
	for f in range(3):
		var base := Vector3(r.randf_range(-0.16, 0.16), 0.0, r.randf_range(-0.16, 0.16))
		var h := r.randf_range(0.20, 0.40)
		var cima := base + Vector3(r.randf_range(-0.06, 0.06), h, r.randf_range(-0.06, 0.06))
		# stelo: triangolo verticale doppio
		for ang in [0.0, PI * 0.5]:
			var side := Vector3(cos(float(ang)), 0.0, sin(float(ang))) * 0.012
			st.set_normal(Vector3.UP)
			st.set_color(col_stelo)
			st.add_vertex(base - side)
			st.set_normal(Vector3.UP)
			st.set_color(col_stelo)
			st.add_vertex(base + side)
			st.set_normal(Vector3.UP)
			st.set_color(col_stelo)
			st.add_vertex(cima)
		# petali: 5 triangoli attorno al centro, leggermente inclinati
		var raggio := r.randf_range(0.07, 0.11)
		for k in range(5):
			var a0 := TAU * float(k) / 5.0
			var a1 := TAU * (float(k) + 1.0) / 5.0
			var am := (a0 + a1) * 0.5
			var p0 := cima
			var p1 := cima + Vector3(cos(a0), 0.25, sin(a0)) * raggio
			var p2 := cima + Vector3(cos(am), 0.30, sin(am)) * raggio * 1.35
			var p3 := cima + Vector3(cos(a1), 0.25, sin(a1)) * raggio
			for tri in [[p0, p1, p2], [p0, p2, p3]]:
				for v in tri:
					var pp: Vector3 = v
					st.set_normal(Vector3.UP)
					st.set_color(colore)
					st.add_vertex(pp)
		# centro fiore
		for k in range(5):
			var a0b := TAU * float(k) / 5.0
			var a1b := TAU * (float(k) + 1.0) / 5.0
			st.set_normal(Vector3.UP)
			st.set_color(col_centro)
			st.add_vertex(cima + Vector3(0.0, 0.012, 0.0))
			st.set_normal(Vector3.UP)
			st.set_color(col_centro)
			st.add_vertex(cima + Vector3(cos(a0b), 0.22, sin(a0b)) * 0.03)
			st.set_normal(Vector3.UP)
			st.set_color(col_centro)
			st.add_vertex(cima + Vector3(cos(a1b), 0.22, sin(a1b)) * 0.03)
	return st.commit()


func _costruisci_fuochi_montagna() -> void:
	# Zona "monte": 2 fuochi.
	# 1) fuoco davanti alla seconda domus (spento di giorno, acceso di notte)
	# 2) fuoco sempre acceso vicino al Pozzo di Santa Cristina
	var spec: Dictionary = {}
	for s_v in domus_specs:
		var s: Dictionary = s_v
		if String(s.get("tipo", "")) == "fate":
			spec = s
			break
	if not spec.is_empty():
		var dim: Vector3 = spec["dim"]
		var front: Vector2 = spec["front"]
		var rr_lat := Vector2(front.y, -front.x)
		var centro := Vector3(float(spec["x"]), float(spec["y"]), float(spec["z"]))
		var pos_f := centro + Vector3(rr_lat.x, 0.0, rr_lat.y) * -2.2 + Vector3(front.x, 0.0, front.y) * (dim.z * 0.5 + 1.9)
		pos_f.y = centro.y + 0.02
		var f_domus := FALO.new() as Node3D
		f_domus.name = "FuocoDomusFate"
		f_domus.position = pos_f
		f_domus.set("zona", "monte")
		f_domus.set("sempre_acceso", false)
		f_domus.set("nome_fuoco", "fuoco accanto alla seconda domus")
		add_child(f_domus)
	var f_pozzo := FALO.new() as Node3D
	f_pozzo.name = "FuocoPozzoSantaCristina"
	f_pozzo.position = POZZO_VETTA_POS + Vector3(2.4, 0.02, 9.8)
	f_pozzo.set("zona", "monte")
	f_pozzo.set("sempre_acceso", true)
	f_pozzo.set("nome_fuoco", "fuoco del Pozzo di Santa Cristina")
	add_child(f_pozzo)
	var fiamma_pozzo := f_pozzo.get_node_or_null("FiammaFalo") as Node3D
	if fiamma_pozzo != null:
		fiamma_pozzo.scale = Vector3.ONE * 2.9
	f_pozzo.call("accendi", true)


func _pos_animale_montagna(t: float, lato: float, dist: float) -> Vector3:
	var idx := clampi(int(round(t * float(PUNTI_SENTIERO))), 2, PUNTI_SENTIERO - 2)
	var p: Dictionary = _sentiero[idx]
	var prev: Dictionary = _sentiero[idx - 1]
	var nxt: Dictionary = _sentiero[idx + 1]
	var tx: float = float(nxt["x"]) - float(prev["x"])
	var tz: float = float(nxt["z"]) - float(prev["z"])
	var l := sqrt(tx * tx + tz * tz)
	if l < 0.0001:
		l = 1.0
	var nx := tz / l
	var nz := -tx / l
	var x := float(p["x"]) + nx * lato * dist
	var z := float(p["z"]) + nz * lato * dist
	var y := _altezza_rete(x, z)
	return Vector3(x, y + 0.03, z)


func _costruisci_animali_montagna() -> void:
	# Lungo il sentiero del monte: 5 cinghiali, 2 mufloni e 2 cervi,
	# ognuno con il proprio punto di origine, raggio e velocita' indipendenti.
	var elenco: Array = [
		{"id": "cinghiale", "n": "Cinghiale1", "t": 0.16, "lato": -1.0, "dist": 4.4, "r": 4.2, "v": 0.70, "scena": ANIMALE_CINGHIALE},
		{"id": "cinghiale", "n": "Cinghiale2", "t": 0.30, "lato": 1.0, "dist": 4.0, "r": 3.8, "v": 0.62, "scena": ANIMALE_CINGHIALE},
		{"id": "cinghiale", "n": "Cinghiale3", "t": 0.44, "lato": -1.0, "dist": 4.8, "r": 4.6, "v": 0.74, "scena": ANIMALE_CINGHIALE},
		{"id": "cinghiale", "n": "Cinghiale4", "t": 0.58, "lato": 1.0, "dist": 4.2, "r": 4.0, "v": 0.66, "scena": ANIMALE_CINGHIALE},
		{"id": "cinghiale", "n": "Cinghiale5", "t": 0.71, "lato": -1.0, "dist": 4.6, "r": 4.4, "v": 0.72, "scena": ANIMALE_CINGHIALE},
		{"id": "muflone", "n": "Muflone1", "t": 0.20, "lato": 1.0, "dist": 4.6, "r": 4.0, "v": 0.78, "scena": ANIMALE_MUFLONE},
		{"id": "muflone", "n": "Muflone2", "t": 0.52, "lato": -1.0, "dist": 4.3, "r": 3.6, "v": 0.82, "scena": ANIMALE_MUFLONE},
		{"id": "cervo", "n": "Cervo1", "t": 0.37, "lato": 1.0, "dist": 5.2, "r": 5.0, "v": 0.90, "scena": ANIMALE_CERVO},
		{"id": "cervo", "n": "Cervo2", "t": 0.64, "lato": -1.0, "dist": 4.9, "r": 4.6, "v": 0.86, "scena": ANIMALE_CERVO},
	]
	for voce in elenco:
		var a := AnimalActor.new()
		a.name = "AnimaleMontagna_" + str(voce["n"])
		a.animal_id = str(voce["id"])
		a.model_scene = voce["scena"]
		a.position = _pos_animale_montagna(float(voce["t"]), float(voce["lato"]), float(voce["dist"]))
		a.wander_radius = float(voce["r"])
		a.move_speed = float(voce["v"])
		a.rotation.y = fposmod(float(voce["t"]) * 17.0, TAU)
		# Restano sul sentiero e ai bordi, seguono la quota del terreno e
		# reagiscono al passaggio del giocatore allontanandosi un po' e guardandolo.
		a.stay_on_path = true
		a.terrain_node = self
		a.path_points = sentiero_xz.duplicate()
		a.max_path_distance = 3.2
		a.flee_radius = 4.2
		a.look_distance = 10.0
		a.skittish = 0.7
		a.flee_time_min = 0.9
		a.flee_time_max = 1.5
		var id := str(voce["id"])
		a.run_speed = 2.4 if id == "cinghiale" else (2.8 if id == "muflone" else 3.0)
		add_child(a)
	# 5 pecore che pascolano attorno alla casa del pastore: se il giocatore si
	# avvicina si allontanano brevemente e poi si girano a guardarlo.
	if not casa_pastore_spec.is_empty():
		var c := Vector3(float(casa_pastore_spec["x"]), 0.0, float(casa_pastore_spec["z"]))
		var fr: Vector2 = casa_pastore_spec["front"]
		var lt: Vector2 = casa_pastore_spec["lat"]
		var posizioni := [
			Vector2(5.45, 1.25), Vector2(5.45, -2.20), Vector2(-5.45, 1.35),
			Vector2(-5.45, -2.00), Vector2(0.30, 4.85),
		]
		var f3 := Vector3(fr.x, 0.0, fr.y)
		var indice := 0
		for off in posizioni:
			indice += 1
			var o: Vector2 = off
			var x := c.x + lt.x * o.x + fr.x * o.y
			var z := c.z + lt.y * o.x + fr.y * o.y
			var yq := _altezza_rete(x, z)
			var pecora := AnimalActor.new()
			pecora.name = "AnimaleMontagna_Pecora%d" % indice
			pecora.animal_id = "pecora"
			pecora.model_scene = ANIMALE_PECORA
			pecora.position = Vector3(x, yq + 0.02, z)
			pecora.rotation.y = fposmod(float(indice) * 1.31, TAU)
			pecora.wander_radius = 2.0 + 0.15 * float(indice % 3)
			pecora.move_speed = 0.46 + 0.04 * float(indice % 3)
			pecora.graze_probability = 0.68
			pecora.stay_on_path = false
			pecora.terrain_node = self
			pecora.flee_radius = 3.8
			pecora.look_distance = 11.5
			pecora.skittish = 0.85
			pecora.flee_time_min = 1.0
			pecora.flee_time_max = 1.6
			pecora.run_speed = 2.7
			# cortile attorno alla casa: niente parete rocciosa, niente ingombro casa
			pecora.use_yard = true
			pecora.yard_center = c
			pecora.yard_front = f3
			pecora.yard_half_lat = 6.3
			pecora.yard_min_front = -3.2
			pecora.yard_max_front = 5.3
			pecora.avoid_center = c
			pecora.avoid_front = f3
			pecora.avoid_half_lat = 4.75
			pecora.avoid_half_front = 4.05
			add_child(pecora)
			_pecore_casa.append(pecora)


func _costruisci_cinghiale_domus_fate() -> void:
	# Cinghiale aggressivo vicino alla seconda domus (Tomba delle Fate): vede il
	# giocatore, lo avvicina e lo urta togliendo il 5% di energia; poi aspetta
	# 10 s prima di riavvicinarsi. Torcia accesa o bastone lo allontanano.
	# La soluzione e' entrare nella casa del pastore e accendere la torcia al
	# focolare acceso dentro la casa.
	var spec: Dictionary = {}
	for s_v in domus_specs:
		var s: Dictionary = s_v
		if String(s.get("tipo", "")) == "fate":
			spec = s
			break
	if spec.is_empty():
		return
	var centro := Vector3(float(spec["x"]), float(spec["y"]), float(spec["z"]))
	var front: Vector2 = spec["front"]
	var lat := Vector2(front.y, -front.x)
	var dim: Vector3 = spec["dim"]
	var pos2 := Vector2(centro.x, centro.z) + front * (dim.z * 0.5 + 3.6) + lat * 2.6
	var yq := _altezza_rete(pos2.x, pos2.y)
	var a := AnimalActor.new()
	a.name = "CinghialeDomusFate"
	a.animal_id = "cinghiale"
	a.model_scene = ANIMALE_CINGHIALE
	a.position = Vector3(pos2.x, yq + 0.03, pos2.y)
	a.rotation.y = atan2(-front.x, -front.y) + 0.5
	a.wander_radius = 2.0
	a.move_speed = 0.7
	a.stay_on_path = false
	a.terrain_node = self
	a.aggressivo = true
	a.danno_energia = 5.0
	a.cooldown_tocco = 10.0
	a.raggio_vista = 16.0
	a.distanza_tocco = 1.25
	a.velocita_attacco = 2.6
	a.distanza_fuga_protetta = 11.0
	add_child(a)


func _process(_delta: float) -> void:
	# Di notte le pecore della casa del pastore non si vedono (sono ricoverate);
	# di giorno sono di nuovo visibili nel cortile.
	if _pecore_casa.is_empty():
		return
	if _ciclo_notte == null or not is_instance_valid(_ciclo_notte):
		_ciclo_notte = get_tree().root.find_child("CicloGiornoNotte", true, false)
	var notte := false
	if _ciclo_notte != null and _ciclo_notte.has_method("e_notte"):
		notte = bool(_ciclo_notte.call("e_notte"))
	var stato := 1 if notte else 0
	if stato != _ultimo_stato_notte:
		_ultimo_stato_notte = stato
		for p in _pecore_casa:
			if p != null and is_instance_valid(p):
				(p as Node3D).visible = not notte


func _costruisci_vetta() -> void:
	# ometto di pietre sulla cima, accanto al Pozzo di Santa Cristina
	var ox := CENTRO.x + OMETTO_OFFSET.x
	var oz := CENTRO.y + OMETTO_OFFSET.y
	var h_c := _altezza(ox, oz)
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
		mi.position = Vector3(ox, h_c + 0.16 + float(k) * 0.24, oz)
		add_child(mi)
	var forma := CylinderShape3D.new()
	forma.radius = 0.55
	forma.height = 1.4
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(ox, h_c + 0.7, oz)
	corpo.add_child(col)
	if village != null:
		village.call("_occupa", Vector3(ox, 0.0, oz), 1.4)
