extends Node

## Verifica il nuovo sistema monete/distintivi, i suggerimenti progressivi e
## la presenza in mondo delle 16 nuove missioni (Torres, Arborea, Calari e
## festa sulla spiaggia di Gallura).

var _errori := 0
var _ok := 0


func _ok_msg(msg: String) -> void:
	_ok += 1
	print("MISSIONI_OK ", msg)


func _fail(msg: String) -> void:
	_errori += 1
	print("MISSIONI_FAIL ", msg)


func _ready() -> void:
	await _esegui()


func _esegui() -> void:
	_test_dati()
	_test_monete_e_salvataggio()
	_test_badge_vecchie()
	_test_tutte_nuove()
	_test_azione()
	_test_ambiente_aree()
	await _test_autosave_online()
	_test_oggetti_missioni()
	_test_suggerimenti()
	_test_percorso()
	_test_tracker_dettagli()
	await _test_ripristino_missione()
	await _test_help()
	await _test_mondi()
	if _errori == 0:
		print("TEST_MISSIONI_AREE_OK (%d controlli)" % _ok)
		get_tree().quit(0)
	else:
		print("TEST_MISSIONI_AREE_FAIL (%d errori, %d ok)" % [_errori, _ok])
		get_tree().quit(1)


func _test_ripristino_missione() -> void:
	# Chiusura e riapertura del gioco: si riprende dalla missione in corso
	# (non dalla Missione 1) con i suoi progressi e l'area salvata.
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.percorso_strict = true
	GameState.set_zona_selezionata("torres")
	GameState.current_area = "torres"
	Quests.reset_all()
	var prima := Quests.avvia_percorso_area("torres")
	if prima != "torres_pane_cortesia":
		_fail("ripristino: missione 1 Torres non avviata (%s)" % prima)
		return
	GameState.add_tool("pagnotta")
	Quests.notify_event("collect_tool", "pagnotta")
	Quests.notify_event("action", "torres_pane_consegnato")
	if not Quests.is_completed("torres_pane_cortesia"):
		_fail("ripristino: missione 1 Torres non completata nella simulazione")
		return
	var seconda := Quests.avvia_percorso_area("torres")
	if seconda != "torres_gregge_recinto":
		_fail("ripristino: missione 2 Torres non avviata (%s)" % seconda)
		return
	GameState.add_tool("cesta")
	Quests.notify_event("collect_tool", "cesta")
	var prog_seconda := Quests.get_progress("torres_gregge_recinto", "prendi_cesta")
	if prog_seconda < 1:
		_fail("ripristino: progresso missione 2 non registrato")
		return
	if not GameState.save_game():
		_fail("ripristino: salvataggio fallito")
		return
	# Simula chiusura e riapertura dell'app
	GameState.new_game("luca")
	Quests.reset_all()
	if not GameState.load_game():
		_fail("ripristino: caricamento salvataggio fallito")
		return
	var area := MissioniAree.area_per_zona(GameState.current_area)
	var ripresa := Quests.avvia_percorso_area(area)
	if ripresa == "torres_gregge_recinto" and Quests.is_active("torres_gregge_recinto") and Quests.is_completed("torres_pane_cortesia") and Quests.get_progress("torres_gregge_recinto", "prendi_cesta") == prog_seconda and GameState.get_zona_selezionata() == "torres":
		_ok_msg("ripristino: dopo la chiusura si riprende dalla Missione 2 di Torres con i progressi salvati")
	else:
		_fail("ripristino errato: area=%s ripresa=%s attive=%s progresso=%d" % [area, ripresa, str(GameState.active_quests), Quests.get_progress("torres_gregge_recinto", "prendi_cesta")])
	# Pulsante Continua del menu principale
	var sc_menu := load("res://ui/main_menu.tscn") as PackedScene
	if sc_menu != null:
		var menu := sc_menu.instantiate() as Node
		add_child(menu)
		await get_tree().process_frame
		var testo := str(menu.call("_testo_continua"))
		if testo.contains("Missione 2 di 5") and testo.contains("Torres"):
			_ok_msg("menu: pulsante Continua riprende la Missione 2 di Torres")
		else:
			_fail("menu: testo Continua errato: " + testo)
		menu.queue_free()
		await get_tree().process_frame
	GameState.new_game("luca")
	Quests.reset_all()
	GameState.percorso_strict = true
	SaveSystem.erase()


func _test_dati() -> void:
	GameState.new_game("luca")
	Quests.reset_all()
	var lista := MissioniAree.tutte()
	if lista.size() == 16:
		_ok_msg("16 nuove missioni definite")
	else:
		_fail("missioni nuove attese 16, trovate %d" % lista.size())
	var aree := {"torres": 0, "arborea": 0, "calari": 0, "village": 0}
	for q_v in lista:
		var q := q_v as QuestData
		if q == null:
			_fail("quest nulla")
			continue
		if aree.has(q.area_id):
			aree[q.area_id] = int(aree[q.area_id]) + 1
		if q.reward_xp != 150 and q.reward_xp != 300:
			_fail(q.id + ": ricompensa in monete inattesa %d" % q.reward_xp)
		if q.badge_id == "" or MedalCatalog.get_medal(q.badge_id).is_empty():
			_fail(q.id + ": distintivo mancante " + q.badge_id)
		if q.hint1 == "" or q.hint2 == "" or q.hint3 == "":
			_fail(q.id + ": suggerimenti progressivi incompleti")
		if q.objectives.is_empty():
			_fail(q.id + ": nessun obiettivo")
		if Quests.get_quest(q.id) == null:
			_fail(q.id + ": non caricata in Quests")
	if int(aree["torres"]) == 5 and int(aree["arborea"]) == 5 and int(aree["calari"]) == 5 and int(aree["village"]) == 1:
		_ok_msg("5 Torres + 5 Arborea + 5 Calari + 1 Gallura")
	else:
		_fail("distribuzione missioni errata: " + str(aree))


func _test_monete_e_salvataggio() -> void:
	GameState.new_game("luca")
	if GameState.coins_earned != 0:
		_fail("coins_earned non azzerate da new_game")
	var ok1 := GameState.award_once("test.moneta", 150)
	var ok2 := GameState.award_once("test.moneta", 150)
	if not ok1 or ok2:
		_fail("award_once non una tantum")
	if GameState.coins_earned != 150 or GameState.xp != 150 or GameState.score != 150:
		_fail("monete/xp/score non coerenti: %d %d %d" % [GameState.coins_earned, GameState.xp, GameState.score])
	# raccolta reperto -> monete una tantum
	GameState.collect("village.bronzetto")
	if GameState.coins_earned != 250:
		_fail("reperto non ha dato 100 monete: %d" % GameState.coins_earned)
	# Pintadere: raccolta, contatore HUD e salvataggio/ripristino del numero
	var pin1 := GameState.raccogli_pintadera("test_pint_1")
	var pin2 := GameState.raccogli_pintadera("test_pint_2")
	var pin3 := GameState.raccogli_pintadera("test_pint_1")
	if not pin1 or not pin2 or pin3 or GameState.pintadere_raccolte != 2:
		_fail("pintadere: raccolta/conteggio errato (%d)" % GameState.pintadere_raccolte)
	var lbl_pin := Ui.get("_pintadera_count") as Label
	if lbl_pin == null or lbl_pin.text != "2":
		_fail("pintadere: contatore HUD non aggiornato (%s)" % (lbl_pin.text if lbl_pin != null else "null"))
	if not GameState.save_game():
		_fail("salvataggio monete fallito")
	GameState.new_game("luca")
	if GameState.coins_earned != 0:
		_fail("new_game non azzera monete")
	if GameState.pintadere_raccolte != 0 or not GameState.pintadere_ids.is_empty():
		_fail("new_game non azzera le pintadere")
	GameState.load_game()
	if GameState.coins_earned != 250:
		_fail("monete non ripristinate: %d" % GameState.coins_earned)
	if GameState.pintadere_raccolte != 2 or not GameState.ha_pintadera("test_pint_1") or not GameState.ha_pintadera("test_pint_2"):
		_fail("pintadere non ripristinate dopo load: %d %s" % [GameState.pintadere_raccolte, str(GameState.pintadere_ids)])
	elif lbl_pin == null or lbl_pin.text != "2":
		_fail("pintadere: contatore HUD non ripristinato dopo load")
	else:
		_ok_msg("monete uniche, una tantum, salvate e ripristinate; pintadere raccolte, contatore HUD e salvataggio ripristinati")


func _test_badge_vecchie() -> void:
	GameState.new_game("luca")
	Quests.reset_all()
	GameState.percorso_strict = false
	if not Quests.accept("pastore_recinto"):
		_fail("accettazione pastore_recinto fallita")
		GameState.percorso_strict = true
		return
	Quests.notify_event("repair", "staccionata")
	Quests.notify_event("meet_animal", "pecora")
	if not GameState.is_quest_completed("pastore_recinto"):
		_fail("pastore_recinto non completata")
	elif not ("badge_pastore_recinto" in GameState.medals):
		_fail("distintivo pastore_recinto non sbloccato")
	elif GameState.coins_earned < 150:
		_fail("monete pastore_recinto insufficienti: %d" % GameState.coins_earned)
	else:
		_ok_msg("missione storica: 150 monete + distintivo Pastore del recinto")
	GameState.percorso_strict = true


func _test_tutte_nuove() -> void:
	GameState.percorso_strict = false
	for q_v in MissioniAree.tutte():
		var q := q_v as QuestData
		GameState.new_game("luca")
		Quests.reset_all()
		if not Quests.accept(q.id):
			_fail(q.id + ": accettazione fallita")
			continue
		var base := GameState.coins_earned
		for obj_v in q.objectives:
			var o := obj_v as QuestObjective
			if o == null or o.optional:
				continue
			for k in range(o.required):
				if o.type == "collect_tool":
					GameState.add_tool(o.target_id)
				Quests.notify_event(o.type, o.target_id)
		if not GameState.is_quest_completed(q.id):
			_fail(q.id + ": non completata con gli eventi previsti")
			continue
		if not (q.badge_id in GameState.medals):
			_fail(q.id + ": distintivo non sbloccato " + q.badge_id)
		if GameState.coins_earned - base < q.reward_xp:
			_fail(q.id + ": monete non accreditate (prima %d dopo %d attese >=%d)" % [base, GameState.coins_earned, q.reward_xp])
	GameState.percorso_strict = true
	_ok_msg("tutte le 16 missioni: completamento + monete + distintivo")


func _test_azione() -> void:
	GameState.new_game("luca")
	Quests.reset_all()
	Quests.accept("torres_pane_cortesia")
	GameState.add_tool("pagnotta")
	Quests.notify_event("collect_tool", "pagnotta")
	var act := QuestActionComponent.new()
	act.action_type = "action"
	act.target_id = "torres_pane_consegnato"
	act.required_tools = ["pagnotta"]
	act.consume_tools = true
	act.prompt_text = "Consegna"
	add_child(act)
	act.interact()
	if Quests.get_progress("torres_pane_cortesia", "consegna_pane") == 1 and not GameState.has_tool("pagnotta") and act.used:
		_ok_msg("QuestActionComponent: consegna con consumo strumento e progresso missione")
	else:
		_fail("QuestActionComponent non ha consegnato/consumato: progresso=%d pagnotta=%s used=%s" % [Quests.get_progress("torres_pane_cortesia", "consegna_pane"), str(GameState.has_tool("pagnotta")), str(act.used)])
	act.queue_free()


func _test_ambiente_aree() -> void:
	# Pioggia diversa per Giudicato: Torres 7 min, Arborea 11 min, Calari 13 min, Gallura 18 min.
	var attesi := {"torres": 420.0, "arborea": 660.0, "calari": 780.0, "gallura": 1080.0, "village": 1080.0}
	var pioggia_ok := true
	for a_v in attesi.keys():
		if absf(AreaAmbiente.intervallo_pioggia(str(a_v)) - float(attesi[a_v])) > 0.1:
			pioggia_ok = false
			_fail("ambiente: pioggia %s = %.0f s (attesa %.0f s)" % [str(a_v), AreaAmbiente.intervallo_pioggia(str(a_v)), float(attesi[a_v])])
		if AreaAmbiente.durata_pioggia(str(a_v)) <= 0.0:
			pioggia_ok = false
	if pioggia_ok:
		_ok_msg("ambiente: pioggia per area (Torres 420 s, Arborea 660 s, Calari 780 s, Gallura 1080 s)")
	# Musica di sottofondo diversa per ogni Giudicato (stato diverso e file esistente).
	var area_prima := AudioManager.get_area()
	var zona_prima := AudioManager.get_zone()
	var ora_prima := AudioManager.get_time_of_day()
	var notte_prima := AudioManager.is_notte_audio()
	AudioManager.set_interno(false)
	AudioManager.set_pioggia(false)
	AudioManager.set_notte(false)
	AudioManager.set_time_of_day(12.0)
	var temi := {"gallura": "gallura_villaggio", "torres": "torres_villaggio", "arborea": "arborea_villaggio", "calari": "calari_villaggio"}
	var musica_ok := true
	for a_m in temi.keys():
		AudioManager.set_area(str(a_m))
		AudioManager.set_zone("villaggio")
		var st := AudioManager.get_desired_music_state()
		if st != str(temi[a_m]):
			musica_ok = false
			_fail("ambiente: tema villaggio %s = %s (atteso %s)" % [str(a_m), st, str(temi[a_m])])
	for a_f in ["gallura", "torres", "arborea", "calari"]:
		AudioManager.set_area(str(a_f))
		AudioManager.set_zone("foresta")
		var st2 := AudioManager.get_desired_music_state()
		var mp := AudioBank.music_path(st2)
		if mp == "" or not ResourceLoader.exists(mp):
			musica_ok = false
			_fail("ambiente: file musica mancante per %s (%s)" % [str(a_f), mp])
	if AudioBank.music_path("gallura_villaggio") == "" or not ResourceLoader.exists(AudioBank.music_path("gallura_villaggio")):
		musica_ok = false
		_fail("ambiente: manca mus_gallura_villaggio.ogg")
	if musica_ok:
		_ok_msg("ambiente: musica diversa per ogni Giudicato (temi e file distinti, inclusa Gallura villaggio)")
	AudioManager.set_area(area_prima)
	AudioManager.set_zone(zona_prima)
	AudioManager.set_time_of_day(ora_prima)
	AudioManager.set_notte(notte_prima)


func _test_autosave_online() -> void:
	# Autosalvataggio immediato su ogni avanzamento + riepilogo per account online.
	GameState.percorso_strict = false
	GameState.new_game("luca")
	Quests.reset_all()
	await get_tree().process_frame
	GameState.add_tool("vaso")
	if not bool(GameState.get("_autosave_richiesto")):
		_fail("autosave: cambio inventario non richiede il salvataggio immediato")
	var salvataggi_prima := int(GameState.get("salvataggi_eseguiti"))
	if not Quests.accept("calari_acqua_gregge"):
		_fail("autosave: accettazione missione fallita")
	Quests.notify_event("action", "calari_fonte_sud")
	Quests.notify_event("action", "calari_abbeveratoio")
	if not Quests.is_completed("calari_acqua_gregge"):
		_fail("autosave: missione non completata per il test")
	if int(GameState.get("salvataggi_eseguiti")) <= salvataggi_prima:
		_fail("autosave: completamento missione non salva automaticamente")
	else:
		_ok_msg("autosave: avanzamento punteggi/missioni e completamento salvano subito")
	var pr := GameState.get_progress_online()
	var comp: Array = pr.get("missioni_completate", []) as Array
	var trovata := false
	for c_v in comp:
		if typeof(c_v) == TYPE_DICTIONARY and str((c_v as Dictionary).get("id", "")) == "calari_acqua_gregge":
			trovata = true
	if trovata and int(pr.get("punteggio", -1)) == GameState.coins_earned and pr.has("missione_attiva") and pr.has("distintivi"):
		_ok_msg("account online: riepilogo punteggi e missioni (completate + attiva + distintivi) pronto")
	else:
		_fail("account online: riepilogo progressi incompleto")
	await get_tree().process_frame
	GameState.new_game("luca")
	Quests.reset_all()
	GameState.percorso_strict = true
	await get_tree().process_frame


func _test_oggetti_missioni() -> void:
	# Qualunque esemplare di strumento posseduto (anche preso in un'altra area)
	# completa subito l'obiettivo collect_tool della missione attiva.
	GameState.percorso_strict = false
	GameState.new_game("luca")
	Quests.reset_all()
	if not Quests.accept("calari_raccolto_pane"):
		_fail("oggetti: accettazione calari_raccolto_pane fallita")
	else:
		GameState.add_tool("cesta")
		if Quests.get_progress("calari_raccolto_pane", "prendi_cesta") == 1:
			_ok_msg("oggetti: qualunque Cesta posseduta completa l'obiettivo collect_tool")
		else:
			_fail("oggetti: collect_tool non sincronizzato con l'inventario (%d)" % Quests.get_progress("calari_raccolto_pane", "prendi_cesta"))
	# Missione accettata dopo azioni gia' compiute con un altro vaso:
	# il gioco le riconosce e completa la missione.
	GameState.new_game("luca")
	Quests.reset_all()
	GameState.add_tool("vaso")
	Quests.notify_event("action", "calari_fonte_sud")
	Quests.notify_event("action", "calari_abbeveratoio")
	if not Quests.accept("calari_acqua_gregge"):
		_fail("oggetti: accettazione calari_acqua_gregge fallita")
	elif Quests.is_completed("calari_acqua_gregge"):
		_ok_msg("oggetti: missione gia' fatta con un altro vaso riconosciuta e completata")
	else:
		_fail("oggetti: missione non riconosciuta (vaso=%d fonte=%d abb=%d)" % [
			Quests.get_progress("calari_acqua_gregge", "vaso"),
			Quests.get_progress("calari_acqua_gregge", "fonte"),
			Quests.get_progress("calari_acqua_gregge", "abbeveratoio")])
	GameState.new_game("luca")
	Quests.reset_all()
	GameState.percorso_strict = true


func _test_suggerimenti() -> void:
	GameState.new_game("luca")
	Quests.reset_all()
	if not Quests.accept("torres_pane_cortesia"):
		_fail("accettazione pane cortesia fallita")
		return
	if Quests.get_current_hint("torres_pane_cortesia") != "":
		_fail("suggerimento mostrato subito")
	Quests.call("_process_secondary_hints", 19.0)
	var h1 := Quests.get_current_hint("torres_pane_cortesia")
	if h1 == "":
		_fail("suggerimento base assente dopo 19 s")
	Quests.call("report_struggle", "test")
	Quests.call("report_struggle", "test")
	var h3 := Quests.get_current_hint("torres_pane_cortesia")
	if h3 == "" or h3 == h1:
		_fail("suggerimento esplicito non cambiato dopo errori ripetuti")
	else:
		_ok_msg("suggerimenti progressivi e testo esplicito dopo errori ripetuti")


func _completa_missione(q: QuestData) -> void:
	for obj_v in q.objectives:
		var o := obj_v as QuestObjective
		if o == null or o.optional:
			continue
		for k in range(o.required):
			if o.type == "collect_tool":
				GameState.add_tool(o.target_id)
			Quests.notify_event(o.type, o.target_id)


func _test_percorso() -> void:
	GameState.percorso_strict = true
	for area_v in MissioniAree.AREE_ORDINE:
		var area := str(area_v)
		GameState.new_game("luca")
		Quests.reset_all()
		var seq: Array = MissioniAree.percorso(area)
		var prima := Quests.avvia_percorso_area(area)
		if prima != str(seq[0]) or not Quests.is_active(str(seq[0])):
			_fail(area + ": il percorso non parte dalla Missione 1 (%s, attiva=%s)" % [prima, str(GameState.active_quests)])
			continue
		if Quests.can_accept(str(seq[1])):
			_fail(area + ": Missione 2 accettabile prima di completare la Missione 1")
		var completate_finora := 0
		for i in range(seq.size()):
			var qid := str(seq[i])
			var q := Quests.get_quest(qid)
			if q == null:
				_fail(area + ": missione mancante " + qid)
				break
			if i > 0:
				if not Quests.can_accept(qid):
					_fail(area + ": Missione %d non sbloccata dopo la precedente" % (i + 1))
					break
				if qid == "prova_capotribu":
					if not Quests.accept(qid):
						_fail("gallura: missione principale non accettabile come Missione 5")
						break
					completate_finora += 1
					# non completiamo la principale: basta verificare che sia la numero 5
					if MissioniAree.numero_missione(qid) != 5:
						_fail("prova_capotribu non numerata 5")
					break
				if not Quests.accept(qid):
					_fail(area + ": accettazione fallita per Missione %d (%s)" % [i + 1, qid])
					break
			if qid != "prova_capotribu":
				_completa_missione(q)
				if not GameState.is_quest_completed(qid):
					_fail(area + ": Missione %d non completata negli eventi di test" % (i + 1))
					break
				completate_finora += 1
			if i < seq.size() - 1:
				var succ := str(seq[i + 1])
				if str(succ) != "prova_capotribu" and not Quests.can_accept(succ):
					_fail(area + ": Missione %d non sbloccata dopo la %d" % [i + 2, i + 1])
					break
		if completate_finora >= 4 or area != "village":
			_ok_msg(area + ": percorso 1->5 sequenziale verificato (missione 1 automatica, blocco e sblocco)")
	# Controllo HUD: punteggio con missioni completate + tracker numerato.
	GameState.new_game("luca")
	Quests.reset_all()
	GameState.percorso_strict = true
	Quests.avvia_percorso_area("torres")
	Ui.update_status()
	var st := Ui.get("_status") as Label
	var qt := Ui.get("_quest_title") as Label
	if st != null and st.text.contains("Missioni completate: 0/20"):
		_ok_msg("HUD: punteggio mostra anche Missioni completate")
	else:
		_fail("HUD: Missioni completate assenti nel punteggio: " + (st.text if st != null else "null"))
	if qt != null and qt.text.contains("Missione 1 di 5"):
		_ok_msg("HUD: tracker mostra Missione 1 di 5")
	else:
		_fail("HUD: tracker senza numero missione: " + (qt.text if qt != null else "null"))


func _test_tracker_dettagli() -> void:
	GameState.new_game("luca")
	Quests.reset_all()
	GameState.percorso_strict = true
	GameState.current_area = "torres"
	Quests.avvia_percorso_area("torres")
	Ui.update_status()
	var scopo := Ui.get("_quest_scopo") as Label
	var box := Ui.get("_quest_steps_box") as VBoxContainer
	var h1 := Ui.get("_quest_scopo_header") as Label
	var h2 := Ui.get("_quest_steps_header") as Label
	if scopo != null and scopo.text.length() > 30 and scopo.text.contains("contadino"):
		_ok_msg("tracker: SCOPO della missione presente")
	else:
		_fail("tracker: SCOPO mancante o troppo corto")
	if box != null and box.get_child_count() > 0:
		var primo := box.get_child(0) as Label
		if primo != null and primo.text.contains("Pagnotta"):
			_ok_msg("tracker: COSA FARE elenca i passi (primo passo: Pagnotta)")
		else:
			_fail("tracker: primo passo inatteso: " + (primo.text if primo != null else "null"))
	else:
		_fail("tracker: elenco COSA FARE vuoto")
	if h1 != null and h1.text == "SCOPO DELLA MISSIONE" and h2 != null and h2.text == "COSA FARE":
		_ok_msg("tracker: intestazioni SCOPO DELLA MISSIONE / COSA FARE")
	else:
		_fail("tracker: intestazioni mancanti")
	# Missione principale: passi espliciti (Vaso nella capanna del Capotribu)
	GameState.new_game("luca")
	Quests.reset_all()
	GameState.percorso_strict = false
	Quests.start_mission_1()
	Ui.update_status()
	var boxm := Ui.get("_quest_steps_box") as VBoxContainer
	var testotutti := ""
	if boxm != null:
		for c in boxm.get_children():
			if c is Label:
				testotutti += (c as Label).text + "\n"
	if testotutti.contains("capanna del Capotribu"):
		_ok_msg("tracker main: passo esplicito 'capanna del Capotribu'")
	else:
		_fail("tracker main: passo capanna mancante")
	GameState.percorso_strict = true


func _test_help() -> void:
	var scn := load("res://ui/main_menu.tscn") as PackedScene
	if scn == null:
		_fail("Help: menu non caricato")
		return
	var menu := scn.instantiate() as Control
	add_child(menu)
	await get_tree().process_frame
	await get_tree().process_frame
	if not menu.has_method("_show_help"):
		_fail("Help: funzione _show_help mancante")
		menu.queue_free()
		return
	menu.call("_show_help")
	await get_tree().process_frame
	var panel := menu.get("_help_panel") as PanelContainer
	var txt := menu.find_child("HelpText", true, false) as Label
	if panel != null and panel.visible and txt != null and txt.text.contains("Monete del Tempo") and txt.text.contains("Missione 1") and txt.text.contains("Missioni completate") and txt.text.contains("Distintivi"):
		_ok_msg("Help nel menu: pannello con missioni, punteggi, monete, distintivi e progressi")
	else:
		_fail("Help non completo o non visibile")
	menu.queue_free()
	await get_tree().process_frame


func _verifica_pintadere_nuraghi(mondo: Node3D, area: String) -> void:
	var interni := mondo.find_children("NuragheInterno", "", true, false)
	var ok := true
	if interni.is_empty():
		_fail(area + ": nessun NuragheInterno per il controllo pintadere")
		return
	for n_v in interni:
		var nint := n_v as Node3D
		var tot := nint.find_children("Pintadera_*", "", true, false)
		if tot.size() < 6:
			ok = false
			_fail(area + ": nuraghe con solo %d pintadere interne (attese >=6)" % tot.size())
		var terr := nint.get_node_or_null("Terrazza") as Node3D
		if terr == null:
			ok = false
			_fail(area + ": Terrazza mancante nel nuraghe")
		else:
			var pt := terr.find_children("Pintadera_*", "", true, false)
			if pt.size() < 3:
				ok = false
				_fail(area + ": terrazza del nuraghe con solo %d pintadere (attese 3)" % pt.size())
		# Monotorre: 3 pintadere nella stanza (y bassa) + 3 lungo la scala (y alta).
		var diretti := 0
		var stanza := 0
		var scala := 0
		for c in nint.get_children():
			if c is Node3D and String(c.name).begins_with("Pintadera_"):
				diretti += 1
				if (c as Node3D).position.y > 0.9:
					scala += 1
				else:
					stanza += 1
		if diretti > 0 and (stanza < 3 or scala < 3):
			ok = false
			_fail(area + ": monotorre con stanza=%d scala=%d (attesi 3+3)" % [stanza, scala])
	# Camere dei nuraghi complessi: 3 nella stanza + 3 sulla scala.
	for z_v in mondo.find_children("Zona_camera*", "", true, false):
		var z := z_v as Node3D
		var pz := z.find_children("Pintadera_*", "", true, false)
		var stanza_c := 0
		var scala_c := 0
		for p in pz:
			if (p as Node3D).position.y > 0.9:
				scala_c += 1
			else:
				stanza_c += 1
		if stanza_c < 3 or scala_c < 3:
			ok = false
			_fail(area + ": camera nuraghe %s con stanza=%d scala=%d (attesi 3+3)" % [String(z.name), stanza_c, scala_c])
	if ok:
		_ok_msg(area + ": nuraghi con 3 pintadere in stanza + 3 sulla scala + 3 in terrazza")


func _test_missione_acqua_calari(mondo: Node3D) -> void:
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	var fonte := mondo.get_node_or_null("FonteSudCalari") as QuestActionComponent
	var abb := mondo.get_node_or_null("AbbeveratoioCalari") as QuestActionComponent
	var fonte_nuragica := mondo.get_node_or_null("FonteNuragica_Sud") as Node3D
	if pl == null or fonte == null or abb == null or fonte_nuragica == null:
		_fail("acqua calari: nodi o player mancanti")
		return
	var ws := fonte_nuragica.find_child("AcquaFonte", true, false) as WaterSourceComponent
	if ws == null or ws.action_target != "calari_fonte_sud":
		_fail("acqua calari: sorgente d'acqua con action_target mancante sulla Fonte Sud")
	# Scenario del bug: vaso preso altrove, fonte e abbeveratoio usati PRIMA di
	# accettare la missione, poi la missione viene accettata.
	GameState.percorso_strict = false
	GameState.new_game("luca")
	Quests.reset_all()
	if pl.has_method("svuota_vaso"):
		pl.call("svuota_vaso")
	GameState.add_tool("vaso")
	fonte.call("interact")
	var vaso_dopo_fonte := str(pl.call("get_vaso_stato")) if pl.has_method("get_vaso_stato") else ""
	if vaso_dopo_fonte != "FULL":
		_fail("acqua calari: FonteSudCalari non riempie il vaso (%s)" % vaso_dopo_fonte)
	abb.call("interact")
	var vaso_dopo_abb := str(pl.call("get_vaso_stato")) if pl.has_method("get_vaso_stato") else ""
	if vaso_dopo_abb != "EMPTY":
		_fail("acqua calari: abbeveratoio non svuota il vaso (%s)" % vaso_dopo_abb)
	if not fonte.can_interact() or not abb.can_interact():
		_fail("acqua calari: fonte/abbeveratoio non riutilizzabili dopo l'uso")
	if Quests.accept("calari_acqua_gregge"):
		if Quests.is_completed("calari_acqua_gregge"):
			_ok_msg("acqua calari: missione completata subito con vaso alternativo e azioni gia' fatte")
		else:
			# Se non completata subito, le azioni riutilizzabili devono permettere di finirla.
			fonte.call("interact")
			abb.call("interact")
			if Quests.is_completed("calari_acqua_gregge"):
				_ok_msg("acqua calari: missione completata ripetendo le azioni riutilizzabili")
			else:
				_fail("acqua calari: missione bloccata (vaso=%d fonte=%d abb=%d)" % [
					Quests.get_progress("calari_acqua_gregge", "vaso"),
					Quests.get_progress("calari_acqua_gregge", "fonte"),
					Quests.get_progress("calari_acqua_gregge", "abbeveratoio")])
	else:
		_fail("acqua calari: accettazione missione fallita")
	# Vaso vuoto all'abbeveratoio: non deve versare ne' avanzare.
	GameState.new_game("luca")
	Quests.reset_all()
	if pl.has_method("svuota_vaso"):
		pl.call("svuota_vaso")
	GameState.add_tool("vaso")
	Quests.accept("calari_acqua_gregge")
	abb.call("interact")
	if Quests.get_progress("calari_acqua_gregge", "abbeveratoio") != 0:
		_fail("acqua calari: l'abbeveratoio ha accettato un vaso vuoto")
	else:
		_ok_msg("acqua calari: l'abbeveratoio richiede il vaso pieno (nessun progresso a vuoto)")
	# E sulla fonte nuragica (FonteInteragibile) con vaso vuoto: riempie il vaso
	# e segna l'obiettivo calari_fonte_sud, anche con vaso preso altrove.
	GameState.new_game("luca")
	Quests.reset_all()
	if pl.has_method("svuota_vaso"):
		pl.call("svuota_vaso")
	GameState.add_tool("vaso")
	Quests.accept("calari_acqua_gregge")
	Ui.call("reset_energia")
	var fi := fonte_nuragica.get_node_or_null("FonteInteragibile")
	if fi != null:
		fi.call("interact")
	var vaso_dopo_e := str(pl.call("get_vaso_stato")) if pl.has_method("get_vaso_stato") else ""
	if vaso_dopo_e == "FULL" and Quests.get_progress("calari_acqua_gregge", "fonte") == 1:
		_ok_msg("acqua calari: E sulla Fonte Nuragica riempie il vaso e segna la Fonte Sud")
	else:
		_fail("acqua calari: E sulla fonte non riempie/segana (vaso=%s fonte=%d)" % [vaso_dopo_e, Quests.get_progress("calari_acqua_gregge", "fonte")])
	# R (AZIONE) con il Vaso equipaggiato vicino alla fonte: usa la sorgente d'acqua.
	if pl.has_method("svuota_vaso"):
		pl.call("svuota_vaso")
	pl.global_position = fonte_nuragica.global_position + Vector3(2.0, 0.4, 0.0)
	if pl.has_method("equip_tool"):
		pl.call("equip_tool", "vaso")
	for i in range(10):
		await get_tree().physics_frame
	for i in range(3):
		await get_tree().process_frame
	if pl.has_method("usa_strumento"):
		pl.call("usa_strumento")
	var vaso_dopo_r := str(pl.call("get_vaso_stato")) if pl.has_method("get_vaso_stato") else ""
	if vaso_dopo_r == "FULL":
		_ok_msg("acqua calari: R con il Vaso vicino alla fonte riempie il vaso")
	else:
		_fail("acqua calari: R vicino alla fonte non riempie il vaso (%s)" % vaso_dopo_r)
	Ui.call("reset_energia")
	GameState.new_game("luca")
	Quests.reset_all()
	GameState.percorso_strict = true


func _test_mondi() -> void:
	var casi := [
		["torres", "res://worlds/torres/torres_demo.tscn", [
			"NpcTorresContadino", "ConsegnaPaneTorres", "NpcTorresPastore", "CestaTorres", "CovoneTorres",
			"NpcTorresPellegrino", "OsservazioneSpiraliTorres", "OsservazioneSteleTorres",
			"FuocoSentieroTorres1", "FuocoSentieroTorres2",
			"CheckpointFuocoVettaTorres", "BraciereMissioneCapannaTorres", "NpcTorresCapotribu",
			"NpcTorresSacerdotessa", "CiotolaOffertaTorres", "CheckpointTerrazzaTorres", "BraciereMissioneTerrazzaTorres"]],
		["arborea", "res://worlds/arborea/arborea_demo.tscn", [
			"NpcArboreaTessitrice", "FusoArborea", "NpcArboreaPastore", "StaccionataArborea",
			"NpcArboreaMadre", "CiboMissionePagnottaArborea", "CiboMissioneFormaggioArborea",
			"CiboMissioneBanchettoArborea", "CiboMissioneBorracciaArborea", "ServiTavolaArborea",
			"NpcArboreaCapotribu", "CheckpointVettaArboreaOvest", "CheckpointVettaArboreaEst",
			"NpcArboreaSacerdotessa", "OsservazioneDomusArboreaO1", "OsservazioneDomusArboreaO4"]],
		["calari", "res://worlds/calari/calari_demo.tscn", [
			"NpcCalariContadino", "CestaCalari", "CovoneCalari", "NpcCalariPastore", "VasoCalari",
			"FonteSudCalari", "AbbeveratoioCalari", "NpcCalariPellegrina", "NutriCinghialeCalari",
			"OsservazioneSteleCalari", "OsservazioneSpiraliCalari", "NpcCalariCapotribu",
			"CheckpointFuochiLosa", "BraciereMissioneCapannaCalari", "NpcCalariSacerdotessa",
			"VasoPozzoCalari", "OsservazioneVascaPozzo", "RiempiVasoPozzo"]],
		["village", "res://worlds/village/village_demo.tscn", [
			"FaloMissioneSpiaggia", "CiotolaOffertaSpiaggia", "OsservazioneFenicotteriGallura",
			"TramontoSpiaggiaGallura", "TorciaFestaSpiaggia"]],
	]
	for caso_v in casi:
		var caso: Array = caso_v
		var area := String(caso[0])
		GameState.new_game("luca")
		Quests.reset_all()
		GameState.modo_visita = false
		GameState.zona_selezionata = area
		GameState.current_area = area
		var scn := load(String(caso[1])) as PackedScene
		if scn == null:
			_fail(area + ": scena non caricata")
			continue
		var mondo := scn.instantiate() as Node3D
		add_child(mondo)
		for i in range(8):
			await get_tree().process_frame
		var mancanti: Array[String] = []
		for nome_v in (caso[2] as Array):
			var nome := String(nome_v)
			if mondo.find_child(nome, true, false) == null:
				mancanti.append(nome)
		if area != "torres":
			var pio_a := mondo.get_node_or_null("Pioggia") as Pioggia
			if pio_a != null:
				var atteso_i := AreaAmbiente.intervallo_pioggia(area)
				if absf(float(pio_a.get("intervallo")) - atteso_i) > 0.1:
					_fail("%s: intervallo pioggia %.0f s (atteso %.0f s)" % [area, float(pio_a.get("intervallo")), atteso_i])
		if area == "village":
			var suon := mondo.find_child("Personaggio_Suonatore", true, false) as QuestNPC
			if suon == null or suon.quest_offer_id != "gallura_festa_spiaggia":
				mancanti.append("Personaggio_Suonatore(quest)")
		if mancanti.is_empty():
			_ok_msg(area + ": tutti i nodi missione presenti")
		else:
			_fail(area + ": nodi mancanti " + ", ".join(mancanti))
		var guida := mondo.find_child("GuidaMissione", true, false)
		if guida == null:
			_fail(area + ": GuidaMissione mancante")
		elif area == "calari":
			# Simula 2 minuti sullo stesso passo: la freccia dorata deve comparire.
			GameState.percorso_strict = true
			Quests.reset_all()
			Quests.avvia_percorso_area("calari")
			guida.call("_process", 0.01)
			guida.set("_timer", 130.0)
			guida.call("_process", 0.01)
			var freccia := guida.get("_freccia") as Node3D
			if freccia != null and freccia.visible:
				_ok_msg("GuidaMissione: freccia dorata visibile dopo 2 minuti sul passo")
			else:
				_fail("GuidaMissione: freccia non visibile dopo 2 minuti")
			# Pozzo Calari: il prato NON deve coprire il vano scala; acqua sorgente presente.
			var pozzo_c := mondo.get_node_or_null("PozzoSantaCristina") as Node3D
			var interno_c := pozzo_c.get_node_or_null("PozzoInterno") as Node3D if pozzo_c != null else null
			if interno_c == null:
				_fail("Calari: PozzoInterno mancante")
			else:
				var acqua := interno_c.find_child("AcquaVascaPozzo", true, false) as WaterSourceComponent
				if acqua == null or not acqua.is_spring:
					_fail("Calari: sorgente AcquaVascaPozzo mancante o non is_spring")
				var da := pozzo_c.to_global(Vector3(0.0, 1.0, 2.0))
				var a := pozzo_c.to_global(Vector3(0.0, -0.5, 2.0))
				var q := PhysicsRayQueryParameters3D.create(da, a)
				q.collision_mask = 1
				var colpo := mondo.get_world_3d().direct_space_state.intersect_ray(q)
				if colpo.is_empty():
					_ok_msg("Calari: foro nel prato libero sul vano scala del Pozzo + sorgente acqua")
				else:
					_fail("Calari: il terreno copre ancora il vano scala del Pozzo (hit y=%.2f)" % float((colpo.get("position", Vector3.ZERO) as Vector3).y))
			await _test_missione_acqua_calari(mondo)
		elif area == "torres":
			# Torres: pioggia ogni 7 minuti, 2 fiumi con shader acqua e suono.
			var pio_t := mondo.get_node_or_null("Pioggia") as Pioggia
			if pio_t == null or absf(float(pio_t.get("intervallo")) - 420.0) > 0.1:
				_fail("Torres: intervallo pioggia diverso da 420 s")
			var fiumi_ok := true
			for nome_fi in ["FiumeTorres1", "FiumeTorres2"]:
				var rad := mondo.get_node_or_null(nome_fi) as Node3D
				var acq := rad.get_node_or_null("Acqua") as MeshInstance3D if rad != null else null
				var mat_a := acq.material_override as ShaderMaterial if acq != null else null
				if acq == null or mat_a == null or mat_a.shader == null or not String(mat_a.shader.resource_path).contains("fiume.gdshader"):
					fiumi_ok = false
					_fail("Torres: fiume %s mancante o senza shader acqua" % nome_fi)
			if mondo.get_node_or_null("SuonoFiumeTorres1") == null or mondo.get_node_or_null("SuonoFiumeTorres2") == null:
				fiumi_ok = false
				_fail("Torres: suono dei fiumi mancante")
			if fiumi_ok:
				_ok_msg("Torres: 2 fiumi con acqua corrente e suono, pioggia ogni 7 minuti")
			# I fuochi ai piedi dei sentieri sono i focolari 3D esistenti (nessun
			# braciere/parallelepipedo grigio aggiuntivo di fianco) e sono
			# gli obiettivi della missione "I fuochi di Torres".
			if mondo.find_child("BraciereMissioneFuocoSentieroOvest", true, false) != null or mondo.find_child("BraciereMissioneFuocoSentieroEst", true, false) != null:
				_fail("Torres: braciere grigio extra ancora presente accanto ai focolari dei sentieri")
			var f_est := mondo.find_child("FuocoSentieroTorres2", true, false) as FaloNuragico
			if f_est == null or str(f_est.get("mission_objective")) != "fuoco_sentiero_torres_2" or f_est.get_node_or_null("AccensioneMissione") == null:
				_fail("Torres: il focolare del Sentiero Est non e' l'obiettivo della missione")
			else:
				GameState.percorso_strict = false
				GameState.new_game("luca")
				Quests.reset_all()
				Quests.accept("torres_fuochi")
				var acc := f_est.get_node_or_null("AccensioneMissione") as FlammableComponent
				if acc != null:
					acc.call("ignite")
				if Quests.get_progress("torres_fuochi", "fuoco_est") == 1 and f_est.is_acceso():
					f_est.call("accendi", false)
					if f_est.is_acceso():
						_ok_msg("Torres: focolare Sentiero Est acceso dalla missione senza braciere extra (resta acceso)")
					else:
						_fail("Torres: il focolare della missione si spegne col ciclo giorno/notte")
				else:
					_fail("Torres: accendendo il focolare Sentiero Est la missione non avanza")
				GameState.new_game("luca")
				Quests.reset_all()
				GameState.percorso_strict = true
		elif area == "village":
			# Il falo' della spiaggia e' il FaloNuragico esistente, senza braciere grigio di fianco.
			var f_spiaggia := mondo.find_child("FaloMissioneSpiaggia", true, false) as FaloNuragico
			if f_spiaggia == null or str(f_spiaggia.get("mission_objective")) != "falo_spiaggia_gallura" or f_spiaggia.get_node_or_null("AccensioneMissione") == null:
				_fail("Gallura: il falo' della spiaggia non e' l'obiettivo della missione")
			elif f_spiaggia.get_node_or_null("BaseBraciere") != null:
				_fail("Gallura: base braciere grigia extra vicino al falo' della spiaggia")
			else:
				GameState.percorso_strict = false
				GameState.new_game("luca")
				Quests.reset_all()
				Quests.accept("gallura_festa_spiaggia")
				var acc_sp := f_spiaggia.get_node_or_null("AccensioneMissione") as FlammableComponent
				if acc_sp != null:
					acc_sp.call("ignite")
				if Quests.get_progress("gallura_festa_spiaggia", "falo") == 1 and f_spiaggia.is_acceso():
					_ok_msg("Gallura: falo' della spiaggia acceso dalla missione senza braciere extra")
				else:
					_fail("Gallura: il falo' della spiaggia non completa l'obiettivo")
				GameState.new_game("luca")
				Quests.reset_all()
				GameState.percorso_strict = true
			# Esempio richiesto: dopo la torcia, la freccia porta al VASO nella capanna.
			GameState.percorso_strict = false
			GameState.new_game("luca")
			Quests.reset_all()
			Quests.accept("prova_capotribu")
			GameState.add_tool("torcia")
			Quests.notify_event("collect_tool", "torcia")
			guida.call("_process", 0.01)
			guida.set("_timer", 130.0)
			guida.call("_process", 0.01)
			var freccia_v := guida.get("_freccia") as Node3D
			var steps_v: Array = Quests.get_quest_steps("prova_capotribu")
			var secondo_ok := steps_v.size() >= 2 and String((steps_v[1] as Dictionary).get("target", "")) == "main_vaso" and String((steps_v[1] as Dictionary).get("testo", "")).contains("Vaso")
			if freccia_v != null and freccia_v.visible and secondo_ok:
				_ok_msg("GuidaMissione: freccia verso il VASO nella capanna del Capotribu (passo esplicito)")
			else:
				_fail("GuidaMissione: freccia verso il Vaso non visibile o passo errato")
		# Pintadere collezionabili: 200 sparse all'aperto + interne ai monumenti
		var pin_nodi := mondo.find_children("Pintadera_*", "", true, false)
		var pin_interni := 0
		for pv in pin_nodi:
			var pn := pv as Node3D
			if pn != null and pn.get_parent() != mondo:
				pin_interni += 1
		var pin_esterni := pin_nodi.size() - pin_interni
		if pin_esterni >= 300 and pin_interni >= 1:
			_ok_msg(area + ": pintadere nel mondo (%d all'aperto + %d negli interni)" % [pin_esterni, pin_interni])
		else:
			_fail(area + ": pintadere insufficienti (%d esterni, %d interni)" % [pin_esterni, pin_interni])
		_verifica_pintadere_nuraghi(mondo, area)
		if pin_nodi.size() > 0:
			var prima_pin := GameState.pintadere_raccolte
			var pin0 := pin_nodi[0] as Node3D
			if pin0 != null and pin0.has_method("forza_raccolta"):
				pin0.call("forza_raccolta")
				await get_tree().process_frame
				if GameState.pintadere_raccolte == prima_pin + 1:
					_ok_msg(area + ": pintadera raccolta e contata (%d)" % GameState.pintadere_raccolte)
				else:
					_fail(area + ": pintadera non contata")
		# Pioggia: timer, cambio musica/ambiente, danno energia e riparo
		if area == "calari":
			var pioggia := mondo.get_node_or_null("Pioggia") as Pioggia
			if pioggia == null:
				_fail("calari: nodo Pioggia mancante")
			else:
				AudioManager.set_interno(false)
				AudioManager.set_notte(false)
				AudioManager.set_time_of_day(10.0)
				pioggia.set("_timer", 779.9)
				pioggia.call("_process", 0.2)
				if not pioggia.is_pioggia_attiva() or AudioManager.get_desired_music_state() != "pioggia" or AudioManager.ambience.get_ambiente() != "pioggia":
					_fail("pioggia: non partita o musica/ambiente non cambiati (attiva=%s stato=%s amb=%s)" % [str(pioggia.is_pioggia_attiva()), AudioManager.get_desired_music_state(), AudioManager.ambience.get_ambiente()])
				else:
					_ok_msg("pioggia: parte dopo il timer di gioco e cambia musica e ambiente")
				var pl_p := get_tree().get_first_node_in_group("player") as Node3D
				Ui.call("reset_energia")
				Ui.call("imposta_energia", 50.0)
				pioggia.set("_esposizione", 0.0)
				if pl_p != null:
					pl_p.global_position = Vector3(190.0, 0.6, 512.0)
				pioggia.call("_process", 5.2)
				if absf(float(Ui.call("energia_attuale")) - 45.0) > 0.2:
					_fail("pioggia: sotto la pioggia 5 s atteso -5%% (energia=%.1f)" % float(Ui.call("energia_attuale")))
				else:
					_ok_msg("pioggia: 5 secondi sotto la pioggia tolgono 5% di energia")
				var cap_cal := mondo.get_node_or_null("CapannaVisitabile") as Node3D
				if cap_cal != null:
					if pl_p != null:
						pl_p.global_position = cap_cal.global_position + Vector3(0.0, 0.5, 0.0)
					Ui.call("imposta_energia", 50.0)
					pioggia.set("_esposizione", 0.0)
					pioggia.call("_process", 6.0)
					if absf(float(Ui.call("energia_attuale")) - 50.0) > 0.2:
						_fail("pioggia: dentro la capanna non si deve perdere energia (%.1f)" % float(Ui.call("energia_attuale")))
					else:
						_ok_msg("pioggia: dentro la capanna si e' al riparo")
				pioggia.forza_pioggia(false)
				Ui.call("reset_energia")
		mondo.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
