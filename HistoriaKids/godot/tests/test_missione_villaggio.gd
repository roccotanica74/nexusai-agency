extends Node

## Test end-to-end della Missione 1 nel paesaggio reale del villaggio
## (nessuna scatola): capanna del Capotribu, fumo, oggetti, mano, torrente,
## grotta, enigma, sorgente, scorciatoia e consegna.
## Uso: godot --headless --path . res://tests/test_missione_villaggio.tscn

var _fails: Array[String] = []
var _world: Node
var _player: CharacterBody3D
var _capanna: Node3D
var _missione: Node


func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	InputActions.ensure()
	Quests.start_mission_1()
	await get_tree().process_frame
	Ui.hide_all()
	var sc: PackedScene = load("res://worlds/village/village_demo.tscn") as PackedScene
	if sc == null:
		_fail("villaggio non caricato")
		_finisci()
		return
	_world = sc.instantiate() as Node3D
	add_child(_world)
	await _processa(10)
	await _fisica(15)
	_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
	_capanna = _world.get_node_or_null("CapannaVisitabile") as Node3D
	_missione = _world.get_node_or_null("Missione1")
	if _player == null or _capanna == null or _missione == null:
		_fail("nodi base mancanti (player=%s capanna=%s missione=%s)" % [str(_player != null), str(_capanna != null), str(_missione != null)])
		_finisci()
		return

	await _test_inizio_e_capanna()
	await _test_oggetti_e_mano()
	await _test_percorso_missione()
	_finisci()


func _fail(msg: String) -> void:
	_fails.append(msg)
	print("MV_FAIL: ", msg)


func _ok(msg: String) -> void:
	print("MV_OK: ", msg)


func _fisica(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame


func _processa(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame


func _posa(pos: Vector3, yaw: float, pitch: float = -0.1) -> void:
	_player.global_position = pos
	_player.velocity = Vector3.ZERO
	_player.set("yaw", yaw)
	_player.set("pitch", pitch)
	var piv := _player.get_node("CameraPivot") as Node3D
	piv.rotation.y = yaw
	var spring := _player.get_node("CameraPivot/SpringArm3D") as Node3D
	spring.rotation.x = pitch
	var vis := _player.get_node("Visual") as Node3D
	vis.rotation.y = yaw


func _premi_bottone(testo: String) -> bool:
	var bottoni := Ui.get("_popup_buttons") as HBoxContainer
	if bottoni == null:
		return false
	for b in bottoni.get_children():
		if b is Button and (b as Button).text.to_lower().contains(testo):
			(b as Button).emit_signal("pressed")
			return true
	return false


func _test_inizio_e_capanna() -> void:
	var tracker := Ui.get("_quest_panel") as PanelContainer
	var obj := Ui.get("_quest_objective") as Label
	var prog := Ui.get("_quest_progress") as Label
	if tracker == null or not tracker.visible:
		_fail("tracker missione non visibile all'avvio")
	if obj == null or not obj.text.contains("capanna del Capotribu"):
		_fail("obiettivo iniziale errato: %s" % (obj.text if obj != null else "nullo"))
	if prog == null or not prog.text.contains("0/7"):
		_fail("indicatore iniziale errato: %s" % (prog.text if prog != null else "nullo"))
	if Quests.get_main_quest_state() != "FIND_HUT":
		_fail("stato iniziale atteso FIND_HUT, trovato " + Quests.get_main_quest_state())
	# capo seduto, fumo, oggetti
	var capo := _capanna.get_node_or_null("CapoCapanna") as QuestNPC
	if capo == null:
		_fail("Capotribu della capanna mancante")
		return
	if not bool(capo.get("_seduto")):
		_fail("Capotribu non parte seduto")
	var anim := capo.get("_anim") as AnimationPlayer
	if anim == null or not anim.has_animation("seduto"):
		_fail("animazione seduto mancante sul Capotribu")
	if _capanna.get_node_or_null("FumoCapanna") == null:
		_fail("fumo dal tetto della capanna mancante")
	for id in ["torcia", "vaso", "corda", "tavola"]:
		if _capanna.get_node_or_null("OggettoCapanna_" + id) == null:
			_fail("oggetto capanna mancante: " + id)
	if _world.get_node_or_null("Missione1/Animale_CinghialeMissione") == null:
		_fail("cinghiale del sentiero mancante")
	_ok("inizio: tracker FIND_HUT, capanna con Capotribu seduto, fumo e oggetti")

	# aiuto dopo 50 secondi con indicatore luminoso
	Quests.set("_hint_timer", 55.0)
	Quests.call("_process", 0.1)
	await _processa(3)
	var beacon := _missione.call("get_indicatore") as Node3D
	if beacon == null or not beacon.visible:
		_fail("indicatore capanna non visibile dopo 50 secondi")
	var hint := Ui.get("_quest_hint") as Label
	if hint == null or not hint.visible or not hint.text.contains("indicatore"):
		_fail("suggerimento forte dopo 50 secondi mancante")
	_ok("aiuto dopo 50 s: suggerimento forte e indicatore luminoso sulla capanna")

	# ingresso nella capanna: il Capotribu si alza e spiega
	var dentro := _capanna.to_global(Vector3(0.0, 0.1, 1.9))
	_posa(dentro, _capanna.rotation.y + PI, -0.05)
	await _fisica(12)
	await _processa(12)
	var popup := Ui.get("_popup") as PanelContainer
	if popup == null or not popup.visible:
		_fail("dialogo automatico del Capotribu non mostrato all'ingresso")
	if bool(capo.get("_seduto")):
		_fail("il Capotribu non si e' alzato all'ingresso")
	if anim != null and anim.current_animation != "talk" and anim.current_animation != "saluta":
		_fail("animazione del Capotribu dopo essersi alzato non valida: " + anim.current_animation)
	if not _premi_bottone("accetta"):
		_fail("pulsante Accetta la missione mancante nella capanna")
	await _processa(4)
	if not Quests.is_active("prova_capotribu"):
		_fail("missione non accettata dalla capanna")
	if Quests.get_main_quest_state() != "ACCEPTED":
		_fail("stato dopo accettazione errato: " + Quests.get_main_quest_state())
	if popup != null and popup.visible:
		_fail("dialogo non chiuso dopo accettazione")
	if beacon != null and beacon.visible:
		_fail("indicatore capanna ancora visibile dopo accettazione")
	_ok("ingresso capanna: Capotribu in piedi, dialogo, missione accettata")


func _test_oggetti_e_mano() -> void:
	Ui.call("_build_touch")
	Ui.show_hud()
	await _processa(3)
	var mano := Ui.get("_hand_btn") as Button
	if mano == null or not mano.visible:
		_fail("pulsante MANO sopra SALTA/PARLA mancante")
	var parla := Ui.get("_hud").get_node_or_null("TouchParla") as Control
	var salta := Ui.get("_hud").get_node_or_null("TouchSalta") as Control
	if parla == null or salta == null:
		_fail("pulsanti SALTA/PARLA mancanti nell'HUD touch")
	elif mano != null and parla != null and salta != null:
		if not (mano.position.y < parla.position.y and parla.position.y < salta.position.y):
			_fail("il pulsante MANO non e' sopra PARLA/SALTA")
	# avvicinati al tavolo degli oggetti e prendi con il pulsante MANO
	var vicino := _capanna.to_global(Vector3(1.55, 0.1, 1.78))
	_posa(vicino, _capanna.rotation.y + PI, -0.12)
	await _fisica(14)
	await _processa(10)
	var fx := Ui.get("_hand_fx") as TextureRect
	var visto_fx := false
	for i in range(14):
		Ui.call("_on_hand_button")
		await _processa(2)
		if fx != null and fx.visible:
			visto_fx = true
		await _processa(16)
		if GameState.has_tool("torcia") and GameState.has_tool("vaso") and GameState.has_tool("corda") and GameState.has_tool("tavola"):
			break
	if not (GameState.has_tool("torcia") and GameState.has_tool("vaso")):
		_fail("torcia/vaso non raccolti con il pulsante MANO")
	if not visto_fx:
		_fail("animazione della mano che prende non visibile")
	if Quests.get_main_quest_state() != "EQUIPMENT_READY":
		_fail("stato atteso EQUIPMENT_READY dopo torcia+vaso, trovato " + Quests.get_main_quest_state())
	var anim := _player.get("_anim") as AnimationPlayer
	if anim == null:
		_fail("AnimationPlayer del player mancante")
	_ok("pulsante MANO: oggetti presi dalla capanna, animazione mano, stato EQUIPMENT_READY")


func _test_percorso_missione() -> void:
	# --- torrente: percorso pietre (z=42) da est a ovest
	_posa(Vector3(-52.6, 0.12, 42.0), PI * 0.5, -0.1)
	await _fisica(10)
	Input.action_press("move_forward")
	await _fisica(95)
	Input.action_release("move_forward")
	await _fisica(5)
	if _player.global_position.x > -57.2 or _player.global_position.y < -0.3:
		_fail("torrente: passaggio sulle pietre non riuscito (pos=%s)" % str(_player.global_position))
	if Quests.get_progress("prova_capotribu", "supera_torrente") < 1:
		_fail("torrente: obiettivo supera_torrente non registrato")
	_ok("torrente: attraversato sulle pietre a x=%.1f" % _player.global_position.x)

	# --- tronco: spostato nell'alloggiamento
	var tronco := _missione.call("get_tronco") as InteractiveProp
	var socket := _missione.call("get_socket") as ObjectSocket
	_posa(Vector3(-48.7, 0.12, 54.0), PI * 0.5, -0.1)
	await _fisica(16)
	if tronco == null or socket == null:
		_fail("tronco/socket missione mancanti")
	else:
		var ti := tronco.get_prop_interactable()
		if ti == null or _player.get("_current") != ti:
			_fail("tronco missione: area di presa non rilevata (current=%s)" % str(_player.get("_current")))
		else:
			_player.call("_try_interact")
			await _fisica(3)
			Input.action_press("move_forward")
			for i in range(220):
				await get_tree().physics_frame
				if socket.has_object():
					break
			Input.action_release("move_forward")
			await _fisica(8)
			if not socket.has_object():
				_fail("tronco missione: non agganciato come ponte (pos=%s)" % str(tronco.global_position))
			else:
				_ok("torrente: tronco agganciato come ponte a z=54")

	# --- tavola: ponte a z=60
	var slot := _missione.get_node_or_null("SlotTavola") as PlankBridgeSlot
	if slot == null:
		_fail("slot tavola missione mancante")
	elif GameState.has_tool("tavola"):
		_player.call("equip_tool", "tavola")
		_posa(Vector3(-51.9, 0.12, 60.0), PI * 0.5, -0.1)
		await _fisica(14)
		_player.call("usa_strumento")
		await _fisica(8)
		if not slot.is_placed():
			_fail("tavola missione: ponte non posizionato")
		else:
			_ok("torrente: ponte di tavola posizionato a z=60")

	# --- grotta: ingresso, braciere, stele
	_posa(Vector3(-68.8, 0.12, 50.0), PI * 0.5, -0.1)
	await _fisica(10)
	Input.action_press("move_forward")
	await _fisica(35)
	Input.action_release("move_forward")
	await _fisica(5)
	if not bool(_missione.call("is_inside_cave", _player.global_position)):
		_fail("grotta missione: ingresso non attraversabile (pos=%s)" % str(_player.global_position))
		if Quests.get_progress("prova_capotribu", "raggiungi_grotta") < 1:
			# registra comunque per il seguito del test, ma segnala il problema
			Quests.notify_event("enter_cave", "grotta_playground")
	if Quests.get_progress("prova_capotribu", "raggiungi_grotta") < 1:
		_fail("grotta missione: obiettivo raggiungi_grotta non registrato")
	var braciere := _missione.call("get_braciere") as FlammableComponent
	if braciere != null:
		_posa(Vector3(-72.2, 0.12, 50.9), PI * 0.5, -0.1)
		await _fisica(14)
		await _processa(10)
		_player.call("equip_tool", "torcia")
		_player.call("set_torch_active", true)
		if _player.get("_current") != braciere:
			_fail("braciere missione: area di interazione non rilevata (current=%s)" % str(_player.get("_current")))
		_player.call("_try_interact")
		await _fisica(3)
		if not braciere.lit:
			_fail("braciere missione: non acceso con la torcia")
		if Quests.get_main_quest_state() != "BRAZIER_LIT":
			_fail("stato atteso BRAZIER_LIT, trovato " + Quests.get_main_quest_state())
		var stele := _missione.get_node_or_null("GrottaMissione/Stele") as InspectableComponent
		if stele != null:
			stele.interact()
			await _processa(2)
			Ui.close_popup()
			await _processa(2)
			if Quests.get_progress("prova_capotribu", "osserva_stele") < 1:
				_fail("stele missione: obiettivo facoltativo non registrato")
		_ok("grotta missione: ingresso, braciere acceso e stele facoltativa")

	# --- enigma: pietra sulla piastra
	var pietra := _missione.call("get_pietra") as InteractiveProp
	var enigma := _missione.get_node_or_null("Enigma") as PuzzleManager
	var cancello := _missione.get_node_or_null("Cancello") as DoorController
	if pietra == null or enigma == null or cancello == null:
		_fail("componenti enigma missione mancanti")
		return
	_posa(Vector3(-60.5, 0.12, 56.1), 0.0, -0.1)
	await _fisica(14)
	await _processa(10)
	var pi := pietra.get_prop_interactable()
	if pi == null or _player.get("_current") != pi:
		_fail("pietra missione: area di presa non rilevata (current=%s)" % str(_player.get("_current")))
	_player.call("_try_interact")
	await _processa(2)
	if _player.get("carried_prop") != pietra:
		_fail("pietra missione: raccolta non riuscita")
	_posa(Vector3(-63.8, 0.12, 58.5), PI, -0.1)
	await _fisica(14)
	_player.call("lascia_oggetto")
	await _fisica(90)
	if not enigma.solved or not cancello.is_open():
		_fail("enigma missione: piastra/cancello non attivati (solved=%s open=%s)" % [str(enigma.solved), str(cancello.is_open())])
	if Quests.get_main_quest_state() != "PUZZLE_SOLVED":
		_fail("stato atteso PUZZLE_SOLVED, trovato " + Quests.get_main_quest_state())
	if not bool(_missione.call("is_scorciatoia_aperta")):
		_fail("scorciatoia missione non aperta dopo l'enigma")
	_ok("enigma missione: pietra sulla piastra, cancello aperto, scorciatoia aperta")

	# --- sorgente: scoperta + riempimento vaso
	_posa(Vector3(-68.0, 0.12, 72.6), PI, -0.1)
	await _fisica(15)
	await _processa(10)
	if Quests.get_progress("prova_capotribu", "scopri_sorgente") < 1:
		_fail("sorgente missione: scoperta non registrata")
	if Quests.get_main_quest_state() != "SPRING_DISCOVERED":
		_fail("stato atteso SPRING_DISCOVERED, trovato " + Quests.get_main_quest_state())
	if not ("content.acqua_nuragica" in GameState.discovered):
		_fail("sorgente missione: contenuto enciclopedico non sbloccato")
	_player.call("equip_tool", "vaso")
	await _fisica(8)
	_player.call("usa_strumento")
	await _processa(2)
	if not bool(_player.get("vaso_pieno")) or not bool(_player.get("vaso_da_sorgente")):
		_fail("sorgente missione: vaso non riempito dalla sorgente")
	if Quests.get_main_quest_state() != "WATER_COLLECTED":
		_fail("stato atteso WATER_COLLECTED, trovato " + Quests.get_main_quest_state())
	_ok("sorgente missione: scoperta, enciclopedia e vaso FULL da sorgente")

	# --- ritorno tramite scorciatoia e consegna al Capotribu
	_posa(Vector3(-58.2, 0.12, 48.0), -PI * 0.5, -0.1)
	await _fisica(10)
	Input.action_press("move_forward")
	await _fisica(90)
	Input.action_release("move_forward")
	await _fisica(5)
	if _player.global_position.x < -53.4 or _player.global_position.y < -0.3:
		_fail("scorciatoia missione: attraversamento non riuscito (pos=%s)" % str(_player.global_position))
	else:
		_ok("scorciatoia missione: torrente attraversato verso la capanna (x=%.1f)" % _player.global_position.x)

	var capo := _capanna.get_node_or_null("CapoCapanna") as QuestNPC
	if capo == null:
		_fail("consegna: Capotribu mancante")
		return
	# avvicinati all'ingresso: il Capotribu si alza e apre il dialogo di consegna
	var dentro := _capanna.to_global(Vector3(0.0, 0.1, 1.9))
	_posa(dentro, _capanna.rotation.y + PI, -0.05)
	await _fisica(12)
	await _processa(14)
	if not _premi_bottone("consegna"):
		_fail("consegna missione: pulsante Consegna il vaso mancante")
	await _processa(5)
	if not GameState.is_quest_completed("prova_capotribu"):
		_fail("consegna missione: missione non completata (stato=%s)" % Quests.get_main_quest_state())
	if Quests.get_main_quest_state() != "COMPLETED":
		_fail("consegna missione: stato finale errato")
	if not ("custode_sorgente" in GameState.medals):
		_fail("consegna missione: distintivo Custode della sorgente mancante")
	if bool(_player.get("vaso_pieno")):
		_fail("consegna missione: vaso non svuotato dopo la consegna")
	_ok("consegna al Capotribu: missione COMPLETED e distintivo Custode della sorgente")


func _finisci() -> void:
	if _fails.is_empty():
		print("TEST_MISSIONE_VILLAGGIO_OK")
		get_tree().quit(0)
	else:
		for f in _fails:
			print("TEST_FAIL: ", f)
		print("TEST_MISSIONE_VILLAGGIO_FAIL (%d)" % _fails.size())
		get_tree().quit(1)
