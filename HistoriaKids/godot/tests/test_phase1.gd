extends Node

## Test funzionale della Fase 1. Eseguibile con:
##   godot --headless res://tests/test_phase1.tscn

var _fails: Array[String] = []


func _ready() -> void:
	SaveSystem.erase()
	await get_tree().process_frame

	# 1. catalogo
	if Catalog.total_collectibles() < 1:
		_fails.append("catalogo collectible vuoto")
	if Catalog.CONTENT.size() < 3:
		_fails.append("contenuti enciclopedia insufficienti")

	# 2. NPC narrante
	GameState.new_game("luca")
	var npc: Node = (load("res://components/educational_npc/educational_npc.tscn") as PackedScene).instantiate()
	npc.set("data", load("res://resources/npcs/bronzista.tres"))
	add_child(npc)
	await get_tree().process_frame
	npc.interact()
	if not GameState.has_heard("content.bronzetti"):
		_fails.append("NPC: contenuto non registrato come ascoltato")
	var popup_visible: bool = Ui.get("_popup").visible
	if not popup_visible:
		_fails.append("NPC: scheda educativa non mostrata")
	Ui.close_popup()

	# 3. reperto collezionabile
	var item: Node = (load("res://components/collectible/collectible.tscn") as PackedScene).instantiate()
	item.set("data", load("res://resources/collectibles/bronzetto.tres"))
	add_child(item)
	await get_tree().process_frame
	item.interact()
	if not GameState.is_collected("village.bronzetto"):
		_fails.append("collectible: reperto non registrato")
	if GameState.collected.size() != 1:
		_fails.append("collectible: contatore errato (%d)" % GameState.collected.size())
	Ui.close_popup()

	# 4. interazione doppia non deve duplicare
	var item2: Node = (load("res://components/collectible/collectible.tscn") as PackedScene).instantiate()
	item2.set("data", load("res://resources/collectibles/bronzetto.tres"))
	add_child(item2)
	await get_tree().process_frame
	if not GameState.collect("village.bronzetto"):
		pass# atteso: rifiutato
	if GameState.collected.size() != 1:
		_fails.append("collectible: duplicato registrato")

	# 5. salvataggio e ripristino
	GameState.set_character("sofia")
	if not GameState.save_game():
		_fails.append("save: scrittura fallita")
	GameState.new_game("luca")
	if not GameState.load_game():
		_fails.append("save: lettura fallita")
	if GameState.selected_character != "sofia":
		_fails.append("save: personaggio non ripristinato")
	if not GameState.is_collected("village.bronzetto"):
		_fails.append("save: reperto non ripristinato")
	if not GameState.has_heard("content.bronzetti"):
		_fails.append("save: contenuto ascoltato non ripristinato")

	# 6. enciclopedia apre un contenuto
	Ui.open_encyclopedia()
	await get_tree().process_frame
	if not Ui.get("_panel_encyclopedia").visible:
		_fails.append("enciclopedia: pannello non visibile")
	if Ui.get("_detail_title").text == "":
		_fails.append("enciclopedia: titolo non impostato")
	Ui.close_encyclopedia()

	# 7. collezione mostra le voci
	Ui.open_collection()
	await get_tree().process_frame
	if not Ui.get("_panel_collection").visible:
		_fails.append("collezione: pannello non visibile")
	Ui.close_collection()

	# riepilogo
	if _fails.is_empty():
		print("TEST_RESULT: PASS - 7 gruppi di verifica superati")
		get_tree().quit(0)
	else:
		for f in _fails:
			print("TEST_FAIL: ", f)
		print("TEST_RESULT: FAIL (%d)" % _fails.size())
		get_tree().quit(1)
