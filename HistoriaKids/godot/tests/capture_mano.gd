extends Node

## Cattura ravvicinata della mano in prima persona con gli strumenti equipaggiati.
## Uso: xvfb-run -a godot --path . --rendering-driver opengl3 res://tests/capture_mano.tscn

func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.percorso_strict = false
	InputActions.ensure()
	Quests.start_mission_1()
	var sc: PackedScene = load("res://worlds/village/village_demo.tscn") as PackedScene
	if sc == null:
		print("MANO_FAIL: scena non caricata")
		get_tree().quit(1)
		return
	var world := sc.instantiate() as Node3D
	add_child(world)
	for i in range(30):
		await get_tree().process_frame
	Ui.hide_all()
	var ciclo := world.get_node_or_null("CicloGiornoNotte") as Node
	if ciclo != null:
		ciclo.call("imposta_tempo", 10.0)
	var pl := get_tree().get_first_node_in_group("player") as CharacterBody3D
	var capanna := world.get_node_or_null("CapannaVisitabile") as Node3D
	pl.global_position = capanna.to_global(Vector3(0.0, 0.18, 9.0))
	pl.set("yaw", capanna.rotation.y)
	pl.velocity = Vector3.ZERO
	pl.call("imposta_prima_persona", true)
	var pcam := pl.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
	if pcam != null:
		pcam.make_current()
	for tool in ["torcia", "corda", "tavola", "vaso", "bastone", "cesta"]:
		if not GameState.has_tool(tool):
			GameState.add_tool(tool)
		pl.call("equip_tool", tool)
		if tool == "torcia":
			pl.call("set_torch_active", true)
		else:
			pl.call("set_torch_active", false)
		for i in range(12):
			await get_tree().process_frame
		await _scatta("/work/mano_%s.png" % tool)
	# esterno della casa del pastore con fumo, madre/bambino e contadino
	var casa_est := world.get_node_or_null("TerritorioExtra/MontePulchiana/CasaPastore") as Node3D
	if casa_est == null:
		casa_est = world.find_child("CasaPastore", true, false) as Node3D
	var interno := world.find_child("CasaPastoreInterno", true, false) as Node3D
	if casa_est != null:
		pl.call("equip_tool", "")
		pl.set("equipped_tool", "")
		pl.call("_aggiorna_modello_strumento")
		pl.call("set_torch_active", false)
		Ui.hide_all()
		# assicura il contadino con zappa fuori, intento a zappare
		var vita_c := casa_est.get_node_or_null("VitaCasaPastore") as Node3D
		if vita_c != null:
			vita_c.set("_cont_stato", "zappa")
			vita_c.set("_cont_timer", 999.0)
			vita_c.set("_cont_parla", false)
		var cam_est := Camera3D.new()
		cam_est.fov = 70.0
		cam_est.far = 200.0
		add_child(cam_est)
		cam_est.global_position = casa_est.to_global(Vector3(0.6, 3.0, 13.2))
		cam_est.look_at(casa_est.to_global(Vector3(0.8, 1.9, 3.0)), Vector3.UP)
		cam_est.make_current()
		for i in range(16):
			await get_tree().process_frame
		await _scatta("/work/vis_casa_vita.png")
		cam_est.global_position = casa_est.to_global(Vector3(-2.4, 1.7, 8.3))
		cam_est.look_at(casa_est.to_global(Vector3(-2.4, 1.1, 4.4)), Vector3.UP)
		for i in range(10):
			await get_tree().process_frame
		await _scatta("/work/vis_casa_vita_davanti.png")
		var cont_p := casa_est.get_node_or_null("VitaCasaPastore/ContadinoNuragico") as Node3D
		if cont_p != null:
			cam_est.global_position = casa_est.to_global(Vector3(-2.7, 1.55, 6.6))
			cam_est.look_at(cont_p.global_position + Vector3(0.0, 0.85, 0.0), Vector3.UP)
			for i in range(10):
				await get_tree().process_frame
			await _scatta("/work/vis_contadino_zappa.png")
	# interno della casa del pastore: veduta d'insieme e vista dalla porta
	if interno != null:
		pl.call("equip_tool", "")
		pl.set("equipped_tool", "")
		pl.call("_aggiorna_modello_strumento")
		pl.call("set_torch_active", false)
		Ui.hide_all()
		var cam_int := Camera3D.new()
		cam_int.fov = 75.0
		cam_int.far = 200.0
		add_child(cam_int)
		cam_int.global_position = interno.to_global(Vector3(-3.2, 1.85, 2.55))
		cam_int.look_at(interno.to_global(Vector3(0.2, 1.05, -1.2)), Vector3.UP)
		cam_int.make_current()
		for i in range(14):
			await get_tree().process_frame
		await _scatta("/work/vis_casa_interno_1.png")
		cam_int.global_position = interno.to_global(Vector3(3.3, 1.65, 2.45))
		cam_int.look_at(interno.to_global(Vector3(-1.0, 1.1, -1.6)), Vector3.UP)
		for i in range(10):
			await get_tree().process_frame
		await _scatta("/work/vis_casa_interno_2.png")
		cam_int.global_position = interno.to_global(Vector3(-3.3, 1.55, -2.2))
		cam_int.look_at(interno.to_global(Vector3(1.4, 1.0, 1.2)), Vector3.UP)
		for i in range(10):
			await get_tree().process_frame
		await _scatta("/work/vis_casa_interno_3.png")
	# Pozzo di notte: camera buia con torcia e vista dell'oculo con la luna piena
	var pozzo_int := world.get_node_or_null("PozzoSantaCristina/PozzoInterno") as Node3D
	if pozzo_int == null:
		# fallback: cerca per nome
		pozzo_int = world.find_child("PozzoInterno", true, false) as Node3D
	if pozzo_int != null:
		if ciclo != null:
			ciclo.call("imposta_tempo", 440.0)
		pl.call("imposta_prima_persona", true)
		var p_int := pozzo_int.to_global(Vector3(0.0, -4.32, -3.44))
		pl.global_position = p_int
		pl.velocity = Vector3.ZERO
		pl.set("yaw", 0.0)
		pl.set("pitch", 0.0)
		var piv_p := pl.get_node_or_null("CameraPivot") as Node3D
		if piv_p != null:
			piv_p.rotation.y = 0.0
		if pcam != null:
			pcam.make_current()
		pl.call("equip_tool", "torcia")
		pl.call("set_torch_active", false)
		for i in range(12):
			await get_tree().process_frame
		await _scatta("/work/vis_pozzo_notte_buio.png")
		pl.call("set_torch_active", true)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/vis_pozzo_notte_torcia.png")
		# guarda in alto verso l'oculo con la luna piena
		var cam_oc := Camera3D.new()
		cam_oc.fov = 70.0
		cam_oc.far = 200.0
		add_child(cam_oc)
		cam_oc.global_position = pozzo_int.to_global(Vector3(0.0, -3.65, -1.7))
		cam_oc.look_at(pozzo_int.to_global(Vector3(0.0, -0.55, -3.44)), Vector3.UP)
		cam_oc.make_current()
		for i in range(10):
			await get_tree().process_frame
		await _scatta("/work/vis_pozzo_notte_oculo.png")
		pl.call("set_torch_active", false)
	# interno visitabile del nuraghe monotorre: di giorno e di notte
	var nura := world.get_node_or_null("Nuraghe") as Node3D
	var nura_int := nura.get_node_or_null("NuragheInterno") as Node3D if nura != null else null
	if nura_int != null:
		if ciclo != null:
			ciclo.call("imposta_tempo", 10.0)
		Ui.hide_all()
		var cam_n := Camera3D.new()
		cam_n.fov = 78.0
		cam_n.far = 400.0
		add_child(cam_n)
		cam_n.global_position = nura_int.to_global(Vector3(0.0, 1.55, -1.62))
		cam_n.look_at(nura_int.to_global(Vector3(0.0, 1.48, 2.9)), Vector3.UP)
		cam_n.make_current()
		for i in range(18):
			await get_tree().process_frame
		await _scatta("/work/vis_nuraghe_interno.png")
		cam_n.global_position = nura_int.to_global(Vector3(0.0, 1.45, -0.55))
		cam_n.look_at(nura_int.to_global(Vector3(0.0, 1.55, -2.95)), Vector3.UP)
		for i in range(12):
			await get_tree().process_frame
		await _scatta("/work/vis_nuraghe_scala_ingresso.png")
		cam_n.global_position = nura_int.to_global(Vector3(0.0, 0.72, -2.25))
		cam_n.look_at(nura_int.to_global(Vector3(0.0, 3.1, -9.2)), Vector3.UP)
		for i in range(12):
			await get_tree().process_frame
		await _scatta("/work/vis_nuraghe_scala.png")
		cam_n.global_position = nura_int.to_global(Vector3(0.0, 1.35, 1.35))
		cam_n.look_at(nura_int.to_global(Vector3(0.0, 4.55, -0.9)), Vector3.UP)
		for i in range(12):
			await get_tree().process_frame
		await _scatta("/work/vis_nuraghe_tholos.png")
		var terrazza := nura_int.get_node_or_null("Terrazza") as Node3D
		if terrazza != null:
			cam_n.global_position = terrazza.to_global(Vector3(0.5, 1.58, -2.15))
			cam_n.look_at(terrazza.to_global(Vector3(-0.3, 0.85, 3.4)), Vector3.UP)
			for i in range(16):
				await get_tree().process_frame
			await _scatta("/work/vis_nuraghe_terrazza.png")
			cam_n.global_position = terrazza.to_global(Vector3(-1.9, 1.6, 1.2))
			cam_n.look_at(terrazza.to_global(Vector3(0.0, 1.3, -3.7)), Vector3.UP)
			for i in range(10):
				await get_tree().process_frame
			await _scatta("/work/vis_nuraghe_terrazza_porta.png")
		cam_n.global_position = nura_int.to_global(Vector3(0.0, 1.55, -1.62))
		cam_n.look_at(nura_int.to_global(Vector3(0.0, 1.48, 2.9)), Vector3.UP)
		if ciclo != null:
			ciclo.call("imposta_tempo", 440.0)
		for i in range(20):
			await get_tree().process_frame
		await _scatta("/work/vis_nuraghe_notte_buio.png")
		if ciclo != null:
			ciclo.call("imposta_tempo", 10.0)
		for i in range(6):
			await get_tree().process_frame
	# fuochi notturni in cima alle torri dei nuraghi
	if ciclo != null:
		ciclo.call("imposta_tempo", 440.0)
	for nome in ["Nuraghe", "NuragheSantuAntine", "NuragheLosa", "Nuraghe2"]:
		var ed := world.get_node_or_null(nome) as Node3D
		var fuoco := ed.get_node_or_null("FuocoTorre") as Node3D if ed != null else null
		if fuoco != null:
			var c_t := Camera3D.new()
			c_t.fov = 60.0
			c_t.far = 400.0
			add_child(c_t)
			c_t.global_position = fuoco.global_position + Vector3(16.0, 3.0, 24.0)
			c_t.look_at(fuoco.global_position + Vector3(0.0, 0.6, 0.0), Vector3.UP)
			c_t.make_current()
			for i in range(12):
				await get_tree().process_frame
			await _scatta("/work/vis_torre_%s.png" % nome)
	if ciclo != null:
		ciclo.call("imposta_tempo", 10.0)
	# HUD con etichetta versione/FPS sotto il joystick e pulsante STRUMENTI
	Ui.show_hud()
	Ui.call("_build_touch")
	var cam_hud := Camera3D.new()
	cam_hud.fov = 70.0
	cam_hud.far = 300.0
	add_child(cam_hud)
	cam_hud.global_position = Vector3(15.0, 7.0, 28.0)
	cam_hud.look_at(Vector3(0.0, 5.0, -10.0), Vector3.UP)
	cam_hud.make_current()
	for i in range(28):
		await get_tree().process_frame
	await _scatta("/work/vis_hud.png")
	# barra Energia al 30% con avviso e audio drammatico
	Ui.call("imposta_energia", 30.0)
	for i in range(5):
		await get_tree().process_frame
	await _scatta("/work/vis_hud_energia.png")
	Ui.call("reset_energia")
	for i in range(3):
		await get_tree().process_frame
	# mappa di tutto il gioco con obiettivi missione lampeggianti
	Ui.call("open_map")
	for i in range(14):
		await get_tree().process_frame
	await _scatta("/work/vis_mappa.png")
	Ui.call("close_map")
	for i in range(3):
		await get_tree().process_frame
	# schermata di caricamento con barra
	Ui.call("mostra_caricamento", "Caricamento del villaggio...")
	Ui.call("aggiorna_caricamento", 0.62)
	for i in range(4):
		await get_tree().process_frame
	await _scatta("/work/vis_caricamento.png")
	Ui.call("nascondi_caricamento")
	print("MANO_SHOT_OK")
	get_tree().quit(0)


func _scatta(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("MANO_FAIL: immagine nulla")
		return
	var err := img.save_png(file)
	print("MANO_SHOT ", file, " err=", err)
