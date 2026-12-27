extends CanvasLayer

## HUD della Visita Divulgativa: avvio con sblocco audio, pannello della guida
## con testo e pulsante Ascolta, mappa, menu pausa, qualità grafica Web e
## controlli touch (joystick + salto).

const COLOR_GOLD := Color(1.0, 0.86, 0.45)
const COLOR_BG := Color(0.07, 0.09, 0.12, 0.94)
const MAPPA_SCRIPT := preload("res://ui/mappa_gioco.gd")


class FrecciaGuida extends Control:
	## Freccia disegnata dal codice: punta in alto con rotazione 0 e viene
	## ruotata verso la guida più vicina rispetto alla direzione del visitatore.
	var colore := Color(1.0, 0.86, 0.42)

	func _ready() -> void:
		custom_minimum_size = Vector2(40, 40)
		pivot_offset = Vector2(20, 20)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var s := minf(size.x, size.y) * 0.5
		var pts := PackedVector2Array([
			c + Vector2(0.0, -s * 0.88),
			c + Vector2(s * 0.72, s * 0.60),
			c + Vector2(0.0, s * 0.28),
			c + Vector2(-s * 0.72, s * 0.60),
		])
		draw_colored_polygon(pts, colore)
		var bordo := PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]])
		draw_polyline(bordo, Color(0.05, 0.07, 0.09, 0.95), 2.2, true)


var _world: Node3D = null
var _guide: Array = []
var _guida_attiva: GuidaVisita = null
var _player: Node3D = null
var _started := false
var _touch := false

var _root: Control
var _top_panel: PanelContainer
var _guide_panel: PanelContainer
var _guide_title: Label
var _guide_type: Label
var _guide_body: Label
var _listen_btn: Button
var _voice_note: Label
var _nearest_box: HBoxContainer = null
var _nearest_arrow: Control = null
var _nearest_label: Label
var _mouse_hint: Label
var _toast: Label
var _toast_timer := 0.0
var _start_overlay: ColorRect
var _pause_panel: PanelContainer
var _map_panel: PanelContainer
var _map: Control = null
var _map_title: Label = null
var _quality_btn: Button = null
var _joystick: JoystickVirtuale = null
var _salta_btn: Button = null
var _char_buttons: Dictionary = {}
var _char_label: Label = null
var _char_row: HBoxContainer = null


func _ready() -> void:
	layer = 45
	_touch = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	_build_ui()
	_find_player()
	if _player is PlayerController:
		(_player as PlayerController).frozen = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func configura(world_node: Node3D, lista_guide: Array) -> void:
	_world = world_node
	_guide = lista_guide
	_find_player()


func _find_player() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D


func _style(alpha: float = 0.94) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.07, 0.09, 0.12, alpha)
	s.border_color = Color(0.95, 0.78, 0.42, 0.55)
	s.set_border_width_all(2)
	s.set_corner_radius_all(16)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	return s


func _make_button(text: String, font_size: int = 18) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", font_size)
	b.custom_minimum_size = Vector2(120, 44)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.16, 0.20, 0.95)
	sb.border_color = Color(0.95, 0.78, 0.42, 0.5)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	b.add_theme_stylebox_override("normal", sb)
	var sbh := sb.duplicate() as StyleBoxFlat
	sbh.bg_color = Color(0.20, 0.24, 0.26, 0.98)
	b.add_theme_stylebox_override("hover", sbh)
	b.add_theme_stylebox_override("pressed", sbh)
	return b


func _build_ui() -> void:
	_root = Control.new()
	_root.name = "VisitaHudRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# --- barra superiore sinistra
	_top_panel = PanelContainer.new()
	_top_panel.anchor_left = 0.0
	_top_panel.anchor_top = 0.0
	_top_panel.anchor_right = 0.0
	_top_panel.anchor_bottom = 0.0
	_top_panel.offset_left = 16.0
	_top_panel.offset_top = 16.0
	_top_panel.offset_right = 460.0
	_top_panel.offset_bottom = 104.0
	_top_panel.add_theme_stylebox_override("panel", _style(0.78))
	_top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_top_panel)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 2)
	_top_panel.add_child(tv)
	var tit := Label.new()
	tit.text = "Visita Divulgativa"
	tit.add_theme_font_size_override("font_size", 24)
	tit.add_theme_color_override("font_color", COLOR_GOLD)
	tv.add_child(tit)
	var sub := Label.new()
	sub.text = "Cammina e avvicinati ai monumenti: premi E o Ascolta per la spiegazione."
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", Color(0.86, 0.90, 0.94))
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(sub)

	# --- pulsanti in alto a destra
	var bar := HBoxContainer.new()
	bar.anchor_left = 1.0
	bar.anchor_top = 0.0
	bar.anchor_right = 1.0
	bar.anchor_bottom = 0.0
	bar.offset_left = -480.0
	bar.offset_top = 16.0
	bar.offset_right = -16.0
	bar.offset_bottom = 62.0
	bar.alignment = BoxContainer.ALIGNMENT_END
	bar.add_theme_constant_override("separation", 8)
	_root.add_child(bar)

	var map_btn := _make_button("MAPPA")
	map_btn.pressed.connect(_apri_mappa)
	bar.add_child(map_btn)

	if GameState.is_web():
		_quality_btn = _make_button("Qualità: Normale", 16)
		_quality_btn.custom_minimum_size = Vector2(200, 44)
		_quality_btn.pressed.connect(_cambia_qualita)
		bar.add_child(_quality_btn)
		_aggiorna_testo_qualita()

	var menu_btn := _make_button("MENU")
	menu_btn.pressed.connect(_apri_pausa)
	bar.add_child(menu_btn)

	# --- pannello guida in basso
	_guide_panel = PanelContainer.new()
	_guide_panel.anchor_left = 0.5
	_guide_panel.anchor_right = 0.5
	_guide_panel.anchor_top = 1.0
	_guide_panel.anchor_bottom = 1.0
	_guide_panel.offset_left = -410.0
	_guide_panel.offset_right = 410.0
	_guide_panel.offset_top = -228.0
	_guide_panel.offset_bottom = -18.0
	_guide_panel.add_theme_stylebox_override("panel", _style(0.92))
	_guide_panel.visible = false
	_root.add_child(_guide_panel)
	var gv := VBoxContainer.new()
	gv.add_theme_constant_override("separation", 6)
	_guide_panel.add_child(gv)
	var gh := HBoxContainer.new()
	gh.add_theme_constant_override("separation", 10)
	gv.add_child(gh)
	_guide_title = Label.new()
	_guide_title.add_theme_font_size_override("font_size", 20)
	_guide_title.add_theme_color_override("font_color", COLOR_GOLD)
	_guide_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gh.add_child(_guide_title)
	_listen_btn = _make_button("▶ Ascolta", 17)
	_listen_btn.custom_minimum_size = Vector2(150, 40)
	_listen_btn.pressed.connect(_ascolta)
	gh.add_child(_listen_btn)
	_guide_type = Label.new()
	_guide_type.name = "TipoMonumento"
	_guide_type.add_theme_font_size_override("font_size", 14)
	_guide_type.add_theme_color_override("font_color", Color(0.72, 0.88, 1.0))
	gv.add_child(_guide_type)
	_guide_body = Label.new()
	_guide_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_guide_body.add_theme_font_size_override("font_size", 17)
	_guide_body.add_theme_color_override("font_color", Color(0.94, 0.95, 0.96))
	_guide_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gv.add_child(_guide_body)
	_voice_note = Label.new()
	_voice_note.add_theme_font_size_override("font_size", 13)
	_voice_note.add_theme_color_override("font_color", Color(0.75, 0.80, 0.85))
	gv.add_child(_voice_note)

	# --- indicazione della guida più vicina (quando nessuna è nel raggio):
	#     freccia direzionale + nome + tipo di monumento da visitare
	_nearest_box = HBoxContainer.new()
	_nearest_box.name = "IndicazioneGuidaVicina"
	_nearest_box.anchor_left = 0.5
	_nearest_box.anchor_right = 0.5
	_nearest_box.anchor_top = 0.0
	_nearest_box.anchor_bottom = 0.0
	_nearest_box.offset_left = -500.0
	_nearest_box.offset_right = 500.0
	_nearest_box.offset_top = 112.0
	_nearest_box.offset_bottom = 158.0
	_nearest_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_nearest_box.add_theme_constant_override("separation", 10)
	_nearest_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nearest_box.visible = false
	_root.add_child(_nearest_box)
	_nearest_arrow = FrecciaGuida.new()
	_nearest_arrow.name = "FrecciaDirezione"
	_nearest_arrow.custom_minimum_size = Vector2(40, 40)
	_nearest_arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_nearest_box.add_child(_nearest_arrow)
	_nearest_label = Label.new()
	_nearest_label.add_theme_font_size_override("font_size", 16)
	_nearest_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.62))
	_nearest_label.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.08, 0.95))
	_nearest_label.add_theme_constant_override("outline_size", 5)
	_nearest_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_nearest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nearest_label.visible = false
	_nearest_box.add_child(_nearest_label)

	# --- indicazione mouse (quando il cursore è libero)
	_mouse_hint = Label.new()
	_mouse_hint.anchor_left = 1.0
	_mouse_hint.anchor_right = 1.0
	_mouse_hint.anchor_top = 0.0
	_mouse_hint.anchor_bottom = 0.0
	_mouse_hint.offset_left = -520.0
	_mouse_hint.offset_right = -16.0
	_mouse_hint.offset_top = 70.0
	_mouse_hint.offset_bottom = 96.0
	_mouse_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mouse_hint.text = "Clicca sul gioco per attivare il mouse · ESC per liberarlo"
	_mouse_hint.add_theme_font_size_override("font_size", 14)
	_mouse_hint.add_theme_color_override("font_color", Color(1.0, 0.93, 0.72))
	_mouse_hint.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.08, 0.95))
	_mouse_hint.add_theme_constant_override("outline_size", 4)
	_mouse_hint.visible = false
	_root.add_child(_mouse_hint)

	# --- avviso breve (toast)
	_toast = Label.new()
	_toast.anchor_left = 0.5
	_toast.anchor_right = 0.5
	_toast.anchor_top = 0.0
	_toast.anchor_bottom = 0.0
	_toast.offset_left = -330.0
	_toast.offset_right = 330.0
	_toast.offset_top = 120.0
	_toast.offset_bottom = 160.0
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_font_size_override("font_size", 18)
	_toast.add_theme_color_override("font_color", Color(1.0, 0.95, 0.75))
	_toast.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.08, 0.95))
	_toast.add_theme_constant_override("outline_size", 5)
	_toast.visible = false
	_root.add_child(_toast)

	# --- controlli touch
	if _touch:
		_build_touch()

	# --- pannello pausa
	_build_pausa()

	# --- pannello mappa
	_build_mappa()

	# --- overlay iniziale "Inizia la visita"
	_build_start_overlay()
	if not GameState.camera_mode_changed.is_connected(_on_camera_mode_changed):
		GameState.camera_mode_changed.connect(_on_camera_mode_changed)


func _build_start_overlay() -> void:
	_start_overlay = ColorRect.new()
	_start_overlay.name = "StartOverlay"
	_start_overlay.color = Color(0.03, 0.05, 0.08, 0.88)
	_start_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_start_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_start_overlay)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -360.0
	panel.offset_right = 360.0
	panel.offset_top = -285.0
	panel.offset_bottom = 285.0
	panel.add_theme_stylebox_override("panel", _style(0.97))
	_start_overlay.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)
	var t := Label.new()
	t.text = "Visita Divulgativa"
	t.add_theme_font_size_override("font_size", 36)
	t.add_theme_color_override("font_color", COLOR_GOLD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)
	var sub := Label.new()
	sub.text = "I Piccoli Esploratori del Tempo — Alla scoperta dei monumenti nuragici"
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(0.90, 0.93, 0.96))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(sub)
	var info := Label.new()
	info.text = "Cammina liberamente tra nuraghi, pozzi sacri, tombe, domus e case del pastore.\nAvvicinati alle guide: leggerai la spiegazione e potrai ascoltare la voce."
	info.add_theme_font_size_override("font_size", 16)
	info.add_theme_color_override("font_color", Color(0.84, 0.89, 0.93))
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(info)
	var sc_lbl := Label.new()
	sc_lbl.text = "Scegli il tuo esploratore"
	sc_lbl.add_theme_font_size_override("font_size", 18)
	sc_lbl.add_theme_color_override("font_color", COLOR_GOLD)
	sc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(sc_lbl)
	_char_label = sc_lbl
	var row_char := HBoxContainer.new()
	row_char.alignment = BoxContainer.ALIGNMENT_CENTER
	row_char.add_theme_constant_override("separation", 22)
	_personaggio_button(row_char, "Luca", "luca")
	_personaggio_button(row_char, "Sofia", "sofia")
	vb.add_child(row_char)
	_char_row = row_char
	_aggiorna_stile_personaggio()
	# La scelta Luca/Sofia compare solo in terza persona: in prima persona
	# (default) non si sceglie nulla e il modello non si vede.
	_aggiorna_visibilita_personaggio()
	var controlli := Label.new()
	controlli.text = "PC: W A S D / frecce, mouse per la visuale, E per ascoltare, Spazio per saltare.\nTouch: joystick a sinistra, trascina a destra per la visuale, SALTA e Ascolta."
	controlli.add_theme_font_size_override("font_size", 14)
	controlli.add_theme_color_override("font_color", Color(0.76, 0.82, 0.88))
	controlli.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controlli.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(controlli)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)
	var btn := _make_button("Inizia la visita", 24)
	btn.custom_minimum_size = Vector2(320, 60)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(_inizia_visita)
	vb.add_child(btn)


func _personaggio_button(parent: HBoxContainer, text: String, id: String) -> void:
	var b := _make_button(text, 22)
	b.custom_minimum_size = Vector2(170, 54)
	b.pressed.connect(func() -> void: _scegli_personaggio(id))
	parent.add_child(b)
	_char_buttons[id] = b


func _aggiorna_visibilita_personaggio() -> void:
	var terza := not GameState.is_first_person()
	if _char_label != null:
		_char_label.visible = terza
	if _char_row != null:
		_char_row.visible = terza


func _on_camera_mode_changed(_mode: String) -> void:
	_aggiorna_visibilita_personaggio()


func _scegli_personaggio(id: String) -> void:
	GameState.set_character("sofia" if id == "sofia" else "luca")
	_aggiorna_stile_personaggio()


func _aggiorna_stile_personaggio() -> void:
	var scelta := GameState.selected_character if GameState.selected_character == "sofia" else "luca"
	for id_v in _char_buttons.keys():
		var b := _char_buttons[id_v] as Button
		if b == null:
			continue
		var sel := str(id_v) == scelta
		b.add_theme_color_override("font_color", COLOR_GOLD if sel else Color(0.86, 0.90, 0.94))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.24, 0.20, 0.11, 0.96) if sel else Color(0.12, 0.16, 0.20, 0.95)
		sb.border_color = COLOR_GOLD if sel else Color(0.45, 0.52, 0.58, 0.6)
		sb.set_border_width_all(2 if sel else 1)
		sb.set_corner_radius_all(12)
		for stato in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(stato, sb)


func _build_touch() -> void:
	var joy := JoystickVirtuale.new()
	joy.name = "JoystickVisita"
	joy.anchor_left = 0.0
	joy.anchor_top = 1.0
	joy.anchor_right = 0.0
	joy.anchor_bottom = 1.0
	joy.offset_left = 24.0
	joy.offset_top = -264.0
	joy.offset_right = 264.0
	joy.offset_bottom = -24.0
	joy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(joy)
	_joystick = joy
	_salta_btn = _make_button("SALTA", 22)
	_salta_btn.anchor_left = 1.0
	_salta_btn.anchor_top = 1.0
	_salta_btn.anchor_right = 1.0
	_salta_btn.anchor_bottom = 1.0
	_salta_btn.offset_left = -190.0
	_salta_btn.offset_top = -110.0
	_salta_btn.offset_right = -30.0
	_salta_btn.offset_bottom = -30.0
	_salta_btn.pressed.connect(func() -> void: Ui.visita_salta())
	_root.add_child(_salta_btn)


func _build_pausa() -> void:
	_pause_panel = PanelContainer.new()
	_pause_panel.anchor_left = 0.5
	_pause_panel.anchor_right = 0.5
	_pause_panel.anchor_top = 0.5
	_pause_panel.anchor_bottom = 0.5
	_pause_panel.offset_left = -250.0
	_pause_panel.offset_right = 250.0
	_pause_panel.offset_top = -160.0
	_pause_panel.offset_bottom = 160.0
	_pause_panel.add_theme_stylebox_override("panel", _style(0.96))
	_pause_panel.visible = false
	_root.add_child(_pause_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	_pause_panel.add_child(vb)
	var t := Label.new()
	t.text = "Pausa"
	t.add_theme_font_size_override("font_size", 28)
	t.add_theme_color_override("font_color", COLOR_GOLD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)
	var b1 := _make_button("Continua la visita", 20)
	b1.pressed.connect(_chiudi_pausa)
	vb.add_child(b1)
	if GameState.is_web():
		var bq := _make_button("Cambia qualità grafica", 18)
		bq.pressed.connect(_cambia_qualita)
		vb.add_child(bq)
	var b2 := _make_button("Torna al menu principale", 20)
	b2.pressed.connect(_torna_al_menu)
	vb.add_child(b2)


func _build_mappa() -> void:
	_map_panel = PanelContainer.new()
	_map_panel.anchor_left = 0.0
	_map_panel.anchor_top = 0.0
	_map_panel.anchor_right = 1.0
	_map_panel.anchor_bottom = 1.0
	_map_panel.offset_left = 24.0
	_map_panel.offset_top = 16.0
	_map_panel.offset_right = -24.0
	_map_panel.offset_bottom = -16.0
	_map_panel.add_theme_stylebox_override("panel", _style(0.97))
	_map_panel.visible = false
	_root.add_child(_map_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_map_panel.add_child(vb)
	var head := HBoxContainer.new()
	vb.add_child(head)
	var t := Label.new()
	t.text = "Mappa della visita"
	t.add_theme_font_size_override("font_size", 24)
	t.add_theme_color_override("font_color", COLOR_GOLD)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	_map_title = t
	var chiudi := _make_button("Chiudi", 18)
	chiudi.pressed.connect(_chiudi_mappa)
	head.add_child(chiudi)
	_map = MAPPA_SCRIPT.new() as Control
	_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(_map)


# ---------------------------------------------------------------- avvio / stato

func _inizia_visita() -> void:
	if _started:
		return
	_started = true
	_start_overlay.visible = false
	_find_player()
	if _player is PlayerController:
		(_player as PlayerController).frozen = false
	if not _touch:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# sblocca il contesto audio del browser con un suono UI
	if AudioManager != null and AudioManager.has_method("play_ui"):
		AudioManager.call("play_ui", "ui_confirm", -8.0)


func is_started() -> bool:
	return _started


func _congela_player(v: bool) -> void:
	_find_player()
	if _player is PlayerController:
		(_player as PlayerController).frozen = v
	if v:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif _started and not _touch:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _apri_pausa() -> void:
	if not _started or _map_panel.visible:
		return
	_pause_panel.visible = true
	_congela_player(true)


func _chiudi_pausa() -> void:
	_pause_panel.visible = false
	_congela_player(false)


func _torna_al_menu() -> void:
	GameState.modo_visita = false
	Ui.visit_touch_move = Vector2.ZERO
	if _guida_attiva != null:
		_guida_attiva.ferma()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")


func _apri_mappa() -> void:
	if not _started:
		return
	_pause_panel.visible = false
	if _world != null and _map != null:
		_map.call("apri", _world)
		if _map_title != null:
			_map_title.text = "Mappa della visita · " + str(_map.call("nome_zona_attiva"))
	_map_panel.visible = true
	_congela_player(true)


func _chiudi_mappa() -> void:
	_map_panel.visible = false
	_congela_player(false)


func _cambia_qualita() -> void:
	if not GameState.is_web():
		return
	var ordine := ["normal", "performance", "ultra"]
	var attuale := GameState.get_web_graphics()
	var idx := ordine.find(attuale)
	var prossimo := str(ordine[(idx + 1) % ordine.size()])
	GameState.set_web_graphics(prossimo)
	_aggiorna_testo_qualita()
	_mostra_avviso("Qualità grafica: " + _etichetta_qualita())


func _etichetta_qualita() -> String:
	match GameState.get_web_graphics():
		"ultra":
			return "Ultra"
		"normal":
			return "Normale"
		_:
			return "Prestazioni"


func _aggiorna_testo_qualita() -> void:
	if _quality_btn != null:
		_quality_btn.text = "Qualità: " + _etichetta_qualita()


func _mostra_avviso(testo: String) -> void:
	if _toast == null:
		return
	_toast.text = testo
	_toast.visible = true
	_toast_timer = 3.0


# ---------------------------------------------------------------- guida / voce

func _guida_piu_vicina() -> GuidaVisita:
	if _player == null or not is_instance_valid(_player):
		return null
	var migliore: GuidaVisita = null
	var migliore_d := 99999.0
	for g_v in _guide:
		var g := g_v as GuidaVisita
		if g == null or not is_instance_valid(g):
			continue
		var d := _player.global_position.distance_to(g.global_position)
		if d <= g.raggio_attivazione and d < migliore_d:
			migliore = g
			migliore_d = d
	return migliore


func _guida_piu_vicina_ovunque() -> GuidaVisita:
	if _player == null or not is_instance_valid(_player):
		return null
	var migliore: GuidaVisita = null
	var migliore_d := 99999.0
	for g_v in _guide:
		var g := g_v as GuidaVisita
		if g == null or not is_instance_valid(g):
			continue
		var d := _player.global_position.distance_to(g.global_position)
		if d < migliore_d:
			migliore = g
			migliore_d = d
	return migliore


func _seleziona_guida(g: GuidaVisita) -> void:
	if g == _guida_attiva:
		return
	if _guida_attiva != null and is_instance_valid(_guida_attiva):
		_guida_attiva.ferma()
	_guida_attiva = g
	if g == null:
		_guide_panel.visible = false
		return
	_guide_title.text = g.nome + "  ·  " + g.titolo
	if _guide_type != null:
		_guide_type.text = g.tipo_monumento
		_guide_type.visible = g.tipo_monumento != ""
	_guide_body.text = g.testo
	var voce := g.ha_voce()
	_listen_btn.disabled = not voce
	_listen_btn.text = "▶ Ascolta"
	_voice_note.text = "Ascolta la spiegazione (voce registrata/TTS)." if voce else "Voce in preparazione: per ora leggi il testo."
	_guide_panel.visible = true


func _ascolta() -> void:
	if _guida_attiva == null or not is_instance_valid(_guida_attiva):
		return
	if _guida_attiva.sta_parlando():
		_guida_attiva.ferma()
		_listen_btn.text = "▶ Ascolta"
		return
	if _guida_attiva.parla():
		_listen_btn.text = "■ Interrompi"
	else:
		_mostra_avviso("Voce in preparazione: per ora leggi il testo della guida.")
		_listen_btn.text = "▶ Ascolta"


func _nascondi_indicazione_vicina() -> void:
	if _nearest_box != null:
		_nearest_box.visible = false
	if _nearest_label != null:
		_nearest_label.visible = false
	if _nearest_arrow != null:
		_nearest_arrow.visible = false


func _aggiorna_indicazione_vicina(vicina: GuidaVisita) -> void:
	if _player == null or not is_instance_valid(_player):
		_nascondi_indicazione_vicina()
		return
	var dist := _player.global_position.distance_to(vicina.global_position)
	var testo := "Guida più vicina: %s · %s  (%.0f m)" % [vicina.nome, vicina.titolo, dist]
	if vicina.tipo_monumento != "":
		testo += "  —  " + vicina.tipo_monumento
	if _nearest_label != null:
		_nearest_label.text = testo
		_nearest_label.visible = true
	if _nearest_box != null:
		_nearest_box.visible = true
	if _nearest_arrow != null:
		_nearest_arrow.visible = true
		_ruota_freccia_verso(vicina)


func _ruota_freccia_verso(vicina: GuidaVisita) -> void:
	if _nearest_arrow == null or _player == null or not is_instance_valid(_player):
		return
	var to_g := vicina.global_position - _player.global_position
	to_g.y = 0.0
	if to_g.length_squared() < 0.0001:
		_nearest_arrow.rotation = 0.0
		return
	var dirv := Vector2(to_g.x, to_g.z).normalized()
	var yaw_p := 0.0
	if "yaw" in _player:
		yaw_p = float(_player.get("yaw"))
	var fwd := Vector2(-sin(yaw_p), -cos(yaw_p))
	var right := Vector2(cos(yaw_p), -sin(yaw_p))
	_nearest_arrow.rotation = atan2(dirv.dot(right), dirv.dot(fwd))


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast != null:
			_toast.visible = false
	if not _started:
		return
	_find_player()
	if _touch and _joystick != null:
		Ui.visit_touch_move = _joystick.value
	else:
		Ui.visit_touch_move = Vector2.ZERO
	if _guida_attiva != null and is_instance_valid(_guida_attiva):
		if _guida_attiva.sta_parlando():
			_listen_btn.text = "■ Interrompi"
		else:
			_listen_btn.text = "▶ Ascolta"
	if _mouse_hint != null:
		_mouse_hint.visible = _started and not _touch and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not _pause_panel.visible and not _map_panel.visible
	if not _pause_panel.visible and not _map_panel.visible:
		var g := _guida_piu_vicina()
		_seleziona_guida(g)
		if _guida_attiva == null:
			var vicina := _guida_piu_vicina_ovunque()
			if vicina != null:
				_aggiorna_indicazione_vicina(vicina)
			else:
				_nascondi_indicazione_vicina()
		else:
			_nascondi_indicazione_vicina()
		if _guida_attiva != null and Input.is_action_just_pressed("interact"):
			_ascolta()
	else:
		_nascondi_indicazione_vicina()


func _unhandled_input(event: InputEvent) -> void:
	if not _started:
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var key := (event as InputEventKey).keycode
		if key == KEY_ESCAPE:
			if _map_panel.visible:
				_chiudi_mappa()
				get_viewport().set_input_as_handled()
			elif _pause_panel.visible:
				_chiudi_pausa()
				get_viewport().set_input_as_handled()
			else:
				_apri_pausa()
				get_viewport().set_input_as_handled()
