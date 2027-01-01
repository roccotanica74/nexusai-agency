class_name PlayerController
extends CharacterBody3D

## Controller in terza persona con telecamera su SpringArm3D.
## Movimento: camminata, corsa, salto con coyote time/buffer, piccolo scalino,
## accovacciamento, trasporto, spinta/trascinamento, torcia.
## Il modello del personaggio arriva da CharacterVisualData (GLB riggato + animazioni).

const SPEED := 3.0
## Dopo 4 s consecutivi di camminata in avanti la velocita' aumenta un po'.
const SPEED_PROLUNGATA := 4.3
const TEMPO_AVANTI_PROLUNGATO := 4.0
## Oscillazione verticale minima della camera durante la camminata (m).
const HEADBOB_AMPIEZZA := 0.038
const RUN_SPEED := 6.5
const CROUCH_SPEED := 1.8
const CRAWL_SPEED := 1.25
const CARRY_SPEED_FACTOR := 0.8
const PUSH_SPEED := 2.2
const JUMP_FORCE := 5.2
const GRAVITY := 16.0
const JUMP_BUFFER := 0.14
const COYOTE_TIME := 0.12
const DOUBLE_TAP_WINDOW := 0.32
const STEP_HEIGHT := 0.32
const FALL_THRESHOLD := -60.0
const SPRING_BASE := 4.2
const MOUSE_SENS := 0.0024
const TOUCH_SENS := 0.0045

## Aggiungere un personaggio = nuovo .tres in resources/characters/ + una riga qui.
const CHARACTER_VISUALS: Array = [
	preload("res://resources/characters/luca_visual.tres"),
	preload("res://resources/characters/sofia_visual.tres"),
]

const SPRITE_FIAMMA := preload("res://assets/textures/fx/fiamma.png")
## Mano realistica con bracciale in pelle e pelliccia (da immagine Desktop).
const MANO_BRACCIALE := preload("res://assets/models/oggetti/ManoBracciale_v01.glb")

## Trasformazioni dell'oggetto impugnato nella vista in prima persona
## (mano in basso a destra, oggetto appoggiato nel palmo).
const VIEW_TOOL_TRASFORMAZIONI := {
	"torcia": {"pos": Vector3(0.025, -0.27, 0.005), "rot": Vector3(-8.0, 0.0, -6.0), "scale": Vector3.ONE * 0.55},
	"vaso": {"pos": Vector3(0.0, -0.14, -0.01), "rot": Vector3(0.0, 20.0, 0.0), "scale": Vector3.ONE * 0.62},
	"corda": {"pos": Vector3(-0.02, -0.105, 0.02), "rot": Vector3(-78.0, 28.0, 10.0), "scale": Vector3.ONE * 0.62},
	"tavola": {"pos": Vector3(0.02, 0.0, 0.0), "rot": Vector3(0.0, 0.0, 84.0), "scale": Vector3.ONE * 0.36},
	"bastone": {"pos": Vector3(0.01, -0.24, -0.01), "rot": Vector3(-6.0, 0.0, -5.0), "scale": Vector3.ONE * 0.48},
	"pagnotta": {"pos": Vector3(0.0, -0.10, 0.0), "rot": Vector3(0.0, 20.0, 0.0), "scale": Vector3.ONE * 0.55},
	"formaggio": {"pos": Vector3(0.0, -0.10, 0.0), "rot": Vector3(0.0, 20.0, 0.0), "scale": Vector3.ONE * 0.60},
	"banchetto": {"pos": Vector3(0.0, -0.08, 0.0), "rot": Vector3(0.0, 15.0, 0.0), "scale": Vector3.ONE * 0.42},
	"borraccia": {"pos": Vector3(0.0, -0.12, 0.0), "rot": Vector3(0.0, 15.0, 0.0), "scale": Vector3.ONE * 0.55},
	"cesta": {"pos": Vector3(0.0, -0.08, 0.0), "rot": Vector3(0.0, 20.0, 0.0), "scale": Vector3.ONE * 0.60},
	"sacca": {"pos": Vector3(0.0, -0.08, 0.0), "rot": Vector3(0.0, 15.0, 0.0), "scale": Vector3.ONE * 0.60},
	"martello": {"pos": Vector3(0.0, -0.14, 0.0), "rot": Vector3(0.0, 0.0, -8.0), "scale": Vector3.ONE * 0.55},
	"ascia": {"pos": Vector3(0.0, -0.14, 0.0), "rot": Vector3(0.0, 0.0, -8.0), "scale": Vector3.ONE * 0.55},
	"arco": {"pos": Vector3(0.0, -0.10, 0.0), "rot": Vector3(0.0, 0.0, 8.0), "scale": Vector3.ONE * 0.55},
}
## Punto di presa (altezza dal base del modello) nella mano in terza persona.
const GRIP_TERZA_PERSONA := {
	"torcia": 0.20, "vaso": 0.16, "corda": 0.07, "tavola": 0.0, "bastone": 0.28,
	"cesta": 0.12, "sacca": 0.10, "martello": 0.16, "ascia": 0.16, "arco": 0.26,
	"pagnotta": 0.08, "formaggio": 0.06, "banchetto": 0.06, "borraccia": 0.12,
}

var frozen := false
var crawling := false
var prima_persona := false
var abbassato := false
var yaw := 0.0
var pitch := -0.22
## Vista scelta dal giocatore nel menu ("third" o "first") e vista forzata
## temporaneamente dagli interni (es. tunnel della domus).
var _vista_preferita := "third"
var _prima_persona_forzata := false

# Interazione fisica
var carried_prop: InteractiveProp = null
var grabbed_prop: InteractiveProp = null
# Strumenti
var equipped_tool: String = ""
var torch_active: bool = false
var vaso_pieno: bool = false
## true se l'acqua nel vaso proviene dalla sorgente (richiesta per la missione).
var vaso_da_sorgente: bool = false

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

var _coyote := 0.0
var _jump_buffer := 0.0
var _tempo_salto := 0.0
var _ultimo_tap_salto := -10.0
var _salto_in_corso := false
var _y_partenza_salto := 0.0
var _super_salto_pronto := true
var _respawn_position := Vector3.ZERO
var _respawn_yaw := 0.0
var _start_position := Vector3.ZERO
var _start_yaw := 0.0
var _ha_checkpoint := false
var _checkpoint_id := ""
var _torch_anchor: Node3D = null
var _torch_light: OmniLight3D = null
var _torch_flame: MeshInstance3D = null
var _held_tool_anchor: Node3D = null
var _held_tool_model: Node3D = null
var _held_hand: Node3D = null
var _view_hand_root: Node3D = null
var _view_tool_root: Node3D = null
var _view_tool_model: Node3D = null
var _held_tool_base_pos := Vector3(0.30, 0.55, -0.20)
var _tempo_mano := 0.0
var _step_accum := 0.0
var _superficie_audio := "erba"
var _era_a_terra := true
var _audio_interno := false
var _tempo_avanti := 0.0
var _vel_camminata := SPEED
var _bob_fase := 0.0
var _bob_intensita := 0.0


func _ready() -> void:
	InputActions.ensure()
	add_to_group("player")
	floor_max_angle = deg_to_rad(50.0)
	floor_snap_length = 0.35
	floor_stop_on_slope = true
	# layer 1 = terreno/muri/personaggi/oggetti, layer 2 = barriere invisibili dei fiumi
	collision_mask = 3
	_touch_mode = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	GameState.character_changed.connect(_apply_character)
	GameState.inventory_changed.connect(_aggiorna_stato_ui)
	if not GameState.camera_mode_changed.is_connected(_on_camera_mode_changed):
		GameState.camera_mode_changed.connect(_on_camera_mode_changed)
	_vista_preferita = GameState.get_camera_mode()
	_prima_persona_forzata = false
	prima_persona = _vista_preferita == "first"
	vaso_pieno = GameState.vase_state == "FULL"
	vaso_da_sorgente = vaso_pieno and GameState.vase_from_spring
	_apply_character()
	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)
	pivot.rotation.y = yaw
	spring.rotation.x = pitch
	spring.add_excluded_object(self)
	_crea_torcia()
	_applica_vista_camera()
	_respawn_position = global_position
	_respawn_yaw = yaw
	_start_position = global_position
	_start_yaw = yaw
	_ha_checkpoint = true
	call_deferred("_aggiorna_stato_ui")
	# Sul Web il pointer lock richiede un gesto dell'utente: si attiva cliccando
	# sul gioco (vedi _unhandled_input). Su desktop resta catturato all'avvio.
	if not _touch_mode and not OS.has_feature("headless") and not OS.has_feature("web"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _crea_torcia() -> void:
	_torch_anchor = Node3D.new()
	_torch_anchor.name = "Torcia"
	_torch_anchor.position = Vector3(0.32, 1.35, -0.35)
	add_child(_torch_anchor)

	_torch_light = OmniLight3D.new()
	_torch_light.name = "LuceTorcia"
	_torch_light.light_color = Color(1.0, 0.72, 0.38)
	_torch_light.light_energy = 2.8
	_torch_light.omni_range = 9.5
	_torch_light.omni_attenuation = 1.15
	_torch_light.shadow_enabled = false
	_torch_light.position = Vector3(0.0, 0.18, -0.15)
	add_child(_torch_light)
	_torch_light.reparent(_torch_anchor, false)

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = SPRITE_FIAMMA
	mat.albedo_color = Color(1.0, 0.92, 0.72, 1.0)
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_torch_flame = MeshInstance3D.new()
	_torch_flame.name = "FiammaTorcia"
	var quad := QuadMesh.new()
	quad.size = Vector2(0.22, 0.34)
	quad.material = mat
	_torch_flame.mesh = quad
	_torch_flame.position = Vector3(0.0, 0.32, 0.0)
	_torch_anchor.add_child(_torch_flame)
	_held_tool_anchor = Node3D.new()
	_held_tool_anchor.name = "StrumentoEquipaggiato"
	_held_tool_anchor.position = Vector3(0.30, 0.55, -0.20)
	_held_tool_base_pos = _held_tool_anchor.position
	if visual != null:
		visual.add_child(_held_tool_anchor)
		# mano che impugna l'oggetto anche in terza persona
		_held_hand = _crea_mesh_mano(1.0)
		_held_hand.name = "ManoStrumento"
		_held_hand.visible = false
		_held_tool_anchor.add_child(_held_hand)
	_crea_mano_vista()
	_applica_torcia()


func _crea_mano_vista() -> void:
	# Mano in prima persona, figlia della telecamera: impugna l'oggetto e
	# oscilla leggermente con il passo (vedi _aggiorna_mano_camminata).
	if cam == null:
		return
	_view_hand_root = Node3D.new()
	_view_hand_root.name = "ManoPrimaPersona"
	_view_hand_root.position = Vector3(0.30, -0.30, -0.60)
	_view_hand_root.visible = false
	cam.add_child(_view_hand_root)
	var mano := _crea_mesh_mano(1.0)
	mano.name = "Mano"
	_view_hand_root.add_child(mano)
	_view_tool_root = Node3D.new()
	_view_tool_root.name = "OggettoInMano"
	_view_hand_root.add_child(_view_tool_root)


func _crea_mesh_mano(scala: float = 1.0) -> Node3D:
	# Mano + avambraccio realistici (bracciale in pelle e pelliccia) dal modello
	# 3D generato dall'immagine Desktop; l'origine del nodo e' nel punto di presa
	# tra pollice e dita, cosi' l'oggetto impugnato resta agganciato alla mano.
	var mano := Node3D.new()
	mano.name = "Mano3D"
	mano.scale = Vector3.ONE * scala
	var modello := MANO_BRACCIALE.instantiate() as Node3D
	if modello == null:
		return mano
	modello.name = "ModelloMano"
	for nodo in modello.find_children("*", "MeshInstance3D", true, false):
		var mi := nodo as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for si in range(mi.mesh.get_surface_count()):
			var mat := mi.get_active_material(si) as BaseMaterial3D
			if mat != null:
				var m2 := mat.duplicate() as BaseMaterial3D
				m2.metallic = 0.0
				m2.roughness = 0.86
				m2.metallic_specular = 0.24
				mi.set_surface_override_material(si, m2)
	# orientamento: dita verso sinistra/alto/avanti, avambraccio verso il basso a destra
	var rot_mano := Basis.from_euler(Vector3(deg_to_rad(-6.0), deg_to_rad(-28.0), deg_to_rad(-36.0)))
	var presa_locale := Vector3(-0.145, 0.145, 0.045)
	modello.transform = Transform3D(rot_mano, rot_mano * (-presa_locale))
	mano.add_child(modello)
	return mano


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
	# AnimationTree con state machine piatta: gli stati sono i nomi delle
	# animazioni del GLB, le transizioni hanno crossfade.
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


func _is_sprinting() -> bool:
	return Input.is_action_pressed("sprint") or Ui.run_held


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
			voluto = _visual_data.anim_run if (_is_sprinting() and not crawling and not abbassato and carried_prop == null) else _visual_data.anim_walk
	_anim.speed_scale = _velocita_stato(voluto)
	_go_state(voluto)


# ---------------------------------------------------------------- input movimento

func _leggi_input_movimento() -> Vector2:
	var input: Vector2 = Ui.move_vector
	var kb: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back", InputActions.DEADZONE)
	if kb.length() > 0.12:
		input = kb
	elif input.length() < 0.12:
		input = Vector2.ZERO
	if input.length() > 1.0:
		input = input.normalized()
	return input


func _physics_process(delta: float) -> void:
	if frozen:
		velocity = Vector3.ZERO
		move_and_slide()
		_era_a_terra = is_on_floor()
		_tempo_avanti = 0.0
		_vel_camminata = SPEED
		_aggiorna_bob_camera(delta, Vector3.ZERO, 0.0)
		_aggiorna_mano_camminata(delta)
		_aggiorna_visibilita_visual()
		_update_animation(delta)
		return

	_check_fall()

	# timer salto
	_tempo_salto += delta
	if is_on_floor():
		_coyote = COYOTE_TIME
		# atterrato: il salto doppio torna disponibile
		if velocity.y <= 0.05:
			_salto_in_corso = false
			_super_salto_pronto = true
	else:
		_coyote = maxf(_coyote - delta, 0.0)
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	if Input.is_action_just_pressed("jump") or Ui.consume_jump():
		var doppio_tap := (_tempo_salto - _ultimo_tap_salto) <= DOUBLE_TAP_WINDOW
		_ultimo_tap_salto = _tempo_salto
		if doppio_tap and _salto_in_corso and not is_on_floor() and _super_salto_pronto \
				and not crawling and not abbassato and grabbed_prop == null:
			# doppio tocco ravvicinato del salto: raddoppia l'altezza del salto
			# (velocita' calcolata per raggiungere il doppio dell'apice normale)
			var altezza_apice := JUMP_FORCE * JUMP_FORCE / (2.0 * GRAVITY)
			var altezza_attuale := maxf(0.0, global_position.y - _y_partenza_salto)
			var restante := maxf(0.05, 2.0 * altezza_apice - altezza_attuale)
			velocity.y = sqrt(2.0 * GRAVITY * restante)
			_super_salto_pronto = false
			_salto_in_corso = false
			_jump_buffer = 0.0
			if _coyote > 0.0:
				_coyote = 0.0
		else:
			_jump_buffer = JUMP_BUFFER

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	var input: Vector2 = _leggi_input_movimento()
	var dir := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, pivot.rotation.y)
	if dir.length() > 0.01:
		dir = dir.normalized()

	# Dopo 4 secondi consecutivi con "avanti" premuto la camminata accelera
	# leggermente; rilasciando il pulsante (o fermandosi) si torna al passo base.
	if input.y < -0.35 and is_on_floor() and not crawling and not abbassato:
		_tempo_avanti += delta
	else:
		_tempo_avanti = 0.0
	var passo_voluto := SPEED_PROLUNGATA if _tempo_avanti >= TEMPO_AVANTI_PROLUNGATO else SPEED
	_vel_camminata = move_toward(_vel_camminata, passo_voluto, 2.2 * delta)

	var speed := _vel_camminata
	if crawling:
		speed = CRAWL_SPEED
	elif abbassato:
		speed = CROUCH_SPEED
	elif grabbed_prop != null:
		speed = PUSH_SPEED
	elif carried_prop != null:
		speed = RUN_SPEED * CARRY_SPEED_FACTOR if _is_sprinting() else _vel_camminata * CARRY_SPEED_FACTOR
	elif _is_sprinting():
		speed = RUN_SPEED

	velocity.x = dir.x * speed
	velocity.z = dir.z * speed

	if _jump_buffer > 0.0 and _coyote > 0.0 and not crawling and not abbassato and grabbed_prop == null:
		velocity.y = JUMP_FORCE
		_jump_buffer = 0.0
		_coyote = 0.0
		_salto_in_corso = true
		_y_partenza_salto = global_position.y
		_super_salto_pronto = true

	move_and_slide()

	# superamento di piccoli ostacoli (gradini fino a STEP_HEIGHT).
	# Solo contro ostacoli verticali/muri: NON contro il pavimento o i pendii,
	# altrimenti il passo automatico sposta il giocatore in avanti a ogni frame
	# e sui sentieri in salita la camminata diventa molto piu' veloce del normale.
	if dir.length() > 0.1 and is_on_floor() and velocity.y <= 0.1 and _ostacolo_verticale_vicino():
		_prova_salire_gradino(dir)

	if dir.length() > 0.01:
		var target := atan2(-dir.x, -dir.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, target, 8.0 * delta)
		if not prima_persona:
			pass

	_aggiorna_trasporto(delta)
	_aggiorna_oggetto_afferrato(dir, delta)
	_aggiorna_passi(delta, dir, speed)
	_aggiorna_bob_camera(delta, dir, speed)
	_aggiorna_mano_camminata(delta)

	if prima_persona:
		pass
	_aggiorna_visibilita_visual()
	_update_animation(delta)


func _aggiorna_bob_camera(delta: float, dir: Vector3, speed: float) -> void:
	# Leggero movimento su/giu' della camera a ogni passo, solo camminando a terra.
	var in_cammino := is_on_floor() and dir.length() > 0.1 and speed > 0.5 and not crawling and not frozen
	_bob_intensita = move_toward(_bob_intensita, 1.0 if in_cammino else 0.0, delta * 4.5)
	if cam == null:
		return
	if in_cammino:
		var passo := 1.55
		if _is_sprinting() and not abbassato and carried_prop == null and grabbed_prop == null:
			passo = 2.0
		elif abbassato:
			passo = 1.15
		_bob_fase = wrapf(_bob_fase + delta * speed * (TAU / passo), 0.0, TAU)
	cam.v_offset = sin(_bob_fase) * HEADBOB_AMPIEZZA * _bob_intensita


func _aggiorna_mano_camminata(delta: float) -> void:
	# La mano (e l'oggetto impugnato) accompagna il passo: piccoli spostamenti
	# su/giu' e laterali sincronizzati con la camminata, piu' un respiro da fermo.
	_tempo_mano += delta
	var intens := _bob_intensita
	if _held_tool_anchor != null and _held_hand != null and _held_hand.visible:
		var bob := sin(_bob_fase) * 0.012 * intens
		var sway := cos(_bob_fase * 0.5) * 0.008 * intens
		_held_tool_anchor.position = _held_tool_base_pos + Vector3(sway * 0.4, bob, 0.0)
		_held_tool_anchor.rotation = Vector3(sin(_bob_fase) * 0.015 * intens, 0.0, sway * 0.6)
	if _view_hand_root != null and is_instance_valid(_view_hand_root):
		var respiro := sin(_tempo_mano * 1.6) * 0.003
		var off := Vector3(
			cos(_bob_fase * 0.5) * 0.016 * intens,
			sin(_bob_fase) * 0.022 * intens + respiro,
			0.0
		)
		_view_hand_root.position = Vector3(0.30, -0.30, -0.60) + off
		_view_hand_root.rotation = Vector3(
			sin(_bob_fase) * 0.028 * intens,
			cos(_bob_fase * 0.5) * 0.040 * intens,
			cos(_bob_fase * 0.5) * 0.024 * intens
		)


func _aggiorna_passi(delta: float, dir: Vector3, speed: float) -> void:
	if crawling:
		_era_a_terra = is_on_floor()
		return
	var a_terra := is_on_floor()
	if a_terra:
		_superficie_audio = _rileggi_superficie_audio()
	if a_terra and not _era_a_terra:
		AudioManager.play_footstep(_superficie_audio, false, 3.0)
		_step_accum = 0.0
	if a_terra and dir.length() > 0.1 and speed > 0.5:
		_step_accum += speed * delta
		var running := _is_sprinting() and not abbassato and carried_prop == null and grabbed_prop == null
		var passo := 2.0 if running else (1.72 if _vel_camminata > SPEED + 0.3 else 1.55)
		if abbassato:
			passo = 1.15
		if _step_accum >= passo:
			_step_accum = 0.0
			AudioManager.play_footstep(_superficie_audio, running, -3.0 if abbassato else 0.0)
	else:
		_step_accum = 0.0
	_era_a_terra = a_terra


func _rileggi_superficie_audio() -> String:
	for i in range(get_slide_collision_count()):
		var c := get_slide_collision(i)
		if c != null and c.get_normal().y > 0.4:
			var col = c.get_collider()
			if col is Node and (col as Node).has_meta("superficie_audio"):
				return str((col as Node).get_meta("superficie_audio"))
	var space := get_world_3d().direct_space_state
	if space != null:
		var q := PhysicsRayQueryParameters3D.create(
			global_position + Vector3.UP * 0.4,
			global_position - Vector3.UP * 0.4,
			1,
			[get_rid()]
		)
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			var col2 = hit.get("collider")
			if col2 is Node and (col2 as Node).has_meta("superficie_audio"):
				return str((col2 as Node).get_meta("superficie_audio"))
	return "erba"


func _ostacolo_verticale_vicino() -> bool:
	if is_on_wall():
		return true
	for i in range(get_slide_collision_count()):
		var c := get_slide_collision(i)
		if c == null:
			continue
		var n := c.get_normal()
		if absf(n.y) < 0.65:
			return true
	return false


func _prova_salire_gradino(dir: Vector3) -> bool:
	if not is_on_floor():
		return false
	var hdir := Vector3(dir.x, 0.0, dir.z)
	if hdir.length_squared() < 0.0001:
		return false
	hdir = hdir.normalized()
	# arretra di poco dal muro perche' test_move verso l'alto non deve
	# strisciare contro la faccia verticale dell'ostacolo
	var start := global_transform.translated(-hdir * 0.05)
	var salita := Vector3.UP * (STEP_HEIGHT + 0.03)
	if test_move(start, salita):
		return false
	var t_up := start.translated(salita)
	var space := get_world_3d().direct_space_state
	if space == null:
		return false
	# prova alcune distanze in avanti: il bordo dell'ostacolo puo' essere
	# piu' o meno lontano dal punto di contatto della capsula
	for dist in [0.15, 0.25, 0.35, 0.45, 0.55]:
		var avanzamento := hdir * float(dist)
		if test_move(t_up, avanzamento):
			break
		var t_fwd := t_up.translated(avanzamento)
		var q := PhysicsRayQueryParameters3D.create(
			t_fwd.origin + Vector3.UP * 0.55,
			t_fwd.origin - Vector3.UP * 0.35,
			collision_mask,
			[get_rid()]
		)
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			continue
		var hp: Vector3 = hit.get("position", Vector3.ZERO)
		var dy := hp.y - global_position.y
		if dy <= 0.04 or dy > STEP_HEIGHT + 0.04:
			continue
		global_position = Vector3(hp.x, hp.y + 0.02, hp.z)
		velocity.y = 0.0
		return true
	return false


# ---------------------------------------------------------------- trasporto / spinta

func _direzione_visual() -> Vector3:
	var a := visual.rotation.y if visual != null else 0.0
	return Vector3(-sin(a), 0.0, -cos(a))


func _aggiorna_trasporto(delta: float) -> void:
	if carried_prop == null:
		return
	if not is_instance_valid(carried_prop):
		carried_prop = null
		_aggiorna_stato_ui()
		return
	var fwd := _direzione_visual()
	var target := global_position + Vector3.UP * 1.05 + fwd * 0.78
	carried_prop.global_position = carried_prop.global_position.lerp(target, clampf(18.0 * delta, 0.0, 1.0))
	carried_prop.linear_velocity = Vector3.ZERO
	carried_prop.angular_velocity = Vector3.ZERO


func _aggiorna_oggetto_afferrato(dir: Vector3, delta: float) -> void:
	if grabbed_prop == null:
		return
	if not is_instance_valid(grabbed_prop):
		grabbed_prop = null
		_aggiorna_stato_ui()
		return
	if grabbed_prop.is_locked() or grabbed_prop.is_carried():
		grabbed_prop = null
		_aggiorna_stato_ui()
		return
	var to_prop := grabbed_prop.global_position - global_position
	to_prop.y = 0.0
	var dist := to_prop.length()
	var portata := 5.2 if equipped_tool == "corda" else 3.2
	if dist > portata:
		rilascia_oggetto_afferrato()
		return
	var axis := to_prop / maxf(dist, 0.001)
	var amount := dir.dot(axis)
	var dati := grabbed_prop.data
	if dati == null:
		rilascia_oggetto_afferrato()
		return
	if amount > 0.05 and dati.pushable:
		grabbed_prop.linear_velocity.x = axis.x * PUSH_SPEED * minf(amount, 1.0)
		grabbed_prop.linear_velocity.z = axis.z * PUSH_SPEED * minf(amount, 1.0)
	elif amount < -0.05 and dati.pullable:
		grabbed_prop.linear_velocity.x = axis.x * PUSH_SPEED * amount
		grabbed_prop.linear_velocity.z = axis.z * PUSH_SPEED * amount
	else:
		grabbed_prop.linear_velocity.x = move_toward(grabbed_prop.linear_velocity.x, 0.0, 9.0 * delta)
		grabbed_prop.linear_velocity.z = move_toward(grabbed_prop.linear_velocity.z, 0.0, 9.0 * delta)


func raccogli_oggetto(prop: InteractiveProp) -> bool:
	if prop == null or carried_prop != null or grabbed_prop != null:
		return false
	if not prop.raccogli(self):
		return false
	carried_prop = prop
	if _current == prop.get_prop_interactable():
		_current = null
		Ui.clear_prompt()
	if _visual_data != null:
		_pickup_timer = _visual_data.pickup_duration
	AudioManager.play_sfx("item_pickup", -2.0)
	Ui.show_toast("Trasporti: " + prop.data.display_name + " (E o G per lasciare)")
	_aggiorna_stato_ui()
	return true


func lascia_oggetto() -> void:
	if carried_prop == null:
		return
	if not is_instance_valid(carried_prop):
		carried_prop = null
		_aggiorna_stato_ui()
		return
	var prop := carried_prop
	carried_prop = null
	var fwd := _direzione_visual()
	var drop_pos := global_position + Vector3.UP * 0.55 + fwd * 0.66
	prop.lascia(self, drop_pos)
	AudioManager.play_sfx("item_drop", -3.0)
	Ui.show_toast("Hai lasciato: " + prop.data.display_name)
	_aggiorna_stato_ui()


func afferra_oggetto(prop: InteractiveProp) -> bool:
	if prop == null or carried_prop != null:
		return false
	if grabbed_prop == prop:
		rilascia_oggetto_afferrato()
		return false
	if grabbed_prop != null:
		rilascia_oggetto_afferrato()
	if not prop.can_push_or_pull():
		return false
	grabbed_prop = prop
	prop.imposta_afferrato(true)
	Ui.show_toast("Spingi/tira: " + prop.data.display_name + " (E per rilasciare)")
	_aggiorna_stato_ui()
	return true


func rilascia_oggetto_afferrato() -> void:
	if grabbed_prop != null and is_instance_valid(grabbed_prop):
		grabbed_prop.imposta_afferrato(false)
	grabbed_prop = null
	_aggiorna_stato_ui()


# ---------------------------------------------------------------- torcia / strumenti

func equip_tool(tool_id: String) -> bool:
	if not GameState.has_tool(tool_id):
		return false
	var cambiato := equipped_tool != tool_id
	equipped_tool = tool_id
	_aggiorna_modello_strumento()
	_applica_torcia()
	if cambiato:
		AudioManager.play_sfx("item_equip", -4.0)
	return true


func disequipaggia() -> void:
	equipped_tool = ""
	torch_active = false
	_aggiorna_modello_strumento()
	_applica_torcia()
	_aggiorna_visibilita_mano()
	_aggiorna_stato_ui()


func _aggiorna_visibilita_mano() -> void:
	var ha_oggetto := equipped_tool != ""
	if _held_hand != null and is_instance_valid(_held_hand):
		_held_hand.visible = ha_oggetto
	if _view_hand_root != null and is_instance_valid(_view_hand_root):
		_view_hand_root.visible = ha_oggetto and prima_persona


func _aggiorna_modello_strumento() -> void:
	if _held_tool_model != null and is_instance_valid(_held_tool_model):
		_held_tool_model.queue_free()
	_held_tool_model = null
	if _view_tool_model != null and is_instance_valid(_view_tool_model):
		_view_tool_model.queue_free()
	_view_tool_model = null
	if _held_tool_anchor == null or equipped_tool == "":
		_aggiorna_visibilita_mano()
		return
	var path: String = ToolCatalog.model_path(equipped_tool)
	if path == "" or not ResourceLoader.exists(path):
		_aggiorna_visibilita_mano()
		return
	var sc: PackedScene = load(path) as PackedScene
	if sc == null:
		_aggiorna_visibilita_mano()
		return
	var modello := sc.instantiate() as Node3D
	if modello == null:
		_aggiorna_visibilita_mano()
		return
	_held_tool_model = modello
	modello.name = "ModelloStrumento"
	modello.position = Vector3.ZERO
	modello.scale = Vector3.ONE
	_held_tool_anchor.rotation = Vector3.ZERO
	match equipped_tool:
		"torcia":
			_held_tool_anchor.position = Vector3(0.30, 0.55, -0.20)
			modello.rotation_degrees = Vector3(0.0, 0.0, -8.0)
		"vaso":
			_held_tool_anchor.position = Vector3(0.30, 0.46, -0.24)
		"cesta":
			_held_tool_anchor.position = Vector3(0.30, 0.42, -0.22)
		"sacca":
			_held_tool_anchor.position = Vector3(0.30, 0.50, -0.20)
		"martello", "ascia":
			_held_tool_anchor.position = Vector3(0.30, 0.56, -0.20)
			modello.rotation_degrees = Vector3(0.0, 0.0, -12.0)
		"arco":
			_held_tool_anchor.position = Vector3(0.32, 0.35, -0.20)
		"corda":
			_held_tool_anchor.position = Vector3(0.30, 0.60, -0.22)
			modello.scale = Vector3.ONE * 0.8
		"tavola":
			_held_tool_anchor.position = Vector3(0.34, 0.16, -0.18)
			modello.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			modello.scale = Vector3.ONE * 0.45
		"bastone":
			_held_tool_anchor.position = Vector3(0.34, 0.42, -0.22)
			modello.rotation_degrees = Vector3(0.0, 0.0, -6.0)
			modello.scale = Vector3.ONE * 0.92
		"pagnotta", "formaggio", "banchetto", "borraccia":
			_held_tool_anchor.position = Vector3(0.30, 0.42, -0.22)
			modello.scale = Vector3.ONE * 0.90
	_held_tool_base_pos = _held_tool_anchor.position
	_held_tool_anchor.add_child(modello)
	if _held_hand != null and is_instance_valid(_held_hand):
		var grip_y: float = float(GRIP_TERZA_PERSONA.get(equipped_tool, 0.10))
		_held_hand.position = Vector3(0.0, grip_y, 0.0)
	# copia dell'oggetto per la mano in prima persona (figlia della telecamera)
	if _view_tool_root != null and is_instance_valid(_view_tool_root):
		var vis_model := sc.instantiate() as Node3D
		if vis_model != null:
			vis_model.name = "OggettoVistaPrimaPersona"
			var cfg: Dictionary = VIEW_TOOL_TRASFORMAZIONI.get(equipped_tool, {})
			var p_vis: Vector3 = cfg.get("pos", Vector3(0.0, -0.10, 0.0))
			var r_vis: Vector3 = cfg.get("rot", Vector3.ZERO)
			var s_vis: Vector3 = cfg.get("scale", Vector3.ONE * 0.55)
			vis_model.position = p_vis
			vis_model.rotation_degrees = r_vis
			vis_model.scale = s_vis
			_view_tool_root.add_child(vis_model)
			_view_tool_model = vis_model
	_aggiorna_visibilita_mano()


func is_torch_lit() -> bool:
	return equipped_tool == "torcia" and torch_active


func set_torch_active(attivo: bool) -> void:
	if attivo and not GameState.has_tool("torcia"):
		return
	var prima := is_torch_lit()
	if attivo:
		equipped_tool = "torcia"
		_aggiorna_modello_strumento()
	torch_active = attivo
	_applica_torcia()
	if attivo and not prima:
		AudioManager.play_sfx("torch_ignite", -3.0)
	elif not attivo and prima:
		AudioManager.play_sfx("fire_out", -4.0)


func _near_ignition_source() -> bool:
	if interaction_area == null:
		return false
	for a in interaction_area.get_overlapping_areas():
		if a != null and is_instance_valid(a) and a.is_in_group("fonti_fuoco"):
			# solo un fuoco acceso permette di accendere la torcia
			if a.has_method("fuoco_acceso") and not bool(a.call("fuoco_acceso")):
				continue
			return true
	return false


func toggle_torch() -> void:
	if not GameState.has_tool("torcia"):
		if Ui != null:
			Ui.show_toast("Non hai ancora una torcia")
		return
	if equipped_tool != "torcia":
		equipped_tool = "torcia"
		_aggiorna_modello_strumento()
		torch_active = false
	if not torch_active:
		# La torcia si accende solo a un fuoco acceso.
		if not _near_ignition_source():
			if Ui != null:
				Ui.show_toast("Serve un fuoco acceso: la torcia non si accende a un fuoco spento")
			AudioManager.play_ui("ui_error", -4.0)
			return
		torch_active = true
		_applica_torcia()
		AudioManager.play_sfx("torch_ignite", -3.0)
	else:
		torch_active = false
		_applica_torcia()
		AudioManager.play_sfx("fire_out", -4.0)


func _applica_torcia() -> void:
	var acceso := is_torch_lit()
	if _torch_light != null:
		_torch_light.visible = acceso
	if _torch_flame != null:
		_torch_flame.visible = acceso
	_aggiorna_stato_ui()


func _water_source_near() -> WaterSourceComponent:
	if interaction_area == null:
		return null
	for a in interaction_area.get_overlapping_areas():
		if a != null and a is WaterSourceComponent and a.is_in_group("water_sources"):
			return a as WaterSourceComponent
	return null


func _near_water_source() -> bool:
	return _water_source_near() != null


func get_vaso_stato() -> String:
	return "FULL" if vaso_pieno else "EMPTY"


func imposta_vaso_stato(stato: String, da_sorgente: bool = false) -> void:
	vaso_pieno = stato.to_upper() == "FULL"
	vaso_da_sorgente = vaso_pieno and da_sorgente
	GameState.vase_state = get_vaso_stato()
	GameState.vase_from_spring = vaso_da_sorgente
	_aggiorna_stato_ui()


func svuota_vaso() -> void:
	imposta_vaso_stato("EMPTY", false)


func usa_strumento() -> void:
	if equipped_tool == "":
		if GameState.has_tool("torcia"):
			equip_tool("torcia")
			toggle_torch()
			return
		if Ui != null:
			Ui.show_toast("Nessuno strumento equipaggiato: premi I per l'inventario")
		return
	match equipped_tool:
		"torcia":
			toggle_torch()
		"vaso":
			var fonte := _water_source_near()
			var puo_riempire := fonte != null and (not vaso_pieno or (fonte.is_spring and not vaso_da_sorgente))
			if puo_riempire:
				var da_sorgente := fonte.is_spring
				imposta_vaso_stato("FULL", da_sorgente)
				AudioManager.play_sfx("water_fill", -1.0)
				if da_sorgente:
					if Ui != null:
						Ui.show_toast("Vaso riempito alla sorgente!")
					Quests.notify_event("fill_vase", "sorgente")
					GameState.discover_content("content.acqua_nuragica")
				else:
					if Ui != null:
						Ui.show_toast("Vaso riempito d'acqua")
				# Obiettivo missione legato a questa fonte (es. Fonte Sud di Calari):
				# l'acqua presa con un vaso qualsiasi conta per la missione.
				if fonte.action_target != "":
					Quests.notify_event("action", fonte.action_target)
			elif not vaso_pieno:
				AudioManager.play_ui("ui_error", -4.0)
				if Ui != null:
					Ui.show_toast("Avvicinati all'acqua per riempire il vaso")
			else:
				var fuoco: FlammableComponent = null
				for t in _targets:
					if is_instance_valid(t) and t is FlammableComponent and (t as FlammableComponent).lit:
						fuoco = t as FlammableComponent
						break
				if fuoco != null:
					fuoco.estingui()
					imposta_vaso_stato("EMPTY", false)
					AudioManager.play_sfx("water_pour", -1.0)
					if Ui != null:
						Ui.show_toast("Acqua versata: fuoco spento!")
				else:
					if Ui != null:
						Ui.show_toast("Vaso pieno: avvicinati a un fuoco acceso per spegnerlo")
				_aggiorna_stato_ui()
		"bastone":
			if Ui != null:
				Ui.show_toast("Bastone: appoggialo sul sentiero per camminare in montagna")
		"pagnotta", "formaggio", "banchetto", "borraccia":
			if Ui != null:
				Ui.show_toast(ToolCatalog.display_name(equipped_tool) + ": cibo conservato nell'inventario, servira' piu' avanti")
		"corda":
			if Ui != null:
				Ui.show_toast("Corda: presa a distanza maggiore attiva")
		"sacca":
			if Ui != null:
				Ui.open_inventory()
		"tavola":
			var trovato := false
			if interaction_area != null:
				for a in interaction_area.get_overlapping_areas():
					if a != null and a.is_in_group("plank_slots") and a.has_method("posiziona"):
						if bool(a.call("posiziona", self)):
							trovato = true
						break
			if not trovato and Ui != null:
				Ui.show_toast("Avvicinati a un punto adatto del torrente per posare la tavola")
		"martello", "ascia", "cesta":
			var comp: Interactable = null
			var best_d := 9999.0
			for t in _targets:
				if is_instance_valid(t) and t is Interactable and t.has_method("usa_strumento"):
					var d := global_position.distance_to((t as Node3D).global_position)
					if d < best_d:
						best_d = d
						comp = t as Interactable
			if comp != null:
				comp.call("usa_strumento", equipped_tool)
			elif Ui != null:
				var nome := ToolCatalog.display_name(equipped_tool)
				Ui.show_toast(nome + ": avvicinati all'oggetto adatto")
		"arco":
			AudioManager.play_sfx("bow_shot", -1.0)
			var space := get_world_3d().direct_space_state
			if space == null:
				return
			var da := global_position + Vector3.UP * 1.2
			var a := _direzione_visual()
			var q := PhysicsRayQueryParameters3D.create(da, da + a * 18.0, 1, [get_rid()])
			var hit := space.intersect_ray(q)
			if hit.is_empty():
				if Ui != null:
					Ui.show_toast("Arco: nessun bersaglio colpito")
			else:
				var col: Object = hit.get("collider") as Object
				if col != null and col.has_method("colpito"):
					var nuovo: bool = bool(col.call("colpito"))
					if nuovo:
						var prima_volta := GameState.award_once("bersaglio.colpito", 100)
						Quests.notify_event("target", "bersaglio")
						if Ui != null:
							if prima_volta:
								Ui.show_toast("Bersaglio colpito! (+100 XP)")
							else:
								Ui.show_toast("Bersaglio colpito!")
					else:
						if Ui != null:
							Ui.show_toast("Bersaglio gia' colpito di recente")
				else:
					if Ui != null:
						Ui.show_toast("Arco: nessun bersaglio colpito")
		_:
			var nome := ToolCatalog.display_name(equipped_tool)
			if Ui != null:
				Ui.show_toast(nome + ": uso contestuale non ancora disponibile per questo oggetto")


func _aggiorna_stato_ui() -> void:
	if Ui == null or not Ui.has_method("set_tool_hint"):
		return
	var parti: Array[String] = []
	if equipped_tool == "torcia" and GameState.has_tool("torcia"):
		parti.append("Torcia: " + ("accesa" if is_torch_lit() else "spenta") + " (F / AZIONE)")
	elif equipped_tool != "":
		var nome := ToolCatalog.display_name(equipped_tool)
		if equipped_tool == "vaso":
			if vaso_pieno and vaso_da_sorgente:
				nome += ": pieno (sorgente)"
			elif vaso_pieno:
				nome += ": pieno"
			else:
				nome += ": vuoto"
		parti.append("Equipaggiato: " + nome + " (R / AZIONE)")
	if carried_prop != null and is_instance_valid(carried_prop) and carried_prop.data != null:
		parti.append("Trasporti: " + carried_prop.data.display_name)
	elif grabbed_prop != null and is_instance_valid(grabbed_prop) and grabbed_prop.data != null:
		parti.append("Spingi/tira: " + grabbed_prop.data.display_name)
	Ui.set_tool_hint(" · ".join(parti))


# ---------------------------------------------------------------- checkpoint / cadute

func imposta_checkpoint(pos: Vector3, yaw_cp: float = 0.0) -> void:
	_respawn_position = pos
	_respawn_yaw = yaw_cp
	_ha_checkpoint = true


func segna_checkpoint_id(id: String) -> void:
	_checkpoint_id = id
	GameState.last_checkpoint = id


func get_checkpoint_id() -> String:
	return _checkpoint_id


func richiedi_salto() -> void:
	_jump_buffer = JUMP_BUFFER


func respawn_at_checkpoint() -> void:
	if not _ha_checkpoint:
		return
	if grabbed_prop != null:
		rilascia_oggetto_afferrato()
	if carried_prop != null:
		lascia_oggetto()
	global_position = _respawn_position
	velocity = Vector3.ZERO
	yaw = _respawn_yaw
	if pivot != null:
		pivot.rotation.y = yaw
	if spring != null:
		spring.rotation.x = pitch
	if visual != null:
		visual.rotation.y = yaw


func _check_fall() -> void:
	if _ha_checkpoint and global_position.y < FALL_THRESHOLD:
		respawn_at_checkpoint()
		if Ui != null:
			Ui.show_toast("Sei tornato al checkpoint")


func riavvia_posizione_inizio() -> void:
	# Energia a 0 o caduta nel fiume: il giocatore torna al punto di partenza
	# dell'area SENZA azzerare missione, strumenti o stato del vaso, ma gli
	# oggetti consumati nel mondo (grano, strumenti, ponti, enigmi) tornano
	# disponibili cosi' le missioni restano sempre completabili.
	if Ui != null and Ui.has_method("ripristina_oggetti_mondo"):
		Ui.call("ripristina_oggetti_mondo")
	if grabbed_prop != null:
		rilascia_oggetto_afferrato()
	if carried_prop != null:
		lascia_oggetto()
	imposta_prima_persona(false)
	if has_method("imposta_strisciamento"):
		call("imposta_strisciamento", false)
	if has_method("imposta_abbassato"):
		call("imposta_abbassato", false)
	global_position = _start_position + Vector3(0.0, 0.05, 0.0)
	velocity = Vector3.ZERO
	yaw = _start_yaw
	pitch = -0.1
	if pivot != null:
		pivot.rotation.y = yaw
	if spring != null:
		spring.rotation.x = pitch
	if visual != null:
		visual.rotation.y = yaw
	_respawn_position = _start_position
	_respawn_yaw = _start_yaw
	_ha_checkpoint = true
	_checkpoint_id = ""
	_aggiorna_stato_ui()


# ---------------------------------------------------------------- stati corporali

func _aggiorna_collisione_e_camera() -> void:
	var col := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if col != null and col.shape is CapsuleShape3D:
		var cap := col.shape as CapsuleShape3D
		if crawling:
			cap.height = 0.76
		elif abbassato:
			cap.height = 0.96
		else:
			cap.height = 1.6
		col.position.y = cap.height * 0.5
	if visual != null:
		visual.rotation.x = -PI / 2.0 if crawling else 0.0
		visual.position.y = 0.34 if crawling else 0.0
		visual.scale = Vector3.ONE
		if abbassato and not crawling:
			visual.scale = Vector3(1.0, 0.78, 1.0)
	if pivot != null:
		if prima_persona:
			pivot.position.y = 0.44 if crawling else (1.05 if abbassato else 1.52)
		else:
			pivot.position.y = 0.62 if crawling else (0.95 if abbassato else 1.35)


func imposta_strisciamento(attivo: bool) -> void:
	# modalita' strisciamento: capsula abbassata, modello sdraiato a terra, camera bassa
	if crawling == attivo:
		return
	crawling = attivo
	if attivo:
		abbassato = false
		velocity.y = 0.0
	_aggiorna_collisione_e_camera()
	if attivo and carried_prop != null:
		lascia_oggetto()
	if attivo and grabbed_prop != null:
		rilascia_oggetto_afferrato()


func imposta_abbassato(attivo: bool) -> bool:
	if crawling:
		return false
	if abbassato == attivo:
		return true
	if not attivo and _bloccato_sopra():
		Ui.show_toast("Spazio insufficiente per rialzarsi")
		return false
	abbassato = attivo
	_aggiorna_collisione_e_camera()
	return true


func _bloccato_sopra() -> bool:
	return test_move(global_transform, Vector3.UP * 0.62)


func imposta_prima_persona(attivo: bool) -> void:
	# vista forzata dagli interni (tunnel della domus): al termine si torna
	# alla vista scelta dal giocatore nel menu.
	_prima_persona_forzata = attivo
	_applica_vista_camera()


func _on_camera_mode_changed(modo: String) -> void:
	_vista_preferita = "first" if modo == "first" else "third"
	_applica_vista_camera()


func _applica_vista_camera() -> void:
	var attivo := _prima_persona_forzata or _vista_preferita == "first"
	prima_persona = attivo
	if spring != null:
		spring.spring_length = 0.04 if attivo else SPRING_BASE
	pitch = _limita_pitch(pitch)
	if pivot != null:
		pivot.rotation.y = yaw
	if spring != null:
		spring.rotation.x = pitch
	_aggiorna_collisione_e_camera()
	_aggiorna_visibilita_visual()
	_aggiorna_visibilita_mano()
	if not attivo and _torch_anchor != null:
		_torch_anchor.position = Vector3(0.32, 1.35, -0.35)
		_torch_anchor.rotation = Vector3.ZERO


# ---------------------------------------------------------------- camera / input

func _aggiorna_visibilita_visual() -> void:
	# negli spazi stretti la telecamera si avvicina: nascondo il modello quando
	# la SpringArm e' troppo vicina per non coprire la vista
	if visual != null and spring != null:
		visual.visible = false if prima_persona else spring.get_hit_length() > 1.05


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			# ESC libera il mouse (fuori dal gioco/pointer lock).
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		# Un clic sul gioco riattiva la visione con il mouse (utile dopo ESC).
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and not _touch_mode and not frozen and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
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


var _target_timer := 0.0


func _process(delta: float) -> void:
	if not GameState.modo_visita:
		if Ui.consume_interact() or Input.is_action_just_pressed("interact"):
			_try_interact()
		if Input.is_action_just_pressed("drop_item"):
			lascia_oggetto()
		if Input.is_action_just_pressed("toggle_torch"):
			toggle_torch()
		if Input.is_action_just_pressed("use_tool") or Ui.consume_action():
			usa_strumento()
		if Input.is_action_just_pressed("crouch"):
			imposta_abbassato(not abbassato)
		# ricalcola periodicamente il bersaglio piu' vicino (gli oggetti possono
		# essere vicini tra loro e il giocatore si sposta senza uscire dall'area)
		_target_timer -= delta
		if _target_timer <= 0.0:
			_target_timer = 0.12
			_refresh_target()
	# interno del pozzo / domus: SpringArm piu' corta; e' la collisione con le pareti
	# a tenere la telecamera dentro, senza forzare lo sguardo.
	if spring != null:
		var limite := get_tree().get_first_node_in_group("limite_camera_pozzo")
		var dentro := false
		if limite != null and limite.has_method("contiene_player"):
			dentro = bool(limite.call("contiene_player", global_position))
		var dentro_dom := false
		for limite_dom in get_tree().get_nodes_in_group("limite_camera_domus"):
			if limite_dom.has_method("contiene_player") and bool(limite_dom.call("contiene_player", global_position)):
				dentro_dom = true
				break
		var dentro_ambiente := dentro or dentro_dom
		if not dentro_ambiente:
			for amb in get_tree().get_nodes_in_group("interno_ambienti"):
				if amb.has_method("contiene_player") and bool(amb.call("contiene_player", global_position)):
					dentro_ambiente = true
					break
		if dentro_ambiente != _audio_interno:
			_audio_interno = dentro_ambiente
			# Il tipo di interno decide musica e ambiente: pozzo sacro, grotta o
			# domus/nuraghe. L'ambiente esterno resta gestito da AudioZoneDirector.
			var tipo_interno := "mistero"
			if dentro:
				tipo_interno = "pozzo"
			elif not dentro_dom:
				tipo_interno = "grotta"
			AudioManager.set_interno(dentro_ambiente, tipo_interno)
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
		if prima_persona and _torch_anchor != null and cam != null:
			# in prima persona la fiamma della torcia sta sulla cima della torcia
			# impugnata dalla mano (figlia della telecamera)
			var pos_fiamma := cam.global_transform * Vector3(0.38, -0.43, -0.62)
			_torch_anchor.global_transform = Transform3D(cam.global_transform.basis, pos_fiamma)


# ---------------------------------------------------------------- interazione

func _try_interact() -> void:
	if frozen:
		return
	if carried_prop != null and (_current == null or not _current.can_interact()):
		lascia_oggetto()
		return
	if _current == null or not _current.can_interact():
		return
	var era_reperto: bool = _current is Collectible
	var era_oggetto: bool = _current is Collectible or _current is ToolComponent
	_current.interact()
	if era_oggetto and _visual_data != null:
		# animazione di presa: allunga il braccio e raccoglie l'oggetto
		_pickup_timer = _visual_data.pickup_duration
	if era_oggetto and Ui != null and Ui.has_method("play_hand_pick_animation"):
		Ui.call("play_hand_pick_animation")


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
		if carried_prop != null and it is PropInteractable:
			# mentre trasportiamo qualcosa, E serve a posarlo
			continue
		var d := global_position.distance_to(it.global_position)
		if d < best_d:
			best_d = d
			best = it
	if best == _current:
		if _current != null:
			Ui.set_prompt(_current.get_prompt())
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
