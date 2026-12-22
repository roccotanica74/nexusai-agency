extends Node3D

## Missione 1 nel paesaggio reale del villaggio (nessuna scatola):
## torrente a ovest della capanna del Capotribu con 3 passaggi (pietre, tronco,
## tavola) + scorciatoia che si apre dopo l'enigma, sentiero, grotta con braciere
## e stele, piastra/cancello in una conca naturale, sorgente provvisoria.
## Riusa i componenti esistenti: InteractiveProp, ObjectSocket,
## PlankBridgeSlot, PressurePlate, PuzzleManager, DoorController,
## FlammableComponent, WaterSourceComponent, InspectableComponent.
## Gli obiettivi/eventi sono gli stessi della missione (playground_sponda_nord,
## grotta_playground, braciere_grotta, playground_pressione, sorgente).

const PROP_TRONCO := preload("res://resources/props/tronco.tres")
const PROP_PIETRA := preload("res://resources/props/pietra.tres")
const BOULDER_SCENE := preload("res://assets/models/env/Boulder_v01.glb")
const SASSO_SCENE := preload("res://assets/models/env/Sasso_v01.glb")
const BOAR_SCENE := preload("res://assets/models/animali/ANI003_boar.glb")
const FIUME_SHADER := preload("res://worlds/village/fiume.gdshader")
const TEX_ROCK := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const TEX_ROCK_NOR := preload("res://assets/textures/spiaggia/roccia_rosata_normal.jpg")
const TEX_ROCK_ROUGH := preload("res://assets/textures/spiaggia/roccia_rosata_rough.jpg")
const TEX_TERRA := preload("res://assets/textures/ground/dirt_path.png")

const MAIN_QUEST := "prova_capotribu"
const STREAM_X := -55.0
const STREAM_HALF := 1.6
const STREAM_Z0 := 36.0
const STREAM_Z1 := 65.2
const CROSS_STONES_Z := 42.0
const CROSS_SHORTCUT_Z := 48.0
const CROSS_LOG_Z := 54.0
const CROSS_PLANK_Z := 60.0
const CAVE_C := Vector3(-72.0, 0.0, 50.0)
const CAVE_H := 2.8
const PLATE_POS := Vector3(-64.0, 0.05, 58.5)
const STONE_START := Vector3(-60.5, 0.32, 57.0)
const GATE_POS := Vector3(-68.0, 0.0, 66.0)
const SPRING_POS := Vector3(-68.0, 0.0, 75.0)
const HUT_POS := Vector3(-44.0, 0.0, 46.0)

var village: Node = null
var _mat_pietra: StandardMaterial3D
var _mat_pietra_scura: StandardMaterial3D
var _mat_legno: StandardMaterial3D
var _mat_acqua: ShaderMaterial
var _mat_terra: StandardMaterial3D
var _player: CharacterBody3D = null
var _tronco: InteractiveProp
var _pietra: InteractiveProp
var _socket: ObjectSocket
var _piastra: PressurePlate
var _cancello: DoorController
var _enigma: PuzzleManager
var _braciere: FlammableComponent
var _sorgente: Node3D
var _fonte_sorgente: WaterSourceComponent
var _scorciatoia: StaticBody3D
var _scorciatoia_aperta := false
var _barriera_scorciatoia: StaticBody3D
var _barriera_tronco: StaticBody3D
var _barriera_tavola: StaticBody3D
var _beacon: Node3D
var _pietra_reset_cd := 0.0
var _audio_timer := 0.0


func _ready() -> void:
	_materiali()
	_costruisci_fiume_e_passaggi()
	_costruisci_sentieri()
	_costruisci_animale_sentiero()
	_costruisci_grotta()
	_costruisci_enigma()
	_costruisci_sorgente()
	_costruisci_scorciatoia()
	_costruisci_indicatore_capanna()
	if Quests != null:
		if not Quests.mission_help_triggered.is_connected(_on_help_triggered):
			Quests.mission_help_triggered.connect(_on_help_triggered)
		if not Quests.quest_state_changed.is_connected(_on_quest_state_changed):
			Quests.quest_state_changed.connect(_on_quest_state_changed)
	_ripristina_stato()


func _materiali() -> void:
	_mat_pietra = StandardMaterial3D.new()
	_mat_pietra.albedo_texture = TEX_ROCK
	_mat_pietra.albedo_color = Color(0.86, 0.80, 0.72)
	_mat_pietra.normal_enabled = true
	_mat_pietra.normal_texture = TEX_ROCK_NOR
	_mat_pietra.roughness_texture = TEX_ROCK_ROUGH
	_mat_pietra.roughness = 1.0
	_mat_pietra.uv1_triplanar = true
	_mat_pietra.uv1_world_triplanar = true
	_mat_pietra.uv1_scale = Vector3(0.22, 0.22, 0.22)
	_mat_pietra_scura = _mat_pietra.duplicate() as StandardMaterial3D
	_mat_pietra_scura.albedo_color = Color(0.46, 0.42, 0.37)
	_mat_legno = StandardMaterial3D.new()
	_mat_legno.albedo_color = Color(0.44, 0.29, 0.16)
	_mat_legno.roughness = 0.85
	_mat_acqua = ShaderMaterial.new()
	_mat_acqua.shader = FIUME_SHADER
	_mat_terra = StandardMaterial3D.new()
	_mat_terra.albedo_texture = TEX_TERRA
	_mat_terra.albedo_color = Color(1.0, 0.94, 0.86)
	_mat_terra.roughness = 1.0
	_mat_terra.uv1_scale = Vector3(1.0, 1.0, 1.0)
	_mat_terra.cull_mode = BaseMaterial3D.CULL_DISABLED


func _prenota(pos: Vector3, raggio: float) -> void:
	if village != null and village.has_method("_occupa"):
		village.call("_occupa", Vector3(pos.x, 0.0, pos.z), raggio)


# ---------------------------------------------------------------- helper geometria

func _solid_box(nome: String, centro: Vector3, size: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, genitore: Node = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = nome
	body.position = centro
	body.rotation_degrees = rot_deg
	body.collision_layer = 1
	body.collision_mask = 0
	body.set_meta("superficie_audio", "pietra" if mat == _mat_pietra or mat == _mat_pietra_scura else ("legno" if mat == _mat_legno else "terra"))
	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	body.add_child(cs)
	if genitore != null:
		genitore.add_child(body)
	else:
		add_child(body)
	return body


func _visual_box(nome: String, centro: Vector3, size: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, genitore: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.position = centro
	mi.rotation_degrees = rot_deg
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	if genitore != null:
		genitore.add_child(mi)
	else:
		add_child(mi)
	return mi


func _roccia(nome: String, scena: PackedScene, pos: Vector3, scala: float, raggio: float, altezza: float) -> void:
	var body := StaticBody3D.new()
	body.name = nome
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0
	var model := scena.instantiate() as Node3D
	if model != null:
		model.scale = Vector3.ONE * scala
		body.add_child(model)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var cyl := CylinderShape3D.new()
	cyl.radius = raggio * scala
	cyl.height = altezza * scala
	cs.shape = cyl
	cs.position = Vector3(0.0, altezza * scala * 0.5, 0.0)
	body.add_child(cs)
	add_child(body)
	_prenota(pos, raggio * scala + 0.8)


# ---------------------------------------------------------------- torrente e 3 passaggi

func _barriera_fiume(nome: String, z0: float, z1: float) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = nome
	body.collision_layer = 2
	body.collision_mask = 0
	body.position = Vector3(STREAM_X, 1.5, (z0 + z1) * 0.5)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var bs := BoxShape3D.new()
	bs.size = Vector3(3.6, 3.0, maxf(z1 - z0, 0.1))
	cs.shape = bs
	body.add_child(cs)
	add_child(body)
	return body


func _costruisci_fiume_e_passaggi() -> void:
	# letto scuro e acqua corrente del torrente (nord-sud, a ovest della capanna)
	_visual_box("LettoTorrenteMissione", Vector3(STREAM_X, 0.018, (STREAM_Z0 + STREAM_Z1) * 0.5),
		Vector3(STREAM_HALF * 2.0 + 0.5, 0.03, STREAM_Z1 - STREAM_Z0 + 0.5), _mat_colore_scuro())
	var piano := PlaneMesh.new()
	piano.size = Vector2(STREAM_HALF * 2.0, STREAM_Z1 - STREAM_Z0)
	piano.material = _mat_acqua
	var acqua := MeshInstance3D.new()
	acqua.name = "AcquaTorrenteMissione"
	acqua.mesh = piano
	acqua.position = Vector3(STREAM_X, 0.048, (STREAM_Z0 + STREAM_Z1) * 0.5)
	acqua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(acqua)
	# rive in terra/ghiaia
	for lato in [-1.0, 1.0]:
		_visual_box("RivaMissione", Vector3(STREAM_X + lato * (STREAM_HALF + 0.35), 0.03, (STREAM_Z0 + STREAM_Z1) * 0.5),
			Vector3(0.55, 0.05, STREAM_Z1 - STREAM_Z0 + 0.6), _mat_terra)
	# barriere invisibili sul layer 2 (il player non entra in acqua), con varchi
	# per i 3 passaggi e per la scorciatoia (chiusi fino a quando servono)
	_barriera_fiume("BarrieraFiumeA", STREAM_Z0, 41.25)
	_barriera_fiume("BarrieraFiumeB", 42.75, 47.35)
	_barriera_fiume("BarrieraFiumeC", 48.65, 53.35)
	_barriera_fiume("BarrieraFiumeD", 54.65, 59.35)
	_barriera_fiume("BarrieraFiumeE", 60.65, STREAM_Z1)
	_barriera_scorciatoia = _barriera_fiume("BarrieraScorciatoia", 47.35, 48.65)
	_barriera_tronco = _barriera_fiume("BarrieraTronco", 53.35, 54.65)
	_barriera_tavola = _barriera_fiume("BarrieraTavola", 59.35, 60.65)
	for z in [STREAM_Z0, 44.0, 48.0, 52.0, 56.0, 60.0, STREAM_Z1]:
		_prenota(Vector3(STREAM_X, 0.0, z), 4.2)

	# percorso A: pietre di passaggio (z=42)
	for i in range(3):
		var x := STREAM_X - 1.05 + float(i) * 1.10
		_solid_cylinder("PietraPassaggioMissione%d" % (i + 1), Vector3(x, -0.70, CROSS_STONES_Z), 0.56, 1.60, _mat_pietra)
	_prenota(Vector3(STREAM_X, 0.0, CROSS_STONES_Z), 3.0)

	# percorso B: tronco da spingere/trascinare nell'alloggiamento (z=54)
	_tronco = InteractiveProp.new()
	_tronco.name = "Tronco"
	_tronco.data = PROP_TRONCO
	_tronco.position = Vector3(-50.8, 0.24, CROSS_LOG_Z)
	_tronco.set_meta("superficie_audio", "legno")
	_tronco.collision_layer = 1
	_tronco.collision_mask = 1
	_tronco.mass = 14.0
	_tronco.linear_damp = 0.15
	_tronco.angular_damp = 1.0
	var cs_t := CollisionShape3D.new()
	cs_t.name = "Shape"
	var bs_t := BoxShape3D.new()
	bs_t.size = Vector3(3.4, 0.38, 0.55)
	cs_t.shape = bs_t
	_tronco.add_child(cs_t)
	var mesh_t := MeshInstance3D.new()
	mesh_t.name = "Mesh"
	var cyl_t := CylinderMesh.new()
	cyl_t.top_radius = 0.22
	cyl_t.bottom_radius = 0.22
	cyl_t.height = 3.4
	cyl_t.radial_segments = 14
	mesh_t.mesh = cyl_t
	mesh_t.material_override = _mat_legno
	mesh_t.rotation_degrees.z = 90.0
	_tronco.add_child(mesh_t)
	add_child(_tronco)
	_prenota(_tronco.position, 2.2)

	_socket = ObjectSocket.new()
	_socket.name = "PonteTronco"
	_socket.position = Vector3(STREAM_X, 0.02, CROSS_LOG_Z)
	_socket.accepted_ids = ["pg_tronco"]
	_socket.snap_to_socket = true
	_socket.lock_object = true
	var cs_s := CollisionShape3D.new()
	cs_s.name = "Shape"
	var bs_s := BoxShape3D.new()
	bs_s.size = Vector3(2.2, 1.2, 1.7)
	cs_s.shape = bs_s
	_socket.add_child(cs_s)
	_socket.object_placed.connect(_on_tronco_posizionato)
	add_child(_socket)

	# percorso C: tavola (z=60) - slot ruotato per attraversare il torrente in X
	var slot := PlankBridgeSlot.new()
	slot.name = "SlotTavola"
	slot.plank_scene = preload("res://assets/models/oggetti/OBJ001_wooden_plank.glb")
	slot.bridge_size = Vector3(0.50, 0.09, 3.0)
	slot.position = Vector3(STREAM_X, 0.0, CROSS_PLANK_Z)
	slot.rotation_degrees.y = 90.0
	var cs_slot := CollisionShape3D.new()
	cs_slot.name = "Shape"
	var bs_slot := BoxShape3D.new()
	bs_slot.size = Vector3(1.2, 1.2, 2.8)
	cs_slot.shape = bs_slot
	cs_slot.position = Vector3(0.0, 0.5, 0.0)
	slot.add_child(cs_slot)
	slot.bridge_placed.connect(_on_tavola_posizionata)
	add_child(slot)


func _mat_colore_scuro() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.24, 0.28, 0.28)
	m.roughness = 1.0
	return m


func _solid_cylinder(nome: String, centro: Vector3, raggio: float, altezza: float, mat: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = nome
	body.position = centro
	body.collision_layer = 1
	body.collision_mask = 0
	body.set_meta("superficie_audio", "pietra")
	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	var cm := CylinderMesh.new()
	cm.top_radius = raggio * 0.96
	cm.bottom_radius = raggio
	cm.height = altezza
	cm.radial_segments = 14
	mi.mesh = cm
	mi.material_override = mat
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var cyl := CylinderShape3D.new()
	cyl.radius = raggio
	cyl.height = altezza
	cs.shape = cyl
	body.add_child(cs)
	add_child(body)
	return body


func _on_tronco_posizionato(_prop: InteractiveProp) -> void:
	if _barriera_tronco != null and is_instance_valid(_barriera_tronco):
		_barriera_tronco.collision_layer = 0
		_barriera_tronco.queue_free()
		_barriera_tronco = null


func _on_tavola_posizionata() -> void:
	if _barriera_tavola != null and is_instance_valid(_barriera_tavola):
		_barriera_tavola.collision_layer = 0
		_barriera_tavola.queue_free()
		_barriera_tavola = null


# ---------------------------------------------------------------- sentieri

func _costruisci_sentieri() -> void:
	_add_sentiero("SentieroMissioneGrotta", [
		Vector2(-57.8, 42.0), Vector2(-60.5, 44.5), Vector2(-63.5, 47.5),
		Vector2(-66.0, 49.6), Vector2(-68.0, 50.0),
	], 1.0)
	_add_sentiero("SentieroMissioneEnigma", [
		Vector2(-70.0, 51.5), Vector2(-67.0, 54.5), Vector2(-64.0, 58.5),
		Vector2(-66.0, 62.0), Vector2(-68.0, 66.0),
	], 0.95)
	_add_sentiero("SentieroMissioneSorgente", [
		Vector2(-68.0, 67.0), Vector2(-68.0, 71.0), Vector2(-68.0, 73.5),
	], 1.1)
	_add_sentiero("SentieroMissioneScorciatoia", [
		Vector2(-57.8, 48.0), Vector2(-52.4, 48.0), Vector2(-49.0, 47.0),
		Vector2(-46.0, 46.0),
	], 0.9)
	_add_sentiero("SentieroCapannaFiume", [
		Vector2(-47.2, 47.2), Vector2(-49.5, 47.0), Vector2(-51.5, 46.0),
		Vector2(-53.0, 44.0),
	], 0.85)


func _add_sentiero(nome: String, punti: Array, larghezza: float) -> void:
	for i in range(punti.size() - 1):
		var a: Vector2 = punti[i]
		var b: Vector2 = punti[i + 1]
		var centro := (a + b) * 0.5
		var diff := b - a
		var lung := diff.length()
		if lung < 0.05:
			continue
		var mesh := MeshInstance3D.new()
		mesh.name = "%s_%d" % [nome, i]
		var bm := BoxMesh.new()
		bm.size = Vector3(larghezza, 0.025, lung + 0.12)
		mesh.mesh = bm
		mesh.material_override = _mat_terra
		mesh.position = Vector3(centro.x, 0.022, centro.y)
		mesh.rotation.y = atan2(diff.x, diff.y)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mesh)
		_prenota(Vector3(centro.x, 0.0, centro.y), 1.4)


# ---------------------------------------------------------------- animale del sentiero

func _costruisci_animale_sentiero() -> void:
	# Cinghiale lungo il sentiero tra il torrente e la grotta: non blocca il
	# passaggio (si puo' attendere, aggirare o evitare).
	var cinghiale := AnimalActor.new()
	cinghiale.name = "Animale_CinghialeMissione"
	cinghiale.animal_id = "cinghiale"
	cinghiale.model_scene = BOAR_SCENE
	cinghiale.position = Vector3(-61.5, 0.0, 46.5)
	cinghiale.wander_radius = 1.8
	cinghiale.move_speed = 0.62
	add_child(cinghiale)
	_prenota(cinghiale.position, 2.6)


# ---------------------------------------------------------------- grotta

func _costruisci_grotta() -> void:
	var grotta := Node3D.new()
	grotta.name = "GrottaMissione"
	add_child(grotta)
	var cx := CAVE_C.x
	var cz := CAVE_C.z
	var muro := _mat_pietra_scura
	_solid_box("GrottaFondo", Vector3(cx - 2.2, 1.4, cz), Vector3(0.4, 2.8, 4.8), muro, Vector3.ZERO, grotta)
	_solid_box("GrottaNord", Vector3(cx, 1.4, cz - 2.2), Vector3(4.8, 2.8, 0.4), muro, Vector3.ZERO, grotta)
	_solid_box("GrottaSud", Vector3(cx, 1.4, cz + 2.2), Vector3(4.8, 2.8, 0.4), muro, Vector3.ZERO, grotta)
	_solid_box("GrottaIngressoBasso", Vector3(cx + 2.0, 1.4, cz - 1.5), Vector3(0.4, 2.8, 1.8), muro, Vector3.ZERO, grotta)
	_solid_box("GrottaIngressoAlto", Vector3(cx + 2.0, 1.4, cz + 1.5), Vector3(0.4, 2.8, 1.8), muro, Vector3.ZERO, grotta)
	_solid_box("GrottaArchitrave", Vector3(cx + 2.0, 2.425, cz), Vector3(0.4, 0.75, 1.2), muro, Vector3.ZERO, grotta)
	_solid_box("GrottaTetto", Vector3(cx, 3.0, cz), Vector3(4.8, 0.4, 4.8), muro, Vector3.ZERO, grotta)
	_solid_box("GrottaPavimento", Vector3(cx, 0.03, cz), Vector3(4.0, 0.06, 4.0), _mat_pietra_scura, Vector3.ZERO, grotta)
	# braciere vicino al fuoco con luce graduale e particelle
	_solid_box("PiedistalloBraciereMissione", Vector3(cx - 0.9, 0.40, cz + 0.9), Vector3(0.55, 0.74, 0.55), muro, Vector3.ZERO, grotta)
	_braciere = FlammableComponent.new()
	_braciere.name = "Braciere"
	_braciere.fuel_name = "braciere della grotta"
	_braciere.objective_id = "braciere_grotta"
	_braciere.light_energy = 3.2
	_braciere.light_range = 8.0
	_braciere.position = Vector3(cx - 0.9, 0.81, cz + 0.9)
	grotta.add_child(_braciere)
	# stele facoltativa (elemento narrativo dichiaratamente di gioco)
	_visual_box("LastraSteleMissione", Vector3(cx - 1.8, 1.15, cz - 0.3), Vector3(0.12, 1.5, 1.0), _mat_pietra, Vector3.ZERO, grotta)
	_visual_box("FasciaOcraSteleMissione", Vector3(cx - 1.72, 1.15, cz - 0.3), Vector3(0.03, 1.2, 0.76), _mat_colore(Color(0.82, 0.62, 0.30)), Vector3.ZERO, grotta)
	var stele := InspectableComponent.new()
	stele.name = "Stele"
	stele.inspect_id = "pg.stele"
	stele.title = "Stele dipinta della grotta"
	stele.description = "Elemento narrativo inventato per il gioco: la fascia ocra ricorda le decorazioni dipinte delle domus de janas, ma questa stele non riproduce un reperto reale specifico. L'acqua del torrente e delle sorgenti era un bene prezioso per la vita del villaggio nuragico."
	stele.reward_key = "pg.scoperta_stele"
	stele.reward_xp = 50
	stele.unlock_content_id = "content.acqua_nuragica"
	stele.position = Vector3(cx - 1.55, 1.15, cz - 0.3)
	grotta.add_child(stele)
	# massi attorno alla grotta per integrarla nel paesaggio
	_roccia("RocciaGrottaOvest", BOULDER_SCENE, Vector3(cx - 2.8, 0.0, cz - 1.8), 1.0, 0.65, 1.0)
	_roccia("RocciaGrottaSud", SASSO_SCENE, Vector3(cx - 1.2, 0.0, cz + 2.9), 1.1, 0.55, 0.75)
	_roccia("RocciaGrottaNord", BOULDER_SCENE, Vector3(cx - 1.8, 0.0, cz - 3.0), 0.85, 0.6, 0.9)
	_prenota(CAVE_C, 6.0)


func _mat_colore(tinta: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tinta
	m.roughness = 0.9
	return m


# ---------------------------------------------------------------- enigma: piastra, cancello, conca

func _costruisci_enigma() -> void:
	# massi decorativi fuori dalla conca
	_roccia("RocciaMissioneOvest", BOULDER_SCENE, Vector3(-78.5, 0.0, 44.5), 1.0, 0.65, 1.0)
	_roccia("RocciaMissioneSud", SASSO_SCENE, Vector3(-61.5, 0.0, 63.0), 1.1, 0.55, 0.7)
	_roccia("RocciaMissioneNord", BOULDER_SCENE, Vector3(-74.5, 0.0, 60.5), 0.9, 0.6, 0.9)

	# conca naturale chiusa da pareti rocciose: si entra solo dal cancello
	_solid_box("PareteConcaSx", Vector3(-74.55, 2.1, 66.0), Vector3(10.9, 4.2, 1.4), _mat_pietra_scura)
	_solid_box("PareteConcaDx", Vector3(-57.45, 2.1, 66.0), Vector3(18.9, 4.2, 1.4), _mat_pietra_scura)
	_solid_box("PareteConcaOvest", Vector3(-80.0, 2.1, 74.0), Vector3(1.4, 4.2, 17.4), _mat_pietra_scura)
	_solid_box("PareteConcaEst", Vector3(-48.0, 2.1, 74.0), Vector3(1.4, 4.2, 17.4), _mat_pietra_scura)
	_solid_box("PareteConcaNord", Vector3(-64.0, 2.1, 82.0), Vector3(33.4, 4.2, 1.4), _mat_pietra_scura)
	_solid_box("ArchitraveCancelloMissione", Vector3(GATE_POS.x, 2.65, GATE_POS.z), Vector3(2.6, 0.7, 1.4), _mat_pietra_scura)
	for x in [-78.0, -72.0, -64.0, -58.0, -52.0, -50.0]:
		_prenota(Vector3(x, 0.0, 66.0), 4.5)
	for z in [68.0, 74.0, 80.0]:
		_prenota(Vector3(-80.0, 0.0, z), 3.0)
		_prenota(Vector3(-48.0, 0.0, z), 3.0)
		_prenota(Vector3(-68.0, 0.0, z), 3.5)
	_prenota(Vector3(-64.0, 0.0, 82.0), 4.0)

	var cancello := DoorController.new()
	cancello.name = "Cancello"
	cancello.position = GATE_POS
	cancello.open_offset = Vector3(2.35, 0.0, 0.0)
	cancello.speed = 1.5
	cancello.start_open = false
	var corpo := StaticBody3D.new()
	corpo.name = "Corpo"
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	var cs_c := CollisionShape3D.new()
	cs_c.name = "Shape"
	var bs_c := BoxShape3D.new()
	bs_c.size = Vector3(2.18, 2.6, 0.45)
	cs_c.shape = bs_c
	cs_c.position = Vector3(0.0, 1.3, 0.0)
	corpo.add_child(cs_c)
	var mesh_c := MeshInstance3D.new()
	mesh_c.name = "Mesh"
	var bm_c := BoxMesh.new()
	bm_c.size = Vector3(2.18, 2.6, 0.45)
	mesh_c.mesh = bm_c
	mesh_c.material_override = _mat_colore(Color(0.38, 0.27, 0.16))
	mesh_c.position = Vector3(0.0, 1.3, 0.0)
	corpo.add_child(mesh_c)
	cancello.add_child(corpo)
	add_child(cancello)
	_cancello = cancello

	_piastra = PressurePlate.new()
	_piastra.name = "Pressione"
	_piastra.required_weight = 7.0
	_piastra.check_interval = 0.05
	_piastra.position = PLATE_POS
	add_child(_piastra)
	_prenota(PLATE_POS, 2.0)

	_pietra = InteractiveProp.new()
	_pietra.name = "Pietra"
	_pietra.data = PROP_PIETRA
	_pietra.position = STONE_START
	_pietra.collision_layer = 1
	_pietra.collision_mask = 1
	_pietra.mass = 8.0
	_pietra.linear_damp = 0.3
	_pietra.angular_damp = 1.5
	var cs_p := CollisionShape3D.new()
	cs_p.name = "Shape"
	var bs_p := BoxShape3D.new()
	bs_p.size = Vector3(0.56, 0.52, 0.56)
	cs_p.shape = bs_p
	_pietra.add_child(cs_p)
	var mesh_p := MeshInstance3D.new()
	mesh_p.name = "Mesh"
	var sph := SphereMesh.new()
	sph.radius = 0.32
	sph.height = 0.58
	mesh_p.mesh = sph
	mesh_p.material_override = _mat_pietra
	mesh_p.scale = Vector3(1.0, 0.95, 1.0)
	_pietra.add_child(mesh_p)
	add_child(_pietra)
	_prenota(STONE_START, 1.8)

	_enigma = PuzzleManager.new()
	_enigma.name = "Enigma"
	_enigma.puzzle_id = "playground_pressione"
	_enigma.title = "La pietra sulla piastra"
	_enigma.reward_xp = 200
	_enigma.plate_path = NodePath("../Pressione")
	_enigma.door_path = NodePath("../Cancello")
	add_child(_enigma)


# ---------------------------------------------------------------- sorgente provvisoria

func _costruisci_sorgente() -> void:
	_sorgente = Node3D.new()
	_sorgente.name = "Sorgente"
	_sorgente.position = SPRING_POS
	add_child(_sorgente)
	var corpo_bacino := StaticBody3D.new()
	corpo_bacino.name = "BacinoSorgente"
	corpo_bacino.collision_layer = 1
	corpo_bacino.collision_mask = 0
	corpo_bacino.set_meta("superficie_audio", "pietra")
	_sorgente.add_child(corpo_bacino)
	var base := MeshInstance3D.new()
	base.name = "Mesh"
	var bm := CylinderMesh.new()
	bm.top_radius = 2.0
	bm.bottom_radius = 2.1
	bm.height = 0.20
	bm.radial_segments = 18
	base.mesh = bm
	base.material_override = _mat_pietra
	base.position = Vector3(0.0, 0.10, 0.0)
	corpo_bacino.add_child(base)
	var cs_base := CollisionShape3D.new()
	cs_base.name = "Shape"
	var cyl_b := CylinderShape3D.new()
	cyl_b.radius = 2.0
	cyl_b.height = 0.20
	cs_base.shape = cyl_b
	cs_base.position = Vector3(0.0, 0.10, 0.0)
	corpo_bacino.add_child(cs_base)
	for i in range(12):
		var ang := float(i) / 12.0 * TAU
		_visual_box("BordoSorgenteM%d" % i,
			Vector3(cos(ang) * 2.02, 0.22, sin(ang) * 2.02),
			Vector3(0.62, 0.34, 0.50), _mat_pietra,
			Vector3(0.0, -rad_to_deg(ang), 0.0), _sorgente)
	var piano := PlaneMesh.new()
	piano.size = Vector2(2.40, 2.40)
	piano.material = _mat_acqua
	var acqua := MeshInstance3D.new()
	acqua.name = "AcquaSorgenteMesh"
	acqua.mesh = piano
	acqua.position = Vector3(0.0, 0.215, 0.0)
	acqua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sorgente.add_child(acqua)
	var luce := OmniLight3D.new()
	luce.name = "LuceSorgente"
	luce.position = SPRING_POS + Vector3(0.0, 1.6, 0.0)
	luce.light_color = Color(0.55, 0.85, 1.0)
	luce.light_energy = 1.3
	luce.omni_range = 8.0
	luce.shadow_enabled = false
	add_child(luce)
	_fonte_sorgente = WaterSourceComponent.new()
	_fonte_sorgente.name = "AcquaSorgente"
	_fonte_sorgente.water_name = "sorgente"
	_fonte_sorgente.is_spring = true
	_fonte_sorgente.position = Vector3(0.0, 0.3, 0.0)
	var cs_f := CollisionShape3D.new()
	cs_f.name = "Shape"
	var cyl_f := CylinderShape3D.new()
	cyl_f.radius = 2.7
	cyl_f.height = 1.6
	cs_f.shape = cyl_f
	cs_f.position = Vector3(0.0, 0.5, 0.0)
	_fonte_sorgente.add_child(cs_f)
	_sorgente.add_child(_fonte_sorgente)
	_prenota(SPRING_POS, 5.0)


# ---------------------------------------------------------------- scorciatoia e indicatore

func _costruisci_scorciatoia() -> void:
	_scorciatoia = StaticBody3D.new()
	_scorciatoia.name = "Scorciatoia"
	_scorciatoia.position = Vector3(STREAM_X, 0.0, CROSS_SHORTCUT_Z)
	_scorciatoia.collision_layer = 0
	_scorciatoia.collision_mask = 0
	_scorciatoia.set_meta("superficie_audio", "legno")
	_scorciatoia.visible = false
	add_child(_scorciatoia)
	var bm := BoxMesh.new()
	bm.size = Vector3(3.5, 0.12, 1.8)
	var mesh := MeshInstance3D.new()
	mesh.name = "Impalcato"
	mesh.mesh = bm
	mesh.material_override = _mat_legno
	mesh.position = Vector3(0.0, -0.05, 0.0)
	_scorciatoia.add_child(mesh)
	for i in range(7):
		var asse := MeshInstance3D.new()
		asse.name = "Asse%d" % i
		var am := BoxMesh.new()
		am.size = Vector3(0.16, 0.035, 1.85)
		asse.mesh = am
		asse.material_override = _mat_colore(Color(0.36, 0.23, 0.12))
		asse.position = Vector3(-1.5 + float(i) * 0.5, 0.02, 0.0)
		_scorciatoia.add_child(asse)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var bs := BoxShape3D.new()
	bs.size = Vector3(3.5, 0.12, 1.8)
	cs.shape = bs
	cs.position = Vector3(0.0, -0.05, 0.0)
	_scorciatoia.add_child(cs)


func _costruisci_indicatore_capanna() -> void:
	_beacon = Node3D.new()
	_beacon.name = "IndicatoreCapanna"
	_beacon.position = HUT_POS + Vector3(0.0, 6.2, 0.0)
	_beacon.visible = false
	add_child(_beacon)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.86, 0.35, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var col := MeshInstance3D.new()
	col.name = "ColonnaLuce"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.14
	cyl.bottom_radius = 0.32
	cyl.height = 5.5
	col.mesh = cyl
	col.material_override = mat
	col.position = Vector3(0.0, 0.0, 0.0)
	_beacon.add_child(col)
	var label := Label3D.new()
	label.name = "Etichetta"
	label.text = "Capanna del Capotribu"
	label.font_size = 52
	label.outline_size = 12
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1.0, 0.92, 0.55)
	label.position = Vector3(0.0, 3.1, 0.0)
	_beacon.add_child(label)
	var luce := OmniLight3D.new()
	luce.name = "LuceIndicatore"
	luce.light_color = Color(1.0, 0.85, 0.45)
	luce.light_energy = 2.0
	luce.omni_range = 9.0
	luce.shadow_enabled = false
	_beacon.add_child(luce)


func _on_help_triggered(quest_id: String) -> void:
	if quest_id != MAIN_QUEST:
		return
	if Quests.get_main_quest_state(MAIN_QUEST) == "FIND_HUT":
		if _beacon != null:
			_beacon.visible = true
		if Ui != null:
			Ui.show_reward("Aiuto: la capanna del Capotribu e' segnata dall'indicatore luminoso a ovest!")


func _on_quest_state_changed(quest_id: String, new_state: String) -> void:
	if quest_id != MAIN_QUEST:
		return
	if new_state != "FIND_HUT" and _beacon != null:
		_beacon.visible = false
	if _stato_almeno("PUZZLE_SOLVED"):
		_apri_scorciatoia(false)


func _stato_almeno(nome_stato: String) -> bool:
	var attuale := Quests.get_main_quest_state(MAIN_QUEST)
	return Quests.STATI_MAIN.find(attuale) >= Quests.STATI_MAIN.find(nome_stato)


func _apri_scorciatoia(mostra_toast: bool = true) -> void:
	if _scorciatoia_aperta or _scorciatoia == null:
		return
	_scorciatoia_aperta = true
	_scorciatoia.visible = true
	_scorciatoia.collision_layer = 1
	if _barriera_scorciatoia != null and is_instance_valid(_barriera_scorciatoia):
		_barriera_scorciatoia.collision_layer = 0
		_barriera_scorciatoia.queue_free()
		_barriera_scorciatoia = null
	if mostra_toast and Ui != null:
		Ui.show_toast("Scorciatoia aperta: un ponte attraversa il torrente vicino alla capanna!")


func _ripristina_stato() -> void:
	if Quests == null:
		return
	if _braciere != null and Quests.get_progress(MAIN_QUEST, "accendi_braciere") >= 1 and not _braciere.lit:
		_braciere.ripristina_acceso(true)
	if GameState.is_puzzle_solved("playground_pressione") or _stato_almeno("PUZZLE_SOLVED"):
		_apri_scorciatoia(false)
	if Quests.get_main_quest_state(MAIN_QUEST) == "FIND_HUT" and bool(Quests.get("_help_emesso")):
		_beacon.visible = true


func _physics_process(delta: float) -> void:
	if _pietra_reset_cd > 0.0:
		_pietra_reset_cd -= delta
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
	if _player == null:
		return
	_aggiorna_audio(delta)
	var p := _player.global_position
	if Quests != null and Quests.is_active(MAIN_QUEST):
		# torrente superato: il giocatore e' sulla sponda ovest
		if p.x < -57.2 and p.z > STREAM_Z0 - 2.0 and p.z < 66.5 and Quests.get_progress(MAIN_QUEST, "supera_torrente") < 1:
			GameState.last_checkpoint = "playground_sponda_nord"
			if _player.has_method("segna_checkpoint_id"):
				_player.call("segna_checkpoint_id", "playground_sponda_nord")
			Quests.notify_event("checkpoint", "playground_sponda_nord")
		if _dentro_grotta(p) and Quests.get_progress(MAIN_QUEST, "raggiungi_grotta") < 1:
			Quests.notify_event("enter_cave", "grotta_playground")
		if Vector2(p.x - SPRING_POS.x, p.z - SPRING_POS.z).length() < 3.1 and Quests.get_progress(MAIN_QUEST, "scopri_sorgente") < 1:
			Quests.notify_event("discover", "sorgente")
	# recupero pietra se persa lontano / sotto terra prima dell'enigma
	if _pietra != null and is_instance_valid(_pietra) and not _pietra.is_carried() and not GameState.is_puzzle_solved("playground_pressione") and _pietra_reset_cd <= 0.0:
		var pp := _pietra.global_position
		if pp.y < -1.0 or pp.x < -92.0 or pp.x > -35.0 or pp.z < 25.0 or pp.z > 95.0:
			_pietra.global_position = STONE_START
			_pietra.linear_velocity = Vector3.ZERO
			_pietra.angular_velocity = Vector3.ZERO
			_pietra.sleeping = false
			_pietra_reset_cd = 1.5
			if _enigma != null:
				_enigma.reset_puzzle()
			if Ui != null:
				Ui.show_toast("La pietra e' tornata al suo posto: riprova l'enigma.")


func _dentro_grotta(p: Vector3) -> bool:
	return p.x >= CAVE_C.x - 2.0 and p.x <= CAVE_C.x + 2.0 and p.z >= CAVE_C.z - 2.0 and p.z <= CAVE_C.z + 2.0 and p.y >= -0.2 and p.y <= CAVE_H + 0.4


func _aggiorna_audio(delta: float) -> void:
	_audio_timer -= delta
	if _audio_timer > 0.0:
		return
	_audio_timer = 0.35
	var p := _player.global_position
	if _dentro_grotta(p):
		AudioManager.set_interno(true)
		AudioManager.set_ambience("grotta")
		AudioManager.set_zone("mistero")
		return
	AudioManager.set_interno(false)
	AudioManager.set_zone("mistero" if p.x < -48.0 else "villaggio")
	if absf(p.x - STREAM_X) < 5.5 or Vector2(p.x - SPRING_POS.x, p.z - SPRING_POS.z).length() < 7.0:
		AudioManager.set_ambience("torrente")
	else:
		AudioManager.set_ambience("prato")


# ---------------------------------------------------------------- API per test

func get_tronco() -> InteractiveProp:
	return _tronco


func get_pietra() -> InteractiveProp:
	return _pietra


func get_socket() -> ObjectSocket:
	return _socket


func get_sorgente_fonte() -> WaterSourceComponent:
	return _fonte_sorgente


func get_braciere() -> FlammableComponent:
	return _braciere


func is_scorciatoia_aperta() -> bool:
	return _scorciatoia_aperta


func get_scorciatoia() -> StaticBody3D:
	return _scorciatoia


func get_indicatore() -> Node3D:
	return _beacon


func is_inside_cave(pos: Vector3) -> bool:
	return _dentro_grotta(pos)
