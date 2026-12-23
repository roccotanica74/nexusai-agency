extends Node3D

## Vita attorno alla Casa del pastore:
## - fumo che esce dal tetto;
## - madre con bambino (dall'immagine "Madre e bambino ...-6") fuori vicino
##   alla pecora: quando il giocatore si avvicina entra in casa e si mette
##   vicino al fuoco;
## - contadino nuragico (dall'immagine "Contadino nuragico ...-8") che zappa
##   la terra davanti a casa, ogni tanto entra in casa e poi torna a zappare;
##   se il giocatore si avvicina si gira verso di lui e dice "Chi è?".
## Il nodo e' figlio della casa (coordinate locali della casa all'esterno);
## gli attori interni sono figli dell'interno (coordinate locali dell'interno).

## Nuovo contadino con zappa (dalle immagini Desktop\personaggi
## "contadino zappa.png" e "contadino zappa 2.png", generato con Replicate):
## corpo e zappa sono due mesh separate, la zappa ruota dal manico per
## simulare il colpo di zappa (animazione procedurale).
const CONTADINO := preload("res://assets/models/personaggi/ContadinoZappatore.glb")
const MADRE_BAMBINO := preload("res://assets/models/personaggi/MadreBambino.glb")

const MADRE_INIZIO := Vector3(-1.35, 0.04, 5.05)
const CAMPO := Vector3(-3.35, 0.04, 4.05)
const DOOR_FRONT := Vector3(2.7, 0.04, 4.15)
const DOOR_POINT := Vector3(2.7, 0.04, 3.55)
const INTERNO_MADRE := Vector3(1.45, 0.02, 1.35)
const INTERNO_CONTADINO := Vector3(-1.15, 0.02, 1.25)
const RAGGIO_INGRESSO_MADRE := 4.6
const RAGGIO_PARLA_CONTADINO := 4.4
const RAGGIO_SALUTO_CONTADINO := 5.6

var interno: Node3D = null

var _player: Node3D = null
var _rng := RandomNumberGenerator.new()

var _madre_est: Node3D = null
var _madre_int: Node3D = null
var _madre_stato := "fuori"
var _madre_wp := 0
var _madre_t := 0.0

var _cont_est: Node3D = null
var _cont_int: Node3D = null
var _cont_modello_est: Node3D = null
var _cont_zappa: Node3D = null
var _cont_zappa_rot_base := Vector3.ZERO
var _cont_zappa_int: Node3D = null
var _cont_modello_int: Node3D = null
var _cont_bubble: Label3D = null
var _cont_stato := "zappa"
var _cont_wp := 0
var _cont_timer := 12.0
var _cont_hoe := 0.0
var _cont_parla := false
var _cont_bubble_timer := 0.0
var _cont_audio_cd := 0.0
var _tempo := 0.0


func _ready() -> void:
	_rng.seed = 55127
	_crea_fumo_tetto()
	_crea_madre()
	_crea_contadino()


# ================================================================ fumo dal tetto
func _crea_fumo_tetto() -> void:
	# Stesso tipo di fumo della capanna del Capotribu: esce dal tetto della casa.
	var tex := GradientTexture2D.new()
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	var gtext := Gradient.new()
	gtext.set_color(0, Color(1, 1, 1, 1))
	gtext.set_color(1, Color(1, 1, 1, 0))
	gtext.add_point(0.45, Color(1, 1, 1, 0.55))
	tex.gradient = gtext
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = tex
	mat.albedo_color = Color(0.78, 0.79, 0.82, 1.0)
	mat.vertex_color_use_as_albedo = true
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := QuadMesh.new()
	quad.size = Vector2(1.35, 1.35)
	quad.material = mat
	var fumo := CPUParticles3D.new()
	fumo.name = "FumoCasaPastore"
	fumo.mesh = quad
	fumo.amount = 46
	fumo.lifetime = 5.8
	fumo.preprocess = 3.0
	fumo.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	fumo.emission_sphere_radius = 0.38
	fumo.direction = Vector3(0.0, 1.0, 0.0)
	fumo.spread = 10.0
	fumo.gravity = Vector3(0.18, 0.26, 0.04)
	fumo.initial_velocity_min = 0.45
	fumo.initial_velocity_max = 0.95
	fumo.scale_amount_min = 0.80
	fumo.scale_amount_max = 1.7
	var curva := Curve.new()
	curva.add_point(Vector2(0.0, 0.40))
	curva.add_point(Vector2(0.4, 1.15))
	curva.add_point(Vector2(1.0, 2.8))
	fumo.scale_amount_curve = curva
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.78, 0.79, 0.82, 0.0))
	ramp.set_color(1, Color(0.62, 0.64, 0.68, 0.0))
	ramp.add_point(0.14, Color(0.86, 0.87, 0.90, 0.74))
	ramp.add_point(0.65, Color(0.66, 0.68, 0.72, 0.44))
	fumo.color_ramp = ramp
	fumo.emitting = true
	fumo.position = Vector3(-0.8, 4.55, 0.05)
	fumo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fumo)


# ================================================================ utility personaggi
func _crea_personaggio(scena: PackedScene) -> Node3D:
	var radice := Node3D.new()
	if scena == null:
		return radice
	var modello := scena.instantiate() as Node3D
	if modello == null:
		return radice
	modello.name = "Modello"
	radice.add_child(modello)
	var anim := modello.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim != null:
		for nome in ["idle", "walk", "run", "jump", "talk", "pickup", "saluta", "zappa"]:
			if anim.has_animation(nome):
				anim.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
		if anim.has_animation("idle"):
			anim.play("idle")
	return radice


func _anim(radice: Node3D, nome: String) -> void:
	if radice == null:
		return
	var anim := radice.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim == null:
		return
	if anim.has_animation(nome):
		if anim.current_animation != nome or not anim.is_playing():
			anim.play(nome, 0.22)
	elif nome == "walk" and anim.has_animation("idle"):
		if anim.current_animation != "idle":
			anim.play("idle", 0.22)


func _guarda(radice: Node3D, verso_globale: Vector3, delta: float, velocita: float = 7.0) -> void:
	if radice == null:
		return
	# il bersaglio e' in coordinate mondo: lo porto nelle coordinate locali del
	# genitore del personaggio (la casa puo' essere ruotata)
	var par := radice.get_parent() as Node3D
	var verso := verso_globale
	if par != null:
		verso = par.to_local(verso_globale)
	var d := verso - radice.position
	d.y = 0.0
	if d.length() < 0.05:
		return
	d = d.normalized()
	var yaw := atan2(-d.x, -d.z)
	radice.rotation.y = lerp_angle(radice.rotation.y, yaw, clampf(delta * velocita, 0.0, 1.0))


func _verso_punto(radice: Node3D, target: Vector3, speed: float, delta: float) -> bool:
	var d := target - radice.position
	d.y = 0.0
	var dist := d.length()
	if dist < 0.09:
		return true
	var dir := d / dist
	var yaw := atan2(-dir.x, -dir.z)
	radice.rotation.y = lerp_angle(radice.rotation.y, yaw, clampf(delta * 8.0, 0.0, 1.0))
	radice.position += dir * minf(speed * delta, dist)
	return false


# ================================================================ madre con bambino
func _crea_madre() -> void:
	_madre_est = _crea_personaggio(MADRE_BAMBINO)
	_madre_est.name = "MadreConBambino"
	_madre_est.position = MADRE_INIZIO
	_madre_est.rotation.y = PI
	add_child(_madre_est)
	# il rig umanoide ha normalizzato il modello a 1,30 m: lo riporto a ~1,62 m
	var scala_madre := Vector3.ONE * 1.245
	var mod_est := _madre_est.get_node_or_null("Modello") as Node3D
	if mod_est != null:
		mod_est.scale = scala_madre
	_madre_int = _crea_personaggio(MADRE_BAMBINO)
	_madre_int.name = "MadreConBambinoInCasa"
	_madre_int.visible = false
	var mod_int := _madre_int.get_node_or_null("Modello") as Node3D
	if mod_int != null:
		mod_int.scale = scala_madre
	if interno != null:
		interno.add_child(_madre_int)
		_madre_int.position = INTERNO_MADRE
		var d := Vector3(0.35, 0.0, 0.75) - INTERNO_MADRE
		_madre_int.rotation.y = atan2(-d.x, -d.z)


func _aggiorna_madre(delta: float) -> void:
	_madre_t += delta
	if _madre_est == null:
		return
	if _madre_stato == "fuori":
		_anim(_madre_est, "idle")
		# piccola oscillazione da ferma se il modello non ha animazioni
		if _madre_est.find_child("AnimationPlayer", true, false) == null:
			_madre_est.get_node("Modello").rotation.z = sin(_madre_t * 1.6) * 0.02
		if _player != null and is_instance_valid(_player):
			var d := _player.global_position - _madre_est.global_position
			d.y = 0.0
			if d.length() < RAGGIO_INGRESSO_MADRE and not (_player is PlayerController and (_player as PlayerController).frozen):
				_madre_stato = "va_in_casa"
				_madre_wp = 0
				_anim(_madre_est, "walk")
				if Ui != null:
					Ui.show_toast("La madre con il bambino entra in casa, vicino al fuoco")
	elif _madre_stato == "va_in_casa":
		var target := DOOR_FRONT if _madre_wp == 0 else DOOR_POINT
		_anim(_madre_est, "walk")
		# procedurale: piccolo dondolio del modello mentre cammina se statico
		if _madre_est.find_child("AnimationPlayer", true, false) == null:
			var mod := _madre_est.get_node_or_null("Modello") as Node3D
			if mod != null:
				mod.position.y = absf(sin(_madre_t * 7.0)) * 0.03
				mod.rotation.z = sin(_madre_t * 7.0) * 0.03
		if _verso_punto(_madre_est, target, 1.75, delta):
			if _madre_wp == 0:
				_madre_wp = 1
			else:
				_madre_est.visible = false
				_madre_stato = "in_casa"
				if _madre_int != null:
					_madre_int.visible = true
					_anim(_madre_int, "idle")
	elif _madre_stato == "in_casa":
		if _madre_int != null and _madre_int.visible:
			_anim(_madre_int, "idle")


# ================================================================ contadino nuragico
func _crea_zappa() -> Node3D:
	# zappa in legno e pietra impugnata dal contadino (pivot nella mano destra)
	var pivot := Node3D.new()
	pivot.name = "ZappaPivot"
	var mat_legno := StandardMaterial3D.new()
	mat_legno.albedo_color = Color(0.44, 0.29, 0.16)
	mat_legno.roughness = 0.9
	var mat_pietra := StandardMaterial3D.new()
	mat_pietra.albedo_color = Color(0.46, 0.45, 0.43)
	mat_pietra.roughness = 0.95
	var manico := MeshInstance3D.new()
	manico.name = "ManicoZappa"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.032
	cm.bottom_radius = 0.040
	cm.height = 1.45
	cm.radial_segments = 8
	manico.mesh = cm
	manico.material_override = mat_legno
	manico.position = Vector3(0.0, -0.30, 0.0)
	pivot.add_child(manico)
	var lama := MeshInstance3D.new()
	lama.name = "LamaZappa"
	var bm := BoxMesh.new()
	bm.size = Vector3(0.24, 0.055, 0.32)
	lama.mesh = bm
	lama.material_override = mat_pietra
	lama.position = Vector3(0.0, -1.02, -0.10)
	lama.rotation_degrees = Vector3(18.0, 0.0, 0.0)
	pivot.add_child(lama)
	var legatura := MeshInstance3D.new()
	legatura.name = "LegaturaZappa"
	var lm := CylinderMesh.new()
	lm.top_radius = 0.052
	lm.bottom_radius = 0.052
	lm.height = 0.16
	lm.radial_segments = 8
	legatura.mesh = lm
	legatura.material_override = mat_legno
	legatura.position = Vector3(0.0, -0.94, 0.0)
	pivot.add_child(legatura)
	pivot.position = Vector3(0.34, 0.96, -0.20)
	pivot.rotation.x = deg_to_rad(120.0)
	return pivot


func _crea_contadino() -> void:
	_cont_est = _crea_personaggio(CONTADINO)
	_cont_est.name = "ContadinoNuragico"
	_cont_est.position = CAMPO
	_cont_est.rotation.y = PI
	add_child(_cont_est)
	_cont_modello_est = _cont_est.get_node_or_null("Modello") as Node3D
	# modello gia' alto 1,55 m e rivolto verso -Z (convenzione del gioco)
	if _cont_modello_est != null:
		_cont_modello_est.scale = Vector3.ONE
		_cont_modello_est.rotation_degrees.y = 0.0
		_cont_zappa = _cont_modello_est.find_child("Zappa", true, false) as Node3D
		if _cont_zappa != null:
			_cont_zappa_rot_base = _cont_zappa.rotation_degrees
	_cont_bubble = Label3D.new()
	_cont_bubble.name = "FumettoChiE"
	_cont_bubble.text = "Chi è?"
	_cont_bubble.font_size = 64
	_cont_bubble.outline_size = 16
	_cont_bubble.modulate = Color(1.0, 0.97, 0.86)
	_cont_bubble.outline_modulate = Color(0.12, 0.09, 0.06)
	_cont_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_cont_bubble.position = Vector3(0.0, 2.05, 0.0)
	_cont_bubble.visible = false
	_cont_est.add_child(_cont_bubble)
	_cont_int = _crea_personaggio(CONTADINO)
	_cont_int.name = "ContadinoInCasa"
	_cont_int.visible = false
	_cont_modello_int = _cont_int.get_node_or_null("Modello") as Node3D
	if _cont_modello_int != null:
		_cont_modello_int.scale = Vector3.ONE
		_cont_modello_int.rotation_degrees.y = 0.0
		_cont_zappa_int = _cont_modello_int.find_child("Zappa", true, false) as Node3D
	if interno != null:
		interno.add_child(_cont_int)
		_cont_int.position = INTERNO_CONTADINO
		var d := Vector3(0.35, 0.0, 0.75) - INTERNO_CONTADINO
		_cont_int.rotation.y = atan2(-d.x, -d.z)
	_cont_stato = "zappa"
	_cont_timer = _rng.randf_range(13.0, 21.0)


func _anima_passo_contadino(mod: Node3D, zappa: Node3D) -> void:
	if mod == null:
		return
	# camminata procedurale del nuovo contadino (mesh senza scheletro):
	# dondolio e saltello del corpo, zappa in posizione di riposo
	mod.position.y = absf(sin(_tempo * 8.5)) * 0.035
	mod.rotation.z = deg_to_rad(2.5) * sin(_tempo * 8.5)
	mod.rotation.x = deg_to_rad(2.0)
	if zappa != null:
		zappa.rotation_degrees = _cont_zappa_rot_base


func _cont_entra_in_casa() -> void:
	_cont_stato = "in_casa"
	_cont_timer = _rng.randf_range(7.0, 12.0)
	_cont_est.visible = false
	if _cont_int != null:
		_cont_int.visible = true
		_anim(_cont_int, "idle")


func _cont_esce_da_casa() -> void:
	if _cont_int != null:
		_cont_int.visible = false
	_cont_est.visible = true
	_cont_est.position = DOOR_POINT
	_cont_est.rotation.y = 0.0  # fronte -Z: guarda verso l'esterno (+Z)
	_cont_stato = "esce"
	_cont_wp = 0
	_anim(_cont_est, "walk")


func _aggiorna_contadino(delta: float) -> void:
	if _cont_est == null:
		return
	if _cont_audio_cd > 0.0:
		_cont_audio_cd -= delta
	if _cont_bubble_timer > 0.0:
		_cont_bubble_timer -= delta
		if _cont_bubble_timer <= 0.0 and _cont_bubble != null:
			_cont_bubble.visible = false

	# reazione al giocatore quando il contadino e' fuori
	var vicino := false
	var dist_player := 9999.0
	if _cont_est.visible and _player != null and is_instance_valid(_player):
		var d := _player.global_position - _cont_est.global_position
		d.y = 0.0
		dist_player = d.length()
		var congelato := _player is PlayerController and (_player as PlayerController).frozen
		if not congelato and dist_player < RAGGIO_PARLA_CONTADINO:
			vicino = true
			if not _cont_parla:
				_cont_parla = true
				_cont_bubble_timer = 3.4
				if _cont_bubble != null:
					_cont_bubble.visible = true
				_anim(_cont_est, "talk")
				if _cont_audio_cd <= 0.0:
					_cont_audio_cd = 4.0
					AudioManager.play_sfx_3d("npc_talk", _cont_est.global_position + Vector3(0.0, 1.4, 0.0), "Voice", 2, 0.08, -2.0)
		elif not congelato and dist_player < RAGGIO_SALUTO_CONTADINO:
			vicino = true
		if dist_player > RAGGIO_SALUTO_CONTADINO + 0.8:
			if _cont_parla:
				_cont_parla = false
				if _cont_bubble != null:
					_cont_bubble.visible = false
	if not _cont_est.visible:
		_cont_parla = false
		if _cont_bubble != null:
			_cont_bubble.visible = false
	if _cont_parla or (vicino and _cont_est.visible):
		# si gira verso il giocatore e resta in attesa che si allontani
		if _player != null and is_instance_valid(_player):
			_guarda(_cont_est, _player.global_position, delta, 9.0)
		if _cont_modello_est != null:
			_cont_modello_est.rotation.x = 0.0
			_cont_modello_est.rotation.z = 0.0
			_cont_modello_est.position.y = sin(_tempo * 2.2) * 0.008
		if _cont_zappa != null:
			_cont_zappa.rotation_degrees = _cont_zappa_rot_base
		if _cont_bubble != null and _cont_bubble.visible:
			_cont_bubble.position.y = 2.05 + sin(_tempo * 3.0) * 0.04
		return

	if _cont_bubble != null:
		_cont_bubble.visible = false

	# routine normale: zappa / va in casa / in casa / esce
	if _cont_stato == "zappa":
		_anim(_cont_est, "idle")
		# colpo di zappa procedurale: la zappa ruota dal manico e il busto si piega
		_cont_hoe += delta * 1.05
		var p := fmod(_cont_hoe, 1.0)
		var f := 0.0
		if p < 0.46:
			f = p / 0.46
			f = f * f * (3.0 - 2.0 * f)
		else:
			f = 1.0 - (p - 0.46) / 0.54
			f = clampf(f, 0.0, 1.0)
			f = f * f * (3.0 - 2.0 * f)
		if _cont_zappa != null:
			# solleva la zappa lateralmente/avanti e la cala a terra
			# (mantenendo la rotazione base del nodo importato da glTF)
			_cont_zappa.rotation_degrees = _cont_zappa_rot_base + Vector3(-12.0 * f, 0.0, 34.0 * f)
		if _cont_modello_est != null:
			_cont_modello_est.rotation.x = -deg_to_rad(1.5 + 7.0 * f)
			_cont_modello_est.rotation.z = 0.0
			_cont_modello_est.position.y = 0.0
		_cont_timer -= delta
		if _cont_timer <= 0.0:
			_cont_stato = "va_in_casa"
			_cont_wp = 0
			if _cont_modello_est != null:
				_cont_modello_est.rotation.x = 0.0
			if _cont_zappa != null:
				_cont_zappa.rotation_degrees = _cont_zappa_rot_base
			_anim(_cont_est, "walk")
	elif _cont_stato == "va_in_casa":
		_anim(_cont_est, "walk")
		_anima_passo_contadino(_cont_modello_est, _cont_zappa)
		var target := DOOR_FRONT if _cont_wp == 0 else DOOR_POINT
		if _verso_punto(_cont_est, target, 1.6, delta):
			if _cont_wp == 0:
				_cont_wp = 1
			else:
				_cont_entra_in_casa()
	elif _cont_stato == "in_casa":
		_cont_timer -= delta
		if _cont_modello_int != null:
			_cont_modello_int.position.y = sin(_tempo * 1.8) * 0.008
		if _cont_timer <= 0.0:
			_cont_esce_da_casa()
	elif _cont_stato == "esce":
		_anim(_cont_est, "walk")
		_anima_passo_contadino(_cont_modello_est, _cont_zappa)
		var target := DOOR_FRONT if _cont_wp == 0 else CAMPO
		if _verso_punto(_cont_est, target, 1.6, delta):
			if _cont_wp == 0:
				_cont_wp = 1
			else:
				_cont_stato = "zappa"
				_cont_timer = _rng.randf_range(14.0, 22.0)
				_cont_est.rotation.y = PI
				if _cont_modello_est != null:
					_cont_modello_est.rotation.x = 0.0
					_cont_modello_est.rotation.z = 0.0
					_cont_modello_est.position.y = 0.0
				if _cont_zappa != null:
					_cont_zappa.rotation_degrees = _cont_zappa_rot_base
				_anim(_cont_est, "idle")


func _process(delta: float) -> void:
	_tempo += delta
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	_aggiorna_madre(delta)
	_aggiorna_contadino(delta)
