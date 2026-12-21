class_name PropInteractable
extends Interactable

## Area di interazione figlia di un InteractiveProp.
## Legge le capacita' dai componenti dell'oggetto e delega al PlayerController.

var prop: InteractiveProp = null


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	_aggiorna_prompt()


func _aggiorna_prompt() -> void:
	if prop == null or prop.data == null:
		prompt_text = "Interagisci"
		return
	var p = get_tree().get_first_node_in_group("player")
	var afferrato: bool = p != null and p.get("grabbed_prop") == prop
	if afferrato:
		prompt_text = "Rilascia: " + prop.data.display_name
	elif prop.can_carry():
		prompt_text = "Raccogli: " + prop.data.display_name
	elif prop.can_push_or_pull():
		prompt_text = "Spingi/tira: " + prop.data.display_name
	else:
		prompt_text = "Interagisci: " + prop.data.display_name


func can_interact() -> bool:
	return enabled and is_visible_in_tree() and prop != null and not prop.is_carried() and not prop.is_locked()


func get_prompt() -> String:
	_aggiorna_prompt()
	return prompt_text


func interact() -> void:
	if prop == null:
		return
	var p = get_tree().get_first_node_in_group("player")
	if p == null:
		return
	if prop.can_carry():
		if p.has_method("raccogli_oggetto"):
			p.call("raccogli_oggetto", prop)
	elif prop.can_push_or_pull():
		if p.has_method("afferra_oggetto"):
			p.call("afferra_oggetto", prop)
