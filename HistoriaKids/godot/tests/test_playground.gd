extends Node

## Test funzionale end-to-end del Gameplay Playground (Fase 2-3).
## Eseguibile con: godot --headless --path . res://tests/test_playground.tscn

var _fails: Array[String] = []
var _pg: Node3D
var _player: CharacterBody3D
var _ui_popup_checked := false


func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.percorso_strict = false
	InputActions.ensure()
	await get_tree().process_frame
	Ui.hide_all()

	var sc: PackedScene = load("res://worlds/nuragic_age/gameplay_playground.tscn") as PackedScene
	if sc == null:
		_fail("scena playground non caricata")
		_finisci()
		return
	_pg = sc.instantiate() as Node3D
	add_child(_pg)
	await _processa(6)
	await _fisica(12)
	_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
	if _player == null:
		_fail("player non trovato nel playground")
		_finisci()
		return

	await _test_scena_e_input()
	await _test_viste_camera()
	await _test_movimento_e_camera()
	await _test_personaggi_quest()
	await _test_torcia_grotta_stele()
	await _test_trasporto_enigma_obiettivo()
	await _test_ritorno_consegna()
	await _test_percorsi_torrente()
	await _test_caduta_checkpoint()
	await _test_attivita_6b()
	await _test_quest_completata()
	_finisci()


func _fail(msg: String) -> void:
	_fails.append(msg)
	print("PG_FAIL: ", msg)


func _ok(msg: String) -> void:
	print("PG_OK: ", msg)


func _fisica(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame


func _processa(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame


func _posa(pos: Vector3, yaw: float = 0.0) -> void:
	_player.global_position = pos
	_player.velocity = Vector3.ZERO
	_player.set("yaw", yaw)
	var piv := _player.get_node("CameraPivot") as Node3D
	if piv != null:
		piv.rotation.y = yaw
	var vis := _player.get_node("Visual") as Node3D
	if vis != null:
		vis.rotation.y = yaw
	_player.set("pitch", -0.1)


func _test_scena_e_input() -> void:
	for azione in InputActions.action_names():
		if not InputMap.has_action(str(azione)):
			_fail("InputMap: azione mancante " + str(azione))
	var nomi := ["Tronco", "Pietra", "Pressione", "Cancello", "Enigma", "Torcia", "Grotta/Braciere",
		"Grotta/Stele", "Sorgente", "Sorgente/AcquaSorgente", "Sorgente/BacinoSorgente",
		"Scorciatoia", "PonteTronco", "Rampa", "Piattaforma", "RocciaGradino",
		"CheckpointSpondaNord", "Grotta", "AcquaTorrente", "AcquaFonte", "BancoStrumenti",
		"Strumento_vaso", "Strumento_corda", "Strumento_arco", "Strumento_tavola",
		"Animale_Pecora", "Animale_Muflone", "Animale_Cinghiale", "Animale_Cervo",
		"NPC_Capotribu", "NPC_Pastore", "NPC_Contadino", "NPC_Artigiana",
		"NPC_Pellegrino", "NPC_Arciere", "NPC_Tessitrice", "NPC_Sacerdotessa",
		"NPC_Suonatore", "NPC_DonnaOfferente",
		"Bersaglio", "CiotolaOfferta", "FascioGrano", "FusoLana", "Bronzetto",
		"CeppoLegna", "CovoneGrano", "StaccionataRotta", "SlotTavola"]
	for n in nomi:
		if _pg.get_node_or_null(n) == null:
			_fail("nodo mancante nel playground: " + n)
	if _pg.call("is_inside_interior", Vector3(-8.2, 0.5, -6.2)) != true:
		_fail("is_inside_interior non riconosce la grotta sulla sponda nord")
	if _pg.call("is_inside_interior", Vector3(-7.5, 0.5, 6.5)) == true:
		_fail("is_inside_interior riconosce ancora la vecchia posizione della grotta")
	if bool(_pg.call("is_scorciatoia_aperta")):
		_fail("la scorciatoia non deve essere aperta all'inizio")
	var cinghiale := _pg.get_node_or_null("Animale_Cinghiale") as Node3D
	if cinghiale == null or cinghiale.position.z > -2.2:
		_fail("cinghiale: non si trova sul sentiero della sponda nord")
	if _pg.get_node_or_null("SentieroGrotta_0") == null or _pg.get_node_or_null("SentieroSorgente_0") == null:
		_fail("sentiero naturale tra torrente, grotta e sorgente mancante")
	# Luca e Sofia
	var model_luca: Node = _player.get("_model")
	if model_luca == null:
		_fail("modello Luca non istanziato")
	var tree: AnimationTree = _player.get("_tree") as AnimationTree
	if tree == null or not tree.active:
		_fail("AnimationTree non attivo")
	GameState.set_character("sofia")
	await _processa(2)
	var model_sofia: Node = _player.get("_model")
	if model_sofia == null or not (model_sofia as Node3D).scene_file_path.contains("Sofia"):
		_fail("cambio personaggio a Sofia non riuscito")
	GameState.set_character("luca")
	await _processa(2)
	# camera
	var spring := _player.get_node_or_null("CameraPivot/SpringArm3D") as SpringArm3D
	var cam := _player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
	if spring == null or cam == null:
		_fail("telecamera terza persona (SpringArm/Camera3D) assente")
	else:
		if not cam.current:
			_fail("Camera3D del giocatore non e' quella corrente")
		# rotazione camera via trascinamento (funziona anche senza mouse capture headless)
		var yaw0 := float(_player.get("yaw"))
		var tp := InputEventScreenTouch.new()
		tp.index = 0
		tp.pressed = true
		tp.position = Vector2(900.0, 400.0)
		_player.call("_unhandled_input", tp)
		var dr := InputEventScreenDrag.new()
		dr.index = 0
		dr.position = Vector2(1000.0, 380.0)
		_player.call("_unhandled_input", dr)
		var tr := InputEventScreenTouch.new()
		tr.index = 0
		tr.pressed = false
		tr.position = Vector2(1000.0, 380.0)
		_player.call("_unhandled_input", tr)
		if is_equal_approx(yaw0, float(_player.get("yaw"))):
			_fail("rotazione telecamera non applicata")
		_player.set("yaw", 0.0)
		_player.set("pitch", -0.1)
		(piv_of(_player)).rotation.y = 0.0
		spring.rotation.x = -0.1
	_ok("scena, nodi, InputMap, Luca/Sofia, camera")


func piv_of(p: Node) -> Node3D:
	return p.get_node("CameraPivot") as Node3D


func _test_viste_camera() -> void:
	var spring := _player.get_node_or_null("CameraPivot/SpringArm3D") as SpringArm3D
	var vis := _player.get_node_or_null("Visual") as Node3D
	if spring == null or vis == null:
		_fail("viste camera: nodi SpringArm/Visual mancanti")
		return
	# default: terza persona
	GameState.set_camera_mode("third")
	await _fisica(3)
	if bool(_player.get("prima_persona")):
		_fail("vista: default non e' terza persona")
	if spring.spring_length < 4.0:
		_fail("vista terza persona: SpringArm troppo corta (%.2f)" % spring.spring_length)
	if not vis.visible:
		_fail("vista terza persona: modello non visibile")
	# prima persona
	GameState.set_camera_mode("first")
	await _fisica(3)
	if not bool(_player.get("prima_persona")):
		_fail("vista: passaggio a prima persona non applicato")
	if spring.spring_length > 0.2:
		_fail("vista prima persona: SpringArm non ravvicinata (%.2f)" % spring.spring_length)
	if vis.visible:
		_fail("vista prima persona: modello visibile/coprente")
	if float(piv_of(_player).position.y) < 1.4:
		_fail("vista prima persona: camera non all'altezza occhi (%.2f)" % piv_of(_player).position.y)
	# vista forzata dagli interni: al rilascio torna alla preferita (prima persona)
	_player.call("imposta_prima_persona", true)
	await _fisica(2)
	_player.call("imposta_prima_persona", false)
	await _fisica(2)
	if not bool(_player.get("prima_persona")):
		_fail("vista: dopo interno non torna alla prima persona scelta")
	# una vista forzata non deve sovrascrivere la preferenza terza persona
	GameState.set_camera_mode("third")
	await _fisica(3)
	_player.call("imposta_prima_persona", true)
	await _fisica(2)
	if not bool(_player.get("prima_persona")):
		_fail("vista: interno non forza la prima persona")
	_player.call("imposta_prima_persona", false)
	await _fisica(3)
	if bool(_player.get("prima_persona")) or spring.spring_length < 4.0:
		_fail("vista: dopo interno non torna alla terza persona")
	_ok("vista camera: scelta prima/terza persona, vista forzata interni e ritorno")


func _test_movimento_e_camera() -> void:
	# camminata
	_posa(Vector3(0.0, 0.1, 12.0), 0.0)
	await _fisica(10)
	var z0 := _player.global_position.z
	Input.action_press("move_forward")
	await _fisica(30)
	var vel_walk := Vector2(_player.velocity.x, _player.velocity.z).length()
	var dz_walk := z0 - _player.global_position.z
	Input.action_release("move_forward")
	if dz_walk < 0.8:
		_fail("camminata: spostamento insufficiente (%.2f m)" % dz_walk)
	if vel_walk < 2.8 or vel_walk > 4.4:
		_fail("camminata: velocita' inattesa (%.2f)" % vel_walk)
	_ok("camminata: %.2f m, velocita' %.2f m/s" % [dz_walk, vel_walk])

	# corsa
	_posa(Vector3(0.0, 0.1, 12.0), 0.0)
	await _fisica(8)
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await _fisica(30)
	var vel_run := Vector2(_player.velocity.x, _player.velocity.z).length()
	Input.action_release("sprint")
	Input.action_release("move_forward")
	if vel_run < vel_walk + 1.5:
		_fail("corsa: velocita' non superiore alla camminata (%.2f vs %.2f)" % [vel_run, vel_walk])
	_ok("corsa: velocita' %.2f m/s" % vel_run)

	# salto
	_posa(Vector3(0.0, 0.1, 12.0), 0.0)
	await _fisica(10)
	_player.call("richiedi_salto")
	await _fisica(4)
	var vy_iniziale := _player.velocity.y
	var max_y := _player.global_position.y
	for i in range(50):
		await get_tree().physics_frame
		max_y = maxf(max_y, _player.global_position.y)
	if vy_iniziale <= 0.5:
		_fail("salto: velocita' verticale non applicata (%.2f)" % vy_iniziale)
	if max_y < 0.45:
		_fail("salto: altezza insufficiente (%.2f)" % max_y)
	await _fisica(20)
	if not _player.is_on_floor():
		_fail("salto: il giocatore non e' tornato a terra")
	_ok("salto: vy=%.2f, quota max=%.2f" % [vy_iniziale, max_y])

	# accovacciamento
	if not bool(_player.call("imposta_abbassato", true)):
		_fail("accovacciamento: rifiutato su terreno libero")
	var cap := (_player.get_node("CollisionShape3D") as CollisionShape3D).shape as CapsuleShape3D
	if cap.height > 1.05:
		_fail("accovacciamento: capsula non abbassata (%.2f)" % cap.height)
	_player.call("imposta_abbassato", false)
	if cap.height < 1.5:
		_fail("accovacciamento: capsula non ripristinata (%.2f)" % cap.height)
	_ok("accovacciamento: capsula 0.96 -> 1.60")

	# gradino basso (step-up)
	_posa(Vector3(3.6, 0.1, 12.1), 0.0)
	await _fisica(10)
	Input.action_press("move_forward")
	var max_step := _player.global_position.y
	for i in range(38):
		await get_tree().physics_frame
		max_step = maxf(max_step, _player.global_position.y)
	Input.action_release("move_forward")
	if max_step < 0.20:
		_fail("gradino: il giocatore non supera l'ostacolo di 0.28 m (max y=%.2f)" % max_step)
	else:
		_ok("gradino 0.28 m superato: max y=%.2f" % max_step)

	# rampa
	_posa(Vector3(5.8, 0.1, 10.5), 0.0)
	await _fisica(10)
	Input.action_press("move_forward")
	var max_ramp := _player.global_position.y
	for i in range(46):
		await get_tree().physics_frame
		max_ramp = maxf(max_ramp, _player.global_position.y)
	Input.action_release("move_forward")
	if max_ramp < 0.55:
		_fail("rampa: salita non riuscita (max y=%.2f)" % max_ramp)
	_ok("rampa percorsa: max y=%.2f" % max_ramp)


func _test_personaggi_quest() -> void:
	var riggati := ["NPC_Capotribu", "NPC_Pastore", "NPC_Contadino", "NPC_Artigiana", "NPC_Pellegrino"]
	for nome in ["NPC_Capotribu", "NPC_Pastore", "NPC_Contadino", "NPC_Artigiana", "NPC_Pellegrino", "NPC_Arciere", "NPC_Tessitrice", "NPC_Sacerdotessa", "NPC_Suonatore", "NPC_DonnaOfferente"]:
		var npc := _pg.get_node_or_null(nome) as QuestNPC
		if npc == null:
			_fail("personaggio mancante: " + nome)
			continue
		if nome in riggati:
			var anim := npc.get("_anim") as AnimationPlayer
			if anim == null or not anim.has_animation("idle"):
				_fail("personaggio senza animazione idle: " + nome)
		var modello := npc.get("_model") as Node3D
		if modello == null or modello.find_children("*", "MeshInstance3D", true, false).is_empty():
			_fail("personaggio senza mesh: " + nome)
	var capo := _pg.get_node_or_null("NPC_Capotribu") as QuestNPC
	if capo == null:
		return
	_posa(Vector3(-2.4, 0.1, 7.4), PI)
	await _fisica(16)
	await _processa(12)
	if _player.get("_current") != capo:
		_fail("capotribu: area di interazione non rilevata (current=%s)" % str(_player.get("_current")))
	_player.call("_try_interact")
	await _processa(2)
	var popup := Ui.get("_popup") as PanelContainer
	if popup == null or not popup.visible:
		_fail("capotribu: dialogo non mostrato")
	var corpo_dialogo := Ui.get("_popup_body") as RichTextLabel
	if corpo_dialogo != null:
		var testo_iniziale := corpo_dialogo.text.to_lower()
		if testo_iniziale.contains("pietre") or testo_iniziale.contains("tronco") or testo_iniziale.contains("piastra"):
			_fail("capotribu: il dialogo iniziale svela in anticipo le soluzioni")
	var bottoni := Ui.get("_popup_buttons") as HBoxContainer
	var premuto := false
	if bottoni != null and bottoni.get_child_count() > 0:
		var b := bottoni.get_child(0) as Button
		if b != null and b.text.to_lower().contains("accetta"):
			b.emit_signal("pressed")
			premuto = true
	if not premuto:
		_fail("capotribu: pulsante Accetta missione mancante")
	await _processa(3)
	if not Quests.is_active("prova_capotribu") or not GameState.is_quest_active("prova_capotribu"):
		_fail("capotribu: missione non accettata")
	if popup != null and popup.visible:
		_fail("capotribu: dialogo non chiuso dopo l'accettazione")
	if bool(_player.get("frozen")):
		_fail("capotribu: player ancora congelato dopo il dialogo")
	# tracker HUD: un solo obiettivo corrente, nome missione, avanzamento
	var tracker := Ui.get("_quest_panel") as PanelContainer
	if tracker == null or not tracker.visible:
		_fail("tracker missione non visibile nell'HUD")
	else:
		var q_title := Ui.get("_quest_title") as Label
		var q_obj := Ui.get("_quest_objective") as Label
		var q_prog := Ui.get("_quest_progress") as Label
		if q_title == null or not q_title.text.contains("sorgente perduta"):
			_fail("tracker: nome missione errato")
		if q_obj == null or not q_obj.text.contains("equipaggiamento"):
			_fail("tracker: obiettivo corrente errato (%s)" % (q_obj.text if q_obj != null else "nullo"))
		if q_prog == null or not q_prog.text.contains("1/7"):
			_fail("tracker: indicatore avanzamento errato (%s)" % (q_prog.text if q_prog != null else "nullo"))
	# suggerimento facoltativo e progressivo: compare solo dopo l'attesa
	var q_hint := Ui.get("_quest_hint") as Label
	if q_hint == null or q_hint.visible:
		_fail("tracker: il suggerimento non deve comparire subito")
	else:
		Quests.set("_hint_timer", 50.0)
		Quests.call("_process", 0.01)
		await _processa(2)
		if not q_hint.visible or not q_hint.text.begins_with("Suggerimento:"):
			_fail("tracker: suggerimento progressivo non mostrato dopo attesa")
	if Quests.get_main_quest_state() != "ACCEPTED":
		_fail("stato missione dopo accettazione errato: " + Quests.get_main_quest_state())
	# dialogo con il pastore e accettazione della missione secondaria
	var pastore := _pg.get_node_or_null("NPC_Pastore") as QuestNPC
	if pastore != null:
		_posa(Vector3(-7.8, 0.1, 11.2), PI)
		await _fisica(16)
		await _processa(12)
		if _player.get("_current") != pastore:
			_fail("pastore: area di interazione non rilevata (current=%s)" % str(_player.get("_current")))
		_player.call("_try_interact")
		await _processa(2)
		if popup == null or not popup.visible:
			_fail("pastore: dialogo non mostrato")
		else:
			var bottoni_p := Ui.get("_popup_buttons") as HBoxContainer
			var accettata := false
			if bottoni_p != null and bottoni_p.get_child_count() > 0:
				var bp := bottoni_p.get_child(0) as Button
				if bp != null and bp.text.to_lower().contains("accetta"):
					bp.emit_signal("pressed")
					accettata = true
			if not accettata:
				_fail("pastore: pulsante accetta missione mancante")
			await _processa(3)
			if not Quests.is_active("pastore_recinto"):
				_fail("pastore: missione secondaria non accettata")
	# accetta le altre missioni secondarie (i dialoghi sono gia' testati con capo e pastore)
	for qid in ["contadino_raccolto", "artigiana_forno", "arciere_bersaglio", "tessitrice_fuso", "sacerdotessa_offerta"]:
		if not Quests.accept(qid):
			_fail("missione secondaria non accettata: " + qid)
	_ok("personaggi: 10 NPC, dialoghi e 7 missioni accettate (1 principale + 6 secondarie)")


func _test_quest_completata() -> void:
	if not GameState.is_quest_completed("prova_capotribu"):
		_fail("missione: non completata dopo il ritorno al Capotribu (attiva=%s)" % str(GameState.active_quests))
	if Quests.is_active("prova_capotribu"):
		_fail("missione: ancora attiva dopo il completamento")
	if Quests.get_main_quest_state() != "COMPLETED":
		_fail("missione: stato finale non COMPLETED (%s)" % Quests.get_main_quest_state())
	if GameState.xp < 1600:
		_fail("missione: ricompensa XP + capitolo + sorgente mancante (xp=%d)" % GameState.xp)
	if not ("content.acqua_nuragica" in GameState.discovered):
		_fail("missione: contenuto enciclopedico non sbloccato")
	if not ("capitolo_1" in GameState.chapters):
		_fail("missione: capitolo 1 non sbloccato")
	if not ("capitolo_1" in GameState.medals):
		_fail("missione: medaglia capitolo 1 non sbloccata")
	if not ("custode_sorgente" in GameState.medals):
		_fail("missione: distintivo Custode della sorgente non sbloccato")
	if Quests.get_progress("prova_capotribu", "consegna_vaso") < 1:
		_fail("missione: obiettivo consegna_vaso mancante")
	var capo := _pg.get_node_or_null("NPC_Capotribu") as QuestNPC
	if capo != null:
		_posa(Vector3(-2.4, 0.1, 7.4), PI)
		await _fisica(16)
		await _processa(12)
		_player.call("_try_interact")
		await _processa(2)
		var popup := Ui.get("_popup") as PanelContainer
		if popup == null or not popup.visible:
			_fail("capotribu: dialogo finale non mostrato")
		Ui.close_popup()
		await _processa(2)
	if GameState.is_quest_completed("prova_capotribu"):
		_ok("missione 'Il mistero della sorgente perduta' completata: ritorno, dialogo finale, +500 XP, capitolo 1, distintivo Custode della sorgente")


func _test_attivita_6b() -> void:
	# --- Martello: ripara la staccionata rotta ---
	var staccionata := _pg.get_node_or_null("StaccionataRotta") as RepairableComponent
	if staccionata == null:
		_fail("6B: staccionata rotta mancante")
	else:
		_player.call("equip_tool", "martello")
		_posa(Vector3(7.6, 0.1, 8.8), 0.0)
		await _fisica(16)
		await _processa(12)
		for i in range(3):
			_player.call("usa_strumento")
			await _processa(2)
		if not staccionata.repaired:
			_fail("martello: la staccionata non e' stata riparata")
		else:
			_ok("martello: staccionata riparata in 3 colpi")
	# --- Animale: avvicinati alla pecora (missione pastore) ---
	_posa(Vector3(8.4, 0.1, 7.2), 0.0)
	await _fisica(50)
	await _processa(6)
	if not GameState.is_quest_completed("pastore_recinto"):
		_fail("missione pastore: non completata dopo staccionata + pecora (attiva=%s)" % str(GameState.active_quests))
	else:
		_ok("missione pastore completata: staccionata + pecora (+250 XP)")

	# --- Ascia: taglia la legna dal ceppo (missione artigiana) ---
	_player.call("equip_tool", "ascia")
	_posa(Vector3(-4.2, 0.1, 11.3), 0.0)
	await _fisica(16)
	await _processa(12)
	for i in range(3):
		_player.call("usa_strumento")
		await _processa(2)
	if GameState.get_resource("legna") < 3:
		_fail("ascia: legna insufficiente (%d)" % GameState.get_resource("legna"))
	if not GameState.is_quest_completed("artigiana_forno"):
		_fail("missione artigiana: non completata dopo 3 legna")
	else:
		_ok("ascia: 3 legna raccolte, missione artigiana completata (+250 XP)")

	# --- Cesta: raccoglie il grano dal covone (missione contadino) ---
	_player.call("equip_tool", "cesta")
	_posa(Vector3(8.2, 0.1, 11.6), 0.0)
	await _fisica(16)
	await _processa(12)
	for i in range(2):
		_player.call("usa_strumento")
		await _processa(2)
	if GameState.get_resource("grano") < 2:
		_fail("cesta: grano insufficiente (%d)" % GameState.get_resource("grano"))
	if not GameState.is_quest_completed("contadino_raccolto"):
		_fail("missione contadino: non completata dopo 2 grano")
	else:
		_ok("cesta: 2 grano raccolti, missione contadino completata (+250 XP)")

	# --- Arco: secondo colpo al bersaglio (missione arciere) ---
	_player.call("equip_tool", "arco")
	_posa(Vector3(4.5, 0.1, 12.2), PI)
	await _fisica(12)
	_player.call("usa_strumento")
	await _processa(3)
	if not GameState.is_quest_completed("arciere_bersaglio"):
		_fail("missione arciere: non completata dopo il secondo colpo")
	else:
		_ok("arco: secondo colpo a segno, missione arciere completata (+250 XP)")

	# --- Fuso e ciotola/bronzetto: missioni tessitrice e sacerdotessa ---
	var fuso := _pg.get_node_or_null("FusoLana/Osservabile") as InspectableComponent
	if fuso != null:
		fuso.interact()
		await _processa(2)
		Ui.close_popup()
		await _processa(2)
	if not GameState.is_quest_completed("tessitrice_fuso"):
		_fail("missione tessitrice: non completata dopo il fuso")
	var bronzetto := _pg.get_node_or_null("Bronzetto/Osservabile") as InspectableComponent
	if bronzetto != null:
		bronzetto.interact()
		await _processa(2)
		Ui.close_popup()
		await _processa(2)
	if not GameState.is_quest_completed("sacerdotessa_offerta"):
		_fail("missione sacerdotessa: non completata dopo ciotola+bronzetto")
	if GameState.is_quest_completed("tessitrice_fuso") and GameState.is_quest_completed("sacerdotessa_offerta"):
		_ok("missioni tessitrice e sacerdotessa completate (+250 XP ciascuna)")

	# --- Tavola: posa il ponte sul torrente e attraversa ---
	var slot := _pg.get_node_or_null("SlotTavola") as PlankBridgeSlot
	if slot == null:
		_fail("tavola: slot del ponte mancante")
	else:
		_player.call("equip_tool", "tavola")
		_posa(Vector3(4.8, 0.1, 0.9), 0.0)
		await _fisica(16)
		await _processa(8)
		_player.call("usa_strumento")
		await _fisica(6)
		if not slot.is_placed():
			_fail("tavola: ponte non posizionato")
		else:
			_posa(Vector3(4.8, 0.1, 0.8), 0.0)
			await _fisica(8)
			Input.action_press("move_forward")
			await _fisica(72)
			Input.action_release("move_forward")
			await _fisica(4)
			if _player.global_position.z > -2.4 or _player.global_position.y < -0.2:
				_fail("tavola: attraversamento del ponte non riuscito (pos=%s)" % str(_player.global_position))
			else:
				_ok("tavola: ponte posizionato e attraversato a x=4.8 z=%.1f" % _player.global_position.z)

	# --- Sacca: apre l'inventario ---
	_player.call("equip_tool", "sacca")
	await _processa(2)
	_player.call("usa_strumento")
	await _processa(3)
	var inv := Ui.get("_panel_inventory") as PanelContainer
	if inv == null or not inv.visible:
		_fail("sacca: l'uso non apre l'inventario")
	else:
		Ui.close_inventory()
		await _processa(3)
		if inv.visible or bool(_player.get("frozen")):
			_fail("sacca: inventario non chiuso correttamente")
		else:
			_ok("sacca: apre e chiude l'inventario")

	# --- Verifiche globali 6B: missioni, enciclopedia, medaglie ---
	var attesi_secondari := ["pastore_recinto", "contadino_raccolto", "artigiana_forno", "arciere_bersaglio", "tessitrice_fuso", "sacerdotessa_offerta"]
	for qid in attesi_secondari:
		if not GameState.is_quest_completed(qid):
			_fail("6B: missione secondaria non completata: " + qid)
	if not GameState.is_content_unlocked("content.acqua_nuragica"):
		_fail("6B: enciclopedia non sbloccata dopo la scoperta")
	Ui.open_encyclopedia()
	await _processa(2)
	var elenco := Ui.get("_enc_list") as VBoxContainer
	if elenco == null or elenco.get_child_count() < 4:
		_fail("6B: elenco enciclopedia incompleto")
	else:
		var trovata := false
		for c in elenco.get_children():
			if c is Button and (c as Button).text.contains("acqua"):
				if (c as Button).disabled:
					_fail("6B: scheda acqua ancora bloccata in enciclopedia")
				else:
					trovata = true
		if not trovata:
			_fail("6B: scheda acqua non trovata in enciclopedia")
	Ui.close_encyclopedia()
	await _processa(2)
	for medaglia in ["primo_enigma", "arciere", "esploratore", "aiutante_villaggio", "capitolo_1", "custode_sorgente"]:
		if not (medaglia in GameState.medals):
			_fail("6B: medaglia mancante: " + medaglia)
	_ok("6B: enciclopedia progressiva, medaglie %d/%d, capitoli %d" % [GameState.medals.size(), MedalCatalog.total(), GameState.chapters.size()])


func _test_torcia_grotta_stele() -> void:
	# raccolta torcia
	var torcia := _pg.get_node_or_null("Torcia")
	if torcia == null:
		return
	_posa(Vector3(1.8, 0.1, 9.4), PI)
	await _fisica(10)
	if _player.get("_current") != torcia:
		_fail("torcia: area di interazione non rilevata (current=%s)" % str(_player.get("_current")))
	_player.call("_try_interact")
	await _processa(2)
	if not GameState.has_tool("torcia"):
		_fail("torcia: strumento non aggiunto all'inventario")
	if str(_player.get("equipped_tool")) != "torcia":
		_fail("torcia: strumento non equipaggiato")
	_player.call("set_torch_active", true)
	if not bool(_player.call("is_torch_lit")):
		_fail("torcia: attivazione fallita")
	var luce_t := _player.get("_torch_light") as OmniLight3D
	if luce_t == null or not luce_t.visible:
		_fail("torcia: luce non visibile")
	_ok("torcia raccolta, equipaggiata e accesa")

	# ingresso nella grotta attraversabile
	_posa(Vector3(-4.6, 0.1, -6.2), PI * 0.5)
	await _fisica(8)
	Input.action_press("move_forward")
	await _fisica(42)
	Input.action_release("move_forward")
	await _fisica(4)
	if not bool(_pg.call("is_inside_interior", _player.global_position)):
		_fail("grotta: ingresso non attraversabile (pos=%s)" % str(_player.global_position))
	_ok("grotta attraversata: pos=%s" % str(_player.global_position.snapped(Vector3(0.01, 0.01, 0.01))))

	# stele osservabile -> scheda + scoperta
	var stele := _pg.get_node_or_null("Grotta/Stele")
	_posa(Vector3(-9.1, 0.1, -6.5), PI * 0.5)
	await _fisica(16)
	await _processa(12)
	if _player.get("_current") != stele:
		_fail("stele: area di interazione non rilevata (current=%s)" % str(_player.get("_current")))
	var xp_prima: int = GameState.xp
	_player.call("_try_interact")
	await _processa(2)
	var popup := Ui.get("_popup") as PanelContainer
	if popup == null or not popup.visible:
		_fail("stele: scheda informativa non mostrata")
	if not GameState.has_heard("pg.stele"):
		_fail("stele: scoperta non registrata")
	if Quests.get_progress("prova_capotribu", "osserva_stele") < 1:
		_fail("stele: obiettivo facoltativo non registrato")
	if not ("content.acqua_nuragica" in GameState.discovered):
		_fail("stele: contenuto enciclopedico non sbloccato")
	if GameState.xp < xp_prima + 50:
		_fail("stele: XP di scoperta non assegnati")
	Ui.close_popup()
	await _processa(2)
	if GameState.has_heard("pg.stele"):
		_ok("stele osservata: scheda, enciclopedia e +50 XP")

	# braciere: serve torcia accesa
	var braciere := _pg.get_node_or_null("Grotta/Braciere") as FlammableComponent
	_posa(Vector3(-8.3, 0.1, -5.3), PI * 0.5)
	await _fisica(16)
	await _processa(12)
	if braciere == null:
		_fail("braciere mancante")
		return
	if _player.get("_current") != braciere:
		_fail("braciere: area di interazione non rilevata (current=%s)" % str(_player.get("_current")))
	_player.call("set_torch_active", false)
	_player.call("_try_interact")
	if braciere.lit:
		_fail("braciere: si e' acceso senza torcia")
	_player.call("set_torch_active", true)
	await _fisica(2)
	_player.call("_try_interact")
	if not braciere.lit:
		_fail("braciere: non si e' acceso con la torcia")
	else:
		var luce_b := braciere.get("_luce") as OmniLight3D
		if luce_b == null or not luce_b.visible:
			_fail("braciere: luce non visibile dopo l'accensione")
		if float(braciere.get("_rampa_luce")) < 0.0 or float(braciere.get("_rampa_luce")) > 1.0:
			_fail("braciere: rampa luce fuori intervallo")
		if Quests.get_progress("prova_capotribu", "accendi_braciere") < 1:
			_fail("braciere: evento missione non registrato")
	_ok("braciere: rifiutato senza torcia, acceso con torcia e luce graduale")

	# vaso: si riempie al torrente e spegne il braciere
	var vaso_nodo := _pg.get_node_or_null("Strumento_vaso")
	if vaso_nodo != null:
		vaso_nodo.call("interact")
		await _processa(2)
		if not GameState.has_tool("vaso") or str(_player.get("equipped_tool")) != "vaso":
			_fail("vaso: raccolta/equipaggiamento fallito")
		_posa(Vector3(4.0, 0.1, 0.9), 0.0)
		await _fisica(12)
		_player.call("usa_strumento")
		if not bool(_player.get("vaso_pieno")):
			_fail("vaso: non si riempie vicino al torrente")
		if bool(_player.get("vaso_da_sorgente")) or GameState.vase_from_spring:
			_fail("vaso: l'acqua del torrente non deve risultare della sorgente")
		if Quests.get_progress("prova_capotribu", "riempi_vaso") > 0:
			_fail("vaso: il riempimento al torrente non deve completare l'obiettivo sorgente")
		_posa(Vector3(-8.3, 0.1, -5.3), PI * 0.5)
		await _fisica(14)
		_player.call("usa_strumento")
		if bool(_player.get("vaso_pieno")):
			_fail("vaso: acqua non versata sul braciere")
		if GameState.vase_state != "EMPTY":
			_fail("vaso: stato non EMPTY dopo aver versato l'acqua")
		if braciere != null and braciere.lit:
			_fail("vaso: il fuoco non si e' spento con l'acqua")
		elif braciere != null:
			_ok("vaso: riempito al torrente, NON da sorgente, e usato per spegnere il braciere")
		if Quests.get_progress("prova_capotribu", "prendi_torcia") < 1 or Quests.get_progress("prova_capotribu", "prendi_vaso") < 1:
			_fail("equipaggiamento: obiettivi torcia/vaso non registrati")
		var st_eq := Quests.get_main_quest_state()
		if st_eq != "BRAZIER_LIT" and st_eq != "PUZZLE_SOLVED" and st_eq != "SPRING_DISCOVERED":
			_fail("equipaggiamento: stato missione dopo torcia+vaso errato (%s)" % st_eq)
	else:
		_fail("vaso: ToolComponent mancante nel Playground")

	# inventario: raccolta di tutti i 9 strumenti, griglia con icone, equipaggiamento
	for id_v in ToolCatalog.ids():
		var id := str(id_v)
		var nodo_str := _pg.get_node_or_null("Strumento_" + id)
		if nodo_str != null:
			nodo_str.call("interact")
	await _processa(3)
	for id_v in ToolCatalog.ids():
		var id := str(id_v)
		if not GameState.has_tool(id):
			_fail("inventario: strumento non raccolto " + id)
	Ui.open_inventory()
	await _processa(2)
	var panel_inv := Ui.get("_panel_inventory") as PanelContainer
	if panel_inv == null or not panel_inv.visible:
		_fail("inventario: pannello non visibile")
	if not bool(_player.get("frozen")):
		_fail("inventario: il player non e' congelato col pannello aperto")
	var griglia := Ui.get("_inventory_grid") as GridContainer
	if griglia == null or griglia.get_child_count() != ToolCatalog.ids().size():
		_fail("inventario: griglia strumenti incompleta (%s)" % str(griglia.get_child_count() if griglia != null else -1))
	Ui.call("_equip_from_inventory", "vaso")
	await _processa(3)
	if str(_player.get("equipped_tool")) != "vaso":
		_fail("inventario: selezione strumento non equipaggiata")
	if panel_inv != null and panel_inv.visible:
		_fail("inventario: la schermata non si chiude automaticamente alla selezione")
	if bool(_player.get("frozen")):
		_fail("inventario: player ancora congelato dopo la chiusura")
	_ok("inventario: 9 strumenti con icone/modelli, equipaggiamento e chiusura automatica alla selezione")

	# arco: colpisce il bersaglio
	var bersaglio := _pg.get_node_or_null("Bersaglio") as TargetComponent
	if bersaglio == null:
		_fail("arco: bersaglio mancante")
	else:
		_player.call("equip_tool", "arco")
		_posa(Vector3(4.5, 0.1, 12.2), PI)
		await _fisica(10)
		var xp_arco: int = GameState.xp
		_player.call("usa_strumento")
		await _processa(2)
		if bersaglio.get_hit_count() < 1:
			_fail("arco: il bersaglio non e' stato colpito")
		elif GameState.xp < xp_arco + 100:
			_fail("arco: XP del bersaglio non assegnati")
		else:
			_ok("arco: bersaglio colpito (+100 XP)")

	# oggetto di scena osservabile (ciotola di offerta)
	var ciotola := _pg.get_node_or_null("CiotolaOfferta/Osservabile") as InspectableComponent
	if ciotola == null:
		_fail("oggetti extra: ciotola osservabile mancante")
	else:
		var xp_ciotola: int = GameState.xp
		ciotola.interact()
		await _processa(2)
		if not bool(Ui.get("_popup").visible):
			_fail("oggetti extra: scheda ciotola non mostrata")
		if not GameState.has_heard("pg.ciotola"):
			_fail("oggetti extra: scoperta ciotola non registrata")
		if GameState.xp < xp_ciotola + 50:
			_fail("oggetti extra: XP ciotola non assegnati")
		Ui.close_popup()
		await _processa(2)
		if GameState.has_heard("pg.ciotola"):
			_ok("oggetti extra: ciotola osservabile con scheda e +50 XP")


func _test_trasporto_enigma_obiettivo() -> void:
	var pietra := _pg.call("get_pietra") as InteractiveProp
	var piastra := _pg.get_node("Pressione") as PressurePlate
	var cancello := _pg.get_node("Cancello") as DoorController
	var enigma := _pg.get_node("Enigma") as PuzzleManager
	if pietra == null or piastra == null or cancello == null or enigma == null:
		_fail("componenti enigma/trasporto mancanti")
		return

	# raccolta pietra con E (target dell'InteractionArea)
	_posa(Vector3(2.4, 0.1, -3.95), 0.0)
	await _fisica(12)
	var pi := pietra.get_prop_interactable()
	if pi == null or _player.get("_current") != pi:
		_fail("pietra: target di interazione non rilevato (current=%s)" % str(_player.get("_current")))
	_player.call("_try_interact")
	await _processa(2)
	if _player.get("carried_prop") != pietra or not pietra.is_carried():
		_fail("pietra: raccolta/trasporto non riuscito")
	_ok("pietra raccolta e trasportata")

	# lascia la pietra sulla piastra a pressione
	_posa(Vector3(2.2, 0.1, -6.14), 0.0)
	await _fisica(16)
	_player.call("lascia_oggetto")
	await _fisica(90)
	if _player.get("carried_prop") != null or pietra.is_carried():
		_fail("pietra: non rilasciata")
	if not piastra.active:
		_fail("piastra: non attivata dalla pietra (peso=%.1f)" % piastra.total_weight)
	if not enigma.solved:
		_fail("enigma: non risolto dalla piastra")
	await _fisica(80)
	if not cancello.is_open() or not cancello.is_fully_open():
		_fail("cancello: non aperto dopo la soluzione (progress=%.2f)" % cancello.get_progress())
	if not GameState.is_puzzle_solved("playground_pressione"):
		_fail("enigma: stato non salvato in GameState")
	if GameState.xp < 200:
		_fail("enigma: XP non assegnati (xp=%d)" % GameState.xp)
	if Quests.get_main_quest_state() != "PUZZLE_SOLVED":
		_fail("enigma: stato missione atteso PUZZLE_SOLVED, trovato " + Quests.get_main_quest_state())
	if not bool(_pg.call("is_scorciatoia_aperta")):
		_fail("scorciatoia: non aperta dopo la soluzione dell'enigma")
	else:
		var ponte_sc := _pg.call("get_scorciatoia") as StaticBody3D
		if ponte_sc == null or not ponte_sc.visible or ponte_sc.collision_layer != 1:
			_fail("scorciatoia: ponte non visibile/calpestabile")
	_ok("piastra -> enigma risolto -> cancello aperto (+200 XP) e scorciatoia aperta")

	# reset e nuova valutazione
	enigma.reset_puzzle()
	if enigma.solved or cancello.is_fully_open():
		_fail("enigma: reset non applicato")
	await _fisica(12)
	await _processa(5)
	if not enigma.solved:
		_fail("enigma: dopo il reset la piastra premuta non riapre il cancello")
	await _fisica(80)
	if not cancello.is_open():
		_fail("cancello: non riaperto dopo reset/valutazione")
	_ok("enigma: reset e ri-soluzione verificati")

	# attraversa il cancello aperto fino alla sorgente
	var stinger_prima := AudioManager.music.get_stinger_count()
	_posa(Vector3(0.0, 0.1, -8.0), 0.0)
	await _fisica(10)
	Input.action_press("move_forward")
	await _fisica(95)
	Input.action_release("move_forward")
	await _fisica(4)
	if _player.global_position.z > -10.5:
		_fail("cancello: passaggio bloccato (z=%.2f)" % _player.global_position.z)
	if not bool(_pg.get("goal_reached")):
		_fail("sorgente: scoperta non registrata dopo il cancello (pos=%s)" % str(_player.global_position))
	if Quests.get_progress("prova_capotribu", "scopri_sorgente") < 1:
		_fail("sorgente: obiettivo scopri_sorgente non completato")
	if Quests.get_main_quest_state() != "SPRING_DISCOVERED":
		_fail("sorgente: stato missione errato (%s)" % Quests.get_main_quest_state())
	if not ("content.acqua_nuragica" in GameState.discovered):
		_fail("sorgente: contenuto enciclopedico non sbloccato")
	if GameState.xp < 300:
		_fail("sorgente: XP di scoperta non assegnati (xp=%d)" % GameState.xp)
	if AudioManager.music.get_stinger_count() <= stinger_prima:
		_fail("sorgente: musica di scoperta non attivata")
	var reward_banner := Ui.get("_reward_banner") as PanelContainer
	if reward_banner == null or not reward_banner.visible:
		_fail("sorgente: notifica temporanea ricompensa non mostrata")
	_ok("cancello attraversato: sorgente scoperta (+100 XP, musica, scheda enciclopedica)")

	# riempi il vaso alla sorgente (stato FULL da sorgente)
	_player.call("equip_tool", "vaso")
	_posa(Vector3(0.0, 0.1, -11.2), 0.0)
	await _fisica(14)
	_player.call("usa_strumento")
	await _processa(2)
	if not bool(_player.get("vaso_pieno")) or not bool(_player.get("vaso_da_sorgente")):
		_fail("sorgente: il vaso non si e' riempito con l'acqua della sorgente")
	if GameState.vase_state != "FULL" or not GameState.vase_from_spring:
		_fail("sorgente: stato vaso non FULL/da sorgente (%s, %s)" % [GameState.vase_state, str(GameState.vase_from_spring)])
	if Quests.get_progress("prova_capotribu", "riempi_vaso") < 1:
		_fail("sorgente: obiettivo riempi_vaso non registrato")
	if Quests.get_main_quest_state() != "WATER_COLLECTED":
		_fail("sorgente: stato missione atteso WATER_COLLECTED, trovato " + Quests.get_main_quest_state())
	if not Quests.can_deliver_main():
		_fail("sorgente: consegna non disponibile dopo il riempimento")
	_ok("vaso riempito alla sorgente: stato FULL, obiettivo riempi_vaso, WATER_COLLECTED")


func _test_ritorno_consegna() -> void:
	# La scorciatoia a est deve essere calpestabile dal nord al sud (ritorno senza ostacoli)
	_posa(Vector3(8.0, 0.1, -2.9), PI)
	await _fisica(8)
	Input.action_press("move_forward")
	await _fisica(80)
	Input.action_release("move_forward")
	await _fisica(4)
	if _player.global_position.z < 0.6 or _player.global_position.y < -0.3:
		_fail("scorciatoia: attraversamento del ponte a est non riuscito (pos=%s)" % str(_player.global_position))
	else:
		_ok("scorciatoia: ponte a est attraversato verso il villaggio (z=%.1f)" % _player.global_position.z)

	# Consegna del vaso pieno al Capotribu
	var capo := _pg.get_node_or_null("NPC_Capotribu") as QuestNPC
	if capo == null:
		_fail("consegna: Capotribu mancante")
		return
	_player.call("equip_tool", "torcia")
	_posa(Vector3(-2.4, 0.1, 7.4), PI)
	await _fisica(16)
	await _processa(12)
	if _player.get("_current") != capo:
		_fail("consegna: area di interazione Capotribu non rilevata")
	_player.call("_try_interact")
	await _processa(2)
	var popup := Ui.get("_popup") as PanelContainer
	if popup == null or not popup.visible:
		_fail("consegna: dialogo di consegna non mostrato")
		Ui.close_popup()
		await _processa(2)
		return
	var bottoni := Ui.get("_popup_buttons") as HBoxContainer
	var consegnato := false
	if bottoni != null:
		for b in bottoni.get_children():
			if b is Button and (b as Button).text.to_lower().contains("consegna"):
				(b as Button).emit_signal("pressed")
				consegnato = true
				break
	if not consegnato:
		_fail("consegna: pulsante 'Consegna il vaso' mancante")
		Ui.close_popup()
		await _processa(2)
		return
	await _processa(4)
	if not GameState.is_quest_completed("prova_capotribu"):
		_fail("consegna: missione non completata dopo la consegna (stato=%s)" % Quests.get_main_quest_state())
	if Quests.get_main_quest_state() != "COMPLETED":
		_fail("consegna: stato finale non COMPLETED")
	if Quests.get_progress("prova_capotribu", "consegna_vaso") < 1:
		_fail("consegna: obiettivo consegna_vaso non registrato")
	if not ("custode_sorgente" in GameState.medals):
		_fail("consegna: distintivo Custode della sorgente non sbloccato")
	if bool(_player.get("vaso_pieno")):
		_fail("consegna: il vaso dovrebbe essere vuoto dopo la consegna")
	if popup != null and popup.visible:
		_fail("consegna: dialogo non chiuso dopo la consegna")
	_ok("ritorno al villaggio e consegna del vaso al Capotribu: COMPLETED + distintivo Custode della sorgente")


func _test_percorsi_torrente() -> void:
	# percorso 1: pietre di passaggio (senza ponte)
	_posa(Vector3(-4.5, 0.1, 1.0), 0.0)
	await _fisica(10)
	Input.action_press("move_forward")
	await _fisica(72)
	Input.action_release("move_forward")
	await _fisica(4)
	if _player.global_position.z > -2.4:
		_fail("pietre: attraversamento non riuscito (pos=%s)" % str(_player.global_position))
	if str(_player.call("get_checkpoint_id")) != "playground_sponda_nord":
		_fail("checkpoint sponda nord non attivato (%s)" % str(_player.call("get_checkpoint_id")))
	_ok("percorso alternativo 1 (pietre): sponda nord raggiunta a x=%.1f z=%.1f" % [_player.global_position.x, _player.global_position.z])

	# percorso 2: spingi il tronco nel torrente, diventa ponte e attraversa
	var tronco := _pg.call("get_tronco") as InteractiveProp
	var socket := _pg.call("get_socket") as ObjectSocket
	if tronco == null or socket == null:
		_fail("tronco/socket mancanti")
		return
	_posa(Vector3(0.0, 0.1, 4.6), 0.0)
	await _fisica(14)
	var ti := tronco.get_prop_interactable()
	if ti == null or _player.get("_current") != ti:
		_fail("tronco: target di interazione non rilevato (current=%s)" % str(_player.get("_current")))
	_player.call("_try_interact")
	await _fisica(3)
	if _player.get("grabbed_prop") != tronco:
		_fail("tronco: presa per spinta/trascinamento non riuscita")
	Input.action_press("move_forward")
	for i in range(200):
		await get_tree().physics_frame
		if socket.has_object():
			break
	Input.action_release("move_forward")
	await _fisica(6)
	if not socket.has_object():
		_fail("ponte di tronco: il tronco non si e' agganciato nel torrente (pos=%s)" % str(tronco.global_position))
	else:
		if not tronco.is_locked():
			_fail("ponte di tronco: oggetto non bloccato nel socket")
		if tronco.global_position.distance_to(Vector3(0.0, 0.02, -1.0)) > 0.25:
			_fail("ponte di tronco: posizione errata %s" % str(tronco.global_position))
		if _player.get("grabbed_prop") != null:
			_fail("ponte di tronco: presa non rilasciata dopo l'aggancio")
	_ok("tronco spinto/trascinato e agganciato come ponte in %s" % str(tronco.global_position.snapped(Vector3(0.01, 0.01, 0.01))))

	# attraversa il ponte di tronco
	_posa(Vector3(0.0, 0.1, 0.9), 0.0)
	await _fisica(8)
	Input.action_press("move_forward")
	await _fisica(78)
	Input.action_release("move_forward")
	await _fisica(4)
	if _player.global_position.z > -2.5 or _player.global_position.y < -0.2:
		_fail("ponte di tronco: attraversamento non riuscito (pos=%s)" % str(_player.global_position))
	_ok("percorso alternativo 2 (ponte di tronco): sponda nord raggiunta a z=%.1f" % _player.global_position.z)


func _test_caduta_checkpoint() -> void:
	var pos_inizio := _player.get("_start_position") as Vector3
	var attive_prima := GameState.active_quests.duplicate()
	# caduta voluta nel torrente lontano dalle pietre
	_posa(Vector3(-8.0, -0.95, -1.0), 0.0)
	await _fisica(18)
	if _player.global_position.y < -0.2:
		_fail("caduta: il recupero al punto di partenza non e' scattato (pos=%s)" % str(_player.global_position))
	if _player.global_position.distance_to(pos_inizio) > 4.0:
		_fail("caduta: il giocatore non e' tornato al punto di partenza (pos=%s, inizio=%s)" % [str(_player.global_position), str(pos_inizio)])
	if str(GameState.active_quests) != str(attive_prima):
		_fail("caduta: la missione in corso non deve essere azzerata")
	_ok("caduta nel torrente: ritorno al punto di partenza senza azzerare la missione (pos=%s)" % str(_player.global_position.snapped(Vector3(0.01, 0.01, 0.01))))


func _finisci() -> void:
	if _fails.is_empty():
		print("TEST_PLAYGROUND_OK")
		get_tree().quit(0)
	else:
		for f in _fails:
			print("TEST_FAIL: ", f)
		print("TEST_PLAYGROUND_FAIL (%d)" % _fails.size())
		get_tree().quit(1)
