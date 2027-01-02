extends Node

## Stato globale del gioco: personaggio, area, progressi, impostazioni,
## progressione locale, strumenti e stato degli enigmi.

signal collection_changed
signal content_heard
signal character_changed
signal progression_changed
signal inventory_changed
signal quest_changed
signal medal_unlocked(medal_id: String)
signal chapter_unlocked(chapter_id: String)
signal settings_changed
signal camera_mode_changed(mode: String)
signal web_graphics_changed
signal pintadere_changed

const SAVE_VERSION := 5
const DEFAULT_UNLOCKED_CONTENT := ["content.nuraghe", "content.bronzetti", "content.vita"]
const DEFAULT_SETTINGS := {
	"master": 0.9, "music": 0.8, "ambience": 0.75, "sfx": 0.85,
	"animals": 0.75, "footsteps": 0.75, "ui": 0.8, "voice": 0.85,
	"touch_controls": true, "camera_mode": "",
	"web_graphics_mode": "auto",
}
## Fattore di scala della risoluzione 3D nella modalità Prestazioni Web.
const WEB_SCALA_3D_PRESTAZIONI := 0.55
## Limite FPS nella modalità Prestazioni Web (lascia respiro a CPU/audio).
const WEB_FPS_PRESTAZIONI := 30
## Ultra-compatibile (PC senza accelerazione grafica / renderer software).
const WEB_SCALA_3D_ULTRA := 0.35
const WEB_FPS_ULTRA := 20
## True se su Web il renderer grafico è software (SwiftShader, WARP, llvmpipe...).
var web_renderer_software: bool = false

var selected_character: String = "luca"
var current_area: String = "village"
## Giudicato/area scelta prima di iniziare a giocare ("gallura", "torres", "arborea", "calari").
## Tutti e quattro i Giudicati sono disponibili; si carica solo la scena dell'area scelta. Calari include il Nuraghe Losa visitabile in vetta.
var zona_selezionata: String = "gallura"
## True mentre si gioca la Visita Divulgativa (nessuna funzione di gioco).
var modo_visita: bool = false
## Evita di riavviare la visita in loop se l'URL web contiene ?modo=visita.
var url_visita_gestito: bool = false
var last_checkpoint: String = "start"
var collected: Array = []
var heard: Array = []
var settings: Dictionary = DEFAULT_SETTINGS.duplicate(true)

# Progressione locale: unica valuta/punteggio "Monete del Tempo".
# coins_earned e' il totale delle monete guadagnate nel gioco (punteggio e
# classifica; non diminuisce quando si spendono). xp e score restano come
# alias in sola lettura per compatibilita' con salvataggi e test storici.
var coins_earned: int = 0
## true = il Percorso del Giudicato e' vincolato (Missione 1 -> 5).
## I test storici delle meccaniche lo disattivano per accettare missioni libere.
var percorso_strict: bool = true
var xp: int:
	get:
		return coins_earned
var score: int:
	get:
		return coins_earned
var completed_puzzles: Array = []
var unlocked_tools: Array = []
var discovered: Array = []
var awarded: Array = []
var active_quests: Array = []
var completed_quests: Array = []
var quest_progress: Dictionary = {}
## Stato della macchina a stati delle missioni principali (es. prova_capotribu).
var quest_states: Dictionary = {}
## Azioni/eventi di mondo gia' compiuti (es. "action:calari_fonte_sud"):
## il gioco riconosce cio' che il giocatore ha gia' fatto, con qualunque oggetto.
var azioni_fatte: Array = []
## Stato del vaso del giocatore: "EMPTY" o "FULL"; vase_from_spring indica
## se l'acqua e' stata raccolta alla sorgente (necessaria per la consegna).
var vase_state: String = "EMPTY"
var vase_from_spring: bool = false
## true quando si gioca la Missione 1 (villaggio + capanna del Capotribu).
var missione_1_attiva: bool = false
var resources: Dictionary = {}
var medals: Array = []
var chapters: Array = []
## Pintadere raccolte nel mondo (monete collezionabili): contatore e ID unici.
var pintadere_raccolte: int = 0
var pintadere_ids: Array = []
var _autosave_timer: float = 0.0
var _autosave_richiesto: bool = false
var _salvando: bool = false
var _caricamento_in_corso: bool = false
## Contatore dei salvataggi riusciti (usato anche dai test di autosalvataggio).
var salvataggi_eseguiti: int = 0

const TOTAL_BY_AREA := {"village": 8, "monuments": 8, "coast": 8}


func _ready() -> void:
	InputActions.ensure()
	if is_web():
		web_renderer_software = _rileva_renderer_software()
		print("WEB_QUALITA: renderer_software=", web_renderer_software, " modo=", get_web_graphics())
	_applica_scala_render_web.call_deferred()
	# Autosalvataggio immediato a ogni avanzamento di punteggi, missioni,
	# strumenti, risorse, scoperte e pintadere.
	if not progression_changed.is_connected(_richiedi_autosave):
		progression_changed.connect(_richiedi_autosave)
	if not quest_changed.is_connected(_richiedi_autosave):
		quest_changed.connect(_richiedi_autosave)
	if not inventory_changed.is_connected(_richiedi_autosave):
		inventory_changed.connect(_richiedi_autosave)
	if not pintadere_changed.is_connected(_richiedi_autosave):
		pintadere_changed.connect(_richiedi_autosave)
	if not collection_changed.is_connected(_richiedi_autosave):
		collection_changed.connect(_richiedi_autosave)
	if not character_changed.is_connected(_richiedi_autosave):
		character_changed.connect(_richiedi_autosave)
	if not settings_changed.is_connected(_richiedi_autosave):
		settings_changed.connect(_richiedi_autosave)


func _salva_se_in_partita() -> void:
	# Salva solo mentre si sta giocando in un mondo (non nel menu o nella Visita):
	# evita di sovrascrivere il salvataggio con lo stato vuoto del menu.
	if modo_visita or _caricamento_in_corso:
		return
	var tree := get_tree()
	if tree == null or tree.current_scene == null:
		return
	if not tree.current_scene.scene_file_path.begins_with("res://worlds/"):
		return
	save_game()


## Segnala che lo stato di gioco e' cambiato: l'autosalvataggio parte subito
## (a fine frame, una sola scrittura anche se arrivano piu' eventi insieme).
func segnala_modifica() -> void:
	_richiedi_autosave()


func _richiedi_autosave() -> void:
	if _caricamento_in_corso or _salvando or _autosave_richiesto:
		return
	_autosave_richiesto = true
	call_deferred("_esegui_autosave_richiesto")


func _esegui_autosave_richiesto() -> void:
	_autosave_richiesto = false
	if _caricamento_in_corso or _salvando:
		return
	_salva_se_in_partita()


func _process(delta: float) -> void:
	# Autosalvataggio periodico di sicurezza durante la partita; gli eventi di
	# gioco (punteggi, missioni, oggetti, pintadere) salvano comunque subito.
	if modo_visita or OS.has_feature("headless"):
		return
	_autosave_timer += delta
	if _autosave_timer >= 5.0:
		_autosave_timer = 0.0
		_salva_se_in_partita()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_GO_BACK_REQUEST:
			_salva_se_in_partita()


func _rileva_renderer_software() -> bool:
	if not is_web():
		return false
	if not Engine.has_singleton("JavaScriptBridge"):
		return false
	var jb := Engine.get_singleton("JavaScriptBridge")
	if jb == null:
		return false
	var codice := "(function(){try{var c=document.createElement('canvas');var gl=c.getContext('webgl2')||c.getContext('webgl');if(!gl){return '';}var e=gl.getExtension('WEBGL_debug_renderer_info');var r=e?gl.getParameter(e.UNMASKED_RENDERER_WEBGL):gl.getParameter(gl.RENDERER);return String(r||'');}catch(err){return '';}})()"
	var risultato = jb.call("eval", codice, true)
	var s := str(risultato).to_lower()
	for chiave in ["swiftshader", "basic render driver", "llvmpipe", "softpipe", "software", "microsoft basic"]:
		if s.contains(chiave):
			return true
	return false


func reset_progress() -> void:
	_caricamento_in_corso = true
	selected_character = "luca"
	current_area = "village"
	zona_selezionata = "gallura"
	last_checkpoint = "start"
	collected = []
	heard = []
	settings = DEFAULT_SETTINGS.duplicate(true)
	coins_earned = 0
	completed_puzzles = []
	unlocked_tools = []
	discovered = []
	awarded = []
	active_quests = []
	completed_quests = []
	quest_progress = {}
	quest_states = {}
	azioni_fatte = []
	vase_state = "EMPTY"
	vase_from_spring = false
	missione_1_attiva = false
	resources = {}
	medals = []
	chapters = []
	pintadere_raccolte = 0
	pintadere_ids = []
	collection_changed.emit()
	progression_changed.emit()
	inventory_changed.emit()
	quest_changed.emit()
	pintadere_changed.emit()
	settings_changed.emit()
	_applica_scala_render_web()
	web_graphics_changed.emit()
	camera_mode_changed.emit(get_camera_mode())
	_autosave_richiesto = false
	_caricamento_in_corso = false


func set_character(id: String) -> void:
	selected_character = id
	character_changed.emit()


# ---------------------------------------------------------------- area di gioco

func set_zona_selezionata(id: String) -> void:
	if ZoneCatalog.ZONE.has(id):
		if zona_selezionata != id:
			zona_selezionata = id
			_richiedi_autosave()


func get_zona_selezionata() -> String:
	if ZoneCatalog.ZONE.has(zona_selezionata):
		return zona_selezionata
	return "gallura"


func scena_zona_corrente() -> String:
	return ZoneCatalog.scena_zona(get_zona_selezionata())


# ---------------------------------------------------------------- vista camera

func default_camera_mode() -> String:
	# Vista predefinita: PRIMA persona su tutte le piattaforme (visita e missioni).
	# La terza persona si sceglie solo dalle Impostazioni.
	return "first"


func get_camera_mode() -> String:
	var v := str(settings.get("camera_mode", ""))
	if v == "first" or v == "third":
		return v
	return default_camera_mode()


func is_first_person() -> bool:
	return get_camera_mode() == "first"


func set_camera_mode(mode: String) -> void:
	var m := "first" if mode == "first" else "third"
	var cambiato := get_camera_mode() != m
	settings["camera_mode"] = m
	settings_changed.emit()
	if cambiato:
		camera_mode_changed.emit(m)


# ---------------------------------------------------------------- qualità grafica Web

func is_web() -> bool:
	return OS.has_feature("web")


## Qualità grafica della build Web: "performance", "normal" o "ultra".
## Default "auto": su Web sceglie "ultra" se il renderer è software, altrimenti "performance".
## Su Android/desktop resta sempre il comportamento normale.
func get_web_graphics() -> String:
	var v := str(settings.get("web_graphics_mode", "auto"))
	if v == "auto":
		if web_renderer_software:
			return "ultra"
		# Nella Visita Divulgativa su PC con GPU il default è Normale.
		return "normal" if modo_visita else "performance"
	if v == "normal" or v == "ultra":
		return v
	return "performance"


func url_chiede_visita() -> bool:
	if not is_web():
		return false
	if not Engine.has_singleton("JavaScriptBridge"):
		return false
	var jb := Engine.get_singleton("JavaScriptBridge")
	if jb == null:
		return false
	var q = jb.call("eval", "String(window.location.search || '')", true)
	var s := str(q).to_lower()
	return s.contains("modo=visita") or s.contains("visita=1")


func web_performance_attiva() -> bool:
	return is_web() and get_web_graphics() != "normal"


func es_ultra_compatibile() -> bool:
	return is_web() and get_web_graphics() == "ultra"


func imposta_modo_visita(attivo: bool) -> void:
	if modo_visita == attivo:
		return
	modo_visita = attivo
	_applica_scala_render_web()
	web_graphics_changed.emit()


func set_web_graphics(mode: String) -> void:
	var m := str(mode)
	if m != "normal" and m != "ultra":
		m = "performance"
	var vecchio := str(settings.get("web_graphics_mode", "auto"))
	if vecchio == m:
		_applica_scala_render_web()
		return
	settings["web_graphics_mode"] = m
	settings_changed.emit()
	_applica_scala_render_web()
	web_graphics_changed.emit()


func _applica_scala_render_web() -> void:
	var vp := get_viewport()
	if vp == null:
		return
	if web_performance_attiva():
		if es_ultra_compatibile():
			vp.scaling_3d_scale = WEB_SCALA_3D_ULTRA
			Engine.max_fps = WEB_FPS_ULTRA
		else:
			vp.scaling_3d_scale = WEB_SCALA_3D_PRESTAZIONI
			Engine.max_fps = WEB_FPS_PRESTAZIONI
	else:
		vp.scaling_3d_scale = 1.0
		if is_web():
			Engine.max_fps = 0


func collect(item_id: String) -> bool:
	if item_id in collected:
		return false
	collected.append(item_id)
	collection_changed.emit()
	award_once("reperto." + item_id, ProgressionRules.coins_for("reperto"))
	MedalCatalog.evaluate()
	return true


func is_collected(item_id: String) -> bool:
	return item_id in collected


func mark_heard(content_id: String) -> void:
	if content_id in heard:
		return
	heard.append(content_id)
	content_heard.emit()
	_richiedi_autosave()
	if content_id.begins_with("content."):
		award_once("scheda." + content_id, ProgressionRules.coins_for("scheda"))


func has_heard(content_id: String) -> bool:
	return content_id in heard


func collected_count(area_id: String = "") -> int:
	if area_id == "":
		return collected.size()
	var n := 0
	for id in collected:
		if str(id).begins_with(area_id + "."):
			n += 1
	return n


# ---------------------------------------------------------------- progressione locale

func award_once(key: String, points: int) -> bool:
	if key == "" or key in awarded:
		return false
	awarded.append(key)
	coins_earned += maxi(points, 0)
	progression_changed.emit()
	MedalCatalog.evaluate()
	return true


func add_coins(points: int) -> int:
	var quanti := maxi(points, 0)
	if quanti <= 0:
		return coins_earned
	coins_earned += quanti
	progression_changed.emit()
	MedalCatalog.evaluate()
	return coins_earned


func add_xp(points: int) -> int:
	return add_coins(points)


func get_level() -> int:
	# Compatibilita' storica: nel gioco il livello non esiste piu', il
	# progresso e' espresso da monete guadagnate e distintivi.
	return ProgressionRules.level_for_xp(coins_earned)


func discover_content(content_id: String) -> bool:
	if content_id == "" or content_id in discovered:
		return false
	discovered.append(content_id)
	award_once("scheda." + content_id, ProgressionRules.coins_for("scheda"))
	progression_changed.emit()
	MedalCatalog.evaluate()
	return true


func is_content_unlocked(content_id: String) -> bool:
	if content_id in DEFAULT_UNLOCKED_CONTENT:
		return true
	return content_id in discovered or content_id in heard


func add_tool(tool_id: String) -> bool:
	if tool_id == "" or tool_id in unlocked_tools:
		return false
	unlocked_tools.append(tool_id)
	inventory_changed.emit()
	progression_changed.emit()
	MedalCatalog.evaluate()
	return true


func remove_tool(tool_id: String) -> bool:
	if not (tool_id in unlocked_tools):
		return false
	unlocked_tools.erase(tool_id)
	inventory_changed.emit()
	progression_changed.emit()
	return true


func has_tool(tool_id: String) -> bool:
	return tool_id in unlocked_tools


# ---------------------------------------------------------------- enigmi

func complete_puzzle(puzzle_id: String, points: int = 200) -> bool:
	if puzzle_id == "" or puzzle_id in completed_puzzles:
		return false
	completed_puzzles.append(puzzle_id)
	award_once("puzzle." + puzzle_id, points)
	MedalCatalog.evaluate()
	return true


func is_puzzle_solved(puzzle_id: String) -> bool:
	return puzzle_id in completed_puzzles


func revoke_puzzle(puzzle_id: String, points: int = 200) -> bool:
	if puzzle_id == "" or not (puzzle_id in completed_puzzles):
		return false
	completed_puzzles.erase(puzzle_id)
	var key := "puzzle." + puzzle_id
	if key in awarded:
		awarded.erase(key)
		coins_earned = maxi(coins_earned - points, 0)
	progression_changed.emit()
	return true


# ---------------------------------------------------------------- missioni

func complete_quest(quest_id: String, points: int = 500) -> bool:
	if quest_id == "" or quest_id in completed_quests:
		return false
	completed_quests.append(quest_id)
	award_once("quest." + quest_id, points)
	quest_changed.emit()
	MedalCatalog.evaluate()
	return true


func add_resource(resource_id: String, amount: int = 1) -> int:
	if resource_id == "" or amount <= 0:
		return get_resource(resource_id)
	var nuovo := get_resource(resource_id) + amount
	resources[resource_id] = nuovo
	inventory_changed.emit()
	progression_changed.emit()
	return nuovo


func get_resource(resource_id: String) -> int:
	return int(resources.get(resource_id, 0))


func unlock_medal(medal_id: String) -> bool:
	if medal_id == "" or medal_id in medals:
		return false
	medals.append(medal_id)
	progression_changed.emit()
	medal_unlocked.emit(medal_id)
	return true


func unlock_chapter(chapter_id: String, points: int = 1000) -> bool:
	if chapter_id == "" or chapter_id in chapters:
		return false
	chapters.append(chapter_id)
	if points > 0:
		award_once("chapter." + chapter_id, points)
	progression_changed.emit()
	chapter_unlocked.emit(chapter_id)
	MedalCatalog.evaluate()
	return true


func is_quest_completed(quest_id: String) -> bool:
	return quest_id in completed_quests


func is_quest_active(quest_id: String) -> bool:
	return quest_id in active_quests


# ---------------------------------------------------------------- pintadere (monete collezionabili)

func segna_azione(event_type: String, target_id: String) -> void:
	if event_type == "" or target_id == "":
		return
	var chiave := event_type + ":" + target_id
	if not (chiave in azioni_fatte):
		azioni_fatte.append(chiave)
		_richiedi_autosave()


func ha_azione(event_type: String, target_id: String) -> bool:
	if event_type == "" or target_id == "":
		return false
	return (event_type + ":" + target_id) in azioni_fatte


func ha_pintadera(id: String) -> bool:
	return id != "" and id in pintadere_ids


func raccogli_pintadera(id: String) -> bool:
	if id == "" or id in pintadere_ids:
		return false
	pintadere_ids.append(id)
	pintadere_raccolte += 1
	pintadere_changed.emit()
	save_game()
	return true


# ---------------------------------------------------------------- salvataggio

func save_game() -> bool:
	if _salvando:
		return false
	_salvando = true
	var data := {
		"version": SAVE_VERSION,
		"character": selected_character,
		"area": current_area,
		"zona": get_zona_selezionata(),
		"checkpoint": last_checkpoint,
		"collected": collected,
		"heard": heard,
		"settings": settings,
		"coins_earned": coins_earned,
		"xp": coins_earned,
		"score": coins_earned,
		"completed_puzzles": completed_puzzles,
		"unlocked_tools": unlocked_tools,
		"discovered": discovered,
		"awarded": awarded,
		"active_quests": active_quests,
		"completed_quests": completed_quests,
		"quest_progress": quest_progress,
		"quest_states": quest_states,
		"azioni_fatte": azioni_fatte,
		"vase_state": vase_state,
		"vase_from_spring": vase_from_spring,
		"missione_1_attiva": missione_1_attiva,
		"resources": resources,
		"medals": medals,
		"chapters": chapters,
		"pintadere_raccolte": pintadere_raccolte,
		"pintadere_ids": pintadere_ids,
	}
	var scritto := SaveSystem.write(data)
	_salvando = false
	if scritto:
		_autosave_richiesto = false
		salvataggi_eseguiti += 1
		var online := get_node_or_null("/root/Online")
		if online != null and online.has_method("maybe_submit_score"):
			online.call_deferred("maybe_submit_score", coins_earned)
		if online != null and online.has_method("maybe_submit_progress"):
			online.call_deferred("maybe_submit_progress", get_progress_online())
	return scritto


## Riepilogo compatto di punteggi e missioni da mostrare/sincronizzare
## nell'account online (Supabase user_metadata + game_scores).
func get_progress_online() -> Dictionary:
	var complete: Array = []
	for qid_v in completed_quests:
		var id := str(qid_v)
		var q: QuestData = Quests.get_quest(id) if Quests != null else null
		var titolo := q.title if q != null else id
		var area_nome := ""
		if q != null:
			area_nome = str(MissioniAree.NOMI_AREE.get(q.area_id, ""))
		if area_nome == "":
			area_nome = str(MissioniAree.NOMI_AREE.get(MissioniAree.area_di(id), ""))
		complete.append({"id": id, "titolo": titolo, "area": area_nome})
	var attiva: Dictionary = {}
	if Quests != null:
		var ob := ObiettivoMissione.corrente()
		if not ob.is_empty():
			var id_a := str(ob.get("id", ""))
			var qa: QuestData = Quests.get_quest(id_a)
			var obiettivo := ""
			if Quests.is_main_quest(id_a):
				obiettivo = Quests.get_current_objective_text(id_a)
			else:
				obiettivo = Quests.get_quest_current_objective(id_a)
			attiva = {
				"id": id_a,
				"titolo": qa.title if qa != null else id_a,
				"obiettivo": obiettivo,
				"area": str(MissioniAree.NOMI_AREE.get(qa.area_id, "")) if qa != null else "",
			}
	var distintivi: Array = []
	for m_v in medals:
		var mid := str(m_v)
		var info: Dictionary = MedalCatalog.get_medal(mid)
		distintivi.append(str(info.get("name", mid)))
	return {
		"punteggio": coins_earned,
		"monete": coins_earned,
		"missioni_completate": complete,
		"missioni_completate_num": complete.size(),
		"missioni_totali": MissioniAree.totale_percorso(),
		"missione_attiva": attiva,
		"distintivi": distintivi,
		"pintadere": pintadere_raccolte,
		"personaggio": selected_character,
		"aggiornato": Time.get_datetime_string_from_system(),
	}


func _leggi_stringhe(value) -> Array:
	var out: Array = []
	if typeof(value) == TYPE_ARRAY:
		for v in value:
			out.append(str(v))
	return out


func load_game() -> bool:
	var data := SaveSystem.read()
	if data.is_empty():
		return false
	_caricamento_in_corso = true
	selected_character = str(data.get("character", "luca"))
	current_area = str(data.get("area", "village"))
	var zona_salvata := str(data.get("zona", "gallura"))
	zona_selezionata = zona_salvata if ZoneCatalog.ZONE.has(zona_salvata) else "gallura"
	last_checkpoint = str(data.get("checkpoint", "start"))
	collected = _leggi_stringhe(data.get("collected", []))
	heard = _leggi_stringhe(data.get("heard", []))
	settings = DEFAULT_SETTINGS.duplicate(true)
	var s = data.get("settings", {})
	if typeof(s) == TYPE_DICTIONARY:
		for k in s.keys():
			settings[str(k)] = s[k]
	# Migrazione salvataggi: coins_earned se presente, altrimenti xp/score storici.
	coins_earned = int(data.get("coins_earned", data.get("xp", data.get("score", 0))))
	completed_puzzles = _leggi_stringhe(data.get("completed_puzzles", []))
	unlocked_tools = _leggi_stringhe(data.get("unlocked_tools", []))
	discovered = _leggi_stringhe(data.get("discovered", []))
	awarded = _leggi_stringhe(data.get("awarded", []))
	active_quests = _leggi_stringhe(data.get("active_quests", []))
	completed_quests = _leggi_stringhe(data.get("completed_quests", []))
	var qp = data.get("quest_progress", {})
	quest_progress = {}
	if typeof(qp) == TYPE_DICTIONARY:
		for qid in qp.keys():
			var d = qp[qid]
			if typeof(d) == TYPE_DICTIONARY:
				var prog: Dictionary = {}
				for oid in d.keys():
					prog[str(oid)] = int(d[oid])
				quest_progress[str(qid)] = prog
	quest_states = {}
	var qs = data.get("quest_states", {})
	if typeof(qs) == TYPE_DICTIONARY:
		for qid in qs.keys():
			quest_states[str(qid)] = str(qs[qid])
	azioni_fatte = _leggi_stringhe(data.get("azioni_fatte", []))
	vase_state = str(data.get("vase_state", "EMPTY")).to_upper()
	if vase_state != "FULL":
		vase_state = "EMPTY"
	vase_from_spring = bool(data.get("vase_from_spring", false)) and vase_state == "FULL"
	missione_1_attiva = bool(data.get("missione_1_attiva", false))
	resources = {}
	var rsrc = data.get("resources", {})
	if typeof(rsrc) == TYPE_DICTIONARY:
		for rid in rsrc.keys():
			resources[str(rid)] = int(rsrc[rid])
	medals = _leggi_stringhe(data.get("medals", []))
	chapters = _leggi_stringhe(data.get("chapters", []))
	pintadere_ids = _leggi_stringhe(data.get("pintadere_ids", []))
	pintadere_raccolte = int(data.get("pintadere_raccolte", pintadere_ids.size()))
	if pintadere_raccolte < pintadere_ids.size():
		pintadere_raccolte = pintadere_ids.size()
	collection_changed.emit()
	character_changed.emit()
	progression_changed.emit()
	inventory_changed.emit()
	quest_changed.emit()
	pintadere_changed.emit()
	settings_changed.emit()
	_applica_scala_render_web()
	web_graphics_changed.emit()
	camera_mode_changed.emit(get_camera_mode())
	_autosave_richiesto = false
	_caricamento_in_corso = false
	return true


func has_save() -> bool:
	return SaveSystem.exists()


func new_game(char_id: String) -> void:
	_caricamento_in_corso = true
	if modo_visita:
		modo_visita = false
		_applica_scala_render_web()
	selected_character = char_id
	current_area = "village"
	last_checkpoint = "start"
	collected = []
	heard = []
	coins_earned = 0
	completed_puzzles = []
	unlocked_tools = []
	discovered = []
	awarded = []
	active_quests = []
	completed_quests = []
	quest_progress = {}
	quest_states = {}
	azioni_fatte = []
	vase_state = "EMPTY"
	vase_from_spring = false
	missione_1_attiva = false
	resources = {}
	medals = []
	chapters = []
	pintadere_raccolte = 0
	pintadere_ids = []
	collection_changed.emit()
	character_changed.emit()
	progression_changed.emit()
	inventory_changed.emit()
	quest_changed.emit()
	pintadere_changed.emit()
	_autosave_richiesto = false
	_caricamento_in_corso = false
