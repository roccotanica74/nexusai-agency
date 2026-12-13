class_name Interactable
extends Area3D

## Base per qualunque oggetto con cui il giocatore puo' interagire.

@export var prompt_text: String = "Interagisci"
var enabled := true


func can_interact() -> bool:
	return enabled and is_visible_in_tree()


func get_prompt() -> String:
	return prompt_text


func interact() -> void:
	pass
