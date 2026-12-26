extends Node3D

## Fauna del villaggio:
## - 6 pecore sparse nel villaggio, visibili di giorno e nascoste di notte;
## - di notte arrivano 15 cinghiali (aggressivi come da regola: toccano il
##   giocatore togliendo il 5% di energia, torcia accesa o bastone li allontanano)
##   sparsi lungo tutto il perimetro del gioco; di giorno non ci sono.

const ANIMALE_PECORA := preload("res://assets/models/animali/ANI001_sheep.glb")
const ANIMALE_CINGHIALE := preload("res://assets/models/animali/ANI003_boar.glb")

## Posizioni sparse nel villaggio (x, z).
const PECORE_POS := [
	Vector2(16.0, 2.0), Vector2(-17.0, -3.0), Vector2(22.0, 20.0),
	Vector2(-23.0, 20.0), Vector2(4.0, 33.0), Vector2(14.0, -8.0),
]
## 15 cinghiali sul perimetro del gioco: ognuno ha il proprio percorso ad
## anello (ellisse attorno al villaggio, all'interno del fiume ad anello) che
## percorre di continuo; corsie, fase e verso sono diversi per ogni cinghiale.
const CINGHIALI_NOTTE := 15
const PERIM_X := 116.0
const PERIM_Z := 124.0
const PERCORSO_PUNTI := 120

var village: Node = null
var _pecore: Array = []
var _cinghiali: Array = []
var _ciclo: Node = null
var _ultimo_stato_notte := -1


func _ready() -> void:
	_crea_pecore()
	_crea_cinghiali_notte()
	# stato iniziale di giorno: pecore visibili, cinghiali nascosti
	_applica_stato(false)


func _crea_pecore() -> void:
	for i in range(PECORE_POS.size()):
		var p: Vector2 = PECORE_POS[i]
		var pos := Vector3(p.x, 0.02, p.y)
		if village != null and village.has_method("_occupa"):
			village.call("_occupa", Vector3(p.x, 0.0, p.y), 2.6)
		var pecora := AnimalActor.new()
		pecora.name = "PecoraVillaggio%d" % (i + 1)
		pecora.animal_id = "pecora"
		pecora.model_scene = ANIMALE_PECORA
		pecora.position = pos
		pecora.rotation.y = fposmod(float(i) * 1.23, TAU)
		pecora.wander_radius = 2.2 + 0.15 * float(i % 3)
		pecora.move_speed = 0.42 + 0.04 * float(i % 3)
		pecora.graze_probability = 0.68
		pecora.stay_on_path = false
		pecora.terrain_node = null
		pecora.flee_radius = 3.6
		pecora.look_distance = 10.5
		pecora.skittish = 0.85
		pecora.flee_time_min = 0.9
		pecora.flee_time_max = 1.5
		pecora.run_speed = 2.5
		pecora.use_yard = true
		pecora.yard_center = Vector3(p.x, 0.0, p.y)
		pecora.yard_front = Vector3(0.0, 0.0, 1.0)
		pecora.yard_half_lat = 3.4
		pecora.yard_min_front = -3.0
		pecora.yard_max_front = 3.0
		add_child(pecora)
		_pecore.append(pecora)


func _crea_cinghiali_notte() -> void:
	# In Prestazioni Web bastano 5 cinghiali notturni, 3 in Ultra-compatibile.
	var quanti := CINGHIALI_NOTTE
	if OS.has_feature("web") and GameState.web_performance_attiva():
		quanti = 3 if GameState.es_ultra_compatibile() else 5
	for i in range(quanti):
		# ogni cinghiale ha il suo percorso: corsia, fase e verso distinti
		var rx := PERIM_X - 3.0 + 1.7 * float(i % 5)
		var rz := PERIM_Z - 3.0 + 1.9 * float(i % 4)
		var fase := TAU * float(i) / float(quanti)
		var verso := 1.0 if i % 2 == 0 else -1.0
		var percorso: Array = []
		for k in range(PERCORSO_PUNTI):
			var ang := fase + verso * TAU * float(k) / float(PERCORSO_PUNTI)
			var wob := 1.0 + 0.022 * sin(3.0 * ang + float(i) * 0.7)
			percorso.append(Vector2(cos(ang) * rx * wob, sin(ang) * rz * wob))
		var p0: Vector2 = percorso[0]
		var cinghiale := AnimalActor.new()
		cinghiale.name = "CinghialeNotte%d" % (i + 1)
		cinghiale.animal_id = "cinghiale"
		cinghiale.model_scene = ANIMALE_CINGHIALE
		cinghiale.position = Vector3(p0.x, 0.03, p0.y)
		cinghiale.rotation.y = fase + (PI * 0.5 if verso > 0.0 else -PI * 0.5)
		cinghiale.wander_radius = 2.0
		cinghiale.move_speed = 0.7
		cinghiale.graze_probability = 0.0
		cinghiale.stay_on_path = false
		cinghiale.terrain_node = null
		cinghiale.path_points = percorso
		cinghiale.loop_percorso = true
		cinghiale.velocita_percorso = 1.15 + 0.07 * float(i % 4)
		cinghiale.aggressivo = true
		cinghiale.danno_energia = 5.0
		cinghiale.cooldown_tocco = 10.0
		cinghiale.raggio_vista = 14.0
		cinghiale.distanza_tocco = 1.3
		cinghiale.velocita_attacco = 2.9
		cinghiale.distanza_fuga_protetta = 11.0
		cinghiale.run_speed = 3.0
		add_child(cinghiale)
		_cinghiali.append(cinghiale)


func _attiva_animale(n: Node3D, attivo: bool) -> void:
	if n == null or not is_instance_valid(n):
		return
	n.visible = attivo
	n.set_physics_process(attivo)
	n.set_process(attivo)
	var audio := n.get_node_or_null("AudioAnimale") as Node
	if audio != null:
		audio.set_process(attivo)


func _applica_stato(notte: bool) -> void:
	# Di notte le pecore non si vedono piu'; arrivano i 15 cinghiali.
	for p in _pecore:
		_attiva_animale(p as Node3D, not notte)
	for c in _cinghiali:
		_attiva_animale(c as Node3D, notte)


func _process(_delta: float) -> void:
	if _ciclo == null or not is_instance_valid(_ciclo):
		_ciclo = get_tree().root.find_child("CicloGiornoNotte", true, false)
	var notte := false
	if _ciclo != null and _ciclo.has_method("e_notte"):
		notte = bool(_ciclo.call("e_notte"))
	var stato := 1 if notte else 0
	if stato != _ultimo_stato_notte:
		_ultimo_stato_notte = stato
		_applica_stato(notte)


func get_pecore() -> Array:
	return _pecore


func get_cinghiali() -> Array:
	return _cinghiali
