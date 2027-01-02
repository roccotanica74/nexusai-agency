class_name Pintadera
extends Node3D

## Pintadera nuragica collezionabile (moneta da raccogliere).
## Si raccoglie automaticamente avvicinandosi; il conteggio e gli ID raccolti
## sono salvati in GameState e ripristinati alla riapertura del gioco.

const MODELLO := preload("res://assets/models/oggetti/Pintadera_v01.glb")

@export var pintadera_id: String = ""

var _visual: Node3D = null
var _t: float = 0.0
var _check_timer: float = 0.0
var _raccolta: bool = false


func _ready() -> void:
	add_to_group("pintadere")
	if pintadera_id == "":
		pintadera_id = "pintadera_" + str(get_instance_id())
	if GameState.ha_pintadera(pintadera_id):
		queue_free()
		return
	_build_visual()


func _build_visual() -> void:
	_visual = Node3D.new()
	_visual.name = "Visual"
	_visual.position = Vector3(0.0, 0.52, 0.0)
	add_child(_visual)
	if MODELLO != null:
		var modello := MODELLO.instantiate() as Node3D
		if modello != null:
			modello.name = "Modello"
			modello.scale = Vector3.ONE * 0.19
			# Il disegno inciso della Pintadera e' sul lato +Z del modello:
			# ruotando di -90 attorno a X il lato decorato guarda in alto (+Y)
			# e il giocatore vede il disegno, non il retro piatto.
			modello.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
			_visual.add_child(modello)
	# Con centinaia di pintadere per area, oltre una certa distanza non serve
	# disegnarle: restano comunque raccoglibili avvicinandosi.
	var mesh_nodes: Array = []
	if _visual is MeshInstance3D:
		mesh_nodes.append(_visual)
	mesh_nodes.append_array(_visual.find_children("*", "MeshInstance3D", true, false))
	for mn_v in mesh_nodes:
		var mn := mn_v as MeshInstance3D
		if mn != null:
			mn.visibility_range_end = 55.0
			mn.visibility_range_end_margin = 6.0


func _process(delta: float) -> void:
	if _raccolta:
		return
	_t += delta
	if _visual != null:
		_visual.rotation.y = _t * 1.8
		_visual.position.y = 0.52 + sin(_t * 2.6) * 0.06
	_check_timer -= delta
	if _check_timer > 0.0:
		return
	_check_timer = 0.15
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl == null:
		return
	var dx := pl.global_position.x - global_position.x
	var dz := pl.global_position.z - global_position.z
	var dy := pl.global_position.y - global_position.y
	if Vector2(dx, dz).length() <= 1.35 and absf(dy) <= 2.2:
		_raccogli()


func forza_raccolta() -> void:
	_raccogli()


func _raccogli() -> void:
	if _raccolta:
		return
	_raccolta = true
	if GameState.raccogli_pintadera(pintadera_id):
		if AudioManager != null:
			AudioManager.play_sfx("ui_coins", -2.0)
		if Ui != null:
			Ui.show_toast("Pintadera raccolta! Totale: %d" % GameState.pintadere_raccolte)
	queue_free()
