class_name InteractiveProp
extends RigidBody3D

## Oggetto fisico generico guidato da una risorsa InteractiveObjectData.
## I componenti (trasporto, spinta, trascinamento, galleggiamento) vengono
## aggiunti automaticamente in base ai flag della risorsa: nessuno script
## specifico per ogni modello.

@export var data: InteractiveObjectData

var _carried: bool = false
var _socket: Node3D = null
var _interactable: PropInteractable = null
var _original_layer: int = 1
var _original_mask: int = 1


func _ready() -> void:
	add_to_group("interactive_props")
	_original_layer = collision_layer
	_original_mask = collision_mask
	if data != null:
		mass = maxf(data.weight, 0.1)
		if data.carryable and get_node_or_null("CarryableComponent") == null:
			var c := CarryableComponent.new()
			c.name = "CarryableComponent"
			add_child(c)
		if data.pushable and get_node_or_null("PushableComponent") == null:
			var pu := PushableComponent.new()
			pu.name = "PushableComponent"
			add_child(pu)
		if data.pullable and get_node_or_null("PullableComponent") == null:
			var pl := PullableComponent.new()
			pl.name = "PullableComponent"
			add_child(pl)
		if data.floating and get_node_or_null("FloatingComponent") == null:
			var f := FloatingComponent.new()
			f.name = "FloatingComponent"
			add_child(f)
		if get_node_or_null("PropInteractable") == null:
			var area := PropInteractable.new()
			area.name = "PropInteractable"
			area.prop = self
			var cs := CollisionShape3D.new()
			cs.name = "Shape"
			var s := SphereShape3D.new()
			s.radius = maxf(data.interaction_radius, 0.3)
			cs.shape = s
			area.add_child(cs)
			add_child(area)
			_interactable = area
	else:
		_interactable = get_node_or_null("PropInteractable") as PropInteractable


func get_prop_interactable() -> PropInteractable:
	if _interactable == null or not is_instance_valid(_interactable):
		_interactable = get_node_or_null("PropInteractable") as PropInteractable
	return _interactable


func can_carry() -> bool:
	if data == null or not data.carryable:
		return false
	if _socket != null or _carried:
		return false
	var comp := get_node_or_null("CarryableComponent")
	if comp == null:
		return false
	if comp is CarryableComponent:
		return (comp as CarryableComponent).puo_trasportare(mass)
	return true


func can_push_or_pull() -> bool:
	if data == null or not (data.pushable or data.pullable):
		return false
	return _socket == null and not _carried


func is_carried() -> bool:
	return _carried


func is_locked() -> bool:
	return _socket != null


func raccogli(player: Node3D) -> bool:
	if not can_carry() or player == null:
		return false
	_carried = true
	freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	freeze = true
	sleeping = false
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	var pi := get_prop_interactable()
	if pi != null:
		pi.enabled = false
	return true


func lascia(player: Node3D, posizione: Vector3) -> void:
	if not _carried:
		return
	_carried = false
	var vel := Vector3.ZERO
	if player != null and player is CharacterBody3D:
		var cb := player as CharacterBody3D
		vel = Vector3(cb.velocity.x * 0.7, 0.1, cb.velocity.z * 0.7)
	global_position = posizione
	freeze = false
	sleeping = false
	collision_layer = _original_layer
	collision_mask = _original_mask
	linear_velocity = vel
	angular_velocity = Vector3.ZERO
	var pi := get_prop_interactable()
	if pi != null:
		pi.enabled = true


func imposta_afferrato(attivo: bool) -> void:
	lock_rotation = attivo
	if not attivo:
		linear_velocity.x = move_toward(linear_velocity.x, 0.0, 0.6)
		linear_velocity.z = move_toward(linear_velocity.z, 0.0, 0.6)
	sleeping = false


func lock_in_socket(socket: Node3D) -> void:
	if socket == null or _socket != null:
		return
	if _carried:
		_carried = false
	_socket = socket
	freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	freeze = true
	sleeping = false
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	lock_rotation = false
	collision_layer = _original_layer
	collision_mask = _original_mask
	if socket.get("snap_to_socket") == null or bool(socket.get("snap_to_socket")):
		global_transform = socket.global_transform
	var pi := get_prop_interactable()
	if pi != null:
		pi.enabled = false


func release_from_socket() -> void:
	if _socket == null:
		return
	_socket = null
	freeze = false
	sleeping = false
	var pi := get_prop_interactable()
	if pi != null:
		pi.enabled = true
