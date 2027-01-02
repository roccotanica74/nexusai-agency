extends Node3D

## Area del Giudicato di Torres (prima parte): prato, cielo e la grande
## montagna di Torres sul lato basso/sud, con 2 sentieri, 4 domus (2 per
## sentiero) e un Nuraghe Monotorre 1 sulla sommita' piu' alta.

const PLAYER_SCENE := preload("res://player/controller/player.tscn")
const MONTE_TORRES := preload("res://worlds/torres/monte_torres.gd")
const ORIZZONTE_TORRES := preload("res://worlds/torres/orizzonte_torres.gd")
const FAUNA := preload("res://worlds/shared/fauna_aree.gd")
const CARICAMENTO := preload("res://worlds/shared/caricamento_mondo.gd")
const AUDIO_ZONE_DIRECTOR := preload("res://worlds/shared/audio_zone_director.gd")
const CICLO_GIORNO_NOTTE := preload("res://worlds/village/ciclo_giorno_notte.gd")
const CIELO_SHADER := preload("res://worlds/village/cielo.gdshader")
const GROUND_DIFF := preload("res://assets/textures/ground/grass_ground_diff_1k.jpg")
const GROUND_NOR := preload("res://assets/textures/ground/grass_ground_nor_gl_1k.jpg")
const GROUND_ROUGH := preload("res://assets/textures/ground/grass_ground_rough_1k.jpg")
const FIUME_SHADER := preload("res://worlds/village/fiume.gdshader")
const AMB_TORRENTE := preload("res://assets/audio/ambience/amb_torrente.ogg")
const ENV_SASSO := preload("res://assets/models/env/Sasso_v01.glb")
const ENV_BOULDER := preload("res://assets/models/env/Boulder_v01.glb")
const ENV_CESPUGLIO := preload("res://assets/models/env/Cespuglio_v01.glb")
const ENV_ARBUSTO := preload("res://assets/models/env/Arbusto_v01.glb")
const ENV_FELCE := preload("res://assets/models/env/Felce_v01.glb")
const ENV_FIORE := preload("res://assets/models/env/Fiore_v01.glb")
const ENV_PINO := preload("res://assets/models/env/Pino_v01.glb")
const ENV_QUERCIA := preload("res://assets/models/env/Quercia_v01.glb")
const ENV_ULIVO := preload("res://assets/models/env/Ulivo_v01.glb")
const ENV_LECCIO := preload("res://assets/models/env/Leccio_v01.glb")
const FONTE_NURAGICA := preload("res://assets/models/env/FonteNuragica.glb")
const FONTE_NURAGICA_SCRIPT := preload("res://worlds/village/fonte_nuragica.gd")
const CAPANNA_VISIBILE := preload("res://worlds/village/lotti/lotto_capanna.gd")
const SANTUANTINE_SCENE := preload("res://assets/models/SantuAntine_v01.glb")
const CAPANNA_SCENE := preload("res://assets/models/Capanna_v01.glb")
const CAPANNA2_SCENE := preload("res://assets/models/Capanna2_v01.glb")
const CAPANNA_RIUNIONI_SCENE := preload("res://assets/models/CapannaRiunioni_v01.glb")
const NURAGHE12_SCENE := preload("res://assets/models/Nuraghe12_v01.glb")
const NURAGHE2_SCENE := preload("res://assets/models/Nuraghe2_v01.glb")
const LOSA_SCENE := preload("res://assets/models/Losa_v01.glb")
const TOMBA_SCENE := preload("res://assets/models/TombaGiganti_v01.glb")
const TOMBA2_SCENE := preload("res://assets/models/TombaGiganti2_v01.glb")
const POZZO_SCENE := preload("res://assets/models/PozzoTempiesu_v01.glb")
const POZZO_SC_SCENE := preload("res://assets/models/PozzoSantaCristina_v01.glb")
const CASA_PASTORE_MONTAGNA := preload("res://worlds/torres/casa_pastore_montagna.gd")
const CASA_PASTORE_RECINTO := preload("res://worlds/village/casa_pastore_fiume.gd")
## Insediamento nella zona libera a nord della montagna.
const INSEDIAMENTO_CENTRO := Vector2(-245.0, -135.0)
const CAPANNA_CAPOTRIBU_POS := Vector3(-245.0, 0.0, -135.0)
const SANTUANTINE_POS_TORRES := Vector3(-340.0, 0.0, -150.0)
## Casa del Pastore stile Monte Pulchiana sul lato nord-ovest della montagna.
const CASA_PASTORE_NORDOVEST_POS := Vector3(-392.0, 0.0, -58.0)
## Casa del Pastore con recinto stile "vicino al fiume" sul lato est.
const CASA_PASTORE_EST_POS := Vector3(-170.0, 0.0, 35.0)
## Nuraghe Monotorre 12 a ovest e Nuraghe Monotorre 2 a est, con 5 capanne ciascuno.
const NURAGHE12_TORRES_POS := Vector3(-455.0, 0.0, -100.0)
const NURAGHE2_TORRES_POS := Vector3(-145.0, 0.0, -50.0)
## Monumenti mancanti (presenti nelle altre aree) nelle zone libere vicino al villaggio.
const NURAGHE_LOSA_TORRES_POS := Vector3(-205.0, 0.0, -95.0)
const TOMBA_TORRES_POS := Vector3(-198.0, 0.0, -180.0)
const TOMBA2_TORRES_POS := Vector3(-292.0, 0.0, -178.0)
const POZZO_SC_TORRES_POS := Vector3(-180.0, 0.0, -118.0)
const POZZO_TEMP_TORRES_POS := Vector3(-260.0, 0.0, -75.0)
const NURAGHE_SCALA_TORRES := 1.30
const FONTI_TERRITORIO := [
	{"nome": "Nord", "pos": Vector3(-292.0, 0.02, -145.0), "rot": 30.0},
	{"nome": "Est", "pos": Vector3(-185.0, 0.02, -10.0), "rot": 120.0},
	{"nome": "Ovest", "pos": Vector3(-450.0, 0.02, 35.0), "rot": 250.0},
]
## Poligono del Giudicato di Torres (stesse coordinate della mappa 2D).
const TERRITORIO_TORRES := [
	Vector2(-525, -125), Vector2(-350, -220), Vector2(-80, -170), Vector2(-75, -162),
	Vector2(-75, 100), Vector2(-146, 100), Vector2(-146, 150), Vector2(-525, 150),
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
## Zone occupate da edifici/fonti (per non piantarci alberi/erba sopra).
var _edifici_zone: Array = []
var _alberi_territorio: Array = []


func _ready() -> void:
	if CARICAMENTO.progressivo():
		await _costruisci_mondo(true)
	else:
		_costruisci_mondo(false)


func _costruisci_mondo(progressivo: bool) -> void:
	var era_visita := GameState.modo_visita
	if era_visita:
		# A Torres la visita guidata non e' ancora attiva: si esplora liberamente.
		GameState.imposta_modo_visita(false)
	GameState.current_area = "torres"
	_rng.seed = 31977
	if progressivo:
		await CARICAMENTO.passo(self, 0.86, "Torres: preparazione del cielo e del suolo...")
	_build_sky()
	_build_ground()
	var orizzonte := ORIZZONTE_TORRES.new() as Node3D
	orizzonte.name = "AmbienteEsteso"
	add_child(orizzonte)
	if progressivo:
		await CARICAMENTO.passo(self, 0.90, "Torres: costruzione della montagna...")
	_monte = MONTE_TORRES.new() as Node3D
	_monte.name = "MonteTorres"
	add_child(_monte)
	if progressivo:
		await CARICAMENTO.passo(self, 0.94, "Torres: insediamento, nuraghi e fonti...")
	_build_insediamento_nord()
	_build_nuraghe_e_capanne()
	_build_fonti()
	_build_case_pastore()
	_build_monumenti_mancanti()
	_build_fiumi_territorio()
	if progressivo:
		await CARICAMENTO.passo(self, 0.96, "Torres: alberi e vegetazione...")
	_build_vegetazione_esterna()
	_build_vegetazione_territorio()
	_build_erba_territorio()
	if progressivo:
		await CARICAMENTO.passo(self, 0.98, "Torres: animali e personaggi...")
	_build_fauna_e_oggetti()
	MissioniAreeMondo.popola_torres(self, _monte)
	_build_pintadere()
	_build_player()
	_crea_direttore_audio("torres")
	var ciclo := CICLO_GIORNO_NOTTE.new() as Node3D
	ciclo.name = "CicloGiornoNotte"
	ciclo.set("posizioni_falo", [])
	ciclo.set("zone_falo", [])
	ciclo.set("indici_sempre_accesi", [])
	ciclo.set("uccelli_centro", Vector3(CENTRO_MONTE.x, 0.0, -45.0))
	add_child(ciclo)
	if progressivo:
		await CARICAMENTO.passo(self, 0.995, "Torres: ultimazione...")
	Ui.call("reset_energia")
	Ui.show_hud()
	if era_visita:
		Ui.show_toast("Torres: visita guidata in preparazione, esplorazione libera")
	else:
		Ui.show_toast("Torres: sali sui due sentieri fino al nuraghe in vetta")
	Ui.update_quest_tracker()
	GameState.save_game()
	AudioManager.set_area("torres")
	AudioManager.set_interno(false)
	if OS.has_feature("web"):
		if progressivo:
			await CARICAMENTO.passo(self, 0.997, "Torres: ottimizzazione per Web...")
		if not GameState.web_graphics_changed.is_connected(_applica_qualita_web):
			GameState.web_graphics_changed.connect(_applica_qualita_web)
		_applica_qualita_web()
	Ui.aggiorna_caricamento(1.0)
	Ui.nascondi_caricamento()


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
	# Torres: bosco umido, prato verde intenso e rigoglioso.
	mat.albedo_color = Color(0.70, 0.94, 0.64)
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
		{"scena": ENV_PINO, "quanti": 74, "smin": 1.0, "smax": 1.9},
		{"scena": ENV_QUERCIA, "quanti": 44, "smin": 0.95, "smax": 1.7},
		{"scena": ENV_ULIVO, "quanti": 14, "smin": 0.9, "smax": 1.5},
		{"scena": ENV_LECCIO, "quanti": 26, "smin": 0.9, "smax": 1.55},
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
	# insediamento nord, Nuraghe Quadrilobato e fonti del territorio: niente alberi addosso
	if p.distance_to(INSEDIAMENTO_CENTRO) < 43.0:
		return true
	if p.distance_to(Vector2(SANTUANTINE_POS_TORRES.x, SANTUANTINE_POS_TORRES.z)) < 39.0:
		return true
	for f_v in FONTI_TERRITORIO:
		var f: Dictionary = f_v
		var fp: Vector3 = f["pos"]
		if p.distance_to(Vector2(fp.x, fp.z)) < 8.0:
			return true
	if p.distance_to(Vector2(CASA_PASTORE_NORDOVEST_POS.x, CASA_PASTORE_NORDOVEST_POS.z)) < 12.0:
		return true
	if p.distance_to(Vector2(CASA_PASTORE_EST_POS.x, CASA_PASTORE_EST_POS.z)) < 19.0:
		return true
	if p.distance_to(Vector2(NURAGHE12_TORRES_POS.x, NURAGHE12_TORRES_POS.z)) < 39.0:
		return true
	if p.distance_to(Vector2(NURAGHE2_TORRES_POS.x, NURAGHE2_TORRES_POS.z)) < 42.0:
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
	_edifici_zone.append({"pos": Vector2(CAPANNA_CAPOTRIBU_POS.x, CAPANNA_CAPOTRIBU_POS.z), "r": 5.2})
	FAUNA.aggiungi_torcia_capanna(cap)
	# Nuraghe Quadrilobato poco piu' a ovest
	_costruisci_santu_antine()
	# 12 capanne attorno alla Capanna del Capotribu': 4 per ciascuna tipologia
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
	# 6 capanne vicino al lato dell'ingresso del Nuraghe Quadrilobato (2 per tipologia)
	var angoli_sa: Array = [95.0, 118.0, 141.0, 164.0, 187.0, 210.0]
	for j in range(6):
		var tp2: Dictionary = tipi[j % 3]
		var ang2 := deg_to_rad(float(angoli_sa[j]))
		var x2 := SANTUANTINE_POS_TORRES.x + cos(ang2) * 30.0
		var z2 := SANTUANTINE_POS_TORRES.z + sin(ang2) * 30.0
		var dir2 := Vector2(SANTUANTINE_POS_TORRES.x - x2, SANTUANTINE_POS_TORRES.z - z2)
		var yaw2 := atan2(dir2.x, dir2.y)
		var nome2 := "CapannaTorres_SantuAntine_%s_%d" % [String(tp2["nome"]), int(j / 3) + 1]
		_costruisci_edificio(nome2, tp2["scena"] as PackedScene, Vector3(x2, 0.0, z2), yaw2, float(tp2["h"]), float(tp2["r"]))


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
	_edifici_zone.append({"pos": Vector2(pos.x, pos.z), "r": raggio})


# ---------------------------------------------------------------- Nuraghe Monotorre 12 (ovest) e Nuraghe Monotorre 2 (est)
func _build_nuraghe_e_capanne() -> void:
	_costruisci_nuraghe_torres("Nuraghe12", NURAGHE12_SCENE, NURAGHE12_TORRES_POS, -42.0, 14.0, 6.8)
	_costruisci_nuraghe_torres("Nuraghe2", NURAGHE2_SCENE, NURAGHE2_TORRES_POS, 180.0, 11.0, 8.0)
	var tipi: Array = [
		{"scena": CAPANNA_SCENE, "nome": "Capanna1", "h": 3.8, "r": 2.3},
		{"scena": CAPANNA2_SCENE, "nome": "Capanna2", "h": 3.5, "r": 2.45},
		{"scena": CAPANNA_RIUNIONI_SCENE, "nome": "Riunioni", "h": 3.6, "r": 3.1},
	]
	# 5 capanne in ordine sparso attorno a ciascun nuraghe, con tipologie miste
	var disposizioni: Array = [
		{"nome": "Nuraghe12", "centro": NURAGHE12_TORRES_POS,
			"angoli": [12.0, 84.0, 149.0, 218.0, 301.0], "raggi": [27.0, 31.0, 25.0, 30.0, 28.0],
			"tipi": [0, 1, 2, 1, 0]},
		{"nome": "Nuraghe2", "centro": NURAGHE2_TORRES_POS,
			"angoli": [37.0, 106.0, 173.0, 247.0, 322.0], "raggi": [29.0, 25.0, 31.0, 27.0, 30.0],
			"tipi": [1, 2, 0, 1, 0]},
	]
	for disp_v in disposizioni:
		var disp: Dictionary = disp_v
		var centro_n: Vector3 = disp["centro"]
		var angoli: Array = disp["angoli"]
		var raggi: Array = disp["raggi"]
		var tipi_idx: Array = disp["tipi"]
		var per_tipo := {0: 0, 1: 0, 2: 0}
		for j in range(5):
			var ti := int(tipi_idx[j])
			per_tipo[ti] = int(per_tipo[ti]) + 1
			var tp: Dictionary = tipi[ti]
			var ang := deg_to_rad(float(angoli[j]))
			var rr := float(raggi[j])
			var x := centro_n.x + cos(ang) * rr
			var z := centro_n.z + sin(ang) * rr
			var dir := Vector2(centro_n.x - x, centro_n.z - z)
			var yaw := atan2(dir.x, dir.y)
			var nome := "CapannaTorres_%s_%s_%d" % [String(disp["nome"]), String(tp["nome"]), int(per_tipo[ti])]
			_costruisci_edificio(nome, tp["scena"] as PackedScene, Vector3(x, 0.0, z), yaw, float(tp["h"]), float(tp["r"]))


func _costruisci_nuraghe_torres(nome: String, scena: PackedScene, pos: Vector3, yaw_deg: float, altezza_base: float, raggio_base: float) -> void:
	var corpo := StaticBody3D.new()
	corpo.name = nome
	corpo.position = pos
	corpo.rotation_degrees.y = yaw_deg
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	add_child(corpo)
	var modello := scena.instantiate() as Node3D
	modello.name = "Modello"
	modello.scale = Vector3.ONE * NURAGHE_SCALA_TORRES
	corpo.add_child(modello)
	var h_tot := altezza_base * NURAGHE_SCALA_TORRES
	var r_tot := raggio_base * NURAGHE_SCALA_TORRES
	var forma := CylinderShape3D.new()
	forma.radius = r_tot
	forma.height = h_tot
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(0.0, h_tot * 0.5, 0.0)
	corpo.add_child(col)
	_edifici_zone.append({"pos": Vector2(pos.x, pos.z), "r": r_tot + 1.2})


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
	_edifici_zone.append({"pos": Vector2(SANTUANTINE_POS_TORRES.x, SANTUANTINE_POS_TORRES.z), "r": 20.5})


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
	_edifici_zone.append({"pos": Vector2(pos.x, pos.z), "r": 3.2})


func _build_fonti() -> void:
	# 2 fonti a metà dei sentieri (sulla montagna)
	var fonti_m: Array = _monte.get("fonti_sentieri") as Array
	for f_v in fonti_m:
		var f: Dictionary = f_v
		var x := float(f["x"])
		var y := float(f["y"])
		var z := float(f["z"])
		var fx := float(f.get("fx", 0.0))
		var fz := float(f.get("fz", 1.0))
		var rot := rad_to_deg(atan2(fx, fz)) if absf(fx) + absf(fz) > 0.001 else 0.0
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


# ---------------------------------------------------------------- case del pastore
func _build_case_pastore() -> void:
	# 1) Casa del Pastore come quella sul Monte Pulchiana: modello, interno
	#    con oggetti raccoglibili, focolare, tessitrice, madre con bambino,
	#    contadino con zappa, fumo dal tetto e 5 pecore nel cortile.
	var casa_m := CASA_PASTORE_MONTAGNA.new() as Node3D
	casa_m.name = "CasaPastore"
	casa_m.position = CASA_PASTORE_NORDOVEST_POS
	casa_m.rotation.y = deg_to_rad(45.0)
	add_child(casa_m)
	_edifici_zone.append({"pos": Vector2(CASA_PASTORE_NORDOVEST_POS.x, CASA_PASTORE_NORDOVEST_POS.z), "r": 9.5})
	# 2) Casa del Pastore con recinto come quella vicino al fiume in Gallura:
	#    casa con interno, recinto con 8 pecore dentro e 5 fuori.
	var casa_e := CASA_PASTORE_RECINTO.new() as Node3D
	casa_e.name = "CasaPastoreRecinto"
	casa_e.position = CASA_PASTORE_EST_POS
	add_child(casa_e)
	_edifici_zone.append({"pos": Vector2(CASA_PASTORE_EST_POS.x, CASA_PASTORE_EST_POS.z), "r": 17.5})


# ---------------------------------------------------------------- vegetazione ed erba del territorio
func _build_monumenti_mancanti() -> void:
	# Integra a Torres i monumenti presenti nelle altre aree: Nuraghe Trilobato,
	# Tomba dei giganti 1 e 2, Pozzo Sacro Cristina e Pozzo Tempiesu, in zone
	# vuote attorno al villaggio/territorio (aggiunti a _edifici_zone per
	# evitare che alberi ed erba li coprano).
	_costruisci_edificio("NuragheLosa", LOSA_SCENE, NURAGHE_LOSA_TORRES_POS, deg_to_rad(25.0), 22.0, 19.0)
	_costruisci_edificio("TombaGiganti", TOMBA_SCENE, TOMBA_TORRES_POS, deg_to_rad(20.0), 4.5, 8.6)
	_costruisci_edificio("TombaGiganti2", TOMBA2_SCENE, TOMBA2_TORRES_POS, deg_to_rad(-30.0), 4.5, 8.5)
	_costruisci_edificio("PozzoSantaCristina", POZZO_SC_SCENE, POZZO_SC_TORRES_POS, deg_to_rad(60.0), 5.85, 5.2)
	_costruisci_edificio("PozzoSuTempiesu", POZZO_SCENE, POZZO_TEMP_TORRES_POS, deg_to_rad(-20.0), 5.85, 5.2)


func _dentro_territorio_torres(x: float, z: float) -> bool:
	var dentro := false
	var n := TERRITORIO_TORRES.size()
	var j := n - 1
	for i in range(n):
		var pi: Vector2 = TERRITORIO_TORRES[i]
		var pj: Vector2 = TERRITORIO_TORRES[j]
		if ((pi.y > z) != (pj.y > z)) and (x < (pj.x - pi.x) * (z - pi.y) / (pj.y - pi.y) + pi.x):
			dentro = not dentro
		j = i
	return dentro


func _punto_occupato_edifici(x: float, z: float, margine: float) -> bool:
	var p := Vector2(x, z)
	for e_v in _edifici_zone:
		var e: Dictionary = e_v
		var ep: Vector2 = e["pos"]
		if p.distance_to(ep) < float(e["r"]) + margine:
			return true
	return false


func _zone_vegetazione() -> Array:
	return [
		{"c": INSEDIAMENTO_CENTRO, "r0": 38.0, "r1": 78.0},
		{"c": Vector2(SANTUANTINE_POS_TORRES.x, SANTUANTINE_POS_TORRES.z), "r0": 39.0, "r1": 78.0},
		{"c": Vector2(-185.0, -10.0), "r0": 8.0, "r1": 37.0},
		{"c": Vector2(-450.0, 35.0), "r0": 8.0, "r1": 37.0},
		{"c": Vector2(-300.0, 138.0), "r0": 4.0, "r1": 38.0},
	]


func _posizione_vegetazione(rng: RandomNumberGenerator, zones: Array, margine: float, dist_alberi: float) -> Vector2:
	var ths = _monte.get("trailheads") as Array
	for intento in range(60):
		var zz: Dictionary = zones[rng.randi_range(0, zones.size() - 1)]
		var c: Vector2 = zz["c"]
		var ang := rng.randf_range(0.0, TAU)
		var r := rng.randf_range(float(zz["r0"]), float(zz["r1"]))
		var x := c.x + cos(ang) * r
		var z := c.y + sin(ang) * r
		var p := Vector2(x, z)
		if absf(x) > GROUND_HALF - 20.0 or absf(z) > GROUND_HALF - 20.0:
			continue
		if p.distance_to(CENTRO_MONTE) < RAGGIO_MONTE + 5.5:
			continue
		var vicino_spawn := p.distance_to(Vector2(PLAYER_START.x, PLAYER_START.z))
		if not _dentro_territorio_torres(x, z) and vicino_spawn > 24.0:
			continue
		if _punto_occupato_edifici(x, z, margine):
			continue
		if vicino_spawn < 7.0:
			continue
		var vicino_th := false
		for th_v in ths:
			var th: Vector2 = th_v
			if p.distance_to(th) < 7.0:
				vicino_th = true
				break
		if vicino_th:
			continue
		if dist_alberi > 0.0:
			var troppo := false
			for a_v in _alberi_territorio:
				var ap: Vector2 = a_v
				if p.distance_to(ap) < dist_alberi:
					troppo = true
					break
			if troppo:
				continue
		return p
	return Vector2.INF


func _build_vegetazione_territorio() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 44102
	var zones := _zone_vegetazione()
	# Torres: bosco fitto e rigoglioso (molti piu' alberi delle altre aree).
	var tipi_albero: Array = [
		{"scena": ENV_PINO, "quanti": 100, "smin": 1.0, "smax": 1.95},
		{"scena": ENV_QUERCIA, "quanti": 62, "smin": 0.95, "smax": 1.75},
		{"scena": ENV_ULIVO, "quanti": 20, "smin": 0.9, "smax": 1.45},
		{"scena": ENV_LECCIO, "quanti": 46, "smin": 0.9, "smax": 1.55},
	]
	var idx_alb := 0
	for t_v in tipi_albero:
		var t: Dictionary = t_v
		var scena: PackedScene = t["scena"]
		var quanti := int(t["quanti"])
		var posati := 0
		var tentativi := 0
		while posati < quanti and tentativi < quanti * 20:
			tentativi += 1
			var p := _posizione_vegetazione(rng, zones, 2.2, 4.2)
			if p == Vector2.INF:
				continue
			var n := scena.instantiate() as Node3D
			idx_alb += 1
			n.name = "Albero_%d" % idx_alb
			n.position = Vector3(p.x, 0.0, p.y)
			n.scale = Vector3.ONE * rng.randf_range(float(t["smin"]), float(t["smax"]))
			n.rotation.y = rng.randf_range(0.0, TAU)
			add_child(n)
			_prepara_billboard(n)
			_alberi_territorio.append(p)
			posati += 1
	var tipi_sotto: Array = [
		{"scena": ENV_CESPUGLIO, "quanti": 155, "smin": 0.9, "smax": 1.65},
		{"scena": ENV_ARBUSTO, "quanti": 135, "smin": 0.9, "smax": 1.55},
		{"scena": ENV_FELCE, "quanti": 160, "smin": 0.95, "smax": 1.6},
		{"scena": ENV_FIORE, "quanti": 85, "smin": 0.85, "smax": 1.4},
	]
	var idx_sotto := 0
	for t_v in tipi_sotto:
		var t: Dictionary = t_v
		var scena: PackedScene = t["scena"]
		var quanti := int(t["quanti"])
		var posati := 0
		var tentativi := 0
		while posati < quanti and tentativi < quanti * 20:
			tentativi += 1
			var p := _posizione_vegetazione(rng, zones, 0.8, 0.0)
			if p == Vector2.INF:
				continue
			var n := scena.instantiate() as Node3D
			idx_sotto += 1
			n.name = "Sottobosco_%d" % idx_sotto
			n.position = Vector3(p.x, -0.02, p.y)
			n.scale = Vector3.ONE * rng.randf_range(float(t["smin"]), float(t["smax"]))
			n.rotation.y = rng.randf_range(0.0, TAU)
			add_child(n)
			posati += 1


func _zone_erba() -> Array:
	return [
		{"c": INSEDIAMENTO_CENTRO, "r0": 0.0, "r1": 62.0},
		{"c": Vector2(SANTUANTINE_POS_TORRES.x, SANTUANTINE_POS_TORRES.z), "r0": 0.0, "r1": 66.0},
		{"c": Vector2(-185.0, -10.0), "r0": 0.0, "r1": 36.0},
		{"c": Vector2(-450.0, 35.0), "r0": 0.0, "r1": 36.0},
		{"c": Vector2(-300.0, 152.0), "r0": 0.0, "r1": 46.0},
		{"c": CENTRO_MONTE, "r0": 108.0, "r1": 132.0},
	]


func _posizione_erba(rng: RandomNumberGenerator, zones: Array) -> Vector2:
	for intento in range(45):
		var zz: Dictionary = zones[rng.randi_range(0, zones.size() - 1)]
		var c: Vector2 = zz["c"]
		var ang := rng.randf_range(0.0, TAU)
		var r := rng.randf_range(float(zz["r0"]), float(zz["r1"]))
		var x := c.x + cos(ang) * r
		var z := c.y + sin(ang) * r
		var p := Vector2(x, z)
		if absf(x) > GROUND_HALF - 20.0 or absf(z) > GROUND_HALF - 20.0:
			continue
		if p.distance_to(CENTRO_MONTE) < RAGGIO_MONTE + 1.5:
			continue
		var vicino_spawn := p.distance_to(Vector2(PLAYER_START.x, PLAYER_START.z))
		if not _dentro_territorio_torres(x, z) and vicino_spawn > 24.0:
			continue
		if _punto_occupato_edifici(x, z, 0.45):
			continue
		if vicino_spawn < 1.2:
			continue
		return p
	return Vector2.INF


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


func _crea_erba_territorio(nome: String, mesh: ArrayMesh, quanti: int, rng: RandomNumberGenerator, scala_min: float, scala_max: float, mat: StandardMaterial3D) -> void:
	if OS.has_feature("web") and GameState.web_performance_attiva():
		var fatt := 0.18 if GameState.es_ultra_compatibile() else 0.35
		quanti = maxi(0, int(round(float(quanti) * fatt)))
	var zones := _zone_erba()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var posizioni: Array[Transform3D] = []
	var colori: Array[Color] = []
	var tentativi := 0
	while posizioni.size() < quanti and tentativi < quanti * 12:
		tentativi += 1
		var p := _posizione_erba(rng, zones)
		if p == Vector2.INF:
			continue
		var s := rng.randf_range(scala_min, scala_max)
		var b := Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * s)
		posizioni.append(Transform3D(b, Vector3(p.x, 0.0, p.y)))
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


func _build_erba_territorio() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 55107
	var mat_erba := StandardMaterial3D.new()
	mat_erba.vertex_color_use_as_albedo = true
	mat_erba.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_erba.roughness = 1.0
	mat_erba.normal_enabled = false
	# Torres: tantissima erba alta verde brillante (bosco umido).
	var mesh_bassa := _mesh_ciuffo_erba(13, 0.30, 0.62, 0.020, 0.036, Color(0.10, 0.34, 0.08), Color(0.36, 0.80, 0.22))
	var mesh_alta := _mesh_ciuffo_erba(17, 0.72, 1.42, 0.022, 0.040, Color(0.10, 0.34, 0.07), Color(0.50, 0.86, 0.24))
	var mesh_dorata := _mesh_ciuffo_erba(14, 0.60, 1.15, 0.022, 0.038, Color(0.24, 0.38, 0.10), Color(0.68, 0.84, 0.30))
	var mesh_secca := _mesh_ciuffo_erba(12, 0.40, 0.80, 0.020, 0.034, Color(0.32, 0.36, 0.14), Color(0.70, 0.72, 0.34))
	_crea_erba_territorio("ErbaBassaTerritorio", mesh_bassa, 4200, rng, 0.8, 1.85, mat_erba)
	if not (OS.has_feature("web") and GameState.web_performance_attiva()):
		_crea_erba_territorio("ErbaAltaTerritorio", mesh_alta, 3200, rng, 0.8, 1.6, mat_erba)
		_crea_erba_territorio("ErbaDorataTerritorio", mesh_dorata, 1500, rng, 0.8, 1.5, mat_erba)
		_crea_erba_territorio("ErbaSeccaTerritorio", mesh_secca, 500, rng, 0.75, 1.35, mat_erba)


# ---------------------------------------------------------------- fauna e oggetti (come in Gallura)
func _build_fauna_e_oggetti() -> void:
	# Animali lungo il sentiero: 5 cinghiali, 2 mufloni, 2 cervi.
	FAUNA.popola_montagna(_monte, "Torres")
	# Cinghiale aggressivo vicino alla seconda domus (fate): tocca e toglie il 5%.
	FAUNA.aggiungi_cinghiale_domus_fate(_monte)
	# Bastone raccoglibile davanti alla prima domus (inizio).
	FAUNA.aggiungi_bastone_prima_domus(_monte)


# ---------------------------------------------------------------- player
# ---------------------------------------------------------------- fiumi del territorio
func _fiume_territorio_pts(ctrl: Array, passi: int) -> Array:
	var out: Array = []
	for i in range(ctrl.size() - 1):
		var p0: Vector2 = ctrl[max(i - 1, 0)]
		var p1: Vector2 = ctrl[i]
		var p2: Vector2 = ctrl[i + 1]
		var p3: Vector2 = ctrl[min(i + 2, ctrl.size() - 1)]
		for k in range(passi):
			var t := float(k) / float(passi)
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.append(ctrl[ctrl.size() - 1])
	return out


func _fiume_territorio_mesh(pts: Array, larghezza: float, y: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var have_prev := false
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var prev_v := 0.0
	var dist := 0.0
	for i in range(pts.size()):
		var p: Vector2 = pts[i] as Vector2
		var t: Vector2
		if i == 0:
			t = (pts[1] as Vector2) - p
		elif i == pts.size() - 1:
			t = p - (pts[i - 1] as Vector2)
		else:
			t = (pts[i + 1] as Vector2) - (pts[i - 1] as Vector2)
		if t.length() < 0.0001:
			t = Vector2(1.0, 0.0)
		t = t.normalized()
		var nrm := Vector2(-t.y, t.x)
		if i > 0:
			dist += p.distance_to(pts[i - 1] as Vector2)
		var hw := larghezza * 0.5
		var l := Vector3(p.x + nrm.x * hw, y, p.y + nrm.y * hw)
		var r := Vector3(p.x - nrm.x * hw, y, p.y - nrm.y * hw)
		var v := dist / 4.0
		if have_prev:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.0, prev_v))
			st.add_vertex(prev_l)
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(1.0, prev_v))
			st.add_vertex(prev_r)
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(1.0, v))
			st.add_vertex(r)
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.0, prev_v))
			st.add_vertex(prev_l)
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(1.0, v))
			st.add_vertex(r)
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.0, v))
			st.add_vertex(l)
		prev_l = l
		prev_r = r
		prev_v = v
		have_prev = true
	return st.commit()


func _fiume_territorio_ponticello(root: Node3D, pos: Vector2, yaw: float, lunghezza: float) -> void:
	var ponte := Node3D.new()
	ponte.name = "Ponticello"
	ponte.position = Vector3(pos.x, 0.06, pos.y)
	ponte.rotation.y = yaw
	root.add_child(ponte)
	var legno := StandardMaterial3D.new()
	legno.albedo_color = Color(0.38, 0.25, 0.14)
	legno.roughness = 0.95
	var n_assi := 7
	for i in range(n_assi):
		var asse := MeshInstance3D.new()
		asse.name = "Asse%d" % i
		var bm := BoxMesh.new()
		bm.size = Vector3(0.30, 0.10, 1.85)
		asse.mesh = bm
		asse.material_override = legno
		var fx := (float(i) / float(n_assi - 1) - 0.5) * (lunghezza - 0.34)
		asse.position = Vector3(fx, 0.05, 0.0)
		ponte.add_child(asse)
	for lato in [-1.0, 1.0]:
		var trave := MeshInstance3D.new()
		trave.name = "Trave"
		var tb := BoxMesh.new()
		tb.size = Vector3(lunghezza, 0.12, 0.14)
		trave.mesh = tb
		trave.material_override = legno
		trave.position = Vector3(0.0, 0.09, lato * 0.92)
		ponte.add_child(trave)


func _fiume_territorio_suono(nome: String, pos: Vector3) -> void:
	var p := AudioStreamPlayer3D.new()
	p.name = nome
	p.position = pos
	var st := AMB_TORRENTE.duplicate() as AudioStream
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	p.stream = st
	p.volume_db = -15.0
	p.unit_size = 9.0
	p.max_distance = 55.0
	p.autoplay = true
	p.bus = "Ambience"
	add_child(p)


func _costruisci_fiume_territorio(nome: String, ctrl: Array, larghezza: float, ponti_frac: Array = []) -> void:
	var pts := _fiume_territorio_pts(ctrl, 8)
	var root := Node3D.new()
	root.name = nome
	add_child(root)
	var sponde := MeshInstance3D.new()
	sponde.name = "Sponde"
	sponde.mesh = _fiume_territorio_mesh(pts, larghezza + 2.4, 0.026)
	var mat_terra := StandardMaterial3D.new()
	mat_terra.albedo_color = Color(0.34, 0.28, 0.21)
	mat_terra.roughness = 1.0
	sponde.material_override = mat_terra
	sponde.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(sponde)
	var acqua := MeshInstance3D.new()
	acqua.name = "Acqua"
	acqua.mesh = _fiume_territorio_mesh(pts, larghezza, 0.045)
	var mat_acqua := ShaderMaterial.new()
	mat_acqua.shader = FIUME_SHADER
	acqua.material_override = mat_acqua
	acqua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(acqua)
	# Esclude alberi, erba e pintadere dal letto del fiume.
	for i in range(0, pts.size(), 4):
		var p_e: Vector2 = pts[i] as Vector2
		_edifici_zone.append({"pos": p_e, "r": larghezza * 0.5 + 1.8})
	var mid: Vector2 = pts[int(pts.size() / 2)] as Vector2
	_fiume_territorio_suono("Suono" + nome, Vector3(mid.x, 0.6, mid.y))
	for f_v in ponti_frac:
		var idx := clampi(int(round(float(f_v) * float(pts.size() - 1))), 1, pts.size() - 2)
		var p_b: Vector2 = pts[idx] as Vector2
		var t_b := ((pts[idx + 1] as Vector2) - (pts[idx - 1] as Vector2)).normalized()
		var n_b := Vector2(-t_b.y, t_b.x)
		var yaw_b := atan2(-n_b.y, n_b.x)
		_fiume_territorio_ponticello(root, p_b, yaw_b, larghezza + 2.6)


func _build_fiumi_territorio() -> void:
	# Due ruscelli nel territorio di Torres: uno lungo il bordo ovest, uno a
	# sud dell'insediamento, con ponticelli di legno e suono dell'acqua.
	var ovest: Array = [
		Vector2(-512.0, 140.0), Vector2(-498.0, 100.0), Vector2(-488.0, 55.0),
		Vector2(-500.0, 15.0), Vector2(-512.0, -30.0), Vector2(-512.0, -85.0),
	]
	_costruisci_fiume_territorio("FiumeTorres1", ovest, 4.6, [0.35, 0.72])
	var sud: Array = [
		Vector2(-470.0, -145.0), Vector2(-425.0, -168.0), Vector2(-380.0, -182.0),
		Vector2(-340.0, -180.0), Vector2(-300.0, -168.0),
	]
	_costruisci_fiume_territorio("FiumeTorres2", sud, 4.2, [0.42, 0.78])


func _build_pintadere() -> void:
	# Pintadere collezionabili: 17 vicino ai punti principali + 200 sparse in
	# tutto il territorio di Torres (fuori dalla montagna e dagli edifici).
	var punti: Array = []
	punti.append_array(PintadereMondo.punti_anello(INSEDIAMENTO_CENTRO, 42.0, 8, 0.3, 0.05))
	punti.append_array(PintadereMondo.punti_anello(Vector2(SANTUANTINE_POS_TORRES.x, SANTUANTINE_POS_TORRES.z), 40.0, 3, 0.9, 0.05))
	punti.append_array(PintadereMondo.punti_anello(Vector2(NURAGHE12_TORRES_POS.x, NURAGHE12_TORRES_POS.z), 39.0, 3, 1.2, 0.05))
	punti.append_array(PintadereMondo.punti_anello(Vector2(NURAGHE2_TORRES_POS.x, NURAGHE2_TORRES_POS.z), 39.0, 3, 0.6, 0.05))
	punti.append_array(PintadereMondo.punti_sparsi(77119, 200, Rect2(-525.0, -220.0, 450.0, 370.0), Callable(self, "_pintadera_valida"), 0.05, 4.0))
	punti.append_array(PintadereMondo.punti_sparsi(77219, 100, Rect2(-525.0, -220.0, 450.0, 370.0), Callable(self, "_pintadera_valida"), 0.05, 4.0))
	PintadereMondo.popola_esterno(self, "torres", punti)


func _pintadera_valida(x: float, z: float) -> bool:
	if not _dentro_territorio_torres(x, z):
		return false
	if Vector2(x, z).distance_to(CENTRO_MONTE) < RAGGIO_MONTE * 1.18 + 8.0:
		return false
	if _punto_occupato_edifici(x, z, 2.0):
		return false
	return Vector2(x - PLAYER_START.x, z - PLAYER_START.z).length() > 3.0


func _crea_direttore_audio(id_area: String) -> void:
	var d := AUDIO_ZONE_DIRECTOR.new() as Node
	d.name = "AudioZoneDirector"
	d.set("area", id_area)
	add_child(d)
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl != null:
		d.call("aggiorna", pl.global_position)
	if get_node_or_null("Pioggia") == null:
		var pioggia := Pioggia.new() as Node3D
		pioggia.name = "Pioggia"
		add_child(pioggia)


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
	for nome in ["ErbaAltaTerritorio", "ErbaDorataTerritorio", "ErbaSeccaTerritorio"]:
		var nt := get_node_or_null(nome) as Node3D
		if nt != null:
			nt.visible = not perf
	if _monte != null:
		for nome in ["ErbaAltaTorres", "ErbaDorataTorres", "FioriRossiTorres", "FioriRosaTorres"]:
			var n := _monte.get_node_or_null(nome) as Node3D
			if n != null:
				n.visible = not perf
