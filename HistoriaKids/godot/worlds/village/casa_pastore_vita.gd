extends Node3D

## Vita attorno alla Casa del pastore:
## - fumo che esce dal tetto;
## - madre con bambino (riggata e animata) fuori vicino alla pecora: quando il
##   giocatore si avvicina entra in casa e si mette vicino al fuoco; se il
##   giocatore entra in casa lei si muove e si gira verso di lui;
## - contadino con zappa (riggato e animato: idle, walk, talk, zappa) che
##   lavora davanti a casa, cammina con accelerazione/frenata e virata fluide,
##   entra ed esce di casa; se il giocatore si avvicina si gira e dice "Chi è?";
## - di notte il contadino resta dentro casa davanti al fuoco e, se entra
##   qualcuno, si gira a guardare il giocatore.
## Il nodo e' figlio della casa (coordinate locali della casa all'esterno);
## gli attori interni sono figli dell'interno (coordinate locali dell'interno).

const CONTADINO := preload("res://assets/models/personaggi/ContadinoZappatore.glb")
const MADRE_BAMBINO := preload("res://assets/models/personaggi/MadreBambino.glb")

const MADRE_INIZIO := Vector3(-1.35, 0.04, 5.05)
const CAMPO := Vector3(-3.35, 0.04, 4.05)
const DOOR_FRONT := Vector3(2.7, 0.04, 4.15)
const DOOR_POINT := Vector3(2.7, 0.04, 3.55)
const INTERNO_MADRE := Vector3(1.45, 0.02, 1.35)
const INTERNO_CONTADINO := Vector3(0.35, 0.02, 2.02)
const FOCUS_FOCOLARE := Vector3(0.35, 0.02, 0.75)
const RAGGIO_INGRESSO_MADRE := 4.6
const RAGGIO_PARLA_CONTADINO := 4.4
const RAGGIO_SALUTO_CONTADINO := 5.6
# limiti interni della casa (come casa_pastore_interno.gd)
const CASA_X0 := -4.2
const CASA_X1 := 4.2
const CASA_Z0 := -3.6
const CASA_Z1 := 3.2
const CASA_ALTEZZA := 2.7

var interno: Node3D = null

var _player: Node3D = null
var _rng := RandomNumberGenerator.new()
var _ciclo: Node = null
var _vel: Dictionary = {}

var _madre_est: Node3D = null
var _madre_int: Node3D = null
var _madre_stato := "fuori"
var _madre_wp := 0
var _madre_t := 0.0
var _madre_reagito := false
var _madre_parla_t := 0.0

var _cont_est: Node3D = null
var _cont_int: Node3D = null
var _cont_modello_est: Node3D = null
var _cont_modello_int: Node3D = null
var _cont_bubble: Label3D = null
var _cont_stato := "zappa"
var _cont_wp := 0
var _cont_timer := 12.0
var _cont_parla := false
var _cont_bubble_timer := 0.0
var _cont_audio_cd := 0.0
var _cont_era_notte := false
var _cont_reagito_dentro := false
var _cont_dentro_parla := 0.0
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
		for nome in ["idle", "walk", "run", "jump", "talk", "pickup", "saluta", "zappa", "tessere"]:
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
			anim.speed_scale = 1.0
			anim.play(nome, 0.22)
	elif nome == "walk" and anim.has_animation("idle"):
		if anim.current_animation != "idle":
			anim.speed_scale = 1.0
			anim.play("idle", 0.22)


func _anim_speed(radice: Node3D, velocita: float) -> void:
	var anim := radice.find_child("AnimationPlayer", true, false) as AnimationPlayer if radice != null else null
	if anim != null and anim.current_animation == "walk":
		anim.speed_scale = clampf(velocita / 1.45, 0.55, 1.45)


func _gira_verso(radice: Node3D, bersaglio_locale: Vector3, delta: float, velocita: float = 7.0) -> void:
	if radice == null:
		return
	var d := bersaglio_locale - radice.position
	d.y = 0.0
	if d.length() < 0.05:
		return
	d = d.normalized()
	var yaw := atan2(-d.x, -d.z)
	radice.rotation.y = lerp_angle(radice.rotation.y, yaw, clampf(delta * velocita, 0.0, 1.0))


func _guarda(radice: Node3D, verso_globale: Vector3, delta: float, velocita: float = 7.0) -> void:
	if radice == null:
		return
	# il bersaglio e' in coordinate mondo: lo porto nelle coordinate locali del
	# genitore del personaggio (la casa puo' essere ruotata)
	var par := radice.get_parent() as Node3D
	var verso := verso_globale
	if par != null:
		verso = par.to_local(verso_globale)
	_gira_verso(radice, verso, delta, velocita)


func _avanza(radice: Node3D, target: Vector3, delta: float, speed: float, key: String, giro: float = 8.0) -> bool:
	# movimento cinematico con fisica morbida: accelerazione, frenata vicino al
	# bersaglio, virata progressiva e nessun oltrepassamento.
	if radice == null:
		return true
	var pos := radice.position
	var d := target - pos
	d.y = 0.0
	var dist := d.length()
	var vel: Vector3 = _vel.get(key, Vector3.ZERO)
	var vel_des := Vector3.ZERO
	if dist > 0.06:
		vel_des = d / dist * minf(speed, dist * 4.5)
	var accel := 4.5 if vel_des.length() >= vel.length() else 6.5
	vel = vel.move_toward(vel_des, accel * delta)
	if vel.length() < 0.02 and vel_des.length() < 0.02:
		vel = Vector3.ZERO
	var passo := vel * delta
	if passo.length() > dist and dist > 0.0001:
		passo = d / dist * minf(passo.length(), dist)
	radice.position = pos + passo
	_vel[key] = vel
	if vel.length() > 0.10:
		var dv := vel.normalized()
		var yaw := atan2(-dv.x, -dv.z)
		radice.rotation.y = lerp_angle(radice.rotation.y, yaw, clampf(delta * giro, 0.0, 1.0))
	return dist < 0.14 and vel.length() < 0.9


func _e_notte() -> bool:
	if _ciclo == null or not is_instance_valid(_ciclo):
		_ciclo = get_tree().root.find_child("CicloGiornoNotte", true, false)
	if _ciclo != null and _ciclo.has_method("e_notte"):
		return bool(_ciclo.call("e_notte"))
	return false


func _player_in_casa() -> bool:
	if interno == null or _player == null or not is_instance_valid(_player):
		return false
	if not bool(interno.get("_dentro")):
		return false
	var lp := interno.to_local((_player as Node3D).global_position)
	return lp.x > CASA_X0 + 0.05 and lp.x < CASA_X1 - 0.05 and lp.z > CASA_Z0 + 0.05 and lp.z < CASA_Z1 - 0.05 and lp.y > -0.5 and lp.y < CASA_ALTEZZA + 0.5


func _punto_sicuro_interno(p: Vector3) -> Vector3:
	# tiene il punto di sosta della madre lontano da fuoco, pilastro, telaio e vasi
	var q := Vector3(clampf(p.x, -3.35, 3.35), 0.02, clampf(p.z, -2.75, 2.65))
	for i in range(3):
		# focolare
		var df := Vector2(q.x - FOCUS_FOCOLARE.x, q.z - FOCUS_FOCOLARE.z)
		if df.length() < 1.25:
			if df.length() < 0.01:
				df = Vector2(0.0, 1.0)
			df = df.normalized() * 1.25
			q.x = FOCUS_FOCOLARE.x + df.x
			q.z = FOCUS_FOCOLARE.z + df.y
		# pilastro dipinto
		var dp := Vector2(q.x + 0.7, q.z + 0.5)
		if dp.length() < 0.65:
			if dp.length() < 0.01:
				dp = Vector2(0.0, 1.0)
			dp = dp.normalized() * 0.65
			q.x = -0.7 + dp.x
			q.z = -0.5 + dp.y
		# telaio e tessitrice (lato sinistro)
		if q.x < -2.15 and q.z > -2.0 and q.z < 0.10:
			q.x = -2.15
		# angolo dei vasi (sud-ovest)
		if q.x < -2.25 and q.z > 1.65:
			if absf(q.x + 2.25) < absf(q.z - 1.65):
				q.x = -2.25
			else:
				q.z = 1.65
		# tavolo nuragico (est)
		if q.x > 1.30 and q.x < 3.50 and q.z > -1.15 and q.z < 0.05:
			var m1 := q.x - 1.30
			var m2 := 3.50 - q.x
			var m3 := q.z + 1.15
			var m4 := 0.05 - q.z
			var mm := minf(minf(m1, m2), minf(m3, m4))
			if mm == m1:
				q.x = 1.30
			elif mm == m2:
				q.x = 3.50
			elif mm == m3:
				q.z = -1.15
			else:
				q.z = 0.05
		# tavolino rustico (ovest)
		if q.x > -2.45 and q.x < -1.05 and q.z > 0.75 and q.z < 2.15:
			var n1 := q.x + 2.45
			var n2 := -1.05 - q.x
			var n3 := q.z - 0.75
			var n4 := 2.15 - q.z
			var nm := minf(minf(n1, n2), minf(n3, n4))
			if nm == n1:
				q.x = -2.45
			elif nm == n2:
				q.x = -1.05
			elif nm == n3:
				q.z = 0.75
			else:
				q.z = 2.15
		# giaciglio in fondo
		if q.x > -1.30 and q.x < 0.60 and q.z < -2.45 and q.z > -3.45:
			q.z = -2.45
		q.x = clampf(q.x, -3.35, 3.35)
		q.z = clampf(q.z, -2.75, 2.65)
	return Vector3(q.x, 0.02, q.z)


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
		_gira_verso(_madre_int, FOCUS_FOCOLARE, 1.0, 1.0)


func _aggiorna_madre(delta: float) -> void:
	_madre_t += delta
	if _madre_est == null:
		return
	if _madre_stato == "fuori":
		_anim(_madre_est, "idle")
		if _player != null and is_instance_valid(_player):
			var d := _player.global_position - _madre_est.global_position
			d.y = 0.0
			if d.length() < RAGGIO_INGRESSO_MADRE and not (_player is PlayerController and (_player as PlayerController).frozen):
				_madre_stato = "va_in_casa"
				_madre_wp = 0
				_vel["madre"] = Vector3.ZERO
				_anim(_madre_est, "walk")
				if Ui != null:
					Ui.show_toast("La madre con il bambino entra in casa, vicino al fuoco")
	elif _madre_stato == "va_in_casa":
		_anim(_madre_est, "walk")
		var target := DOOR_FRONT if _madre_wp == 0 else DOOR_POINT
		var arr := _avanza(_madre_est, target, delta, 1.75, "madre", 8.0)
		_anim_speed(_madre_est, float((_vel.get("madre", Vector3.ZERO) as Vector3).length()))
		if _madre_wp == 0 and (arr or _madre_est.position.distance_to(DOOR_FRONT) < 0.18):
			_madre_wp = 1
		elif _madre_wp == 1 and (arr or _madre_est.position.distance_to(DOOR_POINT) < 0.18):
			_madre_est.visible = false
			_vel["madre"] = Vector3.ZERO
			_madre_stato = "in_casa"
			if _madre_int != null:
				_madre_int.visible = true
				_madre_int.position = INTERNO_MADRE
				_gira_verso(_madre_int, FOCUS_FOCOLARE, 1.0, 1.0)
				_vel["madre_int"] = Vector3.ZERO
				_madre_reagito = false
				_madre_parla_t = 0.0
				_anim(_madre_int, "idle")
	elif _madre_stato == "in_casa":
		_aggiorna_madre_interna(delta)


func _aggiorna_madre_interna(delta: float) -> void:
	if _madre_int == null or not _madre_int.visible:
		return
	var dentro := _player_in_casa()
	if dentro and _player != null and is_instance_valid(_player):
		var pl := interno.to_local((_player as Node3D).global_position)
		var d := pl - _madre_int.position
		d.y = 0.0
		var dist := d.length()
		if not _madre_reagito:
			_madre_reagito = true
			_madre_parla_t = 4.0
		if dist > 1.35:
			var dirp := d / dist
			var des := _punto_sicuro_interno(pl - dirp * 1.15)
			_anim(_madre_int, "walk")
			_avanza(_madre_int, des, delta, 1.15, "madre_int", 8.0)
			_anim_speed(_madre_int, float((_vel.get("madre_int", Vector3.ZERO) as Vector3).length()))
		else:
			_vel["madre_int"] = Vector3.ZERO
			_gira_verso(_madre_int, pl, delta, 8.0)
			if _madre_parla_t > 0.0:
				_madre_parla_t -= delta
				_anim(_madre_int, "talk")
			else:
				_anim(_madre_int, "idle")
	else:
		_madre_reagito = false
		_madre_parla_t = 0.0
		var arr := _avanza(_madre_int, INTERNO_MADRE, delta, 1.05, "madre_int", 8.0)
		_anim_speed(_madre_int, float((_vel.get("madre_int", Vector3.ZERO) as Vector3).length()))
		if arr:
			_vel["madre_int"] = Vector3.ZERO
			_gira_verso(_madre_int, FOCUS_FOCOLARE, delta, 5.0)
			_anim(_madre_int, "idle")
		else:
			_anim(_madre_int, "walk")


# ================================================================ contadino nuragico
func _crea_contadino() -> void:
	_cont_est = _crea_personaggio(CONTADINO)
	_cont_est.name = "ContadinoNuragico"
	_cont_est.position = CAMPO
	_cont_est.rotation.y = PI
	add_child(_cont_est)
	_cont_modello_est = _cont_est.get_node_or_null("Modello") as Node3D
	# modello riggato alto 1,55 m, fronte -Z (convenzione del gioco)
	if _cont_modello_est != null:
		_cont_modello_est.scale = Vector3.ONE
		_cont_modello_est.rotation_degrees.y = 0.0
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
	if interno != null:
		interno.add_child(_cont_int)
		_cont_int.position = INTERNO_CONTADINO
		_gira_verso(_cont_int, FOCUS_FOCOLARE, 1.0, 1.0)
	_cont_stato = "zappa"
	_cont_timer = _rng.randf_range(13.0, 21.0)
	_anim(_cont_est, "zappa")


func _cont_entra_in_casa() -> void:
	_cont_stato = "in_casa"
	_cont_timer = _rng.randf_range(7.0, 12.0)
	_cont_est.visible = false
	_vel["cont"] = Vector3.ZERO
	if _cont_int != null:
		_cont_int.visible = true
		_cont_int.position = INTERNO_CONTADINO
		_gira_verso(_cont_int, FOCUS_FOCOLARE, 1.0, 1.0)
		_cont_reagito_dentro = false
		_cont_dentro_parla = 0.0
		_anim(_cont_int, "idle")


func _cont_esce_da_casa() -> void:
	if _cont_int != null:
		_cont_int.visible = false
	_cont_est.visible = true
	_cont_est.position = DOOR_POINT
	_cont_est.rotation.y = PI
	_vel["cont"] = Vector3.ZERO
	_cont_stato = "esce"
	_cont_wp = 0
	_anim(_cont_est, "walk")


func _aggiorna_contadino_interno(delta: float) -> void:
	if _cont_int == null or not _cont_int.visible:
		return
	if _player_in_casa() and _player != null and is_instance_valid(_player):
		var pl := interno.to_local((_player as Node3D).global_position)
		_gira_verso(_cont_int, pl, delta, 7.5)
		if not _cont_reagito_dentro:
			_cont_reagito_dentro = true
			_cont_dentro_parla = 2.6
		if _cont_dentro_parla > 0.0:
			_cont_dentro_parla -= delta
			_anim(_cont_int, "talk")
		else:
			_anim(_cont_int, "idle")
	else:
		_cont_reagito_dentro = false
		_cont_dentro_parla = 0.0
		_gira_verso(_cont_int, FOCUS_FOCOLARE, delta, 5.0)
		_anim(_cont_int, "idle")


func _aggiorna_contadino(delta: float) -> void:
	if _cont_est == null:
		return
	if _cont_audio_cd > 0.0:
		_cont_audio_cd -= delta
	if _cont_bubble_timer > 0.0:
		_cont_bubble_timer -= delta
		if _cont_bubble_timer <= 0.0 and _cont_bubble != null:
			_cont_bubble.visible = false

	var notte := _e_notte()
	if notte and not _cont_era_notte:
		_cont_era_notte = true
	elif not notte and _cont_era_notte:
		_cont_era_notte = false
		if _cont_stato == "in_casa":
			_cont_timer = minf(_cont_timer, 1.5)
	# di notte il contadino rientra e resta dentro casa davanti al fuoco
	if notte and (_cont_stato == "zappa" or _cont_stato == "esce"):
		var d_front := _cont_est.position.distance_to(DOOR_FRONT)
		var d_point := _cont_est.position.distance_to(DOOR_POINT)
		_cont_stato = "va_in_casa"
		_cont_wp = 1 if d_point < d_front - 0.3 else 0
		_cont_parla = false
		_cont_vel_reset()
		_anim(_cont_est, "walk")

	# reazione al giocatore quando il contadino e' fuori (solo di giorno)
	var vicino := false
	var dist_player := 9999.0
	if _cont_est.visible and not notte and _player != null and is_instance_valid(_player):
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
				if _cont_stato == "zappa":
					_anim(_cont_est, "zappa")
				elif _cont_stato == "va_in_casa" or _cont_stato == "esce":
					_anim(_cont_est, "walk")
				else:
					_anim(_cont_est, "idle")
	if not _cont_est.visible:
		_cont_parla = false
		if _cont_bubble != null:
			_cont_bubble.visible = false
	if _cont_parla or (vicino and _cont_est.visible):
		# si gira verso il giocatore e resta in attesa che si allontani
		if _player != null and is_instance_valid(_player):
			_guarda(_cont_est, _player.global_position, delta, 9.0)
		_cont_vel_reset()
		if _cont_bubble != null and _cont_bubble.visible:
			_cont_bubble.position.y = 2.05 + sin(_tempo * 3.0) * 0.04
		return

	if _cont_bubble != null:
		_cont_bubble.visible = false

	# routine normale: zappa / va in casa / in casa / esce
	if _cont_stato == "zappa":
		_anim(_cont_est, "zappa")
		_cont_timer -= delta
		if _cont_timer <= 0.0 and not notte:
			_cont_stato = "va_in_casa"
			_cont_wp = 0
			_cont_vel_reset()
			_anim(_cont_est, "walk")
	elif _cont_stato == "va_in_casa":
		_anim(_cont_est, "walk")
		var target := DOOR_FRONT if _cont_wp == 0 else DOOR_POINT
		var arr := _avanza(_cont_est, target, delta, 1.55, "cont", 8.5)
		_anim_speed(_cont_est, float((_vel.get("cont", Vector3.ZERO) as Vector3).length()))
		if _cont_wp == 0 and (arr or _cont_est.position.distance_to(DOOR_FRONT) < 0.18):
			_cont_wp = 1
		elif _cont_wp == 1 and (arr or _cont_est.position.distance_to(DOOR_POINT) < 0.18):
			_cont_entra_in_casa()
	elif _cont_stato == "in_casa":
		if not notte:
			_cont_timer -= delta
			if _cont_timer <= 0.0:
				_cont_esce_da_casa()
				return
		_aggiorna_contadino_interno(delta)
	elif _cont_stato == "esce":
		_anim(_cont_est, "walk")
		var target := DOOR_FRONT if _cont_wp == 0 else CAMPO
		var arr := _avanza(_cont_est, target, delta, 1.55, "cont", 8.5)
		_anim_speed(_cont_est, float((_vel.get("cont", Vector3.ZERO) as Vector3).length()))
		if _cont_wp == 0 and (arr or _cont_est.position.distance_to(DOOR_FRONT) < 0.18):
			_cont_wp = 1
		elif _cont_wp == 1 and arr:
			_cont_stato = "zappa"
			_cont_timer = _rng.randf_range(14.0, 22.0)
			_cont_est.rotation.y = PI
			_cont_vel_reset()
			_anim(_cont_est, "zappa")


func _cont_vel_reset() -> void:
	_vel["cont"] = Vector3.ZERO


func _process(delta: float) -> void:
	_tempo += delta
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	_aggiorna_madre(delta)
	_aggiorna_contadino(delta)
