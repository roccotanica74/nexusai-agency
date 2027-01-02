class_name AudioZoneDirector
extends Node

## Regia audio del mondo: in base all'area (Giudicato) e alla posizione del
## giocatore sceglie zona musicale e ambiente naturale, aggiornando
## AudioManager. Le transizioni sono gestite dal crossfade di MusicManager e
## AmbienceManager. Gli interni (pozzo, domus, nuraghe, grotta) sono gestiti
## dal player con AudioManager.set_interno().

var area: String = "gallura"
var intervallo: float = 0.35
var _timer: float = 0.0


func _ready() -> void:
	add_to_group("audio_zone_director")


func _physics_process(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = intervallo
	if not is_inside_tree():
		return
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl == null:
		return
	aggiorna(pl.global_position)


func aggiorna(pos: Vector3) -> void:
	if area == "" or area == "menu":
		return
	var zona := AudioZoneDirector.zona_per_posizione(area, pos)
	var amb := AudioZoneDirector.ambiente_per_zona(area, zona)
	AudioManager.set_area(area)
	AudioManager.set_zone(zona)
	AudioManager.set_ambience(amb)


static func _dist2(pos: Vector3, cx: float, cz: float) -> float:
	return Vector2(pos.x - cx, pos.z - cz).length()


static func _vicino_a_uno(pos: Vector3, centri: Array, raggio: float) -> bool:
	for c_v in centri:
		var c: Vector2 = c_v as Vector2
		if Vector2(pos.x - c.x, pos.z - c.y).length() < raggio:
			return true
	return false


static func zona_per_posizione(id_area: String, pos: Vector3) -> String:
	match id_area:
		"gallura":
			# Spiaggia a sud, Monte Pulchiana a est, monumenti isolati, villaggio
			# attorno alla piazza e bosco/foresta nel resto del territorio.
			if pos.z < -155.0:
				return "spiaggia"
			if _dist2(pos, 245.0, 130.0) < 108.0:
				return "montagna"
			if _vicino_a_uno(pos, [
				Vector2(-62.4, 10.4), Vector2(70.2, 65.0), Vector2(62.0, -62.0),
				Vector2(86.0, -78.0), Vector2(-52.0, -54.0), Vector2(42.0, -84.0),
			], 24.0):
				return "nuraghe"
			if _dist2(pos, 0.0, 0.0) < 58.0 and pos.z > -52.0:
				return "villaggio"
			return "foresta"
		"torres":
			if _vicino_a_uno(pos, [
				Vector2(-340.0, -150.0), Vector2(-455.0, -100.0), Vector2(-145.0, -50.0),
			], 26.0):
				return "nuraghe"
			if _dist2(pos, -300.0, 35.0) < 114.0 or pos.y > 3.0:
				return "montagna"
			if _dist2(pos, -245.0, -135.0) < 86.0:
				return "villaggio"
			return "esplorazione"
		"arborea":
			if _vicino_a_uno(pos, [
				Vector2(-335.0, 195.0), Vector2(-385.0, 410.0), Vector2(-190.0, 190.0),
			], 26.0):
				return "nuraghe"
			if pos.y > 3.0 or _dist2(pos, -432.0, 270.0) < 98.0 or _dist2(pos, -160.0, 308.0) < 90.0:
				return "montagna"
			if _dist2(pos, -260.0, 190.0) < 80.0:
				return "villaggio"
			return "foresta"
		"calari":
			if _dist2(pos, -68.0, 400.0) < 28.0:
				return "pozzo"
			if _vicino_a_uno(pos, [
				Vector2(125.0, 257.0), Vector2(345.0, 345.0),
			], 24.0):
				return "nuraghe"
			if pos.y > 30.0 and _dist2(pos, 190.0, 390.0) < 36.0:
				return "nuraghe"
			if _dist2(pos, 190.0, 390.0) < 112.0 or pos.y > 3.0:
				return "montagna"
			if _dist2(pos, 195.0, 252.0) < 82.0 or _dist2(pos, 60.0, 485.0) < 34.0:
				return "villaggio"
			if _dist2(pos, 60.0, 485.0) < 60.0:
				return "foresta"
			return "esplorazione"
		_:
			return "esplorazione"


static func ambiente_per_zona(id_area: String, zona: String) -> String:
	match zona:
		"spiaggia", "costa":
			return "mare"
		"montagna", "nuraghe", "pozzo", "mistero":
			return "vento"
		"villaggio":
			return "villaggio"
		"foresta", "bosco", "esplorazione":
			# Carattere sonoro del Giudicato: Gallura e Arborea bosco,
			# Torres torrente (terra umida e ricca d'acqua), Calari vento caldo.
			match id_area:
				"torres":
					return "torrente"
				"calari":
					return "vento"
				"gallura", "arborea":
					return "bosco"
			return "prato"
		_:
			return "prato"
