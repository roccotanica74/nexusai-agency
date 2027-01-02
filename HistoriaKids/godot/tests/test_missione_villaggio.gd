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
	GameState.percorso_strict = false
	# Questo test verifica anche il ritorno alla vista preferita dopo gli
	# interni: imposta esplicitamente la terza persona (il default di gioco e'
	# la prima persona, coperta dai test GUT e da test_visita).
	GameState.set_camera_mode("third")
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
	await _test_camminata_e_mano()
	await _test_animali_montagna()
	await _test_fauna_villaggio()
	await _test_fonti_nuragiche()
	await _test_focolari_esterni()
	await _test_salto_doppio()
	await _test_casa_pastore_vita()
	await _test_casa_pastore_pecore()
	await _test_casa_pastore_fiume()
	await _test_casa_notte()
	await _test_casa_pastore_interno()
	await _test_trasparenza_uscite()
	await _test_nuraghe_visitabile()
	await _test_nuraghe_monotorre_cloni()
	await _test_nuraghe_complessi()
	await _test_ponte_rotto()
	await _test_percorso_missione()
	await _test_cinghiale_domus()
	await _test_pozzo_muri_esterni()
	await _test_pozzo_notte_luna()
	await _test_fuochi_torri_nuraghes()
	await _test_energia_riposo_e_zero()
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
	if bool(capo.get("_seduto")):
		_fail("il Capotribu deve stare in piedi davanti al fuoco, non seduto")
	if _capanna.get_node_or_null("SedutaCapotribu") != null:
		_fail("la vecchia seduta del Capotribu non deve piu' esserci")
	var anim := capo.get("_anim") as AnimationPlayer
	if anim == null or not anim.has_animation("idle") or not anim.has_animation("talk"):
		_fail("animazioni idle/talk mancanti sul Capotribu")
	var fumo_cap := _capanna.get_node_or_null("FumoCapanna") as CPUParticles3D
	if fumo_cap == null:
		_fail("fumo dal tetto della capanna mancante")
	elif fumo_cap.amount < 80 or fumo_cap.lifetime < 8.0 or fumo_cap.scale_amount_max < 2.0:
		_fail("fumo della capanna poco visibile da lontano (amount=%d lifetime=%.1f scala=%.1f)" % [fumo_cap.amount, fumo_cap.lifetime, fumo_cap.scale_amount_max])
	for id in ["torcia", "vaso"]:
		if _capanna.get_node_or_null("OggettoCapanna_" + id) == null:
			_fail("oggetto capanna mancante: " + id)
	for id_no in ["tavola", "corda"]:
		if _capanna.get_node_or_null("OggettoCapanna_" + id_no) != null:
			_fail("nella capanna del Capotribu non deve esserci: " + id_no)
	# nella camera del nuraghe monotorre ci sono tavola e pagnotta
	var nur_int := _world.get_node_or_null("Nuraghe/NuragheInterno") as Node3D
	if nur_int != null:
		for coppia in [["OggettoNuraghe_tavola", "tavola"], ["OggettoNuraghe_pagnotta", "pagnotta"]]:
			var cp: Array = coppia
			var og := nur_int.get_node_or_null(String(cp[0])) as ToolComponent
			if og == null or og.tool_id != String(cp[1]):
				_fail("nuraghe monotorre: oggetto mancante nella camera: " + String(cp[1]))
	else:
		_fail("nuraghe monotorre: NuragheInterno mancante per il controllo oggetti camera")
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
	# fuoco domus: spento di giorno, acceso di notte (all'avvio c'e' l'alba di 4 s)
	var ciclo := _world.get_node_or_null("CicloGiornoNotte")
	if ciclo != null:
		ciclo.call("imposta_tempo", 10.0)
		await _processa(4)
	if fuoco == null or not (fuoco is FaloNuragico):
		_fail("fuoco accanto alla domus mancante o non e' un FaloNuragico")
	elif bool(fuoco.get("_acceso")):
		_fail("il fuoco accanto alla domus deve essere spento di giorno")
	if accensione == null or not accensione.is_in_group("fonti_fuoco"):
		_fail("punto per accendere la torcia accanto alla domus mancante")
	if domus_fate != null and fuoco != null:
		var df := Vector2(domus_fate.global_position.x - fuoco.global_position.x, domus_fate.global_position.z - fuoco.global_position.z).length()
		if df > 8.0:
			_fail("fuoco troppo lontano dalla seconda domus: %.2f m" % df)
	if ciclo == null:
		_fail("CicloGiornoNotte mancante")
	elif fuoco != null:
		ciclo.call("imposta_tempo", 440.0)
		await _processa(4)
		if not bool(fuoco.get("_acceso")):
			_fail("il fuoco accanto alla domus non si accende di notte")
		ciclo.call("imposta_tempo", 10.0)
		await _processa(4)
		if bool(fuoco.get("_acceso")):
			_fail("il fuoco accanto alla domus non si spegne di giorno")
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
	# fuoco sempre acceso vicino al Pozzo di Santa Cristina
	var fuoco_pozzo := _missione.call("get_fuoco_pozzo") as Node3D
	if fuoco_pozzo == null or not (fuoco_pozzo is FaloNuragico):
		_fail("fuoco sempre acceso vicino al Pozzo mancante")
	else:
		if not bool(fuoco_pozzo.get("_acceso")):
			_fail("il fuoco vicino al Pozzo non e' sempre acceso")
		if fuoco_pozzo.global_position.distance_to(pozzo.global_position) > 15.0:
			_fail("fuoco del Pozzo troppo lontano dal pozzo")
		if ciclo != null:
			ciclo.call("imposta_tempo", 10.0)
			await _processa(4)
			if not bool(fuoco_pozzo.get("_acceso")):
				_fail("il fuoco del Pozzo deve restare acceso anche di giorno")
	# il vaso nuragico non e' piu' nella camera della seconda domus: si prende in capanna
	if _missione.call("get_vaso_camera") != null or domus_interno.get_node_or_null("VasoCameraSecondaDomus") != null:
		_fail("il vaso nuragico non deve piu' essere nella camera della seconda domus (ora e' nella capanna)")
	# bastone vicino alla prima domus
	var bastone := _missione.call("get_bastone") as ToolComponent
	var domus_inizio: Node3D = (monte.get_node_or_null("Domus_inizio") as Node3D) if monte != null else null
	if bastone == null or bastone.tool_id != "bastone":
		_fail("bastone raccoglibile vicino alla prima domus mancante")
	elif domus_inizio != null:
		var db := Vector2(domus_inizio.global_position.x - bastone.global_position.x, domus_inizio.global_position.z - bastone.global_position.z).length()
		if db > 9.0:
			_fail("bastone troppo lontano dalla prima domus: %.2f m" % db)
	# animali indipendenti lungo il cammino della montagna: 5 cinghiali, 2 mufloni, 2 cervi
	var conta_animali := {"cinghiale": 0, "muflone": 0, "cervo": 0}
	var animali_montagna: Array = []
	if monte != null:
		for n in monte.get_children():
			if n is AnimalActor and String(n.name).begins_with("AnimaleMontagna_"):
				var aa := n as AnimalActor
				if conta_animali.has(aa.animal_id):
					conta_animali[aa.animal_id] += 1
					animali_montagna.append(aa)
				if aa.wander_radius <= 1.0 or aa.move_speed <= 0.2:
					_fail("animale montagna non indipendente/in movimento: " + String(aa.name))
	if animali_montagna.size() != 9 or int(conta_animali["cinghiale"]) != 5 or int(conta_animali["muflone"]) != 2 or int(conta_animali["cervo"]) != 2:
		_fail("animali montagna errati: totale=%d cinghiali=%d mufloni=%d cervi=%d" % [animali_montagna.size(), int(conta_animali["cinghiale"]), int(conta_animali["muflone"]), int(conta_animali["cervo"])])
	var case_iniziali: Array = []
	for aa in animali_montagna:
		case_iniziali.append((aa as AnimalActor).global_position)
	await _fisica(130)
	var mossi := 0
	for i in range(animali_montagna.size()):
		if (animali_montagna[i] as AnimalActor).global_position.distance_to(case_iniziali[i]) > 0.08:
			mossi += 1
	if mossi < 2:
		_fail("gli animali della montagna non si muovono in modo indipendente (mossi=%d)" % mossi)
	# Tutti i fuochi del mondo hanno il punto di accensione torcia; zone >= 2 fuochi;
	# solo circa il 30% e' sempre acceso giorno e notte.
	var fuochi := get_tree().get_nodes_in_group("fuochi")
	var per_zona := {}
	var sempre_acc := 0
	for n in fuochi:
		if not (n is FaloNuragico):
			continue
		var zf := String(n.get("zona"))
		per_zona[zf] = int(per_zona.get(zf, 0)) + 1
		if bool(n.get("sempre_acceso")):
			sempre_acc += 1
		var acc := (n as Node).get_node_or_null("AccensioneTorcia") as TorchIgnitionComponent
		if acc == null or not acc.is_in_group("fonti_fuoco"):
			_fail("fuoco senza punto di accensione torcia: " + String(n.name))
	for z_attesa in ["villaggio", "bosco", "monumenti", "area_remota", "spiaggia", "monte"]:
		if int(per_zona.get(z_attesa, 0)) < 2:
			_fail("zona %s con meno di 2 fuochi: %d" % [z_attesa, int(per_zona.get(z_attesa, 0))])
	if fuochi.is_empty():
		_fail("nessun fuoco nel mondo")
	else:
		var ratio := float(sempre_acc) / float(fuochi.size())
		if ratio < 0.26 or ratio > 0.34:
			_fail("percentuale fuochi sempre accesi fuori dal ~30%%: %d/%d (%.1f%%)" % [sempre_acc, fuochi.size(), ratio * 100.0])
	# la fucina della capanna deve poter accendere la torcia
	var acc_fucina := _capanna.get_node_or_null("FornoFucina/FuocoFucina/AccensioneTorciaFucina") as TorchIgnitionComponent
	if acc_fucina == null or not acc_fucina.is_in_group("fonti_fuoco"):
		_fail("la fucina della capanna non permette di accendere la torcia")
	# Capotribu in piedi davanti al fuoco ma libero dal forno di pietra
	var dist_forno := Vector2(capo.position.x - (-1.70), capo.position.z - (-0.40)).length()
	if dist_forno < 1.55:
		_fail("Capotribu troppo vicino al forno: gambe/piedi nascosti (%.2f m)" % dist_forno)
	if dist_forno > 3.2:
		_fail("Capotribu troppo lontano dal fuoco (%.2f m)" % dist_forno)
	_ok("inizio: tracker FIND_HUT, capanna (torcia+vaso), nuraghe monotorre (tavola+pagnotta), fuochi per zona (~30%% sempre accesi), bastone, animali, Pozzo")

	# aiuto dopo 50 secondi con indicatore luminoso
	Quests.set("_hint_timer", 55.0)
	Quests.call("_process", 0.1)
	await _processa(3)
	var beacon := _missione.call("get_indicatore") as Node3D
	if beacon == null or not beacon.visible:
		_fail("indicatore capanna non visibile dopo 50 secondi")
	elif beacon.find_child("ColonnaLuce", true, false) != null:
		_fail("capanna: la colonna/fiamma gialla sul tetto non deve esserci")
	var hint := Ui.get("_quest_hint") as Label
	if hint == null or not hint.visible or not hint.text.contains("indicatore"):
		_fail("suggerimento forte dopo 50 secondi mancante")
	_ok("aiuto dopo 50 s: suggerimento forte e indicatore luminoso sulla capanna")

	# ingresso nella capanna: il Capotribu si alza e spiega
	var dentro := _capanna.to_global(Vector3(0.0, 0.1, 1.9))
	_posa(dentro, _capanna.rotation.y + PI, -0.05)
	await _fisica(12)
	await _processa(30)
	var popup := Ui.get("_popup") as PanelContainer
	if popup == null or not popup.visible:
		_fail("dialogo automatico del Capotribu non mostrato all'ingresso")
	if bool(capo.get("_seduto")):
		_fail("il Capotribu deve restare in piedi")
	if anim != null and anim.current_animation != "talk" and anim.current_animation != "saluta":
		_fail("animazione del Capotribu all'ingresso non valida: " + anim.current_animation)
	if anim != null and not anim.is_playing():
		_fail("il Capotribu non si muove (animazione ferma) all'ingresso")
	# il Capotribu deve guardare il giocatore (rotazione calcolata anche con la capanna ruotata)
	var vis_capo := capo.get("_visual") as Node3D
	if vis_capo != null:
		var d_capo := _player.global_position - capo.global_position
		d_capo.y = 0.0
		var target_capo := atan2(-d_capo.x, -d_capo.z) - capo.global_rotation.y
		var err_vis := absf(wrapf(vis_capo.rotation.y - target_capo, -PI, PI))
		if err_vis > 0.35:
			_fail("il Capotribu non guarda il giocatore (errore=%.2f rad)" % err_vis)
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
	# versione e FPS in piccolo sotto il joystick; pulsante STRUMENTI piu' grande
	var fps_lbl := Ui.get("_fps_label") as Label
	if fps_lbl == null or not fps_lbl.visible or not fps_lbl.text.contains("FPS") or not fps_lbl.text.begins_with("v"):
		_fail("HUD: etichetta versione/FPS sotto il joystick mancante (%s)" % (fps_lbl.text if fps_lbl != null else "null"))
	var inv_btn_hud := Ui.get("_hud").get_node_or_null("PulsanteStrumenti") as Button
	if inv_btn_hud == null or inv_btn_hud.custom_minimum_size.x < 170 or inv_btn_hud.custom_minimum_size.y < 54:
		_fail("HUD: pulsante STRUMENTI non ingrandito")
	# barra di caricamento: overlay con avanzamento e percentuale
	Ui.call("mostra_caricamento", "Caricamento di prova...")
	Ui.call("aggiorna_caricamento", 0.5)
	var bar_car := Ui.get("_loading_bar") as ProgressBar
	if not bool(Ui.call("is_caricamento_visibile")) or bar_car == null or absf(bar_car.value - 50.0) > 1.0:
		_fail("HUD: barra di caricamento mancante o non aggiornata")
	Ui.call("nascondi_caricamento")
	if bool(Ui.call("is_caricamento_visibile")):
		_fail("HUD: overlay di caricamento non si chiude")
	# pulsante MAPPA di fianco a STRUMENTI e mappa quasi a tutto schermo
	var map_btn := Ui.get("_map_btn") as Button
	if map_btn == null or map_btn.text != "MAPPA" or inv_btn_hud == null or map_btn.position.x >= inv_btn_hud.position.x:
		_fail("HUD: pulsante MAPPA mancante o non di fianco a STRUMENTI")
	# Bussola missione a sinistra del pulsante MAPPA
	var bussola := Ui.get("_hud").get_node_or_null("BussolaMissione") as Control
	if bussola == null or not bussola.visible or map_btn == null or bussola.position.x >= map_btn.position.x:
		_fail("HUD: bussola missione mancante o non a sinistra del pulsante MAPPA")
	elif not bool(bussola.get("_ha_obiettivo")):
		_fail("HUD: bussola missione senza direzione verso l'obiettivo")
	if map_btn != null:
		map_btn.emit_signal("pressed")
		for i in range(8):
			await get_tree().process_frame
		var panel_mappa := Ui.get("_panel_mappa") as PanelContainer
		var mappa := Ui.get("_mappa") as Control
		if panel_mappa == null or not panel_mappa.visible or mappa == null:
			_fail("MAPPA: il pulsante non apre la mappa")
		else:
			var vp := get_viewport().get_visible_rect().size
			if panel_mappa.size.x < vp.x * 0.85 or panel_mappa.size.y < vp.y * 0.85:
				_fail("MAPPA: la mappa non e' quasi a tutto schermo (%.0fx%.0f)" % [panel_mappa.size.x, panel_mappa.size.y])
			var ob_map: Array = mappa.call("ottieni_obiettivi_missione")
			for atteso in ["Capanna del Capotribu", "Ponte antico (Tavola)", "Prima domus", "Seconda domus (fuoco e grotta)", "Pozzo Sacro Cristina"]:
				if not ob_map.has(atteso):
					_fail("MAPPA: obiettivo missione lampeggiante mancante: " + atteso)
			if (mappa.call("ottieni_posizione_giocatore") as Vector2) == Vector2.INF:
				_fail("MAPPA: posizione del giocatore non mostrata")
			if (mappa.call("ottieni_obiettivo_posizione") as Vector2) == Vector2.INF:
				_fail("MAPPA: punto luminoso dell'obiettivo corrente mancante")
			var conta_m := {"nuraghe": 0, "capanna": 0, "domus": 0, "ponte": 0, "pozzo": 0}
			for mv in mappa.get("_markers"):
				var md: Dictionary = mv
				var tp := String(md.get("tipo", ""))
				if conta_m.has(tp):
					conta_m[tp] = int(conta_m[tp]) + 1
			if int(conta_m["nuraghe"]) < 5 or int(conta_m["capanna"]) < 5 or int(conta_m["domus"]) < 3 or int(conta_m["ponte"]) < 2 or int(conta_m["pozzo"]) < 1:
				_fail("MAPPA: elementi del gioco mancanti (nuraghi=%d case=%d domus=%d ponti=%d pozzo=%d)" % [int(conta_m["nuraghe"]), int(conta_m["capanna"]), int(conta_m["domus"]), int(conta_m["ponte"]), int(conta_m["pozzo"])])
			if float(mappa.get("_fase")) <= 0.0:
				_fail("MAPPA: lampeggio obiettivi non attivo")
			Ui.call("close_map")
			await _processa(3)
			if panel_mappa.visible:
				_fail("MAPPA: la mappa non si chiude")
			else:
				_ok("HUD: pulsante MAPPA di fianco a STRUMENTI, mappa quasi fullscreen con giocatore, nuraghi, case, domus, ponti, Pozzo e obiettivi Missione 1 lampeggianti")
	# barra Energia: calo camminata/corsa, avviso al 30% con audio drammatico, recupero da fermo
	Ui.call("reset_energia")
	await _processa(2)
	var bar_en := Ui.get("_energia_bar") as ProgressBar
	var warn_en := Ui.get("_energia_warning") as Label
	if bar_en == null or absf(bar_en.value - 100.0) > 0.5:
		_fail("ENERGIA: barra mancante o non al 100%% all'inizio")
	_player.set("velocity", Vector3(3.0, 0.0, 0.0))
	Ui.call("aggiorna_energia", 5.0)
	var e_walk := float(Ui.get("_energia"))
	if absf(e_walk - 91.0) > 0.05:
		_fail("ENERGIA: dopo 5 s di camminata attesa 91%%, trovato %.2f%%" % e_walk)
	Ui.call("reset_energia")
	_player.set("velocity", Vector3(6.5, 0.0, 0.0))
	Ui.call("aggiorna_energia", 5.0)
	var e_run := float(Ui.get("_energia"))
	if absf(e_run - 84.0) > 0.05:
		_fail("ENERGIA: dopo 5 s di corsa massima attesa 84%%, trovato %.2f%%" % e_run)
	_player.set("velocity", Vector3.ZERO)
	Ui.call("reset_energia")
	var c100: Color = Ui.call("colore_energia", 100.0)
	var c0: Color = Ui.call("colore_energia", 0.0)
	if not (c100.g > c100.r and c0.r > c0.g):
		_fail("ENERGIA: colori barra errati (100=%s, 0=%s)" % [str(c100), str(c0)])
	Ui.call("imposta_energia", 30.0)
	await _processa(2)
	if warn_en == null or not warn_en.visible or not warn_en.text.contains("fonte") or not warn_en.text.contains("riposa"):
		_fail("ENERGIA: avviso con indicazioni fonte/cibo/riposo non visibile al 30%%")
	var pannello_en := Ui.get("_energia_panel") as Node
	var sugg_en := pannello_en.find_child("SuggerimentoEnergia", true, false) as Label if pannello_en != null else null
	if sugg_en == null or not sugg_en.text.contains("fonte +30%") or not sugg_en.text.contains("cibo +70%"):
		_fail("ENERGIA: suggerimento permanente su fonte +30%% / cibo +70%% mancante nell'HUD")
	if not bool(AudioManager.get("_energia_bassa")) or String(AudioManager.call("get_desired_music_state")) != "pericolo":
		_fail("ENERGIA: audio drammatico non attivo al 30%%")
	Ui.call("imposta_energia", 29.0)
	_player.set("velocity", Vector3.ZERO)
	Ui.call("aggiorna_energia", 9.8)
	var e_quasi := float(Ui.get("_energia"))
	if absf(e_quasi - 29.0) > 0.05:
		_fail("ENERGIA: prima di 10 s da fermo non deve esserci recupero (trovato %.2f%%)" % e_quasi)
	Ui.call("aggiorna_energia", 0.3)
	var e_rec := float(Ui.get("_energia"))
	if absf(e_rec - 49.0) > 0.05:
		_fail("ENERGIA: dopo 10 s da fermo atteso +20%% (49%%), trovato %.2f%%" % e_rec)
	if warn_en != null and warn_en.visible:
		_fail("ENERGIA: avviso ancora visibile sopra il 30%%")
	if bool(AudioManager.get("_energia_bassa")):
		_fail("ENERGIA: audio drammatico ancora attivo sopra il 30%%")
	Ui.call("aggiorna_energia", 10.0)
	var e_cd := float(Ui.get("_energia"))
	if absf(e_cd - 49.0) > 0.05:
		_fail("ENERGIA: il recupero da fermo non deve riattivarsi prima di 5 minuti (trovato %.2f%%)" % e_cd)
	Ui.call("reset_energia")
	_player.set("velocity", Vector3.ZERO)
	await _fisica(2)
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
		if GameState.has_tool("torcia") and GameState.has_tool("vaso"):
			break
	if not (GameState.has_tool("torcia") and GameState.has_tool("vaso")):
		_fail("torcia/vaso non raccolte con il pulsante MANO nella capanna")
	if GameState.has_tool("tavola"):
		_fail("la tavola non deve potersi prendere nella capanna (sta nella camera del nuraghe)")
	if not visto_fx:
		_fail("animazione della mano che prende non visibile")
	if Quests.get_main_quest_state() != "EQUIPMENT_READY":
		_fail("stato atteso EQUIPMENT_READY dopo la torcia, trovato " + Quests.get_main_quest_state())
	# la torcia NON si accende lontano da qualsiasi fuoco (fuori dalla capanna)
	var lontano := _capanna.to_global(Vector3(0.0, 0.3, 10.0))
	_posa(lontano, 0.0, -0.05)
	await _fisica(12)
	await _processa(6)
	_player.call("equip_tool", "torcia")
	_player.call("set_torch_active", false)
	await _fisica(8)
	Ui.call("_on_action_button")
	await _processa(4)
	await _fisica(4)
	if bool(_player.call("is_torch_lit")):
		_fail("la torcia si e' accesa senza essere vicino a un fuoco")
	# la torcia non si accende a un fuoco spento: solo con fuochi accesi
	var ciclo_f := _world.get_node_or_null("CicloGiornoNotte")
	if ciclo_f != null:
		ciclo_f.call("imposta_tempo", 10.0)
		await _processa(4)
	var falo_spento: FaloNuragico = null
	for nf in get_tree().get_nodes_in_group("fuochi"):
		var fl := nf as FaloNuragico
		if fl != null and not fl.is_acceso() and absf(fl.global_position.y) < 5.0 and Vector2(fl.global_position.x, fl.global_position.z).length() < 80.0:
			falo_spento = fl
			break
	if falo_spento == null:
		_fail("TORCIA: nessun falo spento vicino al villaggio per il test")
	else:
		var ign_f := falo_spento.get_node_or_null("AccensioneTorcia") as TorchIgnitionComponent
		if ign_f == null:
			_fail("TORCIA: AccensioneTorcia mancante sul falo spento")
		else:
			if bool(ign_f.call("can_interact")):
				_fail("TORCIA: il punto di accensione di un falo spento non deve essere interagibile")
			var base_f := falo_spento.global_position
			var ia := _player.get("interaction_area") as Area3D
			var vicino_ign := false
			for off in [Vector3(0.0, 0.25, 1.05), Vector3(1.05, 0.25, 0.0), Vector3(0.0, 0.25, -1.05), Vector3(-1.05, 0.25, 0.0)]:
				_posa(base_f + (off as Vector3), PI, -0.05)
				await _fisica(10)
				await _processa(3)
				if ia != null:
					for a in ia.get_overlapping_areas():
						if a == ign_f:
							vicino_ign = true
				if vicino_ign:
					break
			_player.call("equip_tool", "torcia")
			_player.call("set_torch_active", false)
			await _fisica(4)
			Ui.call("_on_action_button")
			await _processa(4)
			await _fisica(4)
			if bool(_player.call("is_torch_lit")):
				_fail("TORCIA: la torcia non deve accendersi a un falo spento (vicino=%s)" % str(vicino_ign))
			ign_f.call("interact")
			await _processa(3)
			if bool(_player.call("is_torch_lit")):
				_fail("TORCIA: la torcia non deve accendersi con l'interazione diretta su un falo spento")
			# ora un falo ACCESO (sempre acceso vicino al villaggio): la torcia si accende
			var falo_acceso: FaloNuragico = null
			for nf2 in get_tree().get_nodes_in_group("fuochi"):
				var fl2 := nf2 as FaloNuragico
				if fl2 != null and fl2 != falo_spento and fl2.is_acceso() and absf(fl2.global_position.y) < 5.0 and Vector2(fl2.global_position.x, fl2.global_position.z).length() < 80.0:
					falo_acceso = fl2
					break
			if falo_acceso == null:
				_fail("TORCIA: nessun falo acceso vicino al villaggio per il test")
			else:
				var ign_a := falo_acceso.get_node_or_null("AccensioneTorcia") as TorchIgnitionComponent
				if ign_a == null:
					_fail("TORCIA: AccensioneTorcia mancante sul falo acceso")
				else:
					var base_a := falo_acceso.global_position
					for off2 in [Vector3(0.0, 0.25, 1.05), Vector3(1.05, 0.25, 0.0), Vector3(0.0, 0.25, -1.05), Vector3(-1.05, 0.25, 0.0)]:
						_posa(base_a + (off2 as Vector3), PI, -0.05)
						await _fisica(10)
						await _processa(3)
						if bool(ign_a.call("can_interact")):
							break
					if not bool(ign_a.call("can_interact")):
						_fail("TORCIA: il punto di accensione di un falo acceso deve essere interagibile")
					_player.call("equip_tool", "torcia")
					_player.call("set_torch_active", false)
					await _fisica(4)
					Ui.call("_on_action_button")
					await _processa(4)
					await _fisica(4)
					if not bool(_player.call("is_torch_lit")):
						_fail("TORCIA: la torcia non si e' accesa al falo acceso")
					_player.call("set_torch_active", false)
					await _processa(2)
	var anim := _player.get("_anim") as AnimationPlayer
	if anim == null:
		_fail("AnimationPlayer del player mancante")
	_ok("pulsanti AZIONE/MANO: torcia e vaso presi in capanna (tavola nella camera del nuraghe), mano animata, torcia spenta lontano dai fuochi e a fuochi spenti")


func _test_camminata_e_mano() -> void:
	# Camminata piu' lenta, accelerazione dopo 4 s con "avanti" premuto,
	# leggero su/giu' della camera e mano che segue il passo con l'oggetto.
	var pos_orig := _player.global_position
	var yaw_orig := float(_player.get("yaw"))
	var equip_orig := String(_player.get("equipped_tool"))
	var start := _capanna.to_global(Vector3(0.0, 0.35, 10.5))
	_posa(start, 0.0, -0.05)
	await _fisica(12)
	Input.action_press("move_forward")
	for i in range(30):
		await get_tree().physics_frame
		_player.global_position.x = start.x
		_player.global_position.z = start.z
	var v_iniziale := Vector2(_player.velocity.x, _player.velocity.z).length()
	if v_iniziale < 2.6 or v_iniziale > 3.35:
		_fail("camminata iniziale non rallentata come atteso: %.2f m/s" % v_iniziale)
	# continua a tenere premuto avanti oltre i 4 secondi
	var offset_min := 999.0
	var offset_max := -999.0
	for i in range(250):
		await get_tree().physics_frame
		_player.global_position.x = start.x
		_player.global_position.z = start.z
		var vo := float(_player.get("cam").get("v_offset"))
		offset_min = minf(offset_min, vo)
		offset_max = maxf(offset_max, vo)
	var v_dopo := Vector2(_player.velocity.x, _player.velocity.z).length()
	Input.action_release("move_forward")
	if v_dopo < v_iniziale + 0.7 or v_dopo > 4.7:
		_fail("dopo 4 s di avanti la camminata non accelera: %.2f -> %.2f m/s" % [v_iniziale, v_dopo])
	if offset_max - offset_min < 0.012:
		_fail("la camera non oscilla durante la camminata (delta=%.3f)" % (offset_max - offset_min))
	# mano in prima persona con oggetto: visibile e mossa dal passo
	GameState.add_tool("torcia")
	_player.call("imposta_prima_persona", true)
	_player.call("equip_tool", "torcia")
	_player.call("set_torch_active", false)
	await _fisica(2)
	var view_hand := _player.get("_view_hand_root") as Node3D
	var view_tool := _player.get("_view_tool_model") as Node3D
	var held_hand := _player.get("_held_hand") as Node3D
	if view_hand == null or held_hand == null:
		_fail("mano che tiene l'oggetto non creata")
	elif not view_hand.visible or view_tool == null:
		_fail("mano con oggetto non visibile in prima persona")
	else:
		var p_min := view_hand.position.y
		var p_max := view_hand.position.y
		var rot_max := 0.0
		Input.action_press("move_forward")
		for i in range(45):
			await get_tree().physics_frame
			_player.global_position.x = start.x
			_player.global_position.z = start.z
			p_min = minf(p_min, view_hand.position.y)
			p_max = maxf(p_max, view_hand.position.y)
			rot_max = maxf(rot_max, absf(view_hand.rotation.x) + absf(view_hand.rotation.y))
		Input.action_release("move_forward")
		if p_max - p_min < 0.008 and rot_max < 0.01:
			_fail("la mano con l'oggetto non si muove camminando (dy=%.4f rot=%.4f)" % [p_max - p_min, rot_max])
		# in terza persona la mano e' sul personaggio, non davanti alla telecamera
		_player.call("imposta_prima_persona", false)
		await _processa(2)
		if view_hand.visible:
			_fail("mano in prima persona ancora visibile in terza persona")
		if held_hand != null and not held_hand.visible:
			_fail("mano che tiene l'oggetto non visibile in terza persona")
	# fermo: la camera torna in posizione e nessun errore
	await _fisica(40)
	var vo_fermo := absf(float(_player.get("cam").get("v_offset")))
	if vo_fermo > 0.012:
		_fail("camera ancora oscillante da fermo (%.3f)" % vo_fermo)
	if equip_orig == "":
		_player.set("equipped_tool", "")
		_player.call("_aggiorna_modello_strumento")
	else:
		_player.call("equip_tool", equip_orig)
	_player.call("set_torch_active", false)
	_posa(pos_orig, yaw_orig, -0.05)
	await _fisica(6)
	_ok("camminata: %.2f m/s base, %.2f m/s dopo 4 s di avanti, camera su/giu' e mano con oggetto mossa dal passo" % [v_iniziale, v_dopo])


func _test_casa_pastore_fiume() -> void:
	var nf := _fails.size()
	var casa := _world.get_node_or_null("CasaPastoreFiume") as Node3D
	if casa == null:
		_fail("casa pastore clonata vicino al fiume/Nuraghe 12 mancante")
		return
	# posizione: tra il Nuraghe 12 e il fiume (a sud del nuraghe, vicino alla sponda)
	var d_nur := Vector2(casa.global_position.x - 62.0, casa.global_position.z - (-62.0)).length()
	if d_nur > 60.0 or d_nur < 20.0:
		_fail("casa pastore fiume: distanza dal Nuraghe 12 errata (%.1f m)" % d_nur)
	if casa.global_position.z > -95.0 or casa.global_position.z < -135.0:
		_fail("casa pastore fiume: non e' vicino al fiume (z=%.1f)" % casa.global_position.z)
	if casa.get_node_or_null("Modello") == null or casa.get_node_or_null("CollisioneCasaPastoreFiume") == null:
		_fail("casa pastore fiume: modello o collisione mancanti")
	# interno clonato con gli oggetti
	var dentro := casa.get_node_or_null("CasaPastoreInternoFiume") as Node3D
	if dentro == null:
		_fail("casa pastore fiume: interno visitabile mancante")
	else:
		for nome in ["FocolareNuragico", "BauleLegnoBronzo", "VasoGrandeTerracotta",
				"VasoDecoratoTerracotta", "MacinaGranito", "TelaioLegno", "TessitriceAlTelaio",
				"TavoloNuragico", "TavolinoRustico", "GiaciglioInteragibile", "LuceFocolare",
				"CiboTavolo_Banchetto", "CiboTavolo_Pagnotta", "CiboTavolo_Borraccia", "CiboTavolo_Formaggio"]:
			if dentro.get_node_or_null(nome) == null:
				_fail("casa pastore fiume: oggetto interno clonato mancante: " + nome)
	# recinto con 8 pecore dentro e 5 fuori attorno alla casa
	var recinto := casa.get_node_or_null("RecintoPecoreFiume") as Node3D
	if recinto == null:
		_fail("casa pastore fiume: recinto mancante")
		return
	if recinto.get_node_or_null("CollisioneRecintoFiume") == null:
		_fail("casa pastore fiume: collisione recinto mancante")
	var dentro_pec: Array = []
	var fuori_pec: Array = []
	for ch in casa.get_children():
		if ch is AnimalActor:
			var aa := ch as AnimalActor
			if String(aa.name).begins_with("PecoraFiume_Dentro"):
				dentro_pec.append(aa)
			elif String(aa.name).begins_with("PecoraFiume_Fuori"):
				fuori_pec.append(aa)
	if dentro_pec.size() != 8:
		_fail("casa pastore fiume: attese 8 pecore nel recinto, trovate %d" % dentro_pec.size())
	if fuori_pec.size() != 5:
		_fail("casa pastore fiume: attese 5 pecore fuori, trovate %d" % fuori_pec.size())
	for pv in dentro_pec:
		var pd := pv as AnimalActor
		var lp := recinto.to_local(pd.global_position)
		if pd.animal_id != "pecora":
			_fail("casa pastore fiume: pecora con id errato nel recinto")
		if absf(lp.x) > 4.9 or absf(lp.z) > 4.3:
			_fail("casa pastore fiume: pecora %s fuori dal recinto (loc=%s)" % [String(pd.name), str(lp)])
	for pv in fuori_pec:
		var pf := pv as AnimalActor
		if pf.animal_id != "pecora":
			_fail("casa pastore fiume: pecora con id errato fuori")
		var d_c := Vector2(pf.global_position.x - casa.global_position.x, pf.global_position.z - casa.global_position.z).length()
		if d_c < 4.5 or d_c > 14.5:
			_fail("casa pastore fiume: pecora %s non attorno alla casa (%.2f m)" % [String(pf.name), d_c])
	# notte: le pecore fuori non si vedono; quelle nel recinto restano visibili
	var ciclo := _world.get_node_or_null("CicloGiornoNotte")
	if ciclo == null:
		_fail("casa pastore fiume: ciclo giorno/notte mancante")
	else:
		ciclo.call("imposta_tempo", 10.0)
		await _processa(6)
		for pv in fuori_pec:
			if not (pv as Node3D).visible:
				_fail("casa pastore fiume: di giorno le pecore fuori devono essere visibili")
		ciclo.call("imposta_tempo", 440.0)
		await _processa(8)
		for pv in fuori_pec:
			if (pv as Node3D).visible:
				_fail("casa pastore fiume: di notte le pecore fuori non devono vedersi")
		for pv in dentro_pec:
			if not (pv as Node3D).visible:
				_fail("casa pastore fiume: di notte le pecore nel recinto restano visibili")
		await _fisica(40)
		for pv in dentro_pec:
			var lp2 := recinto.to_local((pv as Node3D).global_position)
			if absf(lp2.x) > 4.9 or absf(lp2.z) > 4.3:
				_fail("casa pastore fiume: pecora del recinto uscita dal recinto (loc=%s)" % str(lp2))
		ciclo.call("imposta_tempo", 10.0)
		await _processa(8)
		for pv in fuori_pec:
			if not (pv as Node3D).visible:
				_fail("casa pastore fiume: di giorno le pecore fuori devono tornare visibili")
	# ingresso/uscita dalla casa clonata
	if dentro != null:
		var ex := float(dentro.get("esterno_x"))
		var ez := float(dentro.get("esterno_z"))
		var ey := float(dentro.get("esterno_y"))
		var fx := float(dentro.get("esterno_fx"))
		var fz := float(dentro.get("esterno_fz"))
		_posa(Vector3(ex + fx * 1.9, ey + 0.12, ez + fz * 1.9), atan2(fx, fz), -0.05)
		await _fisica(14)
		await _processa(6)
		Input.action_press("move_forward")
		var entrato := false
		for i in range(120):
			await get_tree().physics_frame
			if bool(dentro.get("_dentro")):
				entrato = true
				break
		Input.action_release("move_forward")
		await _fisica(8)
		await _processa(4)
		if not entrato:
			_fail("casa pastore fiume: non si entra dalla porta (pos=%s)" % str(_player.global_position))
		elif not bool(dentro.call("contiene_player", _player.global_position)):
			_fail("casa pastore fiume: dopo l'ingresso il giocatore non e' dentro l'interno clonato")
		else:
			await _fisica(45)
			_posa(dentro.to_global(Vector3(2.6, 0.08, 2.85)), 0.0, 0.0)
			await _fisica(10)
			await _processa(8)
			if bool(dentro.get("_dentro")):
				_fail("casa pastore fiume: non si esce dalla porta dell'interno clonato")
	if _fails.size() == nf:
		_ok("casa pastore clonata tra fiume e Nuraghe 12 con oggetti interni, recinto con 8 pecore dentro e 5 fuori (nascoste di notte), ingresso/uscita funzionanti")


func _test_animali_montagna() -> void:
	var monte := _missione.call("get_monte") as Node3D
	if monte == null:
		_fail("animali montagna: monte mancante")
		return
	var animali: Array = []
	for n in monte.get_children():
		if n is AnimalActor and String(n.name).begins_with("AnimaleMontagna_") and (n as AnimalActor).animal_id != "pecora":
			animali.append(n)
	await _fisica(80)
	for aa in animali:
		var a := aa as AnimalActor
		if not a.stay_on_path or a.terrain_node != monte:
			_fail("animale montagna non vincolato al sentiero/terreno: " + String(a.name))
		var ds := float(monte.call("_dist_sentiero", a.global_position.x, a.global_position.z))
		if ds > a.max_path_distance + 0.6:
			_fail("animale fuori dal sentiero/bordi: %s dist=%.2f" % [String(a.name), ds])
		var yt := float(monte.call("_altezza_rete", a.global_position.x, a.global_position.z))
		if absf(a.global_position.y - (yt + 0.02)) > 0.25:
			_fail("animale non appoggiato al terreno: %s y=%.2f atteso=%.2f" % [String(a.name), a.global_position.y, yt + 0.02])
	# reazione al passaggio del giocatore: si allontana un po' e poi lo guarda
	var a_target: AnimalActor = null
	if not animali.is_empty():
		a_target = animali[0] as AnimalActor
	if a_target != null:
		var prima := a_target.global_position
		var off := Vector3(2.0, 0.0, 0.0)
		var p_vic := prima + off
		p_vic.y = float(monte.call("_altezza_rete", p_vic.x, p_vic.z)) + 0.12
		_posa(p_vic, 0.0, -0.05)
		await _fisica(20)
		await _processa(6)
		for i in range(140):
			await get_tree().physics_frame
		var dopo_fuga := a_target.global_position
		if dopo_fuga.distance_to(prima) < 0.6:
			_fail("animale montagna non si allontana al passaggio del giocatore (%.2f m)" % dopo_fuga.distance_to(prima))
		var ds2 := float(monte.call("_dist_sentiero", dopo_fuga.x, dopo_fuga.z))
		if ds2 > a_target.max_path_distance + 0.6:
			_fail("animale in fuga esce dal sentiero: dist=%.2f" % ds2)
		for i in range(180):
			await get_tree().physics_frame
		var to_p := _player.global_position - a_target.global_position
		to_p.y = 0.0
		var dist_p := to_p.length()
		if dist_p < 9.0 and dist_p > 0.5:
			var fwd := Vector3(-sin(a_target.rotation.y), 0.0, -cos(a_target.rotation.y))
			var dot := fwd.dot(to_p.normalized())
			if dot < 0.35:
				_fail("animale montagna non guarda il giocatore dopo essere fuggito (dot=%.2f)" % dot)
		_ok("animali montagna: restano su sentiero/bordi, seguono il terreno, si allontanano e guardano il giocatore")


func _test_casa_pastore_pecore() -> void:
	var monte := _missione.call("get_monte") as Node3D
	if monte == null:
		_fail("casa pastore: monte mancante")
		return
	var casa := monte.get_node_or_null("CasaPastore") as Node3D
	var domus_ini := monte.get_node_or_null("Domus_inizio") as Node3D
	if casa == null:
		_fail("casa del pastore mancante sul monte")
		return
	if domus_ini == null:
		_fail("prima domus mancante per verificare la casa del pastore")
		return
	var dc := Vector2(casa.global_position.x - domus_ini.global_position.x, casa.global_position.z - domus_ini.global_position.z).length()
	if dc > 22.0 or dc < 6.0:
		_fail("casa del pastore non vicina alla prima domus (%.1f m)" % dc)
	var modello := casa.get_node_or_null("Modello") as Node3D
	var mesh_casa := 0
	if modello != null:
		for n in modello.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi != null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
				mesh_casa += 1
	if mesh_casa < 1:
		_fail("casa del pastore: modello 3D mancante")
	if casa.get_node_or_null("CollisioneCasaPastore") == null:
		_fail("casa del pastore: collisione mancante")
	# 5 pecore che pascolano attorno alla casa
	var pecore: Array = []
	for n in monte.get_children():
		if n is AnimalActor and String(n.name).begins_with("AnimaleMontagna_Pecora"):
			pecore.append(n)
	if pecore.size() != 5:
		_fail("pecore attorno alla casa del pastore: attese 5, trovate %d" % pecore.size())
	var spec_p: Dictionary = monte.get("casa_pastore_spec")
	var base_y_p := float(spec_p.get("y", 0.0))
	for pp in pecore:
		var p := pp as AnimalActor
		if p.animal_id != "pecora":
			_fail("animale pecora con id errato: " + p.animal_id)
		if p.stay_on_path:
			_fail("la pecora non deve essere vincolata al sentiero: " + String(p.name))
		if p.terrain_node != monte:
			_fail("pecora senza vincolo al terreno: " + String(p.name))
		var dist_c := Vector2(p.global_position.x - casa.global_position.x, p.global_position.z - casa.global_position.z).length()
		if dist_c < 4.0 or dist_c > 9.5:
			_fail("pecora non attorno alla casa: %s dist=%.2f" % [String(p.name), dist_c])
		var anim := p.get("_anim") as AnimationPlayer
		if anim == null or not anim.has_animation("graze") or not anim.has_animation("run"):
			_fail("pecora senza animazioni di pascolo/fuga: " + String(p.name))
		var yt := float(monte.call("_altezza_rete", p.global_position.x, p.global_position.z))
		if absf(p.global_position.y - (yt + 0.02)) > 0.3:
			_fail("pecora non appoggiata al terreno: %s" % String(p.name))
		if absf(p.global_position.y - (base_y_p + 0.02)) > 0.3:
			_fail("pecora sale sul pendio invece di pascolare in piano: %s (y=%.2f atteso=%.2f)" % [String(p.name), p.global_position.y, base_y_p + 0.02])
	# reazione: avvicinandosi si allontanano e poi si girano a guardare il giocatore
	if not pecore.is_empty():
		var p0 := pecore[0] as AnimalActor
		var pr_ini := p0.global_position
		var via_casa := Vector3(pr_ini.x - casa.global_position.x, 0.0, pr_ini.z - casa.global_position.z).normalized()
		var p_vic := pr_ini - via_casa * 0.85
		p_vic.y = float(monte.call("_altezza_rete", p_vic.x, p_vic.z)) + 0.12
		_posa(p_vic, 0.0, -0.05)
		await _fisica(12)
		for i in range(26):
			await get_tree().physics_frame
		var dopo_fuga := p0.global_position
		var spost := dopo_fuga - pr_ini
		spost.y = 0.0
		if spost.length() < 0.25:
			_fail("pecora non si allontana quando il giocatore si avvicina (%.2f m)" % spost.length())
		if spost.length() > 0.05 and spost.normalized().dot(via_casa) < 0.15:
			_fail("pecora non si allontana dal giocatore (dot=%.2f)" % spost.normalized().dot(via_casa))
		if absf(dopo_fuga.y - (base_y_p + 0.02)) > 0.35:
			_fail("pecora in fuga sale sul pendio della montagna (y=%.2f atteso=%.2f)" % [dopo_fuga.y, base_y_p + 0.02])
		# il giocatore torna sul sentiero vicino alla casa: le pecore si fermano e lo guardano
		var spec_casa: Dictionary = monte.get("casa_pastore_spec")
		var front: Vector2 = spec_casa.get("front", Vector2(-1.0, 0.0))
		var punto_sent := Vector3(casa.global_position.x + front.x * 6.86, 0.0, casa.global_position.z + front.y * 6.86)
		punto_sent.y = float(monte.call("_altezza_rete", punto_sent.x, punto_sent.z)) + 0.15
		_posa(punto_sent, 0.0, -0.05)
		var guarda := false
		for i in range(260):
			await get_tree().physics_frame
			if String(p0.get("_state")) != "flee":
				var to_p := _player.global_position - p0.global_position
				to_p.y = 0.0
				if to_p.length() > 0.5 and to_p.length() < 11.0:
					var fwd := Vector3(-sin(p0.rotation.y), 0.0, -cos(p0.rotation.y))
					if fwd.dot(to_p.normalized()) > 0.55:
						guarda = true
						break
		if not guarda:
			_fail("pecora non si gira a guardare il giocatore dopo essersi allontanata (pos=%s)" % str(p0.global_position))
	if pecore.size() == 5:
		_ok("casa del pastore vicino alla prima domus con 5 pecore che pascolano: si allontanano e guardano il giocatore")


func _test_fuochi_torri_nuraghes() -> void:
	# Di notte in cima alle torri: piccolo fuoco sui nuraghe monotorre,
	# piu' grande su Santu Antine, grande su Nuraghe Losa.
	var ciclo := _world.get_node_or_null("CicloGiornoNotte") as Node
	if ciclo == null:
		_fail("fuochi torri: ciclo giorno/notte mancante")
		return
	var nomi := ["Nuraghe", "Nuraghe2", "Nuraghe12", "NuragheSantuAntine", "NuragheLosa"]
	var fuochi: Array = []
	for nome in nomi:
		var edificio := _world.get_node_or_null(nome) as Node3D
		var fuoco := edificio.get_node_or_null("FuocoTorre") as Node3D if edificio != null else null
		if fuoco == null:
			_fail("fuochi torri: fuoco notturno mancante su " + nome)
			return
		fuochi.append({"nome": nome, "fuoco": fuoco, "edificio": edificio})
	var f_nur: Node3D = fuochi[0]["fuoco"]
	var f_nur2: Node3D = fuochi[1]["fuoco"]
	var f_nur12: Node3D = fuochi[2]["fuoco"]
	var f_santu: Node3D = fuochi[3]["fuoco"]
	var f_losa: Node3D = fuochi[4]["fuoco"]
	var d_nur := float(f_nur.get("dimensione"))
	var d_nur2 := float(f_nur2.get("dimensione"))
	var d_nur12 := float(f_nur12.get("dimensione"))
	var d_santu := float(f_santu.get("dimensione"))
	var d_losa := float(f_losa.get("dimensione"))
	if d_nur > 0.7 or d_nur2 > 0.7 or d_nur12 > 0.7:
		_fail("fuochi torri: il fuoco dei monotorre deve essere piccolo (%.2f/%.2f/%.2f)" % [d_nur, d_nur2, d_nur12])
	if not (d_santu > d_nur and d_santu < d_losa):
		_fail("fuochi torri: dimensione Santu Antine non intermedia (%.2f)" % d_santu)
	if d_losa < 1.1:
		_fail("fuochi torri: fuoco di Nuraghe Losa non grande (%.2f)" % d_losa)
	# Santu Antine e Losa ingranditi del 30% (scala 1,40 -> 1,82)
	for nome_g in ["NuragheSantuAntine", "NuragheLosa"]:
		var ed_g := _world.get_node_or_null(nome_g) as Node3D
		var mod_g := ed_g.get_node_or_null("Modello") as Node3D if ed_g != null else null
		if mod_g == null or absf(mod_g.scale.x - 1.82) > 0.03:
			_fail("fuochi torri: %s non ingrandito del 30%% (scala=%s)" % [nome_g, str(mod_g.scale if mod_g != null else Vector3.ZERO)])
	# di giorno spenti
	ciclo.call("imposta_tempo", 10.0)
	for i in range(8):
		await get_tree().process_frame
	for info in fuochi:
		if bool((info["fuoco"] as Node).call("is_acceso")):
			_fail("fuochi torri: fuoco acceso di giorno su " + str(info["nome"]))
	# di notte accesi, con fiamma e luce visibili
	ciclo.call("imposta_tempo", 440.0)
	for i in range(8):
		await get_tree().process_frame
	for info in fuochi:
		var fuoco := info["fuoco"] as Node3D
		if not bool(fuoco.call("is_acceso")):
			_fail("fuochi torri: fuoco spento di notte su " + str(info["nome"]))
		var fiamma := fuoco.get_node_or_null("FiammaTorre") as Node3D
		var luce := fuoco.get_node_or_null("LuceFuocoTorre") as OmniLight3D
		if fiamma == null or not fiamma.visible or luce == null or not luce.visible or luce.light_energy < 2.0:
			_fail("fuochi torri: fiamma/luce non visibili di notte su " + str(info["nome"]))
		var edificio := info["edificio"] as Node3D
		if fuoco.global_position.y < edificio.global_position.y + 10.0:
			_fail("fuochi torri: fuoco non in cima alla torre su " + str(info["nome"]) + " (y=%.1f)" % fuoco.global_position.y)
	# ripristina il giorno
	ciclo.call("imposta_tempo", 10.0)
	for i in range(8):
		await get_tree().process_frame
	_ok("fuochi torri: di notte piccoli fuochi sui monotorre, medio su Santu Antine e grande su Nuraghe Losa")


func _test_pozzo_notte_luna() -> void:
	# Di notte la camera interna del Pozzo e' buia: serve la torcia per vedere,
	# e dall'oculo si vede la luna piena nel cielo notturno.
	var pozzo_interno := _missione.call("get_pozzo_interno") as Node3D
	var ciclo := _world.get_node_or_null("CicloGiornoNotte") as Node
	var we := _world.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if pozzo_interno == null or ciclo == null or we == null or we.environment == null:
		_fail("pozzo notte: pozzo interno, ciclo o ambiente mancante")
		return
	var pos_orig := _player.global_position
	var yaw_orig := float(_player.get("yaw"))
	var equip_orig := String(_player.get("equipped_tool"))
	ciclo.call("imposta_tempo", 440.0)
	for i in range(6):
		await get_tree().process_frame
	var dentro := pozzo_interno.to_global(Vector3(0.0, -4.32, -3.44))
	_posa(dentro, 0.0, 0.0)
	await _fisica(14)
	await _processa(10)
	_player.call("equip_tool", "torcia")
	_player.call("set_torch_active", false)
	await _fisica(6)
	await _processa(6)
	if float(ciclo.call("grado_notte")) < 0.8:
		_fail("pozzo notte: il ciclo giorno/notte non e' in notte piena")
	if we.environment.ambient_light_energy > 0.12:
		_fail("pozzo notte: la camera interna non e' buia (ambiente=%.2f)" % we.environment.ambient_light_energy)
	if float(pozzo_interno.get("_notte")) < 0.8:
		_fail("pozzo notte: luce interna non aggiornata a notte")
	var l_oc := pozzo_interno.get("_luce_oculo") as SpotLight3D
	var l_ca := pozzo_interno.get("_luce_calda") as OmniLight3D
	var l_po := pozzo_interno.get("_luce_portale") as OmniLight3D
	if l_oc != null and l_oc.light_energy > 0.1:
		_fail("pozzo notte: luce fissa dell'oculo ancora accesa (%.2f)" % l_oc.light_energy)
	if l_ca != null and l_ca.light_energy > 0.1:
		_fail("pozzo notte: luce calda della camera ancora accesa (%.2f)" % l_ca.light_energy)
	if l_po != null and l_po.light_energy > 0.15:
		_fail("pozzo notte: luce del portale ancora accesa (%.2f)" % l_po.light_energy)
	for lv in pozzo_interno.get("_luci_scala"):
		var ls := lv as OmniLight3D
		if ls != null and ls.light_energy > 0.1:
			_fail("pozzo notte: luce scala ancora accesa (%.2f)" % ls.light_energy)
	var mat_oc := pozzo_interno.get("_mat_oculo") as StandardMaterial3D
	var tx_notte := pozzo_interno.get("_tex_oculo_notte") as Texture2D
	var tx_giorno := pozzo_interno.get("_tex_oculo_giorno") as Texture2D
	if mat_oc == null or tx_notte == null or tx_giorno == null or mat_oc.albedo_texture != tx_notte or tx_notte == tx_giorno:
		_fail("pozzo notte: l'oculo non mostra il cielo notturno con la luna piena")
	# la torcia accesa accende la sua luce nella camera buia
	_player.call("set_torch_active", true)
	await _processa(4)
	var luce_t := _player.get("_torch_light") as OmniLight3D
	if not bool(_player.call("is_torch_lit")) or luce_t == null or not luce_t.visible:
		_fail("pozzo notte: la torcia accesa non illumina la camera")
	_player.call("set_torch_active", false)
	ciclo.call("imposta_tempo", 10.0)
	for i in range(6):
		await get_tree().process_frame
	if equip_orig == "":
		_player.set("equipped_tool", "")
		_player.call("_aggiorna_modello_strumento")
	else:
		_player.call("equip_tool", equip_orig)
	_posa(pos_orig, yaw_orig, -0.05)
	await _fisica(10)
	await _processa(8)
	if we.environment.ambient_light_energy < 0.3:
		_fail("pozzo notte: ambiente non ripristinato dopo l'uscita (%.2f)" % we.environment.ambient_light_energy)
	_ok("Pozzo di notte: camera interna buia, torcia necessaria e luna piena visibile dall'oculo")


func _test_fauna_villaggio() -> void:
	var nf := _fails.size()
	var fauna := _world.get_node_or_null("FaunaVillaggio") as Node3D
	if fauna == null:
		_fail("FAUNA VILLAGGIO: nodo FaunaVillaggio mancante")
		return
	var pecore: Array = fauna.call("get_pecore")
	var cinghiali: Array = fauna.call("get_cinghiali")
	if pecore.size() != 6:
		_fail("FAUNA VILLAGGIO: attese 6 pecore sparse nel villaggio, trovate %d" % pecore.size())
	if cinghiali.size() != 15:
		_fail("FAUNA VILLAGGIO: attesi 15 cinghiali notturni, trovati %d" % cinghiali.size())
	# 6 pecore sparse nel villaggio (quadranti diversi attorno alla piazza)
	var q_p := {0: 0, 1: 0, 2: 0, 3: 0}
	for pv in pecore:
		var a := pv as AnimalActor
		if a == null or a.animal_id != "pecora":
			_fail("FAUNA VILLAGGIO: pecora con id errato")
			continue
		var px := a.global_position.x
		var pz := a.global_position.z
		var dc := Vector2(px, pz - 10.0).length()
		if dc < 8.0 or dc > 48.0:
			_fail("FAUNA VILLAGGIO: pecora %s non sparsa nel villaggio (dist=%.1f)" % [String(a.name), dc])
		var q := (0 if px >= 0.0 else 1) + (0 if pz >= 10.0 else 2)
		q_p[q] = int(q_p[q]) + 1
	for k in q_p.keys():
		if int(q_p[k]) < 1:
			_fail("FAUNA VILLAGGIO: pecore non distribuite in tutti i quadranti del villaggio (%s)" % str(q_p))
	# 15 cinghiali: ognuno ha il proprio percorso ad anello che copre tutto il perimetro
	var q_c := {0: 0, 1: 0, 2: 0, 3: 0}
	var inizi: Array = []
	for cv in cinghiali:
		var c := cv as AnimalActor
		if c == null or c.animal_id != "cinghiale":
			_fail("FAUNA VILLAGGIO: cinghiale notturno con id errato")
			continue
		var rx := c.global_position.x / 116.0
		var rz := c.global_position.z / 124.0
		var rr := Vector2(rx, rz).length()
		if rr < 0.72 or rr > 1.2:
			_fail("FAUNA VILLAGGIO: cinghiale %s fuori dal perimetro (r=%.2f)" % [String(c.name), rr])
		var ang := atan2(c.global_position.z, c.global_position.x)
		var qc := int(floor(fposmod(ang, TAU) / (PI * 0.5))) % 4
		q_c[qc] = int(q_c[qc]) + 1
		if not c.loop_percorso or c.path_points.size() < 32:
			_fail("FAUNA VILLAGGIO: %s senza percorso ad anello continuo" % String(c.name))
		else:
			var qp := {0: 0, 1: 0, 2: 0, 3: 0}
			for pv2 in c.path_points:
				var pp2: Vector2 = pv2
				var ap := atan2(pp2.y, pp2.x)
				var qpp := int(floor(fposmod(ap, TAU) / (PI * 0.5))) % 4
				qp[qpp] = int(qp[qpp]) + 1
				var rp := Vector2(pp2.x / 116.0, pp2.y / 124.0).length()
				if rp < 0.72 or rp > 1.25:
					_fail("FAUNA VILLAGGIO: percorso di %s fuori dal perimetro (r=%.2f)" % [String(c.name), rp])
					break
			for k in qp.keys():
				if int(qp[k]) < 15:
					_fail("FAUNA VILLAGGIO: il percorso di %s non gira per tutto il perimetro (%s)" % [String(c.name), str(qp)])
			var p_in: Vector2 = c.path_points[0]
			if Vector2(c.global_position.x - p_in.x, c.global_position.z - p_in.y).length() > 5.0:
				_fail("FAUNA VILLAGGIO: %s non parte dal proprio percorso" % String(c.name))
			for altra in inizi:
				var pa: Vector2 = altra
				if absf(p_in.x - pa.x) < 0.5 and absf(p_in.y - pa.y) < 0.5:
					_fail("FAUNA VILLAGGIO: due cinghiali hanno lo stesso percorso")
			inizi.append(p_in)
	for k in q_c.keys():
		if int(q_c[k]) < 3:
			_fail("FAUNA VILLAGGIO: cinghiali non distribuiti su tutto il perimetro (%s)" % str(q_c))
	# lontano dai cinghiali, al centro del villaggio
	_posa(Vector3(0.0, 0.30, 12.0), 0.0, -0.05)
	await _fisica(10)
	await _processa(4)
	var ciclo := _world.get_node_or_null("CicloGiornoNotte")
	if ciclo == null:
		_fail("FAUNA VILLAGGIO: ciclo giorno/notte mancante")
	else:
		# giorno: pecore visibili, cinghiali assenti
		ciclo.call("imposta_tempo", 10.0)
		await _processa(10)
		await _fisica(4)
		for pv in pecore:
			if not (pv as Node3D).visible:
				_fail("FAUNA VILLAGGIO: di giorno le pecore devono essere visibili")
		for cv in cinghiali:
			if (cv as Node3D).visible or (cv as Node3D).is_physics_processing():
				_fail("FAUNA VILLAGGIO: di giorno i cinghiali non devono esserci")
		# notte: pecore nascoste, 15 cinghiali visibili e in giro per il perimetro
		ciclo.call("imposta_tempo", 440.0)
		await _processa(10)
		await _fisica(6)
		for pv in pecore:
			if (pv as Node3D).visible or (pv as Node3D).is_physics_processing():
				_fail("FAUNA VILLAGGIO: di notte le pecore del villaggio non si devono vedere")
		for cv in cinghiali:
			if not (cv as Node3D).visible:
				_fail("FAUNA VILLAGGIO: di notte i cinghiali devono essere visibili")
			elif not (cv as Node3D).is_physics_processing():
				_fail("FAUNA VILLAGGIO: di notte i cinghiali devono muoversi")
		var pos_iniz: Array = []
		for cv in cinghiali:
			pos_iniz.append((cv as Node3D).global_position)
		await _fisica(150)
		var mossi := 0
		for i in range(cinghiali.size()):
			var cb := cinghiali[i] as AnimalActor
			var p_dopo := cb.global_position
			if p_dopo.distance_to(pos_iniz[i]) > 0.5:
				mossi += 1
			# dopo qualche secondo ogni cinghiale e' ancora lungo il proprio percorso
			var d_min := 9999.0
			for pv2 in cb.path_points:
				var pp2: Vector2 = pv2
				d_min = minf(d_min, Vector2(p_dopo.x - pp2.x, p_dopo.z - pp2.y).length())
			if d_min > 5.0:
				_fail("FAUNA VILLAGGIO: %s si e' allontanato dal proprio percorso (%.2f m)" % [String(cb.name), d_min])
		if mossi < 12:
			_fail("FAUNA VILLAGGIO: i cinghiali notturni non percorrono il proprio giro sul perimetro (mossi=%d/15)" % mossi)
		# ritorno al giorno: pecore di nuovo visibili, cinghiali nascosti
		ciclo.call("imposta_tempo", 10.0)
		await _processa(10)
		await _fisica(4)
		for pv in pecore:
			if not (pv as Node3D).visible:
				_fail("FAUNA VILLAGGIO: di giorno le pecore devono tornare visibili")
		for cv in cinghiali:
			if (cv as Node3D).visible:
				_fail("FAUNA VILLAGGIO: di giorno i cinghiali devono sparire")
	if _fails.size() == nf:
		_ok("Fauna villaggio: 6 pecore sparse nel villaggio (visibili di giorno, nascoste di notte) e 15 cinghiali notturni con 15 percorsi ad anello distinti che girano di continuo su tutto il perimetro")


func _test_fonti_nuragiche() -> void:
	var nf := _fails.size()
	var attese := {
		"FonteNuragica_Nuraghe12": Vector2(52.0, -68.0),
		"FonteNuragica_Losa": Vector2(31.0, 61.0),
		"FonteNuragica_FiumeNO": Vector2(-128.0, 128.0),
	}
	for nome in attese.keys():
		var n := _world.get_node_or_null(String(nome)) as Node3D
		if n == null:
			_fail("FONTI: manca " + String(nome))
			continue
		var mod := n.get_node_or_null("Modello") as Node3D
		if mod == null or mod.find_children("*", "MeshInstance3D", true, false).is_empty():
			_fail("FONTI: modello 3D mancante in " + String(nome))
		if n.get_node_or_null("CollisioneFonte") == null:
			_fail("FONTI: collisione mancante in " + String(nome))
		var fi := n.get_node_or_null("FonteInteragibile") as FonteNuragica
		if fi == null or not fi.is_in_group("fonti_nuragiche"):
			_fail("FONTI: interazione cliccabile mancante in " + String(nome))
		elif not fi.get_prompt().contains("+30%"):
			_fail("FONTI: prompt senza ricarica +30%% in " + String(nome))
		var att: Vector2 = attese[nome]
		var p := Vector2(n.global_position.x, n.global_position.z)
		if p.distance_to(att) > 0.5:
			_fail("FONTI: %s nella posizione sbagliata (%s)" % [String(nome), str(n.global_position)])
	# vicinanza ai luoghi richiesti
	var f12 := _world.get_node_or_null("FonteNuragica_Nuraghe12") as Node3D
	var flosa := _world.get_node_or_null("FonteNuragica_Losa") as Node3D
	var ffiume := _world.get_node_or_null("FonteNuragica_FiumeNO") as Node3D
	if f12 != null:
		var d12 := Vector2(f12.global_position.x - 62.0, f12.global_position.z - (-62.0)).length()
		if d12 < 5.0 or d12 > 18.0:
			_fail("FONTI: fonte non vicino al Nuraghe 12 (%.1f m)" % d12)
	if flosa != null:
		var dl := Vector2(flosa.global_position.x - 70.2, flosa.global_position.z - 65.0).length()
		if dl < 30.0 or dl > 46.0:
			_fail("FONTI: fonte non vicino al Nuraghe Losa (%.1f m)" % dl)
	if ffiume != null:
		# angolo nord-ovest del fiume ad anello: centro arco (-106,106), raggio 46
		var df := Vector2(ffiume.global_position.x + 106.0, ffiume.global_position.z - 106.0).length()
		if ffiume.global_position.x > -105.0 or ffiume.global_position.z < 105.0:
			_fail("FONTI: fonte non a nord-ovest (%s)" % str(ffiume.global_position))
		elif df < 20.0 or df > 39.0:
			_fail("FONTI: fonte non vicina al fiume a nord-ovest (dist=%.1f)" % df)
	# cliccando sulla fonte (pulsante MANO) il giocatore recupera +30% di energia
	if f12 != null:
		var fi12 := f12.get_node_or_null("FonteInteragibile") as FonteNuragica
		if fi12 != null:
			Ui.call("imposta_energia", 40.0)
			Ui.set("_energia_riposo_cooldown", 999.0)
			var p_f := f12.global_position + Vector3(2.6, 0.0, 0.0)
			_posa(p_f + Vector3(0.0, 0.25, 0.0), 0.0, -0.05)
			await _fisica(14)
			await _processa(8)
			Ui.call("_on_hand_button")
			await _processa(5)
			await _fisica(4)
			var e_dopo := float(Ui.call("energia_attuale"))
			if absf(e_dopo - 70.0) > 0.1:
				_fail("FONTI: cliccando sulla fonte atteso +30%% (40 -> 70%%), trovato %.2f%%" % e_dopo)
			fi12.interact()
			await _processa(2)
			if absf(float(Ui.call("energia_attuale")) - 100.0) > 0.1:
				_fail("FONTI: seconda ricarica alla fonte attesa 100%%, trovato %.2f%%" % float(Ui.call("energia_attuale")))
			fi12.interact()
			await _processa(2)
			if absf(float(Ui.call("energia_attuale")) - 100.0) > 0.1:
				_fail("FONTI: la ricarica non deve superare il 100%%")
	Ui.call("reset_energia")
	Ui.set("_energia_riposo_cooldown", 0.0)
	if _fails.size() == nf:
		_ok("Fonti nuragiche: 3 fonti in pietra 3D vicino a Nuraghe 12, Nuraghe Losa e al fiume a nord-ovest, con collisione e ricarica +30% cliccando sulla fonte (tetto 100%)")


func _test_focolari_esterni() -> void:
	var nf := _fails.size()
	var conta := 0
	for n in get_tree().get_nodes_in_group("fuochi"):
		var f := n as FaloNuragico
		if f == null:
			continue
		conta += 1
		var mod := f.get_node_or_null("ModelloFocolare") as Node3D
		if mod == null or mod.find_children("*", "MeshInstance3D", true, false).is_empty():
			_fail("FOCOLARI: modello 3D FocolareRustico mancante in " + String(f.name))
		if f.get_node_or_null("PietraFalo0") != null or f.get_node_or_null("Ciocco0") != null or f.get_node_or_null("Cenere") != null:
			_fail("FOCOLARI: vecchio focolare procedurale ancora presente in " + String(f.name))
		if f.get_node_or_null("FiammaFalo") == null or f.get_node_or_null("AccensioneTorcia") == null:
			_fail("FOCOLARI: fiamma o accensione torcia mancante in " + String(f.name))
	if conta < 13:
		_fail("FOCOLARI: attesi almeno 13 focolari esterni, trovati %d" % conta)
	if _fails.size() == nf:
		_ok("Focolari esterni: tutti i %d falo' usano il nuovo modello 3D FocolareRustico (niente PietraFalo/Ciocco/Cenere procedurali), con fiamma e accensione torcia" % conta)


func _test_salto_doppio() -> void:
	var nf := _fails.size()
	# zona aperta e pianeggiante vicino allo spawn del villaggio
	_posa(Vector3(0.0, 0.8, 16.0), 0.0, -0.05)
	await _fisica(35)
	if not _player.is_on_floor():
		_fail("salto doppio: il giocatore non e' a terra per il test (y=%.2f)" % _player.global_position.y)
		return
	var y0 := _player.global_position.y
	# salto singolo
	Input.action_press("jump")
	await _fisica(2)
	Input.action_release("jump")
	var h1 := 0.0
	for i in range(90):
		await get_tree().physics_frame
		h1 = maxf(h1, _player.global_position.y - y0)
		if i > 12 and _player.is_on_floor():
			break
	await _fisica(25)
	# doppio tocco ravvicinato: salto di altezza doppia
	y0 = _player.global_position.y
	Input.action_press("jump")
	await _fisica(2)
	Input.action_release("jump")
	await _fisica(4)
	Input.action_press("jump")
	await _fisica(2)
	Input.action_release("jump")
	var h2 := 0.0
	for i in range(140):
		await get_tree().physics_frame
		h2 = maxf(h2, _player.global_position.y - y0)
		if i > 18 and _player.is_on_floor():
			break
	await _fisica(15)
	if h1 < 0.50 or h1 > 1.15:
		_fail("salto singolo: altezza inattesa %.2f m" % h1)
	if h2 < 1.40 or h2 > 2.30:
		_fail("salto doppio: altezza inattesa %.2f m (attesa circa il doppio di %.2f)" % [h2, h1])
	if h2 < h1 * 1.55:
		_fail("salto doppio non raddoppia l'altezza (singolo %.2f m, doppio %.2f m)" % [h1, h2])
	if _fails.size() == nf:
		_ok("salto: singolo %.2f m, doppio tocco ravvicinato %.2f m (circa doppia altezza)" % [h1, h2])


func _test_casa_pastore_vita() -> void:
	var monte := _missione.call("get_monte") as Node3D
	var casa := monte.get_node_or_null("CasaPastore") as Node3D if monte != null else null
	var interno := monte.get_node_or_null("CasaPastoreInterno") as Node3D if monte != null else null
	if casa == null or interno == null:
		_fail("vita casa pastore: casa o interno mancante")
		return
	var vita := casa.get_node_or_null("VitaCasaPastore") as Node3D
	if vita == null:
		_fail("vita casa pastore: nodo VitaCasaPastore mancante")
		return
	var ciclo := _world.get_node_or_null("CicloGiornoNotte")
	if ciclo != null:
		ciclo.call("imposta_tempo", 10.0)
		await _processa(2)
	if vita.get_node_or_null("TerraZappata") != null or not vita.find_children("Solco*", "MeshInstance3D", true, false).is_empty():
		_fail("casa pastore: il riquadro marrone di terra zappata non deve esserci")
	var spec: Dictionary = monte.get("casa_pastore_spec")
	var base_y := float(spec.get("y", 0.0))
	# fumo dal tetto
	var fumo := vita.get_node_or_null("FumoCasaPastore") as CPUParticles3D
	if fumo == null or not fumo.emitting or fumo.amount < 20 or fumo.position.y < 4.0:
		_fail("casa pastore: fumo dal tetto mancante o non attivo")
	# personaggi presenti: madre con bambino e contadino (fuori e dentro casa)
	var madre := vita.get_node_or_null("MadreConBambino") as Node3D
	var cont := vita.get_node_or_null("ContadinoNuragico") as Node3D
	var madre_int := interno.get_node_or_null("MadreConBambinoInCasa") as Node3D
	var cont_int := interno.get_node_or_null("ContadinoInCasa") as Node3D
	if madre == null or cont == null or madre_int == null or cont_int == null:
		_fail("casa pastore: madre/bambino o contadino mancanti (fuori=%s/%s dentro=%s/%s)" % [str(madre != null), str(cont != null), str(madre_int != null), str(cont_int != null)])
		return
	# ripristina lo stato iniziale del contadino (il timer puo' essere scaduto
	# durante i test precedenti, piu' lunghi con il salto doppio)
	vita.set("_cont_stato", "zappa")
	vita.set("_cont_timer", 40.0)
	vita.set("_cont_parla", false)
	vita.set("_cont_bubble_timer", 0.0)
	cont.position = Vector3(-3.35, 0.04, 4.05)
	cont.rotation.y = PI
	cont.visible = true
	cont_int.visible = false
	var bubble_cont := cont.get_node_or_null("FumettoChiE") as Label3D
	if bubble_cont != null:
		bubble_cont.visible = false
	if madre_int.visible or cont_int.visible:
		_fail("casa pastore: personaggi interni visibili prima di entrare")
	var mod_cont := cont.get_node_or_null("Modello") as Node3D
	if mod_cont == null or not mod_cont.scene_file_path.contains("ContadinoZappatore"):
		_fail("casa pastore: il nuovo contadino (ContadinoZappatore.glb) non e' in uso")
	var anim_cont := cont.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_cont == null or not anim_cont.has_animation("walk") or not anim_cont.has_animation("zappa") or not anim_cont.has_animation("idle") or not anim_cont.has_animation("talk"):
		_fail("casa pastore: il contadino riggato deve avere le animazioni walk/zappa/idle/talk")
	if cont.find_children("*", "Skeleton3D", true, false).is_empty():
		_fail("casa pastore: scheletro del contadino mancante")
	# Aiuto contadino (vecchio contadino) spostato in piazza vicino agli altri
	var aiuto := _world.get_node_or_null("Personaggio_AiutoContadino") as QuestNPC
	if aiuto == null:
		_fail("aiuto contadino mancante in piazza")
	else:
		if aiuto.display_name != "Aiuto contadino":
			_fail("aiuto contadino: nome errato (%s)" % aiuto.display_name)
		if aiuto.model_scene == null or not aiuto.model_scene.resource_path.ends_with("AiutoContadino.glb"):
			_fail("aiuto contadino: modello AiutoContadino.glb non in uso")
		if aiuto.position.distance_to(Vector3(9.0, 0.0, 9.0)) > 1.6:
			_fail("aiuto contadino: non e' nel centro del villaggio (%s)" % str(aiuto.position))
	# la madre e' fuori vicino a una pecora
	var pecora_vicina := false
	for n in monte.get_children():
		if n is AnimalActor and (n as AnimalActor).animal_id == "pecora":
			if (n as Node3D).global_position.distance_to(madre.global_position) < 3.2:
				pecora_vicina = true
				break
	if not pecora_vicina:
		_fail("casa pastore: la madre con il bambino non e' vicina a una pecora")
	# il giocatore si avvicina alla madre: lei entra in casa vicino al fuoco
	# (posizione scelta per non far scattare il "Chi ÃƒÂ¨?" del contadino)
	var p_madre_loc := Vector3(1.2, 0.04, 5.3)
	var p_madre := casa.to_global(p_madre_loc)
	_posa(Vector3(p_madre.x, base_y + 0.12, p_madre.z), PI, -0.05)
	await _fisica(20)
	await _processa(6)
	if String(vita.get("_madre_stato")) == "fuori":
		_fail("casa pastore: avvicinandosi alla madre lei non parte verso casa")
	var in_casa := false
	for i in range(320):
		await get_tree().physics_frame
		if String(vita.get("_madre_stato")) == "in_casa":
			in_casa = true
			break
	if not in_casa:
		_fail("casa pastore: la madre con il bambino non e' entrata in casa (stato=%s pos=%s)" % [str(vita.get("_madre_stato")), str(madre.position)])
	elif madre.visible or not madre_int.visible:
		_fail("casa pastore: dopo l'ingresso la madre deve stare dentro casa vicino al fuoco")
	else:
		var d_fuoco := madre_int.global_position.distance_to(interno.to_global(Vector3(0.35, 0.02, 0.75)))
		if d_fuoco > 2.6:
			_fail("casa pastore: madre non vicina al fuoco (%.2f m)" % d_fuoco)
	# il contadino: avvicinandosi si gira e dice "Chi ÃƒÂ¨?"
	var p_cont := casa.to_global(Vector3(-1.45, 0.04, 4.05))
	_posa(Vector3(p_cont.x, base_y + 0.12, p_cont.z), 0.0, -0.05)
	await _fisica(25)
	await _processa(8)
	if not bool(vita.get("_cont_parla")):
		_fail("casa pastore: il contadino non reagisce all'avvicinarsi del giocatore")
	var bubble := cont.get_node_or_null("FumettoChiE") as Label3D
	if bubble == null or not bubble.visible or not bubble.text.contains("Chi"):
		_fail("casa pastore: il contadino non dice 'Chi ÃƒÂ¨?'")
	var to_p := _player.global_position - cont.global_position
	to_p.y = 0.0
	if to_p.length() > 0.4:
		var fwd := Vector3(-sin(cont.global_rotation.y), 0.0, -cos(cont.global_rotation.y))
		if fwd.dot(to_p.normalized()) < 0.4:
			_fail("casa pastore: il contadino non si gira verso il giocatore (dot=%.2f)" % fwd.dot(to_p.normalized()))
	# allontanandosi il contadino riprende; forziamo il timer: entra in casa, poi esce e torna a zappare
	var p_lont := casa.to_global(Vector3(6.2, 0.04, -2.6))
	_posa(Vector3(p_lont.x, base_y + 0.12, p_lont.z), 0.0, -0.05)
	await _fisica(25)
	await _processa(8)
	if bool(vita.get("_cont_parla")):
		_fail("casa pastore: il contadino resta a parlare anche dopo che il giocatore si e' allontanato")
	vita.set("_cont_timer", 0.05)
	var pos_c0 := cont.position
	await _fisica(25)
	if cont.position.distance_to(pos_c0) < 0.05:
		_fail("casa pastore: il contadino non cammina verso casa")
	if anim_cont != null and anim_cont.current_animation != "walk":
		_fail("casa pastore: il contadino non usa l'animazione walk mentre cammina (%s)" % anim_cont.current_animation)
	var entrato_c := false
	for i in range(420):
		await get_tree().physics_frame
		if String(vita.get("_cont_stato")) == "in_casa":
			entrato_c = true
			break
	if not entrato_c:
		_fail("casa pastore: il contadino non entra in casa (stato=%s)" % str(vita.get("_cont_stato")))
	elif cont.visible or not cont_int.visible:
		_fail("casa pastore: il contadino dentro casa non e' visibile nell'interno")
	else:
		vita.set("_cont_timer", 0.05)
		var uscito_c := false
		for i in range(460):
			await get_tree().physics_frame
			if String(vita.get("_cont_stato")) == "esce" or String(vita.get("_cont_stato")) == "zappa":
				uscito_c = true
			if String(vita.get("_cont_stato")) == "zappa" and cont.visible:
				break
		if not uscito_c or not cont.visible or cont_int.visible:
			_fail("casa pastore: il contadino non esce di casa per tornare a zappare (stato=%s)" % str(vita.get("_cont_stato")))
		else:
			_ok("casa pastore: fumo dal tetto, madre con bambino entra vicino al fuoco, contadino zappa/entra/esce e dice 'Chi ÃƒÂ¨?' avvicinandosi")


func _test_casa_notte() -> void:
	var monte := _missione.call("get_monte") as Node3D
	var casa := monte.get_node_or_null("CasaPastore") as Node3D if monte != null else null
	var interno := monte.get_node_or_null("CasaPastoreInterno") as Node3D if monte != null else null
	if casa == null or interno == null:
		_fail("casa notte: casa o interno mancanti")
		return
	var vita := casa.get_node_or_null("VitaCasaPastore") as Node3D
	if vita == null:
		_fail("casa notte: VitaCasaPastore mancante")
		return
	var cont := vita.get_node_or_null("ContadinoNuragico") as Node3D
	var cont_int := interno.get_node_or_null("ContadinoInCasa") as Node3D
	var madre_int := interno.get_node_or_null("MadreConBambinoInCasa") as Node3D
	var ciclo := _world.get_node_or_null("CicloGiornoNotte")
	if cont == null or cont_int == null or madre_int == null or ciclo == null:
		_fail("casa notte: personaggi o ciclo mancanti")
		return
	ciclo.call("imposta_tempo", 10.0)
	await _processa(3)
	vita.set("_cont_stato", "zappa")
	vita.set("_cont_timer", 30.0)
	vita.set("_cont_parla", false)
	vita.call("_cont_vel_reset")
	cont.position = Vector3(-3.35, 0.04, 4.05)
	cont.rotation.y = PI
	cont.visible = true
	cont_int.visible = false
	# madre dentro casa: animata, si muove e si gira verso il giocatore che entra
	var madre_est := vita.get_node_or_null("MadreConBambino") as Node3D
	if madre_est != null:
		madre_est.visible = false
	vita.set("_madre_stato", "in_casa")
	madre_int.visible = true
	madre_int.position = Vector3(1.45, 0.02, 1.35)
	madre_int.rotation.y = 1.071
	var anim_madre := madre_int.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_madre == null or not anim_madre.is_playing():
		_fail("casa notte: madre interna senza animazione attiva")
	var pos_m0 := madre_int.position
	interno.set("_dentro", true)
	_posa(interno.to_global(Vector3(2.9, 0.08, 1.9)), 0.0, -0.05)
	for i in range(80):
		await get_tree().physics_frame
	await _processa(10)
	var dm := madre_int.position.distance_to(pos_m0)
	var fm := Vector3(-sin(madre_int.global_rotation.y), 0.0, -cos(madre_int.global_rotation.y))
	var tp := _player.global_position - madre_int.global_position
	tp.y = 0.0
	if dm < 0.12:
		_fail("casa notte: la madre dentro casa non si muove verso il giocatore (spostata %.2f m)" % dm)
	if tp.length() > 0.4 and fm.dot(tp.normalized()) < 0.35:
		_fail("casa notte: la madre dentro casa non si gira verso il giocatore (dot=%.2f)" % fm.dot(tp.normalized()))
	if anim_madre == null or not anim_madre.is_playing():
		_fail("casa notte: madre interna non animata durante la reazione")
	interno.set("_dentro", false)
	_posa(casa.to_global(Vector3(6.0, 0.04, -2.6)), 0.0, -0.05)
	await _processa(4)
	# notte: pecore del cortile nascoste, contadino rientra e resta davanti al fuoco
	ciclo.call("imposta_tempo", 520.0)
	await _processa(4)
	if not bool(ciclo.call("e_notte")):
		_fail("casa notte: il ciclo non e' passato a notte")
	var pecore_casa: Array = []
	for nb in monte.get_children():
		if nb is AnimalActor and (nb as AnimalActor).animal_id == "pecora" and String(nb.name).begins_with("AnimaleMontagna_Pecora"):
			pecore_casa.append(nb)
	if pecore_casa.size() < 5:
		_fail("casa notte: pecore del cortile mancanti (%d)" % pecore_casa.size())
	else:
		for pvb in pecore_casa:
			if (pvb as Node3D).visible:
				_fail("casa notte: di notte le pecore del cortile non devono vedersi")
				break
	var entrato_notte := false
	for i in range(480):
		await get_tree().physics_frame
		if String(vita.get("_cont_stato")) == "in_casa":
			entrato_notte = true
			break
	if not entrato_notte:
		_fail("casa notte: di notte il contadino non rientra in casa (stato=%s)" % str(vita.get("_cont_stato")))
	elif cont.visible or not cont_int.visible:
		_fail("casa notte: di notte il contadino deve stare dentro casa, non fuori")
	else:
		var d_f := cont_int.position.distance_to(Vector3(0.35, 0.02, 0.75))
		if d_f > 2.8:
			_fail("casa notte: di notte il contadino non e' davanti al fuoco (%.2f m)" % d_f)
		await _fisica(40)
		if String(vita.get("_cont_stato")) != "in_casa" or not cont_int.visible:
			_fail("casa notte: di notte il contadino esce dalla casa")
		interno.set("_dentro", true)
		_posa(interno.to_global(Vector3(1.9, 0.08, 1.5)), 0.0, -0.05)
		for i in range(45):
			await get_tree().physics_frame
		await _processa(6)
		var fc := Vector3(-sin(cont_int.global_rotation.y), 0.0, -cos(cont_int.global_rotation.y))
		var tc := _player.global_position - cont_int.global_position
		tc.y = 0.0
		if tc.length() > 0.4 and fc.dot(tc.normalized()) < 0.35:
			_fail("casa notte: di notte il contadino non si gira verso il giocatore entrato (dot=%.2f)" % fc.dot(tc.normalized()))
		interno.set("_dentro", false)
		_posa(casa.to_global(Vector3(6.0, 0.04, -2.6)), 0.0, -0.05)
	# mattino: le pecore tornano visibili e il contadino esce
	ciclo.call("imposta_tempo", 10.0)
	await _processa(4)
	for pvb in pecore_casa:
		if not (pvb as Node3D).visible:
			_fail("casa notte: di giorno le pecore del cortile devono essere visibili")
			break
	var uscito_notte := false
	for i in range(520):
		await get_tree().physics_frame
		if (String(vita.get("_cont_stato")) == "esce" or String(vita.get("_cont_stato")) == "zappa") and cont.visible and not cont_int.visible:
			uscito_notte = true
			break
	if not uscito_notte:
		_fail("casa notte: al mattino il contadino non esce di casa (stato=%s)" % str(vita.get("_cont_stato")))
	else:
		_ok("casa notte: madre interna animata e reattiva verso il giocatore, contadino resta dentro davanti al fuoco e si gira verso chi entra, pecore del cortile nascoste di notte e presenti di giorno")
	# ripristino stato per i test successivi
	vita.set("_cont_stato", "zappa")
	vita.set("_cont_timer", 30.0)
	vita.call("_cont_vel_reset")
	cont.position = Vector3(-3.35, 0.04, 4.05)
	cont.rotation.y = PI
	cont.visible = true
	cont_int.visible = false
	vita.set("_madre_stato", "fuori")
	madre_int.visible = false
	if madre_est != null:
		madre_est.visible = true
		madre_est.position = Vector3(-1.35, 0.04, 5.05)
	await _processa(3)


func _test_casa_pastore_interno() -> void:
	var monte := _missione.call("get_monte") as Node3D
	if monte == null:
		_fail("casa pastore interno: monte mancante")
		return
	var interno := monte.get_node_or_null("CasaPastoreInterno") as Node3D
	if interno == null:
		_fail("interno visitabile della casa del pastore mancante")
		return
	# contenuti dell'interno (focolare, pilastro dipinto, panche, mensole, luci)
	if interno.get_node_or_null("PilastroTronco") == null:
		_fail("casa pastore interno: pilastro centrale mancante")
	if interno.get_node_or_null("LuceFocolare") == null:
		_fail("casa pastore interno: luce del focolare mancante")
	# nuovi 6 oggetti 3D (Replicate da Desktop\oggetti) dentro la casa
	for nome_ogg in ["FocolareNuragico", "BauleLegnoBronzo", "VasoGrandeTerracotta",
			"VasoDecoratoTerracotta", "MacinaGranito", "TelaioLegno"]:
		var ogg := interno.get_node_or_null(nome_ogg) as Node3D
		if ogg == null:
			_fail("casa pastore interno: oggetto mancante " + nome_ogg)
		elif ogg.find_children("*", "MeshInstance3D", true, false).is_empty():
			_fail("casa pastore interno: oggetto senza mesh " + nome_ogg)
	# niente piu' oggetti bianchi/procedurali del passato
	for vecchio in ["PietraFocolare*", "CenereFocolare", "Pentola*", "PellePanca", "VasoMensola*",
			"Cesta*", "CiotolaLegno", "FascioErbe", "StuoiaPaglia", "Anfora*"]:
		if not interno.find_children(vecchio, "", true, false).is_empty():
			_fail("casa pastore interno: vecchio oggetto procedurale ancora presente: " + vecchio)
	if interno.find_children("*Panca*", "MeshInstance3D", true, false).size() < 6:
		_fail("casa pastore interno: panche in legno mancanti")
	if interno.find_children("FiammaFocolare*", "MeshInstance3D", true, false).size() < 2:
		_fail("casa pastore interno: fiamme del focolare mancanti")
	# due tavoli, cibo poggiato e raccoglibile, giaciglio, tessitrice, vasi in angolo
	for nome_t in ["TavoloNuragico", "TavolinoRustico", "Giaciglio"]:
		var tn := interno.get_node_or_null(nome_t) as Node3D
		if tn == null or tn.find_children("*", "MeshInstance3D", true, false).is_empty():
			_fail("casa pastore interno: tavolo/giaciglio mancante o senza mesh: " + nome_t)
	var cibi_att: Array = [["CiboTavolo_Banchetto", "banchetto"],
		["CiboTavolo_Pagnotta", "pagnotta"],
		["CiboTavolo_Borraccia", "borraccia"],
		["CiboTavolo_Formaggio", "formaggio"]]
	for cv in cibi_att:
		var co: Array = cv
		var tn := interno.get_node_or_null(String(co[0]))
		var tc := tn as ToolComponent
		if tc == null:
			_fail("casa pastore interno: cibo raccoglibile mancante: " + String(co[0]))
			continue
		if tc.tool_id != String(co[1]):
			_fail("casa pastore interno: cibo %s con tool_id errato (%s)" % [String(co[0]), tc.tool_id])
		if not ToolCatalog.exists(String(co[1])):
			_fail("casa pastore interno: cibo %s assente da Strumenti e inventario (ToolCatalog)" % String(co[1]))
		else:
			var info_c: Dictionary = ToolCatalog.get_tool(String(co[1]))
			var ic := str(info_c.get("icon", ""))
			var mp := str(info_c.get("model", ""))
			if ic == "" or not ResourceLoader.exists(ic) or mp == "" or not ResourceLoader.exists(mp):
				_fail("casa pastore interno: icona o modello del cibo %s mancanti" % String(co[1]))
		if tc.find_children("*", "MeshInstance3D", true, false).is_empty():
			_fail("casa pastore interno: cibo %s senza modello 3D poggiato sul tavolo" % String(co[0]))
		var p_c := tc.position
		var sul_grande := p_c.x > 1.4 and p_c.x < 3.5 and p_c.z > -1.1 and p_c.z < 0.05 and p_c.y >= 0.80
		var sul_piccolo := p_c.x > -2.4 and p_c.x < -1.1 and p_c.z > 0.8 and p_c.z < 2.1 and p_c.y >= 0.70
		if not sul_grande and not sul_piccolo:
			_fail("casa pastore interno: cibo %s non poggiato sopra un tavolo (%s)" % [String(co[0]), str(p_c)])
	var tess := interno.get_node_or_null("TessitriceAlTelaio") as Node3D
	if tess == null:
		_fail("casa pastore interno: tessitrice al telaio mancante")
	else:
		var tess_mod := tess.get_node_or_null("Modello") as Node3D
		if tess_mod == null or not tess_mod.scene_file_path.ends_with("Tessitrice_sarda_rig.glb"):
			_fail("casa pastore interno: modello riggato Tessitrice_sarda_rig.glb non in uso")
		var anim_t := tess.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if anim_t == null or not anim_t.has_animation("tessere"):
			_fail("casa pastore interno: animazione tessere della tessitrice mancante")
		elif not anim_t.is_playing() or anim_t.current_animation != "tessere":
			_fail("casa pastore interno: la tessitrice non sta tessendo al telaio (%s)" % anim_t.current_animation)
		var telao := interno.get_node_or_null("TelaioLegno") as Node3D
		if telao != null:
			var dtel := Vector2(tess.position.x - telao.position.x, tess.position.z - telao.position.z).length()
			if dtel > 1.6:
				_fail("casa pastore interno: tessitrice troppo lontana dal telaio (%.2f m)" % dtel)
			var ft := Vector3(-sin(tess.global_rotation.y), 0.0, -cos(tess.global_rotation.y))
			var vt := telao.global_position - tess.global_position
			vt.y = 0.0
			if vt.length() > 0.05 and ft.dot(vt.normalized()) < 0.7:
				_fail("casa pastore interno: la tessitrice non e' rivolta verso il telaio (dot=%.2f)" % ft.dot(vt.normalized()))
	for i in range(1, 6):
		var vn := interno.get_node_or_null("VasoAngolo%d" % i) as Node3D
		if vn == null or vn.find_children("*", "MeshInstance3D", true, false).is_empty():
			_fail("casa pastore interno: vaso angolo %d mancante o senza mesh" % i)
		elif not (vn.position.x < -2.4 and vn.position.z > 1.7):
			_fail("casa pastore interno: vaso angolo %d non nell'angolo sud-ovest (%s)" % [i, str(vn.position)])
	var giac := interno.get_node_or_null("GiaciglioInteragibile") as Giaciglio
	if giac == null:
		_fail("casa pastore interno: giaciglio interagibile mancante")
	var ciclo := _world.get_node_or_null("CicloGiornoNotte")
	if giac != null and ciclo != null:
		Ui.call("imposta_energia", 20.0)
		ciclo.call("imposta_tempo", 520.0)
		await _processa(3)
		giac.call("interact")
		await _processa(3)
		if bool(ciclo.call("e_notte")):
			_fail("casa pastore interno: dormendo sul giaciglio di notte non si arriva al mattino")
		if absf(float(Ui.call("energia_attuale")) - 100.0) > 0.05:
			_fail("casa pastore interno: dormendo sul giaciglio l'energia deve tornare al 100%% (trovato %.2f%%)" % float(Ui.call("energia_attuale")))
		ciclo.call("imposta_tempo", 10.0)
		await _processa(2)
	# il giocatore cammina fino alla porta esterna e entra
	var ex := float(interno.get("esterno_x"))
	var ez := float(interno.get("esterno_z"))
	var ey := float(interno.get("esterno_y"))
	var fx := float(interno.get("esterno_fx"))
	var fz := float(interno.get("esterno_fz"))
	var fl := sqrt(fx * fx + fz * fz)
	if fl > 0.001:
		fx /= fl
		fz /= fl
	var pos_fuori := Vector3(ex + fx * 1.9, ey + 0.12, ez + fz * 1.9)
	_posa(pos_fuori, atan2(fx, fz), -0.05)
	await _fisica(14)
	await _processa(6)
	Input.action_press("move_forward")
	var entrato := false
	for i in range(120):
		await get_tree().physics_frame
		if bool(interno.get("_dentro")):
			entrato = true
			break
	Input.action_release("move_forward")
	await _fisica(8)
	await _processa(4)
	if not entrato:
		_fail("casa pastore: avvicinandosi alla porta non si entra (pos=%s)" % str(_player.global_position))
		return
	if not bool(interno.call("contiene_player", _player.global_position)):
		_fail("casa pastore: dopo l'ingresso il giocatore non e' dentro l'interno (pos=%s)" % str(_player.global_position))
	if not bool(_player.get("prima_persona")):
		_fail("casa pastore interno: il giocatore non e' in prima persona")
	# trasparenza della porta vicino all'uscita e raccolta del cibo in inventario
	await _processa(4)
	var mat_porta := interno.get("_mat_luce_porta") as StandardMaterial3D
	var pan_porta := interno.get("_pannello_porta") as MeshInstance3D
	if mat_porta == null or pan_porta == null:
		_fail("casa pastore interno: pannello porta mancante")
	else:
		var lp_in := interno.to_local(_player.global_position)
		if lp_in.z > 1.5 and mat_porta.albedo_color.a > 0.40 and pan_porta.visible:
			_fail("casa pastore interno: pannello porta non trasparente vicino all'uscita (alpha=%.2f)" % mat_porta.albedo_color.a)
	for cv in cibi_att:
		var co: Array = cv
		var tc := interno.get_node_or_null(String(co[0])) as ToolComponent
		if tc != null and not tc.taken:
			tc.call("interact")
			await _processa(2)
			if not GameState.has_tool(String(co[1])):
				_fail("casa pastore interno: il cibo %s non e' stato inserito in Strumenti e inventario" % String(co[0]))
	Ui.call("open_inventory")
	await _processa(3)
	for cv in cibi_att:
		var co: Array = cv
		if GameState.has_tool(String(co[1])):
			var griglia := Ui.get("_inventory_grid") as Node
			if griglia == null or griglia.get_node_or_null("Slot_" + String(co[1])) == null:
				_fail("casa pastore interno: slot inventario mancante per il cibo %s" % String(co[1]))
	Ui.call("close_inventory")
	await _processa(2)
	# recupero energia selezionando un cibo in Strumenti e inventario (+70%)
	Ui.call("imposta_energia", 15.0)
	Ui.call("open_inventory")
	await _processa(3)
	var griglia_cibo := Ui.get("_inventory_grid") as Node
	var slot_pag := griglia_cibo.get_node_or_null("Slot_pagnotta") as Button if griglia_cibo != null else null
	if slot_pag == null:
		_fail("ENERGIA cibo: slot pagnotta non trovato in inventario")
	else:
		slot_pag.emit_signal("pressed")
		await _processa(3)
		var ep := float(Ui.call("energia_attuale"))
		if absf(ep - 85.0) > 0.05:
			_fail("ENERGIA cibo: selezionando la pagnotta attesa energia 85%%, trovato %.2f%%" % ep)
		if GameState.has_tool("pagnotta"):
			_fail("ENERGIA cibo: la pagnotta consumata deve sparire da Strumenti e inventario")
		elif griglia_cibo != null:
			var slot_dopo := griglia_cibo.get_node_or_null("Slot_pagnotta")
			if slot_dopo == null:
				_fail("ENERGIA cibo: slot pagnotta mancante in inventario dopo il consumo")
			else:
				var mostra_non_posseduto := false
				for ch in slot_dopo.get_children():
					if ch is Label and ((ch as Label).text.contains("???") or (ch as Label).text.contains("Non posseduto")):
						mostra_non_posseduto = true
				if not mostra_non_posseduto:
					_fail("ENERGIA cibo: lo slot pagnotta mostra ancora posseduto dopo il consumo")
	Ui.call("imposta_energia", 80.0)
	Ui.call("_equip_from_inventory", "formaggio")
	await _processa(3)
	var ef := float(Ui.call("energia_attuale"))
	if absf(ef - 100.0) > 0.05:
		_fail("ENERGIA cibo: il recupero non deve superare il 100%% (trovato %.2f%%)" % ef)
	Ui.call("_equip_from_inventory", "banchetto")
	await _processa(2)
	if not GameState.has_tool("banchetto"):
		_fail("ENERGIA cibo: il banchetto non doveva essere consumato con energia al 100%%")
	Ui.call("reset_energia")
	# uscita camminando verso la porta interna (attesa fine cooldown ingresso)
	await _fisica(45)
	var loc := interno.to_local(_player.global_position)
	var p_uscita := interno.to_global(Vector3(2.6, 0.08, 2.85))
	_posa(p_uscita, 0.0, 0.0)
	await _fisica(10)
	await _processa(8)
	if bool(interno.get("_dentro")):
		_fail("casa pastore interno: avvicinandosi alla porta non si esce (loc=%s)" % str(loc))
	else:
		var d_us := Vector2(_player.global_position.x - ex, _player.global_position.z - ez).length()
		if d_us < 0.7 or d_us > 2.2:
			_fail("casa pastore interno: uscita non davanti alla porta (d=%.2f m)" % d_us)
		if bool(_player.get("prima_persona")):
			_fail("casa pastore interno: uscendo non torna la vista preferita")
		_ok("casa pastore: interno visitabile con focolare, pilastro dipinto, panche e mensole; ingresso e uscita dalla porta funzionanti")


func _test_trasparenza_uscite() -> void:
	var monte := _missione.call("get_monte") as Node3D
	if monte == null:
		_fail("trasparenza uscite: monte mancante")
		return
	var nf := _fails.size()
	# sospende la logica della missione durante i teletrasporti di verifica
	_missione.set_process(false)
	_missione.set_physics_process(false)
	var d1 := monte.find_child("DomusInterno", true, false) as Node3D
	var d2 := monte.find_child("DomusInternoInizio", true, false) as Node3D
	if d1 == null or d2 == null:
		_fail("trasparenza domus: interni delle domus mancanti (%s/%s)" % [str(d1 != null), str(d2 != null)])
	else:
		var pan := d1.get_node_or_null("PannelloUscitaTunnel") as MeshInstance3D
		if pan == null or not (pan.material_override is StandardMaterial3D):
			_fail("trasparenza domus: pannello uscita tunnel mancante in DomusInterno")
		else:
			var mat := pan.material_override as StandardMaterial3D
			if mat.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA:
				_fail("trasparenza domus: pannello uscita tunnel di DomusInterno non trasparente")
			# niente logica di ingresso durante la verifica del pannello
			d1.set_process(false)
			_posa(d1.to_global(Vector3(-2.3, 0.2, 5.4)), 0.0, 0.0)
			d1.call("_aggiorna_pannello_uscita")
			await _processa(2)
			if mat.albedo_color.a > 0.25:
				_fail("trasparenza domus: DomusInterno uscita tunnel non trasparente vicino (alpha=%.2f)" % mat.albedo_color.a)
			_posa(d1.to_global(Vector3(-2.3, 0.2, 2.0)), 0.0, 0.0)
			d1.call("_aggiorna_pannello_uscita")
			await _processa(2)
			if mat.albedo_color.a < 0.8:
				_fail("trasparenza domus: DomusInterno uscita tunnel troppo trasparente lontano (alpha=%.2f)" % mat.albedo_color.a)
			d1.set_process(true)
		var pan2 := d2.get_node_or_null("PannelloUscitaTunnel") as MeshInstance3D
		if pan2 == null or not (pan2.material_override is StandardMaterial3D):
			_fail("trasparenza domus: pannello uscita tunnel mancante in DomusInternoInizio")
		else:
			var mat2 := pan2.material_override as StandardMaterial3D
			d2.set_process(false)
			_posa(d2.to_global(Vector3(-4.9, 0.2, 2.6)), 0.0, 0.0)
			d2.call("_aggiorna_pannello_uscita")
			await _processa(2)
			if mat2.albedo_color.a > 0.25:
				_fail("trasparenza domus: DomusInternoInizio uscita tunnel non trasparente vicino (alpha=%.2f)" % mat2.albedo_color.a)
			_posa(d2.to_global(Vector3(-2.0, 0.2, 2.6)), 0.0, 0.0)
			d2.call("_aggiorna_pannello_uscita")
			await _processa(2)
			if mat2.albedo_color.a < 0.8:
				_fail("trasparenza domus: DomusInternoInizio uscita tunnel troppo trasparente lontano (alpha=%.2f)" % mat2.albedo_color.a)
			d2.set_process(true)
	_posa(Vector3(0.0, 0.3, 16.0), PI, -0.05)
	await _processa(2)
	_missione.set_process(true)
	_missione.set_physics_process(true)
	if _fails.size() == nf:
		_ok("trasparenza uscite: i pannelli dei tunnel delle domus diventano trasparenti avvicinandosi all'uscita")


func _test_nuraghe_visitabile() -> void:
	var nf := _fails.size()
	var nuraghe := _world.get_node_or_null("Nuraghe") as StaticBody3D
	if nuraghe == null:
		_fail("nuraghe monotorre mancante")
		return
	var interno := nuraghe.get_node_or_null("NuragheInterno") as Node3D
	if interno == null:
		_fail("nuraghe monotorre: interno visitabile mancante")
		return
	var modello := interno.get_node_or_null("Modello") as Node3D
	if modello == null:
		_fail("nuraghe monotorre: modello interno mancante")
		return
	if not modello.scene_file_path.ends_with("NuragheInterno_v01.glb"):
		_fail("nuraghe monotorre: modello interno inatteso (%s)" % modello.scene_file_path)
	var terrazza := interno.get_node_or_null("Terrazza") as Node3D
	if terrazza == null:
		_fail("nuraghe monotorre: terrazza sommitale mancante")
		return
	if not terrazza.scene_file_path.ends_with("NuragheTerrazza_v01.glb"):
		_fail("nuraghe monotorre: modello terrazza inatteso (%s)" % terrazza.scene_file_path)
	if terrazza.position.y < 40.0:
		_fail("nuraghe monotorre: terrazza non in cima alla torre (y=%.2f)" % terrazza.position.y)
	var tris := 0
	var materiali := {}
	var verts_pietre := 0
	var verts_terrazza := 0
	for radice in [modello, terrazza]:
		for n in (radice as Node3D).find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi == null or mi.mesh == null or not (mi.mesh is ArrayMesh):
				continue
			for s in range(mi.mesh.get_surface_count()):
				var idx = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
				if idx != null:
					tris += int((idx as PackedInt32Array).size() / 3)
				var mat := mi.mesh.surface_get_material(s)
				if mat != null:
					materiali[mat.resource_name] = true
				var nv: int = int(mi.mesh.surface_get_array_len(s))
				if String(mi.name) == "Pietre":
					verts_pietre += nv
				if String(mi.name).begins_with("Terrazza"):
					verts_terrazza += nv
	for richiesto in ["PietraA", "PietraB", "PietraC", "PietraD", "Terra", "MuroScuro"]:
		if not materiali.has(richiesto):
			_fail("nuraghe monotorre: materiale interno mancante: " + richiesto)
	if tris < 30000:
		_fail("nuraghe monotorre: interno troppo povero di geometria (%d triangoli)" % tris)
	if verts_pietre < 15000:
		_fail("nuraghe monotorre: muratura a conci incompleta (%d vertici)" % verts_pietre)
	if verts_terrazza < 3000:
		_fail("nuraghe monotorre: terrazza sommitale incompleta (%d vertici)" % verts_terrazza)
	for nome in ["FinestraCielo", "FondoPorta", "TettoScala", "FeritoiaScala", "FondoScala",
			"LuceFinestra", "LucePorta", "LuceRiempimento", "LuceScala", "LuceScalaBassa",
			"CollisioneNuragheInterno", "CollisioneTerrazza"]:
		if interno.get_node_or_null(nome) == null:
			_fail("nuraghe monotorre: elemento interno mancante: " + nome)
	if terrazza.get_node_or_null("FondoPortaTerrazza") == null:
		_fail("nuraghe monotorre: fondo scuro del portale della terrazza mancante")
	if not interno.is_in_group("limite_camera_domus"):
		_fail("nuraghe monotorre: interno non registrato per la telecamera")
	var ha_cilindro := false
	var n_box := 0
	for cs_v in nuraghe.get_children():
		if cs_v is CollisionShape3D and (cs_v as CollisionShape3D).shape is CylinderShape3D:
			ha_cilindro = true
		if cs_v is CollisionShape3D and (cs_v as CollisionShape3D).shape is BoxShape3D:
			n_box += 1
	if ha_cilindro or n_box < 10:
		_fail("nuraghe monotorre: collisione esterna non ad anello con varco (box=%d)" % n_box)
	# ingresso: avvicinandosi alla porta si entra nell'interno
	var ex := float(interno.get("esterno_x"))
	var ez := float(interno.get("esterno_z"))
	var ey := float(interno.get("esterno_y"))
	var fx := float(interno.get("esterno_fx"))
	var fz := float(interno.get("esterno_fz"))
	var davanti := Vector3(ex + fx * 0.12, ey + 0.06, ez + fz * 0.12)
	_posa(davanti, 0.0, -0.05)
	interno.set("_cooldown", 0.0)
	await _fisica(4)
	await _processa(4)
	if not bool(interno.get("_dentro")) or String(interno.get("_modo")) != "camera":
		_fail("nuraghe monotorre: ingresso non attivato davanti alla porta")
		return
	if _player.global_position.y > ey - 5.0:
		_fail("nuraghe monotorre: il giocatore non e' stato portato nell'interno (y=%.2f)" % _player.global_position.y)
	if not bool(interno.call("contiene_player", _player.global_position)):
		_fail("nuraghe monotorre: contiene_player falso dentro la camera")
	if not bool(_player.get("prima_persona")):
		_fail("nuraghe monotorre: camera non passata in prima persona all'ingresso")
	# trasparenza del pannello dell'uscita: vicino alla porta sparisce, lontano e' opaco
	var fp_nur := interno.get_node("FondoPorta") as MeshInstance3D
	var fp_mat := fp_nur.material_override as StandardMaterial3D
	_player.global_position = interno.to_global(Vector3(0.0, 0.12, 2.05))
	_player.velocity = Vector3.ZERO
	await _processa(2)
	if fp_mat != null and fp_mat.albedo_color.a > 0.25:
		_fail("nuraghe monotorre: pannello FondoPorta non trasparente vicino all'uscita (alpha=%.2f)" % fp_mat.albedo_color.a)
	_player.global_position = interno.to_global(Vector3(0.0, 0.12, 0.0))
	await _processa(2)
	if fp_mat != null and fp_mat.albedo_color.a < 0.8:
		_fail("nuraghe monotorre: pannello FondoPorta non opaco lontano dall'uscita (alpha=%.2f)" % fp_mat.albedo_color.a)
	# raccolta della tavola e della pagnotta nella camera del nuraghe monotorre
	for id_og in ["tavola", "pagnotta"]:
		var og_c := interno.get_node_or_null("OggettoNuraghe_" + id_og) as ToolComponent
		if og_c == null:
			_fail("nuraghe monotorre: oggetto mancante nella camera: " + id_og)
			continue
		_posa(interno.to_global(og_c.position + Vector3(0.55, 0.20, 0.55)), 0.0, -0.10)
		await _fisica(8)
		await _processa(5)
		for k in range(8):
			Ui.call("_on_hand_button")
			await _processa(3)
			if GameState.has_tool(id_og):
				break
		if not GameState.has_tool(id_og):
			_fail("nuraghe monotorre: %s non raccolta nella camera" % id_og)
	# salita a piedi lungo la scala fino alla terrazza sommitale
	interno.set("_cooldown", 0.0)
	_posa(interno.to_global(Vector3(0.0, 0.12, -1.75)), 0.0, 0.0)
	await _fisica(3)
	Input.action_press("move_forward")
	var salito := false
	for i in range(520):
		await get_tree().physics_frame
		if String(interno.get("_modo")) == "terrazza":
			salito = true
			break
	Input.action_release("move_forward")
	if not salito:
		_fail("nuraghe monotorre: il giocatore non riesce a salire la scala fino in cima (pos=%s modo=%s)" % [str(_player.global_position), String(interno.get("_modo"))])
	else:
		if _player.global_position.y < 12.5:
			_fail("nuraghe monotorre: terrazza non in cima alla torre (y giocatore=%.2f)" % _player.global_position.y)
		if bool(interno.call("contiene_player", _player.global_position)):
			_fail("nuraghe monotorre: la terrazza non deve essere trattata come ambiente chiuso")
		if not bool(_player.get("prima_persona")):
			_fail("nuraghe monotorre: camera non in prima persona sulla terrazza")
	# discesa dalla terrazza: dal portale si torna sul pianerottolo della scala
	interno.set("_cooldown", 0.0)
	_player.global_position = terrazza.to_global(Vector3(0.0, 0.14, -3.12))
	_player.velocity = Vector3.ZERO
	await _processa(5)
	if String(interno.get("_modo")) != "camera":
		_fail("nuraghe monotorre: discesa dalla terrazza non attivata (modo=%s)" % String(interno.get("_modo")))
	else:
		var y_arrivo := _player.global_position.y
		if y_arrivo < -26.5 or y_arrivo > -24.0:
			_fail("nuraghe monotorre: il giocatore non e' sul pianerottolo della scala (y=%.2f)" % y_arrivo)
		await _fisica(12)
		if _player.global_position.y < -26.5:
			_fail("nuraghe monotorre: il pianerottolo della scala non sostiene il giocatore (y=%.2f)" % _player.global_position.y)
	# uscita dalla porta verso l'esterno
	interno.set("_cooldown", 0.0)
	_player.global_position = interno.to_global(Vector3(0.0, 0.12, 2.30))
	_player.velocity = Vector3.ZERO
	await _processa(5)
	if String(interno.get("_modo")) != "fuori":
		_fail("nuraghe monotorre: uscita non attivata davanti alla porta (modo=%s)" % String(interno.get("_modo")))
	elif _player.global_position.y < ey - 3.0:
		_fail("nuraghe monotorre: il giocatore non e' tornato fuori (y=%.2f)" % _player.global_position.y)
	else:
		var dist_uscita := Vector2(_player.global_position.x - ex, _player.global_position.z - ez).length()
		if dist_uscita > 2.4:
			_fail("nuraghe monotorre: uscita troppo lontana dalla porta (%.2f m)" % dist_uscita)
		if bool(_player.get("prima_persona")):
			_fail("nuraghe monotorre: camera ancora in prima persona dopo l'uscita")
	# luci: di giorno acceso, di notte buio (serve la torcia)
	var ciclo := _world.get_node_or_null("CicloGiornoNotte")
	if ciclo != null:
		ciclo.call("imposta_tempo", 10.0)
		await _processa(5)
		var lf := interno.get_node_or_null("LuceFinestra") as SpotLight3D
		var lr := interno.get_node_or_null("LuceRiempimento") as OmniLight3D
		var ls := interno.get_node_or_null("LuceScala") as SpotLight3D
		if lf == null or lf.light_energy < 2.0 or lr == null or lr.light_energy < 0.3:
			_fail("nuraghe monotorre: luci diurne troppo deboli")
		if ls == null or ls.light_energy < 2.0:
			_fail("nuraghe monotorre: luce della scala troppo debole di giorno")
		ciclo.call("imposta_tempo", 440.0)
		await _processa(5)
		if lf != null and lf.light_energy > 0.5:
			_fail("nuraghe monotorre: luce finestrino ancora accesa di notte")
		if lr != null and lr.light_energy > 0.1:
			_fail("nuraghe monotorre: luce di riempimento accesa di notte")
		if ls != null and ls.light_energy > 0.5:
			_fail("nuraghe monotorre: luce della scala ancora accesa di notte")
		ciclo.call("imposta_tempo", 10.0)
		await _processa(4)
	if _fails.size() == nf:
		_ok("nuraghe monotorre visitabile: camera a tholos fedele con lastre, portale, finestrino e nicchie; scala salibile fino alla terrazza sommitale con panorama; discesa, uscita e luce giorno/notte")


func _test_nuraghe_monotorre_cloni() -> void:
	var nf := _fails.size()
	await _verifica_clone_monotorre("Nuraghe2", 11.16 * 1.3)
	await _verifica_clone_monotorre("Nuraghe12", 14.15 * 1.3)
	if _fails.size() == nf:
		_ok("nuraghi monotorre 2 e 12: stesso interno visitabile del monotorre (camera, lastre, scala, terrazza con panorama, ingresso/uscita e luci)")


func _verifica_clone_monotorre(nome: String, sommita_attesa: float) -> void:
	var n := _world.get_node_or_null(nome) as StaticBody3D
	if n == null:
		_fail("clone monotorre: %s mancante" % nome)
		return
	var interno := n.get_node_or_null("NuragheInterno") as Node3D
	if interno == null:
		_fail("clone monotorre: %s senza NuragheInterno" % nome)
		return
	var modello := interno.get_node_or_null("Modello") as Node3D
	if modello == null or not modello.scene_file_path.ends_with("NuragheInterno_v01.glb"):
		_fail("clone monotorre: %s modello camera inatteso" % nome)
	var terrazza := interno.get_node_or_null("Terrazza") as Node3D
	if terrazza == null or not terrazza.scene_file_path.ends_with("NuragheTerrazza_v01.glb"):
		_fail("clone monotorre: %s terrazza inattesa" % nome)
		return
	if terrazza.get_node_or_null("FondoPortaTerrazza") == null:
		_fail("clone monotorre: %s fondo portale terrazza mancante" % nome)
	if absf(float(interno.get("sommita_altezza")) - sommita_attesa) > 0.6:
		_fail("clone monotorre: %s quota sommitÃ  errata (%.2f attesa %.2f)" % [nome, float(interno.get("sommita_altezza")), sommita_attesa])
	var ha_cil := false
	var n_box := 0
	for cs_v in n.get_children():
		if cs_v is CollisionShape3D and (cs_v as CollisionShape3D).shape is CylinderShape3D:
			ha_cil = true
		if cs_v is CollisionShape3D and (cs_v as CollisionShape3D).shape is BoxShape3D:
			n_box += 1
	if ha_cil or n_box < 10:
		_fail("clone monotorre: %s collisione esterna non ad anello (box=%d)" % [nome, n_box])
	if interno.get_node_or_null("CollisioneTerrazza") == null or interno.get_node_or_null("CollisioneNuragheInterno") == null:
		_fail("clone monotorre: %s collisioni interne mancanti" % nome)
	var ex := float(interno.get("esterno_x"))
	var ez := float(interno.get("esterno_z"))
	var ey := float(interno.get("esterno_y"))
	var fx := float(interno.get("esterno_fx"))
	var fz := float(interno.get("esterno_fz"))
	_posa(Vector3(ex + fx * 0.12, ey + 0.06, ez + fz * 0.12), 0.0, -0.05)
	interno.set("_cooldown", 0.0)
	await _fisica(4)
	await _processa(4)
	if String(interno.get("_modo")) != "camera":
		_fail("clone monotorre: %s ingresso non attivato (modo=%s)" % [nome, String(interno.get("_modo"))])
		return
	if _player.global_position.y > ey - 10.0:
		_fail("clone monotorre: %s giocatore non nell'interno" % nome)
	# cima della scala -> terrazza sommitale
	interno.set("_cooldown", 0.0)
	_player.global_position = interno.to_global(Vector3(0.0, 4.75 + 0.08, -(11.90 - 0.35)))
	_player.velocity = Vector3.ZERO
	await _processa(5)
	if String(interno.get("_modo")) != "terrazza":
		_fail("clone monotorre: %s passaggio alla terrazza non attivato (modo=%s)" % [nome, String(interno.get("_modo"))])
		return
	if absf(_player.global_position.y - sommita_attesa) > 1.2:
		_fail("clone monotorre: %s terrazza a quota errata (y=%.2f attesa=%.2f)" % [nome, _player.global_position.y, sommita_attesa])
	if bool(interno.call("contiene_player", _player.global_position)):
		_fail("clone monotorre: %s terrazza trattata come ambiente chiuso" % nome)
	if not bool(_player.get("prima_persona")):
		_fail("clone monotorre: %s terrazza non in prima persona" % nome)
	# discesa dalla terrazza al pianerottolo
	interno.set("_cooldown", 0.0)
	_player.global_position = terrazza.to_global(Vector3(0.0, 0.14, -3.12))
	_player.velocity = Vector3.ZERO
	await _processa(5)
	if String(interno.get("_modo")) != "camera":
		_fail("clone monotorre: %s discesa non attivata" % nome)
	elif _player.global_position.y < ey - 28.0 or _player.global_position.y > ey - 22.0:
		_fail("clone monotorre: %s non sul pianerottolo dopo la discesa (y=%.2f)" % [nome, _player.global_position.y])
	# uscita dalla porta
	interno.set("_cooldown", 0.0)
	_player.global_position = interno.to_global(Vector3(0.0, 0.12, 2.30))
	_player.velocity = Vector3.ZERO
	await _processa(5)
	if String(interno.get("_modo")) != "fuori":
		_fail("clone monotorre: %s uscita non attivata" % nome)
	elif _player.global_position.y < ey - 3.0:
		_fail("clone monotorre: %s giocatore non tornato fuori" % nome)
	elif bool(_player.get("prima_persona")):
		_fail("clone monotorre: %s prima persona residua dopo l'uscita" % nome)


func _test_nuraghe_complessi() -> void:
	var nf := _fails.size()
	await _verifica_complesso("NuragheSantuAntine", "santuantine", 3, 2, 25.10 * 1.82)
	await _verifica_complesso("NuragheLosa", "losa", 2, 0, 21.95 * 1.82)
	if _fails.size() == nf:
		_ok("complessi visitabili: Santu Antine (piano terra con scala al primo piano e 2 corridoi al cortile all'aperto; primo e secondo piano solo una camera con scala; terrazza con panorama) e Losa (2 camere, scala, terrazza), transizioni avanti/indietro e luci giorno/notte")


func _verifica_complesso(nome: String, tipo: String, camere_att: int, corridoi_att: int, top_att: float) -> void:
	var n := _world.get_node_or_null(nome) as StaticBody3D
	if n == null:
		_fail("complesso: %s mancante" % nome)
		return
	var interno := n.get_node_or_null("NuragheInterno") as Node3D
	if interno == null:
		_fail("complesso: %s senza NuragheInterno" % nome)
		return
	if String(interno.get("tipo")) != tipo:
		_fail("complesso: %s tipo errato (%s)" % [nome, String(interno.get("tipo"))])
	var zones: Dictionary = interno.get("_zones") as Dictionary
	if zones == null or zones.is_empty():
		_fail("complesso: %s zone mancanti" % nome)
		return
	var n_cam := 0
	var n_cor := 0
	for id_v in (interno.get("_ordine_zone") as Array):
		var id := str(id_v)
		var d: Dictionary = zones[id]
		var zr := d["node"] as Node3D
		var luci := d["lights"] as Array
		if String(d["kind"]) == "camera":
			n_cam += 1
			var mod := zr.get_node_or_null("CameraModulo") as Node3D
			if mod == null or not mod.scene_file_path.ends_with("NuragheInterno_v01.glb"):
				_fail("complesso: %s camera %s con modello errato" % [nome, id])
			if luci.size() < 5:
				_fail("complesso: %s camera %s senza luci" % [nome, id])
			var col := zr.get_node_or_null("Collisione_" + id) as StaticBody3D
			if col == null or col.get_child_count() < 20:
				_fail("complesso: %s camera %s collisione incompleta" % [nome, id])
		elif String(d["kind"]) == "cortile":
			if zr.get_node_or_null("PavimentoCortile") == null or zr.get_node_or_null("MuroCortile") == null:
				_fail("complesso: %s cortile senza pavimento o muro" % nome)
			if zr.get_node_or_null("VanoCortile_1") == null or zr.get_node_or_null("VanoCortile_2") == null:
				_fail("complesso: %s cortile senza i due portali dei corridoi" % nome)
			if zr.get_node_or_null("Collisione_cortile") == null or (zr.get_node("Collisione_cortile") as StaticBody3D).get_child_count() < 20:
				_fail("complesso: %s cortile con collisione incompleta" % nome)
			if zr.position.y < 20.0:
				_fail("complesso: %s cortile non all'aperto sopra il terreno (y=%.1f)" % [nome, zr.position.y])
			if luci.size() < 1:
				_fail("complesso: %s cortile senza luci" % nome)
		else:
			n_cor += 1
			var mod := zr.get_node_or_null("CorridoioModulo") as Node3D
			if mod == null or not mod.scene_file_path.ends_with("NuragheCorridoio_v01.glb"):
				_fail("complesso: %s corridoio %s con modello errato" % [nome, id])
			var verts_cor := 0
			for nm in mod.find_children("*", "MeshInstance3D", true, false):
				var mi := nm as MeshInstance3D
				if mi != null and mi.mesh is ArrayMesh:
					for s in range(mi.mesh.get_surface_count()):
						verts_cor += int(mi.mesh.surface_get_array_len(s))
			if verts_cor < 4000:
				_fail("complesso: %s corridoio %s troppo povero (%d vertici)" % [nome, id, verts_cor])
			if luci.size() < 3:
				_fail("complesso: %s corridoio %s senza luci" % [nome, id])
			var col := zr.get_node_or_null("Collisione_" + id) as StaticBody3D
			if col == null or col.get_child_count() < 4:
				_fail("complesso: %s corridoio %s collisione incompleta" % [nome, id])
	if n_cam != camere_att or n_cor != corridoi_att:
		_fail("complesso: %s attese %d camere e %d corridoi, trovati %d e %d" % [nome, camere_att, corridoi_att, n_cam, n_cor])
	if tipo == "santuantine":
		# prima camera: pareti in pietra rosso ocra e spirali neolitiche bianche
		var zr_c1 := (zones["camera1"] as Dictionary)["node"] as Node3D
		var spirali := zr_c1.find_children("Spirale_*", "MeshInstance3D", true, false)
		if spirali.size() < 6:
			_fail("complesso: Santu Antine prima camera senza spirali neolitiche sufficienti (%d)" % spirali.size())
		var bianca := false
		for sp_v in spirali:
			var smi := sp_v as MeshInstance3D
			var msp := smi.material_override as StandardMaterial3D
			if msp != null and msp.albedo_color.r > 0.85 and msp.albedo_color.g > 0.80 and msp.albedo_color.b > 0.70:
				bianca = true
		if not bianca:
			_fail("complesso: Santu Antine spirali non dipinte di bianco")
		var mod_c1 := zr_c1.get_node_or_null("CameraModulo") as Node3D
		var ocra_ok := false
		if mod_c1 != null:
			for nm_v in mod_c1.find_children("*", "MeshInstance3D", true, false):
				var mmi := nm_v as MeshInstance3D
				if mmi == null or not (mmi.mesh is ArrayMesh):
					continue
				for si in range(mmi.mesh.get_surface_count()):
					var smat := mmi.get_surface_override_material(si) as StandardMaterial3D
					if smat != null and smat.albedo_color.r > smat.albedo_color.g * 1.25:
						ocra_ok = true
		if not ocra_ok:
			_fail("complesso: Santu Antine prima camera non ha le pietre colorate rosso ocra")
		# struttura: 3 camere, 2 corridoi, cortile; nessun corridoio ai piani superiori
		if zones.has("camera4") or zones.has("corridoio3"):
			_fail("complesso: Santu Antine non deve avere camera4 ne' corridoio3")
		var zcort = zones.get("cortile", null)
		if zcort == null or String((zcort as Dictionary)["kind"]) != "cortile":
			_fail("complesso: Santu Antine senza cortile all'aperto")
		else:
			var dcort: Dictionary = zcort
			if str(dcort.get("prev", "")) != "corridoio1" or str(dcort.get("next", "")) != "corridoio2":
				_fail("complesso: cortile non collegato ai due corridoi")
		if zones.has("corridoio1") and zones.has("corridoio2"):
			var dc1: Dictionary = zones["corridoio1"]
			var dc2: Dictionary = zones["corridoio2"]
			if str(dc1.get("prev", "")) != "camera1" or str(dc1.get("next", "")) != "cortile" or str(dc2.get("prev", "")) != "camera1" or str(dc2.get("next", "")) != "cortile":
				_fail("complesso: i due corridoi devono collegare camera1 (piano terra) al cortile")
		if zr_c1.get_node_or_null("PortaCorridoio1") == null or zr_c1.get_node_or_null("PortaCorridoio2") == null:
			_fail("complesso: Santu Antine prima camera senza le due porte dei corridoi")
		for id_p in ["camera2", "camera3"]:
			if not zones.has(id_p):
				_fail("complesso: Santu Antine senza " + id_p)
				continue
			var dp: Dictionary = zones[id_p]
			if str(dp.get("prev", "")).begins_with("corridoio") or str(dp.get("next", "")).begins_with("corridoio"):
				_fail("complesso: %s non deve avere corridoi" % id_p)
			var zrp := dp["node"] as Node3D
			if not zrp.find_children("PortaCorridoio*", "", true, false).is_empty():
				_fail("complesso: %s non deve avere porte di corridoi" % id_p)
		if zones.has("camera1") and zones.has("camera2") and zones.has("camera3"):
			if str((zones["camera1"] as Dictionary).get("next", "")) != "camera2":
				_fail("complesso: la scala di camera1 (piano terra) deve portare a camera2 (primo piano)")
			if str((zones["camera2"] as Dictionary).get("prev", "")) != "camera1" or str((zones["camera2"] as Dictionary).get("next", "")) != "camera3":
				_fail("complesso: camera2 (primo piano) deve avere scala per camera3 (secondo piano)")
			if str((zones["camera3"] as Dictionary).get("prev", "")) != "camera2" or str((zones["camera3"] as Dictionary).get("next", "")) != "terrazza":
				_fail("complesso: camera3 (secondo piano) deve avere la scala per la terrazza")
	var terrazza := interno.get_node_or_null("Terrazza") as Node3D
	if terrazza == null or not terrazza.scene_file_path.ends_with("NuragheTerrazzaGrande_v01.glb"):
		_fail("complesso: %s terrazza grande mancante" % nome)
		return
	if terrazza.get_node_or_null("FondoPortaTerrazza") == null:
		_fail("complesso: %s fondo portale terrazza mancante" % nome)
	var col_t := interno.get_node_or_null("CollisioneTerrazza") as StaticBody3D
	if col_t == null or col_t.get_child_count() < 20:
		_fail("complesso: %s collisione terrazza incompleta" % nome)
	if absf(float(interno.get("sommita_altezza")) - top_att) > 1.0:
		_fail("complesso: %s quota terrazza errata (%.2f attesa %.2f)" % [nome, float(interno.get("sommita_altezza")), top_att])
	var ha_cil := false
	var n_box := 0
	for cs_v in n.get_children():
		if cs_v is CollisionShape3D and (cs_v as CollisionShape3D).shape is CylinderShape3D:
			ha_cil = true
		if cs_v is CollisionShape3D and (cs_v as CollisionShape3D).shape is BoxShape3D:
			n_box += 1
	if ha_cil or n_box < 50:
		_fail("complesso: %s collisione esterna non ad anello sul profilo (box=%d)" % [nome, n_box])
	var ex := float(interno.get("esterno_x"))
	var ez := float(interno.get("esterno_z"))
	var ey := float(interno.get("esterno_y"))
	var fx := float(interno.get("esterno_fx"))
	var fz := float(interno.get("esterno_fz"))
	var davanti := Vector3(ex + fx * 0.12, ey + 0.06, ez + fz * 0.12)
	_posa(davanti, 0.0, -0.05)
	interno.set("_cooldown", 0.0)
	await _fisica(3)
	await _processa(5)
	if String(interno.get("_modo")) != "interno" or String(interno.get("_zona")) != "camera1":
		_fail("complesso: %s ingresso non attivato (modo=%s zona=%s)" % [nome, String(interno.get("_modo")), String(interno.get("_zona"))])
		return
	if _player.global_position.y > ey - 10.0:
		_fail("complesso: %s giocatore non nell'interno" % nome)
	# luci della zona attiva (camera1) di giorno e di notte, spente nelle zone inattive
	var ciclo := _world.get_node_or_null("CicloGiornoNotte")
	var zr1 := zones["camera1"]["node"] as Node3D
	if ciclo != null:
		ciclo.call("imposta_tempo", 10.0)
		await _processa(4)
		var lf1 := zr1.get_node_or_null("LuceFinestra_camera1") as SpotLight3D
		var lr1 := zr1.get_node_or_null("LuceRiempimento_camera1") as OmniLight3D
		if lf1 == null or lf1.light_energy < 1.5 or lr1 == null or lr1.light_energy < 0.2:
			_fail("complesso: %s luci diurne camera1 deboli" % nome)
		for id_v in (interno.get("_ordine_zone") as Array):
			var id := str(id_v)
			if id != "camera1":
				for lv in (zones[id]["lights"] as Array):
					var node := (lv as Dictionary)["node"] as Light3D
					if node != null and node.light_energy > 0.01:
						_fail("complesso: %s luce attiva in zona inattiva %s" % [nome, id])
						break
		ciclo.call("imposta_tempo", 440.0)
		await _processa(4)
		if lf1 != null and lf1.light_energy > 0.4:
			_fail("complesso: %s luce finestrino accesa di notte" % nome)
		if lr1 != null and lr1.light_energy > 0.08:
			_fail("complesso: %s luce riempimento accesa di notte" % nome)
		ciclo.call("imposta_tempo", 10.0)
		await _processa(4)
	# uscita dalla porta di camera1 e rientro
	interno.set("_cooldown", 0.0)
	_player.global_position = zr1.to_global(Vector3(0.0, 0.12, 2.30))
	_player.velocity = Vector3.ZERO
	await _processa(5)
	if String(interno.get("_modo")) != "fuori":
		_fail("complesso: %s uscita da camera1 non attivata" % nome)
	_posa(davanti, 0.0, -0.05)
	interno.set("_cooldown", 0.0)
	await _fisica(3)
	await _processa(5)
	if String(interno.get("_modo")) != "interno" or String(interno.get("_zona")) != "camera1":
		_fail("complesso: %s rientro non riuscito" % nome)
		return
	# trasparenza dei pannelli uscita: vicino alla porta il pannello sparisce
	var fp_c := zr1.get_node_or_null("FondoPorta") as MeshInstance3D
	if fp_c != null and fp_c.material_override is StandardMaterial3D:
		var fp_m := fp_c.material_override as StandardMaterial3D
		interno.set("_cooldown", 5.0)
		_player.global_position = zr1.to_global(Vector3(0.0, 0.12, 2.05))
		_player.velocity = Vector3.ZERO
		await _processa(2)
		if fp_m.albedo_color.a > 0.30:
			_fail("complesso: %s FondoPorta non trasparente vicino all'uscita (alpha=%.2f)" % [nome, fp_m.albedo_color.a])
		_player.global_position = zr1.to_global(Vector3(0.0, 0.12, 0.0))
		await _processa(2)
		if fp_m.albedo_color.a < 0.8:
			_fail("complesso: %s FondoPorta non opaco lontano dall'uscita (alpha=%.2f)" % [nome, fp_m.albedo_color.a])
		interno.set("_cooldown", 0.0)
		_player.global_position = zr1.to_global(Vector3(0.0, 0.12, 2.30))
		if tipo == "losa":
			# Losa: percorso camera1 -> camera2 -> terrazza
			for idx in range(2):
				var cur := "camera1" if idx == 0 else "camera2"
				var nxt := "camera2" if idx == 0 else "terrazza"
				var zrc := (zones[cur] as Dictionary)["node"] as Node3D
				interno.set("_cooldown", 0.0)
				_player.global_position = zrc.to_global(Vector3(0.0, 4.75 + 0.08, -(11.90 - 0.35)))
				_player.velocity = Vector3.ZERO
				await _processa(5)
				if nxt == "terrazza":
					if String(interno.get("_modo")) != "terrazza":
						_fail("complesso: %s passaggio %s -> terrazza non riuscito" % [nome, cur])
						return
				elif String(interno.get("_zona")) != nxt:
					_fail("complesso: %s passaggio %s -> %s non riuscito (zona=%s)" % [nome, cur, nxt, String(interno.get("_zona"))])
					return
	# Santu Antine: piano terra -> scala -> primo piano -> scala -> secondo piano -> terrazza
	if tipo == "santuantine":
		interno.set("_cooldown", 0.0)
		_player.global_position = zr1.to_global(Vector3(0.0, 4.75 + 0.08, -(11.90 - 0.35)))
		_player.velocity = Vector3.ZERO
		await _processa(5)
		if String(interno.get("_zona")) != "camera2":
			_fail("complesso: Santu Antine scala piano terra -> primo piano non riuscita (zona=%s)" % String(interno.get("_zona")))
			return
		var zr2 := (zones["camera2"] as Dictionary)["node"] as Node3D
		# camera2 (primo piano): nessun corridoio, solo scala per camera3
		interno.set("_cooldown", 0.0)
		_player.global_position = zr2.to_global(Vector3(0.0, 4.75 + 0.08, -(11.90 - 0.35)))
		_player.velocity = Vector3.ZERO
		await _processa(5)
		if String(interno.get("_zona")) != "camera3":
			_fail("complesso: Santu Antine scala primo piano -> secondo piano non riuscita (zona=%s)" % String(interno.get("_zona")))
			return
		var zr3 := (zones["camera3"] as Dictionary)["node"] as Node3D
		interno.set("_cooldown", 0.0)
		_player.global_position = zr3.to_global(Vector3(0.0, 4.75 + 0.08, -(11.90 - 0.35)))
		_player.velocity = Vector3.ZERO
		await _processa(5)
		if String(interno.get("_modo")) != "terrazza":
			_fail("complesso: Santu Antine scala secondo piano -> terrazza non riuscita (modo=%s)" % String(interno.get("_modo")))
			return
	if absf(_player.global_position.y - top_att) > 1.5:
		_fail("complesso: %s terrazza a quota errata (y=%.2f attesa=%.2f)" % [nome, _player.global_position.y, top_att])
	if bool(interno.call("contiene_player", _player.global_position)):
		_fail("complesso: %s terrazza trattata come ambiente chiuso" % nome)
	if not bool(_player.get("prima_persona")):
		_fail("complesso: %s terrazza non in prima persona" % nome)
	# discesa dalla terrazza alla camera finale
	interno.set("_cooldown", 0.0)
	_player.global_position = terrazza.to_global(Vector3(0.0, 0.14, -(12.55 - 0.50)))
	_player.velocity = Vector3.ZERO
	await _processa(6)
	var zona_finale := str(interno.get("_zona_finale"))
	if String(interno.get("_modo")) != "interno" or String(interno.get("_zona")) != zona_finale:
		_fail("complesso: %s discesa dalla terrazza non riuscita (modo=%s zona=%s)" % [nome, String(interno.get("_modo")), String(interno.get("_zona"))])
	# Santu Antine: discesa a piedi e ritorno dal secondo piano; cortile con i due corridoi
	if tipo == "santuantine" and String(interno.get("_modo")) == "interno":
		var zr1b := (zones["camera1"] as Dictionary)["node"] as Node3D
		var zr2b := (zones["camera2"] as Dictionary)["node"] as Node3D
		var zr3b := (zones["camera3"] as Dictionary)["node"] as Node3D
		interno.set("_cooldown", 0.0)
		_player.global_position = zr3b.to_global(Vector3(0.0, 0.12, 2.30))
		_player.velocity = Vector3.ZERO
		await _processa(5)
		if String(interno.get("_zona")) != "camera2":
			_fail("complesso: Santu Antine discesa secondo->primo piano non riuscita (zona=%s)" % String(interno.get("_zona")))
		else:
			interno.set("_cooldown", 0.0)
			_player.global_position = zr2b.to_global(Vector3(0.0, 0.12, 2.30))
			_player.velocity = Vector3.ZERO
			await _processa(5)
			if String(interno.get("_zona")) != "camera1":
				_fail("complesso: Santu Antine discesa primo piano->piano terra non riuscita (zona=%s)" % String(interno.get("_zona")))
			else:
				var ang_r := 0.43
				interno.set("_cooldown", 0.0)
				_player.global_position = zr1b.to_global(Vector3(sin(ang_r) * 2.1, 0.12, cos(ang_r) * 2.1))
				_player.velocity = Vector3.ZERO
				await _processa(5)
				if String(interno.get("_zona")) != "corridoio1":
					_fail("complesso: Santu Antine ingresso corridoio1 dalla prima camera non riuscito (zona=%s)" % String(interno.get("_zona")))
				else:
					interno.set("_cooldown", 0.0)
					_player.global_position = (zones["corridoio1"]["node"] as Node3D).to_global(Vector3(0.0, 0.14, 2.28))
					_player.velocity = Vector3.ZERO
					await _processa(5)
					if String(interno.get("_zona")) != "cortile":
						_fail("complesso: corridoio1 non porta al cortile (zona=%s)" % String(interno.get("_zona")))
					else:
						if _player.global_position.y < zr1b.global_position.y + 10.0:
							_fail("complesso: cortile non all'aperto in quota (y=%.2f)" % _player.global_position.y)
						if not bool(interno.call("contiene_player", _player.global_position)):
							_fail("complesso: cortile non riconosciuto come ambiente visitabile")
						var zr_cort := (zones["cortile"] as Dictionary)["node"] as Node3D
						interno.set("_cooldown", 0.0)
						_player.global_position = zr_cort.to_global(Vector3(0.0, 0.12, 6.8))
						_player.velocity = Vector3.ZERO
						await _processa(5)
						if String(interno.get("_zona")) != "corridoio1":
							_fail("complesso: cortile -> corridoio1 non riuscito (zona=%s)" % String(interno.get("_zona")))
						else:
							interno.set("_cooldown", 0.0)
							_player.global_position = (zones["corridoio1"]["node"] as Node3D).to_global(Vector3(0.0, 0.14, -2.28))
							_player.velocity = Vector3.ZERO
							await _processa(5)
							if String(interno.get("_zona")) != "camera1":
								_fail("complesso: corridoio1 -> camera1 non riuscito (zona=%s)" % String(interno.get("_zona")))
						interno.set("_cooldown", 0.0)
						_player.global_position = zr1b.to_global(Vector3(-sin(ang_r) * 2.1, 0.12, cos(ang_r) * 2.1))
						_player.velocity = Vector3.ZERO
						await _processa(5)
						if String(interno.get("_zona")) != "corridoio2":
							_fail("complesso: Santu Antine ingresso corridoio2 dalla prima camera non riuscito (zona=%s)" % String(interno.get("_zona")))
						else:
							interno.set("_cooldown", 0.0)
							_player.global_position = (zones["corridoio2"]["node"] as Node3D).to_global(Vector3(0.0, 0.14, 2.28))
							_player.velocity = Vector3.ZERO
							await _processa(5)
							if String(interno.get("_zona")) != "cortile":
								_fail("complesso: corridoio2 non porta al cortile (zona=%s)" % String(interno.get("_zona")))
							else:
								interno.set("_cooldown", 0.0)
								_player.global_position = zr_cort.to_global(Vector3(0.0, 0.12, -6.8))
								_player.velocity = Vector3.ZERO
								await _processa(5)
								if String(interno.get("_zona")) != "corridoio2":
									_fail("complesso: cortile -> corridoio2 non riuscito (zona=%s)" % String(interno.get("_zona")))
								else:
									interno.set("_cooldown", 0.0)
									_player.global_position = (zones["corridoio2"]["node"] as Node3D).to_global(Vector3(0.0, 0.14, -2.28))
									_player.velocity = Vector3.ZERO
									await _processa(5)
									if String(interno.get("_zona")) != "camera1":
										_fail("complesso: corridoio2 -> camera1 non riuscito (zona=%s)" % String(interno.get("_zona")))




func _test_ponte_rotto() -> void:
	var ponte := _world.get_node_or_null("AmbienteEsteso/PonteLegno1") as Node3D
	var ambiente := _world.get_node_or_null("AmbienteEsteso")
	var slot: PlankBridgeSlot = null
	if ponte != null:
		slot = ponte.get_node_or_null("SlotTavolaPonte") as PlankBridgeSlot
	if ponte == null or slot == null or ambiente == null:
		_fail("ponte antico rotto o slot della tavola mancante")
		return
	if slot.is_placed():
		_fail("ponte antico: la tavola risulta gia' posizionata")
	if ponte.get_node_or_null("StrutturaPonte") != null:
		_fail("ponte antico: le vecchie rampe/struttura procedurale non devono esserci")
	var modello := ponte.get_node_or_null("PonteAnticoModello") as Node3D
	var parti_mod := 0
	if modello != null:
		for n in modello.find_children("*", "MeshInstance3D", true, false):
			if String(n.name).contains("PonteLato"):
				parti_mod += 1
	if parti_mod != 2:
		_fail("ponte antico: modello 3D con due tronconi mancante (parti=%d)" % parti_mod)
	if modello != null:
		for n in modello.find_children("*", "MeshInstance3D", true, false):
			var mi_f := n as MeshInstance3D
			if mi_f != null and mi_f.mesh != null and String(mi_f.name).contains("PonteLato"):
				if not mi_f.scale.is_equal_approx(Vector3.ONE):
					_fail("ponte antico: troncone stirato in gioco (scala=%s)" % str(mi_f.scale))
				var aabb := mi_f.mesh.get_aabb()
				if absf(aabb.size.x - 2.6) > 0.35 or absf(aabb.size.y - 2.05) > 0.35 or absf(aabb.size.z - 3.4) > 0.35:
					_fail("ponte antico: proporzioni del troncone deformate (%.2f x %.2f x %.2f)" % [aabb.size.x, aabb.size.y, aabb.size.z])
	if slot.bridge_size.z < 6.0:
		_fail("ponte antico: il varco centrale non e' stato allargato (tavola=%.2f m)" % slot.bridge_size.z)
	var dir := ponte.global_transform.basis.z
	dir.y = 0.0
	dir = dir.normalized()
	var H := float(ambiente.get("_ponte_antico_H"))
	var gap_half := float(ambiente.get("_ponte_antico_gap_half"))
	var L_end := float(ambiente.get("_ponte_antico_L_end"))
	var p_ret := ambiente.get("_punto_ritorno_ponte") as Vector3
	var d_ret := Vector2(p_ret.x - ponte.global_position.x, p_ret.z - ponte.global_position.z).length()
	if d_ret < 25.0 or d_ret > 60.0:
		_fail("ponte antico: punto di ritorno non a ~10 secondi dal ponte (%.1f m)" % d_ret)
	# 1. camminando dal ciglio NON si sale sul ponte (serve il salto)
	var yaw_avanti := atan2(-dir.x, -dir.z)
	_posa(ponte.to_global(Vector3(0.0, 0.12, -(L_end + 1.0))), yaw_avanti, -0.05)
	await _fisica(16)
	Input.action_press("move_forward")
	await _fisica(45)
	Input.action_release("move_forward")
	await _fisica(8)
	var lp_cam := ponte.to_local(_player.global_position)
	if lp_cam.y > 0.45 or lp_cam.z > -(L_end - 0.25):
		_fail("ponte antico: si sale camminando senza saltare (y=%.2f z=%.2f)" % [lp_cam.y, lp_cam.z])
	# 2. con un salto dal ciglio si sale sul troncone
	_posa(ponte.to_global(Vector3(0.0, 0.12, -(L_end + 0.8))), yaw_avanti, -0.05)
	await _fisica(16)
	Input.action_press("move_forward")
	_player.call("richiedi_salto")
	await _fisica(55)
	Input.action_release("move_forward")
	await _fisica(10)
	var lp_salto := ponte.to_local(_player.global_position)
	if lp_salto.y < H - 0.12 or lp_salto.z < -(L_end - 0.6) or lp_salto.z > -(gap_half + 0.2):
		_fail("ponte antico: salto dal ciglio non riuscito (y=%.2f z=%.2f)" % [lp_salto.y, lp_salto.z])
	# 3. camminando nel varco centrale si cade in acqua e si torna al punto di
	# partenza del gioco, senza azzerare la missione in corso
	_posa(ponte.to_global(Vector3(0.0, H + 0.15, -(gap_half + 0.8))), yaw_avanti, -0.05)
	await _fisica(16)
	Input.action_press("move_forward")
	var tornato_cam := false
	for i in range(140):
		await get_tree().physics_frame
		if Vector2(_player.global_position.x - 0.0, _player.global_position.z - 16.0).length() < 3.0:
			tornato_cam = true
			break
	Input.action_release("move_forward")
	await _fisica(8)
	if not tornato_cam:
		_fail("ponte antico: cadendo camminando nel varco non si torna al punto di partenza (pos=%s)" % str(_player.global_position))
	await _fisica(100)
	# 4. tentando di attraversare il varco con un salto (anche in corsa) si cade e si torna al punto di partenza
	_posa(ponte.to_global(Vector3(0.0, H + 0.15, -(gap_half + 0.5))), yaw_avanti, -0.05)
	await _fisica(16)
	Input.action_press("move_forward")
	Input.action_press("sprint")
	_player.call("richiedi_salto")
	var tornato_salto := false
	for i in range(180):
		await get_tree().physics_frame
		if Vector2(_player.global_position.x - 0.0, _player.global_position.z - 16.0).length() < 3.0:
			tornato_salto = true
			break
	Input.action_release("move_forward")
	Input.action_release("sprint")
	await _fisica(8)
	if not tornato_salto:
		_fail("ponte antico: saltando nel varco senza tavola non si cade/torna al punto di partenza (pos=%s)" % str(_player.global_position))
	await _fisica(100)
	# 5. con la tavola posata al centro si attraversa il varco a piedi
	_posa(ponte.to_global(Vector3(0.0, H + 0.15, -(gap_half + 1.0))), yaw_avanti, -0.05)
	await _fisica(16)
	await _processa(8)
	_player.call("equip_tool", "tavola")
	await _fisica(8)
	Ui.call("_on_action_button")
	await _processa(5)
	await _fisica(8)
	if not slot.is_placed():
		_fail("ponte antico: la tavola non e' stata posizionata con AZIONE (pos=%s)" % str(_player.global_position))
		return
	Input.action_press("move_forward")
	for i in range(220):
		await get_tree().physics_frame
		var lp := ponte.to_local(_player.global_position)
		if lp.z > gap_half + 1.0:
			break
	Input.action_release("move_forward")
	await _fisica(8)
	var lp_fin := ponte.to_local(_player.global_position)
	if lp_fin.z <= gap_half + 0.6 or lp_fin.y < H - 0.2:
		_fail("ponte antico: attraversamento con la tavola non riuscito (y=%.2f z=%.2f)" % [lp_fin.y, lp_fin.z])
	else:
		_ok("ponte antico: solo con salto si sale, varco ampio, caduta in acqua con ritorno al punto di partenza, traversata solo con tavola")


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

	# --- 0. bastone vicino alla prima domus: raccolta con MANO
	var bastone := _missione.call("get_bastone") as ToolComponent
	if bastone != null:
		var pos_b := bastone.global_position + Vector3(1.2, 0.10, 0.8)
		_posa(pos_b, 0.0, -0.05)
		await _fisica(14)
		await _processa(8)
		for i in range(6):
			Ui.call("_on_hand_button")
			await _processa(3)
			if GameState.has_tool("bastone"):
				break
		if not GameState.has_tool("bastone"):
			_fail("bastone vicino alla prima domus non raccolto con MANO")
		else:
			_ok("bastone vicino alla prima domus raccolto e aggiunto agli strumenti")
	else:
		_fail("bastone vicino alla prima domus mancante")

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
	# il fuoco accanto alla domus e' acceso solo di notte: si accende la torcia di notte
	var ciclo_pp := _world.get_node_or_null("CicloGiornoNotte")
	if ciclo_pp != null:
		ciclo_pp.call("imposta_tempo", 440.0)
		await _processa(6)
		await _fisica(4)
	if fuoco is FaloNuragico and not (fuoco as FaloNuragico).is_acceso():
		_fail("TORCIA: il fuoco accanto alla domus deve essere acceso di notte per il test")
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
	# il vaso e' gia' stato preso in capanna: entrando nella grotta si passa a BRAZIER_LIT
	if Quests.get_progress("prova_capotribu", "accendi_braciere") < 1:
		_fail("obiettivo accendi_braciere non registrato entrando nella grotta")
	if Quests.get_main_quest_state() != "BRAZIER_LIT":
		_fail("stato atteso BRAZIER_LIT dopo la grotta (vaso preso in capanna), trovato " + Quests.get_main_quest_state())
	_ok("grotta della seconda domus: ingresso registrato, vaso gia' in inventario, stato BRAZIER_LIT")

	# --- 2a. camere interne delle domus buie: senza luci fisse, serve la torcia accesa
	var primo_int := monte.get_node_or_null("DomusInternoInizio") as Node3D
	if primo_int == null:
		_fail("interno della prima domus mancante")
	else:
		if not primo_int.is_in_group("limite_camera_domus"):
			_fail("interno della prima domus non registrato nel gruppo limite_camera_domus")
		if not primo_int.find_children("*", "OmniLight3D", true, false).is_empty() or not primo_int.find_children("*", "SpotLight3D", true, false).is_empty():
			_fail("l'interno della prima domus non deve avere luci fisse accese")
	if not domus_interno.find_children("*", "OmniLight3D", true, false).is_empty() or not domus_interno.find_children("*", "SpotLight3D", true, false).is_empty():
		_fail("l'interno della seconda domus non deve avere luci fisse accese")
	var ciclo_buio := _world.get_node_or_null("CicloGiornoNotte") as Node
	var we_buio := _world.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if ciclo_buio == null or we_buio == null or we_buio.environment == null:
		_fail("ciclo giorno/notte o ambiente mancante per il buio delle domus")
	else:
		var amb_dentro := we_buio.environment.ambient_light_energy
		if amb_dentro > 0.12:
			_fail("camera domus non buia: luce ambiente %.2f" % amb_dentro)
		if not bool(_player.call("is_torch_lit")):
			_fail("torcia non accesa dentro la domus")
		var luce_torcia := _player.get("_torch_light") as OmniLight3D
		if luce_torcia == null or not luce_torcia.visible:
			_fail("luce della torcia accesa non attiva nella domus")
		# senza torcia accesa la luce si spegne; riaccesa torna a illuminare
		_player.call("set_torch_active", false)
		await _processa(3)
		if luce_torcia != null and luce_torcia.visible:
			_fail("luce torcia ancora visibile a torcia spenta")
		_player.call("set_torch_active", true)
		await _processa(3)
		if luce_torcia == null or not luce_torcia.visible or not bool(_player.call("is_torch_lit")):
			_fail("torcia non riaccesa nella domus")
		_ok("camere domus buie senza luci fisse: visibili solo con la torcia accesa (luce torcia attiva)")

	# --- 2b. il vaso e' nella capanna del Capotribu (raccolto con torcia in _test_oggetti_e_mano)
	if Quests.get_progress("prova_capotribu", "prendi_vaso") < 1 or not GameState.has_tool("vaso"):
		_fail("vaso nuragico: deve essere preso nella capanna del Capotribu")
	if _missione.call("get_vaso_camera") != null:
		_fail("vaso nuragico: non deve esserci un secondo vaso nella domus")
	# torna di giorno prima del controllo ambiente e del Pozzo
	if ciclo_pp != null:
		ciclo_pp.call("imposta_tempo", 10.0)
		await _processa(6)
		await _fisica(4)

	# --- 3. arrivo al Pozzo di Santa Cristina in cima al sentiero
	var fuori_pozzo := pozzo.global_position + Vector3(0.0, 0.20, 5.6)
	_posa(fuori_pozzo, 0.0, -0.05)
	await _fisica(14)
	await _processa(10)
	if Quests.get_progress("prova_capotribu", "risolvi_enigma") < 1:
		_fail("obiettivo discesa nel Pozzo non registrato (pos=%s)" % str(_player.global_position))
	if Quests.get_main_quest_state() != "PUZZLE_SOLVED":
		_fail("stato atteso PUZZLE_SOLVED al Pozzo, trovato " + Quests.get_main_quest_state())
	if we_buio != null and we_buio.environment != null and we_buio.environment.ambient_light_energy < 0.3:
		_fail("ambiente ancora buio fuori dalle domus: %.2f" % we_buio.environment.ambient_light_energy)
	_ok("Pozzo di Santa Cristina: arrivo in vetta registrato, stato PUZZLE_SOLVED")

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


func _test_cinghiale_domus() -> void:
	var nf := _fails.size()
	var monte := _missione.call("get_monte") as Node3D
	var domus_fate := _missione.call("get_domus_fate") as Node3D
	if monte == null:
		_fail("CINGHIALE: monte mancante")
		return
	var boar := monte.get_node_or_null("CinghialeDomusFate") as AnimalActor
	if boar == null:
		_fail("CINGHIALE: cinghiale vicino alla seconda domus mancante")
		return
	if not boar.aggressivo:
		_fail("CINGHIALE: il cinghiale della seconda domus deve essere aggressivo")
	if absf(boar.danno_energia - 5.0) > 0.1 or absf(boar.cooldown_tocco - 10.0) > 0.1:
		_fail("CINGHIALE: danno/cooldown errati (danno=%.1f cooldown=%.1f)" % [boar.danno_energia, boar.cooldown_tocco])
	if domus_fate != null:
		var d_df := Vector2(boar.global_position.x - domus_fate.global_position.x, boar.global_position.z - domus_fate.global_position.z).length()
		if d_df > 12.0:
			_fail("CINGHIALE: troppo lontano dalla seconda domus (%.2f m)" % d_df)
	# posizione di partenza del cinghiale (davanti alla domus) e del giocatore a 3 m
	var b_home: Vector3 = boar.call("get_home")
	boar.global_position = b_home
	boar.set("_tocco_cd", 0.0)
	GameState.add_tool("torcia")
	GameState.add_tool("bastone")
	_player.call("set_torch_active", false)
	_player.call("disequipaggia")
	Ui.call("reset_energia")
	var px := b_home + Vector3(3.0, 0.0, 0.0)
	var py := float(monte.call("_altezza_rete", px.x, px.z))
	_posa(Vector3(px.x, py + 0.10, px.z), 0.0, -0.05)
	await _fisica(10)
	await _processa(4)
	Ui.call("imposta_energia", 80.0)
	Ui.set("_energia_riposo_cooldown", 999.0)
	var tocchi_prima := boar.get_tocchi_count()
	var toccato := false
	for i in range(300):
		await get_tree().physics_frame
		if float(Ui.call("energia_attuale")) < 79.6:
			toccato = true
			break
	if not toccato:
		_fail("CINGHIALE: non si avvicina e non tocca il giocatore (dist=%.2f)" % boar.global_position.distance_to(_player.global_position))
	else:
		var e1 := float(Ui.call("energia_attuale"))
		if absf(e1 - 75.0) > 0.1:
			_fail("CINGHIALE: il tocco deve togliere 5%% (da 80 a 75), trovato %.2f%%" % e1)
		if boar.get_tocchi_count() != tocchi_prima + 1:
			_fail("CINGHIALE: contatore tocchi errato dopo il primo urto")
		# dopo il tocco aspetta 10 s prima di riavvicinarsi e toccare di nuovo
		var secondo := false
		var frame_dopo := 0
		for i in range(780):
			await get_tree().physics_frame
			frame_dopo += 1
			var en_c := float(Ui.call("energia_attuale"))
			if frame_dopo >= 500 and frame_dopo <= 550 and en_c < 74.8:
				_fail("CINGHIALE: secondo tocco prima di 10 s (frame=%d, energia=%.1f)" % [frame_dopo, en_c])
				break
			if en_c < 74.8:
				secondo = true
				break
		if not secondo:
			_fail("CINGHIALE: dopo il primo tocco non torna a toccare il giocatore")
		else:
			if frame_dopo < 570:
				_fail("CINGHIALE: il secondo tocco e' avvenuto troppo presto (frame=%d < 570)" % frame_dopo)
			var e2 := float(Ui.call("energia_attuale"))
			if absf(e2 - 70.0) > 0.1:
				_fail("CINGHIALE: al secondo tocco attesa energia 70%%, trovato %.2f%%" % e2)
	# --- difesa: torcia accesa allontana il cinghiale e non fa toccare
	Ui.call("reset_energia")
	Ui.call("imposta_energia", 80.0)
	Ui.set("_energia_riposo_cooldown", 999.0)
	boar.global_position = b_home
	boar.set("_tocco_cd", 0.0)
	var tocchi_a := boar.get_tocchi_count()
	_player.call("equip_tool", "torcia")
	_player.call("set_torch_active", true)
	var d_inizio := boar.global_position.distance_to(_player.global_position)
	for i in range(100):
		await get_tree().physics_frame
	var e_t := float(Ui.call("energia_attuale"))
	var d_fine := boar.global_position.distance_to(_player.global_position)
	if absf(e_t - 80.0) > 0.1:
		_fail("CINGHIALE: con la torcia accesa non deve togliere energia (trovato %.2f%%)" % e_t)
	if boar.get_tocchi_count() != tocchi_a:
		_fail("CINGHIALE: con la torcia accesa il cinghiale non deve toccare")
	if d_fine < d_inizio + 0.8:
		_fail("CINGHIALE: con la torcia accesa il cinghiale non si allontana (%.2f -> %.2f m)" % [d_inizio, d_fine])
	# --- difesa: bastone equipaggiato allontana il cinghiale e non fa toccare
	_player.call("set_torch_active", false)
	_player.call("equip_tool", "bastone")
	boar.global_position = b_home
	boar.set("_tocco_cd", 0.0)
	var tocchi_b := boar.get_tocchi_count()
	var d_inizio_b := boar.global_position.distance_to(_player.global_position)
	for i in range(100):
		await get_tree().physics_frame
	var e_b := float(Ui.call("energia_attuale"))
	var d_fine_b := boar.global_position.distance_to(_player.global_position)
	if absf(e_b - 80.0) > 0.1:
		_fail("CINGHIALE: con il bastone non deve togliere energia (trovato %.2f%%)" % e_b)
	if boar.get_tocchi_count() != tocchi_b:
		_fail("CINGHIALE: con il bastone il cinghiale non deve toccare")
	if d_fine_b < d_inizio_b + 0.8:
		_fail("CINGHIALE: con il bastone il cinghiale non si allontana (%.2f -> %.2f m)" % [d_inizio_b, d_fine_b])
	_player.call("disequipaggia")
	# --- soluzione: fuoco dentro la casa del pastore per accendere la torcia
	var interno := monte.get_node_or_null("CasaPastoreInterno") as Node3D
	if interno == null:
		_fail("CINGHIALE: interno casa del pastore mancante per il fuoco")
	else:
		var acc := interno.get_node_or_null("AccensioneTorciaFocolare") as TorchIgnitionComponent
		if acc == null or not acc.is_in_group("fonti_fuoco"):
			_fail("CINGHIALE: punto per accendere la torcia nel focolare della casa mancante")
		elif not bool(acc.call("fuoco_acceso")):
			_fail("CINGHIALE: il focolare dentro la casa deve essere acceso")
		else:
			_player.call("equip_tool", "torcia")
			_player.call("set_torch_active", false)
			_posa(interno.to_global(Vector3(0.35, 0.10, 1.78)), 0.0, -0.05)
			await _fisica(14)
			await _processa(8)
			Ui.call("_on_action_button")
			await _processa(5)
			await _fisica(5)
			if not bool(_player.call("is_torch_lit")):
				_fail("CINGHIALE: la torcia non si accende al fuoco dentro la casa del pastore (pos=%s)" % str(_player.global_position))
			_player.call("set_torch_active", false)
			_player.call("disequipaggia")
	Ui.call("reset_energia")
	Ui.set("_energia_riposo_cooldown", 0.0)
	if _fails.size() == nf:
		_ok("Cinghiale seconda domus: avvicina e tocca (-5%% energia), aspetta 10 s prima del nuovo tocco; torcia accesa e bastone lo allontanano; torcia accendibile al focolare dentro la casa del pastore")


func _dentro_poligono(poly: PackedVector2Array, p: Vector2) -> bool:
	var dentro := false
	var n := poly.size()
	var j := n - 1
	for i in range(n):
		var a := poly[i]
		var b := poly[j]
		if ((a.y > p.y) != (b.y > p.y)) and (p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x):
			dentro = not dentro
		j = i
	return dentro


func _test_pozzo_muri_esterni() -> void:
	var pozzo := _missione.call("get_pozzo") as Node3D
	if pozzo == null:
		_fail("POZZO_MURI: Pozzo di Santa Cristina mancante")
		return
	var col := pozzo.get_node_or_null("CollisioneTorreBase") as CollisionShape3D
	if col == null or not (col.shape is ConvexPolygonShape3D):
		_fail("POZZO_MURI: collisione sagomata della torre mancante")
		return
	var ciclo := _world.get_node_or_null("CicloGiornoNotte")
	if ciclo != null:
		ciclo.call("imposta_tempo", 10.0)
		await _processa(4)
	var forma := col.shape as ConvexPolygonShape3D
	var pts := PackedVector2Array()
	for q in forma.points:
		if q.y < 0.1:
			pts.append(Vector2(q.x, q.z))
	if pts.size() < 12:
		_fail("POZZO_MURI: contorno collisione torre incompleto (%d punti)" % pts.size())
		return
	var centro := Vector2.ZERO
	for p in pts:
		centro += p
	centro /= float(pts.size())
	var coppie: Array = []
	for p in pts:
		coppie.append([atan2(p.y - centro.y, p.x - centro.x), p])
	coppie.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var poly := PackedVector2Array()
	for c in coppie:
		var cv: Array = c
		poly.append(cv[1] as Vector2)
	var prove := [
		[Vector2(0.0, -8.2), Vector2(0.0, -5.6)],
		[Vector2(3.6, -6.3), Vector2(1.4, -5.6)],
		[Vector2(-3.6, -6.3), Vector2(-1.4, -5.6)],
		[Vector2(4.45, -3.5), Vector2(2.6, -3.5)],
		[Vector2(-4.45, -3.5), Vector2(-2.6, -3.5)],
		[Vector2(3.4, 1.2), Vector2(2.0, -0.5)],
		[Vector2(-3.4, 1.2), Vector2(-2.0, -0.5)],
	]
	var nf := _fails.size()
	for pv in prove:
		var pp: Array = pv
		var s_loc: Vector2 = pp[0]
		var t_loc: Vector2 = pp[1]
		var s_w := pozzo.global_position + Vector3(s_loc.x, 0.20, s_loc.y)
		var t_w := pozzo.global_position + Vector3(t_loc.x, 0.20, t_loc.y)
		var d := t_w - s_w
		d.y = 0.0
		var dir := d.normalized()
		_posa(s_w, atan2(-dir.x, -dir.z), -0.05)
		await _fisica(16)
		await _processa(4)
		var p_start := _player.global_position
		Input.action_press("move_forward")
		for i in range(110):
			await get_tree().physics_frame
		Input.action_release("move_forward")
		await _fisica(8)
		await _processa(4)
		var lp := pozzo.to_local(_player.global_position)
		var p2 := Vector2(lp.x, lp.z)
		if _dentro_poligono(poly, p2):
			_fail("POZZO_MURI: il giocatore entra nei muri della torre da %s (pos locale=%s)" % [str(s_loc), str(lp)])
		if lp.z > -1.05 and lp.z < 4.9 and absf(lp.x) < 2.06:
			_fail("POZZO_MURI: il giocatore entra nei muri della casa-vestibolo da %s (pos locale=%s)" % [str(s_loc), str(lp)])
		if _player.global_position.distance_to(p_start) < 0.35:
			_fail("POZZO_MURI: il giocatore non avanza verso il muro del pozzo da %s" % str(s_loc))
	if _fails.size() == nf:
		_ok("Pozzo Santa Cristina: dall'esterno il giocatore sbatte e si ferma contro torre e muri del pozzo (retro, lati e spalle), senza entrarci")


func _test_energia_riposo_e_zero() -> void:
	var nf := _fails.size()
	Ui.call("reset_energia")
	Ui.call("imposta_energia", 50.0)
	_player.set("velocity", Vector3.ZERO)
	Ui.call("aggiorna_energia", 9.8)
	if absf(float(Ui.call("energia_attuale")) - 50.0) > 0.05:
		_fail("ENERGIA_RIPOSO: recupero prima di 10 s da fermo")
	Ui.call("aggiorna_energia", 0.3)
	if absf(float(Ui.call("energia_attuale")) - 70.0) > 0.05:
		_fail("ENERGIA_RIPOSO: dopo 10 s da fermo atteso +20%% (70%%), trovato %.2f%%" % float(Ui.call("energia_attuale")))
	# servono 5 minuti di attesa e poi altri 10 s da fermo prima del nuovo recupero
	Ui.call("aggiorna_energia", 299.0)
	if absf(float(Ui.call("energia_attuale")) - 70.0) > 0.05:
		_fail("ENERGIA_RIPOSO: recupero riattivato prima dei 5 minuti (trovato %.2f%%)" % float(Ui.call("energia_attuale")))
	Ui.call("aggiorna_energia", 1.0)
	Ui.call("aggiorna_energia", 9.0)
	if absf(float(Ui.call("energia_attuale")) - 70.0) > 0.05:
		_fail("ENERGIA_RIPOSO: dopo 5 minuti servono ancora 10 s da fermo (trovato %.2f%%)" % float(Ui.call("energia_attuale")))
	Ui.call("aggiorna_energia", 1.2)
	if absf(float(Ui.call("energia_attuale")) - 90.0) > 0.05:
		_fail("ENERGIA_RIPOSO: passati i 5 minuti e 10 s da fermo atteso +20%% (90%%), trovato %.2f%%" % float(Ui.call("energia_attuale")))
	# muovendosi il conteggio dei 10 s da fermo riparte da zero
	Ui.call("reset_energia")
	Ui.call("imposta_energia", 50.0)
	_player.set("velocity", Vector3.ZERO)
	Ui.call("aggiorna_energia", 5.0)
	_player.set("velocity", Vector3(3.0, 0.0, 0.0))
	Ui.call("aggiorna_energia", 0.2)
	_player.set("velocity", Vector3.ZERO)
	Ui.call("aggiorna_energia", 9.0)
	if absf(float(Ui.call("energia_attuale")) - 50.0) > 0.05:
		_fail("ENERGIA_RIPOSO: muovendosi il conteggio dei 10 s da fermo deve azzerarsi (trovato %.2f%%)" % float(Ui.call("energia_attuale")))
	Ui.call("aggiorna_energia", 1.2)
	if absf(float(Ui.call("energia_attuale")) - 70.0) > 0.05:
		_fail("ENERGIA_RIPOSO: dopo 10 s effettivi da fermo atteso 70%%, trovato %.2f%%" % float(Ui.call("energia_attuale")))
	# energia a 0%: la missione in corso NON si azzera, il giocatore torna al
	# punto di inizio gioco e riprende dal passo in cui era.
	Ui.call("reset_energia")
	var tool_pick := _capanna.get_node_or_null("OggettoCapanna_torcia") as ToolComponent
	if tool_pick != null:
		tool_pick.taken = true
		tool_pick.enabled = false
		tool_pick.visible = false
	GameState.add_tool("torcia")
	var covone_zero := _world.get_node_or_null("CovoneGallura") as ResourceNodeComponent
	if covone_zero != null:
		covone_zero.uses_left = 0
		covone_zero.enabled = false
	var stato_prima := Quests.get_main_quest_state()
	var completata_prima := GameState.is_quest_completed("prova_capotribu")
	var attive_prima := GameState.active_quests.duplicate()
	var completate_prima := GameState.completed_quests.duplicate()
	var missione1_prima := GameState.missione_1_attiva
	_player.global_position = Vector3(120.0, 1.0, -60.0)
	Ui.call("imposta_energia", 9.0)
	_player.set("velocity", Vector3(3.0, 0.0, 0.0))
	Ui.call("aggiorna_energia", 5.0)
	if absf(float(Ui.call("energia_attuale")) - 100.0) > 0.05:
		_fail("ENERGIA_ZERO: dopo lo svenimento l'energia deve tornare al 100%% (trovato %.2f%%)" % float(Ui.call("energia_attuale")))
	if Quests.get_main_quest_state() != stato_prima or GameState.is_quest_completed("prova_capotribu") != completata_prima:
		_fail("ENERGIA_ZERO: la missione in corso non deve ripartire da zero (stato %s -> %s)" % [stato_prima, Quests.get_main_quest_state()])
	if str(GameState.active_quests) != str(attive_prima) or str(GameState.completed_quests) != str(completate_prima) or GameState.missione_1_attiva != missione1_prima:
		_fail("ENERGIA_ZERO: missioni attive/completate non devono essere azzerate")
	if not GameState.has_tool("torcia"):
		_fail("ENERGIA_ZERO: gli strumenti gia' posseduti devono restare")
	if tool_pick != null and (tool_pick.taken or not tool_pick.visible or not tool_pick.enabled):
		_fail("ENERGIA_ZERO: gli oggetti consumati (torcia) devono tornare in gioco dopo la morte")
	if covone_zero != null and (covone_zero.uses_left <= 0 or not covone_zero.enabled):
		_fail("ENERGIA_ZERO: il covone di grano esaurito deve tornare raccoglibile dopo la morte")
	var d_start := Vector2(_player.global_position.x - 0.0, _player.global_position.z - 16.0).length()
	if d_start > 3.0:
		_fail("ENERGIA_ZERO: il giocatore non e' tornato al punto di partenza del gioco (pos=%s)" % str(_player.global_position))
	if _player.velocity.length() > 0.2:
		_fail("ENERGIA_ZERO: il giocatore deve ripartire fermo")
	if _fails.size() == nf:
		_ok("ENERGIA: riposo da fermo 10 s = +20%% con ricarica dopo 5 minuti; a 0%% la missione continua, il giocatore torna al punto di partenza e gli oggetti consumati tornano in gioco")


func _finisci() -> void:
	if _fails.is_empty():
		print("TEST_MISSIONE_VILLAGGIO_OK")
		get_tree().quit(0)
	else:
		for f in _fails:
			print("TEST_FAIL: ", f)
		print("TEST_MISSIONE_VILLAGGIO_FAIL (%d)" % _fails.size())
		get_tree().quit(1)
