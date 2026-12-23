class_name ToolComponent
extends Interactable

## Strumento raccoglibile nel mondo (es. torcia appoggiata a un sostegno).
## Consegna lo strumento al giocatore e lo equipaggia.

@export var tool_id: String = "torcia"
@export var display_name: String = "Torcia"
@export var show_simple_visual: bool = true
@export var visual_rotation_deg: Vector3 = Vector3.ZERO
@export var visual_scale: float = 1.0
@export var area_height: float = 0.5

var taken: bool = false
var _visual: Node3D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	prompt_text = "Prendi: " + display_name
	_assicura_forma()
	if show_simple_visual:
		_costruisci_visual()
		_applica_trasformazione_visual()
	if GameState.has_tool(tool_id):
		taken = true
		enabled = false
		visible = false


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var s := SphereShape3D.new()
	s.radius = 0.9
	cs.shape = s
	cs.position = Vector3(0.0, area_height, 0.0)
	add_child(cs)


func _applica_trasformazione_visual() -> void:
	if _visual == null:
		return
	_visual.rotation_degrees = visual_rotation_deg
	_visual.scale = Vector3.ONE * visual_scale


func _costruisci_visual() -> void:
	_visual = Node3D.new()
	_visual.name = "VisualTool"
	add_child(_visual)
	var model_path: String = ToolCatalog.model_path(tool_id)
	if model_path != "" and ResourceLoader.exists(model_path):
		var sc: PackedScene = load(model_path) as PackedScene
		if sc != null:
			var modello := sc.instantiate() as Node3D
			if modello != null:
				modello.name = "Modello"
				_visual.add_child(modello)
				return
	var legno := StandardMaterial3D.new()
	legno.albedo_color = Color(0.42, 0.27, 0.15)
	legno.roughness = 0.85
	var testa := StandardMaterial3D.new()
	testa.albedo_color = Color(0.75, 0.42, 0.16)
	testa.roughness = 0.6
	var manico := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.035
	cyl.bottom_radius = 0.045
	cyl.height = 0.7
	manico.mesh = cyl
	manico.material_override = legno
	manico.position = Vector3(0.0, 0.25, 0.0)
	manico.rotation_degrees.z = 14.0
	_visual.add_child(manico)
	var capo := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.09
	sph.height = 0.18
	capo.mesh = sph
	capo.material_override = testa
	capo.position = Vector3(0.08, 0.58, 0.0)
	_visual.add_child(capo)
	var brace := MeshInstance3D.new()
	var c2 := CylinderMesh.new()
	c2.top_radius = 0.16
	c2.bottom_radius = 0.20
	c2.height = 0.42
	brace.mesh = c2
	brace.material_override = legno
	brace.position = Vector3(0.0, -0.2, 0.0)
	_visual.add_child(brace)


func ripristina() -> void:
	# Riporta l'oggetto nel mondo (usato quando l'energia arriva a 0 e si ricomincia).
	taken = false
	enabled = true
	visible = true
	if _visual != null and is_instance_valid(_visual):
		_visual.visible = true


func can_interact() -> bool:
	return enabled and not taken and is_visible_in_tree()


func interact() -> void:
	if taken:
		return
	var p = get_tree().get_first_node_in_group("player")
	if GameState.add_tool(tool_id):
		taken = true
		enabled = false
		if _visual != null:
			_visual.visible = false
		if p != null and p.has_method("equip_tool"):
			p.call("equip_tool", tool_id)
		AudioManager.play_sfx("item_pickup", -1.0)
		Quests.notify_event("collect_tool", tool_id)
		if Ui != null:
			var chiave := ""
			var info: Dictionary = ToolCatalog.get_tool(tool_id)
			chiave = str(info.get("key", ""))
			var hint := (" Premi " + chiave + " per usarla.") if chiave != "" else "."
			Ui.show_toast("Hai preso: " + display_name + "." + hint)
	else:
		if Ui != null:
			Ui.show_toast("Hai gia': " + display_name)
