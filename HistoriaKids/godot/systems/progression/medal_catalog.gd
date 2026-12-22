class_name MedalCatalog
extends RefCounted

## Medaglie della progressione locale: si sbloccano una sola volta in base
## allo stato di GameState. Le condizioni sono semplici e verificabili.

const MEDALS := {
	"primo_enigma": {"name": "Primo enigma", "description": "Hai risolto il primo enigma ambientale."},
	"arciere": {"name": "Occhio dell'arciere", "description": "Hai colpito il bersaglio con l'arco."},
	"esploratore": {"name": "Esploratore", "description": "Hai raggiunto l'obiettivo del Playground."},
	"collezionista": {"name": "Collezionista", "description": "Hai raccolto 3 reperti."},
	"aiutante_villaggio": {"name": "Aiutante del villaggio", "description": "Hai completato 3 missioni."},
	"capitolo_1": {"name": "Capitolo 1", "description": "Hai completato il primo capitolo."},
	"custode_sorgente": {"name": "Custode della sorgente", "description": "Hai riportato l'acqua della sorgente al villaggio."},
}


static func total() -> int:
	return MEDALS.size()


static func get_medal(id: String) -> Dictionary:
	return MEDALS.get(id, {})


static func evaluate() -> void:
	if GameState == null:
		return
	if not GameState.completed_puzzles.is_empty():
		_tenta("primo_enigma")
	if "bersaglio.colpito" in GameState.awarded:
		_tenta("arciere")
	if "playground.obiettivo" in GameState.awarded or "playground.sorgente" in GameState.awarded or GameState.is_quest_completed("prova_capotribu"):
		_tenta("esploratore")
	if GameState.collected.size() >= 3:
		_tenta("collezionista")
	if GameState.completed_quests.size() >= 3:
		_tenta("aiutante_villaggio")
	if "capitolo_1" in GameState.chapters:
		_tenta("capitolo_1")
	if GameState.is_quest_completed("prova_capotribu"):
		_tenta("custode_sorgente")


static func _tenta(id: String) -> void:
	if id in GameState.medals:
		return
	if GameState.unlock_medal(id):
		AudioManager.play_sfx("medal", -2.0)
		if Ui != null:
			var info: Dictionary = get_medal(id)
			Ui.show_toast("Medaglia sbloccata: " + str(info.get("name", id)))
