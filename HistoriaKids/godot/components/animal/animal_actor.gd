class_name AnimalActor
extends Node3D

## Animale ambientale semplice (Fase 4): modello GLB statico + vagabondaggio
## dolce attorno al punto di origine, orientamento nella direzione di marcia e
## sguardo verso il giocatore quando e' vicino. I modelli sono senza rig:
## le animazioni idle/walk/flee complete richiedono armatura in Blender.

@export var animal_id: String = ""
@export var meet_radius: float = 2.4
@export var model_scene: PackedScene
@export var model_rotation_y_deg: float = 90.0
@export var model_scale: float = 1.0
@export var wander_radius: float = 1.6
@export var move_speed: float = 0.35
@export var look_distance: float = 4.5

var _home: Vector3
var _visual: Node3D
var _t: float = 0.0
var _phase: float = 0.0
var _heading: float = 0.0
var _player: Node3D = null
var _is_moving: bool = false
var _meet_timer: float = 0.0


func _ready() -> void:
	add_to_group("animali")
	_home = global_position
	_phase = absf(sin(_home.x * 12.9898 + _home.z * 78.233)) * TAU
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)
	if model_scene != null:
		var modello := model_scene.instantiate() as Node3D
		if modello != null:
			modello.name = "Modello"
			modello.rotation_degrees.y = model_rotation_y_deg
			modello.scale = Vector3.ONE * model_scale
			_visual.add_child(modello)
	if wander_radius <= 0.01:
		move_speed = 0.0
	if animal_id != "" and get_node_or_null("AudioAnimale") == null:
		var aac := AnimalAudioComponent.new()
		aac.name = "AudioAnimale"
		aac.animal_id = animal_id
		add_child(aac)


func _physics_process(delta: float) -> void:
	_t += delta
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	# se il giocatore e' vicino si ferma e lo guarda
	if _player != null:
		var d := _player.global_position - global_position
		d.y = 0.0
		_meet_timer -= delta
		if animal_id != "" and _meet_timer <= 0.0 and d.length() <= meet_radius:
			_meet_timer = 0.6
			Quests.notify_event("meet_animal", animal_id)
		if d.length() < look_distance:
			_is_moving = false
			if d.length_squared() > 0.01:
				var target := atan2(-d.x, -d.z)
				rotation.y = lerp_angle(rotation.y, target, clampf(delta * 3.5, 0.0, 1.0))
			if _visual != null:
				_visual.position.y = sin(_t * 1.8 + _phase) * 0.012
			return
	# vagabondaggio lento attorno alla casa
	if move_speed > 0.0 and wander_radius > 0.01:
		var ang := _phase + _t * 0.22
		var target_pos := _home + Vector3(cos(ang) * wander_radius, 0.0, sin(ang * 0.8) * wander_radius * 0.7)
		var to := target_pos - global_position
		to.y = 0.0
		var dist := to.length()
		if dist > 0.05:
			_is_moving = true
			var vel := to / dist * minf(move_speed, dist / maxf(delta, 0.001))
			global_position += vel * delta
			if vel.length_squared() > 0.001:
				_heading = atan2(-vel.x, -vel.z)
				rotation.y = lerp_angle(rotation.y, _heading, clampf(delta * 2.5, 0.0, 1.0))
		else:
			_is_moving = false
	if _visual != null:
		var bob := 0.018 if _is_moving else 0.010
		_visual.position.y = sin(_t * (4.5 if _is_moving else 1.6) + _phase) * bob
