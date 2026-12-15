extends Node3D

## Villaggio nuragico (Area 1): nuraghe monotorre, secondo nuraghe, capanne,
## capanna delle riunioni, erba, felci, fiori, massi, alberelli, NPC e reperti.
## Gli asset ambientali sono Poly Haven CC0 (vedi THIRD_PARTY_LICENSES.md).

const PLAYER_SCENE := preload("res://player/controller/player.tscn")
const NPC_SCENE := preload("res://components/educational_npc/educational_npc.tscn")
const COL_SCENE := preload("res://components/collectible/collectible.tscn")
const NPC_DATA := preload("res://resources/npcs/bronzista.tres")
const ITEM_DATA := preload("res://resources/collectibles/bronzetto.tres")

## Edifici
const NURAGHE_SCENE := preload("res://assets/models/Nuraghe_v01.glb")
const NURAGHE_POS := Vector3(0, 0, -18)
const NURAGHE_ALTEZZA := 11.0
const NURAGHE_RAGGIO_COLLISIONE := 3.4

const NURAGHE2_SCENE := preload("res://assets/models/Nuraghe2_v01.glb")
const NURAGHE2_POS := Vector3(0, 0, 34)
const NURAGHE2_ALTEZZA := 11.0
const NURAGHE2_RAGGIO_COLLISIONE := 5.0

const CAPANNA_SCENE := preload("res://assets/models/Capanna_v01.glb")
const CAPANNA_ALTEZZA := 3.8
const CAPANNA_RAGGIO_COLLISIONE := 2.3

const CAPANNA2_SCENE := preload("res://assets/models/Capanna2_v01.glb")
const CAPANNA2_ALTEZZA := 3.5
const CAPANNA2_RAGGIO_COLLISIONE := 2.45

const RIUNIONI_SCENE := preload("res://assets/models/CapannaRiunioni_v01.glb")
const RIUNIONI_POS := Vector3(-10.0, 0.0, 0.5)
const RIUNIONI_ALTEZZA := 3.6
const RIUNIONI_RAGGIO_COLLISIONE := 3.1

## Ambiente (Poly Haven, CC0)
const ENV_ALBERO := preload("res://assets/models/env/Alberello_v01.glb")
const ENV_BOULDER := preload("res://assets/models/env/Boulder_v01.glb")
const ENV_FELCE := preload("res://assets/models/env/Felce_v01.glb")
const ENV_FIORE := preload("res://assets/models/env/Fiore_v01.glb")
const GROUND_DIFF := preload("res://assets/textures/ground/grass_ground_diff_1k.jpg")
const GROUND_NOR := preload("res://assets/textures/ground/grass_ground_nor_gl_1k.jpg")
const GROUND_ROUGH := preload("res://assets/textures/ground/grass_ground_rough_1k.jpg")

var _player: Node3D
## zone occupate da edifici e punti d'interesse: {"x": float, "z": float, "r": float}
var _occupati: Array[Dictionary] = []


func _ready() -> void:
	GameState.current_area = "village"
	# punti riservati: spawn, NPC, reperto
	_occupa(Vector3(0, 0, 8), 3.0)
	_occupa(Vector3(2.5, 0, 3), 1.8)
	_occupa(Vector3(-2.5, 0, 4), 1.6)
	_build_sky()
	_build_ground()
	_build_nuraghe()
	_build_huts()
	_build_vegetation()
	_build_erba()
	_build_player()
	_build_npc()
	_build_item()
	Ui.show_hud()
	Ui.show_toast("Benvenuto nel villaggio nuragico")
	GameState.save_game()


# ---------------------------------------------------------------- occupazione
func _occupa(pos: Vector3, raggio: float) -> void:
	_occupati.append({"x": pos.x, "z": pos.z, "r": raggio})


func _libero(x: float, z: float, raggio: float) -> bool:
	for o in _occupati:
		var dx: float = x - float(o["x"])
		var dz: float = z - float(o["z"])
		var rr: float = raggio + float(o["r"])
		if dx * dx + dz * dz < rr * rr:
			return false
	return true


# ---------------------------------------------------------------- cielo e luce
func _build_sky() -> void:
	# Cielo azzurro con sole: ProceduralSkyMaterial + luce direzionale orientata verso il sole.
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.34, 0.80)
	sky_mat.sky_horizon_color = Color(0.58, 0.79, 0.97)
	sky_mat.sky_curve = 0.12
	sky_mat.sky_energy_multiplier = 1.0
	sky_mat.ground_horizon_color = Color(0.58, 0.79, 0.97)
	sky_mat.ground_bottom_color = Color(0.24, 0.34, 0.22)
	sky_mat.ground_curve = 0.06
	sky_mat.sun_angle_max = 14.0
	sky_mat.sun_curve = 0.10
	sky_mat.use_debanding = true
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
	env.fog_density = 0.0008
	env.fog_sky_affect = 0.0        # la nebbia non deve ingrigire il cielo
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
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)


# ---------------------------------------------------------------- terreno
func _build_ground() -> void:
	var body := StaticBody3D.new()
	body.name = "Ground"
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160, 160)
	mesh.mesh = plane
	# prato fotografico Poly Haven CC0 (albedo + normal + roughness), piastrellato
	var m := StandardMaterial3D.new()
	m.albedo_texture = GROUND_DIFF
	m.albedo_color = Color(0.94, 0.98, 0.90)
	m.normal_enabled = true
	m.normal_texture = GROUND_NOR
	m.normal_scale = 1.0
	m.roughness_texture = GROUND_ROUGH
	m.roughness = 1.0
	m.metallic = 0.0
	m.uv1_scale = Vector3(36.0, 36.0, 1.0)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mesh.material_override = m
	body.add_child(mesh)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(160, 1, 160)
	col.shape = box
	col.position = Vector3(0, -0.5, 0)
	body.add_child(col)
	add_child(body)


# ---------------------------------------------------------------- edifici
func _costruisci_edificio(nome: String, scena: PackedScene, pos: Vector3, rot_y: float, altezza: float, raggio: float) -> void:
	var body := StaticBody3D.new()
	body.name = nome
	body.position = pos
	body.rotation_degrees.y = rot_y
	var model := scena.instantiate() as Node3D
	model.name = "Modello"
	body.add_child(model)
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = raggio
	shape.height = altezza
	col.shape = shape
	col.position = Vector3(0, altezza * 0.5, 0)
	body.add_child(col)
	add_child(body)
	_occupa(pos, raggio + 0.8)


func _build_nuraghe() -> void:
	# Nuraghe 1 (con balaustra lignea) e Nuraghe 2 (senza, sulla parte opposta del villaggio)
	_costruisci_edificio("Nuraghe", NURAGHE_SCENE, NURAGHE_POS, 0.0, NURAGHE_ALTEZZA, NURAGHE_RAGGIO_COLLISIONE)
	_costruisci_edificio("Nuraghe2", NURAGHE2_SCENE, NURAGHE2_POS, 180.0, NURAGHE2_ALTEZZA, NURAGHE2_RAGGIO_COLLISIONE)


func _build_huts() -> void:
	# 3 capanne tipo 1 vicino al nuraghe 1, orientate diversamente
	var capanne1 := [
		{"pos": Vector3(-7.6, 0.0, -14.4), "rot": 28.0},
		{"pos": Vector3(6.9, 0.0, -14.1), "rot": 205.0},
		{"pos": Vector3(1.2, 0.0, -10.3), "rot": 300.0},
	]
	for i in capanne1.size():
		_costruisci_edificio("Capanna%d" % (i + 1), CAPANNA_SCENE, capanne1[i]["pos"], float(capanne1[i]["rot"]), CAPANNA_ALTEZZA, CAPANNA_RAGGIO_COLLISIONE)

	# 5 capanne tipo 2 intorno al nuraghe 1 (anello di 10,8 m, angoli scelti per non sovrapporsi)
	var angoli1 := [120.0, 190.0, 235.0, 280.0, 325.0]
	var rot1 := [60.0, 240.0, 15.0, 300.0, 170.0]
	for i in angoli1.size():
		var ang := deg_to_rad(float(angoli1[i]))
		var p := NURAGHE_POS + Vector3(cos(ang) * 10.8, 0.0, sin(ang) * 10.8)
		_costruisci_edificio("Capanna2_N1_%d" % (i + 1), CAPANNA2_SCENE, p, float(rot1[i]), CAPANNA2_ALTEZZA, CAPANNA2_RAGGIO_COLLISIONE)

	# 5 capanne tipo 2 intorno al nuraghe 2 (anello di 10 m; il varco a nord resta libero)
	var angoli2 := [30.0, 90.0, 150.0, 210.0, 330.0]
	for i in angoli2.size():
		var ang := deg_to_rad(float(angoli2[i]))
		var p := NURAGHE2_POS + Vector3(cos(ang) * 10.0, 0.0, sin(ang) * 10.0)
		_costruisci_edificio("Capanna2_N2_%d" % (i + 1), CAPANNA2_SCENE, p, float(angoli2[i]) + 180.0, CAPANNA2_ALTEZZA, CAPANNA2_RAGGIO_COLLISIONE)

	# una sola capanna delle riunioni, presso la piazza del villaggio
	_costruisci_edificio("CapannaRiunioni", RIUNIONI_SCENE, RIUNIONI_POS, 90.0, RIUNIONI_ALTEZZA, RIUNIONI_RAGGIO_COLLISIONE)


# ---------------------------------------------------------------- ambiente
func _piazza_scena(nome: String, scena: PackedScene, rng: RandomNumberGenerator, scala_min: float, scala_max: float, raggio: float, occupa: bool = true) -> Node3D:
	for tentativo in 40:
		var x := rng.randf_range(-42.0, 42.0)
		var z := rng.randf_range(-42.0, 42.0)
		if not _libero(x, z, raggio):
			continue
		var n := scena.instantiate() as Node3D
		n.name = nome
		var s := rng.randf_range(scala_min, scala_max)
		n.position = Vector3(x, 0.0, z)
		n.scale = Vector3.ONE * s
		n.rotation.y = rng.randf_range(0.0, TAU)
		add_child(n)
		if occupa:
			_occupa(Vector3(x, 0.0, z), raggio * s)
		return n
	return null


func _build_vegetation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	# piccoli alberi
	for i in range(6):
		_piazza_scena("Alberello%d" % i, ENV_ALBERO, rng, 1.1, 1.7, 1.6)
	# massi e rocce
	for i in range(14):
		_piazza_scena("Masso%d" % i, ENV_BOULDER, rng, 0.12, 0.50, 1.8, i >= 4)
	# felci
	for i in range(10):
		_piazza_scena("Felce%d" % i, ENV_FELCE, rng, 0.7, 1.25, 1.0)
	# fiori
	for i in range(10):
		_piazza_scena("Fiore%d" % i, ENV_FIORE, rng, 0.8, 1.2, 0.8)


func _build_erba() -> void:
	# ciuffi d'erba: 1 mesh (12 fili) in MultiMesh -> un solo draw call
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	mat.normal_enabled = false
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _mesh_ciuffo_erba()
	var posizioni: Array[Transform3D] = []
	var colori: Array[Color] = []
	for tentativo in 2500:
		if posizioni.size() >= 280:
			break
		var x := rng.randf_range(-42.0, 42.0)
		var z := rng.randf_range(-42.0, 42.0)
		if not _libero(x, z, 0.25):
			continue
		var s := rng.randf_range(0.7, 1.6)
		var b := Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * s)
		posizioni.append(Transform3D(b, Vector3(x, 0.0, z)))
		var g := rng.randf_range(0.75, 1.15)
		colori.append(Color(g, g, g))
	mm.instance_count = posizioni.size()
	for i in posizioni.size():
		mm.set_instance_transform(i, posizioni[i])
		mm.set_instance_color(i, colori[i])
	var inst := MultiMeshInstance3D.new()
	inst.name = "Erba"
	inst.multimesh = mm
	inst.material_override = mat
	add_child(inst)


func _mesh_ciuffo_erba() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(12):
		var ang := rng.randf_range(0.0, TAU)
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-dir.z, 0.0, dir.x)
		var h := rng.randf_range(0.22, 0.44)
		var w := rng.randf_range(0.020, 0.035)
		var base := dir * rng.randf_range(0.0, 0.07)
		var piega := dir * rng.randf_range(0.04, 0.16)
		var a := base - side * w
		var b := base + side * w
		var e := base + Vector3(0.0, h, 0.0) + piega
		var c_bassa := Color(0.18, 0.30, 0.10)
		var c_alta := Color(0.42, 0.64, 0.24)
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


# ---------------------------------------------------------------- personaggi e oggetti
func _build_player() -> void:
	_player = PLAYER_SCENE.instantiate()
	_player.position = Vector3(0, 1.0, 8)
	_player.add_to_group("player")
	add_child(_player)


func _build_npc() -> void:
	var npc := NPC_SCENE.instantiate()
	npc.position = Vector3(2.5, 0, 3)
	npc.set("data", NPC_DATA)
	add_child(npc)


func _build_item() -> void:
	var item := COL_SCENE.instantiate()
	item.position = Vector3(-2.5, 0, 4)
	item.set("data", ITEM_DATA)
	add_child(item)
