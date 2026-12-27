extends Node3D

## Area del Giudicato di Torres (prima parte): prato, cielo e la grande
## montagna di Torres sul lato basso/sud, con 2 sentieri, 4 domus (2 per
## sentiero) e un nuraghe monotorre sulla sommita' piu' alta.

const PLAYER_SCENE := preload("res://player/controller/player.tscn")
const MONTE_TORRES := preload("res://worlds/torres/monte_torres.gd")
const CICLO_GIORNO_NOTTE := preload("res://worlds/village/ciclo_giorno_notte.gd")
const CIELO_SHADER := preload("res://worlds/village/cielo.gdshader")
const GROUND_DIFF := preload("res://assets/textures/ground/grass_ground_diff_1k.jpg")
const GROUND_NOR := preload("res://assets/textures/ground/grass_ground_nor_gl_1k.jpg")
const GROUND_ROUGH := preload("res://assets/textures/ground/grass_ground_rough_1k.jpg")
const ENV_SASSO := preload("res://assets/models/env/Sasso_v01.glb")
const ENV_BOULDER := preload("res://assets/models/env/Boulder_v01.glb")
const ENV_CESPUGLIO := preload("res://assets/models/env/Cespuglio_v01.glb")
const ENV_ARBUSTO := preload("res://assets/models/env/Arbusto_v01.glb")
const ENV_FELCE := preload("res://assets/models/env/Felce_v01.glb")
const ENV_FIORE := preload("res://assets/models/env/Fiore_v01.glb")
const ENV_PINO := preload("res://assets/models/env/Pino_v01.glb")
const ENV_QUERCIA := preload("res://assets/models/env/Quercia_v01.glb")
const ENV_ULIVO := preload("res://assets/models/env/Ulivo_v01.glb")
const FONTE_NURAGICA := preload("res://assets/models/env/FonteNuragica.glb")
const FONTE_NURAGICA_SCRIPT := preload("res://worlds/village/fonte_nuragica.gd")
const CAPANNA_VISIBILE := preload("res://worlds/village/lotti/lotto_capanna.gd")
const SANTUANTINE_SCENE := preload("res://assets/models/SantuAntine_v01.glb")
const CAPANNA_SCENE := preload("res://assets/models/Capanna_v01.glb")
const CAPANNA2_SCENE := preload("res://assets/models/Capanna2_v01.glb")
const CAPANNA_RIUNIONI_SCENE := preload("res://assets/models/CapannaRiunioni_v01.glb")
## Insediamento nella zona libera a nord della montagna.
const INSEDIAMENTO_CENTRO := Vector2(-245.0, -135.0)
const CAPANNA_CAPOTRIBU_POS := Vector3(-245.0, 0.0, -135.0)
const SANTUANTINE_POS_TORRES := Vector3(-340.0, 0.0, -150.0)
const FONTI_TERRITORIO := [
	{"nome": "Nord", "pos": Vector3(-292.0, 0.02, -145.0), "rot": 30.0},
	{"nome": "Est", "pos": Vector3(-185.0, 0.02, -10.0), "rot": 120.0},
	{"nome": "Ovest", "pos": Vector3(-450.0, 0.02, 35.0), "rot": 250.0},
]

const CENTRO_MONTE := Vector2(-300.0, 35.0)
const RAGGIO_MONTE := 104.0
const ALTEZZA_MONTE := 96.0
const GROUND_HALF := 2000.0
const PLAYER_START := Vector3(-300.0, 0.4, 153.0)
const PLAYER_YAW := 0.0

var _player: Node3D
var _monte: Node3D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	var era_visita := GameState.modo_visita
	if era_visita:
		# A Torres la visita guidata non e' ancora attiva: si esplora liberamente.
		GameState.imposta_modo_visita(false)
	GameState.current_area = "torres"
	_rng.seed = 31977
	_build_sky()
	_build_ground()
	_monte = MONTE_TORRES.new() as Node3D
	_monte.name = "MonteTorres"
	add_child(_monte)
	_build_insediamento_nord()
	_build_fonti()
	_build_vegetazione_esterna()
	_build_player()
	var ciclo := CICLO_GIORNO_NOTTE.new() as Node3D
	ciclo.name = "CicloGiornoNotte"
	ciclo.set("posizioni_falo", [])
	ciclo.set("zone_falo", [])
	ciclo.set("indici_sempre_accesi", [])
	add_child(ciclo)
	Ui.call("reset_energia")
	Ui.show_hud()
	if era_visita:
		Ui.show_toast("Torres: visita guidata in preparazione, esplorazione libera")
	else:
		Ui.show_toast("Torres: sali sui due sentieri fino al nuraghe in vetta")
	Ui.update_quest_tracker()
	GameState.save_game()
	AudioManager.set_zone("villaggio")
	AudioManager.set_ambience("prato")
	AudioManager.set_interno(false)
	Ui.nascondi_caricamento()
	if OS.has_feature("web"):
		if not GameState.web_graphics_changed.is_connected(_applica_qualita_web):
			GameState.web_graphics_changed.connect(_applica_qualita_web)
		_applica_qualita_web()


# ---------------------------------------------------------------- cielo e luce
func _build_sky() -> void:
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = CIELO_SHADER
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.background_energy_multiplier = 1.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.ambient_light_sky_contribution = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.62, 0.79, 0.95)
	env.fog_light_energy = 1.0
	env.fog_density = 0.0007
	env.fog_sky_affect = 0.0
	env.fog_aerial_perspective = 0.35
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Sole"
	sun.rotation_degrees = Vector3(-48, -40, 0)
	sun.light_energy = 1.35
	sun.light_color = Color(1.0, 0.95, 0.84)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 110.0
	add_child(sun)


# ---------------------------------------------------------------- prato
func _build_ground() -> void:
	var body := StaticBody3D.new()
	body.name = "Ground"
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = GROUND_DIFF
	mat.albedo_color = Color(0.82, 0.92, 0.76)
	mat.normal_enabled = true
	mat.normal_texture = GROUND_NOR
	mat.normal_scale = 1.0
	mat.roughness_texture = GROUND_ROUGH
	mat.roughness = 1.0
	mat.metallic = 0.0
	mat.uv1_scale = Vector3(650.0, 650.0, 1.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var pm := PlaneMesh.new()
	pm.size = Vector2(GROUND_HALF * 2.0, GROUND_HALF * 2.0)
	var mi := MeshInstance3D.new()
	mi.name = "Prato"
	mi.mesh = pm
	mi.material_override = mat
	body.add_child(mi)
	var box := BoxShape3D.new()
	box.size = Vector3(GROUND_HALF * 2.0, 1.0, GROUND_HALF * 2.0)
	var col := CollisionShape3D.new()
	col.shape = box
	col.position = Vector3(0.0, -0.5, 0.0)
	body.add_child(col)
	add_child(body)


# ---------------------------------------------------------------- vegetazione esterna
func _build_vegetazione_esterna() -> void:
	# Alberi e macchia attorno alla base della montagna, lasciando libero
	# l'ingresso sud con i due sentieri e il punto di partenza del giocatore.
	var tipi_albero: Array = [
		{"scena": ENV_PINO, "quanti": 46, "smin": 1.0, "smax": 1.9},
		{"scena": ENV_QUERCIA, "quanti": 24, "smin": 0.95, "smax": 1.7},
		{"scena": ENV_ULIVO, "quanti": 18, "smin": 0.9, "smax": 1.5},
	]
	for t_v in tipi_albero:
		var t: Dictionary = t_v
		var scena: PackedScene = t["scena"]
		var quanti: int = int(t["quanti"])
		var posati := 0
		var tentativi := 0
		while posati < quanti and tentativi < quanti * 18:
			tentativi += 1
			var ang := _rng.randf_range(0.0, TAU)
			var r := _rng.randf_range(RAGGIO_MONTE + 8.0, RAGGIO_MONTE + 78.0)
			var x := CENTRO_MONTE.x + sin(ang) * r
			var z := CENTRO_MONTE.y + cos(ang) * r
			if absf(x) > GROUND_HALF - 15.0 or absf(z) > GROUND_HALF - 15.0:
				continue
			if _zona_ingressi(x, z):
				continue
			var n := scena.instantiate() as Node3D
			n.position = Vector3(x, 0.0, z)
			n.scale = Vector3.ONE * _rng.randf_range(float(t["smin"]), float(t["smax"]))
			n.rotation.y = _rng.randf_range(0.0, TAU)
			add_child(n)
			_prepara_billboard(n)
			posati += 1
	var tipi_sotto: Array = [
		{"scena": ENV_CESPUGLIO, "quanti": 48, "smin": 0.85, "smax": 1.55},
		{"scena": ENV_ARBUSTO, "quanti": 36, "smin": 0.85, "smax": 1.5},
		{"scena": ENV_FELCE, "quanti": 26, "smin": 0.9, "smax": 1.5},
		{"scena": ENV_FIORE, "quanti": 36, "smin": 0.85, "smax": 1.4},
	]
	for t_v in tipi_sotto:
		var t: Dictionary = t_v
		var scena: PackedScene = t["scena"]
		var quanti: int = int(t["quanti"])
		var posati := 0
		var tentativi := 0
		while posati < quanti and tentativi < quanti * 18:
			tentativi += 1
			var ang := _rng.randf_range(0.0, TAU)
			var r := _rng.randf_range(RAGGIO_MONTE + 4.0, RAGGIO_MONTE + 62.0)
			var x := CENTRO_MONTE.x + sin(ang) * r
			var z := CENTRO_MONTE.y + cos(ang) * r
			if absf(x) > GROUND_HALF - 15.0 or absf(z) > GROUND_HALF - 15.0:
				continue
			if _zona_ingressi(x, z):
				continue
			var n := scena.instantiate() as Node3D
			n.position = Vector3(x, -0.02, z)
			n.scale = Vector3.ONE * _rng.randf_range(float(t["smin"]), float(t["smax"]))
			n.rotation.y = _rng.randf_range(0.0, TAU)
			add_child(n)
			posati += 1
	for i in range(28):
		var ang := _rng.randf_range(0.0, TAU)
		var r := _rng.randf_range(RAGGIO_MONTE + 3.0, RAGGIO_MONTE + 55.0)
		var x := CENTRO_MONTE.x + sin(ang) * r
		var z := CENTRO_MONTE.y + cos(ang) * r
		if _zona_ingressi(x, z):
			continue
		var scena_r: PackedScene = ENV_BOULDER if i % 4 == 0 else ENV_SASSO
		var n := scena_r.instantiate() as Node3D
		n.position = Vector3(x, 0.0, z)
		n.scale = Vector3.ONE * _rng.randf_range(0.4, 1.4)
		n.rotation.y = _rng.randf_range(0.0, TAU)
		add_child(n)


func _zona_ingressi(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	if p.distance_to(Vector2(PLAYER_START.x, PLAYER_START.z)) < 10.0:
		return true
	for th_v in _monte.get("trailheads") as Array:
		var th: Vector2 = th_v
		if p.distance_to(th) < 8.0:
			return true
		# fascia di accesso tra il trailhead e lo spawn
		if z > CENTRO_MONTE.y + RAGGIO_MONTE - 12.0 and absf(x - th.x) < 7.0:
			return true
	# insediamento nord, Santu Antine e fonti del territorio: niente alberi addosso
	if p.distance_to(INSEDIAMENTO_CENTRO) < 43.0:
		return true
	if p.distance_to(Vector2(SANTUANTINE_POS_TORRES.x, SANTUANTINE_POS_TORRES.z)) < 28.0:
		return true
	for f_v in FONTI_TERRITORIO:
		var f: Dictionary = f_v
		var fp: Vector3 = f["pos"]
		if p.distance_to(Vector2(fp.x, fp.z)) < 8.0:
			return true
	return false


# ---------------------------------------------------------------- insediamento nord
func _build_insediamento_nord() -> void:
	# Capanna del Capotribu' (visitabile, con fucina e interno)
	var cap := CAPANNA_VISIBILE.new() as StaticBody3D
	cap.name = "CapannaVisitabile"
	cap.position = CAPANNA_CAPOTRIBU_POS
	cap.rotation.y = deg_to_rad(-90.0)
	add_child(cap)
	# Nuraghe Santu Antine poco piu' a ovest
	_costruisci_santu_antine()
	# 12 capanne attorno: 4 per ciascuna delle 3 tipologie
	var tipi: Array = [
		{"scena": CAPANNA_SCENE, "nome": "Capanna1", "h": 3.8, "r": 2.3},
		{"scena": CAPANNA2_SCENE, "nome": "Capanna2", "h": 3.5, "r": 2.45},
		{"scena": CAPANNA_RIUNIONI_SCENE, "nome": "Riunioni", "h": 3.6, "r": 3.1},
	]
	for i in range(12):
		var tp: Dictionary = tipi[i % 3]
		var ang := TAU * float(i) / 12.0 + 0.18
		var x := INSEDIAMENTO_CENTRO.x + cos(ang) * 31.0
		var z := INSEDIAMENTO_CENTRO.y + sin(ang) * 31.0
		var dir := INSEDIAMENTO_CENTRO - Vector2(x, z)
		var yaw := atan2(dir.x, dir.y)
		var nome := "CapannaTorres_%s_%d" % [String(tp["nome"]), int(i / 3) + 1]
		_costruisci_edificio(nome, tp["scena"] as PackedScene, Vector3(x, 0.0, z), yaw, float(tp["h"]), float(tp["r"]))


func _costruisci_edificio(nome: String, scena: PackedScene, pos: Vector3, yaw: float, altezza: float, raggio: float) -> void:
	var corpo := StaticBody3D.new()
	corpo.name = nome
	corpo.position = pos
	corpo.rotation.y = yaw
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	add_child(corpo)
	var modello := scena.instantiate() as Node3D
	modello.name = "Modello"
	corpo.add_child(modello)
	var forma := CylinderShape3D.new()
	forma.radius = raggio
	forma.height = altezza
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(0.0, altezza * 0.5, 0.0)
	corpo.add_child(col)


func _costruisci_santu_antine() -> void:
	var corpo := StaticBody3D.new()
	corpo.name = "NuragheSantuAntine"
	corpo.position = SANTUANTINE_POS_TORRES
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	add_child(corpo)
	var modello := SANTUANTINE_SCENE.instantiate() as Node3D
	modello.name = "Modello"
	modello.scale = Vector3.ONE
	corpo.add_child(modello)
	var forma := CylinderShape3D.new()
	forma.radius = 18.0
	forma.height = 25.0
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(0.0, 12.5, 0.0)
	corpo.add_child(col)


# ---------------------------------------------------------------- fonti nuragiche
func _crea_fonte(pos: Vector3, rot_deg: float, nome: String) -> void:
	var radice := Node3D.new()
	radice.name = "FonteNuragica_" + nome
	radice.position = pos
	radice.rotation_degrees.y = rot_deg
	add_child(radice)
	var modello := FONTE_NURAGICA.instantiate() as Node3D
	modello.name = "Modello"
	radice.add_child(modello)
	var corpo := StaticBody3D.new()
	corpo.name = "CollisioneFonte"
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	radice.add_child(corpo)
	var forma := BoxShape3D.new()
	forma.size = Vector3(2.9, 2.2, 2.2)
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(0.0, 1.1, 0.0)
	corpo.add_child(col)
	var inter := FONTE_NURAGICA_SCRIPT.new() as Interactable
	inter.name = "FonteInteragibile"
	radice.add_child(inter)


func _build_fonti() -> void:
	# 2 fonti a metà dei sentieri (sulla montagna)
	var fonti_m: Array = _monte.get("fonti_sentieri") as Array
	for f_v in fonti_m:
		var f: Dictionary = f_v
		var x := float(f["x"])
		var y := float(f["y"])
		var z := float(f["z"])
		var dir := CENTRO_MONTE - Vector2(x, z)
		var rot := rad_to_deg(atan2(dir.x, dir.y)) if dir.length() > 0.001 else 0.0
		_crea_fonte(Vector3(x, y + 0.03, z), rot, "Monte" + String(f["nome"]))
	# 3 fonti in tre aree del territorio di Torres
	for f_v in FONTI_TERRITORIO:
		var f: Dictionary = f_v
		var pos: Vector3 = f["pos"]
		_crea_fonte(pos, float(f["rot"]), String(f["nome"]))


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


# ---------------------------------------------------------------- player
func _build_player() -> void:
	_player = PLAYER_SCENE.instantiate()
	_player.position = PLAYER_START
	_player.set("yaw", PLAYER_YAW)
	(_player.get_node("Visual") as Node3D).rotation.y = PLAYER_YAW
	_player.add_to_group("player")
	add_child(_player)


# ---------------------------------------------------------------- qualita' Web
func _applica_qualita_web() -> void:
	var perf := GameState.web_performance_attiva()
	var sun := get_node_or_null("Sole") as DirectionalLight3D
	if sun != null:
		sun.shadow_enabled = not perf
	if _monte != null:
		for nome in ["ErbaAltaTorres", "ErbaDorataTorres", "FioriRossiTorres", "FioriRosaTorres"]:
			var n := _monte.get_node_or_null(nome) as Node3D
			if n != null:
				n.visible = not perf
