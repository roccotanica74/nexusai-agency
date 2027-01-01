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
## Se true l'azione resta sempre disponibile (es. fonti, abbeveratoi):
## il giocatore puo' ripeterla anche dopo averla gia' compiuta.
@export var ripetibile: bool = false
## Effetti sul Vaso del giocatore (per usare qualunque vaso posseduto):
## - vase_set_full: riempie il vaso con acqua normale (non di sorgente);
## - vase_spring_fill: riempie il vaso con l'acqua della sorgente;
## - vase_require_full: blocca l'azione se il vaso e' vuoto;
## - vase_empty_on_use: svuota il vaso dopo l'azione.
@export var vase_set_full: bool = false
@export var vase_spring_fill: bool = false
@export var vase_require_full: bool = false
@export var vase_empty_on_use: bool = false
## Eventi extra da notificare dopo l'azione, es. [{"type": "action", "target": "id"}].
@export var extra_events: Array = []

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
	return enabled and (ripetibile or not used) and is_visible_in_tree()


func _manca_tool() -> String:
	for tid_v in required_tools:
		var tid := str(tid_v)
		if tid != "" and not GameState.has_tool(tid):
			return tid
	return ""


func interact() -> void:
	if used and not ripetibile:
		return
	var manca := _manca_tool()
	if manca != "":
		AudioManager.play_ui("ui_error", -4.0)
		if Ui != null:
			Ui.show_toast("Ti serve ancora: " + ToolCatalog.display_name(manca))
		if Quests != null:
			Quests.report_struggle("strumento_mancante")
		return
	var p := get_tree().get_first_node_in_group("player")
	if vase_require_full and p != null and p.has_method("get_vaso_stato"):
		if str(p.call("get_vaso_stato")) != "FULL":
			AudioManager.play_ui("ui_error", -4.0)
			if Ui != null:
				Ui.show_toast("Il Vaso e' vuoto: riempilo d'acqua e riprova.")
			if Quests != null:
				Quests.report_struggle("vaso_vuoto")
			return
	if consume_tools:
		for tid_v in required_tools:
			GameState.remove_tool(str(tid_v))
	if not ripetibile:
		used = true
	AudioManager.play_sfx("item_pickup", -2.0)
	if p != null:
		if vase_set_full and p.has_method("get_vaso_stato") and p.has_method("imposta_vaso_stato"):
			# Non sovrascrive un vaso gia' pieno (es. acqua sacra della sorgente).
			if str(p.call("get_vaso_stato")) != "FULL":
				p.call("imposta_vaso_stato", "FULL", false)
		if vase_spring_fill and p.has_method("imposta_vaso_stato"):
			p.call("imposta_vaso_stato", "FULL", true)
			if Quests != null:
				Quests.notify_event("fill_vase", "sorgente")
		if vase_empty_on_use and p.has_method("svuota_vaso"):
			p.call("svuota_vaso")
	if Quests != null:
		Quests.notify_event(action_type, target_id)
		for ev_v in extra_events:
			if ev_v is Dictionary:
				var ev: Dictionary = ev_v as Dictionary
				Quests.notify_event(str(ev.get("type", "")), str(ev.get("target", "")))
	if Ui != null and toast_text != "":
		Ui.show_toast(toast_text)
	if not ripetibile and hide_on_use:
		enabled = false
		visible = false
