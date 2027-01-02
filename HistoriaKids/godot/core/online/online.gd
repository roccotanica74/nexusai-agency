extends Node

## Client online di HistoriaKids: autenticazione Supabase/Lovable Cloud,
## saldo monete, registro movimenti, classifiche, proprietà e presenza.

signal auth_changed(logged_in: bool)
signal wallet_changed(balance: int)
signal properties_updated(properties: Array)
signal own_properties_updated(properties: Array)
signal leaderboards_updated(rows: Array)
signal progress_updated(progress: Dictionary)
signal online_error(operation: String, message: String)

const SESSION_PATH := "user://online_session.json"
const PRESENCE_INTERVAL := 45.0

var access_token := ""
var refresh_token := ""
var user_id := ""
var email := ""
var username := ""
var display_name := ""
var balance := 0
var ledger: Array = []
var own_properties: Array = []
var world_properties: Array = []
var leaderboards: Array = []
## Punteggi personali e progressi (punteggio, missioni, distintivi) dell'account online.
var my_scores: Array = []
var best_score := 0
var progress: Dictionary = {}
var logged_in := false

var _presence_timer := 0.0
var _last_submitted_score := -1
var _last_progress_json := ""


func _ready() -> void:
	if _carica_sessione():
		call_deferred("_riprendi_sessione")
	elif DisplayServer.get_name() != "headless":
		call_deferred("fetch_world_properties")


func _process(delta: float) -> void:
	if not logged_in or access_token == "" or own_properties.is_empty():
		return
	_presence_timer -= delta
	if _presence_timer > 0.0:
		return
	_presence_timer = PRESENCE_INTERVAL
	var property_id := _proprieta_per_presenza()
	if property_id != "":
		_invia_heartbeat(property_id)


# ---------------------------------------------------------------- HTTP

func _http(method: int, url: String, body: Variant = null, authenticated: bool = false) -> Dictionary:
	var req := HTTPRequest.new()
	req.timeout = 20.0
	add_child(req)
	var headers := PackedStringArray(["apikey: " + OnlineConfig.SUPABASE_PUBLISHABLE_KEY])
	if authenticated and access_token != "":
		headers.append("Authorization: Bearer " + access_token)
	var body_text := ""
	if body != null:
		headers.append("Content-Type: application/json")
		body_text = JSON.stringify(body)
	var err := req.request(url, headers, method, body_text)
	if err != OK:
		req.queue_free()
		return {"ok": false, "status": 0, "data": null, "error": "Connessione non disponibile."}
	var response: Array = await req.request_completed
	req.queue_free()
	var result_code := int(response[0])
	var status := int(response[1])
	var raw: PackedByteArray = response[3]
	var text := raw.get_string_from_utf8()
	var data: Variant = null
	if text.strip_edges() != "":
		data = JSON.parse_string(text)
	if result_code != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "status": status, "data": data, "error": "Impossibile contattare il server."}
	if status < 200 or status >= 300:
		return {"ok": false, "status": status, "data": data, "error": _errore_da_risposta(status, data)}
	return {"ok": true, "status": status, "data": data, "error": ""}


func _errore_da_risposta(status: int, data: Variant) -> String:
	var code := ""
	var msg := ""
	if typeof(data) == TYPE_DICTIONARY:
		var d: Dictionary = data
		code = str(d.get("error_code", d.get("error", "")))
		msg = str(d.get("msg", d.get("error_description", d.get("message", ""))))
	if code == "email_not_confirmed":
		return "Email non confermata. Controlla la posta e clicca il link."
	if code == "invalid_credentials" or msg.to_lower().contains("invalid login"):
		return "Email o password non corrette."
	if code == "user_already_exists" or msg.to_lower().contains("already"):
		return "Esiste già un account con questa email."
	if code == "weak_password" or msg.to_lower().contains("weak"):
		return "Password troppo debole."
	if status == 429:
		return "Troppe richieste. Attendi un momento."
	if msg != "":
		return msg
	return "Operazione non riuscita (HTTP %d)." % status


func _base() -> String:
	return OnlineConfig.SUPABASE_URL.trim_suffix("/")


# ---------------------------------------------------------------- sessione

func _salva_sessione() -> void:
	var f := FileAccess.open(SESSION_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"access_token": access_token,
		"refresh_token": refresh_token,
		"user_id": user_id,
		"email": email,
	}))
	f.close()


func _carica_sessione() -> bool:
	if not FileAccess.file_exists(SESSION_PATH):
		return false
	var f := FileAccess.open(SESSION_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = parsed
	access_token = str(d.get("access_token", ""))
	refresh_token = str(d.get("refresh_token", ""))
	user_id = str(d.get("user_id", ""))
	email = str(d.get("email", ""))
	return refresh_token != "" and user_id != ""


func _azzera_sessione(emit_signal_flag: bool = true) -> void:
	access_token = ""
	refresh_token = ""
	user_id = ""
	email = ""
	username = ""
	display_name = ""
	balance = 0
	ledger = []
	own_properties = []
	my_scores = []
	best_score = 0
	progress = {}
	_last_progress_json = ""
	_last_submitted_score = -1
	logged_in = false
	_presence_timer = 0.0
	if FileAccess.file_exists(SESSION_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SESSION_PATH))
	if emit_signal_flag:
		auth_changed.emit(false)
		wallet_changed.emit(0)


func _riprendi_sessione() -> void:
	var r := await _http(
		HTTPClient.METHOD_POST,
		_base() + "/auth/v1/token?grant_type=refresh_token",
		{"refresh_token": refresh_token},
		false
	)
	if not bool(r["ok"]):
		_azzera_sessione()
		await fetch_world_properties()
		return
	var d: Dictionary = r["data"]
	access_token = str(d.get("access_token", ""))
	refresh_token = str(d.get("refresh_token", refresh_token))
	var user = d.get("user", {})
	_leggi_utente(user)
	logged_in = true
	_salva_sessione()
	await fetch_account()
	await fetch_own_properties()
	await fetch_world_properties()
	auth_changed.emit(true)
	_sincronizza_progresso_locale_se_presente()


func login(email_input: String, password: String) -> Dictionary:
	var r := await _http(
		HTTPClient.METHOD_POST,
		_base() + "/auth/v1/token?grant_type=password",
		{"email": email_input.strip_edges(), "password": password},
		false
	)
	if not bool(r["ok"]):
		return {"ok": false, "error": str(r["error"])}
	var d: Dictionary = r["data"]
	access_token = str(d.get("access_token", ""))
	refresh_token = str(d.get("refresh_token", ""))
	var user = d.get("user", {})
	_leggi_utente(user)
	if email == "" or email == user_id:
		email = email_input.strip_edges()
	logged_in = access_token != "" and user_id != ""
	if not logged_in:
		return {"ok": false, "error": "Risposta di accesso non valida."}
	_salva_sessione()
	await fetch_account()
	await fetch_own_properties()
	await fetch_world_properties()
	auth_changed.emit(true)
	_sincronizza_progresso_locale_se_presente()
	return {"ok": true}


func register(email_input: String, password: String, username_input: String, display_input: String) -> Dictionary:
	var r := await _http(
		HTTPClient.METHOD_POST,
		_base() + "/auth/v1/signup",
		{
			"email": email_input.strip_edges(),
			"password": password,
			"data": {
				"username": username_input.strip_edges(),
				"display_name": display_input.strip_edges(),
			},
		},
		false
	)
	if not bool(r["ok"]):
		return {"ok": false, "error": str(r["error"])}
	var d: Dictionary = r["data"]
	if d.has("access_token") and str(d.get("access_token", "")) != "":
		access_token = str(d.get("access_token", ""))
		refresh_token = str(d.get("refresh_token", ""))
		var user = d.get("user", {})
		_leggi_utente(user)
		if email == "" or email == user_id:
			email = email_input.strip_edges()
		logged_in = true
		_salva_sessione()
		await fetch_account()
		await fetch_own_properties()
		await fetch_world_properties()
		auth_changed.emit(true)
		_sincronizza_progresso_locale_se_presente()
		return {"ok": true, "needs_confirmation": false}
	return {
		"ok": true,
		"needs_confirmation": true,
		"message": "Account creato. Controlla la tua email e conferma l'indirizzo prima di accedere.",
	}


func logout() -> void:
	if access_token != "":
		await _http(HTTPClient.METHOD_POST, _base() + "/auth/v1/logout", {}, true)
	_azzera_sessione()


# ---------------------------------------------------------------- dati

func _leggi_utente(user: Variant) -> void:
	if typeof(user) != TYPE_DICTIONARY:
		return
	var u: Dictionary = user as Dictionary
	if str(u.get("id", "")) != "":
		user_id = str(u.get("id", user_id))
	if str(u.get("email", "")) != "":
		email = str(u.get("email", email))
	var meta = u.get("user_metadata", {})
	if typeof(meta) == TYPE_DICTIONARY:
		var m: Dictionary = meta as Dictionary
		var pr = m.get("historiakids_progress", {})
		if typeof(pr) == TYPE_DICTIONARY:
			progress = pr as Dictionary
			progress_updated.emit(progress)


func _sincronizza_progresso_locale_se_presente() -> void:
	# Se in questo dispositivo c'e' gia' una partita, la carica nell'account
	# appena si accede (punteggio e missioni).
	var gs := get_node_or_null("/root/GameState")
	if gs == null:
		return
	var punti := int(gs.get("coins_earned"))
	var comp: Array = gs.get("completed_quests") as Array
	if punti > 0 or not comp.is_empty():
		maybe_submit_score(punti)
		if gs.has_method("get_progress_online"):
			maybe_submit_progress(gs.call("get_progress_online") as Dictionary)


func fetch_account() -> void:
	if access_token == "" or user_id == "":
		return
	# Profilo utente aggiornato (contiene anche i progressi di gioco in user_metadata).
	var user_result := await _http(HTTPClient.METHOD_GET, _base() + "/auth/v1/user", null, true)
	if bool(user_result["ok"]):
		_leggi_utente(user_result["data"])
	# Punteggi personali dell'account (tabella game_scores, leggibili dal proprietario).
	var scores_result := await _http(
		HTTPClient.METHOD_GET,
		_base() + "/rest/v1/game_scores?select=score,created_at&user_id=eq." + user_id + "&order=created_at.desc&limit=20",
		null,
		true
	)
	if bool(scores_result["ok"]) and typeof(scores_result["data"]) == TYPE_ARRAY:
		my_scores = scores_result["data"] as Array
		best_score = 0
		for s_v in my_scores:
			if typeof(s_v) == TYPE_DICTIONARY:
				best_score = maxi(best_score, int((s_v as Dictionary).get("score", 0)))
	var wallet_result := await _http(
		HTTPClient.METHOD_GET,
		_base() + "/rest/v1/wallets?select=balance&user_id=eq." + user_id,
		null,
		true
	)
	if bool(wallet_result["ok"]) and typeof(wallet_result["data"]) == TYPE_ARRAY:
		var rows: Array = wallet_result["data"]
		if not rows.is_empty() and typeof(rows[0]) == TYPE_DICTIONARY:
			balance = int((rows[0] as Dictionary).get("balance", 0))
			wallet_changed.emit(balance)
	var profile_result := await _http(
		HTTPClient.METHOD_GET,
		_base() + "/rest/v1/profiles?select=username,display_name&id=eq." + user_id,
		null,
		true
	)
	if bool(profile_result["ok"]) and typeof(profile_result["data"]) == TYPE_ARRAY:
		var profiles: Array = profile_result["data"]
		if not profiles.is_empty() and typeof(profiles[0]) == TYPE_DICTIONARY:
			var p: Dictionary = profiles[0]
			username = str(p.get("username", username))
			display_name = str(p.get("display_name", display_name))
	var ledger_result := await _http(
		HTTPClient.METHOD_GET,
		_base() + "/rest/v1/wallet_ledger?select=id,amount,kind,reference,created_at&user_id=eq." + user_id + "&order=created_at.desc&limit=20",
		null,
		true
	)
	if bool(ledger_result["ok"]) and typeof(ledger_result["data"]) == TYPE_ARRAY:
		ledger = ledger_result["data"]


func fetch_leaderboards() -> Array:
	var r := await _http(
		HTTPClient.METHOD_POST,
		_base() + "/rest/v1/rpc/public_rankings",
		{},
		false
	)
	if bool(r["ok"]) and typeof(r["data"]) == TYPE_ARRAY:
		leaderboards = r["data"]
		leaderboards_updated.emit(leaderboards)
		return leaderboards
	return []


func fetch_own_properties() -> Array:
	if access_token == "":
		own_properties = []
		own_properties_updated.emit(own_properties)
		return own_properties
	var r := await _http(
		HTTPClient.METHOD_POST,
		_base() + "/rest/v1/rpc/get_my_properties",
		{},
		true
	)
	if bool(r["ok"]) and typeof(r["data"]) == TYPE_ARRAY:
		own_properties = r["data"]
		_presence_timer = 0.0
		own_properties_updated.emit(own_properties)
		return own_properties
	return own_properties


func fetch_world_properties() -> Array:
	var r := await _http(
		HTTPClient.METHOD_POST,
		_base() + "/rest/v1/rpc/get_public_world_properties",
		{},
		false
	)
	if bool(r["ok"]) and typeof(r["data"]) == TYPE_ARRAY:
		world_properties = r["data"]
		properties_updated.emit(world_properties)
		return world_properties
	return world_properties


func refresh_all() -> void:
	await fetch_account()
	await fetch_own_properties()
	await fetch_world_properties()
	await fetch_leaderboards()


# ---------------------------------------------------------------- azioni

func _proprieta_per_presenza() -> String:
	for voce in own_properties:
		if typeof(voce) == TYPE_DICTIONARY:
			var d: Dictionary = voce
			if str(d.get("status", "")) == "approved":
				return str(d.get("property_id", d.get("id", "")))
	return ""


func _invia_heartbeat(property_id: String) -> void:
	var r := await _http(
		HTTPClient.METHOD_POST,
		_base() + "/rest/v1/rpc/heartbeat_presence",
		{"p_property_id": property_id},
		true
	)
	if not bool(r["ok"]):
		online_error.emit("presence", str(r["error"]))


func track_property_visit(property_id: String) -> Dictionary:
	if access_token == "":
		return {"ok": false, "error": "Accedi per registrare la visita."}
	var r := await _http(
		HTTPClient.METHOD_POST,
		_base() + "/rest/v1/rpc/track_property_visit",
		{"p_property_id": property_id},
		true
	)
	if not bool(r["ok"]):
		return {"ok": false, "error": str(r["error"])}
	return {"ok": true, "data": r["data"]}


func maybe_submit_score(score_value: int) -> void:
	if access_token == "" or score_value <= 0:
		return
	if score_value == _last_submitted_score:
		return
	_last_submitted_score = score_value
	var r := await _http(
		HTTPClient.METHOD_POST,
		_base() + "/rest/v1/rpc/submit_game_score",
		{"p_score": score_value},
		true
	)
	if bool(r["ok"]):
		my_scores.push_front({"score": score_value, "created_at": Time.get_datetime_string_from_system()})
		if my_scores.size() > 20:
			my_scores.resize(20)
		best_score = maxi(best_score, score_value)
	else:
		_last_submitted_score = -1


## Salva nell'account online (Supabase user_metadata) punteggi e missioni
## completate/in corso, cosi' sono visibili sia nel gioco sia sul portale.
func maybe_submit_progress(progress_payload: Dictionary) -> void:
	if access_token == "" or progress_payload.is_empty():
		return
	var json_testo := JSON.stringify(progress_payload)
	if json_testo == _last_progress_json:
		return
	_last_progress_json = json_testo
	var r := await _http(
		HTTPClient.METHOD_PUT,
		_base() + "/auth/v1/user",
		{"data": {"historiakids_progress": progress_payload}},
		true
	)
	if bool(r["ok"]):
		progress = progress_payload.duplicate(true)
		_leggi_utente(r["data"])
		progress_updated.emit(progress)
	else:
		_last_progress_json = ""


func apri_pagina_monete() -> void:
	OS.shell_open(OnlineConfig.COINS_URL)
