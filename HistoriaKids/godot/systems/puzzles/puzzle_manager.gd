class_name PuzzleManager
extends Node

## Coordina un enigma semplice: una WeightTrigger/PressurePlate apre un
## DoorController, assegna la ricompensa una sola volta, salva lo stato in
## GameState e supporta il reset.

signal puzzle_solved(puzzle_id: String)
signal puzzle_reset(puzzle_id: String)

@export var puzzle_id: String = "puzzle"
@export var title: String = "Enigma"
@export var reward_xp: int = 200
@export var plate_path: NodePath
@export var door_path: NodePath

var solved: bool = false
var plate: WeightTrigger = null
var door: DoorController = null


func _ready() -> void:
	if plate_path != NodePath():
		plate = get_node_or_null(plate_path) as WeightTrigger
	if door_path != NodePath():
		door = get_node_or_null(door_path) as DoorController
	if plate != null:
		plate.state_changed.connect(_on_plate_state)
	if GameState.is_puzzle_solved(puzzle_id):
		_set_solved(true, true)
	else:
		call_deferred("valuta")


func valuta() -> void:
	if solved:
		return
	if plate != null:
		plate.force_evaluate()
		if plate.active:
			_risolvi()


func _on_plate_state(active: bool) -> void:
	if active:
		_risolvi()


func _risolvi() -> void:
	if solved:
		return
	GameState.complete_puzzle(puzzle_id, reward_xp)
	_set_solved(true, false)
	AudioManager.play_sfx("puzzle_solved", -1.0)
	if Ui != null:
		Ui.show_toast("Enigma risolto: " + title + " (+%d XP)" % reward_xp)
	Quests.notify_event("solve_puzzle", puzzle_id)
	puzzle_solved.emit(puzzle_id)


func _set_solved(v: bool, instant: bool) -> void:
	solved = v
	if door != null:
		door.set_open(v, instant)


func reset_puzzle() -> void:
	solved = false
	GameState.revoke_puzzle(puzzle_id, reward_xp)
	if door != null:
		door.set_open(false, true)
	puzzle_reset.emit(puzzle_id)
	call_deferred("valuta")
