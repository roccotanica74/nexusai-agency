extends Control

## Menu principale: avvio avventura, continuazione, Playground, enciclopedia,
## collezione e impostazioni audio/vista/personaggio. Prima persona di default:
## nessun popup personaggio; in terza persona compare la scelta Luca/Sofia.

const COLOR_GOLD := Color(1.0, 0.86, 0.45)
const ONLINE_PANEL := preload("res://ui/online_panel.gd")
const MENU_BG := preload("res://assets/ui/menu_bg.png")

var _root: VBoxContainer
var _char_panel: PanelContainer
var _mode_panel: PanelContainer
var _zona_panel: PanelContainer
var _settings_panel: PanelContainer
var _help_panel: PanelContainer
var _char_mode_label: Label
var _online_panel: Control = null
var _mode_buttons: Dictionary = {}
var _view_buttons: Dictionary = {}
var _quality_buttons: Dictionary = {}
var _personaggio_buttons: Dictionary = {}
var _zona_buttons: Dictionary = {}
var _zona_stato_label: Label = null
## Azione da eseguire dopo la scelta del personaggio (solo in terza persona):
## "new" o "mission1".
var _pending_char_action := ""
## Flusso in attesa della scelta dell'area (Giudicato): "mission1", "visita", "new", "continue".
var _pending_zona := ""
## Flusso in attesa della scelta obbligatoria prima/terza persona:
## "new", "continue" o "mission1".
var _pending_flow := ""
var _loading_active := false
var _loading_target := ""
var _loading_inizio_ms := 0
var _loading_mostrato := 0.0
var _loading_prep := false
var _loading_prep_t := 0.0


func _ready() -> void:
	Ui.hide_all()
	GameState.imposta_modo_visita(false)
	# Scena menu: musica e ambiente dedicati al menu principale.
	AudioManager.set_interno(false)
	AudioManager.set_pioggia(false)
	AudioManager.set_area("menu")
	AudioManager.set_ambience("prato")
	_build()
	_aggiorna_etichetta_modalita()
	_aggiorna_stile_modalita()
	_aggiorna_stile_vista()
	_aggiorna_stile_qualita()
	_aggiorna_stile_personaggio()
	if GameState.is_web() and not GameState.url_visita_gestito and GameState.url_chiede_visita():
		GameState.url_visita_gestito = true
		_request_visita.call_deferred()


func _build() -> void:
	var bg := TextureRect.new()
	bg.texture = MENU_BG
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var overlay := ColorRect.new()
	overlay.color = Color(0.03, 0.06, 0.09, 0.42)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)

	var pannello := PanelContainer.new()
	pannello.position = Vector2(36.0, 24.0)
	pannello.custom_minimum_size = Vector2(520.0, 672.0)
	pannello.add_theme_stylebox_override("panel", _stile_pannello_menu())
	add_child(pannello)

	var margine := MarginContainer.new()
	margine.add_theme_constant_override("margin_left", 28)
	margine.add_theme_constant_override("margin_right", 28)
	margine.add_theme_constant_override("margin_top", 24)
	margine.add_theme_constant_override("margin_bottom", 22)
	pannello.add_child(margine)

	_root = VBoxContainer.new()
	_root.add_theme_constant_override("separation", 4)
	margine.add_child(_root)

	var title := Label.new()
	title.text = "HistoriaKids"
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", COLOR_GOLD)
	_root.add_child(title)

	var sub := Label.new()
	sub.text = "I Piccoli Esploratori del Tempo"
	sub.add_theme_font_size_override("font_size", 20)
	sub.add_theme_color_override("font_color", Color(0.94, 0.91, 0.84))
	_root.add_child(sub)

	var tagline := Label.new()
	tagline.text = "Alla scoperta dei Nuragici"
	tagline.add_theme_font_size_override("font_size", 15)
	tagline.add_theme_color_override("font_color", Color(0.72, 0.78, 0.82))
	_root.add_child(tagline)

	var riga := ColorRect.new()
	riga.color = Color(0.95, 0.78, 0.42, 0.5)
	riga.custom_minimum_size = Vector2(0.0, 2.0)
	_root.add_child(riga)

	var sezione := Label.new()
	sezione.text = "MISSIONI"
	sezione.add_theme_font_size_override("font_size", 13)
	sezione.add_theme_color_override("font_color", COLOR_GOLD)
	_root.add_child(sezione)

	var testo_continua := _testo_continua()
	if testo_continua != "":
		_button(testo_continua, _request_continue, 0.0, 18, true)
		var b_nuova := _button("Nuova partita - Missione 1 di 5\nScegli il Giudicato e ricomincia", _request_missione_1, 0.0, 14, false)
		b_nuova.custom_minimum_size.y = 34.0
	else:
		_button("Gioca - Missione 1 di 5\nScegli il Giudicato e inizia l'avventura", _request_missione_1, 0.0, 18, true)
	_button("Visita Divulgativa", _request_visita, 0.0, 21, true)
	_button("Conosciamo i Nuragici", func() -> void: Ui.open_encyclopedia())
	_button("La mia collezione", func() -> void: Ui.open_collection())
	_button("Account online", _show_online_panel, 0.0, 21, true)
	_button("Impostazioni", _show_settings)
	_button("Help", _show_help)

	var spazio := Control.new()
	spazio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_root.add_child(spazio)

	_button("Esci", func() -> void: get_tree().quit(), 0.0, 16)

	var versione := Label.new()
	versione.text = "Sardegna antica · Esplora, scopri, costruisci"
	versione.position = Vector2(760.0, 678.0)
	versione.add_theme_font_size_override("font_size", 15)
	versione.add_theme_color_override("font_color", Color(0.95, 0.93, 0.86, 0.85))
	versione.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.08, 0.85))
	versione.add_theme_constant_override("outline_size", 5)
	add_child(versione)

	# Avviso automatico su PC senza accelerazione grafica (renderer software).
	if GameState.is_web() and GameState.web_renderer_software:
		var avviso := Label.new()
		avviso.text = "Accelerazione grafica non disponibile: modalità Ultra-compatibile attiva.\nPer prestazioni migliori usa l'APK Android o un PC con GPU."
		avviso.position = Vector2(585.0, 26.0)
		avviso.custom_minimum_size = Vector2(660.0, 0.0)
		avviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		avviso.add_theme_font_size_override("font_size", 14)
		avviso.add_theme_color_override("font_color", Color(1.0, 0.90, 0.62))
		avviso.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.08, 0.92))
		avviso.add_theme_constant_override("outline_size", 4)
		add_child(avviso)

	_build_mode_panel()
	_build_character_panel()
	_build_zona_panel()
	_build_settings_panel()
	_build_help_panel()


func _stile_pannello_menu() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.055, 0.085, 0.11, 0.93)
	s.border_color = Color(0.95, 0.78, 0.42, 0.55)
	s.set_border_width_all(2)
	s.corner_radius_top_left = 22
	s.corner_radius_top_right = 22
	s.corner_radius_bottom_left = 22
	s.corner_radius_bottom_right = 22
	s.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	s.shadow_size = 18
	return s


func _stile_bottone_menu(colore: Color, bordo: Color) -> Dictionary:
	var normal := StyleBoxFlat.new()
	normal.bg_color = colore
	normal.border_color = bordo
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(12)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = colore.lightened(0.12)
	hover.border_color = COLOR_GOLD
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = colore.darkened(0.12)
	return {"normal": normal, "hover": hover, "pressed": pressed, "focus": hover}


func _button(text: String, cb: Callable, larghezza: float = 0.0, font_size: int = 19, evidenziato: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(larghezza, 78.0 if evidenziato and text.begins_with("Missione") else 50.0)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color(0.97, 0.96, 0.92))
	var colori: Dictionary = _stile_bottone_menu(
		Color(0.16, 0.29, 0.20, 0.96) if evidenziato else Color(0.11, 0.16, 0.20, 0.94),
		Color(0.95, 0.78, 0.42, 0.75) if evidenziato else Color(0.45, 0.52, 0.58, 0.5)
	)
	for stato in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(stato, colori[stato])
	b.pressed.connect(func() -> void: AudioManager.play_ui("ui_click", -3.0))
	b.mouse_entered.connect(func() -> void: AudioManager.play_ui("ui_rollover", -9.0))
	b.pressed.connect(cb)
	_root.add_child(b)
	return b


func _build_mode_panel() -> void:
	_mode_panel = PanelContainer.new()
	_mode_panel.set_anchors_preset(Control.PRESET_CENTER)
	_mode_panel.position = Vector2(-390, -225)
	_mode_panel.custom_minimum_size = Vector2(780, 450)
	_mode_panel.add_theme_stylebox_override("panel", _style())
	_mode_panel.visible = false
	add_child(_mode_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	_mode_panel.add_child(vb)

	var t := Label.new()
	t.text = "Come vuoi esplorare?"
	t.add_theme_font_size_override("font_size", 30)
	t.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(t)

	var sub := Label.new()
	sub.text = "Scegli la vista prima di iniziare a giocare: prima o terza persona. Potrai cambiarla anche dalla pausa o dalle impostazioni."
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", Color(0.82, 0.86, 0.90))
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.custom_minimum_size = Vector2(700, 0)
	vb.add_child(sub)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	vb.add_child(row)
	_mode_card(row, "Terza persona", "Vedi il tuo esploratore e la telecamera lo segue dall'alto. Consigliata per iniziare.", "third", Color(0.20, 0.45, 0.85))
	_mode_card(row, "Prima persona", "Guardi il mondo con gli occhi dell'esploratore: ideale per esplorare grotte e interni.", "first", Color(0.72, 0.46, 0.20))

	var back := Button.new()
	back.text = "Indietro"
	back.custom_minimum_size = Vector2(140, 44)
	back.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_back", -4.0)
		_pending_flow = ""
		_mode_panel.visible = false
	)
	vb.add_child(back)


func _mode_card(parent: HBoxContainer, titolo: String, desc: String, mode: String, col: Color) -> void:
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", 10)
	colonna.custom_minimum_size = Vector2(340, 0)
	parent.add_child(colonna)

	var b := Button.new()
	b.text = titolo
	b.custom_minimum_size = Vector2(340, 96)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 26)
	b.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_confirm", -3.0)
		_scegli_modalita(mode)
	)
	colonna.add_child(b)
	_mode_buttons[mode] = {"button": b, "color": col}

	var l := Label.new()
	l.text = desc
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(340, 70)
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color(0.82, 0.86, 0.90))
	colonna.add_child(l)


func _aggiorna_stile_modalita() -> void:
	var scelta := GameState.get_camera_mode()
	for mode_v in _mode_buttons.keys():
		var mode := str(mode_v)
		var info: Dictionary = _mode_buttons[mode_v]
		var b := info.get("button") as Button
		var col: Color = info.get("color", Color(0.25, 0.35, 0.5))
		if b == null:
			continue
		var selezionato := mode == scelta
		for stato in ["normal", "hover", "pressed", "focus"]:
			var sb := StyleBoxFlat.new()
			var base := col
			if stato == "hover":
				base = col.lightened(0.12)
			elif stato == "pressed":
				base = col.lightened(0.22)
			sb.bg_color = base
			sb.border_color = COLOR_GOLD if selezionato else Color(1.0, 1.0, 1.0, 0.25)
			sb.set_border_width_all(4 if selezionato and stato == "normal" else 2)
			sb.set_corner_radius_all(16)
			b.add_theme_stylebox_override(stato, sb)


func _build_character_panel() -> void:
	_char_panel = PanelContainer.new()
	_char_panel.set_anchors_preset(Control.PRESET_CENTER)
	_char_panel.position = Vector2(-320, -210)
	_char_panel.custom_minimum_size = Vector2(640, 420)
	_char_panel.add_theme_stylebox_override("panel", _style())
	_char_panel.visible = false
	add_child(_char_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	_char_panel.add_child(vb)

	var t := Label.new()
	t.text = "Scegli il tuo esploratore"
	t.add_theme_font_size_override("font_size", 28)
	t.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(t)

	_char_mode_label = Label.new()
	_char_mode_label.text = "Vista: Terza persona"
	_char_mode_label.add_theme_font_size_override("font_size", 18)
	_char_mode_label.add_theme_color_override("font_color", Color(0.78, 0.88, 1.0))
	vb.add_child(_char_mode_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	vb.add_child(row)

	_char_button(row, "Luca", Color(0.22, 0.45, 0.85), "luca")
	_char_button(row, "Sofia", Color(0.82, 0.32, 0.55), "sofia")

	var row_back := HBoxContainer.new()
	row_back.add_theme_constant_override("separation", 12)
	vb.add_child(row_back)

	var back := Button.new()
	back.text = "Indietro"
	back.custom_minimum_size = Vector2(140, 44)
	back.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_back", -4.0)
		_pending_char_action = ""
		_char_panel.visible = false
	)
	row_back.add_child(back)


func _char_button(parent: HBoxContainer, name_txt: String, col: Color, id: String) -> void:
	var b := Button.new()
	b.text = name_txt
	b.custom_minimum_size = Vector2(250, 170)
	b.add_theme_font_size_override("font_size", 26)
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.corner_radius_top_left = 16
	sb.corner_radius_top_right = 16
	sb.corner_radius_bottom_left = 16
	sb.corner_radius_bottom_right = 16
	b.add_theme_stylebox_override("normal", sb)
	b.pressed.connect(func() -> void: AudioManager.play_ui("ui_confirm", -3.0))
	b.pressed.connect(_scegli_personaggio_avvia.bind(id))
	parent.add_child(b)


func _build_settings_panel() -> void:
	_settings_panel = PanelContainer.new()
	_settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	_settings_panel.position = Vector2(-300, -340)
	_settings_panel.custom_minimum_size = Vector2(600, 680)
	_settings_panel.add_theme_stylebox_override("panel", _style())
	_settings_panel.visible = false
	add_child(_settings_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 9)
	_settings_panel.add_child(vb)

	var t := Label.new()
	t.text = "Impostazioni"
	t.add_theme_font_size_override("font_size", 26)
	t.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(t)

	var vista_row := HBoxContainer.new()
	vista_row.add_theme_constant_override("separation", 10)
	var vl := Label.new()
	vl.text = "Vista"
	vl.custom_minimum_size = Vector2(110, 0)
	vista_row.add_child(vl)
	_view_button(vista_row, "Terza persona", "third")
	_view_button(vista_row, "Prima persona", "first")
	vb.add_child(vista_row)

	# Scelta del personaggio: si fa qui nelle Impostazioni; il popup di scelta
	# compare solo se è attiva la terza persona.
	var pers_row := HBoxContainer.new()
	pers_row.add_theme_constant_override("separation", 10)
	var pl := Label.new()
	pl.text = "Personaggio"
	pl.custom_minimum_size = Vector2(120, 0)
	pers_row.add_child(pl)
	_personaggio_button(pers_row, "Luca", "luca")
	_personaggio_button(pers_row, "Sofia", "sofia")
	vb.add_child(pers_row)

	# Qualità grafica: visibile solo nella build Web (Android resta invariato).
	if GameState.is_web():
		var qual_row := HBoxContainer.new()
		qual_row.add_theme_constant_override("separation", 10)
		var ql := Label.new()
		ql.text = "Qualità grafica"
		ql.custom_minimum_size = Vector2(140, 0)
		qual_row.add_child(ql)
		_quality_button(qual_row, "Ultra", "ultra")
		_quality_button(qual_row, "Prestazioni", "performance")
		_quality_button(qual_row, "Normale", "normal")
		vb.add_child(qual_row)

	vb.add_child(_slider_row("Volume generale", "master"))
	vb.add_child(_slider_row("Musica", "music"))
	vb.add_child(_slider_row("Ambienti", "ambience"))
	vb.add_child(_slider_row("Effetti", "sfx"))
	vb.add_child(_slider_row("Passi", "footsteps"))
	vb.add_child(_slider_row("Animali", "animals"))
	vb.add_child(_slider_row("Interfaccia", "ui"))
	vb.add_child(_slider_row("Voci", "voice"))

	var back := Button.new()
	back.text = "Chiudi"
	back.custom_minimum_size = Vector2(140, 44)
	back.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_close", -4.0)
		_settings_panel.visible = false
	)
	vb.add_child(back)


func _view_button(parent: HBoxContainer, text: String, mode: String) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(190, 40)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 15)
	b.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_click", -3.0)
		GameState.set_camera_mode(mode)
		_aggiorna_stile_vista()
		_aggiorna_etichetta_modalita()
	)
	parent.add_child(b)
	_view_buttons[mode] = b


func _personaggio_button(parent: HBoxContainer, text: String, id: String) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(150, 40)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 15)
	b.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_click", -3.0)
		GameState.set_character(id)
		_aggiorna_stile_personaggio()
	)
	parent.add_child(b)
	_personaggio_buttons[id] = b


func _aggiorna_stile_personaggio() -> void:
	var scelta := GameState.selected_character if GameState.selected_character == "sofia" else "luca"
	for id_v in _personaggio_buttons.keys():
		var b := _personaggio_buttons[id_v] as Button
		if b == null:
			continue
		var selezionato := str(id_v) == scelta
		b.add_theme_color_override("font_color", COLOR_GOLD if selezionato else Color(0.82, 0.86, 0.90))
		for stato in ["normal", "hover", "pressed", "focus"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.24, 0.20, 0.11, 0.96) if selezionato else Color(0.12, 0.15, 0.19, 0.94)
			sb.border_color = COLOR_GOLD if selezionato else Color(0.35, 0.40, 0.46)
			sb.set_border_width_all(2 if selezionato else 1)
			sb.set_corner_radius_all(8)
			b.add_theme_stylebox_override(stato, sb)


func _scegli_personaggio_avvia(id: String) -> void:
	GameState.set_character("sofia" if id == "sofia" else "luca")
	_aggiorna_stile_personaggio()
	_char_panel.visible = false
	var azione := _pending_char_action
	_pending_char_action = ""
	if azione == "mission1":
		_avvia_missione_o_esplorazione(GameState.get_zona_selezionata())
	else:
		_start_new_game(GameState.selected_character)


func _quality_button(parent: HBoxContainer, text: String, mode: String) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(125, 40)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 14)
	b.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_click", -3.0)
		GameState.set_web_graphics(mode)
		_aggiorna_stile_qualita()
	)
	parent.add_child(b)
	_quality_buttons[mode] = b


func _aggiorna_stile_qualita() -> void:
	var scelta := GameState.get_web_graphics()
	for mode_q in _quality_buttons.keys():
		var b := _quality_buttons[mode_q] as Button
		if b == null:
			continue
		var selezionato := str(mode_q) == scelta
		b.add_theme_color_override("font_color", COLOR_GOLD if selezionato else Color(0.82, 0.86, 0.90))
		for stato in ["normal", "hover", "pressed", "focus"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.24, 0.20, 0.11, 0.96) if selezionato else Color(0.12, 0.15, 0.19, 0.94)
			sb.border_color = COLOR_GOLD if selezionato else Color(0.35, 0.40, 0.46)
			sb.set_border_width_all(2 if selezionato else 1)
			sb.set_corner_radius_all(8)
			b.add_theme_stylebox_override(stato, sb)


func _aggiorna_stile_vista() -> void:
	var scelta := GameState.get_camera_mode()
	for mode_v in _view_buttons.keys():
		var b := _view_buttons[mode_v] as Button
		if b == null:
			continue
		var selezionato := str(mode_v) == scelta
		b.add_theme_color_override("font_color", COLOR_GOLD if selezionato else Color(0.82, 0.86, 0.90))
		for stato in ["normal", "hover", "pressed", "focus"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.24, 0.20, 0.11, 0.96) if selezionato else Color(0.12, 0.15, 0.19, 0.94)
			sb.border_color = COLOR_GOLD if selezionato else Color(0.35, 0.40, 0.46)
			sb.set_border_width_all(2 if selezionato else 1)
			sb.set_corner_radius_all(8)
			b.add_theme_stylebox_override(stato, sb)


func _slider_row(label_txt: String, key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = label_txt
	l.custom_minimum_size = Vector2(110, 0)
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = float(GameState.settings.get(key, 0.8))
	s.custom_minimum_size = Vector2(280, 0)
	s.value_changed.connect(func(v: float) -> void:
		AudioManager.set_volume(key, v)
	)
	row.add_child(s)
	return row


func _style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.08, 0.11, 0.15, 0.96)
	s.corner_radius_top_left = 18
	s.corner_radius_top_right = 18
	s.corner_radius_bottom_left = 18
	s.corner_radius_bottom_right = 18
	s.content_margin_left = 24
	s.content_margin_right = 24
	s.content_margin_top = 20
	s.content_margin_bottom = 20
	return s


func _aggiorna_etichetta_modalita() -> void:
	if _char_mode_label != null:
		_char_mode_label.text = "Vista: " + ("Prima persona" if GameState.is_first_person() else "Terza persona")


func _build_zona_panel() -> void:
	_zona_panel = PanelContainer.new()
	_zona_panel.set_anchors_preset(Control.PRESET_CENTER)
	_zona_panel.position = Vector2(-440.0, -265.0)
	_zona_panel.custom_minimum_size = Vector2(880.0, 530.0)
	_zona_panel.add_theme_stylebox_override("panel", _style())
	_zona_panel.visible = false
	add_child(_zona_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_zona_panel.add_child(vb)
	var t := Label.new()
	t.text = "Scegli l’area di gioco"
	t.add_theme_font_size_override("font_size", 28)
	t.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(t)
	var sub := Label.new()
	sub.text = "Seleziona il Giudicato che vuoi visitare: carichiamo solo l’area scelta, così il gioco resta leggero. Per ora sono disponibili la Gallura e Torres; le altre aree verranno popolate prossimamente."
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", Color(0.84, 0.88, 0.92))
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(sub)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	vb.add_child(grid)
	for zona_v in ZoneCatalog.zone_ordinate():
		var z: Dictionary = zona_v
		var id := str(z["id"])
		var dati: Dictionary = z["dati"]
		var b := Button.new()
		b.name = "Zona_" + id
		b.text = "%s  ·  %s\n%s" % [str(dati.get("nome", id)), str(dati.get("stato", "")), str(dati.get("descrizione", ""))]
		b.custom_minimum_size = Vector2(405.0, 118.0)
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", 16)
		b.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
		var col: Color = dati.get("colore", Color(0.5, 0.5, 0.5))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(col.r * 0.28, col.g * 0.28, col.b * 0.28, 0.96)
		sb.border_color = col if bool(dati.get("disponibile", false)) else Color(col.r, col.g, col.b, 0.55)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(14)
		sb.content_margin_left = 18.0
		sb.content_margin_right = 18.0
		sb.content_margin_top = 12.0
		sb.content_margin_bottom = 12.0
		var sbh := sb.duplicate() as StyleBoxFlat
		sbh.bg_color = Color(col.r * 0.40, col.g * 0.40, col.b * 0.40, 0.98)
		sbh.border_color = COLOR_GOLD
		for stato in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(stato, sbh if stato != "normal" else sb)
		b.mouse_entered.connect(func() -> void: AudioManager.play_ui("ui_rollover", -9.0))
		b.pressed.connect(func() -> void:
			AudioManager.play_ui("ui_click", -3.0)
			_scegli_zona(id)
		)
		grid.add_child(b)
		_zona_buttons[id] = b
	_zona_stato_label = Label.new()
	_zona_stato_label.text = ""
	_zona_stato_label.custom_minimum_size = Vector2(0.0, 26.0)
	_zona_stato_label.add_theme_font_size_override("font_size", 15)
	_zona_stato_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55))
	_zona_stato_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_zona_stato_label)
	var back := Button.new()
	back.text = "Indietro"
	back.custom_minimum_size = Vector2(140.0, 44.0)
	back.pressed.connect(_annulla_scelta_zona)
	vb.add_child(back)


func _mostra_scelta_zona(flusso: String) -> void:
	_pending_zona = flusso
	_pending_flow = ""
	_mode_panel.visible = false
	_char_panel.visible = false
	_settings_panel.visible = false
	if _online_panel != null:
		_online_panel.visible = false
	if _zona_stato_label != null:
		_zona_stato_label.text = "Area attuale: " + ZoneCatalog.nome_zona(GameState.get_zona_selezionata())
	_zona_panel.visible = true


func _scegli_zona(id: String) -> void:
	var info := ZoneCatalog.get_zona(id)
	if not bool(info.get("disponibile", false)):
		if _zona_stato_label != null:
			_zona_stato_label.text = "%s: area in arrivo, sarà popolata prossimamente." % str(info.get("nome", id))
		return
	GameState.set_zona_selezionata(id)
	_zona_panel.visible = false
	var flusso := _pending_zona
	_pending_zona = ""
	if flusso == "mission1":
		if GameState.is_first_person():
			_avvia_missione_o_esplorazione(id)
		else:
			# Terza persona: popup di scelta Luca/Sofia prima di iniziare.
			_pending_char_action = "mission1"
			_show_character_select()
	elif flusso == "visita":
		GameState.imposta_modo_visita(true)
		GameState.current_area = "visita"
		_avvia_caricamento_scena(_scena_zona_scelta())
	elif flusso == "continue":
		if not _continue_game(""):
			if GameState.is_first_person():
				_start_new_game(GameState.selected_character if GameState.selected_character != "" else "luca")
			else:
				_pending_char_action = "new"
				_show_character_select()
	elif flusso == "new":
		if GameState.is_first_person():
			# Prima persona (default): nessuna scelta del personaggio.
			_start_new_game(GameState.selected_character if GameState.selected_character != "" else "luca")
		else:
			# Terza persona: popup di scelta Luca/Sofia.
			_pending_char_action = "new"
			_show_character_select()


func _avvia_missione_o_esplorazione(id: String) -> void:
	# Ogni Giudicato parte sempre dalla sua Missione 1 di 5.
	GameState.imposta_modo_visita(false)
	GameState.set_zona_selezionata(id)
	var personaggio := GameState.selected_character if GameState.selected_character != "" else "luca"
	GameState.new_game(personaggio)
	Quests.avvia_percorso_area(MissioniAree.area_per_zona(id))
	GameState.save_game()
	_avvia_caricamento_scena(_scena_zona_scelta())


func _annulla_scelta_zona() -> void:
	_pending_zona = ""
	if _zona_panel != null:
		_zona_panel.visible = false


func _scena_zona_scelta() -> String:
	var scena := GameState.scena_zona_corrente()
	if scena == "":
		scena = "res://worlds/village/village_demo.tscn"
	return scena


func _show_character_select() -> void:
	_mode_panel.visible = false
	_zona_panel.visible = false
	_settings_panel.visible = false
	if _online_panel != null:
		_online_panel.visible = false
	_aggiorna_etichetta_modalita()
	_char_panel.visible = true


func _request_new_game() -> void:
	_mostra_scelta_zona("new")


func _testo_continua() -> String:
	# Testo del pulsante "Continua": area e missione in corso trovate nel
	# salvataggio, senza modificare lo stato corrente del gioco.
	if not GameState.has_save():
		return ""
	var data := SaveSystem.read()
	if data.is_empty():
		return ""
	var zona := str(data.get("zona", "gallura"))
	if not ZoneCatalog.ZONE.has(zona):
		zona = "gallura"
	var area := MissioniAree.area_per_zona(zona)
	var attive: Array = []
	var ac = data.get("active_quests", [])
	if typeof(ac) == TYPE_ARRAY:
		for v in (ac as Array):
			attive.append(str(v))
	var completate: Array = []
	var cq = data.get("completed_quests", [])
	if typeof(cq) == TYPE_ARRAY:
		for v in (cq as Array):
			completate.append(str(v))
	var qid := ""
	if bool(data.get("missione_1_attiva", false)) and area == "village" and not ("prova_capotribu" in completate):
		qid = "prova_capotribu"
	if qid == "":
		for q_v in MissioniAree.percorso(area):
			if str(q_v) in attive:
				qid = str(q_v)
				break
	if qid == "":
		qid = MissioniAree.missione_corrente(area, completate)
	var area_nome := ZoneCatalog.nome_zona(zona)
	if qid == "":
		return "Continua - %s\nTutte le missioni completate" % area_nome
	var num := MissioniAree.numero_missione(qid)
	var titolo := qid
	var q := Quests.get_quest(qid)
	if q != null and q.title != "":
		titolo = q.title
	if num >= 1:
		return "Continua - %s\nMissione %d di 5: %s" % [area_nome, num, titolo]
	return "Continua - %s\n%s" % [area_nome, titolo]


func _request_continue() -> void:
	# Riprende direttamente dal salvataggio: stessa area, stessa missione in
	# corso e stessi progressi. Nessuna nuova partita dalla Missione 1.
	if not GameState.has_save():
		_request_missione_1()
		return
	if not _continue_game(""):
		_request_missione_1()


func _request_missione_1() -> void:
	# Prima si sceglie l'area (Giudicato) da caricare; nessuna scelta vista.
	_mostra_scelta_zona("mission1")


func _request_visita() -> void:
	# Prima si sceglie l'area (Giudicato) da caricare.
	_mostra_scelta_zona("visita")


func _annulla_scelta_modalita() -> void:
	_pending_flow = ""
	_mode_panel.visible = false


func _show_mode_select() -> void:
	_char_panel.visible = false
	_settings_panel.visible = false
	if _online_panel != null:
		_online_panel.visible = false
	_aggiorna_stile_modalita()
	_mode_panel.visible = true


func _scegli_modalita(mode: String) -> void:
	GameState.set_camera_mode(mode)
	_mode_panel.visible = false
	_aggiorna_etichetta_modalita()
	_aggiorna_stile_vista()
	var flusso := _pending_flow
	_pending_flow = ""
	if flusso == "continue":
		if _continue_game(mode):
			return
		_char_panel.visible = true
		return
	if flusso == "mission1":
		_start_missione_1()
		return
	_char_panel.visible = true


func _show_settings() -> void:
	_mode_panel.visible = false
	_char_panel.visible = false
	_zona_panel.visible = false
	if _online_panel != null:
		_online_panel.visible = false
	_aggiorna_stile_vista()
	_aggiorna_stile_qualita()
	_aggiorna_stile_personaggio()
	_settings_panel.visible = true


func _build_help_panel() -> void:
	_help_panel = PanelContainer.new()
	_help_panel.set_anchors_preset(Control.PRESET_CENTER)
	_help_panel.position = Vector2(-460.0, -300.0)
	_help_panel.custom_minimum_size = Vector2(920.0, 600.0)
	_help_panel.add_theme_stylebox_override("panel", _style())
	_help_panel.visible = false
	add_child(_help_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_help_panel.add_child(vb)
	var titolo := Label.new()
	titolo.text = "Help - Come funziona HistoriaKids"
	titolo.add_theme_font_size_override("font_size", 28)
	titolo.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(titolo)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(870.0, 470.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	var corpo := Label.new()
	corpo.name = "HelpText"
	corpo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	corpo.custom_minimum_size = Vector2(840.0, 0.0)
	corpo.add_theme_font_size_override("font_size", 15)
	corpo.add_theme_color_override("font_color", Color(0.92, 0.94, 0.97))
	scroll.add_child(corpo)
	var chiudi := Button.new()
	chiudi.text = "Chiudi"
	chiudi.custom_minimum_size = Vector2(140.0, 44.0)
	chiudi.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_close", -4.0)
		_help_panel.visible = false
	)
	vb.add_child(chiudi)


func _show_help() -> void:
	_mode_panel.visible = false
	_char_panel.visible = false
	_zona_panel.visible = false
	_settings_panel.visible = false
	if _online_panel != null:
		_online_panel.visible = false
	var corpo := _help_panel.find_child("HelpText", true, false) as Label
	if corpo != null:
		corpo.text = _help_body_text()
	_help_panel.visible = true


func _help_body_text() -> String:
	var L: Array[String] = []
	var tot := MissioniAree.totale_completate(GameState.completed_quests)
	L.append("OBIETTIVO")
	L.append("Esplori la Sardegna nuragica in 4 Giudicati: Gallura (villaggio, spiaggia, Monte Pulchiana e Pozzo Sacro Cristina), Torres, Arborea e Calari. Ogni Giudicato ha 5 missioni ufficiali: devi sempre partire dalla Missione 1 e, completandola, sblocchi la Missione 2, poi la 3, la 4 e infine la 5.")
	L.append("")
	L.append("MISSIONI E PERCORSO (1 -> 5)")
	L.append("All'ingresso in un'area la Missione 1 parte automaticamente. Il tracker in alto a sinistra mostra numero, titolo, obiettivo e suggerimento. Parla con il personaggio che ha il punto esclamativo giallo per accettare la missione sbloccata. Le missioni di Gallura di Arciere, Tessitrice e Sacerdotessa sono Incontri facoltativi fuori dal percorso.")
	L.append("Missioni completate: %d / %d" % [tot, MissioniAree.totale_percorso()])
	L.append(MissioniAree.riepilogo_percorsi(GameState.completed_quests))
	for area in MissioniAree.AREE_ORDINE:
		L.append("")
		L.append("%s - %d/5" % [str(MissioniAree.NOMI_AREE[area]), MissioniAree.completate_area(area, GameState.completed_quests)])
		var idx := 0
		for qid_v in MissioniAree.percorso(area):
			idx += 1
			var qid := str(qid_v)
			var q := Quests.get_quest(qid)
			var tit := q.title if q != null else qid
			var segno := "[x]" if qid in GameState.completed_quests else "[ ]"
			L.append("  %s Missione %d: %s" % [segno, idx, tit])
	L.append("")
	L.append("PUNTEGGIO E MONETE DEL TEMPO")
	L.append("C'e' un solo sistema di punteggio: le Monete del Tempo. Tutto quello che guadagni aumenta le tue monete e il tuo punteggio; spendere monete non abbassa il punteggio. Ogni ricompensa si riceve una sola volta.")
	L.append("- Missione facile: 150 monete (+50 se completi il facoltativo)")
	L.append("- Missione media: 300 monete (+100 se completi il facoltativo)")
	L.append("- Missione principale: 600 monete (+150 se completi il facoltativo)")
	L.append("- Reperto raro: 100 monete; scoperta o osservazione: 25; incontro con un animale: 15; prima accensione di un fuoco: 10; prima attivazione di una fonte: 10; scheda enciclopedica: 10.")
	L.append("Le missioni completate sono indicate accanto ai punteggi nell'HUD, nella pausa, nella Collezione e in questa pagina.")
	L.append("")
	L.append("DISTINTIVI")
	L.append("Ogni missione conclusa sblocca un Distintivo unico con nome e descrizione. Li trovi in 'La mia collezione'. I Distintivi non si spendono: sono la prova permanente delle imprese completate.")
	L.append("")
	L.append("SUGGERIMENTI E AIUTO")
	L.append("Se non capisci cosa fare, leggi il riquadro della missione: dopo qualche secondo compare un suggerimento. Se sbagli piu' volte (strumento sbagliato, cinghiale, caduta nel fiume, energia a zero) il gioco mostra subito un suggerimento piu' chiaro con i passi esatti da seguire. Puoi sempre riparlare con il personaggio della missione per rivedere obiettivi e suggerimenti.")
	L.append("")
	L.append("COMANDI")
	L.append("WASD o frecce: muoviti; mouse: guarda e mira; SPAZIO: salta (premi due volte in aria per il doppio salto); E o pulsante MANO: parla, raccogli, osserva, interagisci; R o pulsante AZIONE: usa lo strumento selezionato (Ascia, Cesta, Martello, Arco, Tavola, Vaso...); F: accendi o spegni la Torcia; I o TAB: Strumenti e inventario; SHIFT: corri; CTRL/C: accovacciati; G/Q: lascia un oggetto; ESC: pausa e mappa.")
	L.append("")
	L.append("ENERGIA")
	L.append("Camminare e correre consumano energia. Da fermo recuperi +20% dopo 10 secondi; un cibo recupera +70%; una fonte nuragica +30%; il giaciglio +100%. Se l'energia arriva a 0 torni al punto di partenza dell'area e riprendi la missione in corso. Anche se chiudi il gioco, alla riapertura riprendi dalla missione che stavi giocando.")
	return "\n".join(L)


func _show_online_panel() -> void:
	_mode_panel.visible = false
	_char_panel.visible = false
	_zona_panel.visible = false
	_settings_panel.visible = false
	if _help_panel != null:
		_help_panel.visible = false
	if _online_panel == null:
		_online_panel = ONLINE_PANEL.new() as Control
		add_child(_online_panel)
		_online_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_online_panel.connect("closed", func() -> void:
			_online_panel.visible = false
		)
	_online_panel.visible = true


func _start_new_game(char_id: String) -> void:
	# La vista e' gia' stata scelta obbligatoriamente nel pannello precedente:
	# new_game non azzera GameState.settings.
	GameState.imposta_modo_visita(false)
	GameState.new_game(char_id)
	Quests.avvia_percorso_area(MissioniAree.area_per_zona(GameState.get_zona_selezionata()))
	GameState.save_game()
	_avvia_caricamento_scena(_scena_zona_scelta())


func _continue_game(mode: String = "") -> bool:
	GameState.imposta_modo_visita(false)
	if GameState.load_game():
		# load_game ripristina le impostazioni salvate: riapplica la vista scelta ora.
		if mode != "":
			GameState.set_camera_mode(mode)
			GameState.save_game()
		Quests.avvia_percorso_area(MissioniAree.area_per_zona(GameState.current_area))
		_avvia_caricamento_scena(_scena_zona_scelta())
		return true
	return false


func _start_missione_1() -> void:
	# Avvia il Percorso del Giudicato dalla Missione 1 di 5 dell'area scelta.
	_avvia_missione_o_esplorazione(GameState.get_zona_selezionata())


func _start_playground() -> void:
	# Legacy: scena di test del Playground (non piu' usata dal menu).
	GameState.current_area = "playground"
	_avvia_caricamento_scena("res://worlds/nuragic_age/gameplay_playground.tscn")


func _avvia_caricamento_scena(percorso: String) -> void:
	# Caricamento in background con barra di avanzamento visibile: il giocatore
	# capisce subito che il gioco sta caricando e non sembra bloccato.
	if _loading_active:
		return
	_loading_active = true
	_loading_target = percorso
	_loading_inizio_ms = Time.get_ticks_msec()
	_loading_mostrato = 0.0
	_loading_prep = false
	_loading_prep_t = 0.0
	_mode_panel.visible = false
	_char_panel.visible = false
	_zona_panel.visible = false
	_settings_panel.visible = false
	Ui.mostra_caricamento("Caricamento del territorio nuragico...")
	var errore := ResourceLoader.load_threaded_request(percorso)
	if errore != OK:
		# Web single-thread o loader non disponibile: si passa comunque
		# dall'overlay, il mondo mostrera' l'avanzamento reale della costruzione.
		_loading_active = false
		Ui.imposta_testo_caricamento("Costruzione del territorio nuragico...")
		Ui.aggiorna_caricamento(0.05)
		get_tree().change_scene_to_file(percorso)


func _process(delta: float) -> void:
	if not _loading_active:
		return
	var progresso: Array = []
	var stato := ResourceLoader.load_threaded_get_status(_loading_target, progresso)
	var reale := 0.0
	if progresso.size() > 0:
		reale = clampf(float(progresso[0]), 0.0, 1.0)
	# Avanzamento reale del caricamento risorse (0-85%): nessuna stima finta.
	# L'ultimo 15% (costruzione del mondo) lo aggiorna direttamente la scena.
	var target := clampf(reale * 0.85, 0.0, 0.85)
	if stato == ResourceLoader.THREAD_LOAD_LOADED:
		if not _loading_prep:
			_loading_prep = true
			_loading_prep_t = 0.0
			_loading_mostrato = 0.85
			Ui.aggiorna_caricamento(0.85)
			Ui.imposta_testo_caricamento("Costruzione del territorio nuragico...")
			# lascia ridisegnare un frame prima di costruire il mondo
			return
		_loading_prep_t += delta
		if _loading_prep_t < 0.12:
			return
		_loading_active = false
		var risorsa := ResourceLoader.load_threaded_get(_loading_target)
		if risorsa is PackedScene:
			get_tree().change_scene_to_packed(risorsa as PackedScene)
		else:
			get_tree().change_scene_to_file(_loading_target)
		return
	_loading_mostrato = move_toward(_loading_mostrato, target, delta * 0.9)
	_loading_mostrato = clampf(_loading_mostrato, 0.0, 0.85)
	Ui.aggiorna_caricamento(_loading_mostrato)
	if stato == ResourceLoader.THREAD_LOAD_FAILED or stato == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		_loading_active = false
		Ui.imposta_testo_caricamento("Costruzione del territorio nuragico...")
		Ui.aggiorna_caricamento(0.05)
		get_tree().change_scene_to_file(_loading_target)
