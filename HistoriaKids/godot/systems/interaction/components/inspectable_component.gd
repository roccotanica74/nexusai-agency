class_name InspectableComponent
extends Interactable

## Oggetto osservabile che apre una scheda informativa e assegna una
## ricompensa di scoperta una sola volta.

@export var inspect_id: String = ""
@export var title: String = "Elemento da osservare"
@export_multiline var description: String = ""
@export var reward_key: String = ""
@export var reward_xp: int = 50
@export var unlock_content_id: String = ""


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	prompt_text = "Osserva: " + title
	_assicura_forma()


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var s := SphereShape3D.new()
	s.radius = 1.1
	cs.shape = s
	add_child(cs)


func interact() -> void:
	AudioManager.play_sfx("book", -4.0)
	if Ui != null and Ui.has_method("show_info_card"):
		Ui.show_info_card(title, description)
	if inspect_id != "":
		GameState.mark_heard(inspect_id)
		Quests.notify_event("inspect", inspect_id)
	if unlock_content_id != "":
		GameState.discover_content(unlock_content_id)
	if reward_key != "":
		if GameState.award_once(reward_key, reward_xp):
			if Ui != null:
				Ui.show_toast("Scoperta: " + title + " (+%d monete)" % reward_xp)
