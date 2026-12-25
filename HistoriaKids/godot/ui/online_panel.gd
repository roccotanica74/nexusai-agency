extends PanelContainer

## Pannello account online: login/registrazione con lo stesso account del sito,
## saldo monete, acquisto monete sul portale, classifiche e proprietà.

signal closed

const COLOR_GOLD := Color(1.0, 0.86, 0.45)
const COLOR_TEXT := Color(0.86, 0.89, 0.92)

var _email_edit: LineEdit
var _password_edit: LineEdit
var _username_edit: LineEdit
var _display_edit: LineEdit
var _status_label: Label
var _login_box: VBoxContainer
var _account_box: VBoxContainer
var _identity_label: Label
var _balance_label: Label
var _details_label: Label
var _buttons_login: Array = []
var _busy := false


func _ready() -> void:
	custom_minimum_size = Vector2(820, 640)
	_build()
	Online.auth_changed.connect(_on_auth_changed)
	Online.wallet_changed.connect(_on_wallet_changed)
	_aggiorna_vista()


func _style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.08, 0.11, 0.15, 0.98)
	s.corner_radius_top_left = 18
	s.corner_radius_top_right = 18
	s.corner_radius_bottom_left = 18
	s.corner_radius_bottom_right = 18
	s.content_margin_left = 24
	s.content_margin_right = 24
	s.content_margin_top = 20
	s.content_margin_bottom = 20
	return s


func _build() -> void:
	add_theme_stylebox_override("panel", _style())
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	add_child(vb)

	var title := Label.new()
	title.text = "Account online"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", COLOR_GOLD)
	vb.add_child(title)

	var sub := Label.new()
	sub.text = "Usa lo stesso account del sito HistoriaKids. Le monete acquistate sul sito sono disponibili anche qui."
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", COLOR_TEXT)
	vb.add_child(sub)

	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_font_size_override("font_size", 14)
	_status_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.55))
	vb.add_child(_status_label)

	_login_box = VBoxContainer.new()
	_login_box.add_theme_constant_override("separation", 8)
	vb.add_child(_login_box)
	_email_edit = _campo(_login_box, "Email", false)
	_password_edit = _campo(_login_box, "Password", true)
	_username_edit = _campo(_login_box, "Nome utente (per registrazione)", false)
	_display_edit = _campo(_login_box, "Nome visualizzato (per registrazione)", false)
	var row_login := HBoxContainer.new()
	row_login.add_theme_constant_override("separation", 10)
	_login_box.add_child(row_login)
	var btn_accedi := _bottone(row_login, "Accedi", _accedi)
	var btn_registra := _bottone(row_login, "Crea account", _registra)
	_buttons_login = [btn_accedi, btn_registra]

	_account_box = VBoxContainer.new()
	_account_box.add_theme_constant_override("separation", 8)
	vb.add_child(_account_box)
	_identity_label = Label.new()
	_identity_label.add_theme_font_size_override("font_size", 16)
	_identity_label.add_theme_color_override("font_color", COLOR_TEXT)
	_account_box.add_child(_identity_label)
	_balance_label = Label.new()
	_balance_label.add_theme_font_size_override("font_size", 26)
	_balance_label.add_theme_color_override("font_color", COLOR_GOLD)
	_account_box.add_child(_balance_label)
	var row_account := HBoxContainer.new()
	row_account.add_theme_constant_override("separation", 8)
	_account_box.add_child(row_account)
	_bottone(row_account, "Aggiorna", _aggiorna)
	_bottone(row_account, "Acquista monete", _acquista_monete)
	_bottone(row_account, "Classifiche", _mostra_classifiche)
	_bottone(row_account, "Le mie proprietà", _mostra_proprieta)
	var row_account2 := HBoxContainer.new()
	row_account2.add_theme_constant_override("separation", 8)
	_account_box.add_child(row_account2)
	_bottone(row_account2, "Movimenti", _mostra_movimenti)
	_bottone(row_account2, "Esci", _esci)
	_details_label = Label.new()
	_details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details_label.custom_minimum_size = Vector2(760, 150)
	_details_label.add_theme_font_size_override("font_size", 13)
	_details_label.add_theme_color_override("font_color", COLOR_TEXT)
	_account_box.add_child(_details_label)

	var chiudi := Button.new()
	chiudi.text = "Chiudi"
	chiudi.custom_minimum_size = Vector2(140, 42)
	chiudi.pressed.connect(func() -> void:
		AudioManager.play_ui("ui_close", -4.0)
		closed.emit()
	)
	vb.add_child(chiudi)


func _campo(parent: VBoxContainer, etichetta: String, segreta: bool) -> LineEdit:
	var label := Label.new()
	label.text = etichetta
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", COLOR_TEXT)
	parent.add_child(label)
	var edit := LineEdit.new()
	edit.custom_minimum_size = Vector2(760, 38)
	edit.secret = segreta
	parent.add_child(edit)
	return edit


func _bottone(parent: HBoxContainer, testo: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = testo
	b.custom_minimum_size = Vector2(0, 38)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(func() -> void:
		if _busy:
			return
		AudioManager.play_ui("ui_click", -4.0)
		callback.call()
	)
	parent.add_child(b)
	return b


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
		_details_label.text = "Scegli Aggiorna, Classifiche, Le mie proprietà o Movimenti."
	else:
		_status_label.text = ""


func _on_auth_changed(_logged_in: bool) -> void:
	_aggiorna_vista()


func _on_wallet_changed(_balance: int) -> void:
	_aggiorna_vista()


func _accedi() -> void:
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


func _registra() -> void:
	_imposta_busy(true)
	_mostra_errore("Creazione account…")
	var risultato: Dictionary = await Online.register(
		_email_edit.text,
		_password_edit.text,
		_username_edit.text,
		_display_edit.text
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
	_aggiorna_vista()


func _aggiorna() -> void:
	_status_label.text = "Aggiornamento…"
	await Online.refresh_all()
	_aggiorna_vista()
	_status_label.text = "Dati aggiornati."


func _acquista_monete() -> void:
	Online.apri_pagina_monete()
	_status_label.text = "Apri il sito per acquistare monete, poi premi Aggiorna al ritorno."


func _mostra_classifiche() -> void:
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
			if conteggio <= 5:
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
		testo += "%s · %s · stato: %s\n" % [str(d.get("display_name", "?")), str(d.get("slot_code", "?")), str(d.get("status", "?"))]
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
