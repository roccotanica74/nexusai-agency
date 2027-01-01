class_name WaterSourceComponent
extends Area3D

## Zona d'acqua riconosciuta dagli strumenti (es. Vaso) e da future meccaniche.
## Va aggiunta al gruppo "water_sources"; il giocatore la rileva tramite la
## propria InteractionArea.

@export var water_name: String = "torrente"
## true per la sorgente d'acqua della missione principale (acqua buona da riportare).
@export var is_spring: bool = false
## Obiettivo missione (tipo "action") da segnare quando si riempie il vaso qui.
@export var action_target: String = ""


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	add_to_group("water_sources")
	if is_spring:
		add_to_group("spring_water")
	# assicura la forma se il componente non ne dichiara una (es. aggiunto da codice)
	if get_node_or_null("Shape") == null:
		var cs := CollisionShape3D.new()
		cs.name = "Shape"
		var forma := CylinderShape3D.new()
		forma.radius = 1.6
		forma.height = 1.4
		cs.shape = forma
		add_child(cs)
