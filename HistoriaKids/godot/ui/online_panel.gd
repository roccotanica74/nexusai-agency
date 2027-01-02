extends Control

## Pannello account online: login/registrazione con lo stesso account del sito,
## saldo monete, acquisto monete sul portale, classifiche e proprietà.
## Interfaccia a schermo intero con immagine del gioco e controlli grandi.

signal closed

const COLOR_GOLD := Color(1.0, 0.86, 0.45)
const COLOR_TEXT := Color(0.92, 0.94, 0.95)
const COLOR_MUTED := Color(0.72, 0.78, 0.82)
const ONLINE_BG := preload("res://assets/ui/online_bg.png")

var _email_edit: LineEdit
var _password_edit: LineEdit
var _username_edit: LineEdit
var _display_edit: LineEdit
var _extra_login: VBoxContainer
var _status_label: Label
var _login_box: VBoxContainer
var _account_box: VBoxContainer
var _identity_label: Label
var _balance_label: Label
var _details_label: Label
var _primary_button: Button
var _toggle_mode_button: Button
var _buttons_login: Array = []
var _busy := false
var _register_mode := false
var _mostra_progressi_attivo := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	Online.auth_changed.connect(_on_auth_changed)
	Online.wallet_changed.connect(_on_wallet_changed)
	Online.leaderboards_updated.connect(_on_leaderboards_updated)
	Online.progress_updated.connect(_on_progress_updated)
	_aggiorna_vista()


func _stile_pannello() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.045, 0.075, 0.10, 0.98)
	s.border_color = Color(0.95, 0.78, 0.42, 0.65)
	s.set_border_width_all(2)
	s.corner_radius_top_left = 22
	s.corner_radius_top_right = 22
	s.corner_radius_bottom_left = 22
	s.corner_radius_bottom_right = 22
	s.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	s.shadow_size = 22
	return s


func _stile_campo(focused: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.10, 0.145, 0.18, 0.98)
	s.border_color = COLOR_GOLD if focused else Color(0.40, 0.48, 0.54, 0.8)
	s.set_border_width_all(2)
	s.set_corner_radius_all(10)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s


func _stile_bottone(primario: bool) -> Dictionary:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.16, 0.30, 0.20, 0.98) if primario else Color(0.10, 0.15, 0.19, 0.98)
	normal.border_color = Color(0.95, 0.78, 0.42, 0.8) if primario else Color(0.40, 0.48, 0.54, 0.65)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.21, 0.38, 0.26, 1.0) if primario else Color(0.16, 0.22, 0.27, 1.0)
	hover.border_color = COLOR_GOLD
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = normal.bg_color.darkened(0.14)
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.12, 0.14, 0.16, 0.7)
	disabled.border_color = Color(0.25, 0.28, 0.30, 0.5)
	return {"normal": normal, "hover": hover, "pressed": pressed, "focus": hover, "disabled": disabled}


func _stile_bottone_applicato(bottone: Button, primario: bool = false) -> void:
	var stili := _stile_bottone(primario)
	for stato in ["normal", "hover", "pressed", "focus", "disabled"]:
		bottone.add_theme_stylebox_override(stato, stili[stato])
	bottone.add_theme_color_override("font_color", Color(0.98, 0.97, 0.93))
	bottone.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.84))
	bottone.add_theme_color_override("font_pressed_color", Color(0.95, 0.89, 0.76))


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.04, 0.06, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var pannello := PanelContainer.new()
	pannello.custom_minimum_size = Vector2(1180.0, 670.0)
	pannello.add_theme_stylebox_override("panel", _stile_pannello())
	centro.add_child(pannello)

	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 0)
	pannello.add_child(riga)

	var immagine := TextureRect.new()
	immagine.texture = ONLINE_BG
	immagine.custom_minimum_size = Vector2(360.0, 0.0)
	immagine.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	immagine.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	immagine.size_flags_vertical = Control.SIZE_EXPAND_FILL
	immagine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	immagine.clip_contents = true
	riga.add_child(immagine)

	var margine := MarginContainer.new()
	margine.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margine.add_theme_constant_override("margin_left", 28)
	margine.add_theme_constant_override("margin_right", 28)
	margine.add_theme_constant_override("margin_top", 22)
	margine.add_theme_constant_override("margin_bottom", 20)
	riga.add_child(margine)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margine.add_child(vb)

	var title := Label.new()
	title.text = "Account online"
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(title)

	var sub := Label.new()
	sub.text = "Usa lo stesso account del sito HistoriaKids. Le monete acquistate sul sito sono disponibili anche nel gioco."
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", COLOR_TEXT)
	vb.add_child(sub)

	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_font_size_override("font_size", 16)
	_status_label.add_theme_color_override("font_color", Color(1.0, 0.74, 0.55))
	_status_label.custom_minimum_size = Vector2(0.0, 38.0)
	vb.add_child(_status_label)

	_login_box = VBoxContainer.new()
	_login_box.add_theme_constant_override("separation", 8)
	vb.add_child(_login_box)
	_email_edit = _campo(_login_box, "Email", false, "nome@esempio.it")
	_password_edit = _campo(_login_box, "Password", true, "La tua password")
	_extra_login = VBoxContainer.new()
	_extra_login.add_theme_constant_override("separation", 8)
	_login_box.add_child(_extra_login)
	_username_edit = _campo(_extra_login, "Nome utente", false, "Il tuo nome da esploratore")
	_display_edit = _campo(_extra_login, "Nome visualizzato", false, "Come vuoi essere chiamato")

	var row_login := HBoxContainer.new()
	row_login.add_theme_constant_override("separation", 12)
	_login_box.add_child(row_login)
	_primary_button = _bottone_login(row_login, "Accedi", _azione_principale, true)
	_toggle_mode_button = _bottone_login(row_login, "Crea un nuovo account", _cambia_modalita, false)
	_buttons_login = [_primary_button, _toggle_mode_button]

	_account_box = VBoxContainer.new()
	_account_box.add_theme_constant_override("separation", 8)
	vb.add_child(_account_box)
	_identity_label = Label.new()
	_identity_label.add_theme_font_size_override("font_size", 20)
	_identity_label.add_theme_color_override("font_color", COLOR_TEXT)
	_account_box.add_child(_identity_label)
	var saldo_titolo := Label.new()
	saldo_titolo.text = "MONETE DISPONIBILI"
	saldo_titolo.add_theme_font_size_override("font_size", 13)
	saldo_titolo.add_theme_color_override("font_color", COLOR_GOLD)
	_account_box.add_child(saldo_titolo)
	_balance_label = Label.new()
	_balance_label.add_theme_font_size_override("font_size", 44)
	_balance_label.add_theme_color_override("font_color", COLOR_GOLD)
	_account_box.add_child(_balance_label)

	var azioni := GridContainer.new()
	azioni.columns = 2
	azioni.add_theme_constant_override("h_separation", 10)
	azioni.add_theme_constant_override("v_separation", 8)
	_account_box.add_child(azioni)
	_bottone_azione(azioni, "Aggiorna dati", _aggiorna)
	_bottone_azione(azioni, "Acquista monete", _acquista_monete, true)
	_bottone_azione(azioni, "Punteggi e missioni", _mostra_progressi, true)
	_bottone_azione(azioni, "Classifiche", _mostra_classifiche)
	_bottone_azione(azioni, "Le mie proprietà", _mostra_proprieta)
	_bottone_azione(azioni, "Movimenti", _mostra_movimenti)
	_bottone_azione(azioni, "Esci", _esci)

	var dettagli_pannello := PanelContainer.new()
	var stile_dettagli := StyleBoxFlat.new()
	stile_dettagli.bg_color = Color(0.07, 0.11, 0.14, 0.96)
	stile_dettagli.border_color = Color(0.32, 0.40, 0.46, 0.6)
	stile_dettagli.set_border_width_all(1)
	stile_dettagli.set_corner_radius_all(12)
	stile_dettagli.content_margin_left = 16
	stile_dettagli.content_margin_right = 16
	stile_dettagli.content_margin_top = 12
	stile_dettagli.content_margin_bottom = 12
	dettagli_pannello.add_theme_stylebox_override("panel", stile_dettagli)
	dettagli_pannello.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_account_box.add_child(dettagli_pannello)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0.0, 170.0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dettagli_pannello.add_child(scroll)
	_details_label = Label.new()
	_details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_details_label.add_theme_font_size_override("font_size", 16)
	_details_label.add_theme_color_override("font_color", COLOR_TEXT)
	_details_label.add_theme_constant_override("line_spacing", 6)
	scroll.add_child(_details_label)

	var riga_chiudi := HBoxContainer.new()
	vb.add_child(riga_chiudi)
	var spaziatore := Control.new()
	spaziatore.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga_chiudi.add_child(spaziatore)
	var chiudi := Button.new()
	chiudi.text = "Chiudi"
	chiudi.custom_minimum_size = Vector2(180.0, 48.0)
	chiudi.add_theme_font_size_override("font_size", 18)
	_stile_bottone_applicato(chiudi, false)
	chiudi.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_close", -4.0)
		closed.emit()
	)
	riga_chiudi.add_child(chiudi)


func _campo(parent: VBoxContainer, etichetta: String, segreta: bool, placeholder: String) -> LineEdit:
	var label := Label.new()
	label.text = etichetta
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", COLOR_TEXT)
	parent.add_child(label)
	var edit := LineEdit.new()
	edit.custom_minimum_size = Vector2(0.0, 50.0)
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit.secret = segreta
	edit.placeholder_text = placeholder
	edit.add_theme_font_size_override("font_size", 19)
	edit.add_theme_color_override("font_color", Color(0.97, 0.96, 0.92))
	edit.add_theme_color_override("font_placeholder_color", COLOR_MUTED)
	edit.add_theme_color_override("caret_color", COLOR_GOLD)
	edit.add_theme_stylebox_override("normal", _stile_campo(false))
	edit.add_theme_stylebox_override("focus", _stile_campo(true))
	parent.add_child(edit)
	return edit


func _bottone_login(parent: HBoxContainer, testo: String, callback: Callable, primario: bool) -> Button:
	var b := Button.new()
	b.text = testo
	b.custom_minimum_size = Vector2(0.0, 54.0)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 19)
	_stile_bottone_applicato(b, primario)
	b.pressed.connect(func() -> void:
		if _busy:
			return
		AudioManager.play_ui("ui_click", -4.0)
		callback.call()
	)
	parent.add_child(b)
	return b


func _bottone_azione(parent: GridContainer, testo: String, callback: Callable, primario: bool = false) -> Button:
	var b := Button.new()
	b.text = testo
	b.custom_minimum_size = Vector2(0.0, 52.0)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 18)
	_stile_bottone_applicato(b, primario)
	b.pressed.connect(func() -> void:
		if _busy:
			return
		AudioManager.play_ui("ui_click", -4.0)
		callback.call()
	)
	parent.add_child(b)
	return b


func _cambia_modalita() -> void:
	_register_mode = not _register_mode
	_extra_login.visible = _register_mode
	_primary_button.text = "Crea account" if _register_mode else "Accedi"
	_toggle_mode_button.text = "Hai già un account? Accedi" if _register_mode else "Crea un nuovo account"
	_status_label.text = ""


func _azione_principale() -> void:
	if _register_mode:
		_registra()
	else:
		_accedi()


func _imposta_busy(valore: bool) -> void:
	_busy = valore
	for b in _buttons_login:
		if b is Button:
			(b as Button).disabled = valore


func _mostra_errore(testo: String) -> void:
	_status_label.text = testo


func _aggiorna_vista() -> void:
	var connesso := bool(Online.logged_in)
	_login_box.visible = not connesso
	_account_box.visible = connesso
	if connesso:
		var nome := str(Online.display_name)
		if nome == "":
			nome = str(Online.username)
		_identity_label.text = "Connesso come %s (%s)" % [nome, str(Online.email)]
		_balance_label.text = "%s monete" % str(int(Online.balance))
		_details_label.text = "Scegli un'azione: puoi aggiornare i dati, acquistare monete sul sito, consultare classifiche, proprietà e movimenti."
	else:
		_extra_login.visible = _register_mode


func _on_auth_changed(_logged_in: bool) -> void:
	_aggiorna_vista()


func _on_wallet_changed(_balance: int) -> void:
	_aggiorna_vista()


func _on_leaderboards_updated(_rows: Array) -> void:
	pass


func _on_progress_updated(_progress: Dictionary) -> void:
	if _mostra_progressi_attivo:
		_mostra_progressi()


func _accedi() -> void:
	if _email_edit.text.strip_edges() == "" or _password_edit.text == "":
		_mostra_errore("Inserisci email e password.")
		return
	_imposta_busy(true)
	_mostra_errore("Accesso in corso…")
	var risultato: Dictionary = await Online.login(_email_edit.text, _password_edit.text)
	_imposta_busy(false)
	if not bool(risultato.get("ok", false)):
		_mostra_errore(str(risultato.get("error", "Accesso non riuscito.")))
		return
	_password_edit.text = ""
	_status_label.text = ""
	_aggiorna_vista()
	_mostra_progressi()


func _registra() -> void:
	if _email_edit.text.strip_edges() == "" or _password_edit.text == "":
		_mostra_errore("Inserisci email e password.")
		return
	if _username_edit.text.strip_edges().length() < 3:
		_mostra_errore("Scegli un nome utente di almeno 3 caratteri.")
		return
	var display := _display_edit.text.strip_edges()
	if display == "":
		display = _username_edit.text.strip_edges()
	_imposta_busy(true)
	_mostra_errore("Creazione account…")
	var risultato: Dictionary = await Online.register(
		_email_edit.text,
		_password_edit.text,
		_username_edit.text,
		display
	)
	_imposta_busy(false)
	if not bool(risultato.get("ok", false)):
		_mostra_errore(str(risultato.get("error", "Registrazione non riuscita.")))
		return
	if bool(risultato.get("needs_confirmation", false)):
		_mostra_errore(str(risultato.get("message", "Controlla la tua email.")))
		return
	_password_edit.text = ""
	_status_label.text = ""
	if _register_mode:
		_cambia_modalita()
	_aggiorna_vista()
	_mostra_progressi()


func _aggiorna() -> void:
	_status_label.text = "Aggiornamento dati…"
	await Online.refresh_all()
	_aggiorna_vista()
	_mostra_progressi()
	_status_label.text = "Dati aggiornati."


func _acquista_monete() -> void:
	Online.apri_pagina_monete()
	_status_label.text = "Apri il sito per acquistare monete, poi premi Aggiorna dati al ritorno."


func _testo_progressi() -> String:
	var r: Dictionary = Online.progress
	var righe: Array[String] = []
	righe.append("PUNTEGGI")
	var punti := int(r.get("punteggio", 0))
	if punti > 0:
		righe.append("Punteggio attuale (Monete del Tempo): %d" % punti)
	else:
		righe.append("Nessun punteggio ancora sincronizzato da questo dispositivo.")
	if Online.best_score > 0:
		righe.append("Miglior punteggio online: %d" % Online.best_score)
	if not Online.my_scores.is_empty():
		var ultimi: Array[String] = []
		for sv in Online.my_scores:
			if typeof(sv) == TYPE_DICTIONARY and ultimi.size() < 5:
				ultimi.append(str(int((sv as Dictionary).get("score", 0))))
		if not ultimi.is_empty():
			righe.append("Ultimi punteggi online: " + ", ".join(ultimi))
	righe.append("")
	righe.append("MISSIONI")
	var att = r.get("missione_attiva", {})
	if typeof(att) == TYPE_DICTIONARY and not (att as Dictionary).is_empty():
		var a: Dictionary = att as Dictionary
		righe.append("In corso: %s" % str(a.get("titolo", "")))
		var ob_txt := str(a.get("obiettivo", ""))
		if ob_txt != "":
			righe.append("Obiettivo: " + ob_txt)
	var comp = r.get("missioni_completate", [])
	if typeof(comp) == TYPE_ARRAY and not (comp as Array).is_empty():
		righe.append("Completate: %d/%d" % [int(r.get("missioni_completate_num", (comp as Array).size())), int(r.get("missioni_totali", 20))])
		for cv in (comp as Array):
			if typeof(cv) == TYPE_DICTIONARY:
				var c: Dictionary = cv as Dictionary
				var area_txt := str(c.get("area", ""))
				var riga := "- " + str(c.get("titolo", c.get("id", "?")))
				if area_txt != "":
					riga += " (" + area_txt + ")"
				righe.append(riga)
	elif not r.is_empty():
		righe.append("Nessuna missione completata sincronizzata.")
	else:
		righe.append("Nessun progresso di missione ancora sincronizzato: gioca e salva con l'account connesso.")
	var distintivi = r.get("distintivi", [])
	if typeof(distintivi) == TYPE_ARRAY and not (distintivi as Array).is_empty():
		righe.append("Distintivi: %d" % (distintivi as Array).size())
	if r.has("pintadere"):
		righe.append("Pintadere raccolte: %d" % int(r.get("pintadere", 0)))
	var agg := str(r.get("aggiornato", ""))
	if agg != "":
		righe.append("Ultimo aggiornamento: " + agg)
	return "\n".join(righe).strip_edges()


func _mostra_progressi() -> void:
	_mostra_progressi_attivo = true
	_status_label.text = ""
	if not Online.logged_in:
		_details_label.text = "Accedi per vedere punteggi e missioni del tuo account online."
		return
	_details_label.text = _testo_progressi()


func _mostra_classifiche() -> void:
	_mostra_progressi_attivo = false
	_status_label.text = "Caricamento classifiche…"
	var righe: Array = await Online.fetch_leaderboards()
	if righe.is_empty():
		_status_label.text = "Classifiche non disponibili."
		return
	var nomi := {
		"explorers": "Esploratori",
		"nuraghi": "Nuraghi più visitati",
		"properties": "Proprietà più apprezzate",
		"institutions": "Istituzioni più visitate",
	}
	var testo := ""
	for categoria in ["explorers", "nuraghi", "properties", "institutions"]:
		testo += "— %s —\n" % str(nomi.get(categoria, categoria))
		var conteggio := 0
		for riga in righe:
			if typeof(riga) != TYPE_DICTIONARY:
				continue
			var r: Dictionary = riga
			if str(r.get("category", "")) != categoria:
				continue
			conteggio += 1
			if conteggio <= 8:
				testo += "%d. %s — %s\n" % [conteggio, str(r.get("name", "?")), str(r.get("value", 0))]
		if conteggio == 0:
			testo += "Nessun punteggio.\n"
		testo += "\n"
	_details_label.text = testo.strip_edges()
	_status_label.text = ""


func _mostra_proprieta() -> void:
	if Online.own_properties.is_empty():
		_details_label.text = "Nessuna proprietà acquistata. Acquista un lotto dal sito e attendi l'approvazione."
		return
	var testo := ""
	for voce in Online.own_properties:
		if typeof(voce) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = voce
		testo += "%s\nLotto: %s · Stato: %s\n\n" % [str(d.get("display_name", "?")), str(d.get("slot_code", "?")), str(d.get("status", "?"))]
	_details_label.text = testo.strip_edges()


func _mostra_movimenti() -> void:
	if Online.ledger.is_empty():
		_details_label.text = "Nessun movimento monete."
		return
	var testo := ""
	for voce in Online.ledger:
		if typeof(voce) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = voce
		var importo := int(d.get("amount", 0))
		var segno := "+" if importo > 0 else ""
		testo += "%s%s · %s · %s\n" % [segno, str(importo), str(d.get("kind", "")), str(d.get("reference", ""))]
	_details_label.text = testo.strip_edges()


func _esci() -> void:
	_status_label.text = "Uscita…"
	await Online.logout()
	_aggiorna_vista()
	_status_label.text = "Disconnesso."
