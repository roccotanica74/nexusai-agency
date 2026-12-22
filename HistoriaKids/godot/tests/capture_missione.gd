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
		await _scatta_cam(ponte.global_position - pz * 5.0 + px * 14.0 + Vector3(0, 7.0, 0), ponte.global_position + Vector3(0, 1.0, 0), "/work/vis_ponte_rotto.png")
	# bastone vicino alla prima domus
	var bast := _missione.call("get_bastone") as Node3D
	var domus_ini := monte.get_node_or_null("Domus_inizio") as Node3D
	if bast != null and domus_ini != null:
		var fi := domus_ini.global_transform.basis.z
		fi.y = 0.0
		fi = fi.normalized()
		await _scatta_cam(bast.global_position + fi * 7.0 + Vector3(2.0, 3.2, 0.0), bast.global_position + Vector3(0, 0.8, 0), "/work/vis_bastone.png")
	# vaso nell'angolo della camera della seconda domus
	var vaso := _missione.call("get_vaso_camera") as Node3D
	var dom_int := _missione.call("get_domus_interno") as Node3D
	if vaso != null and dom_int != null:
		await _scatta_cam(dom_int.to_global(Vector3(0.7, 1.8, 0.4)), vaso.global_position + Vector3(0, 0.3, 0), "/work/vis_vaso_camera.png")
	# un animale lungo il cammino della montagna
	var anim := monte.get_node_or_null("AnimaleMontagna_Cinghiale1") as Node3D
	if anim != null:
		await _scatta_cam(anim.global_position + Vector3(6.0, 3.5, 6.0), anim.global_position + Vector3(0, 0.8, 0), "/work/vis_animale_montagna.png")
	# Capotribu nella capanna: gambe e piedi visibili (seduto e in piedi)
	var capanna := _world.get_node_or_null("CapannaVisitabile") as Node3D
	if capanna != null:
		var capo := capanna.get_node_or_null("CapoCapanna") as Node3D
		if capo != null:
			var cam_capo := capanna.to_global(Vector3(0.45, 1.25, 3.0))
			var tgt_capo := capanna.to_global(Vector3(-0.55, 0.48, 1.35))
			await _scatta_cam(cam_capo, tgt_capo, "/work/vis_capo_seduto.png")
			var player_c := get_tree().get_first_node_in_group("player") as Node3D
			if player_c != null:
				player_c.global_position = capanna.to_global(Vector3(0.45, 0.12, 2.65))
				player_c.velocity = Vector3.ZERO
				for i in range(20):
					await get_tree().process_frame
				Ui.hide_all()
			var tgt_piedi := capanna.to_global(Vector3(-0.55, 0.80, 1.35))
			await _scatta_cam(cam_capo, tgt_piedi, "/work/vis_capo_in_piedi.png")
			if player_c != null:
				var pv := player_c.get_node_or_null("Visual") as Node3D
				if pv != null:
					pv.visible = false
				var cam_chiaro := capanna.to_global(Vector3(1.05, 1.20, 2.95))
				var tgt_chiaro := capanna.to_global(Vector3(-0.55, 0.82, 1.35))
				await _scatta_cam(cam_chiaro, tgt_chiaro, "/work/vis_capo_gambe.png")
				if pv != null:
					pv.visible = true
			var cam_tav := capanna.to_global(Vector3(1.55, 1.25, 2.55))
			var tgt_tav := capanna.to_global(Vector3(1.55, 0.66, 0.92))
			await _scatta_cam(cam_tav, tgt_tav, "/work/vis_tavolo_capanna.png")
	print("MSHOT_OK")
	get_tree().quit(0)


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
