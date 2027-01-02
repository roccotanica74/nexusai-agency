extends CanvasLayer

## Interfaccia comune: HUD, prompt, schede educative, collezione, enciclopedia,
## e controlli touch (joystick virtuale semitrasparente + salto + interazione).

const COLOR_BG := Color(0.07, 0.09, 0.12, 0.92)
const COLOR_GOLD := Color(1.0, 0.85, 0.45)
const MANO_ICON := preload("res://assets/icons/ui/mano.png")
const PINTADERA_ICON := preload("res://assets/icons/ui/pintadera.png")
const MAPPA_SCRIPT := preload("res://ui/mappa_gioco.gd")
const BUSSOLA_SCRIPT := preload("res://ui/bussola.gd")
## Versione del gioco mostrata sotto il joystick insieme agli FPS.
const VERSIONE_GIOCO := "2.3.2"

var move_vector := Vector2.ZERO
var run_held := false
## Vettore di movimento del joystick della Visita Divulgativa.
var visit_touch_move := Vector2.ZERO

var _jump_queued := false
var _interact_queued := false
var _action_queued := false

var _touch := false
var _hud: Control
var _prompt: Label
var _counter: Label
var _status: Label
var _tool_hint := ""
var _toast: Label
var _quest_panel: PanelContainer
var _quest_title: Label
var _quest_objective: Label
var _quest_progress: Label
var _quest_hint: Label
var _quest_bar: ProgressBar
var _quest_scopo: Label
var _quest_scopo_header: Label
var _quest_steps_header: Label
var _quest_steps_box: VBoxContainer
var _quest_objective_header: Label
var _quest_hint_header: Label
var _quest_kit_header: Label
var _reward_banner: PanelContainer
var _reward_label: Label
var _reward_timer := 0.0
var _quest_tracker_refresh := 0.0
var _hand_fx: TextureRect = null
var _hand_tween: Tween = null
var _hand_btn: Button = null
var _action_btn: Button = null
var _popup: PanelContainer
var _popup_title: Label
var _popup_body: RichTextLabel
var _popup_audio: AudioStreamPlayer
var _popup_image: TextureRect
var _popup_buttons: HBoxContainer
var _panel_collection: PanelContainer
var _panel_encyclopedia: PanelContainer
var _panel_inventory: PanelContainer
var _panel_mappa: PanelContainer = null
var _mappa: Control = null
var _mappa_titolo: Label = null
var _mappa_obiettivi_label: Label = null
var _mappa_stato_label: Label = null
var _map_btn: Button = null
var _bussola: Control = null
var _inventory_grid: GridContainer
var _inventory_scroll: ScrollContainer = null
var _inventory_slots: Dictionary = {}
var _inventory_ids: Array = []
var _inventory_selected := 0
var _inv_from_pause := false
var _detail_title: Label
var _detail_body: RichTextLabel
var _enc_list: VBoxContainer
var _joystick: JoystickVirtuale = null
var _pause: PanelContainer
var _pause_view_button: Button = null
var _progress_label: Label
var _coll_from_pause := false
var _enc_from_pause := false
var _toast_timer := 0.0
var _fps_label: Label = null
var _fps_refresh := 0.0
var _loading_overlay: Control = null
var _loading_text: Label = null
var _loading_percent: Label = null
var _loading_bar: ProgressBar = null
var _energia_panel: PanelContainer = null
var _energia_title: Label = null
var _pintadera_icon: TextureRect = null
var _pintadera_count: Label = null
var _energia_bar: ProgressBar = null
var _energia_fill: StyleBoxFlat = null
var _energia_warning: Label = null
const ENERGIA_RIPOSO_SEC := 10.0
const ENERGIA_RIPOSO_RECUPERO := 20.0
const ENERGIA_RIPOSO_COOLDOWN := 300.0
var _energia := 100.0
var _energia_timer_sforzo := 0.0
var _energia_timer_riposo := 0.0
var _energia_riposo_cooldown := 0.0
var _energia_bassa := false


func _ready() -> void:
	layer = 50
	_touch = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	_build_hud()
	_build_popup()
	_build_collection()
	_build_encyclopedia()
	_build_inventory()
	_build_pause()
	_build_map()
	_build_loading()
	if _touch:
		_build_touch()
	hide_all()
	GameState.collection_changed.connect(update_counter)
	GameState.progression_changed.connect(update_status)
	GameState.inventory_changed.connect(update_status)
	GameState.inventory_changed.connect(_on_inventory_changed)
	GameState.quest_changed.connect(update_status)
	GameState.pintadere_changed.connect(_aggiorna_pintadere)
	if Quests != null and Quests.has_signal("quest_state_changed"):
		Quests.quest_state_changed.connect(_on_quest_state_changed)
	update_counter()
	update_status()
	update_quest_tracker()
	_aggiorna_pintadere()


func _process(delta: float) -> void:
	if GameState.modo_visita:
		move_vector = visit_touch_move
		run_held = false
		return
	if _joystick != null and _joystick.is_visible_in_tree():
		move_vector = _joystick.value
	else:
		move_vector = Vector2.ZERO
	# Navigazione immediata di Strumenti e inventario (frecce/WASD + Invio/E).
	if _panel_inventory != null and _panel_inventory.visible:
		var riga := maxi(_inventory_grid.columns, 1) if _inventory_grid != null else 3
		if Input.is_action_just_pressed("move_forward") or Input.is_action_just_pressed("ui_up"):
			_muovi_selezione_inventario(-riga)
		elif Input.is_action_just_pressed("move_back") or Input.is_action_just_pressed("ui_down"):
			_muovi_selezione_inventario(riga)
		elif Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("ui_left"):
			_muovi_selezione_inventario(-1)
		elif Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("ui_right"):
			_muovi_selezione_inventario(1)
		if Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("ui_accept"):
			_attiva_slot_inventario()
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast != null:
			_toast.visible = false
	if _reward_timer > 0.0:
		_reward_timer -= delta
		if _reward_timer <= 0.0 and _reward_banner != null:
			_reward_banner.visible = false
	_quest_tracker_refresh -= delta
	if _quest_tracker_refresh <= 0.0:
		_quest_tracker_refresh = 0.25
		update_quest_tracker()
	_fps_refresh -= delta
	if _fps_refresh <= 0.0:
		_fps_refresh = 0.35
		if _fps_label != null:
			var fps := int(round(Engine.get_frames_per_second()))
			_fps_label.text = "v%s  ·  %d FPS" % [VERSIONE_GIOCO, fps]
	aggiorna_energia(delta)
	if Input.is_action_just_pressed("inventory"):
		if _popup != null and _popup.visible:
			pass
		elif _panel_collection != null and _panel_collection.visible:
			pass
		elif _panel_encyclopedia != null and _panel_encyclopedia.visible:
			pass
		elif _panel_inventory != null and _panel_inventory.visible:
			close_inventory()
		elif _pause != null and _pause.visible:
			_pause_inventory()
		elif get_tree().get_first_node_in_group("player") != null:
			open_inventory()


func _build_loading() -> void:
	# Schermata di caricamento con barra di avanzamento, sopra ogni pannello.
	_loading_overlay = Control.new()
	_loading_overlay.name = "CaricamentoOverlay"
	_loading_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_loading_overlay)
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.08, 0.11, 0.97)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_overlay.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_overlay.add_child(center)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	vb.custom_minimum_size = Vector2(560, 0)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(vb)
	var title := Label.new()
	title.text = "HistoriaKids"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(title)
	_loading_text = Label.new()
	_loading_text.text = "Caricamento in corso..."
	_loading_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_text.add_theme_font_size_override("font_size", 22)
	_loading_text.add_theme_color_override("font_color", Color(0.86, 0.92, 0.96))
	vb.add_child(_loading_text)
	_loading_bar = ProgressBar.new()
	_loading_bar.name = "BarraCaricamento"
	_loading_bar.min_value = 0.0
	_loading_bar.max_value = 100.0
	_loading_bar.value = 0.0
	_loading_bar.show_percentage = false
	_loading_bar.custom_minimum_size = Vector2(560, 28)
	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = Color(0.14, 0.18, 0.23, 1.0)
	sb_bg.set_corner_radius_all(14)
	sb_bg.border_color = Color(1.0, 1.0, 1.0, 0.20)
	sb_bg.set_border_width_all(1)
	var sb_fill := StyleBoxFlat.new()
	sb_fill.bg_color = Color(1.0, 0.80, 0.35, 0.98)
	sb_fill.set_corner_radius_all(14)
	_loading_bar.add_theme_stylebox_override("background", sb_bg)
	_loading_bar.add_theme_stylebox_override("fill", sb_fill)
	vb.add_child(_loading_bar)
	_loading_percent = Label.new()
	_loading_percent.text = "0%"
	_loading_percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_percent.add_theme_font_size_override("font_size", 16)
	_loading_percent.add_theme_color_override("font_color", Color(0.80, 0.86, 0.90))
	vb.add_child(_loading_percent)
	_loading_overlay.visible = false


func mostra_caricamento(testo: String = "Caricamento in corso...") -> void:
	if _loading_overlay == null:
		return
	_loading_overlay.visible = true
	_loading_overlay.move_to_front()
	if _loading_text != null:
		_loading_text.text = testo
	if _loading_bar != null:
		_loading_bar.value = 0.0
	if _loading_percent != null:
		_loading_percent.text = "0%"


func aggiorna_caricamento(progresso: float) -> void:
	if _loading_bar == null:
		return
	var p := clampf(progresso, 0.0, 1.0)
	_loading_bar.value = p * 100.0
	if _loading_percent != null:
		_loading_percent.text = "%d%%" % int(round(p * 100.0))


func imposta_testo_caricamento(testo: String) -> void:
	if _loading_text != null:
		_loading_text.text = testo


func nascondi_caricamento() -> void:
	if _loading_overlay != null:
		_loading_overlay.visible = false


func is_caricamento_visibile() -> bool:
	return _loading_overlay != null and _loading_overlay.visible


func hide_all() -> void:
	if _hud:
		_hud.visible = false
	if _popup:
		_popup.visible = false
	if _panel_collection:
		_panel_collection.visible = false
	if _panel_encyclopedia:
		_panel_encyclopedia.visible = false
	if _panel_inventory:
		_panel_inventory.visible = false
	if _pause:
		_pause.visible = false
	if _panel_mappa:
		_panel_mappa.visible = false


func show_hud() -> void:
	if _hud:
		_hud.visible = true
	update_counter()


# ---------------------------------------------------------------- HUD

func _build_hud() -> void:
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud)

	var top := PanelContainer.new()
	top.position = Vector2(20, 16)
	top.add_theme_stylebox_override("panel", _style(Color(0.07, 0.09, 0.12, 0.55), 14))
	_hud.add_child(top)
	var vb := VBoxContainer.new()
	top.add_child(vb)
	_counter = Label.new()
	_counter.text = "Reperti: 0"
	_counter.add_theme_font_size_override("font_size", 20)
	_counter.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(_counter)

	_status = Label.new()
	_status.text = "Monete del Tempo: 0"
	_status.add_theme_font_size_override("font_size", 15)
	_status.add_theme_color_override("font_color", Color(0.86, 0.92, 0.96))
	vb.add_child(_status)

	_prompt = Label.new()
	_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.position = Vector2(-180, -150)
	_prompt.custom_minimum_size = Vector2(360, 40)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_font_size_override("font_size", 22)
	_prompt.add_theme_color_override("font_color", Color(1, 1, 1))
	_prompt.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_prompt.add_theme_constant_override("shadow_offset_x", 2)
	_prompt.add_theme_constant_override("shadow_offset_y", 2)
	_prompt.visible = false
	_hud.add_child(_prompt)

	_toast = Label.new()
	_toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast.position = Vector2(-220, 128)
	_toast.custom_minimum_size = Vector2(440, 40)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_font_size_override("font_size", 20)
	_toast.add_theme_color_override("font_color", Color(0.8, 1.0, 0.8))
	_toast.visible = false
	_hud.add_child(_toast)

	# Barra Energia in alto al centro: verde al 100%, rossa verso lo zero.
	_energia_panel = PanelContainer.new()
	_energia_panel.name = "PannelloEnergia"
	_energia_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_energia_panel.position = Vector2(-170, 10)
	_energia_panel.custom_minimum_size = Vector2(340, 0)
	_energia_panel.add_theme_stylebox_override("panel", _style(Color(0.07, 0.09, 0.12, 0.62), 14))
	_energia_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_energia_panel)
	var evb := VBoxContainer.new()
	evb.add_theme_constant_override("separation", 4)
	evb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_energia_panel.add_child(evb)
	# Riga titolo: "Energia 100%" + piccola icona Pintadera e numero raccolto.
	var riga_energia := HBoxContainer.new()
	riga_energia.name = "RigaTitoloEnergia"
	riga_energia.alignment = BoxContainer.ALIGNMENT_CENTER
	riga_energia.add_theme_constant_override("separation", 8)
	riga_energia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	evb.add_child(riga_energia)
	_energia_title = Label.new()
	_energia_title.text = "Energia  100%"
	_energia_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_energia_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_energia_title.add_theme_font_size_override("font_size", 18)
	_energia_title.add_theme_color_override("font_color", COLOR_GOLD)
	_energia_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riga_energia.add_child(_energia_title)
	_pintadera_icon = TextureRect.new()
	_pintadera_icon.name = "IconaPintadera"
	_pintadera_icon.texture = PINTADERA_ICON
	_pintadera_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pintadera_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pintadera_icon.custom_minimum_size = Vector2(22, 22)
	_pintadera_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riga_energia.add_child(_pintadera_icon)
	_pintadera_count = Label.new()
	_pintadera_count.name = "PintadereRaccolte"
	_pintadera_count.text = str(GameState.pintadere_raccolte)
	_pintadera_count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_pintadera_count.add_theme_font_size_override("font_size", 16)
	_pintadera_count.add_theme_color_override("font_color", Color(0.96, 0.90, 0.72))
	_pintadera_count.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.02, 0.9))
	_pintadera_count.add_theme_constant_override("outline_size", 3)
	_pintadera_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riga_energia.add_child(_pintadera_count)
	_energia_bar = ProgressBar.new()
	_energia_bar.name = "BarraEnergia"
	_energia_bar.min_value = 0.0
	_energia_bar.max_value = 100.0
	_energia_bar.value = 100.0
	_energia_bar.show_percentage = false
	_energia_bar.custom_minimum_size = Vector2(304, 18)
	_energia_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_energia_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb_e_bg := StyleBoxFlat.new()
	sb_e_bg.bg_color = Color(0.16, 0.18, 0.21, 1.0)
	sb_e_bg.set_corner_radius_all(9)
	sb_e_bg.border_color = Color(1.0, 1.0, 1.0, 0.25)
	sb_e_bg.set_border_width_all(1)
	_energia_fill = StyleBoxFlat.new()
	_energia_fill.bg_color = colore_energia(100.0)
	_energia_fill.set_corner_radius_all(9)
	_energia_bar.add_theme_stylebox_override("background", sb_e_bg)
	_energia_bar.add_theme_stylebox_override("fill", _energia_fill)
	evb.add_child(_energia_bar)
	_energia_warning = Label.new()
	_energia_warning.name = "AvvisoEnergia"
	_energia_warning.text = "Attenzione, energia bassa: riposa 10 s, mangia un cibo (+70%) o clicca una fonte nuragica (+30%)"
	_energia_warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_energia_warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_energia_warning.custom_minimum_size = Vector2(304, 0)
	_energia_warning.add_theme_font_size_override("font_size", 15)
	_energia_warning.add_theme_color_override("font_color", Color(1.0, 0.42, 0.24))
	_energia_warning.add_theme_color_override("font_outline_color", Color(0.12, 0.02, 0.01, 0.95))
	_energia_warning.add_theme_constant_override("outline_size", 4)
	_energia_warning.visible = false
	_energia_warning.mouse_filter = Control.MOUSE_FILTER_IGNORE
	evb.add_child(_energia_warning)
	# suggerimento sempre visibile sotto la barra Energia
	var sugg_energia := Label.new()
	sugg_energia.name = "SuggerimentoEnergia"
	sugg_energia.text = "Ricarica: fonte +30% - cibo +70% - riposo 10 s +20% - giaciglio 100%"
	sugg_energia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sugg_energia.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sugg_energia.custom_minimum_size = Vector2(304, 0)
	sugg_energia.add_theme_font_size_override("font_size", 11)
	sugg_energia.add_theme_color_override("font_color", Color(0.82, 0.86, 0.82, 0.95))
	sugg_energia.add_theme_color_override("font_outline_color", Color(0.05, 0.07, 0.09, 0.9))
	sugg_energia.add_theme_constant_override("outline_size", 3)
	sugg_energia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	evb.add_child(sugg_energia)

	var inv_btn := Button.new()
	inv_btn.name = "PulsanteStrumenti"
	inv_btn.text = "STRUMENTI"
	inv_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	# Pulsante Strumenti piu' grande (serve per selezionare gli strumenti);
	# il pulsante MENU resta uguale a destra.
	inv_btn.position = Vector2(-322, 10)
	inv_btn.custom_minimum_size = Vector2(180, 58)
	inv_btn.add_theme_font_size_override("font_size", 21)
	inv_btn.focus_mode = Control.FOCUS_NONE
	inv_btn.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_click", -3.0)
		open_inventory()
	)
	_hud.add_child(inv_btn)

	# Pulsante MAPPA di fianco a STRUMENTI: apre la mappa di tutto il gioco
	_map_btn = Button.new()
	_map_btn.name = "PulsanteMappa"
	_map_btn.text = "MAPPA"
	_map_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_map_btn.position = Vector2(-472, 10)
	_map_btn.custom_minimum_size = Vector2(138, 58)
	_map_btn.add_theme_font_size_override("font_size", 21)
	_map_btn.focus_mode = Control.FOCUS_NONE
	_map_btn.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_click", -3.0)
		open_map()
	)
	_hud.add_child(_map_btn)

	# Piccola bussola a sinistra del pulsante MAPPA: indica la direzione
	# dell'obiettivo corrente della missione e la distanza.
	_bussola = BUSSOLA_SCRIPT.new() as Control
	_bussola.name = "BussolaMissione"
	_bussola.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_bussola.position = Vector2(-560, 10)
	_bussola.size = Vector2(76, 76)
	_bussola.custom_minimum_size = Vector2(76, 76)
	_bussola.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_bussola)

	# Versione del gioco e FPS in piccolo, sotto il joystick in basso a sinistra
	_fps_label = Label.new()
	_fps_label.name = "VersioneFpsLabel"
	_fps_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_fps_label.offset_left = 28.0
	_fps_label.offset_top = -24.0
	_fps_label.offset_right = 340.0
	_fps_label.offset_bottom = -3.0
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_fps_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fps_label.add_theme_font_size_override("font_size", 14)
	_fps_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.88))
	_fps_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	_fps_label.add_theme_constant_override("outline_size", 4)
	_fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fps_label.text = "v%s  ·  %d FPS" % [VERSIONE_GIOCO, int(round(Engine.get_frames_per_second()))]
	_hud.add_child(_fps_label)

	var menu_btn := Button.new()
	menu_btn.text = "MENU"
	menu_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	menu_btn.position = Vector2(-130, 16)
	menu_btn.custom_minimum_size = Vector2(110, 46)
	menu_btn.focus_mode = Control.FOCUS_NONE
	menu_btn.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_click", -3.0)
		open_pause()
	)
	_hud.add_child(menu_btn)

	# --- tracker missione: SCOPO + OBIETTIVO ATTUALE + COSA FARE + suggerimento
	_quest_panel = PanelContainer.new()
	_quest_panel.name = "QuestTracker"
	_quest_panel.position = Vector2(20, 118)
	_quest_panel.custom_minimum_size = Vector2(500, 0)
	_quest_panel.add_theme_stylebox_override("panel", _style(Color(0.055, 0.075, 0.10, 0.82), 14))
	_quest_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_panel.visible = false
	_hud.add_child(_quest_panel)
	var qvb := VBoxContainer.new()
	qvb.add_theme_constant_override("separation", 3)
	qvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_panel.add_child(qvb)
	_quest_title = Label.new()
	_quest_title.name = "QuestTitle"
	_quest_title.add_theme_font_size_override("font_size", 16)
	_quest_title.add_theme_color_override("font_color", COLOR_GOLD)
	_quest_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_title.custom_minimum_size = Vector2(460, 0)
	_quest_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_title)
	_quest_bar = ProgressBar.new()
	_quest_bar.min_value = 0.0
	_quest_bar.max_value = 7.0
	_quest_bar.step = 1.0
	_quest_bar.show_percentage = false
	_quest_bar.custom_minimum_size = Vector2(460, 8)
	_quest_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = Color(1.0, 1.0, 1.0, 0.14)
	sb_bg.set_corner_radius_all(4)
	var sb_fill := StyleBoxFlat.new()
	sb_fill.bg_color = Color(1.0, 0.80, 0.35, 0.95)
	sb_fill.set_corner_radius_all(4)
	_quest_bar.add_theme_stylebox_override("background", sb_bg)
	_quest_bar.add_theme_stylebox_override("fill", sb_fill)
	qvb.add_child(_quest_bar)
	_quest_progress = Label.new()
	_quest_progress.add_theme_font_size_override("font_size", 12)
	_quest_progress.add_theme_color_override("font_color", Color(0.78, 0.88, 1.0))
	_quest_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_progress)

	_quest_objective_header = Label.new()
	_quest_objective_header.text = "OBIETTIVO ATTUALE"
	_quest_objective_header.add_theme_font_size_override("font_size", 11)
	_quest_objective_header.add_theme_color_override("font_color", Color(0.60, 0.80, 1.0))
	_quest_objective_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_objective_header)
	_quest_objective = Label.new()
	_quest_objective.add_theme_font_size_override("font_size", 14)
	_quest_objective.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	_quest_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_objective.custom_minimum_size = Vector2(460, 0)
	_quest_objective.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_objective)

	_quest_scopo_header = Label.new()
	_quest_scopo_header.text = "SCOPO DELLA MISSIONE"
	_quest_scopo_header.add_theme_font_size_override("font_size", 11)
	_quest_scopo_header.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45, 0.95))
	_quest_scopo_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_scopo_header)
	_quest_scopo = Label.new()
	_quest_scopo.add_theme_font_size_override("font_size", 13)
	_quest_scopo.add_theme_color_override("font_color", Color(0.90, 0.93, 0.96))
	_quest_scopo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_scopo.custom_minimum_size = Vector2(460, 0)
	_quest_scopo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_scopo)

	_quest_steps_header = Label.new()
	_quest_steps_header.text = "COSA FARE"
	_quest_steps_header.add_theme_font_size_override("font_size", 11)
	_quest_steps_header.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45, 0.95))
	_quest_steps_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_steps_header)
	_quest_steps_box = VBoxContainer.new()
	_quest_steps_box.name = "QuestSteps"
	_quest_steps_box.add_theme_constant_override("separation", 2)
	_quest_steps_box.custom_minimum_size = Vector2(460, 0)
	_quest_steps_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_steps_box)

	_quest_hint_header = Label.new()
	_quest_hint_header.text = "SUGGERIMENTO"
	_quest_hint_header.add_theme_font_size_override("font_size", 11)
	_quest_hint_header.add_theme_color_override("font_color", Color(1.0, 0.86, 0.55, 0.95))
	_quest_hint_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_hint_header.visible = false
	qvb.add_child(_quest_hint_header)
	_quest_hint = Label.new()
	_quest_hint.add_theme_font_size_override("font_size", 12)
	_quest_hint.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))
	_quest_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_hint.custom_minimum_size = Vector2(460, 0)
	_quest_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_hint.visible = false
	qvb.add_child(_quest_hint)

	_quest_kit_header = Label.new()
	_quest_kit_header.add_theme_font_size_override("font_size", 11)
	_quest_kit_header.add_theme_color_override("font_color", Color(0.72, 0.80, 0.86, 0.9))
	_quest_kit_header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_kit_header.custom_minimum_size = Vector2(460, 0)
	_quest_kit_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_kit_header)

	# --- notifica temporanea delle ricompense
	_reward_banner = PanelContainer.new()
	_reward_banner.name = "RewardBanner"
	_reward_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_reward_banner.position = Vector2(-260, 12)
	_reward_banner.custom_minimum_size = Vector2(520, 44)
	_reward_banner.add_theme_stylebox_override("panel", _style(Color(0.12, 0.10, 0.04, 0.92), 14))
	_reward_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reward_banner.visible = false
	_hud.add_child(_reward_banner)
	_reward_label = Label.new()
	_reward_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reward_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reward_label.add_theme_font_size_override("font_size", 19)
	_reward_label.add_theme_color_override("font_color", COLOR_GOLD)
	_reward_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reward_banner.add_child(_reward_label)

	# --- animazione della mano che prende (overlay HUD)
	_hand_fx = TextureRect.new()
	_hand_fx.name = "ManoPrendeFx"
	_hand_fx.texture = MANO_ICON
	_hand_fx.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hand_fx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hand_fx.set_anchors_preset(Control.PRESET_CENTER)
	_hand_fx.position = Vector2(-75, -75)
	_hand_fx.size = Vector2(150, 150)
	_hand_fx.pivot_offset = Vector2(75, 75)
	_hand_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hand_fx.visible = false
	_hand_fx.modulate.a = 0.0
	_hud.add_child(_hand_fx)


func play_hand_pick_animation() -> void:
	if _hand_fx == null:
		return
	if _hand_tween != null and _hand_tween.is_valid():
		_hand_tween.kill()
	_hand_fx.visible = true
	_hand_fx.modulate = Color(1, 1, 1, 1)
	_hand_fx.position = Vector2(-75 + 125, -75 + 115)
	_hand_fx.scale = Vector2(0.72, 0.72)
	_hand_fx.rotation = -0.35
	_hand_tween = create_tween().set_parallel(true)
	_hand_tween.tween_property(_hand_fx, "position", Vector2(-75, -75), 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_hand_tween.tween_property(_hand_fx, "scale", Vector2(1.08, 1.08), 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_hand_tween.tween_property(_hand_fx, "rotation", 0.12, 0.24)
	_hand_tween.chain().tween_property(_hand_fx, "modulate:a", 0.0, 0.28)
	_hand_tween.tween_callback(func() -> void: _hand_fx.visible = false)


func _on_hand_button() -> void:
	_interact_queued = true
	play_hand_pick_animation()


func _on_action_button() -> void:
	_action_queued = true


func _on_quest_state_changed(_quest_id: String, _new_state: String) -> void:
	update_quest_tracker()


func _svuota_passi_tracker() -> void:
	if _quest_steps_box == null:
		return
	for c in _quest_steps_box.get_children():
		_quest_steps_box.remove_child(c)
		c.queue_free()


func _popola_passi_tracker(passi: Array) -> void:
	_svuota_passi_tracker()
	if _quest_steps_box == null:
		return
	var primo_aperto := true
	for passo_v in passi:
		var passo := passo_v as Dictionary
		var fatto := bool(passo.get("fatto", false))
		var testo := String(passo.get("testo", ""))
		if bool(passo.get("facoltativo", false)):
			testo += " (facoltativo)"
		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.custom_minimum_size = Vector2(440, 0)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.add_theme_font_size_override("font_size", 12)
		if fatto:
			lbl.text = "[x] " + testo
			lbl.add_theme_color_override("font_color", Color(0.62, 0.90, 0.66))
		elif primo_aperto:
			lbl.text = "> " + testo
			lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.72))
			lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08, 0.9))
			lbl.add_theme_constant_override("outline_size", 2)
			primo_aperto = false
		else:
			lbl.text = "[ ] " + testo
			lbl.add_theme_color_override("font_color", Color(0.80, 0.85, 0.90))
		_quest_steps_box.add_child(lbl)


func _imposta_tracker_visibile(visibile: bool) -> void:
	if _quest_panel != null:
		_quest_panel.visible = visibile
	if _quest_objective_header != null:
		_quest_objective_header.visible = visibile
	if _quest_scopo_header != null:
		_quest_scopo_header.visible = visibile
	if _quest_steps_header != null:
		_quest_steps_header.visible = visibile


func update_quest_tracker() -> void:
	if _quest_panel == null or Quests == null:
		return
	# 1) Missione principale attiva: tracker storico a fasi.
	if Quests.is_main_active() or Quests.is_completed(Quests.MAIN_QUEST_ID):
		var id := Quests.MAIN_QUEST_ID
		var q: QuestData = Quests.get_quest(id)
		if q == null:
			_quest_panel.visible = false
			return
		_imposta_tracker_visibile(true)
		_quest_title.text = ("Missione 5 di 5 - " + q.title) if MissioniAree.numero_missione(id) > 0 else q.title
		_quest_objective.text = Quests.get_current_objective_text(id)
		_quest_progress.text = Quests.get_progress_indicator(id)
		var info: Dictionary = Quests.FASI_MAIN.get(Quests.get_main_quest_state(id), {})
		_quest_bar.max_value = float(info.get("totale", 7))
		_quest_bar.value = float(info.get("fase", 1))
		if Quests.is_completed(id):
			_quest_bar.value = _quest_bar.max_value
		_quest_scopo.text = Quests.get_quest_purpose(id)
		_popola_passi_tracker(Quests.get_quest_steps(id))
		_quest_kit_header.text = "Ricompensa: %d monete + distintivo" % q.reward_xp
		var hint := Quests.get_current_hint(id)
		if hint != "" and not Quests.is_completed(id):
			_quest_hint.text = "Suggerimento: " + hint
			_quest_hint.visible = true
			if _quest_hint_header != null:
				_quest_hint_header.visible = true
		else:
			_quest_hint.visible = false
			if _quest_hint_header != null:
				_quest_hint_header.visible = false
		return
	# 2) Nessuna missione principale attiva: mostra la missione del percorso in corso.
	var sid := ""
	var area_att := MissioniAree.area_per_zona(GameState.current_area if GameState.current_area != "" else GameState.zona_selezionata)
	for qid_v in MissioniAree.percorso(area_att):
		if str(qid_v) in GameState.active_quests:
			sid = str(qid_v)
			break
	if sid == "":
		for qid_v in GameState.active_quests:
			var qid := str(qid_v)
			if Quests.get_quest(qid) != null:
				sid = qid
				break
	if sid == "":
		# Nessuna missione attiva: mostra la prossima missione sbloccata del percorso.
		var prossima := MissioniAree.missione_corrente(area_att, GameState.completed_quests)
		var pq: QuestData = Quests.get_quest(prossima) if prossima != "" else null
		if pq != null and Quests.can_accept(prossima):
			_imposta_tracker_visibile(true)
			_quest_title.text = "Prossima: Missione %d di 5 - %s" % [MissioniAree.numero_missione(prossima), pq.title]
			_quest_objective.text = "Parla con " + pq.giver_name + " per accettare la missione."
			_quest_progress.text = "Missioni completate: %d/%d" % [MissioniAree.totale_completate(GameState.completed_quests), MissioniAree.totale_percorso()]
			_quest_bar.max_value = 5.0
			_quest_bar.value = float(MissioniAree.completate_area(area_att, GameState.completed_quests))
			_quest_scopo.text = Quests.get_quest_purpose(prossima)
			var passi_p: Array = [{"testo": "Parla con " + pq.giver_name + " (punto esclamativo giallo) per accettare la missione", "fatto": false, "facoltativo": false}]
			for p_v in Quests.get_quest_steps(prossima):
				passi_p.append(p_v)
			_popola_passi_tracker(passi_p)
			_quest_kit_header.text = "Ricompensa: %d monete + distintivo" % pq.reward_xp
			var hint_p := pq.hint1
			if hint_p == "":
				var infop: Dictionary = Quests.FASI_MAIN.get(Quests.get_main_quest_state(prossima), {})
				hint_p = str(infop.get("hint1", ""))
			_quest_hint.text = "Suggerimento: " + hint_p if hint_p != "" else ""
			_quest_hint.visible = hint_p != ""
			if _quest_hint_header != null:
				_quest_hint_header.visible = hint_p != ""
			return
		_quest_panel.visible = false
		return
	var qs: QuestData = Quests.get_quest(sid)
	if qs == null:
		_quest_panel.visible = false
		return
	_imposta_tracker_visibile(true)
	var num_s := MissioniAree.numero_missione(sid)
	if num_s > 0:
		_quest_title.text = "Missione %d di 5 - %s" % [num_s, qs.title]
	else:
		_quest_title.text = "Incontro facoltativo - " + qs.title
	_quest_objective.text = Quests.get_quest_current_objective(sid)
	_quest_progress.text = Quests.get_quest_progress_indicator(sid)
	var tot := 0
	var fatti := 0
	for obj in qs.objectives:
		var o := obj as QuestObjective
		if o != null and not o.optional:
			tot += 1
			if Quests.get_progress(sid, o.id) >= o.required:
				fatti += 1
	_quest_bar.max_value = float(maxi(tot, 1))
	_quest_bar.value = float(fatti)
	_quest_scopo.text = Quests.get_quest_purpose(sid)
	_popola_passi_tracker(Quests.get_quest_steps(sid))
	_quest_kit_header.text = "Ricompensa: %d monete + distintivo" % qs.reward_xp
	var hint_s := Quests.get_current_hint(sid)
	if hint_s == "" and qs.hint1 != "":
		hint_s = qs.hint1
	if hint_s != "":
		_quest_hint.text = "Suggerimento: " + hint_s
		_quest_hint.visible = true
		if _quest_hint_header != null:
			_quest_hint_header.visible = true
	else:
		_quest_hint.visible = false
		if _quest_hint_header != null:
			_quest_hint_header.visible = false

func show_reward(text: String) -> void:
	if _reward_banner == null or _reward_label == null:
		return
	_reward_label.text = text
	_reward_banner.visible = true
	_reward_timer = 4.5


func update_counter() -> void:
	if _counter == null:
		return
	_counter.text = "Reperti: %d / %d" % [GameState.collected.size(), Catalog.total_collectibles()]


func update_status() -> void:
	if _status == null:
		return
	var area_att := MissioniAree.area_per_zona(GameState.current_area if GameState.current_area != "" else GameState.zona_selezionata)
	var testo := "Monete del Tempo: %d · Missioni completate: %d/%d (%s %d/5)" % [
		GameState.coins_earned,
		MissioniAree.totale_completate(GameState.completed_quests),
		MissioniAree.totale_percorso(),
		str(MissioniAree.NOMI_AREE.get(area_att, "Gallura")),
		MissioniAree.completate_area(area_att, GameState.completed_quests)]
	if _tool_hint != "":
		testo += "\n" + _tool_hint
	var ris: Array[String] = []
	for rid in ["legna", "grano"]:
		var q := GameState.get_resource(rid)
		if q > 0:
			ris.append("%s x%d" % [str(rid).capitalize(), q])
	if not ris.is_empty():
		testo += "\nRisorse: " + " · ".join(ris)
	_status.text = testo
	update_quest_tracker()
	_aggiorna_progressi_pausa()
	if _panel_encyclopedia != null and _panel_encyclopedia.visible:
		_refresh_enc_topics()


func _aggiorna_progressi_pausa() -> void:
	if _progress_label == null:
		return
	var righe: Array[String] = []
	righe.append("Monete del Tempo: %d - Distintivi: %d/%d - Capitoli: %d" % [GameState.coins_earned, GameState.medals.size(), MedalCatalog.total(), GameState.chapters.size()])
	righe.append("Missioni completate: %d/%d (%s)" % [MissioniAree.totale_completate(GameState.completed_quests), MissioniAree.totale_percorso(), MissioniAree.riepilogo_percorsi(GameState.completed_quests)])
	var ris: Array[String] = []
	for rid in ["legna", "grano"]:
		var q := GameState.get_resource(rid)
		if q > 0:
			ris.append("%s x%d" % [str(rid).capitalize(), q])
	if not ris.is_empty():
		righe.append("Risorse: " + " · ".join(ris))
	righe.append("Energia: camminata -9% / 5 s, corsa massima -16% / 5 s; da fermo 10 s +20% (poi 5 min); cibo +70%; fonte nuragica +30%; giaciglio 100%; a 0% torni al punto di partenza e riprendi la missione in corso.")
	righe.append("Missioni attive:")
	if GameState.active_quests.is_empty():
		righe.append("- Nessuna missione attiva")
	else:
		for qid_v in GameState.active_quests:
			var qid := str(qid_v)
			var q := Quests.get_quest(qid)
			if q != null:
				righe.append("• " + q.title)
				righe.append(Quests.get_quest_progress_text(qid))
	_progress_label.text = "\n".join(righe)


func set_tool_hint(text: String) -> void:
	_tool_hint = text
	update_status()


func show_info_card(title: String, body: String) -> void:
	AudioManager.play_ui("ui_book_open", -3.0)
	_freeze(true)
	_popup_title.text = title
	_popup_body.text = body
	_popup_image.visible = false
	_clear_buttons()
	_add_button("Chiudi", close_popup)
	_popup.visible = true


func show_dialogue_card(title: String, body: String, action_text: String = "", action_cb: Callable = Callable()) -> void:
	AudioManager.play_ui("ui_page", -4.0)
	_freeze(true)
	_popup_title.text = title
	_popup_body.text = body
	_popup_image.visible = false
	_clear_buttons()
	if action_text != "" and action_cb.is_valid():
		_add_button(action_text, func() -> void:
			action_cb.call()
			close_popup()
		)
	_add_button("Chiudi", close_popup)
	_popup.visible = true


func set_prompt(text: String) -> void:
	if _prompt == null:
		return
	_prompt.text = ("[E] " if not _touch else "") + text
	_prompt.visible = true


func clear_prompt() -> void:
	if _prompt:
		_prompt.visible = false


func show_toast(text: String) -> void:
	if _toast == null:
		return
	_toast.text = text
	_toast.visible = true
	_toast_timer = 2.4


# ---------------------------------------------------------------- Popup educativo

func _build_popup() -> void:
	_popup = PanelContainer.new()
	_popup.set_anchors_preset(Control.PRESET_CENTER)
	_popup.custom_minimum_size = Vector2(820, 560)
	_popup.position = Vector2(-410, -280)
	_popup.add_theme_stylebox_override("panel", _style(COLOR_BG, 18))
	add_child(_popup)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_popup.add_child(vb)

	_popup_title = Label.new()
	_popup_title.add_theme_font_size_override("font_size", 28)
	_popup_title.add_theme_color_override("font_color", COLOR_GOLD)
	_popup_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_popup_title)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	vb.add_child(row)

	_popup_image = TextureRect.new()
	_popup_image.custom_minimum_size = Vector2(220, 220)
	_popup_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_popup_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_popup_image.visible = false
	row.add_child(_popup_image)

	_popup_body = RichTextLabel.new()
	_popup_body.bbcode_enabled = true
	_popup_body.fit_content = false
	_popup_body.custom_minimum_size = Vector2(560, 340)
	_popup_body.add_theme_font_size_override("normal_font_size", 18)
	row.add_child(_popup_body)

	_popup_audio = AudioStreamPlayer.new()
	vb.add_child(_popup_audio)

	_popup_buttons = HBoxContainer.new()
	_popup_buttons.add_theme_constant_override("separation", 12)
	_popup_buttons.alignment = BoxContainer.ALIGNMENT_END
	vb.add_child(_popup_buttons)


func show_education(content: EducationalContent, npc: EducationalNPCData = null) -> void:
	AudioManager.play_ui("ui_book_open", -3.0)
	_freeze(true)
	_popup_title.text = content.title
	var text := content.description
	if content.subtitles != "":
		text += "\n\n[i]" + content.subtitles + "[/i]"
	if content.narration_audio == null:
		text += "\n\n[color=#a0a0a0](audio non ancora disponibile)[/color]"
	_popup_body.text = text
	if content.thumbnail != null:
		_popup_image.texture = content.thumbnail
		_popup_image.visible = true
	else:
		_popup_image.visible = false
	_clear_buttons()

	if content.narration_audio != null:
		_popup_audio.stream = content.narration_audio
		_popup_audio.play()
		_add_button("Riascolta", func() -> void: _popup_audio.play())

	_add_button("Chiudi", close_popup)
	_popup.visible = true
	GameState.mark_heard(content.id)


func show_item_card(data: CollectibleData) -> void:
	AudioManager.play_ui("ui_pluck", -2.0)
	_freeze(true)
	_popup_title.text = "Nuovo reperto: " + data.display_name
	var text := data.description
	if data.historical_period != "":
		text += "\n\n[color=#c8c8c8]Periodo: " + data.historical_period + "[/color]"
	if data.source_references != "":
		text += "\n[color=#8f8f8f]Fonti: " + data.source_references + "[/color]"
	if data.narration_audio == null:
		text += "\n\n[color=#a0a0a0](audio non ancora disponibile)[/color]"
	_popup_body.text = text
	if data.thumbnail != null:
		_popup_image.texture = data.thumbnail
		_popup_image.visible = true
	else:
		_popup_image.visible = false
	_clear_buttons()
	if data.narration_audio != null:
		_popup_audio.stream = data.narration_audio
		_popup_audio.play()
		_add_button("Riascolta", func() -> void: _popup_audio.play())
	_add_button("Aggiungi alla collezione", close_popup)
	_popup.visible = true
	update_counter()


func close_popup() -> void:
	if _popup != null and _popup.visible:
		AudioManager.play_ui("ui_close", -5.0)
	_popup.visible = false
	if _popup_audio.playing:
		_popup_audio.stop()
	_freeze(false)
	update_counter()


func _clear_buttons() -> void:
	for c in _popup_buttons.get_children():
		c.queue_free()


func _add_button(text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(140, 44)
	b.pressed.connect(func() -> void: AudioManager.play_ui("ui_click", -3.0))
	b.pressed.connect(cb)
	_popup_buttons.add_child(b)


func _freeze(v: bool) -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p != null and p is PlayerController:
		(p as PlayerController).frozen = v
		if v:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif not _touch:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# ---------------------------------------------------------------- Collezione

func _build_collection() -> void:
	_panel_collection = PanelContainer.new()
	_panel_collection.set_anchors_preset(Control.PRESET_CENTER)
	_panel_collection.custom_minimum_size = Vector2(820, 520)
	_panel_collection.position = Vector2(-410, -260)
	_panel_collection.add_theme_stylebox_override("panel", _style(COLOR_BG, 18))
	add_child(_panel_collection)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	_panel_collection.add_child(vb)

	var title := Label.new()
	title.text = "La mia collezione"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(780, 380)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	var list := VBoxContainer.new()
	list.name = "List"
	list.add_theme_constant_override("separation", 8)
	list.custom_minimum_size = Vector2(760, 0)
	scroll.add_child(list)

	var close := Button.new()
	close.text = "Chiudi"
	close.custom_minimum_size = Vector2(140, 44)
	close.pressed.connect(close_collection)
	vb.add_child(close)


func open_collection() -> void:
	AudioManager.play_ui("ui_open", -4.0)
	var list := _panel_collection.find_child("List", true, false) as VBoxContainer
	if list == null:
		push_error("collezione: lista non trovata")
		return
	for c in list.get_children():
		c.queue_free()
	for data in Catalog.COLLECTIBLES:
		var found := GameState.is_collected(data.id)
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", _style(Color(0.12, 0.15, 0.19, 0.9), 10))
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		row.add_child(hb)
		var thumb := ColorRect.new()
		thumb.custom_minimum_size = Vector2(54, 54)
		thumb.color = Color(0.7, 0.5, 0.2) if found else Color(0.25, 0.27, 0.30)
		hb.add_child(thumb)
		var vb2 := VBoxContainer.new()
		hb.add_child(vb2)
		var n := Label.new()
		n.text = data.display_name if found else "??? (da scoprire)"
		n.add_theme_font_size_override("font_size", 20)
		vb2.add_child(n)
		var d := Label.new()
		d.text = data.description if found else "Esplora l'area per trovarlo."
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(640, 0)
		d.add_theme_font_size_override("font_size", 15)
		d.add_theme_color_override("font_color", Color(0.8, 0.82, 0.85))
		vb2.add_child(d)
		list.add_child(row)
	# Sezione Distintivi: uno per ogni missione conclusa.
	var badge_title := Label.new()
	badge_title.text = "Distintivi: %d / %d · Missioni completate: %d / %d" % [GameState.medals.size(), MedalCatalog.total(), MissioniAree.totale_completate(GameState.completed_quests), MissioniAree.totale_percorso()]
	badge_title.add_theme_font_size_override("font_size", 24)
	badge_title.add_theme_color_override("font_color", COLOR_GOLD)
	list.add_child(badge_title)
	for mid_v in MedalCatalog.MEDALS.keys():
		var mid := str(mid_v)
		var preso := mid in GameState.medals
		var info_m: Dictionary = MedalCatalog.get_medal(mid)
		var brow := PanelContainer.new()
		brow.add_theme_stylebox_override("panel", _style(Color(0.12, 0.15, 0.19, 0.9) if preso else Color(0.09, 0.10, 0.12, 0.7), 10))
		var bhb := HBoxContainer.new()
		bhb.add_theme_constant_override("separation", 12)
		brow.add_child(bhb)
		var medaglia := ColorRect.new()
		medaglia.custom_minimum_size = Vector2(42, 42)
		medaglia.color = Color(1.0, 0.78, 0.25) if preso else Color(0.24, 0.26, 0.29)
		bhb.add_child(medaglia)
		var bvb := VBoxContainer.new()
		bhb.add_child(bvb)
		var bn := Label.new()
		bn.text = str(info_m.get("name", mid)) if preso else "??? (missione da completare)"
		bn.add_theme_font_size_override("font_size", 18)
		bvb.add_child(bn)
		var bd := Label.new()
		bd.text = str(info_m.get("description", "")) if preso else "Completa la missione per ottenere questo distintivo."
		bd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bd.custom_minimum_size = Vector2(640, 0)
		bd.add_theme_font_size_override("font_size", 13)
		bd.add_theme_color_override("font_color", Color(0.8, 0.82, 0.85))
		bvb.add_child(bd)
		list.add_child(brow)
	_panel_collection.visible = true
	hide_hud_only()


func close_collection() -> void:
	AudioManager.play_ui("ui_close", -4.0)
	_panel_collection.visible = false
	if _coll_from_pause:
		_coll_from_pause = false
		open_pause()
	elif get_tree().get_first_node_in_group("player") != null:
		show_hud()


func _find_list(root: Node) -> VBoxContainer:
	for c in root.get_children():
		if c is VBoxContainer:
			var r := _find_list(c)
			if r != null:
				return r
		if c.name == "List" and c is VBoxContainer:
			return c
	return null


# ---------------------------------------------------------------- Enciclopedia

func _build_encyclopedia() -> void:
	_panel_encyclopedia = PanelContainer.new()
	_panel_encyclopedia.set_anchors_preset(Control.PRESET_CENTER)
	_panel_encyclopedia.custom_minimum_size = Vector2(880, 540)
	_panel_encyclopedia.position = Vector2(-440, -270)
	_panel_encyclopedia.add_theme_stylebox_override("panel", _style(COLOR_BG, 18))
	add_child(_panel_encyclopedia)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_panel_encyclopedia.add_child(vb)

	var title := Label.new()
	title.text = "Conosciamo i Nuragici"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(title)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	vb.add_child(row)

	_enc_list = VBoxContainer.new()
	_enc_list.name = "Topics"
	_enc_list.custom_minimum_size = Vector2(280, 400)
	row.add_child(_enc_list)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(540, 400)
	row.add_child(right)
	_detail_title = Label.new()
	_detail_title.add_theme_font_size_override("font_size", 24)
	_detail_title.add_theme_color_override("font_color", COLOR_GOLD)
	right.add_child(_detail_title)
	_detail_body = RichTextLabel.new()
	_detail_body.bbcode_enabled = true
	_detail_body.custom_minimum_size = Vector2(530, 350)
	_detail_body.add_theme_font_size_override("normal_font_size", 17)
	right.add_child(_detail_body)

	var close := Button.new()
	close.text = "Chiudi"
	close.custom_minimum_size = Vector2(140, 44)
	close.pressed.connect(close_encyclopedia)
	vb.add_child(close)


func _refresh_enc_topics() -> void:
	if _enc_list == null:
		return
	for c in _enc_list.get_children():
		c.queue_free()
	for content_v in Catalog.CONTENT:
		var content := content_v as EducationalContent
		if content == null:
			continue
		var unlocked := GameState.is_content_unlocked(content.id)
		var b := Button.new()
		b.text = content.title if unlocked else "??? (da scoprire)"
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(260, 42)
		b.disabled = not unlocked
		b.pressed.connect(_show_topic.bind(content))
		_enc_list.add_child(b)


func open_encyclopedia() -> void:
	AudioManager.play_ui("ui_book_open", -4.0)
	_panel_encyclopedia.visible = true
	hide_hud_only()
	_refresh_enc_topics()
	var scelta: EducationalContent = null
	for content_v in Catalog.CONTENT:
		var content := content_v as EducationalContent
		if content != null and GameState.is_content_unlocked(content.id):
			scelta = content
			break
	if scelta == null and Catalog.CONTENT.size() > 0:
		scelta = Catalog.CONTENT[0] as EducationalContent
	if scelta != null:
		_show_topic(scelta)


func close_encyclopedia() -> void:
	AudioManager.play_ui("ui_book_close", -4.0)
	_panel_encyclopedia.visible = false
	if _enc_from_pause:
		_enc_from_pause = false
		open_pause()
	elif get_tree().get_first_node_in_group("player") != null:
		show_hud()


func _show_topic(content: EducationalContent) -> void:
	AudioManager.play_ui("ui_page", -6.0)
	if not GameState.is_content_unlocked(content.id):
		_detail_title.text = "Scheda non ancora sbloccata"
		_detail_body.text = "Esplora il mondo, osserva gli oggetti e completa le missioni per sbloccare questa scheda dell'enciclopedia."
		return
	_detail_title.text = content.title
	var t := content.description
	if content.subtitles != "":
		t += "\n\n[i]" + content.subtitles + "[/i]"
	if content.historical_period != "":
		t += "\n\n[color=#c8c8c8]Periodo: " + content.historical_period + "[/color]"
	if content.source_references != "":
		t += "\n[color=#8f8f8f]Fonti: " + content.source_references + "[/color]"
	_detail_body.text = t


func hide_hud_only() -> void:
	if _hud:
		_hud.visible = false


# ---------------------------------------------------------------- Inventario e strumenti

func _build_inventory() -> void:
	_panel_inventory = PanelContainer.new()
	_panel_inventory.set_anchors_preset(Control.PRESET_CENTER)
	_panel_inventory.custom_minimum_size = Vector2(860, 610)
	_panel_inventory.position = Vector2(-430, -305)
	_panel_inventory.add_theme_stylebox_override("panel", _style(COLOR_BG, 18))
	add_child(_panel_inventory)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_panel_inventory.add_child(vb)

	var title := Label.new()
	title.text = "Strumenti e inventario"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Scorri con mouse, frecce o W/S per scegliere; premi Invio/E o clicca uno strumento posseduto per equipaggiarlo. Tasti: F/R torcia e strumento, I inventario. Su touch usa AZIONE. I cibi danno +70% energia; clicca una fonte nuragica per +30%."
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.custom_minimum_size = Vector2(820, 0)
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color(0.80, 0.84, 0.88))
	vb.add_child(subtitle)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(820, 440)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vb.add_child(scroll)
	_inventory_scroll = scroll

	_inventory_grid = GridContainer.new()
	_inventory_grid.name = "Griglia"
	_inventory_grid.columns = 3
	_inventory_grid.add_theme_constant_override("h_separation", 12)
	_inventory_grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(_inventory_grid)

	# Costruisce gli slot UNA SOLA VOLTA all'avvio (icone comprese): all'apertura
	# della schermata si aggiornano solo testi/colori, senza blocchi o ricariche.
	_inventory_slots = {}
	_inventory_ids = []
	for id_v in ToolCatalog.ids():
		var id := str(id_v)
		var info: Dictionary = ToolCatalog.get_tool(id)
		var b := Button.new()
		b.name = "Slot_" + id
		b.custom_minimum_size = Vector2(258, 132)
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.pressed.connect(_equip_from_inventory.bind(id))

		var icon_path: String = str(info.get("icon", ""))
		if icon_path != "" and ResourceLoader.exists(icon_path):
			var tr := TextureRect.new()
			tr.name = "Icona"
			var tex: Texture2D = load(icon_path) as Texture2D
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.position = Vector2(10, 12)
			tr.size = Vector2(96, 96)
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(tr)

		var lbl_name := Label.new()
		lbl_name.name = "Nome"
		lbl_name.add_theme_font_size_override("font_size", 20)
		lbl_name.position = Vector2(114, 12)
		lbl_name.size = Vector2(136, 28)
		lbl_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lbl_name)

		var lbl_desc := Label.new()
		lbl_desc.name = "Descrizione"
		lbl_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_desc.add_theme_font_size_override("font_size", 12)
		lbl_desc.add_theme_color_override("font_color", Color(0.80, 0.83, 0.87))
		lbl_desc.position = Vector2(114, 42)
		lbl_desc.size = Vector2(136, 62)
		lbl_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lbl_desc)

		var lbl_stato := Label.new()
		lbl_stato.name = "Stato"
		lbl_stato.add_theme_font_size_override("font_size", 12)
		lbl_stato.position = Vector2(114, 104)
		lbl_stato.size = Vector2(138, 22)
		lbl_stato.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lbl_stato)

		_inventory_grid.add_child(b)
		_inventory_slots[id] = b
		_inventory_ids.append(id)
	_inventory_selected = 0
	_refresh_inventory()

	var close := Button.new()
	close.text = "Chiudi"
	close.custom_minimum_size = Vector2(140, 44)
	close.pressed.connect(close_inventory)
	vb.add_child(close)


func _refresh_inventory() -> void:
	if _inventory_grid == null:
		return
	var player := get_tree().get_first_node_in_group("player")
	var equipaggiato := ""
	if player != null:
		equipaggiato = str(player.get("equipped_tool"))
	_inventory_selected = clampi(_inventory_selected, 0, maxi(_inventory_ids.size() - 1, 0))
	var id_sel := str(_inventory_ids[_inventory_selected]) if _inventory_selected < _inventory_ids.size() else ""
	for id_v in _inventory_ids:
		var id := str(id_v)
		var info: Dictionary = ToolCatalog.get_tool(id)
		var posseduto := GameState.has_tool(id)
		var attivo := posseduto and id == equipaggiato
		var sel := id == id_sel
		var b := _inventory_slots.get(id) as Button
		if b == null:
			continue
		var sb := StyleBoxFlat.new()
		if attivo:
			sb.bg_color = Color(0.20, 0.17, 0.10, 0.96)
		elif sel:
			sb.bg_color = Color(0.14, 0.20, 0.28, 0.96)
		else:
			sb.bg_color = Color(0.12, 0.15, 0.19, 0.94)
		sb.border_color = COLOR_GOLD if attivo else (Color(0.72, 0.85, 1.0) if sel else Color(0.35, 0.40, 0.46))
		sb.set_border_width_all(3 if sel else (2 if attivo else 1))
		sb.set_corner_radius_all(12)
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, sb)

		var tr := b.get_node_or_null("Icona") as TextureRect
		if tr != null:
			tr.modulate = Color(1, 1, 1, 1) if posseduto else Color(0.35, 0.35, 0.35, 0.55)
		var lbl_name := b.get_node_or_null("Nome") as Label
		if lbl_name != null:
			lbl_name.text = str(info.get("name", id)) if posseduto else "??? (da trovare)"
			lbl_name.add_theme_color_override("font_color", COLOR_GOLD if posseduto else Color(0.6, 0.62, 0.65))
		var lbl_desc := b.get_node_or_null("Descrizione") as Label
		if lbl_desc != null:
			lbl_desc.text = str(info.get("description", "")) if posseduto else "Esplora il mondo per trovarlo."
		var lbl_stato := b.get_node_or_null("Stato") as Label
		if lbl_stato != null:
			if attivo:
				lbl_stato.text = "EQUIPAGGIATO"
				lbl_stato.add_theme_color_override("font_color", COLOR_GOLD)
			elif posseduto:
				lbl_stato.text = str(info.get("use", "")) if str(info.get("use", "")) != "" else "Premi per equipaggiare"
				lbl_stato.add_theme_color_override("font_color", Color(0.70, 0.90, 0.72))
			else:
				lbl_stato.text = "Non posseduto"
				lbl_stato.add_theme_color_override("font_color", Color(0.55, 0.57, 0.60))


func _muovi_selezione_inventario(passi: int) -> void:
	if _inventory_ids.is_empty():
		return
	_inventory_selected = clampi(_inventory_selected + passi, 0, _inventory_ids.size() - 1)
	_refresh_inventory()
	_assicura_slot_visibile()


func _assicura_slot_visibile() -> void:
	if _inventory_scroll == null or _inventory_selected < 0 or _inventory_selected >= _inventory_ids.size():
		return
	var id := str(_inventory_ids[_inventory_selected])
	var b := _inventory_slots.get(id) as Control
	if b != null:
		_inventory_scroll.ensure_control_visible(b)


func _attiva_slot_inventario() -> void:
	if _inventory_selected < 0 or _inventory_selected >= _inventory_ids.size():
		return
	_equip_from_inventory(str(_inventory_ids[_inventory_selected]))


func open_inventory() -> void:
	AudioManager.play_ui("ui_open", -4.0)
	# Selezione iniziale: strumento equipaggiato, altrimenti il primo posseduto.
	var player := get_tree().get_first_node_in_group("player")
	var eq := ""
	if player != null:
		eq = str(player.get("equipped_tool"))
	var idx := 0
	if eq != "" and _inventory_ids.has(eq):
		idx = _inventory_ids.find(eq)
	else:
		for i in range(_inventory_ids.size()):
			if GameState.has_tool(str(_inventory_ids[i])):
				idx = i
				break
	_inventory_selected = idx
	_refresh_inventory()
	_panel_inventory.visible = true
	hide_hud_only()
	_freeze(true)
	call_deferred("_assicura_slot_visibile")


func close_inventory() -> void:
	AudioManager.play_ui("ui_close", -4.0)
	_panel_inventory.visible = false
	if _inv_from_pause:
		_inv_from_pause = false
		open_pause()
	elif get_tree().get_first_node_in_group("player") != null:
		show_hud()
		_freeze(false)


func _pause_inventory() -> void:
	_inv_from_pause = true
	_pause.visible = false
	open_inventory()


func _equip_from_inventory(id: String) -> void:
	if not GameState.has_tool(id):
		AudioManager.play_ui("ui_error", -4.0)
		show_toast("Non hai ancora: " + ToolCatalog.display_name(id))
		return
	# Cibi (pagnotta, formaggio, banchetto, borraccia): selezionandoli in
	# Strumenti e inventario si consumano e ricaricano l'energia (+70%).
	var info_cibo: Dictionary = ToolCatalog.get_tool(id)
	var ricarica := float(info_cibo.get("energia", 0.0))
	if ricarica > 0.0:
		if _energia >= 99.5:
			AudioManager.play_ui("ui_error", -4.0)
			show_toast("Energia gia' al massimo: conserva " + ToolCatalog.display_name(id))
			_refresh_inventory()
			return
		AudioManager.play_ui("ui_select", -3.0)
		GameState.remove_tool(id)
		_energia = clampf(_energia + ricarica, 0.0, 100.0)
		_aggiorna_visual_energia()
		var player_c := get_tree().get_first_node_in_group("player")
		if player_c != null and str(player_c.get("equipped_tool")) == id and player_c.has_method("disequipaggia"):
			player_c.call("disequipaggia")
		_refresh_inventory()
		show_toast("Hai consumato " + ToolCatalog.display_name(id) + ": Energia +%d%% (ora %d%%)" % [int(ricarica), int(round(_energia))])
		close_inventory()
		return
	AudioManager.play_ui("ui_select", -3.0)
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("equip_tool"):
		player.call("equip_tool", id)
		show_toast("Equipaggiato: " + ToolCatalog.display_name(id))
	_refresh_inventory()
	# Scelta effettuata: la schermata Strumenti e inventario si chiude da sola.
	close_inventory()


func _on_inventory_changed() -> void:
	if _panel_inventory != null and _panel_inventory.visible:
		_refresh_inventory()


# ---------------------------------------------------------------- Pausa

func _build_pause() -> void:
	_pause = PanelContainer.new()
	_pause.set_anchors_preset(Control.PRESET_CENTER)
	_pause.position = Vector2(-230, -340)
	_pause.custom_minimum_size = Vector2(460, 680)
	_pause.add_theme_stylebox_override("panel", _style(COLOR_BG, 18))
	_pause.visible = false
	add_child(_pause)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_pause.add_child(vb)

	var t := Label.new()
	t.text = "Pausa"
	t.add_theme_font_size_override("font_size", 28)
	t.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(t)

	_progress_label = Label.new()
	_progress_label.name = "Progressi"
	_progress_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_progress_label.custom_minimum_size = Vector2(420, 0)
	_progress_label.add_theme_font_size_override("font_size", 12)
	_progress_label.add_theme_color_override("font_color", Color(0.84, 0.90, 0.95))
	vb.add_child(_progress_label)

	_pause_button(vb, "Continua", close_pause)
	_pause_view_button = _pause_button(vb, _testo_vista(), _toggle_vista)
	_pause_button(vb, "Strumenti e inventario", _pause_inventory)
	_pause_button(vb, "La mia collezione", _pause_collection)
	_pause_button(vb, "Conosciamo i Nuragici", _pause_encyclopedia)
	_pause_button(vb, "Salva", _pause_save)
	_pause_button(vb, "Torna al menu", _pause_to_menu)


func _pause_button(parent: VBoxContainer, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(340, 44)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(func() -> void: AudioManager.play_ui("ui_click", -3.0))
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _testo_vista() -> String:
	return "Vista: Prima persona (cambia)" if GameState.is_first_person() else "Vista: Terza persona (cambia)"


func _toggle_vista() -> void:
	var nuovo := "first" if GameState.get_camera_mode() == "third" else "third"
	GameState.set_camera_mode(nuovo)
	GameState.save_game()
	if _pause_view_button != null:
		_pause_view_button.text = _testo_vista()
	show_toast("Vista: " + ("Prima persona" if nuovo == "first" else "Terza persona"))


func open_pause() -> void:
	AudioManager.play_ui("ui_open", -4.0)
	_aggiorna_progressi_pausa()
	if _pause_view_button != null:
		_pause_view_button.text = _testo_vista()
	_pause.visible = true
	hide_hud_only()
	_freeze(true)


func close_pause() -> void:
	AudioManager.play_ui("ui_close", -4.0)
	_pause.visible = false
	show_hud()
	_freeze(false)


func _pause_collection() -> void:
	_coll_from_pause = true
	_pause.visible = false
	open_collection()


func _pause_encyclopedia() -> void:
	_enc_from_pause = true
	_pause.visible = false
	open_encyclopedia()


func _pause_save() -> void:
	GameState.save_game()
	show_toast("Progressi salvati")


func _pause_to_menu() -> void:
	GameState.save_game()
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")


# ---------------------------------------------------------------- Energia

func colore_energia(valore: float) -> Color:
	# verde al 100%, giallo a meta', rosso verso lo zero
	var r := clampf(valore / 100.0, 0.0, 1.0)
	if r >= 0.5:
		return Color(0.95, 0.78, 0.18).lerp(Color(0.22, 0.82, 0.32), (r - 0.5) / 0.5)
	return Color(0.86, 0.14, 0.11).lerp(Color(0.95, 0.78, 0.18), r / 0.5)


func reset_energia() -> void:
	_energia = 100.0
	_energia_timer_sforzo = 0.0
	_energia_timer_riposo = 0.0
	_energia_riposo_cooldown = 0.0
	_energia_bassa = false
	if AudioManager != null and AudioManager.has_method("set_energia_bassa"):
		AudioManager.call("set_energia_bassa", false)
	_aggiorna_visual_energia()


func imposta_energia(valore: float) -> void:
	_energia = clampf(valore, 0.0, 100.0)
	_energia_timer_sforzo = 0.0
	_energia_timer_riposo = 0.0
	_energia_riposo_cooldown = 0.0
	_aggiorna_visual_energia()


func aggiungi_energia(quantita: float) -> float:
	_energia = clampf(_energia + quantita, 0.0, 100.0)
	_aggiorna_visual_energia()
	return _energia


func danneggia_energia(quantita: float) -> float:
	# Danno diretto (es. urto del cinghiale): se scende a 0 si azzerano i progressi.
	if quantita <= 0.0:
		return _energia
	_energia = maxf(0.0, _energia - quantita)
	_aggiorna_visual_energia()
	if _energia <= 0.0:
		_azzera_progressi_energia_zero()
	return _energia


func energia_attuale() -> float:
	return _energia


func cooldown_riposo_attuale() -> float:
	return _energia_riposo_cooldown


func aggiorna_energia(delta: float) -> void:
	if GameState.modo_visita:
		return
	if _energia_bar == null or delta <= 0.0:
		return
	var pl := get_tree().get_first_node_in_group("player") as CharacterBody3D
	if pl == null:
		return
	if pl is PlayerController and (pl as PlayerController).frozen:
		return
	var dt_riposo := delta
	if _energia_riposo_cooldown > 0.0:
		if delta >= _energia_riposo_cooldown:
			dt_riposo = delta - _energia_riposo_cooldown
			_energia_riposo_cooldown = 0.0
		else:
			_energia_riposo_cooldown -= delta
			dt_riposo = 0.0
	var sp := Vector2(pl.velocity.x, pl.velocity.z).length()
	if sp > 0.35:
		_energia_timer_riposo = 0.0
		_energia_timer_sforzo += delta
		while _energia_timer_sforzo >= 5.0:
			_energia_timer_sforzo -= 5.0
			# 9% ogni 5 s di camminata, 16% ogni 5 s correndo alla massima velocita'
			if sp >= 5.4:
				_energia = maxf(0.0, _energia - 16.0)
			else:
				_energia = maxf(0.0, _energia - 9.0)
			if _energia <= 0.0:
				_azzera_progressi_energia_zero()
				return
	else:
		_energia_timer_sforzo = 0.0
		# Da fermo: 10 s di riposo recuperano il 20% di energia; poi servono
		# 5 minuti prima che questa possibilita' si riattivi.
		if _energia_riposo_cooldown <= 0.0 and _energia < 99.5:
			_energia_timer_riposo += dt_riposo
			while _energia_timer_riposo >= ENERGIA_RIPOSO_SEC and _energia_riposo_cooldown <= 0.0:
				_energia_timer_riposo -= ENERGIA_RIPOSO_SEC
				_energia = minf(100.0, _energia + ENERGIA_RIPOSO_RECUPERO)
				_energia_riposo_cooldown = ENERGIA_RIPOSO_COOLDOWN
				show_toast("Riposo: Energia +%d%% (ora %d%%)" % [int(ENERGIA_RIPOSO_RECUPERO), int(round(_energia))])
		else:
			_energia_timer_riposo = 0.0
	_aggiorna_visual_energia()


func ripristina_oggetti_mondo() -> void:
	# Reinserisce in gioco gli oggetti consumati o esauriti (grano, ceppi,
	# strumenti raccolti, ponti, enigmi) e riporta gli interni a "fuori".
	# Usato dopo caduta nel fiume o energia a 0, senza toccare la missione.
	var scena := get_tree().current_scene
	if scena != null:
		for n_v in scena.find_children("*", "ToolComponent", true, false):
			var tc := n_v as ToolComponent
			if tc != null:
				tc.ripristina()
		for n_v in scena.find_children("*", "ResourceNodeComponent", true, false):
			var rn := n_v as ResourceNodeComponent
			if rn != null:
				rn.ripristina()
	for n_v in get_tree().get_nodes_in_group("plank_slots"):
		var ps := n_v as PlankBridgeSlot
		if ps != null and ps.is_placed():
			ps.rimuovi_ponte()
	if scena != null:
		for n_v in scena.find_children("*", "PuzzleManager", true, false):
			var pm := n_v as PuzzleManager
			if pm != null:
				pm.reset_puzzle()
	for grp in ["limite_camera_domus", "limite_camera_pozzo", "interno_ambienti"]:
		for n_v in get_tree().get_nodes_in_group(String(grp)):
			if n_v == null:
				continue
			if "_dentro" in n_v:
				n_v.set("_dentro", false)
			if "_modo" in n_v:
				n_v.set("_modo", "fuori")


func _azzera_progressi_energia_zero() -> void:
	# Energia a 0%: la missione in corso NON viene azzerata. Il giocatore torna
	# al punto di partenza dell'area con energia piena e riprende dal passo in
	# cui era; gli oggetti consumati tornano in gioco (ripristina_oggetti_mondo).
	GameState.save_game()
	var pl := get_tree().get_first_node_in_group("player")
	if pl is PlayerController:
		(pl as PlayerController).riavvia_posizione_inizio()
	_energia = 100.0
	_energia_timer_sforzo = 0.0
	_energia_timer_riposo = 0.0
	_energia_riposo_cooldown = 0.0
	if _panel_inventory != null and _panel_inventory.visible:
		close_inventory()
	_aggiorna_visual_energia()
	show_reward("Energia esaurita! Riprendi la missione dal punto di partenza.")
	if Quests != null and Quests.has_method("report_struggle"):
		Quests.report_struggle("energia")
	if AudioManager != null:
		AudioManager.play_ui("ui_error", -3.0)


func _aggiorna_pintadere() -> void:
	if _pintadera_count != null:
		_pintadera_count.text = str(GameState.pintadere_raccolte)


func _aggiorna_visual_energia() -> void:
	if _energia_bar == null:
		return
	_energia_bar.value = _energia
	if _energia_title != null:
		_energia_title.text = "Energia  %d%%" % int(round(_energia))
	if _energia_fill != null:
		_energia_fill.bg_color = colore_energia(_energia)
	var bassa := _energia <= 30.0
	if _energia_warning != null:
		_energia_warning.visible = bassa
	if bassa != _energia_bassa:
		_energia_bassa = bassa
		if AudioManager != null and AudioManager.has_method("set_energia_bassa"):
			AudioManager.call("set_energia_bassa", bassa)


# ---------------------------------------------------------------- Mappa del gioco

func _build_map() -> void:
	_panel_mappa = PanelContainer.new()
	_panel_mappa.name = "PanelMappa"
	_panel_mappa.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel_mappa.offset_left = 22.0
	_panel_mappa.offset_top = 14.0
	_panel_mappa.offset_right = -22.0
	_panel_mappa.offset_bottom = -14.0
	_panel_mappa.add_theme_stylebox_override("panel", _style(Color(0.07, 0.09, 0.12, 0.97), 18))
	_panel_mappa.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel_mappa.visible = false
	add_child(_panel_mappa)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_panel_mappa.add_child(vb)

	var testata := HBoxContainer.new()
	testata.add_theme_constant_override("separation", 12)
	vb.add_child(testata)
	var titolo := Label.new()
	titolo.text = "Mappa"
	titolo.add_theme_font_size_override("font_size", 26)
	titolo.add_theme_color_override("font_color", COLOR_GOLD)
	testata.add_child(titolo)
	_mappa_titolo = titolo
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	testata.add_child(sp)
	var chiudi := Button.new()
	chiudi.text = "Chiudi"
	chiudi.custom_minimum_size = Vector2(130, 42)
	chiudi.focus_mode = Control.FOCUS_NONE
	chiudi.pressed.connect(close_map)
	testata.add_child(chiudi)

	var contenuto := HBoxContainer.new()
	contenuto.add_theme_constant_override("separation", 14)
	contenuto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(contenuto)

	_mappa = MAPPA_SCRIPT.new() as Control
	_mappa.name = "MappaGioco"
	_mappa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mappa.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mappa.custom_minimum_size = Vector2(600, 420)
	contenuto.add_child(_mappa)

	var lato := VBoxContainer.new()
	lato.add_theme_constant_override("separation", 8)
	lato.custom_minimum_size = Vector2(290, 0)
	contenuto.add_child(lato)
	var t_leg := Label.new()
	t_leg.text = "Legenda"
	t_leg.add_theme_font_size_override("font_size", 20)
	t_leg.add_theme_color_override("font_color", COLOR_GOLD)
	lato.add_child(t_leg)
	for riga in [
		["Tu sei qui (freccia verde)", Color(0.55, 1.0, 0.72)],
		["Nuraghe (torre gialla)", Color(1.0, 0.84, 0.45)],
		["Capanne e case (tetto marrone)", Color(0.92, 0.74, 0.48)],
		["Domus de Janas (viola)", Color(0.82, 0.72, 1.0)],
		["Ponti sul fiume (azzurro)", Color(0.60, 0.86, 1.0)],
		["Pozzo Sacro Cristina (blu)", Color(0.72, 0.92, 1.0)],
		["Obiettivi missione (lampeggiano)", Color(1.0, 0.88, 0.36)],
	]:
		var l := Label.new()
		l.text = "- " + String(riga[0])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 15)
		var col_leg: Color = riga[1]
		l.add_theme_color_override("font_color", col_leg)
		lato.add_child(l)
	var sep := HSeparator.new()
	lato.add_child(sep)
	var t_ob := Label.new()
	t_ob.text = "Missione in corso"
	t_ob.add_theme_font_size_override("font_size", 18)
	t_ob.add_theme_color_override("font_color", COLOR_GOLD)
	lato.add_child(t_ob)
	_mappa_stato_label = Label.new()
	_mappa_stato_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mappa_stato_label.add_theme_font_size_override("font_size", 14)
	_mappa_stato_label.add_theme_color_override("font_color", Color(0.84, 0.90, 0.95))
	lato.add_child(_mappa_stato_label)
	_mappa_obiettivi_label = Label.new()
	_mappa_obiettivi_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mappa_obiettivi_label.add_theme_font_size_override("font_size", 14)
	_mappa_obiettivi_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	lato.add_child(_mappa_obiettivi_label)


func open_map() -> void:
	if _panel_mappa == null:
		return
	AudioManager.play_ui("ui_open", -4.0)
	var pl := get_tree().get_first_node_in_group("player")
	var mondo: Node = pl.get_parent() if pl != null else get_tree().current_scene
	if _mappa != null:
		_mappa.call("apri", mondo)
		if _mappa_titolo != null:
			_mappa_titolo.text = "Mappa di " + str(_mappa.call("nome_zona_attiva"))
		var ob: Array = _mappa.call("ottieni_obiettivi_missione")
		var attiva := bool(_mappa.call("ottieni_missione_attiva"))
		if _mappa_stato_label != null:
			if attiva and Quests != null:
				var st := String(Quests.get_main_quest_state())
				var ob_txt := ""
				if Quests.has_method("get_current_objective_text"):
					ob_txt = String(Quests.call("get_current_objective_text", "prova_capotribu"))
				_mappa_stato_label.text = "Missione 1: La prova del Capotribu\nStato: %s\nObiettivo: %s" % [st, ob_txt]
			else:
				_mappa_stato_label.text = "Nessuna missione in corso."
		if _mappa_obiettivi_label != null:
			if ob.is_empty():
				_mappa_obiettivi_label.text = "Nessun obiettivo lampeggiante."
			else:
				var righe: Array[String] = []
				for o in ob:
					righe.append("- " + String(o))
				_mappa_obiettivi_label.text = "Lampeggiano sulla mappa:\n" + "\n".join(righe)
	_panel_mappa.visible = true
	hide_hud_only()
	_freeze(true)


func close_map() -> void:
	if _panel_mappa == null or not _panel_mappa.visible:
		return
	AudioManager.play_ui("ui_close", -4.0)
	_panel_mappa.visible = false
	show_hud()
	_freeze(false)


func is_map_open() -> bool:
	return _panel_mappa != null and _panel_mappa.visible


# ---------------------------------------------------------------- Touch

func _build_touch() -> void:
	if _joystick != null or _hud == null:
		return
	# Joystick semitrasparente in basso a sinistra, figlio dell'HUD: sparisce
	# automaticamente quando si apre un pannello o si torna al menu.
	var joystick := JoystickVirtuale.new()
	joystick.name = "Joystick"
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.offset_left = 24.0
	joystick.offset_top = -264.0
	joystick.offset_right = 264.0
	joystick.offset_bottom = -24.0
	joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(joystick)
	_joystick = joystick

	var jump := _touch_button("SALTA", Vector2(-190.0, -146.0), Vector2(-56.0, -52.0))
	jump.name = "TouchSalta"
	jump.button_down.connect(func() -> void: _jump_queued = true)
	_hud.add_child(jump)

	var talk := _touch_button("PARLA", Vector2(-190.0, -260.0), Vector2(-56.0, -166.0))
	talk.name = "TouchParla"
	talk.button_down.connect(func() -> void: _interact_queued = true)
	_hud.add_child(talk)

	# Pulsante MANO (prendi/raccogli) sopra SALTA e PARLA
	var mano := _touch_button("", Vector2(-190.0, -384.0), Vector2(-56.0, -290.0))
	mano.name = "TouchMano"
	mano.icon = MANO_ICON
	mano.expand_icon = true
	mano.button_down.connect(_on_hand_button)
	_hud.add_child(mano)
	_hand_btn = mano

	# Pulsante AZIONE (torcia / usa strumento) sopra MANO: sostituisce F e R su touch
	var azione := _touch_button("AZIONE", Vector2(-190.0, -508.0), Vector2(-56.0, -414.0))
	azione.name = "TouchAzione"
	azione.button_down.connect(_on_action_button)
	_hud.add_child(azione)
	_action_btn = azione


func _touch_button(txt: String, offset_min: Vector2, offset_max: Vector2) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	b.offset_left = offset_min.x
	b.offset_top = offset_min.y
	b.offset_right = offset_max.x
	b.offset_bottom = offset_max.y
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.95))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.75, 1.0))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0, 1.0))
	for stato in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		if stato == "pressed":
			sb.bg_color = Color(0.95, 0.78, 0.35, 0.58)
		elif stato == "hover":
			sb.bg_color = Color(0.10, 0.14, 0.20, 0.50)
		else:
			sb.bg_color = Color(0.07, 0.10, 0.14, 0.34)
		sb.border_color = Color(1.0, 1.0, 1.0, 0.55)
		sb.set_border_width_all(2 if stato != "focus" else 0)
		sb.set_corner_radius_all(48)
		b.add_theme_stylebox_override(stato, sb)
	return b


func visita_salta() -> void:
	_jump_queued = true


func consume_jump() -> bool:
	if _jump_queued:
		_jump_queued = false
		return true
	return false


func consume_interact() -> bool:
	if _interact_queued:
		_interact_queued = false
		return true
	return false


func consume_action() -> bool:
	if _action_queued:
		_action_queued = false
		return true
	return false


# ---------------------------------------------------------------- Utility

func _style(bg: Color, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	return s
