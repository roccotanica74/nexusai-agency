class_name FloatingComponent
extends Node

## Galleggiamento semplice per RigidBody3D: quando il corpo scende sotto il
## livello dell'acqua viene spinto verso l'alto con una molla smorzata.
## Configurabile dall'Inspector (water_level e' in coordinate globali).

@export var water_level: float = -0.42
@export var float_height: float = 0.38
@export var buoyancy: float = 28.0
@export var damping: float = 6.0
@export var horizontal_drag: float = 1.2
var active: bool = true


func _physics_process(delta: float) -> void:
	if not active:
		return
	var body := get_parent() as RigidBody3D
	if body == null or body.freeze:
		return
	var target_y := water_level + float_height
	if body.global_position.y >= target_y + 0.15:
		return
	var err := target_y - body.global_position.y
	var acc := err * buoyancy - body.linear_velocity.y * damping
	body.linear_velocity.y += clampf(acc * delta, -2.0, 8.0)
	body.linear_velocity.x = move_toward(body.linear_velocity.x, 0.0, horizontal_drag * delta)
	body.linear_velocity.z = move_toward(body.linear_velocity.z, 0.0, horizontal_drag * delta)
	body.angular_velocity.x = move_toward(body.angular_velocity.x, 0.0, 4.0 * delta)
	body.angular_velocity.z = move_toward(body.angular_velocity.z, 0.0, 4.0 * delta)
