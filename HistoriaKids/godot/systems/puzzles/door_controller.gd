class_name DoorController
extends Node3D

## Cancello mobile: si apre traslando lungo open_offset.
## Il corpo statico e la mesh sono figli del nodo e si muovono insieme.

@export var open_offset: Vector3 = Vector3(0.0, 2.45, 0.0)
@export var speed: float = 1.5
@export var start_open: bool = false

var aperto: bool = false
var _chiuso_pos: Vector3 = Vector3.ZERO
var _progress: float = 0.0
var _inizializzato: bool = false


func _ready() -> void:
	_chiuso_pos = position
	aperto = start_open
	_progress = 1.0 if start_open else 0.0
	_inizializzato = true
	position = _chiuso_pos + open_offset * _progress


func set_open(v: bool, instant: bool = false) -> void:
	if not _inizializzato:
		_chiuso_pos = position
		_inizializzato = true
	var cambiato := aperto != v
	aperto = v
	if cambiato and not instant:
		AudioManager.play_sfx_3d("door_creak" if v else "door_close", global_position, "SFX", 2, 0.04, -2.0)
	if instant:
		_progress = 1.0 if v else 0.0
		position = _chiuso_pos + open_offset * _progress


func is_open() -> bool:
	return aperto


func is_fully_open() -> bool:
	return aperto and _progress >= 0.999


func get_progress() -> float:
	return _progress


func _process(delta: float) -> void:
	if not _inizializzato:
		return
	var target := 1.0 if aperto else 0.0
	if not is_equal_approx(_progress, target):
		_progress = move_toward(_progress, target, speed * delta)
		position = _chiuso_pos + open_offset * _progress
