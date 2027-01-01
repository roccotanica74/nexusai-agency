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
const ANIMALS := {
	"Pecora": preload("res://assets/models/animali/ANI001_sheep.glb"),
	"Muflone": preload("res://assets/models/animali/ANI002_mouflon.glb"),
	"Cinghiale": preload("res://assets/models/animali/ANI003_boar.glb"),
	"Cervo": preload("res://assets/models/animali/ANI004_deer.glb"),
}
const PERSONAGGI := {
	"Capotribu": preload("res://assets/models/personaggi/Capotribu_nuragico.glb"),
	"Pastore": preload("res://assets/models/personaggi/Pastore_antico.glb"),
	"Contadino": preload("res://assets/models/personaggi/Contadino_nuragico.glb"),
	"Artigiana": preload("res://assets/models/personaggi/Artigiana_ceramica.glb"),
	"Pellegrino": preload("res://assets/models/personaggi/Pellegrino_nuragico.glb"),
	"Arciere": preload("res://assets/models/personaggi/Arciere_mediterraneo.glb"),
	"Tessitrice": preload("res://assets/models/personaggi/Tessitrice_sarda.glb"),
	"Sacerdotessa": preload("res://assets/models/personaggi/Sacerdotessa_nuragica.glb"),
	"Suonatore": preload("res://assets/models/personaggi/Suonatore_sardo.glb"),
	"DonnaOfferente": preload("res://assets/models/personaggi/Donna_offerente.glb"),
}
const PROPS_EXTRA := {
	"Bersaglio": preload("res://assets/models/props/Bersaglio_v01.glb"),
	"Bronzetto": preload("res://assets/models/props/Bronzetto_v01.glb"),
	"Ciotola": preload("res://assets/models/props/Ciotola_offerta_v01.glb"),
	"FascioGrano": preload("res://assets/models/props/Fascio_grano_v01.glb"),
	"FusoLana": preload("res://assets/models/props/Fuso_lana_v01.glb"),
}
const TOOL_PICKUPS := [
	{"id": "vaso", "pos": Vector3(-3.85, 0.57, 10.52), "rot": Vector3(0.0, 0.0, 0.0)},
	{"id": "cesta", "pos": Vector3(-3.00, 0.57, 10.52), "rot": Vector3(0.0, 0.0, 0.0)},
	{"id": "sacca", "pos": Vector3(-2.15, 0.57, 10.52), "rot": Vector3(0.0, 0.0, 0.0)},
	{"id": "martello", "pos": Vector3(-3.85, 0.57, 10.05), "rot": Vector3(0.0, 0.0, -8.0)},
	{"id": "ascia", "pos": Vector3(-3.00, 0.57, 10.05), "rot": Vector3(0.0, 0.0, -8.0)},
	{"id": "corda", "pos": Vector3(-2.15, 0.57, 10.05), "rot": Vector3(0.0, 0.0, 0.0)},
	{"id": "arco", "pos": Vector3(-4.25, 0.05, 9.95), "rot": Vector3(0.0, 0.0, 0.0)},
	{"id": "tavola", "pos": Vector3(4.30, 0.06, 11.55), "rot": Vector3(0.0, 25.0, 0.0)},
	{"id": "bastone", "pos": Vector3(4.30, 0.06, 12.40), "rot": Vector3(0.0, 25.0, 0.0)},
	{"id": "pagnotta", "pos": Vector3(-3.85, 0.57, 9.80), "rot": Vector3(0.0, 0.0, 0.0)},
	{"id": "formaggio", "pos": Vector3(-3.00, 0.57, 9.80), "rot": Vector3(0.0, 0.0, 0.0)},
	{"id": "banchetto", "pos": Vector3(-2.15, 0.57, 9.80), "rot": Vector3(0.0, 0.0, 0.0)},
	{"id": "borraccia", "pos": Vector3(-1.55, 0.57, 10.30), "rot": Vector3(0.0, 0.0, 0.0)},
]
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
## Grotta sulla sponda nord, lungo il sentiero tra torrente e passaggio.
const CAVE_X0 := -10.2
const CAVE_X1 := -6.2
const CAVE_Z0 := -8.2
const CAVE_Z1 := -4.2
const CAVE_H := 2.8
const CAVE_CENTRO_X := -8.2
const CAVE_CENTRO_Z := -6.2
const LOG_START := Vector3(0.0, 0.24, 2.6)
const STONE_START := Vector3(2.4, 0.32, -4.6)
const PLATE_POS := Vector3(2.2, 0.05, -6.8)
const GATE_Z := -9.0
const SPRING_POS := Vector3(0.0, 0.0, -13.5)
const GOAL_POS := SPRING_POS
const SHORTCUT_POS := Vector3(8.0, 0.0, -1.0)
const STONES_X := -4.5
const MAIN_QUEST := "prova_capotribu"

var goal_reached: bool = false

var _player: CharacterBody3D = null
var _mat_erba: StandardMaterial3D
var _mat_pietra: StandardMaterial3D
var _mat_pietra_scura: StandardMaterial3D
var _mat_legno: StandardMaterial3D
var _mat_acqua: ShaderMaterial
var _materiali_cache: Dictionary = {}
var _caduta_cooldown := 0.0
var _audio_timer := 0.0
var _audio_bersaglio: InteractionAudioComponent = null
var _tronco: InteractiveProp
var _pietra: InteractiveProp
var _socket: ObjectSocket
var _braciere: FlammableComponent = null
var _ponte_scorciatoia: StaticBody3D = null
var _scorciatoia_aperta := false
var _sorgente: Node3D = null
var _sorgente_fonte: WaterSourceComponent = null
var _pietra_reset_cooldown := 0.0


func _ready() -> void:
	GameState.current_area = "playground"
	Ui.nascondi_caricamento()
	add_to_group("interno_ambienti")
	_materiali()
	_costruisci_ambiente()
	_costruisci_terreno()
	_costruisci_sentiero_naturale()
	_costruisci_rocce_e_ostacoli()
	_costruisci_grotta()
	PintadereMondo.popola_interno(self, [
		Vector3(CAVE_CENTRO_X + 0.6, 0.05, CAVE_CENTRO_Z),
		Vector3(CAVE_CENTRO_X - 0.5, 0.05, CAVE_CENTRO_Z + 1.2),
	])
	_costruisci_torce_e_oggetti()
	_costruisci_strumenti()
	_costruisci_animali()
	_costruisci_personaggi()
	_costruisci_oggetti_extra()
	_costruisci_attivita_6b()
	_costruisci_enigma()
	_costruisci_scorciatoia()
	_costruisci_sorgente()
	_costruisci_checkpoint()
	_costruisci_player()
	if Quests != null and not Quests.quest_state_changed.is_connected(_on_quest_state_changed):
		Quests.quest_state_changed.connect(_on_quest_state_changed)
	if Quests != null and not Quests.quest_accepted.is_connected(_on_quest_accepted):
		Quests.quest_accepted.connect(_on_quest_accepted)
	if Quests != null:
		Quests.sync_with_world()
	_ripristina_stato_missione()
	AudioManager.set_interno(false)
	AudioManager.set_area("playground")
	AudioManager.set_zone("playground")
	AudioManager.set_ambience("prato")
	if get_node_or_null("Pioggia") == null:
		var pioggia := Pioggia.new() as Node3D
		pioggia.name = "Pioggia"
		add_child(pioggia)
	Ui.set_tool_hint("")
	Ui.show_hud()
	Ui.show_toast("Il villaggio ha bisogno d'acqua: parla con il Capotribu")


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
	if mat == _mat_erba:
		body.set_meta("superficie_audio", "erba")
	elif mat == _mat_legno:
		body.set_meta("superficie_audio", "legno")
	else:
		body.set_meta("superficie_audio", "pietra")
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
	# sorgente d'acqua per gli strumenti (Vaso)
	var fonte := WaterSourceComponent.new()
	fonte.name = "AcquaFonte"
	fonte.water_name = "torrente"
	fonte.position = Vector3(0.0, WATER_Y, -1.0)
	var cs_f := CollisionShape3D.new()
	cs_f.name = "Shape"
	var bs_f := BoxShape3D.new()
	bs_f.size = Vector3(24.0, 1.0, 2.4)
	cs_f.shape = bs_f
	fonte.add_child(cs_f)
	add_child(fonte)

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


func _costruisci_sentiero_naturale() -> void:
	# Breve sentiero di terra battuta tra il torrente, la grotta e la sorgente.
	# Solo visivo (nessuna collisione): non ostacola movimento o animali.
	_add_sentiero_visivo("SentieroGrotta", [
		Vector2(0.2, -2.7), Vector2(-1.8, -3.4), Vector2(-3.8, -4.6),
		Vector2(-5.2, -5.6), Vector2(-5.9, -6.2),
	], 1.05, Color(0.56, 0.46, 0.31))
	_add_sentiero_visivo("SentieroSorgente", [
		Vector2(0.0, -9.5), Vector2(0.15, -10.8), Vector2(0.0, -12.1),
	], 1.15, Color(0.56, 0.46, 0.31))
	_add_sentiero_visivo("SentieroScorciatoia", [
		Vector2(8.0, -9.4), Vector2(8.0, -7.0), Vector2(8.0, -4.0),
		Vector2(8.0, -2.4), Vector2(8.0, 0.3), Vector2(7.2, 2.4),
	], 0.95, Color(0.54, 0.44, 0.30))


func _add_sentiero_visivo(nome: String, punti: Array, larghezza: float, colore: Color) -> void:
	var mat := _mat_colore(colore)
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
		mesh.material_override = mat
		mesh.position = Vector3(centro.x, 0.018, centro.y)
		mesh.rotation.y = atan2(diff.x, diff.y)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mesh)


func _costruisci_rocce_e_ostacoli() -> void:
	# rampa (19.4 gradi, percorribile) + piattaforma sopraelevata
	_solid_box("Rampa", Vector3(5.8, 0.48, 8.3), Vector3(2.2, 0.25, 3.606), _mat_pietra, Vector3(19.44, 0.0, 0.0))
	_solid_box("Piattaforma", Vector3(5.8, 1.075, 5.5), Vector3(3.0, 0.25, 2.2), _mat_pietra)
	# gradino basso (superabile col passo automatico)
	_solid_box("RocciaGradino", Vector3(3.6, 0.14, 10.8), Vector3(2.2, 0.28, 1.6), _mat_pietra)
	# rocce decorative con collisione, lontane dai percorsi principali
	_roccia_glb("RocciaOvest", BOULDER_SCENE, Vector3(-3.7, 0.0, 3.6), 1.0, 0.65, 1.0)
	_roccia_glb("RocciaEst", BOULDER_SCENE, Vector3(9.4, 0.0, 2.8), 1.15, 0.7, 1.0)
	_roccia_glb("RocciaNordOvest", BOULDER_SCENE, Vector3(-11.0, 0.0, -2.9), 1.05, 0.65, 1.0)
	_roccia_glb("RocciaNordEst", SASSO_SCENE, Vector3(10.5, 0.0, -6.2), 1.4, 0.55, 0.7)
	_roccia_glb("RocciaAngoloOvest", SASSO_SCENE, Vector3(-10.0, 0.0, 11.2), 1.3, 0.55, 0.7)
	_roccia_glb("RocciaAngoloEst", BOULDER_SCENE, Vector3(10.2, 0.0, 12.0), 1.1, 0.7, 1.0)


# ---------------------------------------------------------------- grotta attraversabile

func _costruisci_grotta() -> void:
	# Grotta sulla sponda nord: il sentiero dal torrente porta qui, poi si esce
	# verso la piastra/cancello e la sorgente. La stele e' un elemento narrativo
	# dichiaratamente di gioco, distinto dai reperti archeologici documentati.
	var grotta := Node3D.new()
	grotta.name = "Grotta"
	add_child(grotta)
	var cx := CAVE_CENTRO_X
	var cz := CAVE_CENTRO_Z
	var muro_scuro := _mat_pietra_scura
	# pareti (ingresso sul lato est, varco z tra cz-0.6 e cz+0.6)
	_solid_box("GrottaFondo", Vector3(cx - 2.2, 1.4, cz), Vector3(0.4, 2.8, 4.8), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaNord", Vector3(cx, 1.4, cz - 2.2), Vector3(4.8, 2.8, 0.4), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaSud", Vector3(cx, 1.4, cz + 2.2), Vector3(4.8, 2.8, 0.4), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaIngressoBasso", Vector3(cx + 2.0, 1.4, cz - 1.5), Vector3(0.4, 2.8, 1.8), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaIngressoAlto", Vector3(cx + 2.0, 1.4, cz + 1.5), Vector3(0.4, 2.8, 1.8), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaArchitrave", Vector3(cx + 2.0, 2.425, cz), Vector3(0.4, 0.75, 1.2), muro_scuro, Vector3.ZERO, grotta)
	_solid_box("GrottaTetto", Vector3(cx, 3.0, cz), Vector3(4.8, 0.4, 4.8), muro_scuro, Vector3.ZERO, grotta)
	# pavimento interno più scuro e calpestabile (superficie pietra per i passi)
	_solid_box("GrottaPavimento", Vector3(cx, 0.01, cz), Vector3(4.0, 0.02, 4.0), _mat_colore(Color(0.27, 0.24, 0.21)), Vector3.ZERO, grotta)

	# braciere infiammabile con piedistallo (accensione graduale, particelle, luce)
	_solid_box("PiedistalloBraciere", Vector3(cx - 0.9, 0.37, cz + 0.9), Vector3(0.55, 0.74, 0.55), _mat_pietra_scura, Vector3.ZERO, grotta)
	_braciere = FlammableComponent.new()
	_braciere.name = "Braciere"
	_braciere.fuel_name = "braciere della grotta"
	_braciere.objective_id = "braciere_grotta"
	_braciere.light_energy = 3.2
	_braciere.light_range = 8.0
	_braciere.position = Vector3(cx - 0.9, 0.78, cz + 0.9)
	_braciere.ignited.connect(_on_braciere_acceso)
	grotta.add_child(_braciere)

	# stele dipinta da osservare (elemento narrativo dichiaratamente di gioco)
	_visual_box("LastraStele", Vector3(cx - 1.8, 1.15, cz - 0.3), Vector3(0.12, 1.5, 1.0), _mat_pietra, Vector3.ZERO, grotta)
	_visual_box("FasciaOcraStele", Vector3(cx - 1.72, 1.15, cz - 0.3), Vector3(0.03, 1.2, 0.76), _mat_colore(Color(0.82, 0.62, 0.30)), Vector3.ZERO, grotta)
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


# ---------------------------------------------------------------- torcia, tronco, pietra, socket

func _costruisci_torce_e_oggetti() -> void:
	# sostegno e torcia raccoglibile
	_visual_box("SostegnoTorcia", Vector3(1.8, 0.5, 10.2), Vector3(0.16, 1.0, 0.16), _mat_legno)
	var torcia := ToolComponent.new()
	torcia.name = "Torcia"
	torcia.tool_id = "torcia"
	torcia.display_name = "Torcia"
	torcia.position = Vector3(1.8, 1.0, 10.2)
	add_child(torcia)

	# tronco spostabile/galleggiante (RigidBody3D con dati dichiarativi)
	_tronco = InteractiveProp.new()
	_tronco.name = "Tronco"
	_tronco.data = PROP_TRONCO
	_tronco.position = LOG_START
	_tronco.set_meta("superficie_audio", "legno")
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


func _costruisci_strumenti() -> void:
	# banco di legno con gli strumenti raccoglibili (icone e modelli reali)
	_solid_box("BancoStrumenti", Vector3(-2.90, 0.275, 10.30), Vector3(3.3, 0.55, 1.1), _mat_legno)
	for voce in TOOL_PICKUPS:
		var id: String = str(voce["id"])
		var tc := ToolComponent.new()
		tc.name = "Strumento_" + id
		tc.tool_id = id
		tc.display_name = ToolCatalog.display_name(id)
		tc.position = voce["pos"]
		tc.visual_rotation_deg = voce["rot"]
		tc.area_height = 0.35
		if id == "tavola":
			tc.visual_scale = 0.5
		add_child(tc)
	# piccolo cartello all'ingresso del banco
	_visual_box("CartelloStrumenti", Vector3(-4.65, 0.55, 10.30), Vector3(0.10, 0.75, 0.55), _mat_legno)
	_visual_box("PiedistalloCartello", Vector3(-4.65, 0.20, 10.30), Vector3(0.10, 0.40, 0.10), _mat_legno)


func _costruisci_animali() -> void:
	var posizioni := {
		"Pecora": Vector3(8.4, 0.0, 7.2),
		"Muflone": Vector3(9.4, 0.0, 9.2),
		"Cinghiale": Vector3(-4.2, 0.0, -4.4),
		"Cervo": Vector3(9.6, 0.0, -4.9),
	}
	var raggi := {"Pecora": 2.0, "Muflone": 2.2, "Cinghiale": 1.8, "Cervo": 2.8}
	var velocita := {"Pecora": 0.55, "Muflone": 0.65, "Cinghiale": 0.62, "Cervo": 0.75}
	for nome in ANIMALS.keys():
		var a := AnimalActor.new()
		a.name = "Animale_" + str(nome)
		a.animal_id = str(nome).to_lower()
		a.model_scene = ANIMALS[nome]
		a.position = posizioni[nome]
		a.wander_radius = float(raggi.get(nome, 1.2))
		a.move_speed = float(velocita.get(nome, 0.3))
		a.rotation.y = 0.0
		add_child(a)


func _costruisci_personaggi() -> void:
	var capo := QuestNPC.new()
	capo.name = "NPC_Capotribu"
	capo.npc_id = "capotribu"
	capo.display_name = "Capotribu nuragico"
	capo.model_scene = PERSONAGGI["Capotribu"]
	capo.body_height = 1.62
	capo.quest_offer_id = "prova_capotribu"
	capo.dialogue_text = "Piccolo esploratore, il nostro villaggio ha bisogno di te! L'acqua buona viene da una sorgente oltre il torrente, ma il passaggio e' bloccato. Prendi la torcia e il vaso nuragico dal banco degli strumenti qui vicino, trova il modo di attraversare il torrente, libera il passaggio e riempi il vaso alla sorgente. Poi torna da me con l'acqua!"
	capo.active_text = "Il villaggio aspetta l'acqua della sorgente."
	capo.delivery_text = "Hai riportato l'acqua della sorgente! Consegnala a me: con questa acqua il villaggio e i suoi campi torneranno a vivere."
	capo.completed_text = "Grazie, Custode della sorgente! Hai dimostrato coraggio, ingegno e rispetto per l'acqua: il villaggio non dimentichera' la tua impresa."
	capo.position = Vector3(-2.4, 0.0, 8.4)
	add_child(capo)

	var pastore := QuestNPC.new()
	pastore.name = "NPC_Pastore"
	pastore.npc_id = "pastore"
	pastore.display_name = "Pastore antico"
	pastore.model_scene = PERSONAGGI["Pastore"]
	pastore.body_height = 1.58
	pastore.quest_offer_id = "pastore_recinto"
	pastore.dialogue_text = "La staccionata del mio recinto si e' rotta e le pecore sono curiose. Mi aiuti a ripararla con il martello e a salutarle?"
	pastore.active_text = "La staccionata e le mie pecore ti aspettano."
	pastore.completed_text = "Il recinto e' di nuovo sicuro e le pecore ti hanno preso in simpatia. Grazie!"
	pastore.position = Vector3(-7.8, 0.0, 12.4)
	add_child(pastore)

	var contadino := QuestNPC.new()
	contadino.name = "NPC_Contadino"
	contadino.npc_id = "contadino"
	contadino.display_name = "Contadino nuragico"
	contadino.model_scene = PERSONAGGI["Contadino"]
	contadino.body_height = 1.55
	contadino.quest_offer_id = "contadino_raccolto"
	contadino.dialogue_text = "Il grano e' maturo e devo finire il raccolto. Prendi la Cesta dal banco e raccogli due fasci dal covone vicino a me."
	contadino.active_text = "Il covone di grano aspetta la tua cesta."
	contadino.completed_text = "Grazie! Con il tuo raccolto il villaggio avra' pane per tutti."
	contadino.position = Vector3(7.0, 0.0, 13.8)
	add_child(contadino)

	var artigiana := QuestNPC.new()
	artigiana.name = "NPC_Artigiana"
	artigiana.npc_id = "artigiana"
	artigiana.display_name = "Artigiana della ceramica"
	artigiana.model_scene = PERSONAGGI["Artigiana"]
	artigiana.body_height = 1.52
	artigiana.quest_offer_id = "artigiana_forno"
	artigiana.dialogue_text = "Modello l'argilla e la cuocio nel forno: mi serve legna per il fuoco! Prendi l'Ascia e taglia tre legna dal ceppo vicino al banco."
	artigiana.active_text = "Il ceppo di legna e' vicino al banco degli strumenti."
	artigiana.completed_text = "Con questa legna il forno scottera' e i vasi saranno perfetti. Grazie!"
	artigiana.position = Vector3(-5.0, 0.0, 13.8)
	add_child(artigiana)

	var pellegrino := QuestNPC.new()
	pellegrino.name = "NPC_Pellegrino"
	pellegrino.npc_id = "pellegrino"
	pellegrino.display_name = "Pellegrino nuragico"
	pellegrino.model_scene = PERSONAGGI["Pellegrino"]
	pellegrino.body_height = 1.56
	pellegrino.dialogue_text = "Cammino tra i villaggi portando notizie e piccoli doni. Anche tu sei un viaggiatore curioso!"
	pellegrino.position = Vector3(1.6, 0.0, 15.1)
	add_child(pellegrino)

	var arciere := QuestNPC.new()
	arciere.name = "NPC_Arciere"
	arciere.npc_id = "arciere"
	arciere.display_name = "Arciere mediterraneo"
	arciere.model_scene = PERSONAGGI["Arciere"]
	arciere.body_height = 1.58
	arciere.quest_offer_id = "arciere_bersaglio"
	arciere.dialogue_text = "Prendi l'arco dal banco degli strumenti e allenati sul bersaglio vicino al muro: colpiscilo due volte con R."
	arciere.active_text = "Il bersaglio e' a ovest di qui: mira con il personaggio e scocca con R."
	arciere.completed_text = "Bel tiro! Hai l'occhio dell'arciere, giovane esploratore."
	arciere.position = Vector3(8.8, 0.0, 13.6)
	add_child(arciere)

	var tessitrice := QuestNPC.new()
	tessitrice.name = "NPC_Tessitrice"
	tessitrice.npc_id = "tessitrice"
	tessitrice.display_name = "Tessitrice sarda"
	tessitrice.model_scene = PERSONAGGI["Tessitrice"]
	tessitrice.body_height = 1.52
	tessitrice.quest_offer_id = "tessitrice_fuso"
	tessitrice.dialogue_text = "Filo la lana con il fuso e tesso coperte per le notti fredde. Osserva il fuso con il gomitolo sul prato vicino a me."
	tessitrice.active_text = "Il fuso con la lana e' sul prato, poco a nord di me."
	tessitrice.completed_text = "Hai visto come si fila la lana! Con il fuso nascono coperte e vestiti."
	tessitrice.position = Vector3(-8.8, 0.0, 14.4)
	add_child(tessitrice)

	var sacerdotessa := QuestNPC.new()
	sacerdotessa.name = "NPC_Sacerdotessa"
	sacerdotessa.npc_id = "sacerdotessa"
	sacerdotessa.display_name = "Sacerdotessa nuragica"
	sacerdotessa.model_scene = PERSONAGGI["Sacerdotessa"]
	sacerdotessa.body_height = 1.55
	sacerdotessa.quest_offer_id = "sacerdotessa_offerta"
	sacerdotessa.dialogue_text = "Le offerte e i bronzetti accompagnano i riti del villaggio. Osserva la ciotola vicino a me e cerca il bronzetto nella grotta, oltre il torrente."
	sacerdotessa.active_text = "La ciotola e' qui vicino; il bronzetto riposa nella grotta sulla sponda nord del torrente."
	sacerdotessa.completed_text = "Gli oggetti delle offerte raccontano la fede del villaggio. Grazie per averli osservati con cura."
	sacerdotessa.position = Vector3(5.2, 0.0, 13.1)
	add_child(sacerdotessa)

	var suonatore := QuestNPC.new()
	suonatore.name = "NPC_Suonatore"
	suonatore.npc_id = "suonatore"
	suonatore.display_name = "Suonatore sardo"
	suonatore.model_scene = PERSONAGGI["Suonatore"]
	suonatore.body_height = 1.52
	suonatore.dialogue_text = "Le launeddas suonano per le feste e per il lavoro nei campi. La musica unisce il villaggio!"
	suonatore.position = Vector3(-2.6, 0.0, 15.1)
	add_child(suonatore)

	var offerente := QuestNPC.new()
	offerente.name = "NPC_DonnaOfferente"
	offerente.npc_id = "donna_offerente"
	offerente.display_name = "Donna offerente"
	offerente.model_scene = PERSONAGGI["DonnaOfferente"]
	offerente.body_height = 1.53
	offerente.dialogue_text = "Porto un'offerta di ringraziamento per il raccolto e per l'acqua del torrente. Ogni gesto quotidiano racconta la vita del villaggio."
	offerente.position = Vector3(-6.4, 0.0, 10.2)
	add_child(offerente)


func _costruisci_oggetti_extra() -> void:
	# bersaglio per l'Arco
	var bersaglio := TargetComponent.new()
	bersaglio.name = "Bersaglio"
	bersaglio.position = Vector3(4.5, 0.0, 14.6)
	var modello_b := PROPS_EXTRA["Bersaglio"].instantiate() as Node3D
	if modello_b != null:
		modello_b.name = "Modello"
		bersaglio.add_child(modello_b)
	var cs_b := CollisionShape3D.new()
	cs_b.name = "Shape"
	var bs_b := BoxShape3D.new()
	bs_b.size = Vector3(0.92, 0.92, 0.18)
	cs_b.shape = bs_b
	cs_b.position = Vector3(0.0, 1.32, 0.0)
	bersaglio.add_child(cs_b)
	_audio_bersaglio = InteractionAudioComponent.new()
	_audio_bersaglio.name = "AudioBersaglio"
	_audio_bersaglio.sound_id = "target_hit"
	_audio_bersaglio.bus = "SFX"
	_audio_bersaglio.priority = 2
	_audio_bersaglio.cooldown = 0.1
	_audio_bersaglio.volume_db = -1.0
	bersaglio.add_child(_audio_bersaglio)
	bersaglio.target_hit.connect(_on_bersaglio_colpito)
	add_child(bersaglio)

	# oggetti di scena / missione osservabili
	_aggiungi_oggetto_osservabile("CiotolaOfferta", PROPS_EXTRA["Ciotola"], Vector3(5.9, 0.0, 13.0), 1.0, 0.0,
		"pg.ciotola", "Ciotola di offerta",
		"Oggetto narrativo di gioco: una ciotola bronzea per le offerte al santuario. Le ciotole e i bronzetti votivi sono documentati nella Sardegna nuragica; questa e' una ricostruzione stilizzata, non un reperto specifico.",
		"pg.scoperta_ciotola", 50)
	_aggiungi_oggetto_osservabile("FascioGrano", PROPS_EXTRA["FascioGrano"], Vector3(6.1, 0.0, 13.4), 1.0, 0.0,
		"pg.grano", "Fascio di grano",
		"Oggetto narrativo di gioco: il grano e l'orzo erano alla base dell'alimentazione nuragica. Un fascio di spighe ricorda il lavoro dei campi raccontato dal contadino.",
		"pg.scoperta_grano", 50)
	_aggiungi_oggetto_osservabile("FusoLana", PROPS_EXTRA["FusoLana"], Vector3(-5.9, 0.0, 13.3), 1.0, 0.0,
		"pg.fuso", "Fuso e gomitolo di lana",
		"Oggetto narrativo di gioco: il fuso serviva a filare la lana delle greggi. La tessitura era un'attivita' importante nella vita quotidiana nuragica.",
		"pg.scoperta_fuso", 50)
	_aggiungi_oggetto_osservabile("Bronzetto", PROPS_EXTRA["Bronzetto"], Vector3(CAVE_CENTRO_X - 1.2, 0.0, CAVE_CENTRO_Z + 1.55), 1.0, 0.0,
		"pg.bronzetto", "Bronzetto nuragico stilizzato",
		"Oggetto narrativo di gioco: una figurina bronzea stilizzata ispirata ai bronzetti votivi nuragici. Non riproduce un reperto reale specifico: forma e dettagli sono semplificati per il gioco.",
		"pg.scoperta_bronzetto", 50)


func _aggiungi_oggetto_osservabile(nome: String, scena: PackedScene, pos: Vector3, scala: float, rot_y: float, inspect_id: String, titolo: String, descrizione: String, reward_key: String, xp: int) -> void:
	var radice := Node3D.new()
	radice.name = nome
	radice.position = pos
	radice.rotation_degrees.y = rot_y
	add_child(radice)
	if scena != null:
		var modello := scena.instantiate() as Node3D
		if modello != null:
			modello.name = "Modello"
			modello.scale = Vector3.ONE * scala
			radice.add_child(modello)
	var insp := InspectableComponent.new()
	insp.name = "Osservabile"
	insp.inspect_id = inspect_id
	insp.title = titolo
	insp.description = descrizione
	insp.reward_key = reward_key
	insp.reward_xp = xp
	insp.position = Vector3(0.0, 0.35, 0.0)
	radice.add_child(insp)


func _costruisci_attivita_6b() -> void:
	# Ceppo di legna (Ascia) vicino al banco/artigiana
	var ceppo := Node3D.new()
	ceppo.name = "CeppoLegna"
	ceppo.position = Vector3(-4.2, 0.0, 12.4)
	add_child(ceppo)
	var stump := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.30
	cyl.bottom_radius = 0.36
	cyl.height = 0.46
	stump.mesh = cyl
	stump.material_override = _mat_legno
	stump.position = Vector3(0.0, 0.23, 0.0)
	ceppo.add_child(stump)
	var ramo := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.75, 0.10, 0.12)
	ramo.mesh = bm
	ramo.material_override = _mat_legno
	ramo.position = Vector3(0.35, 0.10, 0.12)
	ramo.rotation_degrees.y = 25.0
	ceppo.add_child(ramo)
	var nodo_legna := ResourceNodeComponent.new()
	nodo_legna.name = "NodoLegna"
	nodo_legna.resource_id = "legna"
	nodo_legna.display_name = "Legna"
	nodo_legna.required_tool = "ascia"
	nodo_legna.amount = 1
	nodo_legna.uses_total = 3
	nodo_legna.position = Vector3(0.0, 0.3, 0.0)
	ceppo.add_child(nodo_legna)

	# Covone di grano (Cesta) vicino al contadino
	var covone := Node3D.new()
	covone.name = "CovoneGrano"
	covone.position = Vector3(8.2, 0.0, 12.6)
	add_child(covone)
	var modello_g := PROPS_EXTRA["FascioGrano"].instantiate() as Node3D
	if modello_g != null:
		modello_g.scale = Vector3.ONE * 1.35
		modello_g.position = Vector3(0.0, 0.55, 0.0)
		modello_g.rotation_degrees.z = 90.0
		covone.add_child(modello_g)
	var base_cov := MeshInstance3D.new()
	var bc := CylinderMesh.new()
	bc.top_radius = 0.34
	bc.bottom_radius = 0.38
	bc.height = 0.16
	base_cov.mesh = bc
	base_cov.material_override = _mat_colore(Color(0.78, 0.66, 0.38))
	base_cov.position = Vector3(0.0, 0.08, 0.0)
	covone.add_child(base_cov)
	var nodo_grano := ResourceNodeComponent.new()
	nodo_grano.name = "NodoGrano"
	nodo_grano.resource_id = "grano"
	nodo_grano.display_name = "Grano"
	nodo_grano.required_tool = "cesta"
	nodo_grano.amount = 1
	nodo_grano.uses_total = 2
	nodo_grano.position = Vector3(0.0, 0.3, 0.0)
	covone.add_child(nodo_grano)

	# Staccionata rotta del recinto (Martello)
	var staccionata := RepairableComponent.new()
	staccionata.name = "StaccionataRotta"
	staccionata.repair_id = "staccionata"
	staccionata.display_name = "Staccionata del recinto"
	staccionata.required_tool = "martello"
	staccionata.hits_required = 3
	staccionata.reward_xp = 100
	staccionata.position = Vector3(7.6, 0.0, 9.8)
	staccionata.rotation_degrees.y = 25.0
	add_child(staccionata)

	# Punto per posare la Tavola come ponte sul torrente (terzo percorso)
	var slot := PlankBridgeSlot.new()
	slot.name = "SlotTavola"
	slot.plank_scene = preload("res://assets/models/oggetti/OBJ001_wooden_plank.glb")
	slot.position = Vector3(4.8, 0.0, -1.0)
	var cs_slot := CollisionShape3D.new()
	cs_slot.name = "Shape"
	var bs_slot := BoxShape3D.new()
	bs_slot.size = Vector3(1.4, 1.2, 2.6)
	cs_slot.shape = bs_slot
	cs_slot.position = Vector3(0.0, 0.5, 0.0)
	slot.add_child(cs_slot)
	add_child(slot)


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

func _costruisci_sorgente() -> void:
	# Sorgente d'acqua provvisoria: bacino in pietra, acqua animata, luce tenue.
	# Sostituisce la vecchia colonna luminosa come luogo della scoperta finale.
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

	# bordo in pietra attorno alla vasca
	for i in range(12):
		var ang := float(i) / 12.0 * TAU
		_visual_box("BordoSorgente%d" % i,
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
	luce.position = SPRING_POS + Vector3(0.0, 1.4, 0.0)
	luce.light_color = Color(0.55, 0.85, 1.0)
	luce.light_energy = 1.15
	luce.omni_range = 7.0
	luce.shadow_enabled = false
	add_child(luce)

	# grandi massi ai lati della sorgente
	_roccia_glb("RocciaSorgenteOvest", BOULDER_SCENE, SPRING_POS + Vector3(-2.9, 0.0, -0.6), 0.85, 0.55, 0.8)
	_roccia_glb("RocciaSorgenteEst", SASSO_SCENE, SPRING_POS + Vector3(2.9, 0.0, 0.8), 0.95, 0.50, 0.65)

	# acqua della sorgente: unica fonte che riempie il vaso "buono" per la missione
	_sorgente_fonte = WaterSourceComponent.new()
	_sorgente_fonte.name = "AcquaSorgente"
	_sorgente_fonte.water_name = "sorgente"
	_sorgente_fonte.is_spring = true
	_sorgente_fonte.position = Vector3(0.0, 0.3, 0.0)
	var cs_f := CollisionShape3D.new()
	cs_f.name = "Shape"
	var cyl_f := CylinderShape3D.new()
	cyl_f.radius = 2.7
	cyl_f.height = 1.6
	cs_f.shape = cyl_f
	cs_f.position = Vector3(0.0, 0.5, 0.0)
	_sorgente_fonte.add_child(cs_f)
	_sorgente.add_child(_sorgente_fonte)


func _costruisci_scorciatoia() -> void:
	# Ponte di ritorno a est: chiuso finche' l'enigma non apre il passaggio.
	# Evita di ripetere gli ostacoli del torrente sulla via del ritorno.
	_ponte_scorciatoia = StaticBody3D.new()
	_ponte_scorciatoia.name = "Scorciatoia"
	_ponte_scorciatoia.position = SHORTCUT_POS
	_ponte_scorciatoia.collision_layer = 0
	_ponte_scorciatoia.collision_mask = 0
	_ponte_scorciatoia.set_meta("superficie_audio", "legno")
	_ponte_scorciatoia.visible = false
	add_child(_ponte_scorciatoia)
	var bm := BoxMesh.new()
	bm.size = Vector3(2.2, 0.12, 2.85)
	var mesh := MeshInstance3D.new()
	mesh.name = "Impalcato"
	mesh.mesh = bm
	mesh.material_override = _mat_legno
	mesh.position = Vector3(0.0, -0.05, 0.0)
	_ponte_scorciatoia.add_child(mesh)
	for i in range(5):
		var asse := MeshInstance3D.new()
		asse.name = "Asse%d" % i
		var am := BoxMesh.new()
		am.size = Vector3(2.25, 0.035, 0.16)
		asse.mesh = am
		asse.material_override = _mat_colore(Color(0.36, 0.23, 0.12))
		asse.position = Vector3(0.0, 0.02, -1.05 + float(i) * 0.525)
		_ponte_scorciatoia.add_child(asse)
	for z in [-1.25, 1.25]:
		for x in [-0.92, 0.92]:
			var palo := MeshInstance3D.new()
			palo.name = "Palo"
			var pm := CylinderMesh.new()
			pm.top_radius = 0.07
			pm.bottom_radius = 0.09
			pm.height = 0.95
			palo.mesh = pm
			palo.material_override = _mat_legno
			palo.position = Vector3(x, 0.42, z)
			_ponte_scorciatoia.add_child(palo)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var bs := BoxShape3D.new()
	bs.size = Vector3(2.2, 0.12, 2.85)
	cs.shape = bs
	cs.position = Vector3(0.0, -0.05, 0.0)
	_ponte_scorciatoia.add_child(cs)


func _apri_scorciatoia(mostra_toast: bool = true) -> void:
	if _scorciatoia_aperta or _ponte_scorciatoia == null:
		return
	_scorciatoia_aperta = true
	_ponte_scorciatoia.visible = true
	_ponte_scorciatoia.collision_layer = 1
	if mostra_toast and Ui != null:
		Ui.show_toast("Scorciatoia aperta: un ponte attraversa il torrente a est!")


func _on_quest_state_changed(quest_id: String, new_state: String) -> void:
	if quest_id != MAIN_QUEST:
		return
	if _stato_almeno("PUZZLE_SOLVED"):
		_apri_scorciatoia(true)
	if new_state == "SPRING_DISCOVERED":
		goal_reached = true
		goal_completed.emit()


func _on_quest_accepted(quest_id: String) -> void:
	if quest_id != MAIN_QUEST:
		return
	# azioni compiute in anticipo prima di accettare la missione:
	# riallinea gli obiettivi allo stato attuale del mondo e del giocatore.
	if _player != null and is_instance_valid(_player):
		var p := _player.global_position
		if p.z < -2.6 and p.y > -0.6:
			Quests.notify_event("checkpoint", "playground_sponda_nord")
		if is_inside_interior(p):
			Quests.notify_event("enter_cave", "grotta_playground")
		if Vector2(p.x - SPRING_POS.x, p.z - SPRING_POS.z).length() < 3.1:
			goal_reached = true
			Quests.notify_event("discover", "sorgente")
			goal_completed.emit()
	if _braciere != null and _braciere.lit:
		Quests.notify_event("enter_cave", "grotta_playground")
		Quests.notify_event("light", "braciere_grotta")
	Quests.sync_with_world()


func _stato_almeno(nome_stato: String) -> bool:
	var attuale := Quests.get_main_quest_state(MAIN_QUEST)
	return Quests.STATI_MAIN.find(attuale) >= Quests.STATI_MAIN.find(nome_stato)


func _ripristina_stato_missione() -> void:
	if _braciere != null and Quests.get_progress(MAIN_QUEST, "accendi_braciere") >= 1 and not _braciere.lit:
		_braciere.ripristina_acceso(true)
	if GameState.is_puzzle_solved("playground_pressione") or _stato_almeno("PUZZLE_SOLVED"):
		_apri_scorciatoia(false)
	if Quests.get_progress(MAIN_QUEST, "scopri_sorgente") >= 1:
		goal_reached = true


func _on_braciere_acceso() -> void:
	# L'accensione rivela l'ambiente: luce graduale, particelle e suono sono
	# gestiti da FlammableComponent; il passaggio si apre con l'enigma.
	if _player != null:
		AudioManager.set_ambience("grotta")


func _on_bersaglio_colpito() -> void:
	if _audio_bersaglio != null:
		_audio_bersaglio.play("target_hit")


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
	var punto_nascita := SPAWN
	var id_cp := "playground_start"
	var cp_nord := Vector3(0.0, 0.14, -3.2)
	var missione_attiva := Quests != null and Quests.is_active(MAIN_QUEST)
	if not Quests.is_completed(MAIN_QUEST) and (GameState.last_checkpoint == "playground_sponda_nord" or (missione_attiva and _stato_almeno("RIVER_CROSSED"))):
		punto_nascita = cp_nord
		id_cp = "playground_sponda_nord"
	_player.position = punto_nascita
	_player.set("yaw", 0.0)
	var vis := _player.get_node_or_null("Visual") as Node3D
	if vis != null:
		vis.rotation.y = 0.0
	add_child(_player)
	if _player.has_method("imposta_checkpoint"):
		_player.call("imposta_checkpoint", punto_nascita + Vector3(0.0, 0.05, 0.0), 0.0)
	if _player.has_method("segna_checkpoint_id"):
		_player.call("segna_checkpoint_id", id_cp)


func _physics_process(delta: float) -> void:
	if _caduta_cooldown > 0.0:
		_caduta_cooldown -= delta
	if _pietra_reset_cooldown > 0.0:
		_pietra_reset_cooldown -= delta
	if _player == null or not is_instance_valid(_player):
		return
	_aggiorna_audio_ambiente(delta)
	if _caduta_cooldown > 0.0:
		return
	var p := _player.global_position
	if p.y < -0.75 and p.y > -4.0 and p.z > STREAM_Z_NORTH - 0.15 and p.z < STREAM_Z_SOUTH + 0.15 and absf(p.x) < 13.0:
		_caduta_cooldown = 0.7
		AudioManager.flash_pericolo(1.8)
		# Caduta nel torrente: nessun azzeramento della missione, si torna al
		# punto di partenza dell'area e si riprende dal passo in cui si era.
		if _player.has_method("riavvia_posizione_inizio"):
			_player.call("riavvia_posizione_inizio")
		elif _player.has_method("respawn_at_checkpoint"):
			_player.call("respawn_at_checkpoint")
		Ui.show_toast("Sei caduto nel torrente! Riprendi la missione dal punto di partenza.")
		return

	# --- eventi di missione legati alla posizione (gestiscono anche azioni
	# compiute in anticipo e il rientro dopo un caricamento)
	if Quests != null and Quests.is_active(MAIN_QUEST):
		if p.z < -2.6 and p.z > -12.0 and p.y > -0.6 and Quests.get_progress(MAIN_QUEST, "supera_torrente") < 1:
			Quests.notify_event("checkpoint", "playground_sponda_nord")
		if is_inside_interior(p) and Quests.get_progress(MAIN_QUEST, "raggiungi_grotta") < 1:
			Quests.notify_event("enter_cave", "grotta_playground")
		if not goal_reached and Vector2(p.x - SPRING_POS.x, p.z - SPRING_POS.z).length() < 3.1 and Quests.get_progress(MAIN_QUEST, "scopri_sorgente") < 1:
			goal_reached = true
			Quests.notify_event("discover", "sorgente")
			goal_completed.emit()

	# --- recupero enigma: se la pietra cade nel torrente o esce dall'area,
	# torna al punto di partenza e l'enigma viene resettato (mai bloccarsi).
	if _pietra != null and is_instance_valid(_pietra) and not _pietra.is_carried() and not GameState.is_puzzle_solved("playground_pressione") and _pietra_reset_cooldown <= 0.0:
		var pp := _pietra.global_position
		if pp.y < -0.72 or absf(pp.x) > 12.5 or pp.z > 16.5 or pp.z < -16.5:
			_pietra.global_position = STONE_START
			_pietra.linear_velocity = Vector3.ZERO
			_pietra.angular_velocity = Vector3.ZERO
			_pietra.sleeping = false
			_pietra_reset_cooldown = 1.5
			var enigma := get_node_or_null("Enigma")
			if enigma != null and enigma.has_method("reset_puzzle"):
				enigma.call("reset_puzzle")
			if Ui != null:
				Ui.show_toast("La pietra e' tornata al suo posto: riprova l'enigma.")


func _aggiorna_audio_ambiente(delta: float) -> void:
	_audio_timer -= delta
	if _audio_timer > 0.0:
		return
	_audio_timer = 0.3
	var p := _player.global_position
	if is_inside_interior(p):
		AudioManager.set_interno(true, "grotta")
		AudioManager.set_ambience("grotta")
		return
	AudioManager.set_interno(false)
	var zona := "playground"
	if p.z > 11.0:
		zona = "villaggio"
	elif p.z < -2.2:
		zona = "mistero"
	AudioManager.set_zone(zona)
	if (absf(p.z + 1.0) < 4.2 and p.y > -0.7) or Vector2(p.x - SPRING_POS.x, p.z - SPRING_POS.z).length() < 6.5:
		AudioManager.set_ambience("torrente")
	else:
		AudioManager.set_ambience("prato")


# ---------------------------------------------------------------- API per test / documentazione

func contiene_player(pos_globale: Vector3) -> bool:
	return is_inside_interior(pos_globale)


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


func get_sorgente_fonte() -> WaterSourceComponent:
	return _sorgente_fonte


func get_braciere() -> FlammableComponent:
	return _braciere


func is_scorciatoia_aperta() -> bool:
	return _scorciatoia_aperta


func get_scorciatoia() -> StaticBody3D:
	return _ponte_scorciatoia
