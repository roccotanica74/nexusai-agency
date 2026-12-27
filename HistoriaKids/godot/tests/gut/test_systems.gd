extends GutTest

## Test Gut dei sistemi modulari Fase 2-3.

func before_each() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.percorso_strict = false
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
	assert_eq(ToolCatalog.ids().size(), 14, "strumenti e cibi attesi: 14")
	for id_v in ToolCatalog.ids():
		var id := str(id_v)
		var info: Dictionary = ToolCatalog.get_tool(id)
		assert_ne(str(info.get("name", "")), "", "nome mancante: " + id)
		assert_true(ResourceLoader.exists(ToolCatalog.icon_path(id)), "icona mancante: " + id)
		assert_true(ResourceLoader.exists(ToolCatalog.model_path(id)), "modello mancante: " + id)
	var cibi_catalogo := ["pagnotta", "formaggio", "banchetto", "borraccia"]
	for id_v in ToolCatalog.ids():
		var id := str(id_v)
		var impl := bool(ToolCatalog.get_tool(id).get("implemented", false))
		if id in cibi_catalogo:
			assert_false(impl, "cibo senza uso contestuale: " + id)
		else:
			assert_true(impl, "strumento non operativo: " + id)


func test_missione_prova_capotribu() -> void:
	GameState.new_game("luca")
	assert_true(Quests.can_accept("prova_capotribu"), "missione non accettabile")
	assert_true(Quests.accept("prova_capotribu"), "accettazione fallita")
	assert_true(Quests.is_active("prova_capotribu"), "missione non attiva")
	assert_false(Quests.accept("prova_capotribu"), "doppia accettazione")
	assert_eq(Quests.get_main_quest_state(), "ACCEPTED", "stato iniziale errato")
	assert_eq(Quests.get_progress_indicator(), "Progresso: 1/7", "indicatore avanzamento iniziale errato")
	assert_eq(Quests.get_current_hint(), "", "suggerimento mostrato subito")
	Quests.set("_hint_timer", 50.0)
	Quests.call("_process", 0.01)
	assert_ne(Quests.get_current_hint(), "", "suggerimento progressivo assente dopo attesa")
	# consegna rifiutata senza acqua della sorgente
	Quests.notify_event("deliver", "capotribu")
	assert_true(Quests.is_active("prova_capotribu"), "consegna accettata senza requisiti")
	assert_false(Quests.can_deliver_main(), "consegna possibile senza vaso pieno")
	# equipaggiamento
	GameState.add_tool("torcia")
	GameState.add_tool("vaso")
	Quests.notify_event("collect_tool", "torcia")
	Quests.notify_event("collect_tool", "vaso")
	assert_eq(Quests.get_main_quest_state(), "EQUIPMENT_READY", "stato equipaggiamento errato")
	Quests.notify_event("checkpoint", "playground_sponda_nord")
	assert_eq(Quests.get_main_quest_state(), "RIVER_CROSSED", "stato torrente errato")
	Quests.notify_event("enter_cave", "grotta_playground")
	assert_eq(Quests.get_main_quest_state(), "CAVE_REACHED", "stato grotta errato")
	Quests.notify_event("inspect", "pg.stele")
	assert_eq(Quests.get_progress("prova_capotribu", "osserva_stele"), 1, "obiettivo facoltativo stele non registrato")
	assert_eq(Quests.get_main_quest_state(), "CAVE_REACHED", "lo stele non deve far avanzare la storia")
	Quests.notify_event("light", "braciere_grotta")
	assert_eq(Quests.get_main_quest_state(), "BRAZIER_LIT", "stato braciere errato")
	Quests.notify_event("solve_puzzle", "playground_pressione")
	assert_eq(Quests.get_main_quest_state(), "PUZZLE_SOLVED", "stato enigma errato")
	Quests.notify_event("discover", "sorgente")
	assert_eq(Quests.get_main_quest_state(), "SPRING_DISCOVERED", "stato sorgente errato")
	assert_true("content.acqua_nuragica" in GameState.discovered, "contenuto missione non sbloccato")
	assert_eq(GameState.xp, 110, "ricompensa monete scoperta sorgente errata")
	Quests.notify_event("fill_vase", "sorgente")
	assert_eq(Quests.get_main_quest_state(), "WATER_COLLECTED", "stato vaso pieno errato")
	assert_true(Quests.can_deliver_main(), "consegna non disponibile con vaso pieno")
	assert_true(Quests.deliver_main_quest(), "consegna al Capotribu fallita")
	assert_true(GameState.is_quest_completed("prova_capotribu"), "missione non completata")
	assert_false(Quests.is_active("prova_capotribu"), "missione ancora attiva")
	assert_eq(Quests.get_main_quest_state(), "COMPLETED", "stato finale errato")
	assert_eq(Quests.get_progress("prova_capotribu", "consegna_vaso"), 1, "progresso consegna errato")
	assert_eq(GameState.xp, 1710, "ricompensa monete missione+capitolo+sorgente+scheda errata")
	assert_true("capitolo_1" in GameState.chapters, "capitolo non sbloccato")
	assert_true("capitolo_1" in GameState.medals, "medaglia capitolo non sbloccata")
	assert_true("esploratore" in GameState.medals, "medaglia esploratore non sbloccata")
	assert_true("custode_sorgente" in GameState.medals, "distintivo Custode della sorgente non sbloccato")
	assert_false(Quests.accept("prova_capotribu"), "missione completata riaccettata")
	assert_false(Quests.deliver_main_quest(), "seconda consegna non deve riuscire")
	assert_eq(GameState.xp, 1710, "monete duplicate dopo seconda consegna")


func test_missione_1_partenza_e_aiuto_capanna() -> void:
	GameState.new_game("luca")
	assert_eq(Quests.get_main_quest_state(), "NOT_STARTED", "missione non ancora avviata")
	Quests.start_mission_1()
	assert_true(GameState.missione_1_attiva, "flag Missione 1 non attivo")
	assert_eq(Quests.get_main_quest_state(), "FIND_HUT", "stato iniziale Missione 1 errato")
	assert_true(Quests.is_main_active(), "Missione 1 non attiva nel tracker")
	assert_true(Quests.get_current_objective_text().contains("capanna"), "obiettivo iniziale capanna errato")
	assert_eq(Quests.get_progress_indicator(), "Progresso: 0/7", "progresso iniziale errato")
	assert_eq(Quests.get_current_hint(), "", "suggerimento iniziale non deve comparire subito")
	var aiutato := [0]
	var cb_aiuto := func(_id: String) -> void: aiutato[0] += 1
	Quests.mission_help_triggered.connect(cb_aiuto)
	Quests.set("_hint_timer", 20.0)
	Quests.call("_process", 0.1)
	assert_ne(Quests.get_current_hint(), "", "suggerimento dopo 18 s mancante")
	assert_eq(aiutato[0], 0, "aiuto forte non deve scattare prima di 50 s")
	Quests.set("_hint_timer", 51.0)
	Quests.call("_process", 0.1)
	assert_true(Quests.get_current_hint().contains("indicatore"), "suggerimento forte dopo 50 s mancante")
	assert_eq(aiutato[0], 1, "segnale aiuto capanna non emesso dopo 50 s")
	Quests.mission_help_triggered.disconnect(cb_aiuto)
	# salvataggio del flag Missione 1
	assert_true(GameState.save_game(), "salvataggio fallito")
	GameState.new_game("luca")
	assert_false(GameState.missione_1_attiva, "new_game non azzera Missione 1")
	assert_true(GameState.load_game(), "caricamento fallito")
	assert_true(GameState.missione_1_attiva, "flag Missione 1 non ripristinato")
	assert_eq(Quests.get_main_quest_state(), "FIND_HUT", "stato FIND_HUT non ripristinato")


func test_missione_azioni_in_anticipo_e_salvataggio() -> void:
	GameState.new_game("luca")
	# azioni compiute prima di accettare: strumenti gia' presi e checkpoint gia' attivo
	GameState.add_tool("torcia")
	GameState.add_tool("vaso")
	GameState.last_checkpoint = "playground_sponda_nord"
	assert_true(Quests.accept("prova_capotribu"), "accettazione fallita")
	assert_eq(Quests.get_main_quest_state(), "RIVER_CROSSED", "azioni in anticipo non recuperate")
	assert_eq(Quests.get_progress("prova_capotribu", "prendi_torcia"), 1, "torcia in anticipo non registrata")
	assert_eq(Quests.get_progress("prova_capotribu", "supera_torrente"), 1, "torrente in anticipo non registrato")
	Quests.notify_event("enter_cave", "grotta_playground")
	Quests.notify_event("light", "braciere_grotta")
	assert_eq(Quests.get_main_quest_state(), "BRAZIER_LIT", "stato prima del salvataggio errato")
	GameState.vase_state = "FULL"
	GameState.vase_from_spring = true
	assert_true(GameState.save_game(), "salvataggio fallito")
	GameState.new_game("luca")
	assert_true(GameState.load_game(), "caricamento fallito")
	assert_eq(GameState.vase_state, "FULL", "stato vaso non ripristinato")
	assert_true(GameState.vase_from_spring, "provenienza sorgente non ripristinata")
	assert_true(Quests.is_active("prova_capotribu"), "missione attiva non ripristinata")
	assert_eq(Quests.get_main_quest_state(), "BRAZIER_LIT", "stato missione non ripristinato")
	assert_eq(Quests.get_current_objective_text(), "Segui il sentiero fino alla cima e raggiungi il Pozzo di Santa Cristina", "obiettivo corrente non coerente dopo load")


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
	assert_eq(GameState.xp, 150 * 6, "monete missioni secondarie errate")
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
	assert_eq(GameState.xp, 260, "monete non ripristinate (250 + 10 scheda)")
	assert_true(GameState.has_tool("torcia"), "strumento non ripristinato")
	assert_true(GameState.is_puzzle_solved("p_save"), "puzzle non ripristinato")
	assert_true("content.acqua_nuragica" in GameState.discovered, "scoperta non ripristinata")
	assert_true(Quests.is_active("prova_capotribu"), "missione attiva non ripristinata")
	assert_eq(Quests.get_progress("prova_capotribu", "accendi_braciere"), 1, "progresso missione non ripristinato")
