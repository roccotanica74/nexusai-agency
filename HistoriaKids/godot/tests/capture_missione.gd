extends Node

## Cattura screenshot di verifica della Missione 1 (solo rendering, es. xvfb):
## seconda domus con fuoco accanto, grotta/domus, Pozzo di Santa Cristina in vetta
## e camera interna con la vasca.
## Uso: xvfb-run -a godot --path . --rendering-driver opengl3 res://tests/capture_missione.tscn

var _world: Node3D
var _missione: Node
var _cam: Camera3D


func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.percorso_strict = false
	InputActions.ensure()
	Quests.start_mission_1()
	var sc: PackedScene = load("res://worlds/village/village_demo.tscn") as PackedScene
	if sc == null:
		print("MSHOT_FAIL: scena non caricata")
		get_tree().quit(1)
		return
	_world = sc.instantiate() as Node3D
	add_child(_world)
	for i in range(30):
		await get_tree().process_frame
	_missione = _world.get_node_or_null("Missione1")
	if _missione == null:
		print("MSHOT_FAIL: Missione1 mancante")
		get_tree().quit(1)
		return
	for i in range(20):
		await get_tree().process_frame
	Ui.hide_all()
	var ciclo := _world.get_node_or_null("CicloGiornoNotte")
	if ciclo != null:
		ciclo.call("imposta_tempo", 10.0)
		for i in range(4):
			await get_tree().process_frame
	_cam = Camera3D.new()
	_cam.fov = 70.0
	_cam.far = 1200.0
	add_child(_cam)
	_cam.make_current()
	var monte := _missione.call("get_monte") as Node3D
	var domus := _missione.call("get_domus_fate") as Node3D
	var fuoco := _missione.call("get_fuoco_domus") as Node3D
	var pozzo := _missione.call("get_pozzo") as Node3D
	var pozzo_int := _missione.call("get_pozzo_interno") as Node3D
	if monte == null or domus == null or fuoco == null or pozzo == null or pozzo_int == null:
		print("MSHOT_FAIL: elementi missione mancanti")
		get_tree().quit(1)
		return
	var front := domus.global_transform.basis.z
	front.y = 0.0
	if front.length() < 0.01:
		front = Vector3(0, 0, 1)
	front = front.normalized()
	var domus_centro := domus.global_position + Vector3(0, 1.4, 0)
	await _scatta_cam(domus_centro + front * 13.0 + Vector3(0, 5.5, 0), domus_centro, "/work/vis_domus_fuoco.png")
	await _scatta_cam(fuoco.global_position + front * 5.5 + Vector3(0, 2.4, 0), fuoco.global_position + Vector3(0, 1.0, 0), "/work/vis_fuoco.png")
	var ppos := pozzo.global_position
	await _scatta_cam(ppos + Vector3(-1.5, 5.0, 23.0), ppos + Vector3(0, 1.8, 0), "/work/vis_pozzo_sentiero.png")
	await _scatta_cam(ppos + Vector3(7.0, 6.5, 17.0), ppos + Vector3(0, 2.0, 0), "/work/vis_pozzo_est.png")
	await _scatta_cam(ppos + Vector3(-9.0, 12.0, -15.0), ppos + Vector3(0, 2.0, 0), "/work/vis_pozzo_ovest.png")
	var cam_int := pozzo_int.to_global(Vector3(0.0, -2.2, 1.1))
	var tgt_int := pozzo_int.to_global(Vector3(0.0, -3.9, -3.44))
	await _scatta_cam(cam_int, tgt_int, "/work/vis_pozzo_interno.png")
	var cam_fp := ppos + Vector3(5.0, 3.5, 16.5)
	var tgt_fp := ppos + Vector3(-2.5, 1.2, 5.5)
	await _scatta_cam(cam_fp, tgt_fp, "/work/vis_pozzo_fuoco.png")
	# fuoco della seconda domus di notte (di giorno e' gia' nella prima foto)
	if ciclo != null:
		ciclo.call("imposta_tempo", 440.0)
		for i in range(8):
			await get_tree().process_frame
		await _scatta_cam(domus_centro + front * 13.0 + Vector3(0, 5.5, 0), domus_centro, "/work/vis_domus_fuoco_notte.png")
		ciclo.call("imposta_tempo", 10.0)
		for i in range(4):
			await get_tree().process_frame
	# ponte antico rotto al centro
	var ponte := _world.get_node_or_null("AmbienteEsteso/PonteLegno1") as Node3D
	if ponte != null:
		var pz := ponte.global_transform.basis.z.normalized()
		var px := ponte.global_transform.basis.x.normalized()
		await _scatta_cam(ponte.global_position - px * 9.0 + pz * 0.8 + Vector3(0, 3.8, 0), ponte.global_position + Vector3(0, 0.9, 0), "/work/vis_ponte_rotto.png")
		await _scatta_cam(ponte.global_position + px * 8.5 + pz * 6.0 + Vector3(0, 5.0, 0), ponte.global_position + Vector3(0, 0.8, 0), "/work/vis_ponte_rotto_2.png")
	# bastone vicino alla prima domus
	var bast := _missione.call("get_bastone") as Node3D
	var domus_ini := monte.get_node_or_null("Domus_inizio") as Node3D
	if bast != null and domus_ini != null:
		var fi := domus_ini.global_transform.basis.z
		fi.y = 0.0
		fi = fi.normalized()
		await _scatta_cam(bast.global_position + fi * 7.0 + Vector3(2.0, 3.2, 0.0), bast.global_position + Vector3(0, 0.8, 0), "/work/vis_bastone.png")
	# vaso nell'angolo della camera della seconda domus e buio con/senza torcia
	var vaso := _missione.call("get_vaso_camera") as Node3D
	var dom_int := _missione.call("get_domus_interno") as Node3D
	if vaso != null and dom_int != null:
		var player_d := get_tree().get_first_node_in_group("player") as Node3D
		var pos_orig_p := Vector3.ZERO
		if player_d != null:
			pos_orig_p = player_d.global_position
			player_d.global_position = dom_int.to_global(Vector3(0.0, 0.08, 1.2))
			(player_d as CharacterBody3D).velocity = Vector3.ZERO
			if not GameState.has_tool("torcia"):
				GameState.add_tool("torcia")
			player_d.call("set_torch_active", false)
			for i in range(8):
				await get_tree().process_frame
			var cam_buio := dom_int.to_global(Vector3(0.0, 1.75, 1.4))
			var tgt_buio := dom_int.to_global(Vector3(0.55, 1.0, -3.5))
			await _scatta_cam(cam_buio, tgt_buio, "/work/vis_domus_buio_senza_torcia.png")
			player_d.call("set_torch_active", true)
			for i in range(4):
				await get_tree().process_frame
			await _scatta_cam(cam_buio, tgt_buio, "/work/vis_domus_buio_con_torcia.png")
			await _scatta_cam(dom_int.to_global(Vector3(0.7, 1.8, 0.4)), vaso.global_position + Vector3(0, 0.3, 0), "/work/vis_vaso_camera.png")
			player_d.call("set_torch_active", false)
			player_d.global_position = pos_orig_p
			(player_d as CharacterBody3D).velocity = Vector3.ZERO
			for i in range(8):
				await get_tree().process_frame
	# un animale lungo il cammino della montagna
	var anim := monte.get_node_or_null("AnimaleMontagna_Cinghiale1") as Node3D
	if anim != null:
		await _scatta_cam(anim.global_position + Vector3(6.0, 3.5, 6.0), anim.global_position + Vector3(0, 0.8, 0), "/work/vis_animale_montagna.png")
	# casa del pastore vicino alla prima domus con le 5 pecore attorno
	var casa_p := monte.get_node_or_null("CasaPastore") as Node3D
	if casa_p != null:
		var spec_c: Dictionary = monte.get("casa_pastore_spec")
		var fr_c: Vector2 = spec_c.get("front", Vector2(-1.0, 0.0))
		var lt_c: Vector2 = spec_c.get("lat", Vector2(0.0, 1.0))
		var fr3 := Vector3(fr_c.x, 0.0, fr_c.y)
		var lt3 := Vector3(lt_c.x, 0.0, lt_c.y)
		var cam_casa := casa_p.global_position + fr3 * 15.0 + lt3 * 5.0 + Vector3(0.0, 6.5, 0.0)
		await _scatta_cam(cam_casa, casa_p.global_position + Vector3(0.0, 2.0, 0.0), "/work/vis_casa_pastore.png")
		await _scatta_cam(casa_p.global_position + fr3 * 10.0 - lt3 * 4.0 + Vector3(0.0, 4.2, 0.0), casa_p.global_position + Vector3(0.0, 2.0, 0.0), "/work/vis_casa_pastore_2.png")
		var pec := monte.get_node_or_null("AnimaleMontagna_Pecora1") as Node3D
		if pec != null:
			await _scatta_cam(pec.global_position + fr3 * 4.5 + lt3 * 3.0 + Vector3(0.0, 2.4, 0.0), pec.global_position + Vector3(0.0, 0.7, 0.0), "/work/vis_pecore.png")
	# Capotribu nella capanna: in piedi davanti al fuoco, gambe/piedi visibili
	var capanna := _world.get_node_or_null("CapannaVisitabile") as Node3D
	if capanna != null:
		var cam_capo := capanna.to_global(Vector3(0.65, 1.25, 3.0))
		var tgt_capo := capanna.to_global(Vector3(-1.15, 0.82, 1.15))
		await _scatta_cam(cam_capo, tgt_capo, "/work/vis_capo_piedi.png")
		var capo := capanna.get_node_or_null("CapoCapanna") as Node3D
		var player_c := get_tree().get_first_node_in_group("player") as Node3D
		if capo != null and player_c != null:
			player_c.global_position = capanna.to_global(Vector3(0.35, 0.12, 2.65))
			player_c.velocity = Vector3.ZERO
			for i in range(24):
				await get_tree().process_frame
			Ui.hide_all()
			var pv := player_c.get_node_or_null("Visual") as Node3D
			if pv != null:
				pv.visible = false
			await _scatta_cam(cam_capo, tgt_capo, "/work/vis_capo_parla.png")
			if pv != null:
				pv.visible = true
		var cam_tav := capanna.to_global(Vector3(1.55, 1.25, 2.55))
		var tgt_tav := capanna.to_global(Vector3(1.55, 0.66, 0.92))
		await _scatta_cam(cam_tav, tgt_tav, "/work/vis_tavolo_capanna.png")
	# mano in prima persona che impugna torcia, tavola, vaso e bastone
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl != null:
		var pcam := pl.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
		if pcam != null:
			for tool in ["torcia", "tavola", "vaso", "bastone"]:
				if not GameState.has_tool(tool):
					GameState.add_tool(tool)
			if capanna != null:
				pl.global_position = capanna.to_global(Vector3(0.0, 0.18, 9.0))
				pl.set("yaw", capanna.rotation.y)
			(pl as CharacterBody3D).velocity = Vector3.ZERO
			pl.call("imposta_prima_persona", true)
			Ui.hide_all()
			for tool in ["torcia", "tavola", "vaso", "bastone"]:
				pl.call("equip_tool", tool)
				if tool == "torcia":
					pl.call("set_torch_active", true)
				else:
					pl.call("set_torch_active", false)
				pcam.make_current()
				for i in range(10):
					await get_tree().process_frame
				await _scatta_giocatore("/work/vis_mano_%s.png" % tool)
			pl.call("set_torch_active", false)
			pl.call("imposta_prima_persona", false)
	print("MSHOT_OK")
	get_tree().quit(0)


func _scatta_giocatore(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("MSHOT_FAIL: immagine nulla per ", file)
		return
	var err := img.save_png(file)
	print("MSHOT: ", file, " err=", err, " size=", img.get_size())


func _scatta_cam(pos: Vector3, bersaglio: Vector3, file: String) -> void:
	_cam.global_position = pos
	if pos.distance_to(bersaglio) > 0.05:
		_cam.look_at(bersaglio, Vector3.UP)
	for i in range(12):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("MSHOT_FAIL: immagine nulla per ", file)
		return
	var err := img.save_png(file)
	print("MSHOT: ", file, " err=", err, " size=", img.get_size())
