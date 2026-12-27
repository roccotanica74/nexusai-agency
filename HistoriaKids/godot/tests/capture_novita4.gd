extends Node

## Catture QA: fonti nuragiche (Nuraghe 12, Losa, fiume nord-ovest) e focolare
## rustico 3D (giorno spento / notte acceso).

func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.percorso_strict = false
	InputActions.ensure()
	Quests.start_mission_1()
	var sc: PackedScene = load("res://worlds/village/village_demo.tscn") as PackedScene
	if sc == null:
		print("NV4_FAIL scena")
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
		pl.global_position = Vector3(0.0, 1.0, 90.0)
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 500.0
	add_child(cam)
	cam.make_current()
	await _scatta_fonte(cam, world, "FonteNuragica_Nuraghe12", Vector3(4.2, 2.8, 5.2), "/work/nv4_fonte_n12.png")
	await _scatta_fonte(cam, world, "FonteNuragica_Losa", Vector3(-4.5, 3.0, 6.0), "/work/nv4_fonte_losa.png")
	await _scatta_fonte(cam, world, "FonteNuragica_FiumeNO", Vector3(8.0, 3.2, -8.0), "/work/nv4_fonte_fiume_no.png")
	# focolare rustico: giorno e notte
	var falo := get_tree().get_first_node_in_group("fuochi") as Node3D
	if falo != null:
		cam.global_position = falo.global_position + Vector3(3.0, 2.0, 3.4)
		cam.look_at(falo.global_position + Vector3(0.0, 0.4, 0.0), Vector3.UP)
		for i in range(16):
			await get_tree().process_frame
		await _scatta("/work/nv4_focolare_giorno.png")
		if ciclo != null:
			ciclo.call("imposta_tempo", 440.0)
			for i in range(20):
				await get_tree().process_frame
			await _scatta("/work/nv4_focolare_notte.png")
	print("NV4_OK")
	get_tree().quit(0)


func _scatta_fonte(cam: Camera3D, world: Node3D, nome: String, off: Vector3, file: String) -> void:
	var f := world.get_node_or_null(nome) as Node3D
	if f == null:
		print("NV4_FAIL fonte ", nome)
		return
	cam.global_position = f.global_position + off
	cam.look_at(f.global_position + Vector3(0.0, 1.1, 0.0), Vector3.UP)
	for i in range(12):
		await get_tree().process_frame
	await _scatta(file)


func _scatta(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("NV4_FAIL img")
		return
	var err := img.save_png(file)
	print("NV4_SHOT ", file, " err=", err)
