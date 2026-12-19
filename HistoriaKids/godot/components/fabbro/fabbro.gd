extends Node3D

## Fabbro della capanna visitabile: lavora il bronzo vicino al fuoco (animazione "work").
## Quando il giocatore entra nella capanna si ferma e lo guarda (animazione "idle").

@export var capanna: Node3D
var _anim: AnimationPlayer
var _player: Node3D
var _yaw_lavoro := 0.0
var _raggio_interno := 2.75


func _ready() -> void:
	_yaw_lavoro = rotation.y
	_anim = find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim != null:
		for nome in ["idle", "work"]:
			if _anim.has_animation(nome):
				var a: Animation = _anim.get_animation(nome)
				a.loop_mode = Animation.LOOP_LINEAR
		_avvia("work")


func _avvia(nome: String) -> void:
	if _anim == null:
		return
	if _anim.has_animation(nome) and _anim.current_animation != nome:
		_anim.play(nome, 0.25)


func _process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player == null:
		return
	var dentro := false
	if capanna != null:
		var lp: Vector3 = capanna.to_local(_player.global_position)
		dentro = Vector2(lp.x, lp.z).length() < _raggio_interno
	else:
		dentro = global_position.distance_to(_player.global_position) < 3.0
	if dentro:
		_avvia("idle")
		var d: Vector3 = _player.global_position - global_position
		d.y = 0.0
		if d.length_squared() > 0.01:
			var target := atan2(-d.x, -d.z)
			rotation.y = lerp_angle(rotation.y, target, clamp(delta * 6.0, 0.0, 1.0))
	else:
		_avvia("work")
		rotation.y = lerp_angle(rotation.y, _yaw_lavoro, clamp(delta * 4.0, 0.0, 1.0))
