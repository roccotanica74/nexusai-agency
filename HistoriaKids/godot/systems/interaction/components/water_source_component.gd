class_name WaterSourceComponent
extends Area3D

## Zona d'acqua riconosciuta dagli strumenti (es. Vaso) e da future meccaniche.
## Va aggiunta al gruppo "water_sources"; il giocatore la rileva tramite la
## propria InteractionArea.

@export var water_name: String = "torrente"


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	add_to_group("water_sources")
