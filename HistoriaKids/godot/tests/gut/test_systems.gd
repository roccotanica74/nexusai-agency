extends GutTest

## Test Gut dei sistemi modulari Fase 2-3.

func before_each() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	InputActions.ensure()


func test_input_actions_registrate() -> void:
	for azione in InputActions.action_names():
		assert_true(InputMap.has_action(str(azione)), "azione InputMap mancante: " + str(azione))
	assert_true(InputMap.action_get_events("jump").size() >= 1, "salto senza eventi")
	assert_true(InputMap.action_get_events("interact").size() >= 1, "interazione senza eventi")


func test_progressione_punti_e_livelli() -> void:
	assert_eq(ProgressionRules.points_for("monumento"), 100)
	assert_eq(ProgressionRules.points_for("reperto"), 50)
	assert_eq(ProgressionRules.points_for("enigma"), 200)
	assert_eq(ProgressionRules.points_for("secondaria"), 250)
	assert_eq(ProgressionRules.points_for("principale"), 500)
	assert_eq(ProgressionRules.points_for("capitolo"), 1000)
	assert_eq(ProgressionRules.level_for_xp(0), 1)
	assert_eq(ProgressionRules.level_for_xp(499), 1)
	assert_eq(ProgressionRules.level_for_xp(500), 2)


func test_premi_una_sola_volta() -> void:
	assert_true(GameState.award_once("test.enigma", 200), "prima ricompensa")
	assert_false(GameState.award_once("test.enigma", 200), "ricompensa duplicata")
	assert_eq(GameState.xp, 200, "XP duplicati")
	assert_eq(GameState.score, 200, "punteggio duplicato")


func test_strumenti_e_puzzle() -> void:
	assert_true(GameState.add_tool("torcia"), "aggiunta torcia")
	assert_false(GameState.add_tool("torcia"), "torcia duplicata")
	assert_true(GameState.has_tool("torcia"), "torcia assente")
	assert_true(GameState.complete_puzzle("p1", 200), "primo completamento puzzle")
	assert_false(GameState.complete_puzzle("p1", 200), "puzzle duplicato")
	assert_true(GameState.is_puzzle_solved("p1"), "puzzle non salvato")
	assert_eq(GameState.xp, 200, "XP puzzle")
	assert_true(GameState.revoke_puzzle("p1", 200), "revoca puzzle")
	assert_false(GameState.is_puzzle_solved("p1"), "puzzle ancora risolto")
	assert_eq(GameState.xp, 0, "XP non revocati")


func test_dati_oggetti_dichiarativi() -> void:
	var tronco: InteractiveObjectData = load("res://resources/props/tronco.tres") as InteractiveObjectData
	assert_not_null(tronco, "risorsa tronco mancante")
	if tronco != null:
		assert_eq(tronco.material_type, "legno")
		assert_true(tronco.pushable)
		assert_true(tronco.pullable)
		assert_true(tronco.floating)
		assert_true(tronco.flammable)
		assert_false(tronco.carryable)
	var pietra: InteractiveObjectData = load("res://resources/props/pietra.tres") as InteractiveObjectData
	assert_not_null(pietra, "risorsa pietra mancante")
	if pietra != null:
		assert_true(pietra.carryable)
		assert_gt(pietra.weight, 0.0)


func test_catalogo_strumenti_con_icone_e_modelli() -> void:
	assert_eq(ToolCatalog.ids().size(), 9, "strumenti attesi: 9")
	for id_v in ToolCatalog.ids():
		var id := str(id_v)
		var info: Dictionary = ToolCatalog.get_tool(id)
		assert_ne(str(info.get("name", "")), "", "nome mancante: " + id)
		assert_true(ResourceLoader.exists(ToolCatalog.icon_path(id)), "icona mancante: " + id)
		assert_true(ResourceLoader.exists(ToolCatalog.model_path(id)), "modello mancante: " + id)
	for id_v in ToolCatalog.ids():
		var id := str(id_v)
		assert_true(bool(ToolCatalog.get_tool(id).get("implemented", false)), "strumento non operativo: " + id)


func test_missione_prova_capotribu() -> void:
	GameState.new_game("luca")
	assert_true(Quests.can_accept("prova_capotribu"), "missione non accettabile")
	assert_true(Quests.accept("prova_capotribu"), "accettazione fallita")
	assert_true(Quests.is_active("prova_capotribu"), "missione non attiva")
	assert_false(Quests.accept("prova_capotribu"), "doppia accettazione")
	Quests.notify_event("checkpoint", "playground_sponda_nord")
	Quests.notify_event("light", "braciere_grotta")
	Quests.notify_event("inspect", "pg.stele")
	Quests.notify_event("solve_puzzle", "playground_pressione")
	assert_true(Quests.is_active("prova_capotribu"), "missione completata troppo presto")
	Quests.notify_event("goal", "playground_obiettivo")
	assert_true(GameState.is_quest_completed("prova_capotribu"), "missione non completata")
	assert_false(Quests.is_active("prova_capotribu"), "missione ancora attiva")
	assert_eq(Quests.get_progress("prova_capotribu", "raggiungi_obiettivo"), 1)
	assert_eq(GameState.xp, 1500, "ricompensa XP missione+capitolo errata")
	assert_true("content.acqua_nuragica" in GameState.discovered, "contenuto missione non sbloccato")
	assert_true("capitolo_1" in GameState.chapters, "capitolo non sbloccato")
	assert_true("capitolo_1" in GameState.medals, "medaglia capitolo non sbloccata")
	assert_true("esploratore" in GameState.medals, "medaglia esploratore non sbloccata")
	assert_false(Quests.accept("prova_capotribu"), "missione completata riaccettata")


func test_missioni_secondarie_logica() -> void:
	GameState.new_game("luca")
	for qid in ["pastore_recinto", "contadino_raccolto", "artigiana_forno", "arciere_bersaglio", "tessitrice_fuso", "sacerdotessa_offerta"]:
		assert_not_null(Quests.get_quest(qid), "missione mancante: " + qid)
		assert_true(Quests.accept(qid), "accettazione fallita: " + qid)
	assert_eq(GameState.active_quests.size(), 6, "missioni secondarie attive")
	Quests.notify_event("repair", "staccionata")
	Quests.notify_event("meet_animal", "pecora")
	assert_true(GameState.is_quest_completed("pastore_recinto"), "quest pastore non completata")
	Quests.notify_event("gather", "grano")
	assert_true(Quests.is_active("contadino_raccolto"), "quest contadino completata troppo presto")
	Quests.notify_event("gather", "grano")
	assert_true(GameState.is_quest_completed("contadino_raccolto"), "quest contadino non completata")
	for i in 3:
		Quests.notify_event("gather", "legna")
	assert_true(GameState.is_quest_completed("artigiana_forno"), "quest artigiana non completata")
	Quests.notify_event("target", "bersaglio")
	assert_true(Quests.is_active("arciere_bersaglio"), "quest arciere completata con 1 colpo")
	Quests.notify_event("target", "bersaglio")
	assert_true(GameState.is_quest_completed("arciere_bersaglio"), "quest arciere non completata")
	Quests.notify_event("inspect", "pg.fuso")
	assert_true(GameState.is_quest_completed("tessitrice_fuso"), "quest tessitrice non completata")
	Quests.notify_event("inspect", "pg.ciotola")
	assert_true(GameState.is_quest_completed("sacerdotessa_offerta"), "quest sacerdotessa non completata")
	assert_eq(GameState.xp, 250 * 6, "XP missioni secondarie errate")
	assert_true("aiutante_villaggio" in GameState.medals, "medaglia aiutante non sbloccata")
	assert_true("primo_enigma" not in GameState.medals, "medaglia enigma non dovuta")
	# enigma sblocca medaglia
	GameState.complete_puzzle("p_test", 200)
	assert_true("primo_enigma" in GameState.medals, "medaglia enigma non sbloccata")


func test_risorse_medaglie_capitoli_e_enciclopedia() -> void:
	GameState.new_game("luca")
	assert_false(GameState.is_content_unlocked("content.acqua_nuragica"), "contenuto nuovo gia' sbloccato")
	assert_true(GameState.is_content_unlocked("content.nuraghe"), "contenuto base non sbloccato")
	assert_eq(GameState.add_resource("legna", 2), 2)
	assert_eq(GameState.add_resource("legna", 1), 3)
	assert_eq(GameState.get_resource("legna"), 3)
	assert_true(GameState.unlock_chapter("capitolo_1", 1000), "capitolo non sbloccato")
	assert_eq(GameState.xp, 1000, "XP capitolo errato")
	assert_true("capitolo_1" in GameState.chapters, "capitolo non registrato")
	GameState.discover_content("content.acqua_nuragica")
	assert_true(GameState.is_content_unlocked("content.acqua_nuragica"), "contenuto non sbloccato dopo scoperta")
	assert_true(GameState.save_game(), "salvataggio")
	GameState.new_game("luca")
	assert_true(GameState.load_game(), "caricamento")
	assert_eq(GameState.get_resource("legna"), 3, "risorse non ripristinate")
	assert_true("capitolo_1" in GameState.chapters, "capitolo non ripristinato")
	assert_true("capitolo_1" in GameState.medals, "medaglia capitolo non ripristinata")
	assert_true(GameState.is_content_unlocked("content.acqua_nuragica"), "contenuto non ripristinato")


func test_salvataggio_progressione() -> void:
	GameState.award_once("test.scoperta", 50)
	GameState.add_tool("torcia")
	GameState.complete_puzzle("p_save", 200)
	GameState.discover_content("content.acqua_nuragica")
	Quests.accept("prova_capotribu")
	Quests.notify_event("light", "braciere_grotta")
	assert_true(GameState.save_game(), "scrittura salvataggio")
	GameState.new_game("luca")
	assert_eq(GameState.xp, 0, "new_game non azzera XP")
	assert_true(GameState.load_game(), "lettura salvataggio")
	assert_eq(GameState.xp, 250, "XP non ripristinati")
	assert_true(GameState.has_tool("torcia"), "strumento non ripristinato")
	assert_true(GameState.is_puzzle_solved("p_save"), "puzzle non ripristinato")
	assert_true("content.acqua_nuragica" in GameState.discovered, "scoperta non ripristinata")
	assert_true(Quests.is_active("prova_capotribu"), "missione attiva non ripristinata")
	assert_eq(Quests.get_progress("prova_capotribu", "accendi_braciere"), 1, "progresso missione non ripristinato")
