extends GutTest

## Test dei controlli: scelta prima/terza persona, salvataggio della vista,
## orientamento orizzontale e joystick virtuale semitrasparente.


func before_each() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.set_camera_mode("third")


func after_each() -> void:
	GameState.set_camera_mode("third")
	Ui.hide_all()


func test_vista_salvata_e_ripristinata() -> void:
	GameState.set_camera_mode("first")
	assert_true(GameState.is_first_person(), "camera_mode non impostata su prima persona")
	assert_true(GameState.save_game(), "salvataggio vista fallito")
	GameState.set_camera_mode("third")
	assert_false(GameState.is_first_person(), "camera_mode non tornata a terza persona")
	assert_true(GameState.load_game(), "caricamento salvataggio fallito")
	assert_eq(GameState.get_camera_mode(), "first", "vista prima persona non ripristinata dal salvataggio")
	assert_true(GameState.is_first_person(), "is_first_person incoerente dopo load")


func test_menu_impostazioni_vista_e_personaggio() -> void:
	var sc: PackedScene = load("res://ui/main_menu.tscn") as PackedScene
	assert_not_null(sc, "menu principale non caricato")
	var menu: Node = sc.instantiate()
	add_child_autofree(menu)
	await get_tree().process_frame
	var mode_panel := menu.get("_mode_panel") as PanelContainer
	var char_panel := menu.get("_char_panel") as PanelContainer
	var settings_panel := menu.get("_settings_panel") as PanelContainer
	assert_not_null(mode_panel, "pannello scelta vista mancante")
	assert_not_null(char_panel, "pannello scelta personaggio mancante")
	assert_not_null(settings_panel, "pannello impostazioni mancante")
	assert_false(mode_panel.visible, "pannello vista non deve aprirsi da solo")
	# Default: PRIMA persona su tutte le piattaforme.
	GameState.settings["camera_mode"] = ""
	assert_eq(GameState.get_camera_mode(), "first", "vista predefinita errata: deve essere prima persona")
	menu.call("_show_settings")
	assert_true(settings_panel.visible, "pannello impostazioni non aperto")
	var bottoni: Dictionary = menu.get("_view_buttons")
	assert_true(bottoni.has("first") and bottoni.has("third"), "selettore vista assente nelle impostazioni")
	var pers_btn: Dictionary = menu.get("_personaggio_buttons")
	assert_true(pers_btn.has("luca") and pers_btn.has("sofia"), "scelta personaggio assente nelle impostazioni")
	(pers_btn["sofia"] as Button).emit_signal("pressed")
	assert_eq(GameState.selected_character, "sofia", "personaggio non aggiornato dalle impostazioni")
	(pers_btn["luca"] as Button).emit_signal("pressed")
	assert_eq(GameState.selected_character, "luca", "personaggio non tornato a Luca")
	GameState.set_camera_mode("first")
	assert_true(GameState.is_first_person(), "scelta prima persona non registrata")
	# Prima persona: nessun popup personaggio, si parte direttamente.
	menu.set("_loading_active", true)
	menu.call("_request_new_game")
	var zona_panel := menu.get("_zona_panel") as PanelContainer
	assert_not_null(zona_panel, "pannello scelta area mancante")
	assert_true(zona_panel.visible, "prima della partita deve aprirsi la scelta area")
	menu.call("_scegli_zona", "gallura")
	assert_false(zona_panel.visible, "scelta area non chiusa dopo Gallura")
	assert_false(char_panel.visible, "in prima persona non deve comparire il popup Luca/Sofia")
	# Terza persona: compare il popup Luca/Sofia.
	GameState.new_game("luca")
	GameState.set_camera_mode("third")
	menu.call("_request_new_game")
	menu.call("_scegli_zona", "gallura")
	assert_false(zona_panel.visible, "scelta area non chiusa dopo Gallura (terza persona)")
	assert_false(mode_panel.visible, "la scelta vista non deve comparire")
	assert_true(char_panel.visible, "in terza persona deve comparire la scelta personaggio")
	_aggiorna_etichetta(menu)
	var etichetta := menu.get("_char_mode_label") as Label
	assert_not_null(etichetta, "etichetta vista nel pannello personaggio mancante")
	assert_true(etichetta.text.contains("Terza persona"), "etichetta vista non aggiornata: " + etichetta.text)
	GameState.set_camera_mode("first")
	_aggiorna_etichetta(menu)
	assert_true(GameState.is_first_person(), "scelta prima persona non registrata")
	assert_true(etichetta.text.contains("Prima persona"), "etichetta prima persona errata: " + etichetta.text)
	menu.set("_loading_active", false)
	# pulsante Missione 1 nel menu principale
	var trovato_missione := false
	for nodo in menu.find_children("*", "Button", true, false):
		var b := nodo as Button
		if b != null and b.text.contains("Missione 1") and b.text.contains("sorgente perduta"):
			trovato_missione = true
			break
	assert_true(trovato_missione, "pulsante Missione 1 con titolo completo mancante nel menu")


func _aggiorna_etichetta(menu: Node) -> void:
	menu.call("_aggiorna_etichetta_modalita")


func test_scelta_area_giudicati_e_missione_senza_vista() -> void:
	var sc: PackedScene = load("res://ui/main_menu.tscn") as PackedScene
	assert_not_null(sc, "menu principale non caricato")
	var menu: Node = sc.instantiate()
	add_child_autofree(menu)
	await get_tree().process_frame
	var mode_panel := menu.get("_mode_panel") as PanelContainer
	var char_panel := menu.get("_char_panel") as PanelContainer
	var zona_panel := menu.get("_zona_panel") as PanelContainer
	assert_not_null(mode_panel, "pannello scelta vista mancante")
	assert_not_null(zona_panel, "pannello scelta area mancante")
	assert_false(mode_panel.visible, "pannello vista deve restare nascosto")
	assert_eq(ZoneCatalog.ORDINE, ["gallura", "torres", "arborea", "calari"], "nomi aree Giudicati errati")
	assert_true(ZoneCatalog.disponibile("gallura"), "Gallura deve essere disponibile")
	assert_true(ZoneCatalog.disponibile("torres"), "Torres deve essere disponibile (montagna con sentieri, domus e nuraghe)")
	assert_eq(ZoneCatalog.scena_zona("torres"), "res://worlds/torres/torres_demo.tscn", "scena di Torres errata")
	assert_true(ZoneCatalog.disponibile("arborea"), "Arborea deve essere disponibile (due montagne, sentieri, domus e nuraghi)")
	assert_eq(ZoneCatalog.scena_zona("arborea"), "res://worlds/arborea/arborea_demo.tscn", "scena di Arborea errata")
	assert_true(ZoneCatalog.disponibile("calari"), "Calari deve essere disponibile (Monte Calari, domus, fonti, Pozzo e Nuraghe 12)")
	assert_eq(ZoneCatalog.scena_zona("calari"), "res://worlds/calari/calari_demo.tscn", "scena di Calari errata")
	var bottoni: Dictionary = menu.get("_zona_buttons")
	assert_true(bottoni.has("gallura") and bottoni.has("torres") and bottoni.has("arborea") and bottoni.has("calari"), "pulsanti delle 4 aree mancanti")
	# Missione 1: prima si sceglie l'area, niente scelta vista
	menu.call("_request_missione_1")
	assert_true(zona_panel.visible, "Missione 1 deve aprire la scelta area")
	assert_false(mode_panel.visible, "Missione 1 non deve mostrare il pannello vista")
	menu.call("_annulla_scelta_zona")
	assert_false(zona_panel.visible, "Indietro non chiude la scelta area")
	# Nuova partita in terza persona: Gallura -> scelta personaggio
	GameState.set_camera_mode("third")
	menu.call("_request_new_game")
	assert_true(zona_panel.visible, "nuova partita deve aprire la scelta area")
	menu.call("_scegli_zona", "gallura")
	assert_true(char_panel.visible, "in terza persona dopo Gallura si apre la scelta personaggio")
	assert_false(zona_panel.visible, "pannello area deve chiudersi")
	assert_false(mode_panel.visible, "non deve chiedere la vista")
	assert_eq(GameState.zona_selezionata, "gallura", "zona selezionata non impostata")
	# Torres disponibile: in terza persona si apre la scelta personaggio
	menu.call("_request_new_game")
	assert_true(zona_panel.visible, "nuova partita deve riaprire la scelta area")
	menu.call("_scegli_zona", "torres")
	assert_false(zona_panel.visible, "Torres disponibile deve chiudere la scelta area")
	assert_true(char_panel.visible, "dopo Torres si apre la scelta personaggio")
	assert_eq(GameState.zona_selezionata, "torres", "zona selezionata Torres non impostata")
	# Arborea disponibile: in terza persona si apre la scelta personaggio
	menu.call("_request_new_game")
	assert_true(zona_panel.visible, "nuova partita deve riaprire la scelta area per Arborea")
	menu.call("_scegli_zona", "arborea")
	assert_false(zona_panel.visible, "Arborea disponibile deve chiudere la scelta area")
	assert_true(char_panel.visible, "dopo Arborea si apre la scelta personaggio")
	assert_eq(GameState.zona_selezionata, "arborea", "zona selezionata Arborea non impostata")
	# Calari disponibile: in terza persona si apre la scelta personaggio
	menu.call("_request_new_game")
	assert_true(zona_panel.visible, "nuova partita deve riaprire la scelta area per Calari")
	menu.call("_scegli_zona", "calari")
	assert_false(zona_panel.visible, "Calari disponibile deve chiudere la scelta area")
	assert_true(char_panel.visible, "dopo Calari si apre la scelta personaggio")
	assert_eq(GameState.zona_selezionata, "calari", "zona selezionata Calari non impostata")
	# Missione 1 in prima persona: nessun popup personaggio, parte subito.
	GameState.new_game("luca")
	GameState.set_camera_mode("first")
	menu.set("_loading_active", true)
	menu.call("_request_missione_1")
	menu.call("_scegli_zona", "gallura")
	assert_false(char_panel.visible, "in prima persona la Missione 1 non deve chiedere il personaggio")
	assert_true(GameState.missione_1_attiva, "in prima persona la Missione 1 deve partire subito")
	GameState.new_game("luca")
	GameState.set_camera_mode("third")
	menu.call("_request_missione_1")
	menu.call("_scegli_zona", "torres")
	assert_true(char_panel.visible, "in terza persona la Missione 1/area deve chiedere il personaggio")
	menu.set("_loading_active", false)


func test_inventario_pronto_senza_ricostruzione_e_navigabile() -> void:
	Ui.hide_all()
	GameState.new_game("luca")
	GameState.add_tool("torcia")
	Ui.open_inventory()
	await get_tree().process_frame
	var panel := Ui.get("_panel_inventory") as PanelContainer
	assert_true(panel != null and panel.visible, "pannello inventario non visibile")
	var griglia := Ui.get("_inventory_grid") as GridContainer
	var ids_attesi: Array = ToolCatalog.ids()
	assert_eq(griglia.get_child_count(), ids_attesi.size(), "slot inventario non pre-costruiti")
	var primo := griglia.get_child(0)
	var slots: Dictionary = Ui.get("_inventory_slots")
	assert_eq(slots.size(), ids_attesi.size(), "slot non registrati nell'inventario")
	# Il refresh non deve distruggere/ricreare gli slot: apertura immediata e stabile.
	Ui.call("_refresh_inventory")
	assert_true(is_instance_valid(primo) and griglia.get_child_count() == ids_attesi.size(), "il refresh ricrea gli slot dell'inventario")
	assert_eq(griglia.get_child(0), primo, "gli slot devono restare gli stessi oggetti")
	# Navigazione su/giu' con selezione e scroll.
	var sel0 := int(Ui.get("_inventory_selected"))
	Ui.call("_muovi_selezione_inventario", 3)
	var sel1 := int(Ui.get("_inventory_selected"))
	assert_eq(sel1, sel0 + 3, "spostamento giu' di una riga errato")
	Ui.call("_muovi_selezione_inventario", -3)
	assert_eq(int(Ui.get("_inventory_selected")), sel0, "spostamento su' di una riga errato")
	Ui.close_inventory()
	Ui.hide_all()


func test_pulsante_mano_sopra_salta_parla() -> void:
	Ui.hide_all()
	Ui.call("_build_touch")
	Ui.show_hud()
	await get_tree().process_frame
	var mano := Ui.get("_hand_btn") as Button
	var azione := Ui.get("_action_btn") as Button
	var parla := Ui.get("_hud").get_node_or_null("TouchParla") as Control
	var salta := Ui.get("_hud").get_node_or_null("TouchSalta") as Control
	assert_not_null(mano, "pulsante MANO mancante")
	assert_not_null(azione, "pulsante AZIONE mancante")
	assert_not_null(parla, "pulsante PARLA mancante")
	assert_not_null(salta, "pulsante SALTA mancante")
	if azione != null and mano != null and parla != null and salta != null:
		assert_true(azione.position.y < mano.position.y and mano.position.y < parla.position.y and parla.position.y < salta.position.y, "AZIONE deve stare sopra MANO, PARLA e SALTA")
	Ui.set("_interact_queued", false)
	Ui.call("_on_hand_button")
	await get_tree().process_frame
	assert_true(bool(Ui.get("_interact_queued")), "il pulsante MANO non accoda l'interazione")
	var fx := Ui.get("_hand_fx") as TextureRect
	assert_not_null(fx, "overlay animazione mano mancante")
	if fx != null:
		assert_true(fx.visible, "animazione mano non visibile alla pressione")
	Ui.set("_interact_queued", false)
	# Pulsante AZIONE: accoda l'uso di torcia/strumento (al posto di F/R su touch)
	Ui.set("_action_queued", false)
	Ui.call("_on_action_button")
	await get_tree().process_frame
	assert_true(bool(Ui.get("_action_queued")), "il pulsante AZIONE non accoda l'azione")
	assert_true(Ui.consume_action(), "consume_action non restituisce l'azione accodata")
	assert_false(Ui.consume_action(), "azione accodata consumata due volte")
	Ui.hide_all()


func test_orientamento_orizzontale_e_stretch() -> void:
	var orientamento := int(ProjectSettings.get_setting("display/window/handheld/orientation"))
	assert_eq(orientamento, DisplayServer.SCREEN_SENSOR_LANDSCAPE, "il gioco su telefono deve essere in orizzontale (landscape)")
	assert_eq(str(ProjectSettings.get_setting("display/window/stretch/mode")), "canvas_items", "stretch canvas_items mancante")
	assert_eq(str(ProjectSettings.get_setting("display/window/stretch/aspect")), "expand", "stretch aspect expand mancante")


func test_joystick_virtuale() -> void:
	var joy := JoystickVirtuale.new()
	add_child_autofree(joy)
	joy.position = Vector2(20, 20)
	joy.size = Vector2(240, 240)
	await get_tree().process_frame
	var centro := joy.get_global_rect().get_center()
	assert_true(joy.is_visible_in_tree(), "joystick non visibile")
	# tocco fuori dalla base: ignorato
	var fuori := InputEventScreenTouch.new()
	fuori.index = 1
	fuori.pressed = true
	fuori.position = centro + Vector2(400, 0)
	joy._input(fuori)
	await get_tree().process_frame
	assert_eq(joy.value, Vector2.ZERO, "tocco fuori dal joystick non deve muovere")
	# tocco a destra: valore verso destra
	var tp := InputEventScreenTouch.new()
	tp.index = 2
	tp.pressed = true
	tp.position = centro + Vector2(60, 0)
	joy._input(tp)
	await get_tree().process_frame
	assert_almost_eq(joy.value.x, 1.0, 0.05, "joystick a destra: x errata")
	assert_almost_eq(joy.value.y, 0.0, 0.05, "joystick a destra: y errata")
	assert_true(joy.is_active(), "joystick non attivo durante il tocco")
	# un secondo dito (telecamera) non deve alterare il joystick
	var altro := InputEventScreenTouch.new()
	altro.index = 7
	altro.pressed = true
	altro.position = centro + Vector2(0, -60)
	joy._input(altro)
	await get_tree().process_frame
	assert_almost_eq(joy.value.x, 1.0, 0.05, "secondo dito ha alterato il joystick")
	# trascinamento verso l'alto: y negativa
	var dr := InputEventScreenDrag.new()
	dr.index = 2
	dr.position = centro + Vector2(0, -60)
	joy._input(dr)
	await get_tree().process_frame
	assert_almost_eq(joy.value.x, 0.0, 0.05, "trascinamento in alto: x errata")
	assert_almost_eq(joy.value.y, -1.0, 0.05, "trascinamento in alto: y errata")
	# rilascio del secondo dito: il joystick resta attivo
	var su_altro := InputEventScreenTouch.new()
	su_altro.index = 7
	su_altro.pressed = false
	su_altro.position = centro + Vector2(0, -60)
	joy._input(su_altro)
	await get_tree().process_frame
	assert_true(joy.is_active(), "rilascio del secondo dito ha disattivato il joystick")
	# rilascio del dito del joystick: valore azzerato
	var su := InputEventScreenTouch.new()
	su.index = 2
	su.pressed = false
	su.position = centro + Vector2(0, -60)
	joy._input(su)
	await get_tree().process_frame
	assert_eq(joy.value, Vector2.ZERO, "valore joystick non azzerato al rilascio")
	assert_false(joy.is_active(), "joystick ancora attivo dopo il rilascio")


func test_ui_joystick_nel_hud() -> void:
	Ui.hide_all()
	Ui.call("_build_touch")
	var joy := Ui.get("_joystick") as JoystickVirtuale
	assert_not_null(joy, "joystick touch non creato da Ui")
	assert_true(joy.get_parent() == Ui.get("_hud"), "il joystick deve essere figlio dell'HUD")
	Ui.show_hud()
	assert_true(joy.is_visible_in_tree(), "joystick non visibile con HUD attivo")
	Ui.hide_hud_only()
	await get_tree().process_frame
	assert_false(joy.is_visible_in_tree(), "joystick visibile con HUD nascosto")
	assert_eq(Ui.move_vector, Vector2.ZERO, "move_vector non azzerato con HUD nascosto")
	Ui.hide_all()
