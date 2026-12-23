class_name Giaciglio
extends Interactable

## Giaciglio rustico in paglia e pelliccia: di notte permette di dormire e
## risveglia al mattino con l'energia recuperata.

@export var area_height: float = 0.55


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	prompt_text = "Dormi sul giaciglio"
	_assicura_forma()


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var s := BoxShape3D.new()
	s.size = Vector3(1.85, 1.0, 1.05)
	cs.shape = s
	cs.position = Vector3(0.0, 0.5, 0.0)
	add_child(cs)


func can_interact() -> bool:
	return enabled and is_visible_in_tree()


func _ciclo() -> Node:
	return get_tree().root.find_child("CicloGiornoNotte", true, false)


func e_notte() -> bool:
	var c := _ciclo()
	if c != null and c.has_method("e_notte"):
		return bool(c.call("e_notte"))
	return false


func interact() -> void:
	var c := _ciclo()
	if c == null or not e_notte():
		if Ui != null:
			Ui.show_toast("Non hai sonno: torna di notte per dormire sul giaciglio (oppure mangia un cibo +70% o clicca una fonte +30%)")
		return
	if c.has_method("imposta_tempo"):
		# mattino (0..300 s = giorno nel ciclo giorno/notte)
		c.call("imposta_tempo", 15.0)
	if Ui != null:
		if Ui.has_method("reset_energia"):
			Ui.call("reset_energia")
		Ui.show_toast("Ti riposi sul giaciglio fino al mattino: energia recuperata al 100%")
	if Quests != null:
		Quests.notify_event("dormi_giaciglio", "giaciglio")
