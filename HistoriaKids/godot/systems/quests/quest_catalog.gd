class_name QuestCatalog
extends RefCounted

## Catalogo delle missioni disponibili (risorse .tres).

const ALL := [
	preload("res://resources/quests/prova_capotribu.tres"),
	preload("res://resources/quests/pastore_recinto.tres"),
	preload("res://resources/quests/contadino_raccolto.tres"),
	preload("res://resources/quests/artigiana_forno.tres"),
	preload("res://resources/quests/arciere_bersaglio.tres"),
	preload("res://resources/quests/tessitrice_fuso.tres"),
	preload("res://resources/quests/sacerdotessa_offerta.tres"),
]


static func get_quest(id: String) -> QuestData:
	for q in ALL:
		var qd := q as QuestData
		if qd != null and qd.id == id:
			return qd
	var nuova := MissioniAree.get_quest(id)
	if nuova != null:
		return nuova
	return null


static func ids() -> Array:
	var out: Array = []
	for q in ALL:
		var qd := q as QuestData
		if qd != null:
			out.append(qd.id)
	return out
