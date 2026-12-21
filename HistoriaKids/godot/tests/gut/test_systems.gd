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


func test_salvataggio_progressione() -> void:
	GameState.award_once("test.scoperta", 50)
	GameState.add_tool("torcia")
	GameState.complete_puzzle("p_save", 200)
	GameState.discover_content("content.acqua_nuragica")
	assert_true(GameState.save_game(), "scrittura salvataggio")
	GameState.new_game("luca")
	assert_eq(GameState.xp, 0, "new_game non azzera XP")
	assert_true(GameState.load_game(), "lettura salvataggio")
	assert_eq(GameState.xp, 250, "XP non ripristinati")
	assert_true(GameState.has_tool("torcia"), "strumento non ripristinato")
	assert_true(GameState.is_puzzle_solved("p_save"), "puzzle non ripristinato")
	assert_true("content.acqua_nuragica" in GameState.discovered, "scoperta non ripristinata")
