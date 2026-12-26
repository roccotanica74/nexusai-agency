extends GutTest

## Test del nucleo (Gut 9.x). Esecuzione:
##   godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/gut -gexit

func before_each() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")


func test_catalogo_popolato() -> void:
	assert_gt(Catalog.total_collectibles(), 0, "nessun collectible nel catalogo")
	assert_gt(Catalog.CONTENT.size(), 2, "contenuti enciclopedia insufficienti")


func test_raccolta_e_doppioni() -> void:
	assert_true(GameState.collect("village.bronzetto"), "prima raccolta deve riuscire")
	assert_false(GameState.collect("village.bronzetto"), "seconda raccolta deve fallire")
	assert_eq(GameState.collected.size(), 1, "nessun duplicato ammesso")


func test_salvataggio_e_ripristino() -> void:
	GameState.new_game("sofia")
	GameState.collect("village.ceramica")
	GameState.mark_heard("content.vita")
	assert_true(GameState.save_game(), "scrittura salvataggio")

	GameState.new_game("luca")
	assert_true(GameState.load_game(), "lettura salvataggio")
	assert_eq(GameState.selected_character, "sofia", "personaggio ripristinato")
	assert_true(GameState.is_collected("village.ceramica"), "reperto ripristinato")
	assert_true(GameState.has_heard("content.vita"), "contenuto ascoltato ripristinato")


func test_contenuti_hanno_testo() -> void:
	for c in Catalog.CONTENT:
		assert_ne(c.title, "", "titolo mancante")
		assert_gt(c.description.length(), 50, "descrizione troppo corta: " + c.title)


func test_collectible_hanno_id_area() -> void:
	for item in Catalog.COLLECTIBLES:
		assert_ne(item.id, "", "id mancante")
		assert_true(item.id.begins_with(item.area_id + "."), "id non coerente con l'area: " + item.id)


func test_qualita_grafica_web_default_e_persistenza() -> void:
	GameState.settings = GameState.DEFAULT_SETTINGS.duplicate(true)
	GameState.web_renderer_software = false
	assert_eq(GameState.get_web_graphics(), "performance", "default con renderer hardware: Prestazioni")
	GameState.web_renderer_software = true
	assert_eq(GameState.get_web_graphics(), "ultra", "default con renderer software: Ultra-compatibile")
	GameState.web_renderer_software = false
	assert_eq(GameState.get_web_graphics(), "performance", "gioco su GPU: default Prestazioni")
	GameState.modo_visita = true
	assert_eq(GameState.get_web_graphics(), "normal", "visita su GPU: default Normale")
	GameState.web_renderer_software = true
	assert_eq(GameState.get_web_graphics(), "ultra", "visita su renderer software: default Ultra")
	GameState.web_renderer_software = false
	GameState.modo_visita = false
	assert_false(GameState.web_performance_attiva(), "fuori dal Web la modalità prestazioni non si attiva")
	GameState.set_web_graphics("normal")
	assert_eq(GameState.get_web_graphics(), "normal", "passaggio a Normale")
	assert_true(GameState.save_game(), "salvataggio qualità grafica")
	GameState.new_game("luca")
	GameState.settings["web_graphics_mode"] = "performance"
	assert_true(GameState.load_game(), "caricamento qualità grafica")
	assert_eq(GameState.get_web_graphics(), "normal", "qualità grafica ripristinata dal salvataggio")
	GameState.set_web_graphics("ultra")
	assert_eq(GameState.get_web_graphics(), "ultra", "passaggio a Ultra-compatibile")
	GameState.set_web_graphics("performance")
	assert_eq(GameState.get_web_graphics(), "performance", "ritorno a Prestazioni")
