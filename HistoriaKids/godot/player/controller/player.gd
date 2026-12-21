class_name PlayerController
extends CharacterBody3D

## Controller in terza persona con telecamera su SpringArm3D.
## Il modello del personaggio arriva da CharacterVisualData (GLB riggato + animazioni).

const SPEED := 3.6
const RUN_SPEED := 6.5
const JUMP_FORCE := 5.2
const GRAVITY := 16.0
const SPRING_BASE := 4.2
const MOUSE_SENS := 0.0024
const TOUCH_SENS := 0.0045

## Aggiungere un personaggio = nuovo .tres in resources/characters/ + una riga qui.
const CHARACTER_VISUALS: Array = [
	preload("res://resources/characters/luca_visual.tres"),
	preload("res://resources/characters/sofia_visual.tres"),
]

var frozen := false
var crawling := false
var prima_persona := false
var yaw := 0.0
var pitch := -0.22

@onready var pivot: Node3D = $CameraPivot
@onready var spring: SpringArm3D = $CameraPivot/SpringArm3D
@onready var cam: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var interaction_area: Area3D = $InteractionArea
@onready var visual: Node3D = $Visual

var _visual_data: CharacterVisualData = null
var _model: Node3D = null
var _anim: AnimationPlayer = null
var _tree: AnimationTree = null
var _playback: AnimationNodeStateMachinePlayback = null
var _state_node: StringName = &""
var _pickup_timer := 0.0
var _targets: Array = []
var _current: Interactable = null
var _touch_mode := false
var _look_index := -1
var _look_last := Vector2.ZERO


func _ready() -> void:
	add_to_group("player")
	floor_max_angle = deg_to_rad(50.0)
	# layer 1 = terreno/muri/personaggi, layer 2 = barriere invisibili dei fiumi
	collision_mask = 3
	_touch_mode = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	GameState.character_changed.connect(_apply_character)
	_apply_character()
	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)
	pivot.rotation.y = yaw
	spring.rotation.x = pitch
	spring.add_excluded_object(self)
	if not _touch_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _find_visual(id: String) -> CharacterVisualData:
	for res in CHARACTER_VISUALS:
		var d: CharacterVisualData = res as CharacterVisualData
		if d != null and d.id == id:
			return d
	return null


func _apply_character() -> void:
	_apply_placeholder_tint()

	var data: CharacterVisualData = _find_visual(GameState.selected_character)
	if data == null:
		data = _find_visual("luca")
	if data == null or data.model_scene == null:
		return
	_visual_data = data

	if _model != null and is_instance_valid(_model):
		_model.queue_free()
		_model = null
	_anim = null
	_tree = null
	_playback = null
	_state_node = &""

	_model = data.model_scene.instantiate() as Node3D
	_model.scale = Vector3.ONE * data.model_scale
	visual.add_child(_model)
	_anim = _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim != null:
		_configura_animazioni()
		_costruisci_albero()


func _apply_placeholder_tint() -> void:
	# colora i segnaposto Body/Head (nascosti) nel caso in cui il modello manchi
	var body := get_node_or_null("Visual/Body") as MeshInstance3D
	if body != null:
		var m := StandardMaterial3D.new()
		if GameState.selected_character == "sofia":
			m.albedo_color = Color(0.82, 0.32, 0.55)
		else:
			m.albedo_color = Color(0.22, 0.45, 0.85)
		m.roughness = 0.7
		body.material_override = m
	var head := get_node_or_null("Visual/Head") as MeshInstance3D
	if head != null:
		var hm := StandardMaterial3D.new()
		hm.albedo_color = Color(0.87, 0.68, 0.52)
		hm.roughness = 0.8
		head.material_override = hm


func _configura_animazioni() -> void:
	for nome in [_visual_data.anim_idle, _visual_data.anim_walk, _visual_data.anim_run, _visual_data.anim_talk]:
		var a: Animation = _anim.get_animation(nome)
		if a != null:
			a.loop_mode = Animation.LOOP_LINEAR
	var j: Animation = _anim.get_animation(_visual_data.anim_jump)
	if j != null:
		j.loop_mode = Animation.LOOP_NONE
	var pk: Animation = _anim.get_animation(_visual_data.anim_pickup)
	if pk != null:
		pk.loop_mode = Animation.LOOP_NONE


func _costruisci_albero() -> void:
	# AnimationTree con state machine piatta (skill godot-animation, pattern 2):
	# gli stati sono i nomi delle animazioni del GLB, le transizioni hanno crossfade.
	var nomi: Array[StringName] = [
		_visual_data.anim_idle, _visual_data.anim_walk, _visual_data.anim_run,
		_visual_data.anim_jump, _visual_data.anim_talk, _visual_data.anim_pickup,
	]
	var presenti: Array[StringName] = []
	for n in nomi:
		if _anim.has_animation(n):
			presenti.append(n)
	if presenti.is_empty():
		return
	var sm := AnimationNodeStateMachine.new()
	for i in presenti.size():
		var nodo := AnimationNodeAnimation.new()
		nodo.animation = presenti[i]
		sm.add_node(presenti[i], nodo, Vector2(i * 260.0, 0.0))
	for a in presenti:
		for b in presenti:
			if a == b:
				continue
			var tr := AnimationNodeStateMachineTransition.new()
			var uno_shot := a == _visual_data.anim_jump or b == _visual_data.anim_jump or a == _visual_data.anim_pickup or b == _visual_data.anim_pickup
			tr.xfade_time = 0.12 if uno_shot else 0.18
			sm.add_transition(a, b, tr)
	var tree := AnimationTree.new()
	tree.name = "AnimationTree"
	tree.tree_root = sm
	tree.active = true
	_model.add_child(tree)
	tree.anim_player = tree.get_path_to(_anim)
	_tree = tree
	_playback = tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	_state_node = &""
	if _playback != null:
		_playback.start(_visual_data.anim_idle)
		_state_node = _visual_data.anim_idle


func _go_state(nome: StringName) -> void:
	if _playback == null or nome == _state_node:
		return
	_state_node = nome
	_playback.travel(nome)


func _velocita_stato(nome: StringName) -> float:
	if nome == _visual_data.anim_walk:
		return 1.8
	if nome == _visual_data.anim_run:
		return 1.7
	return 1.0


func _update_animation(delta: float = 0.0) -> void:
	if _tree == null or _visual_data == null:
		return
	var voluto: StringName = _visual_data.anim_idle
	if _pickup_timer > 0.0:
		_pickup_timer -= delta
		voluto = _visual_data.anim_pickup
	elif frozen:
		voluto = _visual_data.anim_talk
	elif not is_on_floor():
		voluto = _visual_data.anim_jump
	else:
		var sp := Vector2(velocity.x, velocity.z).length()
		if sp > 0.2:
			voluto = _visual_data.anim_run if (Input.is_key_pressed(KEY_SHIFT) or Ui.run_held) else _visual_data.anim_walk
	_anim.speed_scale = _velocita_stato(voluto)
	_go_state(voluto)


func _physics_process(delta: float) -> void:
	if frozen:
		velocity = Vector3.ZERO
		move_and_slide()
		_aggiorna_visibilita_visual()
		_update_animation(delta)
		return

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	var input: Vector2 = Ui.move_vector
	if input.length() < 0.12:
		input = Vector2.ZERO
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			input.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			input.y += 1.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			input.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			input.x += 1.0
		if input.length() > 0.0:
			input = input.normalized()

	var dir := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, pivot.rotation.y)
	var speed := 1.25 if crawling else (RUN_SPEED if (Input.is_key_pressed(KEY_SHIFT) or Ui.run_held) else SPEED)
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed

	if not crawling and is_on_floor() and (Input.is_key_pressed(KEY_SPACE) or Ui.consume_jump()):
		velocity.y = JUMP_FORCE

	move_and_slide()

	if dir.length() > 0.01:
		var target := atan2(-dir.x, -dir.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, target, 8.0 * delta)

	_aggiorna_visibilita_visual()
	_update_animation(delta)


func _aggiorna_visibilita_visual() -> void:
	# negli spazi stretti (es. interno del pozzo) la telecamera si avvicina:
	# nascondo il modello quando la SpringArm e' troppo vicina per non coprire la vista
	if visual != null and spring != null:
		visual.visible = false if prima_persona else spring.get_hit_length() > 1.05


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			_try_interact()
		elif event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not frozen:
		yaw -= event.relative.x * MOUSE_SENS
		pitch = _limita_pitch(pitch - event.relative.y * MOUSE_SENS)
		pivot.rotation.y = yaw
		spring.rotation.x = pitch
	elif event is InputEventScreenTouch and not frozen:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.45 and _look_index == -1:
			_look_index = event.index
			_look_last = event.position
		elif not event.pressed and event.index == _look_index:
			_look_index = -1
	elif event is InputEventScreenDrag and event.index == _look_index and not frozen:
		var d: Vector2 = event.position - _look_last
		_look_last = event.position
		yaw -= d.x * TOUCH_SENS
		pitch = _limita_pitch(pitch - d.y * TOUCH_SENS)
		pivot.rotation.y = yaw
		spring.rotation.x = pitch


func _limita_pitch(v: float) -> float:
	if prima_persona:
		return clampf(v, -1.15, 1.15)
	return clampf(v, -1.15, 0.55)


func _process(_delta: float) -> void:
	if Ui.consume_interact():
		_try_interact()
	# interno del pozzo / domus: SpringArm piu' corta; e' la collisione con le pareti
	# a tenere la telecamera dentro, senza forzare lo sguardo.
	if spring != null:
		var limite := get_tree().get_first_node_in_group("limite_camera_pozzo")
		var dentro := false
		if limite != null and limite.has_method("contiene_player"):
			dentro = bool(limite.call("contiene_player", global_position))
		var limite_dom := get_tree().get_first_node_in_group("limite_camera_domus")
		var dentro_dom := false
		if limite_dom != null and limite_dom.has_method("contiene_player"):
			dentro_dom = bool(limite_dom.call("contiene_player", global_position))
		if prima_persona:
			spring.spring_length = 0.04
		elif crawling:
			spring.spring_length = 1.45
		elif dentro_dom:
			spring.spring_length = 2.45
		elif dentro:
			spring.spring_length = 2.35
		else:
			spring.spring_length = SPRING_BASE


func imposta_strisciamento(attivo: bool) -> void:
	# modalita' strisciamento: capsula abbassata, modello sdraiato a terra, camera bassa
	if crawling == attivo:
		return
	crawling = attivo
	var col := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if col != null and col.shape is CapsuleShape3D:
		var cap := col.shape as CapsuleShape3D
		if attivo:
			cap.height = 0.76
			col.position.y = 0.38
		else:
			cap.height = 1.6
			col.position.y = 0.8
	if visual != null:
		visual.rotation.x = -PI / 2.0 if attivo else 0.0
		visual.position.y = 0.34 if attivo else 0.0
	if pivot != null:
		if prima_persona:
			pivot.position.y = 0.44 if attivo else 1.52
		else:
			pivot.position.y = 0.62 if attivo else 1.35
	if attivo:
		velocity.y = 0.0


func imposta_prima_persona(attivo: bool) -> void:
	# dentro la camera sepolcrale: prima persona, modello nascosto, niente SpringArm
	prima_persona = attivo
	if pivot != null:
		if attivo:
			pivot.position.y = 0.44 if crawling else 1.52
		else:
			pivot.position.y = 0.62 if crawling else 1.35
	if visual != null and attivo:
		visual.visible = false
	if spring != null:
		spring.spring_length = 0.04 if attivo else SPRING_BASE
	if not attivo:
		spring.rotation.x = pitch
		pivot.rotation.y = yaw


func _try_interact() -> void:
	if _current == null or frozen:
		return
	if not _current.can_interact():
		return
	var era_reperto: bool = _current is Collectible
	_current.interact()
	if era_reperto and _visual_data != null:
		# animazione di presa: allunga il braccio e raccoglie l'oggetto
		_pickup_timer = _visual_data.pickup_duration


func _on_area_entered(area: Area3D) -> void:
	if area is Interactable:
		if not _targets.has(area):
			_targets.append(area)
		_refresh_target()


func _on_area_exited(area: Area3D) -> void:
	if area in _targets:
		_targets.erase(area)
	if area is EducationalNPC:
		(area as EducationalNPC).set_focused(false)
	_refresh_target()


func _refresh_target() -> void:
	var best: Interactable = null
	var best_d := 9999.0
	for t in _targets:
		if not is_instance_valid(t):
			continue
		var it := t as Interactable
		if it == null or not it.can_interact():
			continue
		var d := global_position.distance_to(it.global_position)
		if d < best_d:
			best_d = d
			best = it
	if best == _current:
		return
	if _current is EducationalNPC:
		(_current as EducationalNPC).set_focused(false)
	_current = best
	if _current != null:
		if _current is EducationalNPC:
			(_current as EducationalNPC).set_focused(true)
		Ui.set_prompt(_current.get_prompt())
	else:
		Ui.clear_prompt()
