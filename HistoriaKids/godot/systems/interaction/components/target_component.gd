class_name TargetComponent
extends StaticBody3D

## Bersaglio per le prove di precisione con l'Arco (Fase 4).
## Riceve il colpo tramite colpito(), oscilla e segnala target_hit.

signal target_hit

var _osc := 0.0
var _colpito_volte := 0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	add_to_group("bersagli")


func colpito() -> bool:
	if _osc > 0.05:
		return false
	_osc = 1.0
	_colpito_volte += 1
	target_hit.emit()
	return true


func get_hit_count() -> int:
	return _colpito_volte


func _process(delta: float) -> void:
	if _osc > 0.0:
		_osc = maxf(_osc - delta * 2.2, 0.0)
		rotation.z = sin((1.0 - _osc) * 22.0) * 0.10 * _osc
	elif not is_zero_approx(rotation.z):
		rotation.z = 0.0
