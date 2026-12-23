extends Node

func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	InputActions.ensure()
	Quests.start_mission_1()
	var sc: PackedScene = load("res://worlds/village/village_demo.tscn") as PackedScene
	if sc == null:
		print("NV_FAIL scena")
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
	var cam := Camera3D.new()
	cam.fov = 78.0
	cam.far = 500.0
	add_child(cam)
	cam.make_current()
	# --- casa del pastore interno con i 6 nuovi oggetti
	var casa_est := world.find_child("CasaPastore", true, false) as Node3D
	var interno := world.find_child("CasaPastoreInterno", true, false) as Node3D
	if interno != null:
		cam.fov = 75.0
		cam.global_position = interno.to_global(Vector3(-3.2, 1.85, 2.55))
		cam.look_at(interno.to_global(Vector3(0.2, 1.05, -1.2)), Vector3.UP)
		for i in range(12):
			await get_tree().process_frame
		await _scatta("/work/nv_casa1.png")
		cam.global_position = interno.to_global(Vector3(3.35, 1.65, 2.45))
		cam.look_at(interno.to_global(Vector3(-1.2, 1.05, -1.6)), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_casa2.png")
		cam.global_position = interno.to_global(Vector3(-0.4, 1.55, 2.55))
		cam.look_at(interno.to_global(Vector3(0.2, 0.75, 0.6)), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_casa_focolare.png")
	# --- nuovo contadino davanti alla casa (zappa alzata e a terra)
	if casa_est != null:
		var vita := casa_est.get_node_or_null("VitaCasaPastore") as Node3D
		var cont := casa_est.get_node_or_null("VitaCasaPastore/ContadinoNuragico") as Node3D
		if vita != null and cont != null:
			vita.set("_cont_stato", "zappa")
			vita.set("_cont_timer", 999.0)
			vita.set("_cont_parla", false)
			cont.visible = true
			var ci := interno.get_node_or_null("ContadinoInCasa") as Node3D if interno != null else null
			if ci != null:
				ci.visible = false
			cam.fov = 70.0
			cam.global_position = casa_est.to_global(Vector3(-2.4, 1.65, 6.2))
			cam.look_at(Vector3(cont.global_position.x, cont.global_position.y + 0.9, cont.global_position.z), Vector3.UP)
			vita.set("_cont_hoe", 0.12)
			for i in range(3):
				await get_tree().process_frame
			vita.set("_cont_hoe", 0.46)
			vita.set_process(false)
			vita.call("_process", 0.0)
			await get_tree().process_frame
			await _scatta("/work/nv_contadino_alza.png")
			vita.set("_cont_hoe", 0.95)
			vita.call("_process", 0.0)
			await get_tree().process_frame
			await _scatta("/work/nv_contadino_zappa.png")
			vita.set_process(true)
			# vista frontale ravvicinata
			var front := cont.global_position + Vector3(0.0, 0.0, 2.4)
			cam.global_position = front + Vector3(0.6, 1.5, 0.0)
			cam.look_at(cont.global_position + Vector3(0.0, 0.95, 0.0), Vector3.UP)
			for i in range(6):
				await get_tree().process_frame
			await _scatta("/work/nv_contadino_fronte.png")
	# --- Aiuto contadino in piazza
	var aiuto := world.get_node_or_null("Personaggio_AiutoContadino") as Node3D
	if aiuto != null:
		cam.fov = 55.0
		cam.global_position = aiuto.global_position + Vector3(2.6, 1.55, 3.0)
		cam.look_at(aiuto.global_position + Vector3(0.0, 0.9, 0.0), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_aiuto_contadino.png")
	# --- capanna del Capotribu: fumo da lontano e niente fiamma gialla
	var capanna := world.get_node_or_null("CapannaVisitabile") as Node3D
	if capanna != null:
		var mis := world.get_node_or_null("Missione1") as Node
		if mis != null:
			var beacon := mis.call("get_indicatore") as Node3D
			if beacon != null:
				beacon.visible = true
		cam.fov = 55.0
		cam.global_position = capanna.global_position + Vector3(18.0, 8.0, 22.0)
		cam.look_at(capanna.global_position + Vector3(0.0, 5.5, 0.0), Vector3.UP)
		for i in range(20):
			await get_tree().process_frame
		await _scatta("/work/nv_capanna_fumo.png")
		cam.global_position = capanna.global_position + Vector3(10.0, 4.0, 15.0)
		cam.look_at(capanna.global_position + Vector3(0.0, 4.5, 0.0), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_capanna_vicino.png")
	# --- Santu Antine prima camera: ocra e spirali
	var nura := world.get_node_or_null("NuragheSantuAntine") as Node3D
	var sint := nura.get_node_or_null("NuragheInterno") as Node3D if nura != null else null
	if sint != null:
		var zones: Dictionary = sint.get("_zones") as Dictionary
		var zr := (zones["camera1"] as Dictionary)["node"] as Node3D
		sint.set_process(false)
		sint.set("_modo", "interno")
		sint.call("_aggiorna_ciclo")
		sint.set("_zona", "camera1")
		sint.call("_aggiorna_luci_notte", float(sint.get("_notte")))
		cam.fov = 82.0
		cam.global_position = zr.to_global(Vector3(0.0, 1.6, -1.75))
		cam.look_at(zr.to_global(Vector3(0.0, 1.5, 2.9)), Vector3.UP)
		for i in range(12):
			await get_tree().process_frame
		await _scatta("/work/nv_santu_camera1_davanti.png")
		cam.global_position = zr.to_global(Vector3(0.0, 1.5, 1.7))
		cam.look_at(zr.to_global(Vector3(0.0, 1.4, -2.8)), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_santu_camera1_retro.png")
		cam.global_position = zr.to_global(Vector3(-1.2, 1.55, -0.6))
		cam.look_at(zr.to_global(Vector3(2.3, 1.4, -0.9)), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_santu_camera1_lato.png")
	print("NV_OK")
	get_tree().quit(0)


func _scatta(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("NV_FAIL img")
		return
	var err := img.save_png(file)
	print("NV_SHOT ", file, " err=", err)
