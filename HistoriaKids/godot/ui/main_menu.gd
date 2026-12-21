extends Control

## Menu principale.

var _root: VBoxContainer
var _char_panel: PanelContainer
var _settings_panel: PanelContainer


func _ready() -> void:
	Ui.hide_all()
	_build()


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.11, 0.16)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var grad := ColorRect.new()
	grad.color = Color(0.10, 0.16, 0.22)
	grad.set_anchors_preset(Control.PRESET_TOP_WIDE)
	grad.custom_minimum_size = Vector2(0, 220)
	grad.size = Vector2(0, 220)
	add_child(grad)

	var title := Label.new()
	title.text = "HistoriaKids"
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	title.position = Vector2(80, 60)
	add_child(title)

	var sub := Label.new()
	sub.text = "I Piccoli Esploratori del Tempo - Alla scoperta dei Nuragici"
	sub.add_theme_font_size_override("font_size", 22)
	sub.add_theme_color_override("font_color", Color(0.82, 0.86, 0.90))
	sub.position = Vector2(84, 140)
	add_child(sub)

	_root = VBoxContainer.new()
	_root.position = Vector2(84, 240)
	_root.add_theme_constant_override("separation", 14)
	add_child(_root)

	_button("Inizia l'avventura", _show_character_select)
	var cont := _button("Continua l'avventura", _continue_game)
	cont.disabled = not GameState.has_save()
	_button("Gameplay Playground (prototipo)", _start_playground)
	_button("Conosciamo i Nuragici", func() -> void: Ui.open_encyclopedia())
	_button("La mia collezione", func() -> void: Ui.open_collection())
	_button("Impostazioni", _show_settings)
	_button("Esci", func() -> void: get_tree().quit())

	var note := Label.new()
	note.text = "Prototipo Fase 2-3 - area: villaggio nuragico + Gameplay Playground"
	note.add_theme_font_size_override("font_size", 15)
	note.add_theme_color_override("font_color", Color(0.55, 0.60, 0.65))
	note.position = Vector2(84, 690)
	add_child(note)

	_build_character_panel()
	_build_settings_panel()


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(340, 56)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(func() -> void: AudioManager.play_ui("ui_click", -3.0))
	b.pressed.connect(cb)
	_root.add_child(b)
	return b


func _build_character_panel() -> void:
	_char_panel = PanelContainer.new()
	_char_panel.set_anchors_preset(Control.PRESET_CENTER)
	_char_panel.position = Vector2(-300, -180)
	_char_panel.custom_minimum_size = Vector2(600, 360)
	_char_panel.add_theme_stylebox_override("panel", _style())
	_char_panel.visible = false
	add_child(_char_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	_char_panel.add_child(vb)

	var t := Label.new()
	t.text = "Scegli il tuo esploratore"
	t.add_theme_font_size_override("font_size", 28)
	t.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	vb.add_child(t)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	vb.add_child(row)

	_char_button(row, "Luca", Color(0.22, 0.45, 0.85), "luca")
	_char_button(row, "Sofia", Color(0.82, 0.32, 0.55), "sofia")

	var back := Button.new()
	back.text = "Indietro"
	back.custom_minimum_size = Vector2(140, 44)
	back.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_back", -4.0)
		_char_panel.visible = false
	)
	vb.add_child(back)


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
	b.pressed.connect(_start_new_game.bind(id))
	parent.add_child(b)


func _build_settings_panel() -> void:
	_settings_panel = PanelContainer.new()
	_settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	_settings_panel.position = Vector2(-280, -290)
	_settings_panel.custom_minimum_size = Vector2(560, 580)
	_settings_panel.add_theme_stylebox_override("panel", _style())
	_settings_panel.visible = false
	add_child(_settings_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 9)
	_settings_panel.add_child(vb)

	var t := Label.new()
	t.text = "Impostazioni audio"
	t.add_theme_font_size_override("font_size", 26)
	t.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	vb.add_child(t)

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


func _show_character_select() -> void:
	_char_panel.visible = true


func _show_settings() -> void:
	_settings_panel.visible = true


func _start_new_game(char_id: String) -> void:
	GameState.new_game(char_id)
	GameState.save_game()
	get_tree().change_scene_to_file("res://worlds/village/village_demo.tscn")


func _continue_game() -> void:
	if GameState.load_game():
		get_tree().change_scene_to_file("res://worlds/village/village_demo.tscn")


func _start_playground() -> void:
	GameState.current_area = "playground"
	get_tree().change_scene_to_file("res://worlds/nuragic_age/gameplay_playground.tscn")
