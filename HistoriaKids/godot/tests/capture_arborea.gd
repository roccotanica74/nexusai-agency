extends Node

## Catture QA dell'area di Arborea: panorama dalle due montagne, sentiero,
## vette con i nuraghi, insediamento, casa del pastore e mappa del Giudicato.

func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.modo_visita = false
	GameState.zona_selezionata = "arborea"
	GameState.current_area = "arborea"
	InputActions.ensure()
	var sc := load("res://worlds/arborea/arborea_demo.tscn") as PackedScene
	if sc == null:
		print("ARB_CAP_FAIL scena")
		get_tree().quit(1)
		return
	var world := sc.instantiate() as Node3D
	add_child(world)
	for i in range(30):
		await get_tree().process_frame
	Ui.hide_all()
	var ciclo := world.get_node_or_null("CicloGiornoNotte")
	if ciclo != null:
		ciclo.call("imposta_tempo", 10.0)
	var cam := Camera3D.new()
	cam.fov = 80.0
	cam.far = 700.0
	add_child(cam)
	cam.make_current()
	# 1) panorama dal punto di partenza: entrambe le montagne in cornice
	cam.fov = 86.0
	cam.global_position = Vector3(-290.0, 3.2, 432.0)
	cam.look_at(Vector3(-293.0, 30.0, 280.0), Vector3.UP)
	await _attendi(14)
	await _scatta("/work/arb_panoramica.png")
	# 2) sentiero Ovest con domus e parete
	var mo := world.get_node_or_null("MonteArboreaOvest") as Node3D
	if mo != null:
		await _scatta_sentiero(mo, cam, 26, 40, "/work/arb_sentiero_ovest.png")
		await _scatta_vetta(mo, cam, "NuragheArboreaOvest", Vector3(13.0, 5.0, 7.0), "/work/arb_vetta_ovest.png")
	# 3) sentiero Est e vetta
	var me := world.get_node_or_null("MonteArboreaEst") as Node3D
	if me != null:
		await _scatta_sentiero(me, cam, 30, 44, "/work/arb_sentiero_est.png")
		await _scatta_vetta(me, cam, "NuragheArboreaEst", Vector3(-13.0, 5.0, 7.0), "/work/arb_vetta_est.png")
	# 4) insediamento nord
	cam.fov = 70.0
	cam.global_position = Vector3(-232.0, 7.0, 258.0)
	cam.look_at(Vector3(-272.0, 2.5, 190.0), Vector3.UP)
	await _attendi(12)
	await _scatta("/work/arb_insediamento.png")
	# 5) casa del pastore con recinto (ruotata)
	var cr := world.get_node_or_null("CasaPastoreRecinto") as Node3D
	if cr != null:
		cam.fov = 68.0
		cam.global_position = cr.global_position + Vector3(20.0, 8.0, 21.0)
		cam.look_at(cr.global_position + Vector3(0.0, 2.0, 0.0), Vector3.UP)
		await _attendi(12)
		await _scatta("/work/arb_casa_recinto.png")
	# 6) mappa del Giudicato di Arborea
	Ui.call("open_map")
	for i in range(16):
		await get_tree().process_frame
	await _scatta("/work/arb_mappa.png")
	Ui.call("close_map")
	print("ARB_CAP_OK")
	get_tree().quit(0)


func _attendi(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame


func _scatta_sentiero(monte: Node3D, cam: Camera3D, i0: int, i1: int, file: String) -> void:
	var sts = monte.get("sentieri_xz")
	if sts == null or typeof(sts) != TYPE_ARRAY or (sts as Array).size() < 1:
		return
	var sent: Array = (sts as Array)[0] as Array
	if sent.size() <= i1:
		return
	var p0: Vector2 = sent[mini(i0, sent.size() - 1)] as Vector2
	var p1: Vector2 = sent[mini(i1, sent.size() - 1)] as Vector2
	var y0 := float(monte.call("_altezza_rete", p0.x, p0.y)) + 2.2
	var y1 := float(monte.call("_altezza_rete", p1.x, p1.y)) + 1.6
	cam.fov = 72.0
	cam.global_position = Vector3(p0.x, y0, p0.y)
	cam.look_at(Vector3(p1.x, y1, p1.y), Vector3.UP)
	await _attendi(12)
	await _scatta(file)


func _scatta_vetta(monte: Node3D, cam: Camera3D, nome: String, off: Vector3, file: String) -> void:
	var n := monte.get_node_or_null(nome) as Node3D
	if n == null:
		return
	cam.fov = 68.0
	cam.global_position = n.global_position + off
	cam.look_at(n.global_position + Vector3(0.0, 3.8, 0.0), Vector3.UP)
	await _attendi(12)
	await _scatta(file)


func _scatta(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("ARB_CAP_FAIL img ", file)
		return
	var err := img.save_png(file)
	print("ARB_CAP_SHOT ", file, " err=", err)
