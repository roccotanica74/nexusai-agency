extends Node3D

## Area del Giudicato di Arborea: due grandi montagne ai lati opposti (ovest
## ed est), ciascuna con 2 sentieri, 4 domus e un Nuraghe Monotorre 1 in vetta,
## piu' l'insediamento con Capanna del Capotribu', Nuraghe Quadrilobato, capanne,
## fonti, case del pastore, nuraghi 12 e 2, vegetazione, erba, uccelli e
## orizzonte montuoso.

const PLAYER_SCENE := preload("res://player/controller/player.tscn")
const MONTE_ARBOREA := preload("res://worlds/arborea/monte_arborea.gd")
const ORIZZONTE_ARBOREA := preload("res://worlds/arborea/orizzonte_arborea.gd")
const FAUNA := preload("res://worlds/shared/fauna_aree.gd")
const CARICAMENTO := preload("res://worlds/shared/caricamento_mondo.gd")
const AUDIO_ZONE_DIRECTOR := preload("res://worlds/shared/audio_zone_director.gd")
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
const DOMUS_NURAGICA := preload("res://assets/models/domus/DomusNuragica.glb")
const DOMUS_FATE := preload("res://assets/models/domus/DomusDelleFate.glb")
const DOMUS_NECROPOLI := preload("res://assets/models/domus/DomusNecropoli.glb")
const CASA_PASTORE_MONTAGNA := preload("res://worlds/arborea/casa_pastore_montagna.gd")
const CASA_PASTORE_RECINTO := preload("res://worlds/village/casa_pastore_fiume.gd")
## Due grandi montagne ai lati opposti del Giudicato di Arborea.
const MONTAGNA_OVEST_CENTRO := Vector2(-432.0, 270.0)
const MONTAGNA_OVEST_RAGGIO := 84.0
const MONTAGNA_OVEST_ALTEZZA := 90.0
const MONTAGNA_EST_CENTRO := Vector2(-160.0, 308.0)
const MONTAGNA_EST_RAGGIO := 76.0
const MONTAGNA_EST_ALTEZZA := 82.0
## Insediamento nella fascia nord del territorio.
const INSEDIAMENTO_CENTRO := Vector2(-260.0, 190.0)
const CAPANNA_CAPOTRIBU_POS := Vector3(-260.0, 0.0, 190.0)
const SANTUANTINE_POS_ARBOREA := Vector3(-335.0, 0.0, 195.0)
## Casa del Pastore stile Monte Pulchiana sul lato ovest/nord-ovest.
const CASA_PASTORE_NORDOVEST_POS := Vector3(-490.0, 0.0, 180.0)
## Casa del Pastore con recinto stile "vicino al fiume" sul lato est/nord-est.
const CASA_PASTORE_EST_POS := Vector3(-95.0, 0.0, 185.0)
## Nuraghe Monotorre 12 (sud) e Nuraghe Monotorre 2 (zona nord), con 5 capanne ciascuno.
const NURAGHE12_POS_ARBOREA := Vector3(-385.0, 0.0, 410.0)
const NURAGHE2_POS_ARBOREA := Vector3(-190.0, 0.0, 190.0)
## Monumenti mancanti (presenti nelle altre aree) nelle zone libere vicino al villaggio.
const NURAGHE_LOSA_ARBOREA_POS := Vector3(-380.0, 0.0, 158.0)
const TOMBA_ARBOREA_POS := Vector3(-235.0, 0.0, 240.0)
const TOMBA2_ARBOREA_POS := Vector3(-290.0, 0.0, 255.0)
const POZZO_SC_ARBOREA_POS := Vector3(-255.0, 0.0, 295.0)
const POZZO_TEMP_ARBOREA_POS := Vector3(-310.0, 0.0, 235.0)
const NURAGHE_SCALA_ARBOREA := 1.30
const FONTI_TERRITORIO := [
	{"nome": "Nord", "pos": Vector3(-298.0, 0.02, 168.0), "rot": 30.0},
	{"nome": "Centro", "pos": Vector3(-300.0, 0.02, 300.0), "rot": 120.0},
	{"nome": "Sud", "pos": Vector3(-380.0, 0.02, 360.0), "rot": 250.0},
]
## Poligono del Giudicato di Arborea (stesse coordinate della mappa 2D).
const TERRITORIO_ARBOREA := [
	Vector2(-525, 150), Vector2(-146, 150), Vector2(-75, 150), Vector2(-75, 190),
	Vector2(-25, 216), Vector2(-60, 360), Vector2(-200, 490), Vector2(-410, 450),
	Vector2(-525, 310),
]
const GROUND_HALF := 2000.0
const PLAYER_START := Vector3(-290.0, 0.4, 405.0)
const PLAYER_YAW := 0.0

var _player: Node3D
var _monte_o: Node3D
var _monte_e: Node3D
var _monti: Array = []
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
		# Ad Arborea la visita guidata non e' ancora attiva: esplorazione libera.
		GameState.imposta_modo_visita(false)
	GameState.current_area = "arborea"
	_rng.seed = 62731
	if progressivo:
		await CARICAMENTO.passo(self, 0.86, "Arborea: preparazione del cielo e del suolo...")
	_build_sky()
	_build_ground()
	var orizzonte := ORIZZONTE_ARBOREA.new() as Node3D
	orizzonte.name = "AmbienteEsteso"
	add_child(orizzonte)
	if progressivo:
		await CARICAMENTO.passo(self, 0.90, "Arborea: costruzione delle due montagne...")
	_build_due_montagne()
	if progressivo:
		await CARICAMENTO.passo(self, 0.94, "Arborea: insediamento, nuraghi e fonti...")
	_build_insediamento_nord()
	_build_nuraghe_e_capanne()
	_build_fonti()
	_build_case_pastore()
	_build_monumenti_mancanti()
	if progressivo:
		await CARICAMENTO.passo(self, 0.96, "Arborea: alberi e vegetazione...")
	_build_vegetazione_territorio()
	_build_erba_territorio()
	if progressivo:
		await CARICAMENTO.passo(self, 0.98, "Arborea: animali e personaggi...")
	_build_fauna_e_oggetti()
	MissioniAreeMondo.popola_arborea(self, _monte_o, _monte_e)
	_build_pintadere()
	_build_player()
	_crea_direttore_audio("arborea")
	var ciclo := CICLO_GIORNO_NOTTE.new() as Node3D
	ciclo.name = "CicloGiornoNotte"
	ciclo.set("posizioni_falo", [])
	ciclo.set("zone_falo", [])
	ciclo.set("indici_sempre_accesi", [])
	ciclo.set("uccelli_centro", Vector3(-280.0, 0.0, 310.0))
	add_child(ciclo)
	if progressivo:
		await CARICAMENTO.passo(self, 0.995, "Arborea: ultimazione...")
	Ui.call("reset_energia")
	Ui.show_hud()
	if era_visita:
		Ui.show_toast("Arborea: visita guidata in preparazione, esplorazione libera")
	else:
		Ui.show_toast("Arborea: sali sui sentieri delle due montagne fino ai nuraghi in vetta")
	Ui.update_quest_tracker()
	GameState.save_game()
	AudioManager.set_area("arborea")
	AudioManager.set_interno(false)
	if OS.has_feature("web"):
		if progressivo:
			await CARICAMENTO.passo(self, 0.997, "Arborea: ottimizzazione per Web...")
		if not GameState.web_graphics_changed.is_connected(_applica_qualita_web):
			GameState.web_graphics_changed.connect(_applica_qualita_web)
		_applica_qualita_web()
	Ui.aggiorna_caricamento(1.0)
	Ui.nascondi_caricamento()


func _build_due_montagne() -> void:
	var def_ovest := [
		{"sentiero": 0, "t": 0.23, "tipo": "inizio", "nome": "DomusArboreaOvest1", "modello": DOMUS_NURAGICA,
			"dim": Vector3(8.086, 4.2, 1.966), "zona": 5.3, "tappo": true, "masso_retro": true},
		{"sentiero": 0, "t": 0.54, "tipo": "fate", "nome": "DomusArboreaOvest2", "modello": DOMUS_FATE,
			"dim": Vector3(8.577, 2.5, 3.825), "zona": 5.8, "tappo": false, "masso_retro": false},
		{"sentiero": 1, "t": 0.27, "tipo": "necropoli", "nome": "DomusArboreaOvest3", "modello": DOMUS_NECROPOLI,
			"dim": Vector3(8.327, 3.0, 8.563), "zona": 6.6, "tappo": false, "masso_retro": false},
		{"sentiero": 1, "t": 0.58, "tipo": "nuragica", "nome": "DomusArboreaOvest4", "modello": DOMUS_NURAGICA,
			"dim": Vector3(8.086, 4.2, 1.966), "zona": 5.8, "tappo": true, "masso_retro": true},
	]
	var def_est := [
		{"sentiero": 0, "t": 0.20, "tipo": "fate", "nome": "DomusArboreaEst1", "modello": DOMUS_FATE,
			"dim": Vector3(8.577, 2.5, 3.825), "zona": 5.8, "tappo": false, "masso_retro": false},
		{"sentiero": 0, "t": 0.36, "tipo": "inizio", "nome": "DomusArboreaEst2", "modello": DOMUS_NURAGICA,
			"dim": Vector3(8.086, 4.2, 1.966), "zona": 5.3, "tappo": true, "masso_retro": true},
		{"sentiero": 1, "t": 0.31, "tipo": "nuragica", "nome": "DomusArboreaEst3", "modello": DOMUS_NURAGICA,
			"dim": Vector3(8.086, 4.2, 1.966), "zona": 5.8, "tappo": true, "masso_retro": true},
		{"sentiero": 1, "t": 0.61, "tipo": "necropoli", "nome": "DomusArboreaEst4", "modello": DOMUS_NECROPOLI,
			"dim": Vector3(8.327, 3.0, 8.563), "zona": 6.6, "tappo": false, "masso_retro": false},
	]
	_monte_o = MONTE_ARBOREA.new() as Node3D
	_monte_o.name = "MonteArboreaOvest"
	_monte_o.set("centro", MONTAGNA_OVEST_CENTRO)
	_monte_o.set("raggio", MONTAGNA_OVEST_RAGGIO)
	_monte_o.set("altezza", MONTAGNA_OVEST_ALTEZZA)
	_monte_o.set("seme", 80311)
	_monte_o.set("forma_pendio", 1.18)
	_monte_o.set("rumore_amp", 3.6)
	_monte_o.set("cresta_amp", 0.09)
	_monte_o.set("nome_nuraghe", "NuragheArboreaOvest")
	_monte_o.set("yaw_nuraghe", PI * 0.5)
	_monte_o.set("sentieri_def", [
		{"id": "est_sud", "nome": "Sentiero Sud-Est", "ang_start": 1.25, "giri": -1.0},
		{"id": "est_nord", "nome": "Sentiero Nord-Est", "ang_start": 1.75, "giri": 1.0},
	])
	_monte_o.set("domus_defs", def_ovest)
	add_child(_monte_o)
	_monti.append(_monte_o)
	_monte_e = MONTE_ARBOREA.new() as Node3D
	_monte_e.name = "MonteArboreaEst"
	_monte_e.set("centro", MONTAGNA_EST_CENTRO)
	_monte_e.set("raggio", MONTAGNA_EST_RAGGIO)
	_monte_e.set("altezza", MONTAGNA_EST_ALTEZZA)
	_monte_e.set("seme", 90417)
	_monte_e.set("forma_pendio", 1.27)
	_monte_e.set("rumore_amp", 3.2)
	_monte_e.set("cresta_amp", 0.06)
	_monte_e.set("nome_nuraghe", "NuragheArboreaEst")
	_monte_e.set("yaw_nuraghe", -PI * 0.5)
	_monte_e.set("sentieri_def", [
		{"id": "ovest_sud", "nome": "Sentiero Sud-Ovest", "ang_start": -1.25, "giri": 1.0},
		{"id": "ovest_nord", "nome": "Sentiero Nord-Ovest", "ang_start": -1.75, "giri": -1.0},
	])
	_monte_e.set("domus_defs", def_est)
	add_child(_monte_e)
	_monti.append(_monte_e)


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
	# Arborea: altopiano d'autunno, prati verde-oro caldi.
	mat.albedo_color = Color(0.96, 0.89, 0.66)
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
		var ang := TAU * float(i) / 12.0 + 0.31
		var x := INSEDIAMENTO_CENTRO.x + cos(ang) * 31.0
		var z := INSEDIAMENTO_CENTRO.y + sin(ang) * 31.0
		var dir := INSEDIAMENTO_CENTRO - Vector2(x, z)
		var yaw := atan2(dir.x, dir.y)
		var nome := "CapannaArborea_%s_%d" % [String(tp["nome"]), int(i / 3) + 1]
		_costruisci_edificio(nome, tp["scena"] as PackedScene, Vector3(x, 0.0, z), yaw, float(tp["h"]), float(tp["r"]))
	# 6 capanne vicino al lato dell'ingresso del Nuraghe Quadrilobato (2 per tipologia)
	var angoli_sa: Array = [10.0, 67.0, 124.0, 181.0, 238.0, 295.0]
	var raggi_sa: Array = [29.0, 30.0, 28.0, 30.0, 29.0, 27.0]
	for j in range(6):
		var tp2: Dictionary = tipi[j % 3]
		var ang2 := deg_to_rad(float(angoli_sa[j]))
		var rr2 := float(raggi_sa[j])
		var x2 := SANTUANTINE_POS_ARBOREA.x + cos(ang2) * rr2
		var z2 := SANTUANTINE_POS_ARBOREA.z + sin(ang2) * rr2
		var dir2 := Vector2(SANTUANTINE_POS_ARBOREA.x - x2, SANTUANTINE_POS_ARBOREA.z - z2)
		var yaw2 := atan2(dir2.x, dir2.y)
		var nome2 := "CapannaArborea_SantuAntine_%s_%d" % [String(tp2["nome"]), int(j / 3) + 1]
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


# ---------------------------------------------------------------- Nuraghe Monotorre 12 (sud) e Nuraghe Monotorre 2 (nord)
func _build_nuraghe_e_capanne() -> void:
	_costruisci_nuraghe_area("Nuraghe12", NURAGHE12_SCENE, NURAGHE12_POS_ARBOREA, -42.0, 14.0, 6.8)
	_costruisci_nuraghe_area("Nuraghe2", NURAGHE2_SCENE, NURAGHE2_POS_ARBOREA, 180.0, 11.0, 8.0)
	var tipi: Array = [
		{"scena": CAPANNA_SCENE, "nome": "Capanna1", "h": 3.8, "r": 2.3},
		{"scena": CAPANNA2_SCENE, "nome": "Capanna2", "h": 3.5, "r": 2.45},
		{"scena": CAPANNA_RIUNIONI_SCENE, "nome": "Riunioni", "h": 3.6, "r": 3.1},
	]
	# 5 capanne in ordine sparso attorno a ciascun nuraghe, con tipologie miste
	var disposizioni: Array = [
		{"nome": "Nuraghe12", "centro": NURAGHE12_POS_ARBOREA,
			"angoli": [8.0, 78.0, 146.0, 214.0, 298.0], "raggi": [27.0, 31.0, 25.0, 30.0, 28.0],
			"tipi": [0, 1, 2, 1, 0]},
		{"nome": "Nuraghe2", "centro": NURAGHE2_POS_ARBOREA,
			"angoli": [10.0, 78.0, 148.0, 218.0, 292.0], "raggi": [26.0, 29.0, 25.0, 28.0, 27.0],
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
			var nome := "CapannaArborea_%s_%s_%d" % [String(disp["nome"]), String(tp["nome"]), int(per_tipo[ti])]
			_costruisci_edificio(nome, tp["scena"] as PackedScene, Vector3(x, 0.0, z), yaw, float(tp["h"]), float(tp["r"]))


func _costruisci_nuraghe_area(nome: String, scena: PackedScene, pos: Vector3, yaw_deg: float, altezza_base: float, raggio_base: float) -> void:
	var corpo := StaticBody3D.new()
	corpo.name = nome
	corpo.position = pos
	corpo.rotation_degrees.y = yaw_deg
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	add_child(corpo)
	var modello := scena.instantiate() as Node3D
	modello.name = "Modello"
	modello.scale = Vector3.ONE * NURAGHE_SCALA_ARBOREA
	corpo.add_child(modello)
	var h_tot := altezza_base * NURAGHE_SCALA_ARBOREA
	var r_tot := raggio_base * NURAGHE_SCALA_ARBOREA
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
	corpo.position = SANTUANTINE_POS_ARBOREA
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
	_edifici_zone.append({"pos": Vector2(SANTUANTINE_POS_ARBOREA.x, SANTUANTINE_POS_ARBOREA.z), "r": 20.5})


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
	# 2 fonti a metà dei sentieri di ciascuna montagna (4 totali, sulla parete)
	for mi in range(_monti.size()):
		var monte_m := _monti[mi] as Node3D
		var prefisso := "Ovest" if mi == 0 else "Est"
		var fonti_m: Array = monte_m.get("fonti_sentieri") as Array
		for f_v in fonti_m:
			var f: Dictionary = f_v
			var x := float(f["x"])
			var y := float(f["y"])
			var z := float(f["z"])
			var fx := float(f.get("fx", 0.0))
			var fz := float(f.get("fz", 1.0))
			var rot := rad_to_deg(atan2(fx, fz)) if absf(fx) + absf(fz) > 0.001 else 0.0
			_crea_fonte(Vector3(x, y + 0.03, z), rot, prefisso + String(f["nome"]))
	# 3 fonti in tre aree del territorio di Arborea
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
	casa_m.rotation.y = deg_to_rad(55.0)
	add_child(casa_m)
	_edifici_zone.append({"pos": Vector2(CASA_PASTORE_NORDOVEST_POS.x, CASA_PASTORE_NORDOVEST_POS.z), "r": 9.5})
	# 2) Casa del Pastore con recinto come quella vicino al fiume in Gallura:
	#    casa con interno, recinto con 8 pecore dentro e 5 fuori.
	var casa_e := CASA_PASTORE_RECINTO.new() as Node3D
	casa_e.name = "CasaPastoreRecinto"
	casa_e.position = CASA_PASTORE_EST_POS
	casa_e.rotation.y = deg_to_rad(-24.0)
	add_child(casa_e)
	_edifici_zone.append({"pos": Vector2(CASA_PASTORE_EST_POS.x, CASA_PASTORE_EST_POS.z), "r": 17.5})


# ---------------------------------------------------------------- vegetazione ed erba del territorio
func _build_monumenti_mancanti() -> void:
	# Integra ad Arborea i monumenti presenti nelle altre aree: Nuraghe Trilobato,
	# Tomba dei giganti 1 e 2, Pozzo Sacro Cristina e Pozzo Tempiesu, nelle zone
	# libere vicino al villaggio, con esclusione da alberi ed erba.
	_costruisci_edificio("NuragheLosa", LOSA_SCENE, NURAGHE_LOSA_ARBOREA_POS, deg_to_rad(25.0), 22.0, 19.0)
	_costruisci_edificio("TombaGiganti", TOMBA_SCENE, TOMBA_ARBOREA_POS, deg_to_rad(20.0), 4.5, 8.6)
	_costruisci_edificio("TombaGiganti2", TOMBA2_SCENE, TOMBA2_ARBOREA_POS, deg_to_rad(-30.0), 4.5, 8.5)
	_costruisci_edificio("PozzoSantaCristina", POZZO_SC_SCENE, POZZO_SC_ARBOREA_POS, deg_to_rad(60.0), 5.85, 5.2)
	_costruisci_edificio("PozzoSuTempiesu", POZZO_SCENE, POZZO_TEMP_ARBOREA_POS, deg_to_rad(-20.0), 5.85, 5.2)


func _dentro_territorio_arborea(x: float, z: float) -> bool:
	var dentro := false
	var n := TERRITORIO_ARBOREA.size()
	var j := n - 1
	for i in range(n):
		var pi: Vector2 = TERRITORIO_ARBOREA[i]
		var pj: Vector2 = TERRITORIO_ARBOREA[j]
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


func _dentro_montagne(x: float, z: float, margine: float) -> bool:
	var p := Vector2(x, z)
	for m_v in _monti:
		var m := m_v as Node3D
		if m == null:
			continue
		var cc = m.get("centro_mappa")
		if cc is Vector2:
			var rr := float(m.get("raggio_mappa"))
			if p.distance_to(cc as Vector2) < rr + margine:
				return true
	return false


func _zone_vegetazione() -> Array:
	return [
		{"c": Vector2(-300.0, 190.0), "r0": 0.0, "r1": 95.0},
		{"c": MONTAGNA_OVEST_CENTRO, "r0": MONTAGNA_OVEST_RAGGIO + 8.0, "r1": MONTAGNA_OVEST_RAGGIO + 45.0},
		{"c": MONTAGNA_EST_CENTRO, "r0": MONTAGNA_EST_RAGGIO + 8.0, "r1": MONTAGNA_EST_RAGGIO + 45.0},
		{"c": Vector2(NURAGHE12_POS_ARBOREA.x, NURAGHE12_POS_ARBOREA.z), "r0": 0.0, "r1": 55.0},
		{"c": Vector2(-300.0, 300.0), "r0": 0.0, "r1": 45.0},
		{"c": Vector2(PLAYER_START.x, PLAYER_START.z), "r0": 0.0, "r1": 42.0},
	]


func _posizione_vegetazione(rng: RandomNumberGenerator, zones: Array, margine: float, dist_alberi: float) -> Vector2:
	var ths: Array = []
	for m_v in _monti:
		var m := m_v as Node3D
		if m != null:
			for th_v in m.get("trailheads") as Array:
				ths.append(th_v)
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
		if _dentro_montagne(x, z, 5.5):
			continue
		var vicino_spawn := p.distance_to(Vector2(PLAYER_START.x, PLAYER_START.z))
		if not _dentro_territorio_arborea(x, z) and vicino_spawn > 24.0:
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
	# Arborea: querce da sughero e ulivi, con chiome d'autunno giallo-arancio.
	var tipi_albero: Array = [
		{"scena": ENV_PINO, "quanti": 22, "smin": 1.0, "smax": 1.8},
		{"scena": ENV_QUERCIA, "quanti": 58, "smin": 0.95, "smax": 1.75},
		{"scena": ENV_ULIVO, "quanti": 48, "smin": 0.9, "smax": 1.55},
		{"scena": ENV_LECCIO, "quanti": 34, "smin": 0.9, "smax": 1.5},
		{"scena": ENV_QUERCIA, "quanti": 38, "smin": 1.0, "smax": 1.7, "tinta": Color(0.96, 0.58, 0.20)},
		{"scena": ENV_QUERCIA, "quanti": 24, "smin": 0.9, "smax": 1.55, "tinta": Color(0.98, 0.78, 0.30)},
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
			if t.has("tinta"):
				_tingi_albero(n, t["tinta"] as Color)
			_alberi_territorio.append(p)
			posati += 1
	var tipi_sotto: Array = [
		{"scena": ENV_CESPUGLIO, "quanti": 105, "smin": 0.85, "smax": 1.55, "tinta": Color(0.86, 0.68, 0.34)},
		{"scena": ENV_ARBUSTO, "quanti": 80, "smin": 0.85, "smax": 1.5, "tinta": Color(0.90, 0.72, 0.36)},
		{"scena": ENV_FELCE, "quanti": 45, "smin": 0.9, "smax": 1.5},
		{"scena": ENV_FIORE, "quanti": 95, "smin": 0.85, "smax": 1.4, "tinta": Color(1.0, 0.78, 0.42)},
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
			if t.has("tinta"):
				_tingi_albero(n, t["tinta"] as Color)
			posati += 1


func _tingi_albero(n: Node3D, colore: Color) -> void:
	# Duplica il materiale dell'albero e lo tinge (autunno di Arborea, secco di Calari).
	var lista: Array = []
	if n is MeshInstance3D:
		lista.append(n)
	lista.append_array(n.find_children("*", "MeshInstance3D", true, false))
	for nodo in lista:
		var mi := nodo as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.get_active_material(s) as StandardMaterial3D
			if mat != null:
				var m2 := mat.duplicate() as StandardMaterial3D
				var base := m2.albedo_color
				m2.albedo_color = Color(base.r * colore.r, base.g * colore.g, base.b * colore.b, base.a)
				mi.set_surface_override_material(s, m2)


func _zone_erba() -> Array:
	return [
		{"c": INSEDIAMENTO_CENTRO, "r0": 0.0, "r1": 68.0},
		{"c": Vector2(SANTUANTINE_POS_ARBOREA.x, SANTUANTINE_POS_ARBOREA.z), "r0": 0.0, "r1": 60.0},
		{"c": MONTAGNA_OVEST_CENTRO, "r0": MONTAGNA_OVEST_RAGGIO + 4.0, "r1": MONTAGNA_OVEST_RAGGIO + 42.0},
		{"c": MONTAGNA_EST_CENTRO, "r0": MONTAGNA_EST_RAGGIO + 4.0, "r1": MONTAGNA_EST_RAGGIO + 42.0},
		{"c": Vector2(NURAGHE12_POS_ARBOREA.x, NURAGHE12_POS_ARBOREA.z), "r0": 0.0, "r1": 55.0},
		{"c": Vector2(-300.0, 300.0), "r0": 0.0, "r1": 52.0},
		{"c": Vector2(PLAYER_START.x, PLAYER_START.z), "r0": 0.0, "r1": 42.0},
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
		if _dentro_montagne(x, z, 1.5):
			continue
		var vicino_spawn := p.distance_to(Vector2(PLAYER_START.x, PLAYER_START.z))
		if not _dentro_territorio_arborea(x, z) and vicino_spawn > 24.0:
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
	# Arborea: prati verde-oro con ciuffi dorati e arancio d'autunno.
	var mesh_bassa := _mesh_ciuffo_erba(12, 0.24, 0.52, 0.020, 0.035, Color(0.22, 0.34, 0.10), Color(0.58, 0.68, 0.24))
	var mesh_alta := _mesh_ciuffo_erba(15, 0.55, 1.10, 0.022, 0.038, Color(0.28, 0.32, 0.10), Color(0.82, 0.64, 0.26))
	var mesh_dorata := _mesh_ciuffo_erba(14, 0.45, 0.90, 0.022, 0.036, Color(0.44, 0.32, 0.12), Color(0.90, 0.62, 0.26))
	var mesh_secca := _mesh_ciuffo_erba(12, 0.34, 0.78, 0.020, 0.034, Color(0.42, 0.32, 0.14), Color(0.84, 0.62, 0.30))
	_crea_erba_territorio("ErbaBassaTerritorio", mesh_bassa, 3600, rng, 0.78, 1.75, mat_erba)
	if not (OS.has_feature("web") and GameState.web_performance_attiva()):
		_crea_erba_territorio("ErbaAltaTerritorio", mesh_alta, 1600, rng, 0.78, 1.5, mat_erba)
		_crea_erba_territorio("ErbaDorataTerritorio", mesh_dorata, 1900, rng, 0.78, 1.5, mat_erba)
		_crea_erba_territorio("ErbaSeccaTerritorio", mesh_secca, 900, rng, 0.75, 1.4, mat_erba)


# ---------------------------------------------------------------- fauna e oggetti (come in Gallura)
func _build_fauna_e_oggetti() -> void:
	for coppia in [[_monte_o, "ArboreaOvest"], [_monte_e, "ArboreaEst"]]:
		var m := coppia[0] as Node3D
		var suff := String(coppia[1])
		if m == null:
			continue
		# Animali lungo il sentiero: 5 cinghiali, 2 mufloni, 2 cervi.
		FAUNA.popola_montagna(m, suff)
		# Cinghiale aggressivo vicino alla domus "fate": tocca e toglie il 5%.
		FAUNA.aggiungi_cinghiale_domus_fate(m)
		# Bastone raccoglibile davanti alla prima domus (tipo "inizio").
		FAUNA.aggiungi_bastone_prima_domus(m)


# ---------------------------------------------------------------- player
func _build_pintadere() -> void:
	# Pintadere collezionabili: 9 vicino ai punti principali + 200 sparse in
	# tutto il territorio di Arborea (fuori dalle montagne e dagli edifici).
	var punti: Array = []
	punti.append_array(PintadereMondo.punti_anello(INSEDIAMENTO_CENTRO, 40.0, 5, 0.9, 0.05))
	punti.append_array(PintadereMondo.punti_anello(Vector2(NURAGHE12_POS_ARBOREA.x, NURAGHE12_POS_ARBOREA.z), 40.0, 4, 0.4, 0.05))
	punti.append_array(PintadereMondo.punti_sparsi(66119, 200, Rect2(-525.0, 150.0, 500.0, 340.0), Callable(self, "_pintadera_valida"), 0.05, 4.0))
	punti.append_array(PintadereMondo.punti_sparsi(66219, 100, Rect2(-525.0, 150.0, 500.0, 340.0), Callable(self, "_pintadera_valida"), 0.05, 4.0))
	PintadereMondo.popola_esterno(self, "arborea", punti)


func _pintadera_valida(x: float, z: float) -> bool:
	if not _dentro_territorio_arborea(x, z):
		return false
	if _dentro_montagne(x, z, 8.0):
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
	for m_v in _monti:
		var m := m_v as Node3D
		if m == null:
			continue
		for nome in ["ErbaAltaMonte", "ErbaDorataMonte", "FioriRossiMonte", "FioriRosaMonte"]:
			var n := m.get_node_or_null(nome) as Node3D
			if n != null:
				n.visible = not perf
