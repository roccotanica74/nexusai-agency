extends Node

## Quest Manager (autoload "Quests"): missioni data-driven con prerequisiti,
## obiettivi, ricompense, stato persistente in GameState e eventi di gioco.
## Predisposto per futura sincronizzazione multiplayer (stato serializzabile).
##
## La missione principale "prova_capotribu" usa una macchina a stati ordinata
## (NOT_STARTED -> ... -> COMPLETED) con un solo obiettivo mostrato alla volta,
## suggerimenti progressivi e gestione delle azioni compiute in anticipo.
## Le missioni secondarie continuano a usare gli obiettivi indipendenti.

signal quest_accepted(quest_id: String)
signal quest_progressed(quest_id: String, objective_id: String)
signal quest_completed(quest_id: String)
signal quest_state_changed(quest_id: String, new_state: String)
signal mission_help_triggered(quest_id: String)

const MAIN_QUEST_ID := "prova_capotribu"
const STATI_MAIN := [
	"NOT_STARTED", "FIND_HUT", "ACCEPTED", "EQUIPMENT_READY", "RIVER_CROSSED",
	"CAVE_REACHED", "BRAZIER_LIT", "PUZZLE_SOLVED", "SPRING_DISCOVERED",
	"WATER_COLLECTED", "RETURNED_TO_CHIEF", "COMPLETED",
]
## Fase visibile (1..7), obiettivo corrente e suggerimenti progressivi.
## I suggerimenti compaiono solo dopo un'attesa nello stesso stato (facoltativi).
const FASI_MAIN := {
	"FIND_HUT": {
		"fase": 0, "totale": 7,
		"obiettivo": "Raggiungi la capanna del Capotribu",
		"hint1": "La capanna del Capotribu e' a ovest del villaggio, vicino al Nuraghe Quadrilobato.",
		"hint2": "Segui l'indicatore luminoso: la capanna del Capotribu e' a ovest del villaggio, oltre le capanne. Se l'energia scende, clicca una fonte nuragica (+30%), mangia un cibo (+70%) o riposa 10 s (+20%).",
	},
	"ACCEPTED": {
		"fase": 1, "totale": 7,
		"obiettivo": "Recupera l'equipaggiamento: prendi la torcia e il vaso nella capanna del Capotribu",
		"hint1": "La torcia e il vaso sono sul tavolo della capanna del Capotribu, vicino al fuoco.",
		"hint2": "Avvicinati a torcia e vaso e usa il pulsante MANO (o E). La tavola per il ponte rotto e' nella camera del Nuraghe Monotorre 1. Energia: fonte nuragica +30%, cibo +70%, riposo 10 s +20%.",
	},
	"EQUIPMENT_READY": {
		"fase": 2, "totale": 7,
		"obiettivo": "Attraversa il ponte rotto con la tavola e raggiungi la seconda domus; accendi la torcia al fuoco accanto alla domus",
		"hint1": "Esci dalla capanna e segui il sentiero verso est: sul ponte antico rotto al centro posa la tavola con R (o AZIONE).",
		"hint2": "Superato il ponte, raggiungi la seconda domus sul monte: accendi la torcia al fuoco accanto alla domus (o al focolare acceso dentro la Casa del Pastore) con AZIONE (o E). Vicino alla domus c'e' un cinghiale: torcia accesa o bastone lo allontanano. Se l'energia scende, clicca una fonte nuragica (+30%) o mangia un cibo (+70%).",
	},
	"RIVER_CROSSED": {
		"fase": 3, "totale": 7,
		"obiettivo": "Entra nella grotta vicino alla seconda domus",
		"hint1": "Accanto alla facciata della seconda domus c'e' il portello basso della grotta: avvicinati e striscia dentro.",
		"hint2": "La torcia accesa ti fara' luce nella grotta: attraversala e prosegui verso il Pozzo Sacro Cristina. Se l'energia e' bassa, riposa 10 s (+20%) o clicca una fonte nuragica (+30%).",
	},
	"CAVE_REACHED": {
		"fase": 4, "totale": 7,
		"obiettivo": "Attraversa la grotta e raggiungi il Pozzo Sacro Cristina",
		"hint1": "Hai gia' il vaso nuragico dalla capanna: attraversa la grotta della seconda domus e prosegui sul sentiero del monte.",
		"hint2": "Segui il sentiero a tornanti fino in cima: il Pozzo Sacro Cristina si trova sulla vetta. Ricorda: fonte nuragica +30%, cibo +70%, riposo 10 s +20%.",
	},
	"BRAZIER_LIT": {
		"fase": 5, "totale": 7,
		"obiettivo": "Segui il sentiero fino alla cima e raggiungi il Pozzo Sacro Cristina",
		"hint1": "Dal portello della grotta riprendi il sentiero a tornanti: in cima al monte si trova il Pozzo Sacro Cristina.",
		"hint2": "Entra nel recinto del pozzo, accanto al fuoco sempre acceso, e scendi la scala di pietra. Se l'energia scende, clicca una fonte nuragica (+30%) o mangia un cibo (+70%).",
	},
	"PUZZLE_SOLVED": {
		"fase": 6, "totale": 7,
		"obiettivo": "Scendi nel Pozzo Sacro Cristina fino alla vasca",
		"hint1": "Oltrepassa il portale del pozzo e scendi i gradini di pietra fino alla camera circolare.",
		"hint2": "La vasca d'acqua turchese e' sul fondo della camera a tholos.",
	},
	"SPRING_DISCOVERED": {
		"fase": 6, "totale": 7,
		"obiettivo": "Riempi il vaso nuragico con l'acqua del Pozzo Sacro Cristina",
		"hint1": "Equipaggia il vaso nuragico dall'inventario (I o STRUMENTI).",
		"hint2": "Avvicinati alla vasca del pozzo e premi AZIONE (o R) per riempire il vaso.",
	},
	"WATER_COLLECTED": {
		"fase": 6, "totale": 7,
		"obiettivo": "Torna dal Capotribu e consegna il vaso pieno",
		"hint1": "Riscendi il sentiero del monte e torna alla capanna del Capotribu nel villaggio.",
		"hint2": "Entra nella capanna: il Capotribu si alzera' e potrai consegnargli il vaso.",
	},
	"RETURNED_TO_CHIEF": {
		"fase": 7, "totale": 7,
		"obiettivo": "Consegna il vaso al Capotribu",
		"hint1": "",
		"hint2": "",
	},
	"COMPLETED": {
		"fase": 7, "totale": 7,
		"obiettivo": "Missione completata: sei il Custode della sorgente!",
		"hint1": "",
		"hint2": "",
	},
}

const HINT_DELAY_1 := 18.0
const HINT_DELAY_2 := 42.0

var quests: Dictionary = {}
var _hint_timer := 0.0
var _hint_stage := 0
var _hint_state := ""
var _help_emesso := false
## Suggerimenti progressivi e "fatica" del giocatore per le missioni secondarie.
var _hint_timer_q: Dictionary = {}
var _hint_stage_q: Dictionary = {}
var _hint_progress_q: Dictionary = {}
var _struggle_q: Dictionary = {}
## Dopo errori ripetuti la GuidaMissione mostra subito le frecce dorate.
var guida_anticipata: bool = false
var _struggle_totale: int = 0


func _ready() -> void:
	for q in QuestCatalog.ALL:
		var qd := q as QuestData
		if qd != null:
			quests[qd.id] = qd
	for q_v in MissioniAree.tutte():
		var qn := q_v as QuestData
		if qn != null:
			quests[qn.id] = qn
	_hint_state = get_main_quest_state()
	if not GameState.inventory_changed.is_connected(_on_inventory_changed):
		GameState.inventory_changed.connect(_on_inventory_changed)


func _process(delta: float) -> void:
	_process_secondary_hints(delta)
	if not is_main_active():
		return
	var stato := get_main_quest_state()
	if stato != _hint_state:
		_hint_state = stato
		_hint_timer = 0.0
		_hint_stage = 0
	if stato == "COMPLETED":
		return
	_hint_timer += delta
	var soglia2 := 50.0 if stato == "FIND_HUT" else HINT_DELAY_2
	var nuovo_stage := 0
	if _hint_timer >= soglia2:
		nuovo_stage = 2
	elif _hint_timer >= HINT_DELAY_1:
		nuovo_stage = 1
	if nuovo_stage != _hint_stage:
		_hint_stage = nuovo_stage
		if Ui != null and Ui.has_method("update_quest_tracker"):
			Ui.update_quest_tracker()
	if stato == "FIND_HUT" and _hint_stage >= 2 and not _help_emesso:
		_help_emesso = true
		mission_help_triggered.emit(MAIN_QUEST_ID)


func _process_secondary_hints(delta: float) -> void:
	var cambia := false
	for id_v in GameState.active_quests:
		var id := str(id_v)
		var q := get_quest(id)
		if q == null or q.sequential:
			continue
		var firma := _firma_progresso(id, q)
		if str(_hint_progress_q.get(id, "")) != firma:
			_hint_progress_q[id] = firma
			_hint_timer_q[id] = 0.0
			if int(_hint_stage_q.get(id, 0)) > 0:
				_hint_stage_q[id] = 0
				cambia = true
		var t := float(_hint_timer_q.get(id, 0.0)) + delta
		_hint_timer_q[id] = t
		var st := int(_hint_stage_q.get(id, 0))
		var nuovo := 0
		if t >= HINT_DELAY_2:
			nuovo = 2
		elif t >= HINT_DELAY_1:
			nuovo = 1
		# Se il giocatore ha gia' sbagliato piu' volte, mostra subito il testo chiaro.
		if int(_struggle_q.get(id, 0)) >= 2:
			nuovo = 3
		if nuovo > st:
			_hint_stage_q[id] = nuovo
			cambia = true
	if cambia and Ui != null and Ui.has_method("update_quest_tracker"):
		Ui.update_quest_tracker()


func _firma_progresso(id: String, q: QuestData) -> String:
	var parti: Array[String] = []
	for obj in q.objectives:
		var o := obj as QuestObjective
		if o != null:
			parti.append("%s=%d" % [o.id, get_progress(id, o.id)])
	return ",".join(parti)


## Segnala che il giocatore sta incontrando dificolta' (energia a zero, caduta
## nel fiume, cinghiale, strumento sbagliato...). Dopo 2 segnali il suggerimento
## diventa quello esplicito (hint3) e viene mostrato subito.
func report_struggle(reason: String = "") -> void:
	_struggle_totale += 1
	if _struggle_totale >= 2:
		guida_anticipata = true
	var mostra := ""
	var attivi: Array = GameState.active_quests.duplicate()
	if is_main_active():
		attivi.push_front(MAIN_QUEST_ID)
	for id_v in attivi:
		var id := str(id_v)
		var q := get_quest(id)
		if q == null:
			continue
		_struggle_q[id] = int(_struggle_q.get(id, 0)) + 1
		if q.sequential:
			_hint_stage = 2
			var h := str(get_quest_hint(id))
			if h != "":
				mostra = h
		else:
			if int(_hint_stage_q.get(id, 0)) < 3:
				_hint_stage_q[id] = 3
			var h2 := get_quest_hint(id)
			if h2 != "":
				mostra = h2
		if mostra != "":
			break
	if mostra != "" and Ui != null:
		Ui.show_reward("Suggerimento: " + mostra)
	if Ui != null and Ui.has_method("update_quest_tracker"):
		Ui.update_quest_tracker()


func get_quest(id: String) -> QuestData:
	if quests.has(id):
		return quests[id] as QuestData
	var q := QuestCatalog.get_quest(id)
	if q != null:
		quests[id] = q
	return q


func is_main_quest(id: String) -> bool:
	var q := get_quest(id)
	return q != null and q.sequential


func is_main_active() -> bool:
	if is_active(MAIN_QUEST_ID):
		return true
	return GameState.missione_1_attiva and not is_completed(MAIN_QUEST_ID)


func start_mission_1() -> void:
	# Avvia la missione principale storica (nel Percorso e' la Missione 5 di Gallura).
	if GameState.percorso_strict and MissioniAree.bloccata_da(MAIN_QUEST_ID, GameState.completed_quests) != "":
		return
	GameState.missione_1_attiva = true
	if not is_active(MAIN_QUEST_ID) and not is_completed(MAIN_QUEST_ID):
		_hint_timer = 0.0
		_hint_stage = 0
		_hint_state = "FIND_HUT"
		_help_emesso = false
		quest_state_changed.emit(MAIN_QUEST_ID, "FIND_HUT")
	else:
		_hint_state = get_main_quest_state()
	GameState.quest_changed.emit()
	if get_tree().get_first_node_in_group("player") != null:
		GameState.save_game()
	if Ui != null and Ui.has_method("update_quest_tracker"):
		Ui.update_quest_tracker()


func is_active(id: String) -> bool:
	return GameState.is_quest_active(id)


func is_completed(id: String) -> bool:
	return GameState.is_quest_completed(id)


func can_accept(id: String) -> bool:
	var q := get_quest(id)
	if q == null:
		return false
	if is_active(id) or is_completed(id):
		return false
	for pre in q.prerequisites:
		if not GameState.is_quest_completed(str(pre)):
			return false
	if GameState.percorso_strict:
		var prev := MissioniAree.bloccata_da(id, GameState.completed_quests)
		if prev != "":
			return false
	return true


## Messaggio chiaro quando una missione del percorso e' ancora bloccata.
func get_blocco_messaggio(id: String) -> String:
	var prev := MissioniAree.bloccata_da(id, GameState.completed_quests)
	if prev == "":
		return "Prima devi completare un'altra impresa, giovane esploratore."
	var pq := get_quest(prev)
	var titolo := pq.title if pq != null else prev
	var num := MissioniAree.numero_missione(prev)
	return "Prima devi completare la Missione %d di 5: %s." % [num, titolo]


## Avvia (o riprende) il Percorso del Giudicato per l'area: se non c'e' una
## missione del percorso gia' attiva, accetta automaticamente la prima non
## completata (tranne la missione principale finale, che si accetta dal NPC).
func avvia_percorso_area(area: String) -> String:
	var seq: Array = MissioniAree.percorso(area)
	if seq.is_empty():
		return ""
	for qid_v in seq:
		if is_active(str(qid_v)):
			return str(qid_v)
	var corrente := MissioniAree.missione_corrente(area, GameState.completed_quests)
	if corrente == "":
		return ""
	if corrente == MAIN_QUEST_ID:
		# La missione finale principale si accetta dal Capotribu.
		return corrente
	if can_accept(corrente):
		accept(corrente)
		return corrente
	return corrente


## Etichetta per HUD/dialoghi: "Missione N di 5" oppure "Incontro".
func get_mission_label(id: String) -> String:
	var num := MissioniAree.numero_missione(id)
	if num >= 1 and num <= 5:
		return "Missione %d di 5" % num
	return "Incontro facoltativo"


func accept(id: String) -> bool:
	if not can_accept(id):
		return false
	var q := get_quest(id)
	if q == null:
		return false
	GameState.active_quests.append(id)
	guida_anticipata = false
	_struggle_totale = 0
	if not GameState.quest_progress.has(id):
		var prog: Dictionary = {}
		for obj in q.objectives:
			var o := obj as QuestObjective
			if o != null:
				prog[o.id] = 0
		GameState.quest_progress[id] = prog
	# Azioni gia' compiute in anticipo: strumenti posseduti (anche da altre aree)
	# e azioni di mondo gia' svolte (fonte, abbeveratoio, ecc.).
	for obj in q.objectives:
		var o2 := obj as QuestObjective
		if o2 == null:
			continue
		if o2.type == "collect_tool" and GameState.has_tool(o2.target_id):
			_set_progress_silent(id, o2.id, o2.required)
		elif _azione_soddisfa(o2):
			_set_progress_silent(id, o2.id, o2.required)
	if not q.sequential:
		_hint_timer_q[id] = 0.0
		_hint_stage_q[id] = 0
		_hint_progress_q[id] = _firma_progresso(id, q)
		_struggle_q[id] = 0
	if q.sequential:
		GameState.quest_states[id] = "ACCEPTED"
		_hint_timer = 0.0
		_hint_stage = 0
		_hint_state = "ACCEPTED"
		_help_emesso = false
		quest_state_changed.emit(id, "ACCEPTED")
	GameState.quest_changed.emit()
	if get_tree().get_first_node_in_group("player") != null:
		GameState.save_game()
	quest_accepted.emit(id)
	AudioManager.play_sfx("quest_accept", -2.0)
	var completata_subito := false
	if not q.sequential:
		# Se il giocatore aveva gia' fatto tutto (con altri oggetti/azioni),
		# la missione si chiude subito anziche' restare bloccata.
		completata_subito = evaluate(id)
	if Ui != null and not completata_subito:
		Ui.show_toast("Missione accettata: " + q.title)
		if Ui.has_method("show_reward"):
			Ui.show_reward("Nuova missione: " + q.title)
	if q.sequential:
		_sync_main_state()
		if Ui != null and Ui.has_method("update_quest_tracker"):
			Ui.update_quest_tracker()
	return true


## true se l'obiettivo (una tantum, non a conteggio) e' gia' stato soddisfatto
## da un'azione di mondo registrata in GameState.azioni_fatte.
func _azione_soddisfa(o: QuestObjective) -> bool:
	if o == null or o.type == "collect_tool" or o.target_id == "":
		return false
	# Obiettivi a piu' colpi/raccolte: serve l'evento ripetuto, non basta
	# averne fatto uno in passato.
	if o.type == "gather" or o.type == "target" or o.required > 1:
		return false
	return GameState.ha_azione(o.type, o.target_id)


func get_progress(id: String, objective_id: String) -> int:
	if not GameState.quest_progress.has(id):
		return 0
	var prog = GameState.quest_progress[id]
	if typeof(prog) != TYPE_DICTIONARY:
		return 0
	return int((prog as Dictionary).get(objective_id, 0))


func _set_progress_silent(id: String, objective_id: String, valore: int) -> bool:
	if not GameState.quest_progress.has(id) or typeof(GameState.quest_progress[id]) != TYPE_DICTIONARY:
		GameState.quest_progress[id] = {}
	var prog: Dictionary = GameState.quest_progress[id]
	var cur := int(prog.get(objective_id, 0))
	if valore <= cur:
		return false
	prog[objective_id] = valore
	return true


func get_quest_progress_text(id: String) -> String:
	var q := get_quest(id)
	if q == null:
		return ""
	var righe: Array[String] = []
	for obj in q.objectives:
		var o := obj as QuestObjective
		if o == null:
			continue
		var p := get_progress(id, o.id)
		var fatto := p >= o.required
		var segno := "[x]" if fatto else "[ ]"
		var opt := " (facoltativo)" if o.optional else ""
		righe.append("%s %s%s" % [segno, o.description, opt])
	return "\n".join(righe)


# ---------------------------------------------------------------- macchina a stati missione principale

func get_main_quest_state(id: String = MAIN_QUEST_ID) -> String:
	if is_completed(id):
		return "COMPLETED"
	if not is_active(id):
		if id == MAIN_QUEST_ID and GameState.missione_1_attiva:
			return "FIND_HUT"
		return "NOT_STARTED"
	var salvato := str(GameState.quest_states.get(id, "ACCEPTED"))
	if not (salvato in STATI_MAIN):
		salvato = "ACCEPTED"
	if salvato == "NOT_STARTED":
		salvato = "ACCEPTED"
	return salvato


func _stato_calcolato(id: String) -> String:
	if is_completed(id):
		return "COMPLETED"
	if not is_active(id):
		return "NOT_STARTED"
	# La torcia si prende nella capanna; il vaso nella camera della seconda domus.
	if not GameState.has_tool("torcia"):
		return "ACCEPTED"
	if get_progress(id, "supera_torrente") < 1:
		return "EQUIPMENT_READY"
	if get_progress(id, "raggiungi_grotta") < 1:
		return "RIVER_CROSSED"
	if not GameState.has_tool("vaso") or get_progress(id, "prendi_vaso") < 1:
		return "CAVE_REACHED"
	if get_progress(id, "accendi_braciere") < 1:
		return "CAVE_REACHED"
	if get_progress(id, "risolvi_enigma") < 1:
		return "BRAZIER_LIT"
	if get_progress(id, "scopri_sorgente") < 1:
		return "PUZZLE_SOLVED"
	if get_progress(id, "riempi_vaso") < 1:
		return "SPRING_DISCOVERED"
	if get_progress(id, "consegna_vaso") < 1:
		return "WATER_COLLECTED"
	return "RETURNED_TO_CHIEF"


func _indice_stato(stato: String) -> int:
	return STATI_MAIN.find(stato)


func _sync_main_state() -> void:
	var id := MAIN_QUEST_ID
	if not is_active(id):
		if is_completed(id):
			GameState.quest_states[id] = "COMPLETED"
		return
	if not GameState.quest_progress.has(id) or typeof(GameState.quest_progress[id]) != TYPE_DICTIONARY:
		GameState.quest_progress[id] = {}
	# azioni compiute in anticipo / stato del mondo gia' coerente
	if GameState.has_tool("torcia"):
		_set_progress_silent(id, "prendi_torcia", 1)
	if GameState.has_tool("vaso"):
		_set_progress_silent(id, "prendi_vaso", 1)
	if GameState.last_checkpoint == "playground_sponda_nord":
		_set_progress_silent(id, "supera_torrente", 1)
	if GameState.is_puzzle_solved("playground_pressione"):
		_set_progress_silent(id, "risolvi_enigma", 1)
	if GameState.vase_state == "FULL" and GameState.vase_from_spring:
		_set_progress_silent(id, "scopri_sorgente", 1)
		_set_progress_silent(id, "riempi_vaso", 1)
	var vecchio := str(GameState.quest_states.get(id, "ACCEPTED"))
	if not (vecchio in STATI_MAIN):
		vecchio = "ACCEPTED"
	if vecchio == "NOT_STARTED":
		vecchio = "ACCEPTED"
	var nuovo := _stato_calcolato(id)
	# la missione principale non torna indietro (es. reset enigma)
	if _indice_stato(nuovo) < _indice_stato(vecchio):
		nuovo = vecchio
	if nuovo == vecchio:
		return
	GameState.quest_states[id] = nuovo
	_on_entra_stato_main(nuovo, vecchio)
	GameState.quest_changed.emit()
	quest_state_changed.emit(id, nuovo)
	if Ui != null and Ui.has_method("update_quest_tracker"):
		Ui.update_quest_tracker()
	if get_tree().get_first_node_in_group("player") != null:
		GameState.save_game()


func _on_entra_stato_main(nuovo: String, _vecchio: String) -> void:
	_hint_timer = 0.0
	_hint_stage = 0
	_hint_state = nuovo
	_help_emesso = false
	match nuovo:
		"FIND_HUT":
			pass
		"EQUIPMENT_READY":
			if Ui != null:
				Ui.show_toast("Torcia presa! Attraversa il ponte rotto con la tavola e raggiungi la seconda domus.")
		"RIVER_CROSSED":
			if Ui != null:
				Ui.show_toast("Torcia accesa! Entra nella grotta vicino alla seconda domus.")
		"CAVE_REACHED":
			if Ui != null:
				Ui.show_toast("Sei nella grotta: prendi il vaso nuragico nell'angolo della camera.")
		"BRAZIER_LIT":
			if Ui != null:
				Ui.show_toast("Vaso preso! Ora raggiungi il Pozzo Sacro Cristina in cima al sentiero.")
		"PUZZLE_SOLVED":
			if Ui != null:
				Ui.show_toast("Sei al Pozzo Sacro Cristina: scendi fino alla vasca.")
		"SPRING_DISCOVERED":
			AudioManager.play_music_stinger("scoperta")
			var nuova_scheda := GameState.discover_content("content.acqua_nuragica")
			var prima := GameState.award_once("playground.sorgente", 100)
			if Ui != null:
				var testo := "Acqua del Pozzo Sacro Cristina scoperta!"
				if prima:
					testo += " +100 monete"
				if nuova_scheda:
					testo += " · Scheda enciclopedica sbloccata"
				Ui.show_reward(testo)
		"WATER_COLLECTED":
			if Ui != null:
				Ui.show_reward("Vaso pieno con l'acqua del Pozzo Sacro Cristina! Torna dal Capotribu.")
		"COMPLETED":
			pass


func get_current_objective_text(id: String = MAIN_QUEST_ID) -> String:
	if not is_main_quest(id):
		return ""
	var stato := get_main_quest_state(id)
	if FASI_MAIN.has(stato):
		return str(FASI_MAIN[stato].get("obiettivo", ""))
	var q := get_quest(id)
	return q.title if q != null else ""


## Testo dell'obiettivo corrente per una missione secondaria (primo obiettivo
## non ancora completato; se tutti completati, invita a tornare dal giver).
func get_quest_current_objective(id: String) -> String:
	var q := get_quest(id)
	if q == null:
		return ""
	for obj in q.objectives:
		var o := obj as QuestObjective
		if o != null and not o.optional and get_progress(id, o.id) < o.required:
			return o.description
	return "Torna da " + q.giver_name + " per il ringraziamento"


func get_quest_hint(id: String) -> String:
	var q := get_quest(id)
	if q == null:
		return ""
	var stage := 0
	if q.sequential:
		stage = _hint_stage
	else:
		stage = int(_hint_stage_q.get(id, 0))
	if stage <= 0:
		return ""
	if stage >= 3:
		if q.hint3 != "":
			return q.hint3
		if q.hint2 != "":
			return q.hint2
	if stage == 2:
		if q.hint2 != "":
			return q.hint2
		if q.hint1 != "":
			return q.hint1
	if q.hint1 != "":
		return q.hint1
	# Fallback esplicito per le missioni storiche senza hint dedicati.
	if not q.objectives.is_empty():
		var o0 := q.objectives[0] as QuestObjective
		if o0 != null:
			return "Obiettivo: " + o0.description
	return ""


## Scopo breve della missione, mostrato nel riquadro laterale (SCOPO).
func get_quest_purpose(id: String) -> String:
	if id == MAIN_QUEST_ID:
		return "Il villaggio ha bisogno dell'acqua del Pozzo Sacro Cristina: prendi Torcia e Vaso nella capanna del Capotribu', raggiungi il Pozzo, riempi il Vaso e portalo al Capotribu'."
	var q := get_quest(id)
	if q == null:
		return ""
	return q.description


## Elenco puntuale dei passi da fare per il riquadro laterale (COSA FARE).
## Ogni voce: { "testo": String, "fatto": bool, "facoltativo": bool,
##              "tipo": String, "target": String }.
func get_quest_steps(id: String) -> Array:
	var out: Array = []
	if id == MAIN_QUEST_ID and is_main_quest(id):
		var stato := get_main_quest_state(id)
		if stato == "NOT_STARTED" or stato == "FIND_HUT":
			out.append({"testo": "Vai alla capanna del Capotribu' (segui l'indicatore giallo) e parla con lui: premi E (MANO).", "fatto": false, "facoltativo": false, "tipo": "guida", "target": "main_capanna"})
			return out
		var passi := [
			["Prendi la Torcia sul tavolo della capanna del Capotribu': avvicinati e premi E (MANO).", "prendi_torcia", "main_torcia"],
			["Prendi il Vaso nuragico: e' sul tavolo della capanna del Capotribu', accanto alla Torcia. Avvicinati e premi E (MANO): ti servira' per raccogliere l'acqua.", "prendi_vaso", "main_vaso"],
			["Prendi la Tavola nella camera del Nuraghe Monotorre 1 (E / MANO), posala sul ponte antico rotto con R (AZIONE), poi accendi la Torcia al fuoco acceso vicino alla seconda domus con F.", "supera_torrente", "main_domus_fate"],
			["Entra nella grotta vicino alla seconda domus (accanto al fuoco) e prosegui verso il Pozzo.", "raggiungi_grotta", "main_grotta"],
			["Segui il sentiero a tornanti fino in cima al Monte Pulchiana e raggiungi il Pozzo Sacro Cristina.", "risolvi_enigma", "main_pozzo"],
			["Scendi la scala del Pozzo fino alla vasca turchese; con il Vaso selezionato premi E (MANO) per riempirlo.", "riempi_vaso", "main_vasca"],
			["Risalita la scala, torna alla capanna del Capotribu' e consegna il Vaso pieno parlando con lui (E / MANO).", "consegna_vaso", "main_capanna"],
		]
		for p_v in passi:
			var pp: Array = p_v
			out.append({"testo": String(pp[0]), "fatto": get_progress(id, String(pp[1])) >= 1, "facoltativo": false, "tipo": "guida", "target": String(pp[2])})
		return out
	var q := get_quest(id)
	if q == null:
		return out
	for obj in q.objectives:
		var o := obj as QuestObjective
		if o == null:
			continue
		out.append({"testo": o.description, "fatto": get_progress(id, o.id) >= o.required, "facoltativo": o.optional, "tipo": o.type, "target": o.target_id})
	return out

func get_quest_progress_indicator(id: String) -> String:
	var q := get_quest(id)
	if q == null:
		return ""
	var tot := 0
	var fatti := 0
	for obj in q.objectives:
		var o := obj as QuestObjective
		if o == null or o.optional:
			continue
		tot += 1
		if get_progress(id, o.id) >= o.required:
			fatti += 1
	return "Obiettivi: %d/%d" % [fatti, tot]


func get_progress_indicator(id: String = MAIN_QUEST_ID) -> String:
	if not is_main_quest(id):
		return ""
	var stato := get_main_quest_state(id)
	var info: Dictionary = FASI_MAIN.get(stato, {})
	if info.is_empty():
		return ""
	return "Progresso: %d/%d" % [int(info.get("fase", 1)), int(info.get("totale", 7))]


func get_progress_fraction(id: String = MAIN_QUEST_ID) -> float:
	if not is_main_quest(id):
		return 0.0
	var stato := get_main_quest_state(id)
	var info: Dictionary = FASI_MAIN.get(stato, {})
	if info.is_empty():
		return 0.0
	return float(int(info.get("fase", 1))) / float(maxi(int(info.get("totale", 7)), 1))


func get_current_hint(id: String = MAIN_QUEST_ID) -> String:
	if not is_main_quest(id):
		return get_quest_hint(id)
	if _hint_stage <= 0:
		return ""
	var stato := get_main_quest_state(id)
	var info: Dictionary = FASI_MAIN.get(stato, {})
	if info.is_empty():
		return ""
	var chiave := "hint%d" % mini(_hint_stage, 2)
	return str(info.get(chiave, ""))


func can_deliver_main() -> bool:
	return is_active(MAIN_QUEST_ID) and get_main_quest_state() == "WATER_COLLECTED"


func deliver_main_quest() -> bool:
	if not can_deliver_main():
		return false
	var id := MAIN_QUEST_ID
	var prog: Dictionary = GameState.quest_progress.get(id, {})
	if _set_progress_silent(id, "consegna_vaso", 1):
		quest_progressed.emit(id, "consegna_vaso")
	var vecchio := get_main_quest_state(id)
	if vecchio == "WATER_COLLECTED":
		GameState.quest_states[id] = "RETURNED_TO_CHIEF"
		_on_entra_stato_main("RETURNED_TO_CHIEF", vecchio)
		quest_state_changed.emit(id, "RETURNED_TO_CHIEF")
		GameState.quest_changed.emit()
	return evaluate(id)


func sync_with_world() -> void:
	_sync_main_state()
	if Ui != null and Ui.has_method("update_quest_tracker"):
		Ui.update_quest_tracker()


var _sync_inventario_in_corso := false


## Quando il giocatore ottiene (o perde) uno strumento, le missioni attive
## registrano subito gli obiettivi "collect_tool" soddisfatti: vale qualunque
## esemplare dello strumento, non solo quello indicato dalla missione.
func _on_inventory_changed() -> void:
	if _sync_inventario_in_corso:
		return
	_sync_inventario_in_corso = true
	var cambiati: Array = []
	for id_v in GameState.active_quests.duplicate():
		var id := str(id_v)
		var q := get_quest(id)
		if q == null:
			continue
		if not GameState.quest_progress.has(id) or typeof(GameState.quest_progress[id]) != TYPE_DICTIONARY:
			GameState.quest_progress[id] = {}
		var prog: Dictionary = GameState.quest_progress[id]
		for obj in q.objectives:
			var o := obj as QuestObjective
			if o == null or o.type != "collect_tool" or o.target_id == "":
				continue
			if not GameState.has_tool(o.target_id):
				continue
			if int(prog.get(o.id, 0)) < o.required:
				prog[o.id] = o.required
				cambiati.append([id, o.id])
	_sync_inventario_in_corso = false
	if cambiati.is_empty():
		return
	for coppia in cambiati:
		quest_progressed.emit(str(coppia[0]), str(coppia[1]))
	for id_v in GameState.active_quests.duplicate():
		var id := str(id_v)
		var q := get_quest(id)
		if q == null:
			continue
		if not q.sequential:
			evaluate(id)
		else:
			_sync_main_state()
	GameState.quest_changed.emit()
	if Ui != null and Ui.has_method("update_quest_tracker"):
		Ui.update_quest_tracker()
	if get_tree().get_first_node_in_group("player") != null:
		GameState.save_game()


func notify_event(type: String, target_id: String = "", amount: int = 1) -> void:
	# Registra l'evento di mondo anche se nessuna missione e' attiva: cosi'
	# quando la missione verra' accettata il gioco sapra' cosa e' gia' stato fatto.
	GameState.segna_azione(type, target_id)
	for id_v in GameState.active_quests.duplicate():
		var id := str(id_v)
		var q := get_quest(id)
		if q == null:
			continue
		if q.sequential and type == "deliver" and id == MAIN_QUEST_ID:
			# la consegna avviene solo con vaso pieno dalla sorgente
			if get_main_quest_state(id) != "WATER_COLLECTED":
				continue
		if not GameState.quest_progress.has(id) or typeof(GameState.quest_progress[id]) != TYPE_DICTIONARY:
			GameState.quest_progress[id] = {}
		var prog: Dictionary = GameState.quest_progress[id]
		var changed := false
		for obj in q.objectives:
			var o := obj as QuestObjective
			if o == null:
				continue
			if o.type != type:
				continue
			if o.target_id != "" and o.target_id != target_id:
				continue
			var cur := int(prog.get(o.id, 0))
			if cur < o.required:
				var nuovo := mini(cur + amount, o.required)
				prog[o.id] = nuovo
				changed = true
				quest_progressed.emit(id, o.id)
				AudioManager.play_sfx("quest_progress", -4.0)
				if Ui != null:
					if nuovo >= o.required:
						if not o.optional:
							Ui.show_toast("Obiettivo completato: " + o.description)
					else:
						Ui.show_toast("Progresso missione %s: %d/%d" % [q.title, nuovo, o.required])
		if changed and not q.sequential:
			evaluate(id)
		elif q.sequential:
			_sync_main_state()
			if Ui != null and Ui.has_method("update_quest_tracker"):
				Ui.update_quest_tracker()
		if changed and get_tree().get_first_node_in_group("player") != null:
			GameState.save_game()


func evaluate(id: String) -> bool:
	var q := get_quest(id)
	if q == null or not is_active(id):
		return false
	var tutti := true
	for obj in q.objectives:
		var o := obj as QuestObjective
		if o == null or o.optional:
			continue
		# Riconosce gli strumenti posseduti e le azioni gia' compiute anche se
		# l'evento non e' passato da notify_event (es. caricamento salvataggio).
		if o.type == "collect_tool" and GameState.has_tool(o.target_id):
			_set_progress_silent(id, o.id, o.required)
		elif _azione_soddisfa(o):
			_set_progress_silent(id, o.id, o.required)
		if get_progress(id, o.id) < o.required:
			tutti = false
			break
	if tutti:
		return _complete(id)
	return false


func _complete(id: String) -> bool:
	var q := get_quest(id)
	if q == null:
		return false
	if not GameState.complete_quest(id, q.reward_xp):
		return false
	# Bonus una tantum se sono stati completati anche tutti gli obiettivi facoltativi.
	var bonus := 0
	if q.difficulty == "facile":
		bonus = ProgressionRules.coins_for("missione_facile_bonus")
	elif q.difficulty == "media":
		bonus = ProgressionRules.coins_for("missione_media_bonus")
	elif id == MAIN_QUEST_ID:
		bonus = ProgressionRules.coins_for("missione_principale_bonus")
	if bonus > 0 and _facoltativi_completi(id, q):
		GameState.award_once("quest_bonus." + id, bonus)
	GameState.active_quests.erase(id)
	_hint_stage_q.erase(id)
	_hint_timer_q.erase(id)
	_struggle_q.erase(id)
	if q.sequential:
		var vecchio := str(GameState.quest_states.get(id, "RETURNED_TO_CHIEF"))
		GameState.quest_states[id] = "COMPLETED"
		if id == MAIN_QUEST_ID:
			# finita la missione si torna al punto di partenza nel villaggio
			GameState.last_checkpoint = "playground_start"
		_on_entra_stato_main("COMPLETED", vecchio)
		quest_state_changed.emit(id, "COMPLETED")
	if q.reward_tool != "":
		if GameState.add_tool(q.reward_tool) and Ui != null:
			Ui.show_toast("Strumento sbloccato: " + ToolCatalog.display_name(q.reward_tool))
	if q.reward_content != "":
		var nuova_scheda := GameState.discover_content(q.reward_content)
		if nuova_scheda and Ui != null:
			Ui.show_toast("Nuova scheda enciclopedica sbloccata")
	if q.main_quest:
		if GameState.unlock_chapter("capitolo_1", ProgressionRules.points_for("capitolo")):
			AudioManager.play_sfx("chapter", -2.0)
			if Ui != null:
				Ui.show_toast("Capitolo completato: Il mistero della sorgente (+%d monete)" % ProgressionRules.points_for("capitolo"))
	GameState.quest_changed.emit()
	AudioManager.play_sfx("quest_complete", -1.0)
	AudioManager.play_music_stinger("ricompensa")
	if Ui != null:
		var badge_id := MedalCatalog.badge_for_quest(id)
		var badge_info: Dictionary = MedalCatalog.get_medal(badge_id) if badge_id != "" else {}
		var badge_name := str(badge_info.get("name", ""))
		Ui.show_toast("Missione completata: " + q.title + " (+%d monete)" % (q.reward_xp + bonus))
		if Ui.has_method("show_reward"):
			var testo := "Missione completata: +%d monete" % (q.reward_xp + bonus)
			if badge_name != "":
				testo += " · Distintivo: " + badge_name
			if q.main_quest:
				testo += " · Capitolo 1"
			Ui.show_reward(testo)
	if Ui != null and Ui.has_method("update_quest_tracker"):
		Ui.update_quest_tracker()
	# Se questa missione fa parte del Percorso, segnala la successiva sbloccata.
	var succ := MissioniAree.prossima(id)
	if succ != "":
		var sq := get_quest(succ)
		var stit := sq.title if sq != null else succ
		if Ui != null:
			Ui.show_toast("Missione %d di 5 sbloccata: %s" % [MissioniAree.numero_missione(succ), stit])
	GameState.save_game()
	quest_completed.emit(id)
	return true


func _facoltativi_completi(id: String, q: QuestData) -> bool:
	var ha_facoltativi := false
	for obj in q.objectives:
		var o := obj as QuestObjective
		if o == null or not o.optional:
			continue
		ha_facoltativi = true
		if get_progress(id, o.id) < o.required:
			return false
	return ha_facoltativi


func reset_all() -> void:
	guida_anticipata = false
	_struggle_totale = 0
	_hint_timer_q.clear()
	_hint_stage_q.clear()
	_hint_progress_q.clear()
	_struggle_q.clear()
	GameState.active_quests = []
	GameState.completed_quests = []
	GameState.quest_progress = {}
	GameState.quest_states = {}
	_hint_timer = 0.0
	_hint_stage = 0
	_hint_state = "NOT_STARTED"
	GameState.quest_changed.emit()
