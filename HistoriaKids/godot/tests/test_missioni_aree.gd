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
	_test_suggerimenti()
	await _test_mondi()
	if _errori == 0:
		print("TEST_MISSIONI_AREE_OK (%d controlli)" % _ok)
		get_tree().quit(0)
	else:
		print("TEST_MISSIONI_AREE_FAIL (%d errori, %d ok)" % [_errori, _ok])
		get_tree().quit(1)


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
	if not GameState.save_game():
		_fail("salvataggio monete fallito")
	GameState.new_game("luca")
	if GameState.coins_earned != 0:
		_fail("new_game non azzera monete")
	GameState.load_game()
	if GameState.coins_earned != 250:
		_fail("monete non ripristinate: %d" % GameState.coins_earned)
	else:
		_ok_msg("monete uniche, una tantum, salvate e ripristinate")


func _test_badge_vecchie() -> void:
	GameState.new_game("luca")
	Quests.reset_all()
	if not Quests.accept("pastore_recinto"):
		_fail("accettazione pastore_recinto fallita")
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


func _test_tutte_nuove() -> void:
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


func _test_mondi() -> void:
	var casi := [
		["torres", "res://worlds/torres/torres_demo.tscn", [
			"NpcTorresContadino", "ConsegnaPaneTorres", "NpcTorresPastore", "CestaTorres", "CovoneTorres",
			"NpcTorresPellegrino", "OsservazioneSpiraliTorres", "OsservazioneSteleTorres",
			"BraciereMissioneFuocoSentieroOvest", "BraciereMissioneFuocoSentieroEst",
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
		if area == "village":
			var suon := mondo.find_child("Personaggio_Suonatore", true, false) as QuestNPC
			if suon == null or suon.quest_offer_id != "gallura_festa_spiaggia":
				mancanti.append("Personaggio_Suonatore(quest)")
		if mancanti.is_empty():
			_ok_msg(area + ": tutti i nodi missione presenti")
		else:
			_fail(area + ": nodi mancanti " + ", ".join(mancanti))
		mondo.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
