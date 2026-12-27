class_name QuestActionComponent
extends Interactable

## Azione di missione (consegna, offerta, riempi recipiente, servi in tavola...).
## Emette Quests.notify_event(action_type, target_id). Puo' richiedere e
## consumare strumenti posseduti dal giocatore.

@export var action_type: String = "action"
@export var target_id: String = ""
@export var required_tools: Array = []
@export var consume_tools: bool = false
@export var toast_text: String = ""
@export var visual_model: PackedScene
@export var visual_scale: float = 1.0
@export var area_height: float = 0.45
@export var hide_on_use: bool = true

var used: bool = false
var _visual: Node3D = null


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	if prompt_text == "":
		prompt_text = "Interagisci"
	_assicura_forma()
	if visual_model != null:
		_visual = visual_model.instantiate() as Node3D
		if _visual != null:
			_visual.name = "Visual"
			_visual.scale = Vector3.ONE * visual_scale
			add_child(_visual)


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var s := SphereShape3D.new()
	s.radius = 1.15
	cs.shape = s
	cs.position = Vector3(0.0, area_height, 0.0)
	add_child(cs)


func can_interact() -> bool:
	return enabled and not used and is_visible_in_tree()


func _manca_tool() -> String:
	for tid_v in required_tools:
		var tid := str(tid_v)
		if tid != "" and not GameState.has_tool(tid):
			return tid
	return ""


func interact() -> void:
	if used:
		return
	var manca := _manca_tool()
	if manca != "":
		AudioManager.play_ui("ui_error", -4.0)
		if Ui != null:
			Ui.show_toast("Ti serve ancora: " + ToolCatalog.display_name(manca))
		if Quests != null:
			Quests.report_struggle("strumento_mancante")
		return
	if consume_tools:
		for tid_v in required_tools:
			GameState.remove_tool(str(tid_v))
	used = true
	AudioManager.play_sfx("item_pickup", -2.0)
	if Quests != null:
		Quests.notify_event(action_type, target_id)
	if Ui != null and toast_text != "":
		Ui.show_toast(toast_text)
	if hide_on_use:
		enabled = false
		visible = false
