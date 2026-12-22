extends Node

## Test end-to-end della Missione 1 nel paesaggio reale del villaggio,
## usando solo elementi esistenti: capanna del Capotribu, seconda domus sul
## Monte Pulchiana (fuoco accanto alla domus + grotta interna visitabile),
## Pozzo di Santa Cristina in cima al sentiero del monte.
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
	await _processa(12)
	await _fisica(15)
	_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
	_capanna = _world.get_node_or_null("CapannaVisitabile") as Node3D
	_missione = _world.get_node_or_null("Missione1")
	if _player == null or _capanna == null or _missione == null:
		_fail("nodi base mancanti (player=%s capanna=%s missione=%s)" % [str(_player != null), str(_capanna != null), str(_missione != null)])
		_finisci()
		return
	if _missione.call("get_fuoco_domus") == null:
		# il collegamento al mondo e' differito: aspetta qualche frame
		await _processa(10)
		await _fisica(5)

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
	# nessuna geometria inventata della vecchia missione
	for nome in ["GrottaMissione", "AcquaTorrenteMissione", "SlotTavola", "Enigma", "Cancello",
			"Sorgente", "Animale_CinghialeMissione", "BarrieraFiumeA", "Tavola", "Pietra", "Pressione"]:
		if _missione.get_node_or_null(nome) != null:
			_fail("elemento inventato ancora presente: " + nome)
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
	# elementi esistenti della missione: seconda domus, fuoco, grotta, Pozzo Santa Cristina
	var monte := _missione.call("get_monte") as Node3D
	var domus_fate := _missione.call("get_domus_fate") as Node3D
	var domus_interno := _missione.call("get_domus_interno") as Node3D
	var fuoco := _missione.call("get_fuoco_domus") as Node3D
	var accensione := _missione.call("get_punto_accensione") as TorchIgnitionComponent
	var pozzo := _missione.call("get_pozzo") as Node3D
	var pozzo_interno := _missione.call("get_pozzo_interno") as Node3D
	if monte == null:
		_fail("Monte Pulchiana mancante")
	if domus_fate == null or domus_interno == null:
		_fail("seconda domus o grotta interna mancante")
	if fuoco == null or not (fuoco is FaloNuragico):
		_fail("fuoco accanto alla domus mancante o non e' un FaloNuragico")
	elif not bool(fuoco.get("_acceso")):
		_fail("fuoco accanto alla domus non acceso")
	if accensione == null or not accensione.is_in_group("fonti_fuoco"):
		_fail("punto per accendere la torcia accanto alla domus mancante")
	if domus_fate != null and fuoco != null:
		var df := Vector2(domus_fate.global_position.x - fuoco.global_position.x, domus_fate.global_position.z - fuoco.global_position.z).length()
		if df > 8.0:
			_fail("fuoco troppo lontano dalla seconda domus: %.2f m" % df)
	if pozzo == null or pozzo_interno == null:
		_fail("Pozzo di Santa Cristina o suo interno mancante")
	else:
		if pozzo.global_position.distance_to(Vector3(245.0, 64.0, 130.0)) > 0.6:
			_fail("Pozzo non in cima al sentiero del monte: %s" % str(pozzo.global_position))
		var sent = monte.get("sentiero_xz") if monte != null else null
		if sent != null and typeof(sent) == TYPE_ARRAY and (sent as Array).size() > 0:
			var fine: Vector2 = (sent as Array)[(sent as Array).size() - 1]
			var d_fine := Vector2(pozzo.global_position.x - fine.x, pozzo.global_position.z - fine.y).length()
			if d_fine > 7.0:
				_fail("Pozzo troppo lontano dalla fine del sentiero: %.2f m" % d_fine)
		var fonte := pozzo_interno.get_node_or_null("AcquaVascaPozzo") as WaterSourceComponent
		if fonte == null or not fonte.is_spring:
			_fail("acqua della vasca del Pozzo non configurata come sorgente")
	_ok("inizio: tracker FIND_HUT, capanna, seconda domus con fuoco e grotta, Pozzo in vetta")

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
	var azione := Ui.get("_action_btn") as Button
	var parla := Ui.get("_hud").get_node_or_null("TouchParla") as Control
	var salta := Ui.get("_hud").get_node_or_null("TouchSalta") as Control
	if mano == null or not mano.visible:
		_fail("pulsante MANO sopra SALTA/PARLA mancante")
	if azione == null or not azione.visible:
		_fail("pulsante AZIONE sopra MANO mancante")
	if parla == null or salta == null:
		_fail("pulsanti SALTA/PARLA mancanti nell'HUD touch")
	elif azione != null and mano != null and parla != null and salta != null:
		if not (azione.position.y < mano.position.y and mano.position.y < parla.position.y and parla.position.y < salta.position.y):
			_fail("il pulsante AZIONE non e' sopra MANO/PARLA/SALTA")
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
	# la torcia NON si accende lontano dal fuoco della domus (es. nella capanna)
	_player.call("equip_tool", "torcia")
	await _fisica(8)
	Ui.call("_on_action_button")
	await _processa(4)
	await _fisica(4)
	if bool(_player.call("is_torch_lit")):
		_fail("la torcia si e' accesa senza essere al fuoco accanto alla domus")
	var anim := _player.get("_anim") as AnimationPlayer
	if anim == null:
		_fail("AnimationPlayer del player mancante")
	_ok("pulsanti AZIONE/MANO: oggetti presi, mano animata, torcia spenta lontano dal fuoco")


func _test_percorso_missione() -> void:
	var monte := _missione.call("get_monte") as Node3D
	var domus_fate := _missione.call("get_domus_fate") as Node3D
	var domus_interno := _missione.call("get_domus_interno") as Node3D
	var fuoco := _missione.call("get_fuoco_domus") as Node3D
	var pozzo := _missione.call("get_pozzo") as Node3D
	var pozzo_interno := _missione.call("get_pozzo_interno") as Node3D
	if monte == null or domus_fate == null or domus_interno == null or fuoco == null or pozzo == null or pozzo_interno == null:
		_fail("elementi missione mancanti per il percorso")
		return

	# --- 1. fuoco accanto alla seconda domus: accendi la torcia con AZIONE
	var fuoco_pos: Vector3 = _missione.call("get_fuoco_pos")
	var sent = monte.get("sentiero_xz")
	if sent == null or typeof(sent) != TYPE_ARRAY or (sent as Array).size() < 20:
		_fail("sentiero del monte non disponibile")
		return
	var p_sent: Vector2 = (sent as Array)[13]
	var p_vicino := p_sent.lerp(Vector2(fuoco_pos.x, fuoco_pos.z), 0.16)
	var y_terr := float(monte.call("_altezza_rete", p_vicino.x, p_vicino.y))
	_posa(Vector3(p_vicino.x, y_terr + 0.10, p_vicino.y), 0.0, -0.05)
	await _fisica(16)
	await _processa(10)
	_player.call("equip_tool", "torcia")
	await _fisica(8)
	if bool(_player.call("is_torch_lit")):
		_fail("torcia gia' accesa prima del fuoco")
	Ui.call("_on_action_button")
	await _processa(4)
	await _fisica(8)
	if not bool(_player.call("is_torch_lit")):
		_fail("la torcia non si e' accesa al fuoco accanto alla seconda domus (pos=%s fuoco=%s)" % [str(_player.global_position), str(fuoco_pos)])
	if Quests.get_progress("prova_capotribu", "supera_torrente") < 1:
		_fail("obiettivo torcia accesa al fuoco non registrato")
	if Quests.get_main_quest_state() != "RIVER_CROSSED":
		_fail("stato atteso RIVER_CROSSED dopo torcia al fuoco, trovato " + Quests.get_main_quest_state())
	var ign := _missione.call("get_punto_accensione") as TorchIgnitionComponent
	if ign != null and ign.can_interact():
		_fail("il fuoco resta interattivo con la torcia gia' accesa")
	_ok("fuoco accanto alla seconda domus: torcia accesa con AZIONE, stato RIVER_CROSSED")

	# --- 2. grotta vicino alla seconda domus (interno visitabile esistente)
	var dentro_grotta := domus_interno.to_global(Vector3(-2.30, 0.08, 2.70))
	_posa(dentro_grotta, 0.0, 0.0)
	await _fisica(14)
	await _processa(10)
	if not bool(_missione.call("is_inside_cave", _player.global_position)):
		_fail("posizione di test non riconosciuta dentro la grotta della seconda domus (pos=%s)" % str(_player.global_position))
	if Quests.get_progress("prova_capotribu", "raggiungi_grotta") < 1:
		_fail("obiettivo raggiungi_grotta non registrato entrando nella grotta")
	if Quests.get_main_quest_state() != "CAVE_REACHED":
		_fail("stato atteso CAVE_REACHED, trovato " + Quests.get_main_quest_state())
	_ok("grotta della seconda domus: ingresso registrato, stato CAVE_REACHED")

	# --- 3. arrivo al Pozzo di Santa Cristina in cima al sentiero
	var fuori_pozzo := pozzo.global_position + Vector3(0.0, 0.20, 5.6)
	_posa(fuori_pozzo, 0.0, -0.05)
	await _fisica(14)
	await _processa(10)
	if Quests.get_progress("prova_capotribu", "accendi_braciere") < 1:
		_fail("obiettivo raggiungi il Pozzo non registrato (pos=%s)" % str(_player.global_position))
	if Quests.get_main_quest_state() != "BRAZIER_LIT":
		_fail("stato atteso BRAZIER_LIT al Pozzo, trovato " + Quests.get_main_quest_state())
	_ok("Pozzo di Santa Cristina: arrivo in vetta registrato, stato BRAZIER_LIT")

	# --- 4. discesa reale la scala fino alla camera a tholos davanti alla vasca
	# (nessun teletrasporto: si cammina dal portale giu' per la rampa)
	Input.action_press("move_forward")
	for i in range(300):
		await get_tree().physics_frame
		if Quests.get_main_quest_state() == "SPRING_DISCOVERED":
			break
	Input.action_release("move_forward")
	await _fisica(10)
	await _processa(10)
	if not bool(_missione.call("is_nella_camera_vasca", _player.global_position)):
		_fail("discesa nel Pozzo: il giocatore non e' arrivato alla camera della vasca (pos=%s)" % str(_player.global_position))
	if Quests.get_progress("prova_capotribu", "risolvi_enigma") < 1:
		_fail("obiettivo discesa nel Pozzo non registrato")
	if Quests.get_progress("prova_capotribu", "scopri_sorgente") < 1:
		_fail("scoperta dell'acqua del Pozzo non registrata")
	if Quests.get_main_quest_state() != "SPRING_DISCOVERED":
		_fail("stato atteso SPRING_DISCOVERED, trovato " + Quests.get_main_quest_state())
	if not ("content.acqua_nuragica" in GameState.discovered):
		_fail("contenuto enciclopedico non sbloccato alla scoperta del Pozzo")
	_ok("Pozzo Santa Cristina: discesa nella camera, acqua scoperta e scheda sbloccata")

	# --- 5. riempi il vaso alla vasca del Pozzo con AZIONE
	_player.call("equip_tool", "vaso")
	await _fisica(10)
	await _processa(6)
	Ui.call("_on_action_button")
	await _processa(5)
	await _fisica(6)
	if not bool(_player.get("vaso_pieno")) or not bool(_player.get("vaso_da_sorgente")):
		_fail("vaso non riempito con l'acqua del Pozzo di Santa Cristina")
	if Quests.get_main_quest_state() != "WATER_COLLECTED":
		_fail("stato atteso WATER_COLLECTED, trovato " + Quests.get_main_quest_state())
	_ok("vaso nuragico riempito alla vasca del Pozzo: stato WATER_COLLECTED")

	# --- 6. ritorno alla capanna e consegna al Capotribu
	var capo := _capanna.get_node_or_null("CapoCapanna") as QuestNPC
	if capo == null:
		_fail("consegna: Capotribu mancante")
		return
	var dentro := _capanna.to_global(Vector3(0.0, 0.1, 1.9))
	_posa(dentro, _capanna.rotation.y + PI, -0.05)
	await _fisica(14)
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
