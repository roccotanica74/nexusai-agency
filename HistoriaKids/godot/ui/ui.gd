extends CanvasLayer

## Interfaccia comune: HUD, prompt, schede educative, collezione, enciclopedia,
## e controlli touch (joystick virtuale semitrasparente + salto + interazione).

const COLOR_BG := Color(0.07, 0.09, 0.12, 0.92)
const COLOR_GOLD := Color(1.0, 0.85, 0.45)
const MANO_ICON := preload("res://assets/icons/ui/mano.png")

var move_vector := Vector2.ZERO
var run_held := false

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
var _inventory_grid: GridContainer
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


func _ready() -> void:
	layer = 50
	_touch = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	_build_hud()
	_build_popup()
	_build_collection()
	_build_encyclopedia()
	_build_inventory()
	_build_pause()
	if _touch:
		_build_touch()
	hide_all()
	GameState.collection_changed.connect(update_counter)
	GameState.progression_changed.connect(update_status)
	GameState.inventory_changed.connect(update_status)
	GameState.inventory_changed.connect(_on_inventory_changed)
	GameState.quest_changed.connect(update_status)
	if Quests != null and Quests.has_signal("quest_state_changed"):
		Quests.quest_state_changed.connect(_on_quest_state_changed)
	update_counter()
	update_status()
	update_quest_tracker()


func _process(delta: float) -> void:
	if _joystick != null and _joystick.is_visible_in_tree():
		move_vector = _joystick.value
	else:
		move_vector = Vector2.ZERO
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
	_status.text = "Livello 1 · XP 0"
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
	_toast.position = Vector2(-220, 90)
	_toast.custom_minimum_size = Vector2(440, 40)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_font_size_override("font_size", 20)
	_toast.add_theme_color_override("font_color", Color(0.8, 1.0, 0.8))
	_toast.visible = false
	_hud.add_child(_toast)

	var inv_btn := Button.new()
	inv_btn.text = "STRUMENTI"
	inv_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	inv_btn.position = Vector2(-270, 16)
	inv_btn.custom_minimum_size = Vector2(130, 46)
	inv_btn.focus_mode = Control.FOCUS_NONE
	inv_btn.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_click", -3.0)
		open_inventory()
	)
	_hud.add_child(inv_btn)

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

	# --- tracker missione principale: un solo obiettivo alla volta + suggerimento
	_quest_panel = PanelContainer.new()
	_quest_panel.name = "QuestTracker"
	_quest_panel.position = Vector2(20, 118)
	_quest_panel.custom_minimum_size = Vector2(390, 0)
	_quest_panel.add_theme_stylebox_override("panel", _style(Color(0.07, 0.09, 0.12, 0.62), 14))
	_quest_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_panel.visible = false
	_hud.add_child(_quest_panel)
	var qvb := VBoxContainer.new()
	qvb.add_theme_constant_override("separation", 4)
	qvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_panel.add_child(qvb)
	_quest_title = Label.new()
	_quest_title.add_theme_font_size_override("font_size", 16)
	_quest_title.add_theme_color_override("font_color", COLOR_GOLD)
	_quest_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_title.custom_minimum_size = Vector2(350, 0)
	_quest_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_title)
	_quest_objective = Label.new()
	_quest_objective.add_theme_font_size_override("font_size", 15)
	_quest_objective.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	_quest_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_objective.custom_minimum_size = Vector2(350, 0)
	_quest_objective.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_objective)
	_quest_bar = ProgressBar.new()
	_quest_bar.min_value = 0.0
	_quest_bar.max_value = 7.0
	_quest_bar.step = 1.0
	_quest_bar.show_percentage = false
	_quest_bar.custom_minimum_size = Vector2(350, 9)
	_quest_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = Color(1.0, 1.0, 1.0, 0.14)
	sb_bg.set_corner_radius_all(5)
	var sb_fill := StyleBoxFlat.new()
	sb_fill.bg_color = Color(1.0, 0.80, 0.35, 0.95)
	sb_fill.set_corner_radius_all(5)
	_quest_bar.add_theme_stylebox_override("background", sb_bg)
	_quest_bar.add_theme_stylebox_override("fill", sb_fill)
	qvb.add_child(_quest_bar)
	_quest_progress = Label.new()
	_quest_progress.add_theme_font_size_override("font_size", 13)
	_quest_progress.add_theme_color_override("font_color", Color(0.78, 0.88, 1.0))
	_quest_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qvb.add_child(_quest_progress)
	_quest_hint = Label.new()
	_quest_hint.add_theme_font_size_override("font_size", 13)
	_quest_hint.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))
	_quest_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_hint.custom_minimum_size = Vector2(350, 0)
	_quest_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_hint.visible = false
	qvb.add_child(_quest_hint)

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


func update_quest_tracker() -> void:
	if _quest_panel == null or Quests == null:
		return
	var id := Quests.MAIN_QUEST_ID
	if not Quests.is_main_active() and not Quests.is_completed(id):
		_quest_panel.visible = false
		return
	var q: QuestData = Quests.get_quest(id)
	if q == null:
		_quest_panel.visible = false
		return
	_quest_panel.visible = true
	_quest_title.text = q.title
	_quest_objective.text = Quests.get_current_objective_text(id)
	_quest_progress.text = Quests.get_progress_indicator(id)
	var info: Dictionary = Quests.FASI_MAIN.get(Quests.get_main_quest_state(id), {})
	_quest_bar.max_value = float(info.get("totale", 7))
	_quest_bar.value = float(info.get("fase", 1))
	if Quests.is_completed(id):
		_quest_bar.value = _quest_bar.max_value
	var hint := Quests.get_current_hint(id)
	if hint != "" and not Quests.is_completed(id):
		_quest_hint.text = "Suggerimento: " + hint
		_quest_hint.visible = true
	else:
		_quest_hint.visible = false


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
	var testo := "Livello %d · XP %d" % [GameState.get_level(), GameState.xp]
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
	righe.append("Livello %d · XP %d · Medaglie %d/%d · Capitoli %d" % [
		GameState.get_level(), GameState.xp, GameState.medals.size(),
		MedalCatalog.total(), GameState.chapters.size()])
	var ris: Array[String] = []
	for rid in ["legna", "grano"]:
		var q := GameState.get_resource(rid)
		if q > 0:
			ris.append("%s x%d" % [str(rid).capitalize(), q])
	if not ris.is_empty():
		righe.append("Risorse: " + " · ".join(ris))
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
	subtitle.text = "Premi su uno strumento posseduto per equipaggiarlo. Tasti: F/R torcia e strumento, I inventario. Su touch usa il pulsante AZIONE."
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color(0.80, 0.84, 0.88))
	vb.add_child(subtitle)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(820, 440)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	_inventory_grid = GridContainer.new()
	_inventory_grid.name = "Griglia"
	_inventory_grid.columns = 3
	_inventory_grid.add_theme_constant_override("h_separation", 12)
	_inventory_grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(_inventory_grid)

	var close := Button.new()
	close.text = "Chiudi"
	close.custom_minimum_size = Vector2(140, 44)
	close.pressed.connect(close_inventory)
	vb.add_child(close)


func _refresh_inventory() -> void:
	if _inventory_grid == null:
		return
	for c in _inventory_grid.get_children():
		c.queue_free()
	var player := get_tree().get_first_node_in_group("player")
	var equipaggiato := ""
	if player != null:
		equipaggiato = str(player.get("equipped_tool"))
	for id_v in ToolCatalog.ids():
		var id := str(id_v)
		var info: Dictionary = ToolCatalog.get_tool(id)
		var posseduto := GameState.has_tool(id)
		var b := Button.new()
		b.name = "Slot_" + id
		b.custom_minimum_size = Vector2(258, 132)
		b.focus_mode = Control.FOCUS_NONE
		var attivo := posseduto and id == equipaggiato
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.20, 0.17, 0.10, 0.96) if attivo else Color(0.12, 0.15, 0.19, 0.94)
		sb.border_color = COLOR_GOLD if attivo else Color(0.35, 0.40, 0.46)
		sb.set_border_width_all(2 if attivo else 1)
		sb.set_corner_radius_all(12)
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, sb)
		b.pressed.connect(_equip_from_inventory.bind(id))

		var icon_path: String = str(info.get("icon", ""))
		if icon_path != "" and ResourceLoader.exists(icon_path):
			var tr := TextureRect.new()
			var tex: Texture2D = load(icon_path) as Texture2D
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.position = Vector2(10, 12)
			tr.size = Vector2(96, 96)
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tr.modulate = Color(1, 1, 1, 1) if posseduto else Color(0.35, 0.35, 0.35, 0.55)
			b.add_child(tr)

		var lbl_name := Label.new()
		lbl_name.text = str(info.get("name", id)) if posseduto else "??? (da trovare)"
		lbl_name.add_theme_font_size_override("font_size", 20)
		lbl_name.add_theme_color_override("font_color", COLOR_GOLD if posseduto else Color(0.6, 0.62, 0.65))
		lbl_name.position = Vector2(114, 12)
		lbl_name.size = Vector2(136, 28)
		lbl_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lbl_name)

		var lbl_desc := Label.new()
		lbl_desc.text = str(info.get("description", "")) if posseduto else "Esplora il mondo per trovarlo."
		lbl_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_desc.add_theme_font_size_override("font_size", 12)
		lbl_desc.add_theme_color_override("font_color", Color(0.80, 0.83, 0.87))
		lbl_desc.position = Vector2(114, 42)
		lbl_desc.size = Vector2(136, 62)
		lbl_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lbl_desc)

		var lbl_stato := Label.new()
		if attivo:
			lbl_stato.text = "EQUIPAGGIATO"
			lbl_stato.add_theme_color_override("font_color", COLOR_GOLD)
		elif posseduto:
			lbl_stato.text = str(info.get("use", "")) if str(info.get("use", "")) != "" else "Premi per equipaggiare"
			lbl_stato.add_theme_color_override("font_color", Color(0.70, 0.90, 0.72))
		else:
			lbl_stato.text = "Non posseduto"
			lbl_stato.add_theme_color_override("font_color", Color(0.55, 0.57, 0.60))
		lbl_stato.add_theme_font_size_override("font_size", 12)
		lbl_stato.position = Vector2(114, 104)
		lbl_stato.size = Vector2(138, 22)
		lbl_stato.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lbl_stato)
		_inventory_grid.add_child(b)


func open_inventory() -> void:
	AudioManager.play_ui("ui_open", -4.0)
	_refresh_inventory()
	_panel_inventory.visible = true
	hide_hud_only()
	_freeze(true)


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
	AudioManager.play_ui("ui_select", -3.0)
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("equip_tool"):
		player.call("equip_tool", id)
		show_toast("Equipaggiato: " + ToolCatalog.display_name(id))
	_refresh_inventory()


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
