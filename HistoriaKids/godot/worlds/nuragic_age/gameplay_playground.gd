extends Node3D

## Gameplay Playground - primo milestone Fase 2-3.
## Contiene: terreno pianeggiante, rocce, rampa con piattaforma, gradino,
## torrente con due percorsi alternativi (pietre + ponte di tronco),
## tronco spostabile/galleggiante, pietra trasportabile, torcia,
## grotta attraversabile con braciere e stele osservabile,
## piastra a pressione + cancello + obiettivo, checkpoint e recupero caduta.
## Tutto costruito con sistemi generici in systems/ e asset provvisori.

signal goal_completed

const PLAYER_SCENE := preload("res://player/controller/player.tscn")
const PROP_TRONCO := preload("res://resources/props/tronco.tres")
const PROP_PIETRA := preload("res://resources/props/pietra.tres")
const NURAGHE_SCENE := preload("res://assets/models/Nuraghe_v01.glb")
const BOULDER_SCENE := preload("res://assets/models/env/Boulder_v01.glb")
const SASSO_SCENE := preload("res://assets/models/env/Sasso_v01.glb")
const FIUME_SHADER := preload("res://worlds/village/fiume.gdshader")
const TEX_GRASS := preload("res://assets/textures/ground/grass_ground_diff_1k.jpg")
const TEX_GRASS_NOR := preload("res://assets/textures/ground/grass_ground_nor_gl_1k.jpg")
const TEX_GRASS_ROUGH := preload("res://assets/textures/ground/grass_ground_rough_1k.jpg")
const TEX_ROCK := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const TEX_ROCK_NOR := preload("res://assets/textures/spiaggia/roccia_rosata_normal.jpg")
const TEX_ROCK_ROUGH := preload("res://assets/textures/spiaggia/roccia_rosata_rough.jpg")

const SPAWN := Vector3(0.0, 0.15, 12.0)
const STREAM_Z_SOUTH := 0.2
const STREAM_Z_NORTH := -2.2
const WATER_Y := -0.42
const CAVE_X0 := -9.5
const CAVE_X1 := -5.5
const CAVE_Z0 := 4.5
const CAVE_Z1 := 8.5
const CAVE_H := 2.8
const LOG_START := Vector3(0.0, 0.24, 2.6)
const STONE_START := Vector3(2.4, 0.32, -4.6)
const PLATE_POS := Vector3(2.2, 0.05, -6.8)
const GATE_Z := -9.0
const GOAL_POS := Vector3(0.0, 0.0, -13.5)
const STONES_X := -4.5

var goal_reached: bool = false

var _player: CharacterBody3D = null
var _mat_erba: StandardMaterial3D
var _mat_pietra: StandardMaterial3D
var _mat_pietra_scura: StandardMaterial3D
var _mat_legno: StandardMaterial3D
var _mat_acqua: ShaderMaterial
var _materiali_cache: Dictionary = {}
var _caduta_cooldown := 0.0
var _tronco: InteractiveProp
var _pietra: InteractiveProp
var _socket: ObjectSocket


func _ready() -> void:
	GameState.current_area = "playground"
	_materiali()
	_costruisci_ambiente()
	_costruisci_terreno()
	_costruisci_rocce_e_ostacoli()
	_costruisci_grotta()
	_costruisci_torce_e_oggetti()
	_costruisci_enigma()
	_costruisci_obiettivo()
	_costruisci_checkpoint()
	_costruisci_player()
	Ui.set_tool_hint("")
	Ui.show_hud()
	Ui.show_toast("Playground: esplora, supera il torrente, risolvi l'enigma")


func _materiali() -> void:
	_mat_erba = StandardMaterial3D.new()
	_mat_erba.albedo_texture = TEX_GRASS
	_mat_erba.albedo_color = Color(0.95, 0.98, 0.88)
	_mat_erba.normal_enabled = true
	_mat_erba.normal_texture = TEX_GRASS_NOR
	_mat_erba.roughness_texture = TEX_GRASS_ROUGH
	_mat_erba.roughness = 1.0
	_mat_erba.uv1_scale = Vector3(14.0, 14.0, 14.0)
	_mat_erba.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

	_mat_pietra = StandardMaterial3D.new()
	_mat_pietra.albedo_texture = TEX_ROCK
	_mat_pietra.albedo_color = Color(0.86, 0.80, 0.72)
	_mat_pietra.normal_enabled = true
	_mat_pietra.normal_texture = TEX_ROCK_NOR
	_mat_pietra.roughness_texture = TEX_ROCK_ROUGH
	_mat_pietra.roughness = 1.0
	_mat_pietra.uv1_scale = Vector3(1.6, 1.6, 1.6)
	_mat_pietra.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

	_mat_pietra_scura = _mat_pietra.duplicate() as StandardMaterial3D
	_mat_pietra_scura.albedo_color = Color(0.42, 0.38, 0.34)

	_mat_legno = StandardMaterial3D.new()
	_mat_legno.albedo_color = Color(0.44, 0.29, 0.16)
	_mat_legno.roughness = 0.85

	_mat_acqua = ShaderMaterial.new()
	_mat_acqua.shader = FIUME_SHADER


func _mat_colore(tinta: Color) -> StandardMaterial3D:
	var key := tinta.to_html()
	if _materiali_cache.has(key):
		return _materiali_cache[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = tinta
	m.roughness = 0.9
	_materiali_cache[key] = m
	return m


# ---------------------------------------------------------------- ambiente

func _costruisci_ambiente() -> void:
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.background_energy_multiplier = 1.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.55
	env.ambient_light_sky_contribution = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.68, 0.80, 0.90)
	env.fog_light_energy = 0.9
	env.fog_density = 0.0025
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.name = "Sole"
	sun.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	sun.light_energy = 1.25
	sun.light_color = Color(1.0, 0.95, 0.85)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55.0
	add_child(sun)


# ---------------------------------------------------------------- helper geometria

func _solid_box(nome: String, centro: Vector3, size: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, genitore: Node = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = nome
	body.position = centro
	body.rotation_degrees = rot_deg
	body.collision_layer = 1
	body.collision_mask = 0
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


func _cylinder_stone(nome: String, centro: Vector3, raggio: float, altezza: float, mat: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = nome
	body.position = centro
	body.collision_layer = 1
	body.collision_mask = 0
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


# ---------------------------------------------------------------- terreno e torrente

func _costruisci_terreno() -> void:
	# quota 0 = piano di calpestio; torrente scavato tra z = -2.2 e z = +0.2
	_solid_box("TerrenoSud", Vector3(0.0, -0.2, 8.1), Vector3(24.0, 0.4, 15.8), _mat_erba)
	_solid_box("TerrenoSud_Nord", Vector3(0.0, -0.2, -9.1), Vector3(24.0, 0.4, 13.8), _mat_erba)
	_solid_box("LettoTorrente", Vector3(0.0, -1.35, -1.0), Vector3(24.0, 0.4, 2.4), _mat_pietra_scura)
	# sponde rocciose visive
	_visual_box("SpondaSud", Vector3(0.0, -0.13, 0.18), Vector3(24.0, 0.28, 0.10), _mat_pietra)
	_visual_box("SpondaNord", Vector3(0.0, -0.13, -2.18), Vector3(24.0, 0.28, 0.10), _mat_pietra)
	# acqua corrente (shader del fiume)
	var piano := PlaneMesh.new()
	piano.size = Vector2(2.4, 32.0)
	piano.material = _mat_acqua
	var acqua := MeshInstance3D.new()
	acqua.name = "AcquaTorrente"
	acqua.mesh = piano
	acqua.position = Vector3(0.0, WATER_Y, -1.0)
	acqua.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	acqua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(acqua)

	# muri perimetrali di roccia (contenitivo, non si esce dal prato)
	_solid_box("LimiteOvest", Vector3(-12.2, 1.2, 0.0), Vector3(0.5, 2.4, 32.4), _mat_pietra_scura)
	_solid_box("LimiteEst", Vector3(12.2, 1.2, 0.0), Vector3(0.5, 2.4, 32.4), _mat_pietra_scura)
	_solid_box("LimiteSud", Vector3(0.0, 1.2, 16.2), Vector3(24.9, 2.4, 0.5), _mat_pietra_scura)
	_solid_box("LimiteNord", Vector3(0.0, 1.2, -16.2), Vector3(24.9, 2.4, 0.5), _mat_pietra_scura)

	# pietre di passaggio (percorso alternativo a ovest)
	var zs := [-0.35, -1.0, -1.65]
	for i in zs.size():
		_cylinder_stone("PietraPassaggio%d" % (i + 1), Vector3(STONES_X, -0.75, float(zs[i])), 0.46, 1.6, _mat_pietra)

	# nuraghe lontano come punto di interesse visivo (oltre il limite nord)
	var nur := NURAGHE_SCENE.instantiate() as Node3D
	if nur != null:
		nur.name = "NuragheLontano"
		nur.position = Vector3(0.0, 0.0, -22.0)
		nur.scale = Vector3.ONE * 1.3
		add_child(nur)


# ---------------------------------------------------------------- rocce, rampa, gradino

func _roccia_glb(nome: String, scena: PackedScene, pos: Vector3, scala: float, raggio: float, altezza: float) -> void:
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


func _costruisci_rocce_e_ostacoli() -> void:
	# rampa (19.4 gradi, percorribile) + piattaforma sopraelevata
	_solid_box("Rampa", Vector3(5.8, 0.48, 8.3), Vector3(2.2, 0.25, 3.606), _mat_pietra, Vector3(19.44, 0.0, 0.0))
	_solid_box("Piattaforma", Vector3(5.8, 1.075, 5.5), Vector3(3.0, 0.25, 2.2), _mat_pietra)
	# gradino basso (superabile col passo automatico)
	_solid_box("RocciaGradino", Vector3(3.6, 0.14, 10.8), Vector3(2.2, 0.28, 1.6), _mat_pietra)
	# rocce decorative con collisione, lontane dai percorsi principali
	_roccia_glb("RocciaOvest", BOULDER_SCENE, Vector3(-3.7, 0.0, 3.6), 1.0, 0.65, 1.0)
	_roccia_glb("RocciaEst", BOULDER_SCENE, Vector3(9.4, 0.0, 2.8), 1.15, 0.7, 1.0)
	_roccia_glb("RocciaNordOvest", BOULDER_SCENE, Vector3(-9.0, 0.0, -5.6), 1.25, 0.75, 1.1)
	_roccia_glb("RocciaNordEst", SASSO_SCENE, Vector3(7.2, 0.0, -6.2), 1.4, 0.55, 0.7)
	_roccia_glb("RocciaAngoloOvest", SASSO_SCENE, Vector3(-10.0, 0.0, 11.2), 1.3, 0.55, 0.7)
	_roccia_glb("RocciaAngoloEst", BOULDER_SCENE, Vector3(10.2, 0.0, 12.0), 1.1, 0.7, 1.0)


# ---------------------------------------------------------------- grotta attraversabile

func _costruisci_grotta() -> void:
	var grotta := Node3D.new()
	grotta.name = "Grotta"
	add_child(grotta)
	var muro_scuro := _mat_pietra_scura
	# pareti
	_solid_box("GrottaFondo", Vector3(-9.7, 1.4, 6.5), Vector3(0.4, 2.8, 4.8), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaNord", Vector3(-7.5, 1.4, 4.3), Vector3(4.8, 2.8, 0.4), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaSud", Vector3(-7.5, 1.4, 8.7), Vector3(4.8, 2.8, 0.4), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaIngressoBasso", Vector3(-5.5, 1.4, 5.0), Vector3(0.4, 2.8, 1.8), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaIngressoAlto", Vector3(-5.5, 1.4, 8.0), Vector3(0.4, 2.8, 1.8), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaArchitrave", Vector3(-5.5, 2.425, 6.5), Vector3(0.4, 0.75, 1.2), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaTetto", Vector3(-7.5, 3.0, 6.5), Vector3(4.8, 0.4, 4.8), muro_scuro, Vector3.ZERO, grotta)
	# pavimento interno più scuro (solo visivo)
	_visual_box("GrottaPavimento", Vector3(-7.5, 0.012, 6.5), Vector3(4.0, 0.02, 4.0), _mat_colore(Color(0.27, 0.24, 0.21)), Vector3.ZERO, grotta)

	# braciere infiammabile con piedistallo
	_solid_box("PiedistalloBraciere", Vector3(-8.4, 0.37, 7.4), Vector3(0.55, 0.74, 0.55), _mat_pietra_scura, Vector3.ZERO, grotta)
	var braciere := FlammableComponent.new()
	braciere.name = "Braciere"
	braciere.fuel_name = "braciere della grotta"
	braciere.position = Vector3(-8.4, 0.78, 7.4)
	grotta.add_child(braciere)

	# stele dipinta da osservare (elemento narrativo dichiaratamente di gioco)
	_visual_box("LastraStele", Vector3(-9.30, 1.15, 6.2), Vector3(0.12, 1.5, 1.0), _mat_pietra, Vector3.ZERO, grotta)
	_visual_box("FasciaOcraStele", Vector3(-9.22, 1.15, 6.2), Vector3(0.03, 1.2, 0.76), _mat_colore(Color(0.82, 0.62, 0.30)), Vector3.ZERO, grotta)
	var stele := InspectableComponent.new()
	stele.name = "Stele"
	stele.inspect_id = "pg.stele"
	stele.title = "Stele dipinta della grotta"
	stele.description = "Elemento narrativo inventato per il gioco: la fascia ocra ricorda le decorazioni dipinte delle domus de janas, ma questa stele non riproduce un reperto reale specifico. L'acqua del torrente qui fuori era un bene prezioso per la vita del villaggio nuragico."
	stele.reward_key = "pg.scoperta_stele"
	stele.reward_xp = 50
	stele.unlock_content_id = "content.acqua_nuragica"
	stele.position = Vector3(-9.05, 1.15, 6.2)
	grotta.add_child(stele)


# ---------------------------------------------------------------- torcia, tronco, pietra, socket

func _costruisci_torce_e_oggetti() -> void:
	# sostegno e torcia raccoglibile
	_visual_box("SostegnoTorcia", Vector3(1.8, 0.5, 10.2), Vector3(0.16, 1.0, 0.16), _mat_legno)
	var torcia := ToolComponent.new()
	torcia.name = "Torcia"
	torcia.tool_id = "torcia"
	torcia.display_name = "Torcia"
	torcia.position = Vector3(1.8, 0.55, 10.2)
	add_child(torcia)

	# tronco spostabile/galleggiante (RigidBody3D con dati dichiarativi)
	_tronco = InteractiveProp.new()
	_tronco.name = "Tronco"
	_tronco.data = PROP_TRONCO
	_tronco.position = LOG_START
	_tronco.collision_layer = 1
	_tronco.collision_mask = 1
	_tronco.mass = 14.0
	_tronco.linear_damp = 0.15
	_tronco.angular_damp = 1.0
	var cs_t := CollisionShape3D.new()
	cs_t.name = "Shape"
	var bs_t := BoxShape3D.new()
	bs_t.size = Vector3(0.55, 0.38, 2.9)
	cs_t.shape = bs_t
	_tronco.add_child(cs_t)
	var mesh_t := MeshInstance3D.new()
	mesh_t.name = "Mesh"
	var cyl_t := CylinderMesh.new()
	cyl_t.top_radius = 0.22
	cyl_t.bottom_radius = 0.22
	cyl_t.height = 2.9
	cyl_t.radial_segments = 14
	mesh_t.mesh = cyl_t
	mesh_t.material_override = _mat_legno
	mesh_t.rotation_degrees.x = 90.0
	_tronco.add_child(mesh_t)
	add_child(_tronco)

	# pietra trasportabile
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

	# alloggiamento del tronco nel torrente: diventa un ponte calpestabile
	_socket = ObjectSocket.new()
	_socket.name = "PonteTronco"
	_socket.position = Vector3(0.0, 0.02, -1.0)
	_socket.accepted_ids = ["pg_tronco"]
	_socket.snap_to_socket = true
	_socket.lock_object = true
	var cs_s := CollisionShape3D.new()
	cs_s.name = "Shape"
	var bs_s := BoxShape3D.new()
	bs_s.size = Vector3(2.0, 1.2, 2.3)
	cs_s.shape = bs_s
	_socket.add_child(cs_s)
	add_child(_socket)


# ---------------------------------------------------------------- enigma: piastra, cancello, puzzle manager

func _costruisci_enigma() -> void:
	var muro := _mat_pietra_scura
	_solid_box("MuroCancelloSx", Vector3(-6.55, 1.5, GATE_Z), Vector3(10.9, 3.0, 0.8), muro)
	_solid_box("MuroCancelloDx", Vector3(6.55, 1.5, GATE_Z), Vector3(10.9, 3.0, 0.8), muro)
	_solid_box("ArchitraveCancello", Vector3(0.0, 2.65, GATE_Z), Vector3(2.2, 0.7, 0.8), muro)

	var cancello := DoorController.new()
	cancello.name = "Cancello"
	cancello.position = Vector3(0.0, 0.0, GATE_Z)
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
	bs_c.size = Vector3(2.18, 2.3, 0.35)
	cs_c.shape = bs_c
	cs_c.position = Vector3(0.0, 1.15, 0.0)
	corpo.add_child(cs_c)
	var mesh_c := MeshInstance3D.new()
	mesh_c.name = "Mesh"
	var bm_c := BoxMesh.new()
	bm_c.size = Vector3(2.18, 2.3, 0.35)
	mesh_c.mesh = bm_c
	mesh_c.material_override = _mat_colore(Color(0.38, 0.27, 0.16))
	mesh_c.position = Vector3(0.0, 1.15, 0.0)
	corpo.add_child(mesh_c)
	cancello.add_child(corpo)
	add_child(cancello)

	var piastra := PressurePlate.new()
	piastra.name = "Pressione"
	piastra.required_weight = 7.0
	piastra.check_interval = 0.05
	piastra.position = PLATE_POS
	add_child(piastra)

	var enigma := PuzzleManager.new()
	enigma.name = "Enigma"
	enigma.puzzle_id = "playground_pressione"
	enigma.title = "La pietra sulla piastra"
	enigma.reward_xp = 200
	enigma.plate_path = NodePath("../Pressione")
	enigma.door_path = NodePath("../Cancello")
	add_child(enigma)


# ---------------------------------------------------------------- obiettivo e checkpoint

func _costruisci_obiettivo() -> void:
	var ob := Area3D.new()
	ob.name = "Obiettivo"
	ob.position = Vector3(GOAL_POS.x, 1.1, GOAL_POS.z)
	ob.collision_layer = 0
	ob.collision_mask = 1
	ob.monitoring = true
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var bs := BoxShape3D.new()
	bs.size = Vector3(3.6, 2.2, 2.0)
	cs.shape = bs
	ob.add_child(cs)
	ob.body_entered.connect(_on_obiettivo_body_entered)
	add_child(ob)

	# pedana e segnale luminoso dell'obiettivo
	_cylinder_stone("PedanaObiettivo", Vector3(GOAL_POS.x, 0.08, GOAL_POS.z), 0.95, 0.16, _mat_pietra)
	var mat_oro := StandardMaterial3D.new()
	mat_oro.albedo_color = Color(1.0, 0.82, 0.35)
	mat_oro.emission_enabled = true
	mat_oro.emission = Color(1.0, 0.75, 0.25)
	mat_oro.emission_energy_multiplier = 1.3
	var colonna := MeshInstance3D.new()
	colonna.name = "SegnaleObiettivo"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.10
	cyl.bottom_radius = 0.18
	cyl.height = 2.0
	colonna.mesh = cyl
	colonna.material_override = mat_oro
	colonna.position = Vector3(GOAL_POS.x, 1.1, GOAL_POS.z)
	add_child(colonna)
	var luce := OmniLight3D.new()
	luce.name = "LuceObiettivo"
	luce.position = Vector3(GOAL_POS.x, 1.8, GOAL_POS.z)
	luce.light_color = Color(1.0, 0.80, 0.40)
	luce.light_energy = 1.6
	luce.omni_range = 6.0
	luce.shadow_enabled = false
	add_child(luce)


func _on_obiettivo_body_entered(body: Node) -> void:
	if goal_reached:
		return
	if not body.is_in_group("player"):
		return
	goal_reached = true
	GameState.award_once("playground.obiettivo", 100)
	Ui.show_toast("Obiettivo raggiunto! Playground completato (+100 XP)")
	goal_completed.emit()


func _costruisci_checkpoint() -> void:
	var cp := CheckpointComponent.new()
	cp.name = "CheckpointSpondaNord"
	cp.checkpoint_id = "playground_sponda_nord"
	cp.one_shot = false
	cp.position = Vector3(0.0, 0.02, -3.2)
	cp.respawn_offset = Vector3(0.0, 0.14, 0.0)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var bs := BoxShape3D.new()
	bs.size = Vector3(20.0, 2.0, 1.2)
	cs.shape = bs
	cs.position = Vector3(0.0, 1.0, 0.0)
	cp.add_child(cs)
	add_child(cp)


func _costruisci_player() -> void:
	_player = PLAYER_SCENE.instantiate() as CharacterBody3D
	if _player == null:
		return
	_player.name = "Player"
	_player.position = SPAWN
	_player.set("yaw", 0.0)
	var vis := _player.get_node_or_null("Visual") as Node3D
	if vis != null:
		vis.rotation.y = 0.0
	add_child(_player)
	if _player.has_method("imposta_checkpoint"):
		_player.call("imposta_checkpoint", SPAWN + Vector3(0.0, 0.05, 0.0), 0.0)
	if _player.has_method("segna_checkpoint_id"):
		_player.call("segna_checkpoint_id", "playground_start")


func _physics_process(delta: float) -> void:
	if _caduta_cooldown > 0.0:
		_caduta_cooldown -= delta
	if _player == null or not is_instance_valid(_player):
		return
	if _caduta_cooldown > 0.0:
		return
	var p := _player.global_position
	if p.y < -0.75 and p.y > -4.0 and p.z > STREAM_Z_NORTH - 0.15 and p.z < STREAM_Z_SOUTH + 0.15 and absf(p.x) < 13.0:
		_caduta_cooldown = 0.7
		if _player.has_method("respawn_at_checkpoint"):
			_player.call("respawn_at_checkpoint")
		Ui.show_toast("Sei caduto nel torrente! Riprova dal checkpoint.")


# ---------------------------------------------------------------- API per test / documentazione

func is_inside_interior(pos_globale: Vector3) -> bool:
	return pos_globale.x >= CAVE_X0 and pos_globale.x <= CAVE_X1 and pos_globale.z >= CAVE_Z0 and pos_globale.z <= CAVE_Z1 and pos_globale.y >= -0.2 and pos_globale.y <= CAVE_H + 0.4


func get_spawn_point() -> Vector3:
	return SPAWN


func get_tronco() -> InteractiveProp:
	return _tronco


func get_pietra() -> InteractiveProp:
	return _pietra


func get_socket() -> ObjectSocket:
	return _socket
