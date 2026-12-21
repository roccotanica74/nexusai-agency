class_name ObjectSocket
extends Area3D

## Alloggiamento generico: quando un InteractiveProp accettato si trova
## nell'area (per default con il centro dentro il volume) viene bloccato,
## agganciato al transform dello socket e diventa un elemento statico.

signal object_placed(prop: InteractiveProp)
signal object_removed(prop: InteractiveProp)

@export var accepted_ids: Array[String] = []
@export var snap_to_socket: bool = true
@export var lock_object: bool = true
@export var require_center_inside: bool = true

var locked_object: InteractiveProp = null


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body_entered)


func _accetta(prop: InteractiveProp) -> bool:
	if prop == null or prop.data == null:
		return false
	if accepted_ids.is_empty():
		return true
	return prop.data.id in accepted_ids


func _on_body_entered(body: Node) -> void:
	if require_center_inside:
		return
	_tenta_bloccare(body)


func _tenta_bloccare(body: Node) -> void:
	if locked_object != null:
		return
	if not (body is InteractiveProp):
		return
	var prop := body as InteractiveProp
	if prop.is_carried() or prop.is_locked():
		return
	if not _accetta(prop):
		return
	if require_center_inside and not _centro_dentro(prop):
		return
	_blocca(prop)


func _centro_dentro(prop: InteractiveProp) -> bool:
	var local := to_local(prop.global_position)
	var size := Vector3(1.6, 1.0, 1.6)
	var offset := Vector3.ZERO
	var cs := get_node_or_null("Shape") as CollisionShape3D
	if cs != null and cs.shape is BoxShape3D:
		var bs := cs.shape as BoxShape3D
		size = bs.size
		offset = cs.position
	local -= offset
	return absf(local.x) <= size.x * 0.5 and absf(local.y) <= size.y * 0.5 and absf(local.z) <= size.z * 0.5


func _physics_process(_delta: float) -> void:
	if locked_object != null:
		return
	if not require_center_inside:
		return
	for b in get_overlapping_bodies():
		if b is InteractiveProp:
			_tenta_bloccare(b)
			if locked_object != null:
				return


func _blocca(prop: InteractiveProp) -> void:
	var p = get_tree().get_first_node_in_group("player")
	if p != null and p.get("grabbed_prop") == prop and p.has_method("rilascia_oggetto_afferrato"):
		p.call("rilascia_oggetto_afferrato")
	locked_object = prop
	if lock_object:
		prop.lock_in_socket(self)
	object_placed.emit(prop)


func has_object() -> bool:
	return locked_object != null and is_instance_valid(locked_object)


func release_object() -> void:
	if locked_object == null:
		return
	var prop := locked_object
	locked_object = null
	prop.release_from_socket()
	object_removed.emit(prop)
