class_name MedalCatalog
extends RefCounted

## Distintivi del gioco: uno speciale per ogni missione completata (vedi
## BADGE_BY_QUEST) piu' i distintivi storici di progresso. Si sbloccano una
## sola volta in base allo stato di GameState. Non danno monete: sono la prova
## permanente dell'impresa compiuta.

const MEDALS := {
	# --- distintivi speciali / storici
	"primo_enigma": {"name": "Primo enigma", "description": "Hai risolto il primo enigma ambientale.", "area": "speciale"},
	"esploratore": {"name": "Esploratore", "description": "Hai raggiunto l'obiettivo del Playground.", "area": "speciale"},
	"collezionista": {"name": "Collezionista", "description": "Hai raccolto 3 reperti.", "area": "speciale"},
	"aiutante_villaggio": {"name": "Aiutante del villaggio", "description": "Hai completato 3 missioni.", "area": "speciale"},
	"capitolo_1": {"name": "Capitolo 1", "description": "Hai completato il primo capitolo.", "area": "speciale"},
	"custode_sorgente": {"name": "Custode della sorgente", "description": "Hai riportato l'acqua del Pozzo Sacro Cristina al villaggio.", "area": "gallura"},
	"arciere": {"name": "Occhio dell'arciere", "description": "Hai colpito il bersaglio con l'arco.", "area": "gallura"},

	# --- Gallura (missioni storiche + nuova festa sulla spiaggia)
	"badge_pastore_recinto": {"name": "Pastore del recinto", "description": "Hai riparato il recinto e fatto amicizia con le pecore.", "area": "gallura"},
	"badge_raccolto": {"name": "Il raccolto", "description": "Hai raccolto il grano per il contadino.", "area": "gallura"},
	"badge_legna_forno": {"name": "Legna per il forno", "description": "Hai preparato la legna per il forno dell'artigiana.", "area": "gallura"},
	"badge_tessitrice_fuso": {"name": "Lana e fuso", "description": "Hai osservato il fuso con il gomitolo della tessitrice.", "area": "gallura"},
	"badge_sacerdotessa_offerta": {"name": "L'offerta al santuario", "description": "Hai conosciuto la ciotola e il bronzetto delle offerte.", "area": "gallura"},
	"badge_voce_spiaggia": {"name": "Voce della spiaggia", "description": "Hai preparato la festa del tramonto sulla spiaggia con il Suonatore.", "area": "gallura"},

	# --- Torres
	"badge_pane_cortesia": {"name": "Pane e cortesia", "description": "Hai portato il pane al contadino di Torres.", "area": "torres"},
	"badge_amico_gregge": {"name": "Amico del gregge", "description": "Hai sfamato le pecore del recinto di Torres.", "area": "torres"},
	"badge_memoria_domus": {"name": "Memoria delle domus", "description": "Hai osservato le spirali e la stele delle domus di Torres.", "area": "torres"},
	"badge_guardiano_fuochi": {"name": "Guardiano dei fuochi", "description": "Hai riacceso i fuochi di Torres e il braciere della capanna.", "area": "torres"},
	"badge_veglia_terrazza": {"name": "Veglia di Torres", "description": "Hai acceso il braciere sulla terrazza del Nuraghe di Torres.", "area": "torres"},

	# --- Arborea
	"badge_lana_fuso": {"name": "Lana e fuso", "description": "Hai ritrovato il fuso con il gomitolo della Tessitrice di Arborea.", "area": "arborea"},
	"badge_recinto_sicuro": {"name": "Recinto sicuro", "description": "Hai riparato la staccionata del recinto di Arborea.", "area": "arborea"},
	"badge_banchetto_pronto": {"name": "Banchetto pronto", "description": "Hai preparato il pranzo per i pastori di Arborea.", "area": "arborea"},
	"badge_due_cime": {"name": "Due cime", "description": "Hai raggiunto le vette delle due montagne di Arborea.", "area": "arborea"},
	"badge_custode_domus": {"name": "Custode delle domus", "description": "Hai visitato le 4 domus della montagna Ovest di Arborea.", "area": "arborea"},

	# --- Calari
	"badge_panettiere": {"name": "Panettiere del villaggio", "description": "Hai raccolto il grano per il pane di Calari.", "area": "calari"},
	"badge_acqua_gregge": {"name": "Acqua per il gregge", "description": "Hai portato l'acqua alla Fonte Sud per le pecore di Calari.", "area": "calari"},
	"badge_amico_cinghiale": {"name": "Amico del cinghiale", "description": "Hai calmato il cinghiale con il pane e osservato la stele della Domus delle Fate.", "area": "calari"},
	"badge_fuoco_losa": {"name": "Portatore del fuoco del Nuraghe Trilobato", "description": "Hai portato il fuoco del Nuraghe Trilobato al braciere del Capotribu di Calari.", "area": "calari"},
	"badge_custode_pozzo": {"name": "Custode del pozzo", "description": "Hai riempito il Vaso con l'acqua sacra del Pozzo Sacro Cristina.", "area": "calari"},
}

## Missione completata -> distintivo da sbloccare.
const BADGE_BY_QUEST := {
	"prova_capotribu": "custode_sorgente",
	"pastore_recinto": "badge_pastore_recinto",
	"contadino_raccolto": "badge_raccolto",
	"artigiana_forno": "badge_legna_forno",
	"arciere_bersaglio": "arciere",
	"tessitrice_fuso": "badge_tessitrice_fuso",
	"sacerdotessa_offerta": "badge_sacerdotessa_offerta",
	"gallura_festa_spiaggia": "badge_voce_spiaggia",
	"torres_pane_cortesia": "badge_pane_cortesia",
	"torres_gregge_recinto": "badge_amico_gregge",
	"torres_domus_sentiero": "badge_memoria_domus",
	"torres_fuochi": "badge_guardiano_fuochi",
	"torres_veglia_terrazza": "badge_veglia_terrazza",
	"arborea_lana_fuso": "badge_lana_fuso",
	"arborea_recinto": "badge_recinto_sicuro",
	"arborea_tavola_pastori": "badge_banchetto_pronto",
	"arborea_due_cime": "badge_due_cime",
	"arborea_via_domus": "badge_custode_domus",
	"calari_raccolto_pane": "badge_panettiere",
	"calari_acqua_gregge": "badge_acqua_gregge",
	"calari_pane_guardiano": "badge_amico_cinghiale",
	"calari_fuoco_losa": "badge_fuoco_losa",
	"calari_pozzo_santa_cristina": "badge_custode_pozzo",
}


static func total() -> int:
	return MEDALS.size()


static func get_medal(id: String) -> Dictionary:
	return MEDALS.get(id, {})


static func badge_for_quest(quest_id: String) -> String:
	return str(BADGE_BY_QUEST.get(quest_id, ""))


static func medals_for_area(area_id: String) -> Array:
	var out: Array = []
	for id in MEDALS.keys():
		var info: Dictionary = MEDALS[id]
		if str(info.get("area", "")) == area_id:
			out.append(id)
	return out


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
	# Un distintivo per ogni missione completata.
	for qid_v in GameState.completed_quests:
		var bid := badge_for_quest(str(qid_v))
		if bid != "":
			_tenta(bid)


static func _tenta(id: String) -> void:
	if id in GameState.medals:
		return
	if GameState.unlock_medal(id):
		AudioManager.play_sfx("medal", -2.0)
		if Ui != null:
			var info: Dictionary = get_medal(id)
			Ui.show_toast("Distintivo sbloccato: " + str(info.get("name", id)))
