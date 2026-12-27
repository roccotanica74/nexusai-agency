extends Node

func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.percorso_strict = false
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
	var monte := world.find_child("MontePulchiana", true, false) as Node3D
	if monte == null:
		# prova con il nodo che contiene la casa del pastore
		var pl := get_tree().get_first_node_in_group("player") as Node3D
		if pl != null and pl.get_parent() != null:
			monte = pl.get_parent().find_child("CasaPastore", true, false) as Node3D
			if monte != null:
				monte = monte.get_parent() as Node3D
	var casa_est := world.find_child("CasaPastore", true, false) as Node3D
	var interno := world.find_child("CasaPastoreInterno", true, false) as Node3D
	# --- interno casa: tavolo grande con banchetto/pagnotta/borraccia, tavolino con formaggio
	if interno != null:
		cam.fov = 75.0
		cam.global_position = interno.to_global(Vector3(0.6, 1.65, 1.9))
		cam.look_at(interno.to_global(Vector3(2.5, 0.75, -0.55)), Vector3.UP)
		for i in range(12):
			await get_tree().process_frame
		await _scatta("/work/nv_tavolo_grande.png")
		cam.global_position = interno.to_global(Vector3(0.4, 1.6, 2.7))
		cam.look_at(interno.to_global(Vector3(-1.85, 0.62, 1.45)), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_tavolino.png")
		# tessitrice davanti al telaio
		cam.global_position = interno.to_global(Vector3(-1.35, 1.5, -0.25))
		cam.look_at(interno.to_global(Vector3(-3.35, 1.0, -0.95)), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_tessitrice.png")
		# giaciglio in fondo tra le panche
		cam.global_position = interno.to_global(Vector3(0.1, 1.45, -1.15))
		cam.look_at(interno.to_global(Vector3(-0.35, 0.28, -2.97)), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_giaciglio.png")
		# cinque vasi in terracotta nell'angolo sud-ovest
		cam.global_position = interno.to_global(Vector3(-1.5, 1.35, 1.0))
		cam.look_at(interno.to_global(Vector3(-3.35, 0.32, 2.45)), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_vasi_angolo.png")
	# --- contadino fuori: zappa e camminata
	if casa_est != null:
		var vita := casa_est.get_node_or_null("VitaCasaPastore") as Node3D
		var cont := casa_est.get_node_or_null("VitaCasaPastore/ContadinoNuragico") as Node3D
		var cont_int := interno.get_node_or_null("ContadinoInCasa") as Node3D if interno != null else null
		if vita != null and cont != null:
			vita.set("_cont_stato", "zappa")
			vita.set("_cont_timer", 999.0)
			vita.set("_cont_parla", false)
			cont.position = Vector3(-3.35, 0.04, 4.05)
			cont.rotation.y = PI
			cont.visible = true
			if cont_int != null:
				cont_int.visible = false
			for i in range(12):
				await get_tree().process_frame
			cam.fov = 70.0
			cam.global_position = cont.global_position + Vector3(1.2, 1.55, 2.6)
			cam.look_at(cont.global_position + Vector3(0.0, 0.85, 0.0), Vector3.UP)
			for i in range(8):
				await get_tree().process_frame
			await _scatta("/work/nv_contadino_zappa.png")
			# camminata verso casa
			vita.set("_cont_stato", "va_in_casa")
			vita.set("_cont_wp", 0)
			for i in range(38):
				await get_tree().physics_frame
			cam.global_position = cont.global_position + Vector3(1.3, 1.5, 2.4)
			cam.look_at(cont.global_position + Vector3(0.0, 0.85, 0.0), Vector3.UP)
			await get_tree().process_frame
			await _scatta("/work/nv_contadino_cammina.png")
			# ripristina
			vita.set("_cont_stato", "zappa")
			vita.set("_cont_timer", 999.0)
			cont.position = Vector3(-3.35, 0.04, 4.05)
			cont.rotation.y = PI
			vita.call("_cont_vel_reset")
			for i in range(3):
				await get_tree().process_frame
	# --- Aiuto contadino in piazza
	var aiuto := world.get_node_or_null("Personaggio_AiutoContadino") as Node3D
	if aiuto != null:
		cam.fov = 55.0
		cam.global_position = aiuto.global_position + Vector3(2.6, 1.55, 3.0)
		cam.look_at(aiuto.global_position + Vector3(0.0, 0.9, 0.0), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_aiuto_contadino.png")
	# --- capanna del Capotribu: fumo senza fiamma gialla
	var capanna := world.get_node_or_null("CapannaVisitabile") as Node3D
	if capanna != null:
		cam.fov = 55.0
		cam.global_position = capanna.global_position + Vector3(18.0, 8.0, 22.0)
		cam.look_at(capanna.global_position + Vector3(0.0, 5.5, 0.0), Vector3.UP)
		for i in range(20):
			await get_tree().process_frame
		await _scatta("/work/nv_capanna_fumo.png")
	# --- Santu Antine: prima camera (ocra, spirali, porte corridoi) e cortile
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
		cam.global_position = zr.to_global(Vector3(0.0, 1.45, 1.1))
		cam.look_at(zr.to_global(Vector3(0.0, 1.2, 3.0)), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_santu_porte_corridoi.png")
		cam.global_position = zr.to_global(Vector3(0.0, 1.5, 1.7))
		cam.look_at(zr.to_global(Vector3(0.0, 1.4, -2.8)), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_santu_camera1_retro.png")
		# cortile all'aperto
		var zcort := (zones["cortile"] as Dictionary)["node"] as Node3D
		sint.set("_zona", "cortile")
		sint.call("_aggiorna_luci_notte", float(sint.get("_notte")))
		cam.fov = 85.0
		cam.global_position = zcort.to_global(Vector3(0.0, 1.75, 4.6))
		cam.look_at(zcort.to_global(Vector3(0.0, 1.4, -6.0)), Vector3.UP)
		for i in range(8):
			await get_tree().process_frame
		await _scatta("/work/nv_santu_cortile.png")
		sint.set_process(true)
		sint.set("_modo", "fuori")
		sint.set("_zona", "")
	# --- notte nella casa: contadino davanti al fuoco e gira verso il giocatore
	if interno != null and casa_est != null and ciclo != null:
		var vita2 := casa_est.get_node_or_null("VitaCasaPastore") as Node3D
		var cont2 := casa_est.get_node_or_null("VitaCasaPastore/ContadinoNuragico") as Node3D
		var cont_int2 := interno.get_node_or_null("ContadinoInCasa") as Node3D
		if vita2 != null and cont2 != null and cont_int2 != null:
			ciclo.call("imposta_tempo", 520.0)
			for i in range(4):
				await get_tree().process_frame
			vita2.set("_cont_stato", "in_casa")
			vita2.set("_cont_timer", 999.0)
			vita2.set("_cont_parla", false)
			cont2.visible = false
			cont_int2.visible = true
			cont_int2.position = Vector3(0.35, 0.02, 2.02)
			interno.set("_dentro", false)
			for i in range(12):
				await get_tree().process_frame
			cam.fov = 72.0
			cam.global_position = interno.to_global(Vector3(2.0, 1.5, 0.4))
			cam.look_at(cont_int2.global_position + Vector3(-0.3, 1.0, -0.8), Vector3.UP)
			for i in range(8):
				await get_tree().process_frame
			await _scatta("/work/nv_notte_contadino_fuoco.png")
			ciclo.call("imposta_tempo", 10.0)
			vita2.set("_cont_stato", "zappa")
			vita2.set("_cont_timer", 999.0)
			cont2.visible = true
			cont_int2.visible = false
			cont2.position = Vector3(-3.35, 0.04, 4.05)
			cont2.rotation.y = PI
			vita2.call("_cont_vel_reset")
			for i in range(3):
				await get_tree().process_frame
	# --- erba secca alta giallina e cespugli nelle zone lontane
	if ciclo != null:
		ciclo.call("imposta_tempo", 10.0)
	var pl2 := get_tree().get_first_node_in_group("player") as Node3D
	if pl2 != null:
		pl2.global_position = Vector3(58.0, 1.0, 18.0)
	cam.fov = 70.0
	cam.global_position = Vector3(54.0, 2.4, 16.0)
	cam.look_at(Vector3(72.0, 0.8, 22.0), Vector3.UP)
	for i in range(10):
		await get_tree().process_frame
	await _scatta("/work/nv_erba_secca.png")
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
