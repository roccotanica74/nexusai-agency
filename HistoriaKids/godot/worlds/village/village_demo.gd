extends Node3D

## Scena dimostrativa Fase 1: villaggio nuragico con NPC e reperto.

const PLAYER_SCENE := preload("res://player/controller/player.tscn")
const NPC_SCENE := preload("res://components/educational_npc/educational_npc.tscn")
const COL_SCENE := preload("res://components/collectible/collectible.tscn")
const NPC_DATA := preload("res://resources/npcs/bronzista.tres")
const ITEM_DATA := preload("res://resources/collectibles/bronzetto.tres")

var _player: Node3D


func _ready() -> void:
	GameState.current_area = "village"
	_build_sky()
	_build_ground()
	_build_nuraghe()
	_build_huts()
	_build_vegetation()
	_build_player()
	_build_npc()
	_build_item()
	Ui.show_hud()
	Ui.show_toast("Benvenuto nel villaggio nuragico")
	GameState.save_game()


func _build_sky() -> void:
	# Cielo azzurro con sole: ProceduralSkyMaterial + luce direzionale orientata verso il sole.
	# Prima: orizzonte quasi bianco + nebbia che copriva il cielo -> sembrava grigio.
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


func _build_ground() -> void:
	var body := StaticBody3D.new()
	body.name = "Ground"
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160, 160)
	mesh.mesh = plane
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.33, 0.50, 0.24)
	m.roughness = 1.0
	mesh.material_override = m
	body.add_child(mesh)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(160, 1, 160)
	col.shape = box
	col.position = Vector3(0, -0.5, 0)
	body.add_child(col)
	add_child(body)


func _stone() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.46, 0.41, 0.33)
	m.roughness = 0.95
	return m


func _wood() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.30, 0.20, 0.12)
	m.roughness = 0.9
	return m


func _build_nuraghe() -> void:
	var body := StaticBody3D.new()
	body.name = "Nuraghe"
	body.position = Vector3(0, 0, -18)

	var tower := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 2.4
	cyl.bottom_radius = 4.4
	cyl.height = 7.5
	cyl.radial_segments = 24
	tower.mesh = cyl
	tower.position = Vector3(0, 3.75, 0)
	tower.material_override = _stone()
	body.add_child(tower)

	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 4.0
	shape.height = 7.5
	col.shape = shape
	col.position = Vector3(0, 3.75, 0)
	body.add_child(col)

	var door := MeshInstance3D.new()
	var d := BoxMesh.new()
	d.size = Vector3(1.4, 2.4, 0.4)
	door.mesh = d
	door.position = Vector3(0, 1.2, 3.6)
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.05, 0.05, 0.05)
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	door.material_override = dm
	body.add_child(door)

	add_child(body)


func _build_huts() -> void:
	var spots := [Vector3(9, 0, -10), Vector3(-10, 0, -8), Vector3(12, 0, 2), Vector3(-12, 0, 4), Vector3(2, 0, -6)]
	for p in spots:
		var hut := StaticBody3D.new()
		hut.position = p
		var wall := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 2.1
		cyl.bottom_radius = 2.1
		cyl.height = 2.4
		cyl.radial_segments = 18
		wall.mesh = cyl
		wall.position = Vector3(0, 1.2, 0)
		wall.material_override = _stone()
		hut.add_child(wall)
		var roof := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 2.5
		cone.height = 1.6
		cone.radial_segments = 18
		roof.mesh = cone
		roof.position = Vector3(0, 3.2, 0)
		roof.material_override = _wood()
		hut.add_child(roof)
		var col := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = 2.1
		shape.height = 3.6
		col.shape = shape
		col.position = Vector3(0, 1.8, 0)
		hut.add_child(col)
		add_child(hut)


func _build_vegetation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in range(14):
		var x := rng.randf_range(-45.0, 45.0)
		var z := rng.randf_range(-45.0, 45.0)
		if Vector2(x, z).length() < 6.0:
			continue
		var tree := Node3D.new()
		tree.position = Vector3(x, 0, z)
		var trunk := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = 0.18
		tm.bottom_radius = 0.26
		tm.height = 2.2
		trunk.mesh = tm
		trunk.position = Vector3(0, 1.1, 0)
		trunk.material_override = _wood()
		tree.add_child(trunk)
		var leaves := MeshInstance3D.new()
		var lm := CylinderMesh.new()
		lm.top_radius = 0.0
		lm.bottom_radius = 1.5
		lm.height = 2.6
		leaves.mesh = lm
		leaves.position = Vector3(0, 3.2, 0)
		var green := StandardMaterial3D.new()
		green.albedo_color = Color(0.20, 0.40, 0.18)
		green.roughness = 0.95
		leaves.material_override = green
		tree.add_child(leaves)
		add_child(tree)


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
