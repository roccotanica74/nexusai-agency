class_name QuestCatalog
extends RefCounted

## Catalogo delle missioni disponibili (risorse .tres).

const ALL := [
	preload("res://resources/quests/prova_capotribu.tres"),
]


static func get_quest(id: String) -> QuestData:
	for q in ALL:
		var qd := q as QuestData
		if qd != null and qd.id == id:
			return qd
	return null


static func ids() -> Array:
	var out: Array = []
	for q in ALL:
		var qd := q as QuestData
		if qd != null:
			out.append(qd.id)
	return out
