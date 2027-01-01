class_name ResourceNodeComponent
extends Interactable

## Nodo di raccolta (es. ceppo di legna, covone di grano): si usa con lo
## strumento richiesto premendo R vicino all'oggetto (o E se si ha lo strumento).
## Aggiunge risorse a GameState e notifica Quests.

@export var resource_id: String = "legna"
@export var display_name: String = "Legna"
@export var required_tool: String = "ascia"
@export var amount: int = 1
@export var uses_total: int = 3
@export var harvest_animation: bool = true

var uses_left: int = 0
var _t: float = 0.0
var _visual_node: Node3D = null
var _base_scale := Vector3.ONE


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	_assicura_forma()
	uses_left = uses_total
	if not display_name.is_empty() and display_name == "Legna" and resource_id == "grano":
		display_name = "Grano"
	_update_prompt()
	# il primo figlio Node3D/visual viene leggermente animato al prelievo
	for c in get_children():
		if c is Node3D and c.name != "Shape":
			_visual_node = c as Node3D
			_base_scale = _visual_node.scale
			break


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var s := SphereShape3D.new()
	s.radius = 1.2
	cs.shape = s
	cs.position = Vector3(0.0, 0.5, 0.0)
	add_child(cs)


func _update_prompt() -> void:
	prompt_text = "Raccogli %s con %s (%d)" % [display_name, ToolCatalog.display_name(required_tool), uses_left]


func ripristina() -> void:
	# Reinserisce in gioco il nodo di raccolta (es. covone di grano esaurito)
	# dopo una caduta o energia a 0, cosi' la missione resta completabile.
	uses_left = uses_total
	enabled = true
	visible = true
	_t = 0.0
	if _visual_node != null:
		_visual_node.visible = true
		_visual_node.scale = _base_scale
	_update_prompt()


func _process(delta: float) -> void:
	if _t > 0.0:
		_t = maxf(_t - delta * 3.0, 0.0)
		if _visual_node != null:
			var s := 1.0 + sin(_t * PI) * 0.12
			_visual_node.scale = _base_scale * s


func can_interact() -> bool:
	return enabled and uses_left > 0 and is_visible_in_tree()


func get_prompt() -> String:
	_update_prompt()
	return prompt_text


func interact() -> void:
	var p = get_tree().get_first_node_in_group("player")
	if p == null:
		return
	var t := str(p.get("equipped_tool"))
	usa_strumento(t)


func usa_strumento(tool_id: String) -> bool:
	if uses_left <= 0:
		if Ui != null:
			Ui.show_toast(display_name + ": esaurito")
		return false
	if tool_id != required_tool:
		AudioManager.play_ui("ui_error", -4.0)
		if Ui != null:
			Ui.show_toast("Serve: " + ToolCatalog.display_name(required_tool) + ". Prendilo e selezionalo con I.")
		if Quests != null and Quests.has_method("report_struggle"):
			Quests.report_struggle("strumento_sbagliato")
		return false
	uses_left -= 1
	_t = 1.0
	if required_tool == "ascia":
		AudioManager.play_sfx_3d("axe_chop", global_position, "SFX", 2, 0.08, -1.0)
	elif required_tool == "cesta":
		AudioManager.play_sfx_3d("basket_gather", global_position, "SFX", 2, 0.06, -1.0)
	else:
		AudioManager.play_sfx_3d("harvest", global_position, "SFX", 2, 0.06, -1.0)
	if harvest_animation and _visual_node != null:
		_visual_node.scale = _base_scale
	var totale := GameState.add_resource(resource_id, amount)
	Quests.notify_event("gather", resource_id)
	if Ui != null:
		Ui.show_toast("+%d %s (totale %d)" % [amount, display_name, totale])
	_update_prompt()
	if uses_left <= 0:
		enabled = false
		if _visual_node != null:
			_visual_node.scale = _base_scale * 0.45
	return true
