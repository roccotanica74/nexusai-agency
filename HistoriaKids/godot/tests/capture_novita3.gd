extends Node

## Catture QA delle novita': clone casa del pastore vicino al fiume/Nuraghe 12 con
## recinto e pecore (giorno/notte), nuovo modello madre con bambino, oggetti in
## capanna e nella camera del nuraghe monotorre.

func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.percorso_strict = false
	InputActions.ensure()
	Quests.start_mission_1()
	var sc: PackedScene = load("res://worlds/village/village_demo.tscn") as PackedScene
	if sc == null:
		print("NV3_FAIL scena")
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
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl != null:
		pl.global_position = Vector3(0.0, 1.0, 80.0)
	var cam := Camera3D.new()
	cam.fov = 72.0
	cam.far = 500.0
	add_child(cam)
	cam.make_current()

	# --- clone casa del pastore vicino al fiume e al Nuraghe 12
	var casa_f := world.get_node_or_null("CasaPastoreFiume") as Node3D
	if casa_f != null:
		cam.global_position = casa_f.to_global(Vector3(-3.0, 6.5, 19.0))
		cam.look_at(casa_f.to_global(Vector3(-2.2, 1.4, 1.0)), Vector3.UP)
		for i in range(16):
			await get_tree().process_frame
		await _scatta("/work/nv3_casa_fiume_esterno.png")
		var recinto := casa_f.get_node_or_null("RecintoPecoreFiume") as Node3D
		if recinto != null:
			cam.global_position = recinto.to_global(Vector3(0.0, 7.5, 13.5))
			cam.look_at(recinto.to_global(Vector3(0.0, 0.4, 0.0)), Vector3.UP)
			for i in range(10):
				await get_tree().process_frame
			await _scatta("/work/nv3_casa_fiume_recinto.png")
		cam.global_position = casa_f.to_global(Vector3(14.5, 3.8, 8.5))
		cam.look_at(casa_f.to_global(Vector3(5.0, 0.9, 0.0)), Vector3.UP)
		for i in range(10):
			await get_tree().process_frame
		await _scatta("/work/nv3_casa_fiume_pecore_fuori.png")
		var dentro_f := casa_f.get_node_or_null("CasaPastoreInternoFiume") as Node3D
		if dentro_f != null:
			cam.global_position = dentro_f.to_global(Vector3(0.6, 1.65, 1.9))
			cam.look_at(dentro_f.to_global(Vector3(2.5, 0.75, -0.55)), Vector3.UP)
			for i in range(12):
				await get_tree().process_frame
			await _scatta("/work/nv3_casa_fiume_interno.png")
		if ciclo != null:
			ciclo.call("imposta_tempo", 440.0)
			cam.global_position = casa_f.to_global(Vector3(14.5, 3.8, 8.5))
			cam.look_at(casa_f.to_global(Vector3(5.0, 0.9, 0.0)), Vector3.UP)
			for i in range(20):
				await get_tree().process_frame
			await _scatta("/work/nv3_casa_fiume_notte.png")
			ciclo.call("imposta_tempo", 10.0)
			for i in range(8):
				await get_tree().process_frame

	# --- nuova madre con bambino nella casa del pastore del monte
	var casa_orig := world.get_node_or_null("TerritorioExtra/MontePulchiana/CasaPastore") as Node3D
	var interno_orig := world.get_node_or_null("TerritorioExtra/MontePulchiana/CasaPastoreInterno") as Node3D
	if casa_orig != null and interno_orig != null:
		var vita := casa_orig.get_node_or_null("VitaCasaPastore") as Node3D
		var m_ext := casa_orig.get_node_or_null("VitaCasaPastore/MadreConBambino") as Node3D
		var m_int := interno_orig.get_node_or_null("MadreConBambinoInCasa") as Node3D
		if m_ext != null:
			m_ext.visible = true
			m_ext.position = Vector3(-1.35, 0.04, 5.05)
			if vita != null:
				vita.set("_madre_stato", "fuori")
				vita.set("_madre_reagito", false)
			cam.global_position = casa_orig.to_global(Vector3(0.7, 1.65, 8.6))
			cam.look_at(casa_orig.to_global(Vector3(-1.35, 0.95, 5.05)), Vector3.UP)
			for i in range(12):
				await get_tree().process_frame
			await _scatta("/work/nv3_madre_fuori.png")
		if m_int != null:
			m_int.visible = true
			m_int.position = Vector3(1.45, 0.02, 1.35)
			if m_ext != null:
				m_ext.visible = false
			cam.global_position = interno_orig.to_global(Vector3(2.85, 1.55, 2.75))
			cam.look_at(interno_orig.to_global(Vector3(1.35, 0.95, 1.35)), Vector3.UP)
			for i in range(12):
				await get_tree().process_frame
			await _scatta("/work/nv3_madre_in_casa.png")

	# --- capanna: torcia e vaso sul tavolo
	var capanna := world.get_node_or_null("CapannaVisitabile") as Node3D
	if capanna != null:
		cam.global_position = capanna.to_global(Vector3(0.1, 1.55, 2.3))
		cam.look_at(capanna.to_global(Vector3(1.55, 0.75, 0.9)), Vector3.UP)
		for i in range(12):
			await get_tree().process_frame
		await _scatta("/work/nv3_capanna_oggetti.png")

	# --- camera nuraghe monotorre: tavola e pagnotta
	var nin := world.get_node_or_null("Nuraghe/NuragheInterno") as Node3D
	if nin != null:
		cam.fov = 78.0
		cam.global_position = nin.to_global(Vector3(0.0, 1.65, 2.2))
		cam.look_at(nin.to_global(Vector3(0.0, 0.25, 0.2)), Vector3.UP)
		for i in range(12):
			await get_tree().process_frame
		await _scatta("/work/nv3_nuraghe_camera_oggetti.png")

	print("NV3_OK")
	get_tree().quit(0)


func _scatta(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("NV3_FAIL img")
		return
	var err := img.save_png(file)
	print("NV3_SHOT ", file, " err=", err)
