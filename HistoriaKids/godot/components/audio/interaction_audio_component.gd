class_name InteractionAudioComponent
extends Node3D

## Componente audio riusabile per oggetti e strumenti: riproduce un suono in
## audio 3D (AudioStreamPlayer3D del pool di AudioManager) con cooldown,
## priorita' e variazione di pitch/volume. Puo' essere agganciato a qualsiasi
## nodo (bersaglio, NPC, oggetto interattivo, ecc.).

@export var sound_id: String = "item_pickup"
@export var bus: String = "SFX"
@export var priority: int = 2
@export var cooldown: float = 0.15
@export var volume_db: float = -2.0
@export var pitch_jitter: float = 0.05
@export var auto_play_on_ready: bool = false

var _cd: float = 0.0
var play_count: int = 0
var last_sound_id: String = ""


func _ready() -> void:
	add_to_group("audio_interazione")
	if auto_play_on_ready:
		play()


func _process(delta: float) -> void:
	if _cd > 0.0:
		_cd = maxf(_cd - delta, 0.0)


func play(sound_override: String = "") -> bool:
	if _cd > 0.0:
		return false
	var id := sound_override if sound_override != "" else sound_id
	if id == "":
		return false
	if AudioManager.play_sfx_3d(id, global_position, bus, priority, pitch_jitter, volume_db):
		_cd = cooldown
		play_count += 1
		last_sound_id = id
		return true
	return false
