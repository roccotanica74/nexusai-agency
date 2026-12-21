extends Node

## Cattura screenshot del Gameplay Playground (solo con rendering, es. xvfb).
## Uso: xvfb-run -a godot --path . --rendering-driver opengl3 res://tests/capture_playground.tscn

var _pg: Node3D
var _player: CharacterBody3D
var _cam: Camera3D


func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	InputActions.ensure()
	var sc: PackedScene = load("res://worlds/nuragic_age/gameplay_playground.tscn") as PackedScene
	if sc == null:
		print("PG_SHOT_FAIL: scena non caricata")
		get_tree().quit(1)
		return
	_pg = sc.instantiate() as Node3D
	add_child(_pg)
	for i in range(40):
		await get_tree().process_frame
	_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
	if _player == null:
		print("PG_SHOT_FAIL: player mancante")
		get_tree().quit(1)
		return

	# 1. vista d'insieme dall'alto (senza HUD)
	Ui.hide_all()
	_cam = Camera3D.new()
	_cam.fov = 72.0
	_cam.far = 200.0
	add_child(_cam)
	_cam.make_current()
	await _scatta_cam(Vector3(7.5, 6.5, 14.0), Vector3(-0.5, 0.5, -2.0), "/work/pg_overview.png")
	await _scatta_cam(Vector3(0.8, 2.3, 15.4), Vector3(-1.2, 1.0, 9.8), "/work/pg_villaggio.png")
	await _scatta_cam(Vector3(5.0, 2.0, 11.8), Vector3(9.2, 0.6, 8.0), "/work/pg_animali.png")

	# 2. vista giocatore in terza persona verso il torrente e il tronco
	Ui.show_hud()
	_teleporta(Vector3(0.0, 0.1, 5.2), 0.0)
	_player.call("set_torch_active", false)
	var pcam := _player.get_node("CameraPivot/SpringArm3D/Camera3D") as Camera3D
	pcam.make_current()
	for i in range(20):
		await get_tree().process_frame
	await _scatta("/work/pg_player.png")

	# 3. grotta: torcia accesa e braciere acceso
	Ui.hide_all()
	GameState.add_tool("torcia")
	_player.call("equip_tool", "torcia")
	_player.call("set_torch_active", true)
	_teleporta(Vector3(-7.4, 0.1, 6.6), PI * 0.5)
	var braciere := _pg.get_node_or_null("Grotta/Braciere") as FlammableComponent
	if braciere != null:
		braciere.ignite()
	_cam.make_current()
	await _scatta_cam(Vector3(-5.9, 1.55, 6.3), Vector3(-9.0, 0.95, 6.8), "/work/pg_grotta.png")

	# 4. enigma risolto: pietra sulla piastra e cancello aperto
	var pietra := _pg.call("get_pietra") as InteractiveProp
	if pietra != null:
		pietra.global_position = Vector3(2.2, 0.32, -6.8)
		pietra.linear_velocity = Vector3.ZERO
	for i in range(120):
		await get_tree().physics_frame
	_cam.make_current()
	await _scatta_cam(Vector3(4.8, 2.8, -4.2), Vector3(0.6, 0.9, -8.8), "/work/pg_enigma.png")

	print("PG_SHOT_OK")
	get_tree().quit(0)


func _teleporta(pos: Vector3, yaw: float) -> void:
	_player.global_position = pos
	_player.velocity = Vector3.ZERO
	_player.set("yaw", yaw)
	var piv := _player.get_node("CameraPivot") as Node3D
	piv.rotation.y = yaw
	var vis := _player.get_node("Visual") as Node3D
	vis.rotation.y = yaw


func _scatta_cam(pos: Vector3, bersaglio: Vector3, file: String) -> void:
	_cam.global_position = pos
	_cam.look_at(bersaglio, Vector3.UP)
	for i in range(12):
		await get_tree().process_frame
	await _scatta(file)


func _scatta(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("PG_SHOT_FAIL: immagine nulla per ", file)
		return
	var err := img.save_png(file)
	print("PG_SHOT: ", file, " err=", err, " size=", img.get_size())
