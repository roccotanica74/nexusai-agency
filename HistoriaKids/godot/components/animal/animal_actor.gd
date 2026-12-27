class_name AnimalActor
extends Node3D

## Animale ambientale realistico (Fase 4, revisione 22/12/2026).
## Usa modelli GLB riggati con animazioni (idle, graze, walk, trot, run) e una
## locomozione cinematica con accelerazione, virata progressiva, inerzia e
## separazione dagli altri animali. Quando il giocatore si avvicina l'animale
## lo osserva e, se diffidente, fugge allontanandosi; pascola e vaga intorno
## al proprio punto di origine con soste e brucaggio.
##
## Se il modello non contiene animazioni il componente continua a funzionare
## (solo movimento del nodo), utile per test o segnaposto.

@export var animal_id: String = ""
@export var meet_radius: float = 2.4
@export var model_scene: PackedScene
@export var model_rotation_y_deg: float = 0.0
@export var model_scale: float = 1.0
@export var wander_radius: float = 1.6
@export var move_speed: float = 0.60
@export var look_distance: float = 4.5
## Velocita' di fuga (0 = automatica per specie).
@export var run_speed: float = 0.0
## Raggio entro cui l'animale fugge (0 = automatico per specie).
@export var flee_radius: float = 0.0
## Tendenza alla fuga (0 = resta vigile, 1 = molto diffidente; <0 automatica).
@export var skittish: float = -1.0
@export var acceleration: float = 2.2
@export var turn_speed: float = 2.6
@export var graze_probability: float = 0.45
@export var anim_crossfade: float = 0.28
## Fuga breve: l'animale si allontana un po' e poi guarda il giocatore.
@export var flee_time_min: float = 1.8
@export var flee_time_max: float = 2.8
## Se true resta sul sentiero e ai bordi, seguendo la quota del terreno.
@export var stay_on_path: bool = false
## Cinghiale aggressivo: se vede il giocatore lo avvicina e lo tocca togliendo
## energia; dopo ogni tocco aspetta un cooldown prima di riavvicinarsi.
@export var aggressivo: bool = false
@export var danno_energia: float = 5.0
@export var cooldown_tocco: float = 10.0
@export var raggio_vista: float = 16.0
@export var distanza_tocco: float = 1.25
@export var velocita_attacco: float = 2.6
@export var distanza_fuga_protetta: float = 11.0
## Se > 0, il cinghiale aggressivo insegue il giocatore al massimo per questi
## secondi, poi smette e torna al proprio percorso per pausa_dopo_inseguimento
## secondi (0 = inseguimento senza limite, comportamento storico).
@export var tempo_inseguimento_max: float = 0.0
@export var pausa_dopo_inseguimento: float = 6.0
## Se true (cinghiali notturni) segue in loop continuo il proprio path_points
## quando non sta inseguendo il giocatore.
@export var loop_percorso: bool = false
@export var velocita_percorso: float = 1.25
## Cortile rettangolare orientato in cui l'animale resta (es. attorno alla casa).
@export var use_yard: bool = false
@export var yard_center: Vector3 = Vector3.ZERO
@export var yard_front: Vector3 = Vector3(0.0, 0.0, 1.0)
@export var yard_half_lat: float = 6.0
@export var yard_min_front: float = -3.0
@export var yard_max_front: float = 5.5
## Ingombro rettangolare della casa da evitare (stesso orientamento del cortile).
@export var avoid_center: Vector3 = Vector3.ZERO
@export var avoid_front: Vector3 = Vector3(0.0, 0.0, 1.0)
@export var avoid_half_lat: float = 0.0
@export var avoid_half_front: float = 0.0
var terrain_node: Node = null
var path_points: Array = []
var max_path_distance: float = 3.2

var _home: Vector3
var _visual: Node3D
var _anim: AnimationPlayer = null
var _anim_state := ""
var _player: Node3D = null
var _t := 0.0
var _phase := 0.0
var _heading := 0.0
var _speed := 0.0
var _state := "idle"
var _state_timer := 1.5
var _wander_target := Vector3.ZERO
var _meet_timer := 0.0
var _flee_time := 0.0
var _flee_cooldown := 0.0
var _rng := RandomNumberGenerator.new()
var _specie := "sheep"
var _tocco_cd := 0.0
var _tocchi_count := 0
var _idx_percorso := 0
var _tempo_inseguimento := 0.0
var _pausa_inseguimento := 0.0


func _ready() -> void:
	add_to_group("animali")
	_home = global_position
	_heading = rotation.y
	_rng.seed = int(abs(_home.x * 1000.0 + _home.z * 100.0)) + hash(animal_id)
	_phase = _rng.randf() * TAU
	_configura_specie()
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
			_anim = modello.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if _anim != null:
				for nome in ["idle", "graze", "walk", "trot", "run"]:
					if _anim.has_animation(nome):
						var a: Animation = _anim.get_animation(nome)
						a.loop_mode = Animation.LOOP_LINEAR
				_anim_state = ""
				_avvia_anim("idle", 1.0, 0.0)
	if wander_radius <= 0.01:
		move_speed = 0.0
	_state = "idle"
	_state_timer = _rng.randf_range(0.8, 2.0)
	if animal_id != "" and get_node_or_null("AudioAnimale") == null:
		var aac := AnimalAudioComponent.new()
		aac.name = "AudioAnimale"
		aac.animal_id = animal_id
		add_child(aac)
	if stay_on_path and path_points.size() >= 2:
		_inizializza_percorso()


func _configura_specie() -> void:
	var id := animal_id.to_lower()
	var vel_fuga := 2.6
	var raggio_fuga := 2.1
	var diffidenza := 0.75
	var virata := 2.6
	if id == "muflone" or id == "mouflon":
		_specie = "muflon"
		vel_fuga = 3.2
		raggio_fuga = 2.6
		diffidenza = 0.9
		virata = 3.0
	elif id == "cinghiale" or id == "boar":
		_specie = "boar"
		vel_fuga = 3.6
		raggio_fuga = 1.6
		diffidenza = 0.35
		virata = 2.6
	elif id == "cervo" or id == "deer":
		_specie = "deer"
		vel_fuga = 4.4
		raggio_fuga = 3.2
		diffidenza = 0.95
		virata = 3.2
	else:
		_specie = "sheep"
	if run_speed <= 0.0:
		run_speed = vel_fuga
	if flee_radius <= 0.0:
		flee_radius = raggio_fuga
	if skittish < 0.0:
		skittish = diffidenza
	if turn_speed <= 0.0:
		turn_speed = virata


func _process(delta: float) -> void:
	# leggero respiro del nodo quando il modello non ha animazioni scheletriche
	if _visual != null:
		if _anim == null:
			_visual.position.y = sin(_t * 1.6 + _phase) * 0.012
		else:
			_visual.position.y = 0.0


func _physics_process(delta: float) -> void:
	_t += delta
	_meet_timer = maxf(0.0, _meet_timer - delta)
	_flee_cooldown = maxf(0.0, _flee_cooldown - delta)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	var dist_player := 9999.0
	var to_player := Vector3.ZERO
	var player_fermo := false
	if _player != null:
		to_player = _player.global_position - global_position
		to_player.y = 0.0
		dist_player = to_player.length()
		player_fermo = _player is PlayerController and (_player as PlayerController).frozen
		if animal_id != "" and _meet_timer <= 0.0 and dist_player <= meet_radius:
			_meet_timer = 0.6
			Quests.notify_event("meet_animal", animal_id)
			var chiave_anim := "incontro." + str(GameState.zona_selezionata) + "." + animal_id
			if GameState.award_once(chiave_anim, ProgressionRules.coins_for("incontro_animale")):
				if Ui != null:
					Ui.show_toast("Incontro con %s (+%d monete)" % [animal_id, ProgressionRules.coins_for("incontro_animale")])

	# --- cinghiale aggressivo: avvicina e tocca il giocatore (energia -5%);
	# torcia accesa o bastone equipaggiato lo allontanano e non tocca.
	if aggressivo:
		_aggiorna_aggressivo(delta, dist_player, to_player, player_fermo)
		return

	# --- fuga: se il giocatore si avvicina troppo e l'animale e' diffidente
	if dist_player < flee_radius and not player_fermo and _flee_cooldown <= 0.0 and _state != "flee":
		if skittish >= 0.5 or dist_player < flee_radius * 0.65:
			_inizia_fuga()

	# --- fuga in corso: corri via dal giocatore curvando e restando vicino a casa
	if _state == "flee":
		_flee_time -= delta
		var dir_fuga := _direzione_fuga(to_player, dist_player)
		_steer_and_move(dir_fuga, run_speed, delta, 1.25)
		var vel_anim := clampf(_speed / maxf(run_speed, 0.1), 0.75, 1.45)
		_avvia_anim("run", vel_anim, anim_crossfade)
		if _flee_time <= 0.0:
			# finita la fuga si ferma e (se il giocatore e' vicino) si gira a guardarlo
			_state = "idle"
			_state_timer = _rng.randf_range(1.2, 2.4)
			_flee_cooldown = 2.5
		_aggiorna_sguardo_animazione()
		if _speed > 0.01 or _state == "flee":
			return

	# --- atteggiamento vigile: il giocatore e' vicino ma non troppo, l'animale
	# si ferma, lo guarda e resta in allerta (senza fuggire subito)
	if _state != "flee" and dist_player < look_distance and not player_fermo:
		_speed = move_toward(_speed, 0.0, acceleration * delta * 2.5)
		if _state == "walk":
			_state = "idle"
			_state_timer = _rng.randf_range(1.0, 2.0)
		if dist_player > 0.05:
			var yaw_player := atan2(-to_player.x, -to_player.z)
			_heading = rotate_toward(_heading, yaw_player, turn_speed * delta * 1.2)
			rotation.y = _heading
		_avvia_anim("idle", 1.0, anim_crossfade)
		_avanza_lentamente(delta)
		_aggiorna_sguardo_animazione()
		return

	# --- vita normale: soste, brucaggio e spostamenti dentro il raggio di casa
	if _state == "idle" or _state == "graze":
		_speed = move_toward(_speed, 0.0, acceleration * delta * 2.2)
		_state_timer -= delta
		if _state_timer <= 0.0:
			_scegli_attivita()
		_avvia_anim(_state if _anim != null and _anim.has_animation(_state) else "idle", 1.0, anim_crossfade)
	elif _state == "walk":
		_state_timer -= delta
		var verso := _wander_target - global_position
		verso.y = 0.0
		if verso.length() < 0.22 or _state_timer <= 0.0:
			_state = "idle"
			_state_timer = _rng.randf_range(1.0, 2.6)
		else:
			var direzione := verso.normalized()
			# separazione dolce dagli altri animali
			direzione = (direzione + _separazione_animali()).normalized()
			_steer_and_move(direzione, move_speed, delta, 1.0)
			var vel_anim := clampf(_speed / maxf(move_speed, 0.15) * 0.95, 0.5, 1.55)
			_avvia_anim("walk", vel_anim, anim_crossfade)
	_avanza_lentamente(delta)
	_aggiorna_sguardo_animazione()


func _avanza_lentamente(delta: float) -> void:
	if _speed <= 0.002:
		_speed = 0.0
		_applica_vincolo_terreno()
		return
	var fwd := Vector3(-sin(_heading), 0.0, -cos(_heading))
	global_position += fwd * _speed * delta
	rotation.y = _heading
	_applica_vincolo_terreno()


func _inizia_fuga() -> void:
	_state = "flee"
	_flee_time = _rng.randf_range(flee_time_min, maxf(flee_time_max, flee_time_min + 0.05))
	_speed = maxf(_speed, move_speed * 0.6)


func _direzione_fuga(to_player: Vector3, dist_player: float) -> Vector3:
	var via := Vector3(-sin(_heading), 0.0, -cos(_heading))
	if dist_player > 0.01:
		via = -to_player / dist_player
	# curvatura laterale per una fuga naturale (non una linea retta)
	var lato := Vector3(-via.z, 0.0, via.x)
	via = (via + lato * 0.28 * sin(_t * 1.6 + _phase)).normalized()
	# non allontanarsi troppo dal proprio territorio
	var pos_futura := global_position + via * 2.0
	var fuori := pos_futura - _home
	fuori.y = 0.0
	var raggio_max := wander_radius + 3.6
	if fuori.length() > raggio_max:
		var ritorno := (_home + fuori.normalized() * raggio_max) - global_position
		ritorno.y = 0.0
		if ritorno.length() > 0.05:
			via = (via * 0.35 + ritorno.normalized()).normalized()
	# sul sentiero: se la fuga punta verso la parete, scivola lungo il sentiero
	if stay_on_path and path_points.size() >= 2:
		var idx := _indice_percorso_piu_vicino(global_position)
		var p0: Vector2 = path_points[maxi(0, idx - 1)]
		var p1: Vector2 = path_points[mini(path_points.size() - 1, idx + 1)]
		var tang := p1 - p0
		if tang.length() > 0.001:
			tang = tang.normalized()
			var t3 := Vector3(tang.x, 0.0, tang.y)
			if t3.dot(via) < 0.0:
				t3 = -t3
			via = (via * 0.35 + t3 * 0.95).normalized()
	var sep := _separazione_animali()
	if sep.length() > 0.01:
		via = (via + sep * 0.8).normalized()
	return via


func _separazione_animali() -> Vector3:
	var spinta := Vector3.ZERO
	if not is_inside_tree():
		return spinta
	for nodo in get_tree().get_nodes_in_group("animali"):
		if nodo == self or not (nodo is Node3D):
			continue
		var altro := nodo as Node3D
		var d := global_position - altro.global_position
		d.y = 0.0
		var lung := d.length()
		if lung > 0.05 and lung < 1.25:
			spinta += (d / lung) * ((1.25 - lung) / 1.25)
	return spinta


func _steer_and_move(direzione: Vector3, velocita_max: float, delta: float, spinta_curva: float = 1.0) -> void:
	if direzione.length_squared() < 0.0001:
		_speed = move_toward(_speed, 0.0, acceleration * delta)
		_applica_vincolo_terreno()
		return
	direzione = direzione.normalized()
	var yaw_desiderato := atan2(-direzione.x, -direzione.z)
	var diff := wrapf(yaw_desiderato - _heading, -PI, PI)
	var cap := turn_speed * delta * spinta_curva
	if absf(diff) > 0.001:
		_heading = rotate_toward(_heading, yaw_desiderato, cap)
	var errore := absf(wrapf(yaw_desiderato - _heading, -PI, PI))
	var fattore_curva := clampf(1.0 - (errore / PI) * 0.78, 0.22, 1.0)
	var vel_target := velocita_max * fattore_curva
	_speed = move_toward(_speed, vel_target, acceleration * delta)
	var fwd := Vector3(-sin(_heading), 0.0, -cos(_heading))
	global_position += fwd * _speed * delta
	rotation.y = _heading
	_applica_vincolo_terreno()


func _punto_piu_vicino_percorso(x: float, z: float) -> Vector2:
	if path_points.size() == 1:
		return path_points[0] as Vector2
	var p := Vector2(x, z)
	var migliore := Vector2(x, z)
	var md := 1.0e18
	for i in range(path_points.size() - 1):
		var a: Vector2 = path_points[i]
		var b: Vector2 = path_points[i + 1]
		var ab := b - a
		var l2 := ab.length_squared()
		var t := 0.0
		if l2 > 0.000001:
			t = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
		var q := a + ab * t
		var d2 := p.distance_squared_to(q)
		if d2 < md:
			md = d2
			migliore = q
	return migliore


func _indice_percorso_piu_vicino(pos: Vector3) -> int:
	var p := Vector2(pos.x, pos.z)
	var best := 0
	var md := 1.0e18
	for i in range(path_points.size()):
		var q: Vector2 = path_points[i]
		var d2 := p.distance_squared_to(q)
		if d2 < md:
			md = d2
			best = i
	return best


func _altezza_terreno(x: float, z: float) -> float:
	if terrain_node != null and is_instance_valid(terrain_node):
		if terrain_node.has_method("_altezza_rete"):
			return float(terrain_node.call("_altezza_rete", x, z))
		if terrain_node.has_method("_altezza"):
			return float(terrain_node.call("_altezza", x, z))
	return global_position.y


func _applica_vincolo_terreno() -> void:
	var pos := global_position
	if stay_on_path and path_points.size() >= 2:
		var q := _punto_piu_vicino_percorso(pos.x, pos.z)
		var dx := pos.x - q.x
		var dz := pos.z - q.y
		var d := sqrt(dx * dx + dz * dz)
		if d > max_path_distance:
			var f := max_path_distance / maxf(d, 0.0001)
			pos.x = q.x + dx * f
			pos.z = q.y + dz * f
	if use_yard:
		var fc := Vector2(yard_front.x, yard_front.z)
		if fc.length() > 0.001:
			fc = fc.normalized()
			var lc := Vector2(fc.y, -fc.x)
			# spingi fuori dall'ingombro rettangolare della casa
			if avoid_half_lat > 0.01 and avoid_half_front > 0.01:
				var af := Vector2(avoid_front.x, avoid_front.z)
				if af.length() > 0.001:
					af = af.normalized()
				else:
					af = fc
				var alc := Vector2(af.y, -af.x)
				var arel := Vector2(pos.x - avoid_center.x, pos.z - avoid_center.z)
				var alat := arel.dot(alc)
				var afr := arel.dot(af)
				if absf(alat) < avoid_half_lat and absf(afr) < avoid_half_front:
					var pen_lat := avoid_half_lat - absf(alat)
					var pen_fr := avoid_half_front - absf(afr)
					if pen_lat < pen_fr:
						alat = (-avoid_half_lat if alat < 0.0 else avoid_half_lat)
					else:
						afr = (-avoid_half_front if afr < 0.0 else avoid_half_front)
					var nrel := alc * alat + af * afr
					pos.x = avoid_center.x + nrel.x
					pos.z = avoid_center.z + nrel.y
			# limita al cortile (mai dentro la parete rocciosa o sul sentiero)
			var rel := Vector2(pos.x - yard_center.x, pos.z - yard_center.z)
			var lat := clampf(rel.dot(lc), -yard_half_lat, yard_half_lat)
			var fr := clampf(rel.dot(fc), yard_min_front, yard_max_front)
			var npos := Vector2(yard_center.x, yard_center.z) + lc * lat + fc * fr
			pos.x = npos.x
			pos.z = npos.y
	if terrain_node != null and is_instance_valid(terrain_node):
		pos.y = _altezza_terreno(pos.x, pos.z) + 0.02
	global_position = pos


func _inizializza_percorso() -> void:
	# proietta il punto di partenza nel corridoio del sentiero e sulla quota del terreno
	var q := _punto_piu_vicino_percorso(global_position.x, global_position.z)
	var dx := global_position.x - q.x
	var dz := global_position.z - q.y
	var d := sqrt(dx * dx + dz * dz)
	if d > max_path_distance:
		var f := max_path_distance / maxf(d, 0.0001)
		global_position.x = q.x + dx * f
		global_position.z = q.y + dz * f
	global_position.y = _altezza_terreno(global_position.x, global_position.z) + 0.02
	_home = global_position


func _scegli_attivita() -> void:
	if wander_radius <= 0.01 or move_speed <= 0.001:
		_state = "idle"
		_state_timer = _rng.randf_range(1.5, 3.0)
		return
	if _rng.randf() < graze_probability:
		_state = "graze"
		_state_timer = _rng.randf_range(2.4, 4.6)
		return
	var scelta := _home
	if stay_on_path and path_points.size() >= 2:
		var ih := _indice_percorso_piu_vicino(_home)
		var passo := maxi(1, int(round(wander_radius / 3.2)))
		for tentativo in range(8):
			var idx := clampi(ih + _rng.randi_range(-passo, passo), 0, path_points.size() - 1)
			var p: Vector2 = path_points[idx]
			var p0: Vector2 = path_points[maxi(0, idx - 1)]
			var p1: Vector2 = path_points[mini(path_points.size() - 1, idx + 1)]
			var tang := p1 - p0
			if tang.length() < 0.001:
				tang = Vector2(0.0, 1.0)
			tang = tang.normalized()
			var nor := Vector2(-tang.y, tang.x)
			var lat := _rng.randf_range(-max_path_distance * 0.9, max_path_distance * 0.9)
			var q := p + nor * lat
			scelta = Vector3(q.x, 0.0, q.y)
			if scelta.distance_to(global_position) > 0.45:
				break
	else:
		for tentativo in range(4):
			var ang := _rng.randf() * TAU
			var raggio := _rng.randf_range(0.35, 1.0) * wander_radius
			scelta = _home + Vector3(cos(ang) * raggio, 0.0, sin(ang) * raggio * 0.78)
			if scelta.distance_to(global_position) > 0.4:
				break
	_wander_target = scelta
	if scelta.distance_to(global_position) < 0.25:
		_state = "idle"
		_state_timer = _rng.randf_range(1.0, 2.4)
	else:
		_state = "walk"
		_state_timer = _rng.randf_range(3.0, 7.0)


func _giocatore_protetto() -> bool:
	if _player == null:
		return false
	if _player.has_method("is_torch_lit") and bool(_player.call("is_torch_lit")):
		return true
	if str(_player.get("equipped_tool")) == "bastone":
		return true
	return false


func _aggiorna_aggressivo(delta: float, dist_player: float, to_player: Vector3, player_fermo: bool) -> void:
	_tocco_cd = maxf(0.0, _tocco_cd - delta)
	_pausa_inseguimento = maxf(0.0, _pausa_inseguimento - delta)
	if _player == null or player_fermo:
		_speed = move_toward(_speed, 0.0, acceleration * delta * 2.0)
		_avvia_anim("idle", 1.0, anim_crossfade)
		_applica_vincolo_terreno()
		return
	var dy := absf(_player.global_position.y - global_position.y)
	var vede := dist_player <= raggio_vista and dy <= 3.5
	# Dopo l'inseguimento massimo torna al proprio percorso e resta in pausa
	# per qualche secondo, anche se il giocatore e' ancora nel campo visivo.
	if _pausa_inseguimento > 0.0:
		_torna_a_casa_aggressivo(delta)
		return
	if not vede:
		_tempo_inseguimento = 0.0
		_torna_a_casa_aggressivo(delta)
		return
	if _giocatore_protetto():
		# Torcia accesa o bastone: il cinghiale si allontana e non tocca.
		_tempo_inseguimento = 0.0
		if dist_player < distanza_fuga_protetta:
			var via := -to_player / maxf(dist_player, 0.001)
			_steer_and_move(via, maxf(run_speed, 2.8), delta, 1.4)
			_avvia_anim("run", 1.15, anim_crossfade)
			_aggiorna_sguardo_animazione()
		else:
			_speed = move_toward(_speed, 0.0, acceleration * delta * 2.5)
			_avvia_anim("idle", 1.0, anim_crossfade)
			_applica_vincolo_terreno()
		return
	if _tocco_cd > 0.0:
		# Dopo il tocco aspetta il cooldown (10 s) prima di riavvicinarsi.
		_speed = move_toward(_speed, 0.0, acceleration * delta * 2.5)
		_avvia_anim("idle", 1.0, anim_crossfade)
		_applica_vincolo_terreno()
		return
	if dist_player <= distanza_tocco:
		_tocca_giocatore()
		return
	if tempo_inseguimento_max > 0.0:
		if _tempo_inseguimento >= tempo_inseguimento_max:
			_tempo_inseguimento = 0.0
			_pausa_inseguimento = pausa_dopo_inseguimento
			_torna_a_casa_aggressivo(delta)
			return
		_tempo_inseguimento += delta
	var dir := to_player / maxf(dist_player, 0.001)
	_steer_and_move(dir, velocita_attacco, delta, 1.2)
	_avvia_anim("trot", 1.25, anim_crossfade)
	_aggiorna_sguardo_animazione()


func _segui_percorso_loop(delta: float) -> void:
	# Percorso chiuso del cinghiale: avanza continuamente lungo il proprio giro.
	var n := path_points.size()
	if n < 2:
		return
	if _idx_percorso < 0 or _idx_percorso >= n:
		_idx_percorso = 0
	# riallinea al punto piu' vicino del proprio percorso
	var migliore := _idx_percorso
	var md := 1.0e18
	for i in range(n):
		var q: Vector2 = path_points[i]
		var dx := global_position.x - q.x
		var dz := global_position.z - q.y
		var d2 := dx * dx + dz * dz
		if d2 < md:
			md = d2
			migliore = i
	if md < 4.0:
		_idx_percorso = migliore
	var tgt: Vector2 = path_points[(_idx_percorso + 1) % n]
	var verso := Vector3(tgt.x - global_position.x, 0.0, tgt.y - global_position.z)
	if verso.length() < 1.1:
		_idx_percorso = (_idx_percorso + 1) % n
		tgt = path_points[(_idx_percorso + 1) % n]
		verso = Vector3(tgt.x - global_position.x, 0.0, tgt.y - global_position.z)
	_steer_and_move(verso.normalized(), velocita_percorso, delta, 1.15)
	_avvia_anim("walk", clampf(_speed / maxf(velocita_percorso, 0.2), 0.6, 1.5), anim_crossfade)
	_aggiorna_sguardo_animazione()


func _torna_a_casa_aggressivo(delta: float) -> void:
	# Se ha un percorso ad anello (cinghiali notturni) lo segue di continuo.
	if loop_percorso and path_points.size() >= 2:
		_segui_percorso_loop(delta)
		return
	# Senza il giocatore nel campo visivo, il cinghiale torna verso la propria
	# zona e vaga li' attorno.
	var verso := _home - global_position
	verso.y = 0.0
	if verso.length() > maxf(wander_radius, 1.5) + 1.0:
		_steer_and_move(verso.normalized(), maxf(move_speed * 2.4, 1.8), delta, 1.0)
		_avvia_anim("walk", 1.1, anim_crossfade)
		_aggiorna_sguardo_animazione()
		return
	if _state == "idle" or _state == "graze":
		_speed = move_toward(_speed, 0.0, acceleration * delta * 2.2)
		_state_timer -= delta
		if _state_timer <= 0.0:
			_scegli_attivita()
		_avvia_anim(_state if _anim != null and _anim.has_animation(_state) else "idle", 1.0, anim_crossfade)
	elif _state == "walk":
		_state_timer -= delta
		var verso_t := _wander_target - global_position
		verso_t.y = 0.0
		if verso_t.length() < 0.22 or _state_timer <= 0.0:
			_state = "idle"
			_state_timer = _rng.randf_range(1.0, 2.6)
		else:
			_steer_and_move(verso_t.normalized(), move_speed, delta, 1.0)
			var vel_anim := clampf(_speed / maxf(move_speed, 0.15) * 0.95, 0.5, 1.5)
			_avvia_anim("walk", vel_anim, anim_crossfade)
	else:
		_state = "idle"
		_state_timer = _rng.randf_range(0.8, 1.8)
	_avanza_lentamente(delta)
	_aggiorna_sguardo_animazione()


func _tocca_giocatore() -> void:
	_tocco_cd = cooldown_tocco
	_tempo_inseguimento = 0.0
	_tocchi_count += 1
	_speed = 0.0
	_avvia_anim("idle", 1.0, anim_crossfade)
	if Ui != null and Ui.has_method("danneggia_energia"):
		Ui.call("danneggia_energia", danno_energia)
		Ui.show_toast("Il cinghiale ti ha urtato: Energia -%d%%. Usa Torcia accesa (F) o Bastone per allontanarlo." % int(danno_energia))
	if Quests != null and Quests.has_method("report_struggle"):
		Quests.report_struggle("cinghiale")
	if AudioManager != null:
		AudioManager.play_sfx_3d("animal_cinghiale", global_position, "Animals", 2, 0.1, -1.0)


func get_tocchi_count() -> int:
	return _tocchi_count


func _avvia_anim(nome: String, velocita: float = 1.0, blend: float = -1.0) -> void:
	if _anim == null:
		return
	var scelta := nome
	if not _anim.has_animation(scelta):
		if _anim.has_animation("walk") and (scelta == "trot" or scelta == "run"):
			scelta = "walk"
		elif _anim.has_animation("idle"):
			scelta = "idle"
		else:
			return
	if _anim_state != scelta:
		_anim.play(scelta, blend)
		_anim_state = scelta
	_anim.speed_scale = clampf(velocita, 0.35, 1.8)


func _aggiorna_sguardo_animazione() -> void:
	# piccola oscillazione del passo per movimenti non rigidi del segnaposto
	if _anim == null and _visual != null and _speed > 0.05:
		_visual.rotation.z = sin(_t * 8.0 + _phase) * 0.02


func get_anim_state() -> String:
	return _anim_state


func get_speed() -> float:
	return _speed


func get_home() -> Vector3:
	return _home
