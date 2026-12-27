extends Node

## Test della Visita Divulgativa: mondo senza sistemi di gioco, 10 guide con
## testo, HUD visita, selezione guida per vicinanza, freccia direzionale e
## tipologia del monumento, pulsante voce assente.

var _errori := 0
var _ok := 0


func _ok_msg(msg: String) -> void:
	_ok += 1
	print("VISITA_OK ", msg)


func _fail(msg: String) -> void:
	_errori += 1
	print("VISITA_FAIL ", msg)


func _ready() -> void:
	await _esegui()


func _esegui() -> void:
	GameState.modo_visita = true
	GameState.current_area = "visita"
	GameState.set_camera_mode("first")
	Ui.hide_all()
	var scn := load("res://worlds/village/village_demo.tscn") as PackedScene
	if scn == null:
		_fail("scena village_demo non caricata")
		_concludi()
		return
	var mondo := scn.instantiate() as Node3D
	add_child(mondo)
	for i in range(5):
		await get_tree().process_frame
	if GameState.current_area == "visita":
		_ok_msg("area visita")
	else:
		_fail("current_area=" + GameState.current_area)
	for nodo_vietato in ["LottiVillaggio", "Missione1", "FaunaVillaggio", "EducationalNPC", "CollectibleBronzetto"]:
		if mondo.get_node_or_null(nodo_vietato) == null:
			_ok_msg("assente " + nodo_vietato)
		else:
			_fail("presente nodo di gioco " + nodo_vietato)
	var guide := get_tree().get_nodes_in_group("guide_visita")
	if guide.size() == 10:
		_ok_msg("10 guide")
	else:
		_fail("guide trovate: %d (attese 10)" % guide.size())
	var ids_visti: Array = []
	for g_v in guide:
		var g := g_v as GuidaVisita
		if g == null:
			_fail("guida non valida")
			continue
		ids_visti.append(g.guida_id)
		if g.nome == "" or g.titolo == "" or g.testo.length() < 40 or g.audio_path == "":
			_fail("dati incompleti guida " + g.guida_id)
		if g.tipo_monumento == "" or not g.tipo_monumento.begins_with("Visita "):
			_fail("tipologia monumento mancante per " + g.guida_id)
		if g.audio_path != "res://assets/audio/visita/%s.ogg" % g.guida_id:
			_fail("audio_path errato " + g.guida_id)
		if g.position.y < -5.0 or g.position.y > 90.0:
			_fail("quota guida fuori intervallo " + g.guida_id + " y=" + str(g.position.y))
	for atteso in ["nuraghe_monotorre", "santu_antine", "pozzo_santa_cristina", "pozzo_su_tempiesu", "tomba_giganti", "domus_janas", "domus_fate", "domus_necropoli", "capanna_capotribu", "casa_pastore_monte"]:
		if not ids_visti.has(atteso):
			_fail("guida mancante: " + atteso)
	for rimosso in ["nuraghe_losa", "casa_pastore_fiume"]:
		if ids_visti.has(rimosso):
			_fail("guida che non doveva esserci: " + rimosso)
	if ids_visti.size() == 10:
		_ok_msg("tutte le 10 guide previste presenti, senza Losa e casa pastore fiume")
	var guide_animate := 0
	for g_v in guide:
		var g := g_v as GuidaVisita
		if g != null and g.ha_animazione_saluto():
			guide_animate += 1
	if guide_animate == 10:
		_ok_msg("tutte le 10 guide hanno animazione di saluto/braccia")
	else:
		_fail("guide con animazione saluto: %d (attese 10)" % guide_animate)
	var hud := mondo.get_node_or_null("VisitaHud") as CanvasLayer
	if hud == null:
		_fail("VisitaHud mancante")
		_concludi()
		return
	_ok_msg("HUD visita presente")
	if not bool(hud.get("_started")):
		_ok_msg("overlay iniziale attivo")
	else:
		_fail("visita già avviata senza click")
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		_fail("player mancante")
		_concludi()
		return
	var char_btns: Dictionary = hud.get("_char_buttons")
	if char_btns.has("luca") and char_btns.has("sofia"):
		_ok_msg("bottoni Luca/Sofia presenti nell'overlay")
	else:
		_fail("bottoni Luca/Sofia mancanti nell'overlay")
	var char_row := hud.get("_char_row") as HBoxContainer
	if char_row != null and not char_row.visible:
		_ok_msg("in prima persona la scelta personaggio non viene mostrata")
	else:
		_fail("in prima persona la scelta personaggio non deve comparire")
	GameState.set_camera_mode("third")
	await get_tree().process_frame
	if char_row != null and char_row.visible:
		_ok_msg("in terza persona compare la scelta Luca/Sofia")
	else:
		_fail("in terza persona la scelta Luca/Sofia deve comparire")
	hud.call("_scegli_personaggio", "sofia")
	for i in range(3):
		await get_tree().process_frame
	var vd_sofia := player.get("_visual_data") as CharacterVisualData
	if GameState.selected_character == "sofia" and vd_sofia != null and vd_sofia.id == "sofia":
		_ok_msg("modello Sofia applicato al visitatore")
	else:
		_fail("selezione Sofia non applicata")
	hud.call("_scegli_personaggio", "luca")
	for i in range(2):
		await get_tree().process_frame
	var vd_luca := player.get("_visual_data") as CharacterVisualData
	if GameState.selected_character == "luca" and vd_luca != null and vd_luca.id == "luca":
		_ok_msg("modello Luca applicato al visitatore")
	else:
		_fail("selezione Luca non applicata")
	if player is PlayerController and (player as PlayerController).frozen:
		_ok_msg("player congelato durante overlay")
	else:
		_fail("player non congelato durante overlay")
	hud.call("_inizia_visita")
	for i in range(3):
		await get_tree().process_frame
	if player is PlayerController and not (player as PlayerController).frozen:
		_ok_msg("player libero dopo Inizia la visita")
	else:
		_fail("player ancora congelato dopo avvio")
	var vicina_lbl := hud.get("_nearest_label") as Label
	if vicina_lbl != null and vicina_lbl.visible and vicina_lbl.text.contains("Guida più vicina"):
		_ok_msg("indicazione guida più vicina visibile all'avvio")
	else:
		_fail("indicazione guida più vicina mancante all'avvio")
	if vicina_lbl != null and vicina_lbl.text.contains("Visita "):
		_ok_msg("tipologia del monumento mostrata nell'indicazione")
	else:
		_fail("tipologia del monumento mancante nell'indicazione: " + (vicina_lbl.text if vicina_lbl != null else "label assente"))
	var nearest_box := hud.get("_nearest_box") as HBoxContainer
	var nearest_arrow := hud.get("_nearest_arrow") as Control
	if nearest_box != null and nearest_box.visible and nearest_arrow != null and nearest_arrow.visible:
		_ok_msg("freccia direzionale visibile accanto alla guida più vicina")
	else:
		_fail("freccia direzionale o contenitore indicazione mancante")
	if nearest_arrow != null:
		var rot1 := nearest_arrow.rotation
		var yaw0 := float(player.get("yaw")) if "yaw" in player else 0.0
		player.set("yaw", yaw0 + PI * 0.5)
		for i in range(3):
			await get_tree().process_frame
		var rot2 := nearest_arrow.rotation
		player.set("yaw", yaw0)
		if absf(wrapf(rot2 - rot1, -PI, PI)) > 0.4:
			_ok_msg("la freccia ruota seguendo la direzione del visitatore")
		else:
			_fail("la freccia non ruota con la direzione del visitatore (%.2f -> %.2f)" % [rot1, rot2])
	# Avvicina il player alla prima guida: il pannello deve mostrare il testo
	var g0 := guide[0] as GuidaVisita
	player.global_position = g0.global_position + Vector3(1.6, 0.2, 0.0)
	for i in range(6):
		await get_tree().process_frame
	var attiva := hud.get("_guida_attiva") as GuidaVisita
	if attiva == g0:
		_ok_msg("guida selezionata per vicinanza")
	else:
		_fail("guida attiva errata")
	if g0.sta_salutando():
		_ok_msg("guida si gira e saluta/muove le braccia all'avvicinarsi")
	else:
		_fail("guida non sta salutando il visitatore vicino")
	# La guida deve guardare davvero il visitatore (fronte del modello verso di lui)
	for i in range(45):
		await get_tree().process_frame
	var visual_g := g0.get_node_or_null("Visual") as Node3D
	if visual_g != null:
		var fronte := -visual_g.global_transform.basis.z.normalized()
		var verso_visit := player.global_position - g0.global_position
		verso_visit.y = 0.0
		if verso_visit.length() > 0.001:
			verso_visit = verso_visit.normalized()
			if fronte.dot(verso_visit) > 0.85:
				_ok_msg("guida girata verso il visitatore (fronte corretta)")
			else:
				_fail("guida non guarda il visitatore: dot=%.2f" % fronte.dot(verso_visit))
		else:
			_fail("distanza guida-visitatore nulla")
	else:
		_fail("nodo Visual guida mancante")
	# Piccolo movimento del corpo quando il visitatore e' vicino
	if visual_g != null and absf(visual_g.position.y) > 0.001:
		_ok_msg("guida fa piccoli movimenti mentre accoglie il visitatore")
	else:
		_fail("nessun piccolo movimento della guida vicino al visitatore")
	var pannello := hud.get("_guide_panel") as PanelContainer
	if pannello != null and pannello.visible:
		_ok_msg("pannello guida visibile")
	else:
		_fail("pannello guida non visibile")
	var tipo_lbl := hud.get("_guide_type") as Label
	if tipo_lbl != null and tipo_lbl.text.contains("Visita un nuraghe"):
		_ok_msg("tipologia monumento nel pannello guida (Visita un nuraghe)")
	else:
		_fail("tipologia monumento errata nel pannello guida: " + (tipo_lbl.text if tipo_lbl != null else "label assente"))
	if vicina_lbl != null and not vicina_lbl.visible:
		_ok_msg("indicazione guida più vicina nascosta vicino alla guida")
	else:
		_fail("indicazione guida più vicina ancora visibile vicino alla guida")
	var btn := hud.get("_listen_btn") as Button
	if btn != null and btn.disabled:
		_ok_msg("Ascolta disabilitato senza file audio")
	else:
		_fail("Ascolta dovrebbe essere disabilitato senza voce")
	if g0.ha_voce():
		_fail("voce inattesa presente per " + g0.guida_id)
	else:
		_ok_msg("voce assente come previsto")
	# Porta il player lontano: pannello nascosto
	player.global_position = Vector3(0.0, 0.3, 16.0)
	for i in range(6):
		await get_tree().process_frame
	if pannello != null and not pannello.visible:
		_ok_msg("pannello nascosto lontano dalle guide")
	else:
		_fail("pannello ancora visibile lontano")
	if not g0.sta_salutando():
		_ok_msg("guida torna in attesa quando il visitatore si allontana")
	else:
		_fail("guida ancora in saluto dopo l'allontanamento")
	_concludi()


func _concludi() -> void:
	GameState.modo_visita = false
	GameState.set_camera_mode("first")
	GameState.set_character("luca")
	if _errori == 0:
		print("TEST_VISITA_OK (%d controlli)" % _ok)
	else:
		print("TEST_VISITA_FAIL (%d errori, %d ok)" % [_errori, _ok])
	await get_tree().process_frame
	get_tree().quit(0 if _errori == 0 else 1)
