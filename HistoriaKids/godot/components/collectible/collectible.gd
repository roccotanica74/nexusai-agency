class_name Collectible
extends Interactable

## Oggetto collezionabile: si avvicina, si preme il tasto, finisce nella collezione.

@export var data: CollectibleData

var _t := 0.0
var _visual: Node3D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	if data != null:
		prompt_text = "Raccogli: " + data.display_name
		if GameState.is_collected(data.id):
			queue_free()
			return
	_build_visual()


func _build_visual() -> void:
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)

	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.12
	cap.height = 0.5
	body.mesh = cap
	body.position = Vector3(0, 0.35, 0)
	body.material_override = _bronze()
	_visual.add_child(body)

	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.09
	sph.height = 0.18
	head.mesh = sph
	head.position = Vector3(0, 0.66, 0)
	head.material_override = _bronze()
	_visual.add_child(head)

	var arms := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.36, 0.07, 0.07)
	arms.mesh = box
	arms.position = Vector3(0, 0.46, 0)
	arms.material_override = _bronze()
	_visual.add_child(arms)

	var halo := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.45
	ring.outer_radius = 0.5
	halo.mesh = ring
	halo.position = Vector3(0, 0.12, 0)
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color(1.0, 0.85, 0.35)
	hm.emission_enabled = true
	hm.emission = Color(1.0, 0.8, 0.3)
	hm.emission_energy_multiplier = 1.6
	hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo.material_override = hm
	_visual.add_child(halo)

	var label := Label3D.new()
	label.text = "?"
	label.font_size = 96
	label.outline_size = 16
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1, 0.95, 0.6)
	label.position = Vector3(0, 1.15, 0)
	_visual.add_child(label)


func _bronze() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.66, 0.42, 0.18)
	m.metallic = 0.85
	m.roughness = 0.35
	return m


func _process(delta: float) -> void:
	_t += delta
	if _visual != null:
		_visual.rotation.y = _t * 1.2
		_visual.position.y = sin(_t * 2.0) * 0.06


func interact() -> void:
	if data == null:
		return
	if GameState.collect(data.id):
		AudioManager.play_sfx("item_pickup", -1.0)
		Ui.show_item_card(data)
		GameState.save_game()
	enabled = false
	queue_free()
