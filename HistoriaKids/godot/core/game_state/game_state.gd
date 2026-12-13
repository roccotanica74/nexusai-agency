extends Node

## Stato globale del gioco: personaggio, area, progressi, impostazioni.

signal collection_changed
signal content_heard
signal character_changed

const SAVE_VERSION := 1

var selected_character: String = "luca"
var current_area: String = "village"
var last_checkpoint: String = "start"
var collected: Array = []
var heard: Array = []
var settings: Dictionary = {"music": 0.8, "sfx": 0.8, "touch_controls": true}

const TOTAL_BY_AREA := {"village": 8, "monuments": 8, "coast": 8}


func reset_progress() -> void:
	selected_character = "luca"
	current_area = "village"
	last_checkpoint = "start"
	collected = []
	heard = []
	settings = {"music": 0.8, "sfx": 0.8, "touch_controls": true}
	collection_changed.emit()


func set_character(id: String) -> void:
	selected_character = id
	character_changed.emit()


func collect(item_id: String) -> bool:
	if item_id in collected:
		return false
	collected.append(item_id)
	collection_changed.emit()
	return true


func is_collected(item_id: String) -> bool:
	return item_id in collected


func mark_heard(content_id: String) -> void:
	if content_id in heard:
		return
	heard.append(content_id)
	content_heard.emit()


func has_heard(content_id: String) -> bool:
	return content_id in heard


func collected_count(area_id: String = "") -> int:
	if area_id == "":
		return collected.size()
	var n := 0
	for id in collected:
		if id.begins_with(area_id + "."):
			n += 1
	return n


func save_game() -> bool:
	var data := {
		"version": SAVE_VERSION,
		"character": selected_character,
		"area": current_area,
		"checkpoint": last_checkpoint,
		"collected": collected,
		"heard": heard,
		"settings": settings,
	}
	return SaveSystem.write(data)


func load_game() -> bool:
	var data := SaveSystem.read()
	if data.is_empty():
		return false
	selected_character = str(data.get("character", "luca"))
	current_area = str(data.get("area", "village"))
	last_checkpoint = str(data.get("checkpoint", "start"))
	var c = data.get("collected", [])
	collected = []
	if typeof(c) == TYPE_ARRAY:
		for v in c:
			collected.append(str(v))
	var h = data.get("heard", [])
	heard = []
	if typeof(h) == TYPE_ARRAY:
		for v in h:
			heard.append(str(v))
	var s = data.get("settings", {})
	if typeof(s) == TYPE_DICTIONARY:
		settings = s
	collection_changed.emit()
	character_changed.emit()
	return true


func has_save() -> bool:
	return SaveSystem.exists()

func new_game(char_id: String) -> void:
	selected_character = char_id
	current_area = "village"
	last_checkpoint = "start"
	collected = []
	heard = []
	collection_changed.emit()
	character_changed.emit()