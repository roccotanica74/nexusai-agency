class_name AnimalAudioComponent
extends Node3D

## Componente audio per animale: emette versi periodici in audio 3D sul bus
## "Animals" quando il giocatore e' abbastanza vicino. Le varianti e il pitch
## sono scelti casualmente dal pool centrale di AudioManager.

@export var animal_id: String = "pecora"
@export var min_interval: float = 6.0
@export var max_interval: float = 12.0
@export var max_distance: float = 18.0
@export var volume_db: float = -3.0
@export var bus: String = "Animals"
@export var priority: int = 1
@export var start_delay_min: float = 1.5
@export var start_delay_max: float = 5.0

var _timer: float = 3.0
var _rng := RandomNumberGenerator.new()
var play_count: int = 0
var last_sound_id: String = ""


func _ready() -> void:
	add_to_group("audio_animali")
	_rng.randomize()
	_timer = _rng.randf_range(start_delay_min, start_delay_max)


func _process(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = _rng.randf_range(min_interval, max_interval)
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	if player.global_position.distance_to(global_position) > max_distance:
		return
	var id := "animal_" + animal_id
	if AudioManager.play_sfx_3d(id, global_position, bus, priority, 0.08, volume_db):
		play_count += 1
		last_sound_id = id


func forzare_verso() -> bool:
	var id := "animal_" + animal_id
	if AudioManager.play_sfx_3d(id, global_position, bus, priority, 0.08, volume_db):
		play_count += 1
		last_sound_id = id
		return true
	return false
