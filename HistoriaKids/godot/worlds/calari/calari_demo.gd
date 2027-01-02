extends Node3D

## Area del Giudicato di Calari: un grande massiccio di calcare (Monte Calari)
## con profilo a mesa, impronta allungata e due speroni; un solo sentiero
## porta in vetta passando davanti a 2 domus visitabili e 2 fonti d'energia,
## e in cima c'e' il Nuraghe Trilobato visitabile. All'ingresso del sentiero: 2
## fuochi e una capanna visitabile. Nel territorio: insediamento con Capanna
## del Capotribu' e Nuraghe Quadrilobato, capanne, Nuraghe Monotorre 2, Pozzo Sacro Cristina,
## case del pastore, fonti, vegetazione, erba, uccelli e orizzonte dedicato.

const PLAYER_SCENE := preload("res://player/controller/player.tscn")
const MONTE_CALARI := preload("res://worlds/calari/monte_calari.gd")
const ORIZZONTE_CALARI := preload("res://worlds/calari/orizzonte_calari.gd")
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
const FALO := preload("res://worlds/village/falo_nuragico.gd")
const CAPANNA_VISIBILE := preload("res://worlds/village/lotti/lotto_capanna.gd")
const SANTUANTINE_SCENE := preload("res://assets/models/SantuAntine_v01.glb")
const CAPANNA_SCENE := preload("res://assets/models/Capanna_v01.glb")
const CAPANNA2_SCENE := preload("res://assets/models/Capanna2_v01.glb")
const CAPANNA_RIUNIONI_SCENE := preload("res://assets/models/CapannaRiunioni_v01.glb")
const NURAGHE2_SCENE := preload("res://assets/models/Nuraghe2_v01.glb")
const NURAGHE_SCENE := preload("res://assets/models/Nuraghe_v01.glb")
const NURAGHE12_SCENE := preload("res://assets/models/Nuraghe12_v01.glb")
const TOMBA_SCENE := preload("res://assets/models/TombaGiganti_v01.glb")
const TOMBA2_SCENE := preload("res://assets/models/TombaGiganti2_v01.glb")
const POZZO_SCENE := preload("res://assets/models/PozzoTempiesu_v01.glb")
const DOMUS_NURAGICA := preload("res://assets/models/domus/DomusNuragica.glb")
const DOMUS_FATE := preload("res://assets/models/domus/DomusDelleFate.glb")
const DOMUS_NECROPOLI := preload("res://assets/models/domus/DomusNecropoli.glb")
const CASA_PASTORE_MONTAGNA := preload("res://worlds/calari/casa_pastore_montagna.gd")
const CASA_PASTORE_RECINTO := preload("res://worlds/village/casa_pastore_fiume.gd")
const POZZO_SC_SCENE := preload("res://assets/models/PozzoSantaCristina_v01.glb")
const POZZO_INTERNO := preload("res://worlds/village/pozzo_interno.gd")
## Unico grande massiccio di Calari (diverso da tutte le altre montagne).
const MONTE_CALARI_CENTRO := Vector2(190.0, 390.0)
const MONTE_CALARI_RAGGIO := 96.0
const MONTE_CALARI_ALTEZZA := 86.0
## Insediamento nella fascia nord del territorio.
const INSEDIAMENTO_CENTRO := Vector2(195.0, 252.0)
const CAPANNA_CAPOTRIBU_POS := Vector3(195.0, 0.0, 252.0)
const SANTUANTINE_POS_CALARI := Vector3(125.0, 0.0, 257.0)
## Casa del Pastore stile Monte Pulchiana nel lobo ovest.
const CASA_PASTORE_OVEST_POS := Vector3(-120.0, 0.0, 442.0)
## Casa del Pastore con recinto sul lato est/sud-est.
const CASA_PASTORE_EST_POS := Vector3(335.0, 0.0, 435.0)
## Nuraghe Monotorre 2 con 5 capanne e borgo ai piedi del Monte Calari (5 capanne).
const NURAGHE2_POS_CALARI := Vector3(345.0, 0.0, 345.0)
## Monumenti mancanti (presenti nelle altre aree) nelle zone libere vicino ai villaggi.
const NURAGHE1_POS_CALARI := Vector3(105.0, 0.0, 500.0)
const NURAGHE12_POS_CALARI := Vector3(95.0, 0.0, 305.0)
const TOMBA_CALARI_POS := Vector3(95.0, 0.0, 455.0)
const TOMBA2_CALARI_POS := Vector3(255.0, 0.0, 230.0)
const POZZO_TEMP_CALARI_POS := Vector3(70.0, 0.0, 430.0)
const BORGO_CALARI_CENTRO := Vector2(60.0, 485.0)
const NURAGHE_SCALA_CALARI := 1.30
## Pozzo Sacro Cristina nel lobo ovest, con interno visitabile.
const POZZO_POS := Vector3(-68.0, 0.0, 400.0)
const POZZO_ROT_DEG := 65.0
const FONTI_TERRITORIO := [
	{"nome": "Nord", "pos": Vector3(258.0, 0.02, 272.0), "rot": 30.0},
	{"nome": "Ovest", "pos": Vector3(-20.0, 0.02, 395.0), "rot": 120.0},
	{"nome": "Sud", "pos": Vector3(290.0, 0.02, 470.0), "rot": 250.0},
]
## Poligono del Giudicato di Calari (stesse coordinate della mappa 2D).
const TERRITORIO_CALARI := [
	Vector2(-25, 216), Vector2(120, 220), Vector2(332, 214), Vector2(410, 290),
	Vector2(420, 390), Vector2(310, 500), Vector2(120, 540), Vector2(-30, 500),
	Vector2(-200, 490), Vector2(-60, 360),
]
const GROUND_HALF := 2000.0
const PLAYER_START := Vector3(190.0, 0.4, 512.0)
const PLAYER_YAW := 0.0

var _player: Node3D
var _monte: Node3D
var _monti: Array = []
var _rng := RandomNumberGenerator.new()
## Zone occupate da edifici/fonti (per non piantarci alberi/erba sopra).
var _edifici_zone: Array = []
var _alberi_territorio: Array = []
## Fiumi del sentiero e stato di attraversamento.
var _fiumi_calari: Array = []
var _fiume2_slot: PlankBridgeSlot = null
var _fiume_cd := 0.0
var _fiume1_doppio := false
var _fiume_s_prev: Array = [0.0, 0.0]
var _fiume_prev_ok: Array = [false, false]


func _ready() -> void:
	if CARICAMENTO.progressivo():
		await _costruisci_mondo(true)
	else:
		_costruisci_mondo(false)


func _costruisci_mondo(progressivo: bool) -> void:
	var era_visita := GameState.modo_visita
	if era_visita:
		# A Calari la visita guidata non e' ancora attiva: esplorazione libera.
		GameState.imposta_modo_visita(false)
	GameState.current_area = "calari"
	_rng.seed = 74119
	if progressivo:
		await CARICAMENTO.passo(self, 0.86, "Calari: preparazione del cielo e del suolo...")
	_build_sky()
	_build_ground()
	var orizzonte := ORIZZONTE_CALARI.new() as Node3D
	orizzonte.name = "AmbienteEsteso"
	add_child(orizzonte)
	if progressivo:
		await CARICAMENTO.passo(self, 0.89, "Calari: costruzione del Monte Calari...")
	_build_monte_calari()
	if progressivo:
		await CARICAMENTO.passo(self, 0.93, "Calari: insediamento e Nuraghe Trilobato...")
	_build_insediamento_nord()
	_build_nuraghe_e_capanne()
	_build_ingresso_calari()
	_build_fuochi_losa()
	_build_fiumi_calari()
	_build_pozzo_santa_cristina()
	_build_fonti()
	_build_case_pastore()
	_build_monumenti_mancanti()
	if progressivo:
		await CARICAMENTO.passo(self, 0.955, "Calari: alberi e vegetazione...")
	_build_vegetazione_territorio()
	if progressivo:
		await CARICAMENTO.passo(self, 0.97, "Calari: erba e fiori...")
	_build_erba_territorio()
	if progressivo:
		await CARICAMENTO.passo(self, 0.985, "Calari: animali e personaggi...")
	_build_fauna_e_oggetti()
	MissioniAreeMondo.popola_calari(self, _monte)
	_build_pintadere()
	_build_player()
	_crea_direttore_audio("calari")
	var ciclo := CICLO_GIORNO_NOTTE.new() as Node3D
	ciclo.name = "CicloGiornoNotte"
	ciclo.set("posizioni_falo", [])
	ciclo.set("zone_falo", [])
	ciclo.set("indici_sempre_accesi", [])
	ciclo.set("uccelli_centro", Vector3(190.0, 0.0, 385.0))
	add_child(ciclo)
	if progressivo:
		await CARICAMENTO.passo(self, 0.995, "Calari: ultimazione...")
	Ui.call("reset_energia")
	Ui.show_hud()
	if era_visita:
		Ui.show_toast("Calari: visita guidata in preparazione, esplorazione libera")
	else:
		Ui.show_toast("Calari: segui il sentiero fino al Nuraghe Trilobato in vetta e scopri il Pozzo Sacro Cristina")
	Ui.update_quest_tracker()
	GameState.save_game()
	AudioManager.set_area("calari")
	AudioManager.set_interno(false)
	if OS.has_feature("web"):
		if progressivo:
			await CARICAMENTO.passo(self, 0.997, "Calari: ottimizzazione per Web...")
		if not GameState.web_graphics_changed.is_connected(_applica_qualita_web):
			GameState.web_graphics_changed.connect(_applica_qualita_web)
		_applica_qualita_web()
	Ui.aggiorna_caricamento(1.0)
	Ui.nascondi_caricamento()


func _build_monte_calari() -> void:
	var defs := [
		{"sentiero": 0, "t": 0.22, "tipo": "inizio", "nome": "DomusCalari1", "modello": DOMUS_NURAGICA,
			"dim": Vector3(8.086, 4.2, 1.966), "zona": 5.3, "tappo": true, "masso_retro": true},
		{"sentiero": 0, "t": 0.56, "tipo": "fate", "nome": "DomusCalari2", "modello": DOMUS_FATE,
			"dim": Vector3(8.577, 2.5, 3.825), "zona": 5.8, "tappo": false, "masso_retro": false},
		{"sentiero": 0, "t": 0.82, "tipo": "necropoli", "nome": "DomusCalari3", "modello": DOMUS_NECROPOLI,
			"dim": Vector3(8.327, 3.0, 8.563), "zona": 6.6, "tappo": false, "masso_retro": false},
	]
	_monte = MONTE_CALARI.new() as Node3D
	_monte.name = "MonteCalari"
	_monte.set("centro", MONTE_CALARI_CENTRO)
	_monte.set("raggio", MONTE_CALARI_RAGGIO)
	_monte.set("altezza", MONTE_CALARI_ALTEZZA)
	_monte.set("seme", 51273)
	_monte.set("forma_pendio", 0.82)
	_monte.set("rumore_amp", 2.4)
	_monte.set("cresta_amp", 0.10)
	_monte.set("nome_nuraghe", "NuragheLosa")
	_monte.set("yaw_nuraghe", 0.0)
	_monte.set("sentieri_def", [
		{"id": "sud", "nome": "Sentiero del Calari", "ang_start": 0.10, "giri": 1.0},
	])
	_monte.set("domus_defs", defs)
	add_child(_monte)
	_monti.append(_monte)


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
func _aggiungi_quad_terreno(tris: Array, x0: float, z0: float, x1: float, z1: float) -> void:
	if x1 <= x0 or z1 <= z0:
		return
	tris.append([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1)])
	tris.append([Vector2(x0, z0), Vector2(x1, z1), Vector2(x0, z1)])


func _build_ground() -> void:
	# Prato con foro per la scala del Pozzo Sacro Cristina: senza il foro il
	# piano visivo e la collisione a y=0 coprivano l'interno visitabile del pozzo.
	var body := StaticBody3D.new()
	body.name = "Ground"
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = GROUND_DIFF
	# Calari: mesa calcarea arida, prato secco giallo-ocra.
	mat.albedo_color = Color(1.0, 0.92, 0.66)
	mat.normal_enabled = true
	mat.normal_texture = GROUND_NOR
	mat.normal_scale = 1.0
	mat.roughness_texture = GROUND_ROUGH
	mat.roughness = 1.0
	mat.metallic = 0.0
	mat.uv1_scale = Vector3(650.0, 650.0, 1.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var half := GROUND_HALF
	var tris: Array = []
	# Foro della scala in coordinate locali del pozzo (stessa impronta del foro
	# del Monte Pulchiana in Gallura), ruotato come la radice del pozzo.
	var rot := deg_to_rad(POZZO_ROT_DEG)
	var hole_local := [Vector2(-0.98, -0.95), Vector2(0.98, -0.95), Vector2(0.98, 4.64), Vector2(-0.98, 4.64)]
	var hole: Array = []
	var minx := 1.0e18
	var maxx := -1.0e18
	var minz := 1.0e18
	var maxz := -1.0e18
	for h_v in hole_local:
		var hl: Vector2 = h_v as Vector2
		var wx := POZZO_POS.x + hl.x * cos(rot) + hl.y * sin(rot)
		var wz := POZZO_POS.z - hl.x * sin(rot) + hl.y * cos(rot)
		var p := Vector2(wx, wz)
		hole.append(p)
		minx = minf(minx, wx)
		maxx = maxf(maxx, wx)
		minz = minf(minz, wz)
		maxz = maxf(maxz, wz)
	# Verso antiorario del poligono del foro (area positiva in coordinate x,z).
	var area := 0.0
	for i in range(hole.size()):
		var a0: Vector2 = hole[i] as Vector2
		var a1: Vector2 = hole[(i + 1) % hole.size()] as Vector2
		area += a0.x * a1.y - a1.x * a0.y
	if area < 0.0:
		hole.reverse()
	# Quattro grandi rettangoli attorno al foro.
	_aggiungi_quad_terreno(tris, -half, -half, minx, half)
	_aggiungi_quad_terreno(tris, maxx, -half, half, half)
	_aggiungi_quad_terreno(tris, minx, -half, maxx, minz)
	_aggiungi_quad_terreno(tris, minx, maxz, maxx, half)
	# Quattro triangoli d'angolo tra l'AABB del foro e il rettangolo ruotato.
	var angoli := [Vector2(minx, minz), Vector2(maxx, minz), Vector2(maxx, maxz), Vector2(minx, maxz)]
	for i in range(hole.size()):
		var p0: Vector2 = hole[i] as Vector2
		var p1: Vector2 = hole[(i + 1) % hole.size()] as Vector2
		var edge := p1 - p0
		var migliore := -1
		var valore_min := 1.0e18
		for j in range(angoli.size()):
			var c: Vector2 = angoli[j] as Vector2
			var cr := edge.x * (c.y - p0.y) - edge.y * (c.x - p0.x)
			if cr < valore_min:
				valore_min = cr
				migliore = j
		if migliore >= 0:
			var c2: Vector2 = angoli[migliore] as Vector2
			tris.append([p0, p1, c2])

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := PackedVector3Array()
	for t_v in tris:
		var t: Array = t_v as Array
		for p_v in t:
			var p2: Vector2 = p_v as Vector2
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(p2.x / (half * 2.0) + 0.5, p2.y / (half * 2.0) + 0.5))
			st.add_vertex(Vector3(p2.x, 0.0, p2.y))
			faces.append(Vector3(p2.x, 0.0, p2.y))
	var mi := MeshInstance3D.new()
	mi.name = "Prato"
	mi.mesh = st.commit()
	mi.material_override = mat
	body.add_child(mi)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	shape.backface_collision = true
	var col := CollisionShape3D.new()
	col.name = "Shape"
	col.shape = shape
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
		var ang := TAU * float(i) / 12.0 + 0.42
		var x := INSEDIAMENTO_CENTRO.x + cos(ang) * 26.0
		var z := INSEDIAMENTO_CENTRO.y + sin(ang) * 26.0
		var dir := INSEDIAMENTO_CENTRO - Vector2(x, z)
		var yaw := atan2(dir.x, dir.y)
		var nome := "CapannaCalari_%s_%d" % [String(tp["nome"]), int(i / 3) + 1]
		_costruisci_edificio(nome, tp["scena"] as PackedScene, Vector3(x, 0.0, z), yaw, float(tp["h"]), float(tp["r"]))
	# 6 capanne vicino al lato dell'ingresso del Nuraghe Quadrilobato (2 per tipologia)
	var angoli_sa: Array = [8.0, 68.0, 128.0, 188.0, 248.0, 308.0]
	var raggi_sa: Array = [25.0, 27.0, 26.0, 25.0, 27.0, 26.0]
	for j in range(6):
		var tp2: Dictionary = tipi[j % 3]
		var ang2 := deg_to_rad(float(angoli_sa[j]))
		var rr2 := float(raggi_sa[j])
		var x2 := SANTUANTINE_POS_CALARI.x + cos(ang2) * rr2
		var z2 := SANTUANTINE_POS_CALARI.z + sin(ang2) * rr2
		var dir2 := Vector2(SANTUANTINE_POS_CALARI.x - x2, SANTUANTINE_POS_CALARI.z - z2)
		var yaw2 := atan2(dir2.x, dir2.y)
		var nome2 := "CapannaCalari_SantuAntine_%s_%d" % [String(tp2["nome"]), int(j / 3) + 1]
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


# ---------------------------------------------------------------- Nuraghe Monotorre 2 e capanne sparse
func _build_nuraghe_e_capanne() -> void:
	# Nuraghe Monotorre 2 in pietra nel settore est; il Nuraghe Trilobato e' invece in cima al Monte Calari.
	_costruisci_nuraghe_area("Nuraghe2", NURAGHE2_SCENE, NURAGHE2_POS_CALARI, 180.0, 11.0, 8.0)
	var tipi: Array = [
		{"scena": CAPANNA_SCENE, "nome": "Capanna1", "h": 3.8, "r": 2.3},
		{"scena": CAPANNA2_SCENE, "nome": "Capanna2", "h": 3.5, "r": 2.45},
		{"scena": CAPANNA_RIUNIONI_SCENE, "nome": "Riunioni", "h": 3.6, "r": 3.1},
	]
	# 5 capanne miste attorno a Nuraghe Monotorre 2 + 5 capanne nel borgo ai piedi del Monte Calari.
	var disposizioni: Array = [
		{"nome": "Nuraghe2", "centro": NURAGHE2_POS_CALARI,
			"angoli": [15.0, 82.0, 150.0, 220.0, 295.0], "raggi": [25.0, 27.0, 26.0, 24.0, 27.0],
			"tipi": [1, 2, 0, 1, 0]},
		{"nome": "Borgo", "centro": Vector3(BORGO_CALARI_CENTRO.x, 0.0, BORGO_CALARI_CENTRO.y),
			"angoli": [20.0, 92.0, 165.0, 238.0, 310.0], "raggi": [19.0, 21.0, 20.0, 18.0, 20.0],
			"tipi": [0, 1, 2, 0, 1]},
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
			var nome := "CapannaCalari_%s_%s_%d" % [String(disp["nome"]), String(tp["nome"]), int(per_tipo[ti])]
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
	modello.scale = Vector3.ONE * NURAGHE_SCALA_CALARI
	corpo.add_child(modello)
	var h_tot := altezza_base * NURAGHE_SCALA_CALARI
	var r_tot := raggio_base * NURAGHE_SCALA_CALARI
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
	corpo.position = SANTUANTINE_POS_CALARI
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
	_edifici_zone.append({"pos": Vector2(SANTUANTINE_POS_CALARI.x, SANTUANTINE_POS_CALARI.z), "r": 20.5})


# ---------------------------------------------------------------- ingresso al sentiero
func _build_ingresso_calari() -> void:
	# All'ingresso del sentiero (piede sud del Monte Calari): una capanna
	# nuragica visitabile con, dentro, un tavolino con bastone e pane.
	var ths: Array = _monte.get("trailheads") as Array
	if ths.is_empty():
		return
	var th: Vector2 = ths[0] as Vector2
	var out_dir := th - MONTE_CALARI_CENTRO
	if out_dir.length() < 0.001:
		out_dir = Vector2(0.0, 1.0)
	out_dir = out_dir.normalized()
	var lat := Vector2(out_dir.y, -out_dir.x)
	var pos_cap := th + out_dir * 10.5 + lat * 8.5
	var cap := CAPANNA_VISIBILE.new() as StaticBody3D
	cap.name = "CapannaVisitabileIngresso"
	cap.position = Vector3(pos_cap.x, 0.0, pos_cap.y)
	var dir_cap := (th + out_dir * 3.8) - pos_cap
	if dir_cap.length() < 0.001:
		dir_cap = -out_dir
	cap.rotation.y = atan2(dir_cap.x, dir_cap.y)
	add_child(cap)
	_edifici_zone.append({"pos": pos_cap, "r": 5.2})
	FAUNA.aggiungi_oggetti_capanna_ingresso(cap)


func _build_fuochi_losa() -> void:
	# I 2 fuochi sempre accesi sono in vetta, ai lati dell'ingresso del Nuraghe Trilobato
	# (vestibolo rivolto a sud, verso il sentiero).
	var nura := _monte.get_node_or_null("NuragheLosa") as Node3D
	if nura == null:
		return
	var avanti := Vector2(sin(nura.rotation.y), cos(nura.rotation.y))
	if avanti.length() < 0.001:
		avanti = Vector2(0.0, 1.0)
	avanti = avanti.normalized()
	var lat := Vector2(avanti.y, -avanti.x)
	var base := Vector2(nura.position.x, nura.position.z) + avanti * 26.0
	for i in range(2):
		var segno := -1.0 if i == 0 else 1.0
		var pos_f := base + lat * (segno * 4.0)
		var y := float(_monte.call("_altezza_rete", pos_f.x, pos_f.y))
		if y < -0.05:
			y = nura.position.y
		var f := FALO.new() as Node3D
		f.name = "FuocoLosa%d" % (i + 1)
		f.position = Vector3(pos_f.x, y + 0.02, pos_f.y)
		f.set("zona", "calari")
		f.set("sempre_acceso", true)
		f.set("nome_fuoco", "fuoco d'ingresso del Nuraghe Trilobato")
		add_child(f)
		f.call("accendi", true)
		_edifici_zone.append({"pos": pos_f, "r": 1.25})


# ---------------------------------------------------------------- fiumi del sentiero
func _build_fiumi_calari() -> void:
	_fiumi_calari = _monte.get("fiumi_info") as Array
	_fiume2_slot = _monte.get("fiume2_slot") as PlankBridgeSlot
	if _fiumi_calari.size() < 2:
		return
	# La Tavola e' appoggiata sulla riva prima del secondo fiume, di lato al
	# sentiero: raccoglierla con MANO e posarla con AZIONE/R sul punto del ponte.
	var f2: Dictionary = _fiumi_calari[1] as Dictionary
	var c2 := Vector2(float(f2["x"]), float(f2["z"]))
	var tang: Vector2 = f2["tangente"] as Vector2
	var lat: Vector2 = f2["laterale"] as Vector2
	var gh := float(f2["gap_half"])
	var pos2 := c2 - tang * (gh + 3.2) + lat * 2.4
	var y_pick := float(_monte.call("_altezza_rete", pos2.x, pos2.y))
	if y_pick < -0.05:
		y_pick = float(f2["quota"])
	var tav := ToolComponent.new()
	tav.name = "TavolaFiume2"
	tav.tool_id = "tavola"
	tav.display_name = "Tavola"
	tav.position = Vector3(pos2.x, y_pick + 0.08, pos2.y)
	tav.visual_rotation_deg = Vector3(0.0, 35.0, 0.0)
	tav.visual_scale = 0.62
	tav.area_height = 0.30
	add_child(tav)
	_edifici_zone.append({"pos": pos2, "r": 1.4})


func _physics_process(delta: float) -> void:
	if _fiumi_calari.is_empty():
		return
	if _fiume_cd > 0.0:
		_fiume_cd -= delta
		return
	var pl := get_tree().get_first_node_in_group("player") as CharacterBody3D
	if pl == null:
		return
	var p := pl.global_position
	for i in range(_fiumi_calari.size()):
		var f: Dictionary = _fiumi_calari[i] as Dictionary
		var cx := float(f["x"])
		var cz := float(f["z"])
		var quota := float(f["quota"])
		var tang: Vector2 = f["tangente"] as Vector2
		var lat: Vector2 = f["laterale"] as Vector2
		var gh := float(f["gap_half"])
		var ql := float(f["q_len"])
		var d := Vector2(p.x - cx, p.z - cz)
		var s := d.dot(tang)
		var q := d.dot(lat)
		var in_band := absf(q) < ql and absf(s) < gh + 3.0
		# Caduta nel letto del fiume: si torna al punto sicuro prima del fiume.
		if absf(q) < ql and absf(s) < gh + 1.6 and p.y < quota - 1.0:
			_respawn_fiume(pl, i, f, false)
			return
		if i == 0 and in_band:
			if not pl.is_on_floor() and not bool(pl.get("_super_salto_pronto")):
				_fiume1_doppio = true
			elif pl.is_on_floor() and s < 0.0:
				# ancora prima del centro del fiume: un doppio salto gia'
				# concluso a terra non vale per l'attraversamento.
				_fiume1_doppio = false
		if in_band:
			if not bool(_fiume_prev_ok[i]):
				_fiume_s_prev[i] = s
				_fiume_prev_ok[i] = true
			var s_prev := float(_fiume_s_prev[i])
			# Attraversamento del centro del fiume (cambio di lato rispetto
			# alla linea del fiume, in un verso o nell'altro).
			var attraversa := (s_prev < 0.0 and s >= 0.0) or (s_prev > 0.0 and s <= 0.0)
			if attraversa:
				var consentito := true
				if i == 0:
					consentito = _fiume1_doppio
				else:
					consentito = _fiume2_slot != null and _fiume2_slot.is_placed()
				if not consentito:
					_respawn_fiume(pl, i, f, true)
					return
			_fiume_s_prev[i] = s
		else:
			_fiume_prev_ok[i] = false
			if i == 0:
				_fiume1_doppio = false


func _respawn_fiume(pl: CharacterBody3D, indice: int, _f: Dictionary, per_regola: bool) -> void:
	_fiume_cd = 1.1
	# Caduta nel fiume: la missione in corso NON viene azzerata; il giocatore
	# torna al punto di partenza dell'area e riprende dal passo in cui era.
	if pl.has_method("riavvia_posizione_inizio"):
		pl.call("riavvia_posizione_inizio")
	else:
		var r: Vector3 = _f["ritorno"] as Vector3
		pl.global_position = r
		pl.velocity = Vector3.ZERO
	_fiume_prev_ok[indice] = false
	_fiume1_doppio = false
	if indice == 0:
		if per_regola:
			Ui.show_toast("Il primo fiume si supera con un doppio salto! Riprendi la missione dal punto di partenza.")
		else:
			Ui.show_toast("Sei caduto nel primo fiume! Riprendi la missione dal punto di partenza e riprova con un doppio salto.")
	else:
		if per_regola:
			Ui.show_toast("Il secondo fiume va attraversato sulla Tavola! Riprendi la missione dal punto di partenza.")
		else:
			Ui.show_toast("Sei caduto nel secondo fiume! Riprendi la missione dal punto di partenza: prendi la Tavola e posala per attraversare.")
	if Quests != null and Quests.has_method("report_struggle"):
		Quests.report_struggle("fiume")


# ---------------------------------------------------------------- Pozzo Sacro Cristina
func _build_pozzo_santa_cristina() -> void:
	# Pozzo con interno visitabile: si entra dall'apertura frontale del modello
	# (+Z locale), si scende la scala fino alla camera a tholos sotto la torre.
	var radice := StaticBody3D.new()
	radice.name = "PozzoSantaCristina"
	radice.position = POZZO_POS
	radice.rotation_degrees.y = POZZO_ROT_DEG
	radice.collision_layer = 1
	radice.collision_mask = 0
	var modello := POZZO_SC_SCENE.instantiate() as Node3D
	modello.name = "Modello"
	radice.add_child(modello)
	var interno := POZZO_INTERNO.new() as Node3D
	interno.name = "PozzoInterno"
	radice.add_child(interno)
	# recinto ovale con varco frontale (ellisse, apertura verso +Z locale)
	var a_ell := 5.55
	var b_ell := 9.15
	var n_seg := 20
	var ang_gap := 0.46
	for i in range(n_seg):
		var a0 := ang_gap + (TAU - 2.0 * ang_gap) * float(i) / float(n_seg)
		var a1 := ang_gap + (TAU - 2.0 * ang_gap) * float(i + 1) / float(n_seg)
		var am := (a0 + a1) * 0.5
		var px := a_ell * sin(am)
		var pz := b_ell * cos(am)
		var tang := Vector2(a_ell * cos(am), -b_ell * sin(am))
		var lung := Vector2(a_ell * (sin(a1) - sin(a0)), b_ell * (cos(a1) - cos(a0))).length() * 1.12
		var yaw := atan2(-tang.y, tang.x)
		_aggiungi_col_box_pozzo(radice, Vector3(px, 1.2, pz), Vector3(lung, 2.4, 0.65), yaw)
	# pilastri del varco frontale (passaggio 1,5 m)
	_aggiungi_col_box_pozzo(radice, Vector3(-1.6, 1.2, 9.0), Vector3(1.7, 2.4, 1.2))
	_aggiungi_col_box_pozzo(radice, Vector3(1.6, 1.2, 9.0), Vector3(1.7, 2.4, 1.2))
	# muri laterali della casa-vestibolo (estesi fino all'innesto con la torre)
	_aggiungi_col_box_pozzo(radice, Vector3(-1.80, 1.7, 1.95), Vector3(0.60, 3.4, 6.0))
	_aggiungi_col_box_pozzo(radice, Vector3(1.80, 1.7, 1.95), Vector3(0.60, 3.4, 6.0))
	# facciata frontale ai lati del portale (apertura utile 1,24 m)
	_aggiungi_col_box_pozzo(radice, Vector3(-1.42, 1.7, 4.90), Vector3(1.6, 3.4, 0.62))
	_aggiungi_col_box_pozzo(radice, Vector3(1.42, 1.7, 4.90), Vector3(1.6, 3.4, 0.62))
	# muro di raccordo tra casa e recinto sul lato destro
	_aggiungi_col_box_pozzo(radice, Vector3(3.7, 1.15, 2.9), Vector3(3.4, 2.3, 0.9))
	# torre: collisione prismatica sagomata sul profilo esterno reale del modello
	var contorno := [
		Vector2(-3.12, -3.52), Vector2(-3.11, -3.83), Vector2(-3.07, -4.14),
		Vector2(-3.02, -4.42), Vector2(-2.93, -4.78), Vector2(-2.83, -5.08),
		Vector2(-2.70, -5.35), Vector2(-2.56, -5.63), Vector2(-2.37, -5.87),
		Vector2(-2.15, -6.09), Vector2(-1.93, -6.30), Vector2(-1.67, -6.47),
		Vector2(-1.40, -6.64), Vector2(-1.10, -6.76), Vector2(-0.78, -6.84),
		Vector2(-0.46, -6.89), Vector2(-0.12, -6.93), Vector2(0.22, -6.91),
		Vector2(0.56, -6.88), Vector2(0.87, -6.82), Vector2(1.18, -6.72),
		Vector2(1.46, -6.59), Vector2(1.73, -6.44), Vector2(1.98, -6.27),
		Vector2(2.18, -6.06), Vector2(2.38, -5.84), Vector2(2.55, -5.59),
		Vector2(2.69, -5.32), Vector2(2.84, -5.03), Vector2(2.95, -4.71),
		Vector2(3.04, -4.40), Vector2(3.10, -3.80), Vector2(3.10, -3.42),
		Vector2(3.06, -3.09), Vector2(3.02, -2.81), Vector2(2.94, -2.48),
		Vector2(2.85, -2.17), Vector2(2.71, -1.85), Vector2(2.59, -1.60),
		Vector2(2.44, -1.32), Vector2(2.41, -1.28), Vector2(2.20, -1.02),
		Vector2(2.14, -0.96), Vector2(2.01, -0.86), Vector2(-2.10, -0.92),
		Vector2(-2.16, -0.95), Vector2(-2.22, -1.01), Vector2(-2.38, -1.21),
		Vector2(-2.55, -1.46), Vector2(-2.57, -1.49), Vector2(-2.69, -1.75),
		Vector2(-2.80, -2.00), Vector2(-2.92, -2.30), Vector2(-2.99, -2.58),
		Vector2(-3.05, -2.89),
	]
	var punti := PackedVector3Array()
	for p in contorno:
		var pv: Vector2 = p
		punti.append(Vector3(pv.x, 0.0, pv.y))
		punti.append(Vector3(pv.x, 6.0, pv.y))
	var forma_torre := ConvexPolygonShape3D.new()
	forma_torre.points = punti
	var col_torre := CollisionShape3D.new()
	col_torre.name = "CollisioneTorreBase"
	col_torre.shape = forma_torre
	radice.add_child(col_torre)
	add_child(radice)
	_edifici_zone.append({"pos": Vector2(POZZO_POS.x, POZZO_POS.z), "r": 12.0})


func _aggiungi_col_box_pozzo(radice: Node3D, pos: Vector3, size: Vector3, yaw: float = 0.0) -> void:
	var forma := BoxShape3D.new()
	forma.size = size
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = pos
	col.rotation.y = yaw
	radice.add_child(col)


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
	if nome == "Sud":
		# La Fonte Sud e' quella della missione "L'acqua del gregge": sia E sia
		# R con il Vaso riempiono il vaso e segnano l'obiettivo.
		inter.set("action_target", "calari_fonte_sud")
	radice.add_child(inter)
	_edifici_zone.append({"pos": Vector2(pos.x, pos.z), "r": 3.2})


func _build_fonti() -> void:
	# 2 fonti lungo il sentiero del Monte Calari (sulla parete, ricaricano +30% energia)
	for mi in range(_monti.size()):
		var monte_m := _monti[mi] as Node3D
		var prefisso := "Calari"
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
	# 3 fonti sparse nel territorio di Calari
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
	casa_m.position = CASA_PASTORE_OVEST_POS
	casa_m.rotation.y = deg_to_rad(48.0)
	add_child(casa_m)
	_edifici_zone.append({"pos": Vector2(CASA_PASTORE_OVEST_POS.x, CASA_PASTORE_OVEST_POS.z), "r": 9.5})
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
	# Integra a Calari i monumenti presenti nelle altre aree: Nuraghe Monotorre 1,
	# Nuraghe Monotorre 12, Tomba dei giganti 1 e 2 e Pozzo Tempiesu, nelle zone
	# libere attorno al borgo, all'insediamento e al territorio.
	_costruisci_edificio("Nuraghe", NURAGHE_SCENE, NURAGHE1_POS_CALARI, deg_to_rad(25.0), 10.1, 4.4)
	_costruisci_nuraghe_area("Nuraghe12", NURAGHE12_SCENE, NURAGHE12_POS_CALARI, 40.0, 14.0, 6.8)
	_costruisci_edificio("TombaGiganti", TOMBA_SCENE, TOMBA_CALARI_POS, deg_to_rad(20.0), 4.5, 8.6)
	_costruisci_edificio("TombaGiganti2", TOMBA2_SCENE, TOMBA2_CALARI_POS, deg_to_rad(-30.0), 4.5, 8.5)
	_costruisci_edificio("PozzoSuTempiesu", POZZO_SCENE, POZZO_TEMP_CALARI_POS, deg_to_rad(-20.0), 5.85, 5.2)


func _dentro_territorio_calari(x: float, z: float) -> bool:
	var dentro := false
	var n := TERRITORIO_CALARI.size()
	var j := n - 1
	for i in range(n):
		var pi: Vector2 = TERRITORIO_CALARI[i]
		var pj: Vector2 = TERRITORIO_CALARI[j]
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
	var r_mappa := MONTE_CALARI_RAGGIO * 1.15
	return [
		{"c": INSEDIAMENTO_CENTRO, "r0": 0.0, "r1": 82.0},
		{"c": Vector2(SANTUANTINE_POS_CALARI.x, SANTUANTINE_POS_CALARI.z), "r0": 0.0, "r1": 54.0},
		{"c": Vector2(NURAGHE2_POS_CALARI.x, NURAGHE2_POS_CALARI.z), "r0": 0.0, "r1": 46.0},
		{"c": BORGO_CALARI_CENTRO, "r0": 0.0, "r1": 40.0},
		{"c": Vector2(-90.0, 420.0), "r0": 0.0, "r1": 56.0},
		{"c": Vector2(CASA_PASTORE_EST_POS.x, CASA_PASTORE_EST_POS.z), "r0": 0.0, "r1": 38.0},
		{"c": MONTE_CALARI_CENTRO, "r0": r_mappa + 8.0, "r1": r_mappa + 48.0},
		{"c": Vector2(290.0, 470.0), "r0": 0.0, "r1": 34.0},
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
		if not _dentro_territorio_calari(x, z) and vicino_spawn > 24.0:
			continue
		if _punto_occupato_edifici(x, z, margine):
			continue
		if vicino_spawn < 8.0:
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
	rng.seed = 77119
	var zones := _zone_vegetazione()
	# Calari: paesaggio arido, pochi alberi (soprattutto ulivi) e chiome secche.
	var tipi_albero: Array = [
		{"scena": ENV_PINO, "quanti": 24, "smin": 0.95, "smax": 1.65},
		{"scena": ENV_QUERCIA, "quanti": 16, "smin": 0.95, "smax": 1.6, "tinta": Color(0.92, 0.82, 0.52)},
		{"scena": ENV_ULIVO, "quanti": 52, "smin": 0.9, "smax": 1.5, "tinta": Color(0.98, 0.88, 0.58)},
		{"scena": ENV_LECCIO, "quanti": 12, "smin": 0.9, "smax": 1.45, "tinta": Color(0.90, 0.82, 0.54)},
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
	# Sottobosco arido: cespugli e arbusti secchi, poche felci.
	var tipi_sotto: Array = [
		{"scena": ENV_CESPUGLIO, "quanti": 130, "smin": 0.8, "smax": 1.45, "tinta": Color(0.78, 0.66, 0.32)},
		{"scena": ENV_ARBUSTO, "quanti": 112, "smin": 0.8, "smax": 1.4, "tinta": Color(0.82, 0.70, 0.36)},
		{"scena": ENV_FELCE, "quanti": 18, "smin": 0.85, "smax": 1.3, "tinta": Color(0.80, 0.72, 0.38)},
		{"scena": ENV_FIORE, "quanti": 34, "smin": 0.85, "smax": 1.35, "tinta": Color(1.0, 0.82, 0.44)},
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
	# Duplica il materiale dell'albero e lo tinge di secco (Calari).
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
	var r_mappa := MONTE_CALARI_RAGGIO * 1.15
	return [
		{"c": INSEDIAMENTO_CENTRO, "r0": 0.0, "r1": 62.0},
		{"c": Vector2(SANTUANTINE_POS_CALARI.x, SANTUANTINE_POS_CALARI.z), "r0": 0.0, "r1": 52.0},
		{"c": Vector2(NURAGHE2_POS_CALARI.x, NURAGHE2_POS_CALARI.z), "r0": 0.0, "r1": 42.0},
		{"c": BORGO_CALARI_CENTRO, "r0": 0.0, "r1": 34.0},
		{"c": Vector2(-90.0, 420.0), "r0": 0.0, "r1": 50.0},
		{"c": Vector2(CASA_PASTORE_EST_POS.x, CASA_PASTORE_EST_POS.z), "r0": 0.0, "r1": 36.0},
		{"c": MONTE_CALARI_CENTRO, "r0": r_mappa + 4.0, "r1": r_mappa + 42.0},
		{"c": Vector2(290.0, 470.0), "r0": 0.0, "r1": 34.0},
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
		if not _dentro_territorio_calari(x, z) and vicino_spawn > 24.0:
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
	rng.seed = 66119
	var mat_erba := StandardMaterial3D.new()
	mat_erba.vertex_color_use_as_albedo = true
	mat_erba.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_erba.roughness = 1.0
	mat_erba.normal_enabled = false
	# Calari: erba secca giallo-ocra, ciuffi bassi e tanti ciuffi secchi.
	var mesh_bassa := _mesh_ciuffo_erba(12, 0.20, 0.42, 0.020, 0.035, Color(0.42, 0.35, 0.14), Color(0.84, 0.72, 0.32))
	var mesh_alta := _mesh_ciuffo_erba(14, 0.40, 0.80, 0.022, 0.038, Color(0.48, 0.40, 0.16), Color(0.90, 0.78, 0.36))
	var mesh_dorata := _mesh_ciuffo_erba(13, 0.38, 0.74, 0.022, 0.036, Color(0.52, 0.42, 0.15), Color(0.94, 0.80, 0.36))
	var mesh_secca := _mesh_ciuffo_erba(13, 0.32, 0.68, 0.022, 0.036, Color(0.48, 0.36, 0.14), Color(0.90, 0.72, 0.32))
	_crea_erba_territorio("ErbaBassaTerritorio", mesh_bassa, 2600, rng, 0.7, 1.55, mat_erba)
	if not (OS.has_feature("web") and GameState.web_performance_attiva()):
		_crea_erba_territorio("ErbaAltaTerritorio", mesh_alta, 1500, rng, 0.7, 1.4, mat_erba)
		_crea_erba_territorio("ErbaDorataTerritorio", mesh_dorata, 2200, rng, 0.72, 1.45, mat_erba)
		_crea_erba_territorio("ErbaSeccaTerritorio", mesh_secca, 2900, rng, 0.72, 1.45, mat_erba)


# ---------------------------------------------------------------- fauna e oggetti (come in Gallura)
func _build_fauna_e_oggetti() -> void:
	# Animali lungo il sentiero: 5 cinghiali, 2 mufloni, 2 cervi (t spostate
	# lontano dai 2 fiumi).
	FAUNA.popola_montagna(_monte, "Calari", FAUNA.ANIMALI_MONTAGNA_CALARI)
	# Cinghiale aggressivo vicino alla domus "fate": tocca e toglie il 5%.
	FAUNA.aggiungi_cinghiale_domus_fate(_monte)
	# Bastone raccoglibile davanti alla prima domus (tipo "inizio").
	FAUNA.aggiungi_bastone_prima_domus(_monte)
	# Torcia raccoglibile e fuoco sempre acceso fuori dall'ingresso della prima domus.
	FAUNA.aggiungi_oggetti_prima_domus(_monte)
	# 5 cinghiali aggressivi in giro per Calari, ognuno con il proprio giro
	# ad anello fisso attorno al Monte Calari.
	FAUNA.crea_cinghiali_calari(self, _monte)


# ---------------------------------------------------------------- player
func _build_pintadere() -> void:
	# Pintadere collezionabili: 13 vicino ai punti principali + 200 sparse in
	# tutto il territorio di Calari (fuori dalle montagne e dagli edifici).
	var punti: Array = []
	punti.append_array(PintadereMondo.punti_anello(INSEDIAMENTO_CENTRO, 36.0, 5, 0.35, 0.05))
	punti.append_array(PintadereMondo.punti_anello(BORGO_CALARI_CENTRO, 34.0, 4, 0.9, 0.05))
	punti.append_array(PintadereMondo.punti_anello(Vector2(PLAYER_START.x, PLAYER_START.z), 18.0, 4, 0.9, 0.05))
	punti.append_array(PintadereMondo.punti_sparsi(88119, 200, Rect2(-200.0, 216.0, 620.0, 324.0), Callable(self, "_pintadera_valida"), 0.05, 4.0))
	punti.append_array(PintadereMondo.punti_sparsi(88219, 100, Rect2(-200.0, 216.0, 620.0, 324.0), Callable(self, "_pintadera_valida"), 0.05, 4.0))
	PintadereMondo.popola_esterno(self, "calari", punti)


func _pintadera_valida(x: float, z: float) -> bool:
	if not _dentro_territorio_calari(x, z):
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
