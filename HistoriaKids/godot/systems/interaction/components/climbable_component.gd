class_name ClimbableComponent
extends Area3D

## Superficie arrampicabile autorizzata (predisposizione per la fase di
## movimento avanzato). Il controller attuale legge solo i dati esposti;
## l'arrampicata completa sara' collegata in una fase successiva.

@export var climb_height: float = 2.4
@export var climb_speed: float = 2.0
@export var max_weight: float = 120.0
@export var climb_id: String = "climb"


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	add_to_group("climbable_surfaces")
