class_name PressurePlate
extends WeightTrigger

## Piastra a pressione visibile: estende WeightTrigger con base, piano
## mobile e cambio colore quando e' premuta.

var _piano: MeshInstance3D
var _base: MeshInstance3D
var _mat_piano: StandardMaterial3D


func _ready() -> void:
	super._ready()
	_costruisci_visivo()
	state_changed.connect(_on_state_changed)
	_aggiorna_visivo()


func _costruisci_visivo() -> void:
	if get_node_or_null("PianoPiastra") != null:
		return
	_base = MeshInstance3D.new()
	_base.name = "BasePiastra"
	var bm := BoxMesh.new()
	bm.size = Vector3(1.85, 0.04, 1.85)
	_base.mesh = bm
	var mb := StandardMaterial3D.new()
	mb.albedo_color = Color(0.32, 0.30, 0.27)
	mb.roughness = 0.95
	_base.material_override = mb
	_base.position = Vector3(0.0, 0.02, 0.0)
	add_child(_base)

	_piano = MeshInstance3D.new()
	_piano.name = "PianoPiastra"
	var pm := BoxMesh.new()
	pm.size = Vector3(1.55, 0.06, 1.55)
	_piano.mesh = pm
	_mat_piano = StandardMaterial3D.new()
	_mat_piano.albedo_color = Color(0.64, 0.60, 0.52)
	_mat_piano.roughness = 0.8
	_piano.material_override = _mat_piano
	_piano.position = Vector3(0.0, 0.055, 0.0)
	add_child(_piano)


func _on_state_changed(_active: bool) -> void:
	_aggiorna_visivo()


func _aggiorna_visivo() -> void:
	if _piano != null:
		_piano.position.y = 0.035 if active else 0.055
	if _mat_piano != null:
		_mat_piano.albedo_color = Color(0.45, 0.72, 0.38) if active else Color(0.64, 0.60, 0.52)
		_mat_piano.emission_enabled = active
		_mat_piano.emission = Color(0.25, 0.55, 0.20)
		_mat_piano.emission_energy_multiplier = 0.45 if active else 0.0
