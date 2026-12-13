class_name EducationalNPC
extends Interactable

## Personaggio narrante: nessuna IA, animazione ciclica e spiegazione preregistrata.

@export var data: EducationalNPCData

var _t := 0.0
var _visual: Node3D
var _marker: Label3D
var focused := false


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	if data != null:
		prompt_text = "Parla con " + data.display_name
	_build_visual()


func _build_visual() -> void:
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)

	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.32
	cap.height = 1.25
	body.mesh = cap
	body.position = Vector3(0, 0.75, 0)
	body.material_override = _cloth()
	_visual.add_child(body)

	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.22
	sph.height = 0.44
	head.mesh = sph
	head.position = Vector3(0, 1.55, 0)
	head.material_override = _skin()
	_visual.add_child(head)

	var hat := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.30
	cone.height = 0.28
	hat.mesh = cone
	hat.position = Vector3(0, 1.82, 0)
	hat.material_override = _cloth()
	_visual.add_child(hat)

	if data != null and data.display_name != "":
		var name_label := Label3D.new()
		name_label.text = data.display_name
		name_label.font_size = 48
		name_label.outline_size = 10
		name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		name_label.modulate = Color(1, 1, 0.85)
		name_label.position = Vector3(0, 2.25, 0)
		_visual.add_child(name_label)

	_marker = Label3D.new()
	_marker.text = "!"
	_marker.font_size = 110
	_marker.outline_size = 18
	_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marker.modulate = Color(1, 0.9, 0.3)
	_marker.position = Vector3(0, 2.7, 0)
	_marker.visible = false
	_visual.add_child(_marker)


func _cloth() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.45, 0.30, 0.18)
	m.roughness = 0.9
	return m


func _skin() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.66, 0.50)
	m.roughness = 0.8
	return m


func _process(delta: float) -> void:
	_t += delta
	if _visual != null:
		_visual.position.y = sin(_t * 1.4) * 0.03
	if _marker != null:
		_marker.visible = focused
		_marker.position.y = 2.7 + sin(_t * 2.2) * 0.06


func set_focused(v: bool) -> void:
	focused = v
	if _marker != null:
		_marker.visible = v


func interact() -> void:
	if data == null or data.narration_content == null:
		return
	GameState.mark_heard(data.narration_content.id)
	Ui.show_education(data.narration_content, data)
