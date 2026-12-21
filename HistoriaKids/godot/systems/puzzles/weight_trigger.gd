class_name WeightTrigger
extends Area3D

## Attivatore a peso: si attiva quando il peso totale dei corpi fisici
## sopra l'area raggiunge required_weight. Ignora i personaggi.

signal state_changed(active: bool)
signal activated
signal deactivated

@export var required_weight: float = 7.0
@export var accepted_group: String = ""
@export var check_interval: float = 0.05

var total_weight: float = 0.0
var active: bool = false
var _timer: float = 0.0


func _init() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	_assicura_forma()


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var box := BoxShape3D.new()
	box.size = Vector3(1.6, 0.3, 1.6)
	cs.shape = box
	cs.position = Vector3(0.0, 0.15, 0.0)
	add_child(cs)


func _physics_process(delta: float) -> void:
	_timer += delta
	if _timer >= check_interval:
		_timer = 0.0
		valuta()


func valuta() -> bool:
	var totale := 0.0
	for b in get_overlapping_bodies():
		if b == null:
			continue
		if b is RigidBody3D:
			if b is InteractiveProp:
				var prop := b as InteractiveProp
				if prop.is_carried():
					continue
				if accepted_group != "" and not prop.is_in_group(accepted_group):
					continue
				if prop.data != null:
					totale += prop.data.weight
				else:
					totale += prop.mass
			elif accepted_group == "" or (b as Node).is_in_group(accepted_group):
				totale += (b as RigidBody3D).mass
	total_weight = totale
	var nuovo := total_weight >= required_weight and total_weight > 0.0
	if nuovo != active:
		active = nuovo
		state_changed.emit(active)
		if active:
			activated.emit()
		else:
			deactivated.emit()
	return active


func force_evaluate() -> bool:
	return valuta()
