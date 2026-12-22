class_name WaterSourceComponent
extends Area3D

## Zona d'acqua riconosciuta dagli strumenti (es. Vaso) e da future meccaniche.
## Va aggiunta al gruppo "water_sources"; il giocatore la rileva tramite la
## propria InteractionArea.

@export var water_name: String = "torrente"
## true per la sorgente d'acqua della missione principale (acqua buona da riportare).
@export var is_spring: bool = false


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	add_to_group("water_sources")
	if is_spring:
		add_to_group("spring_water")
