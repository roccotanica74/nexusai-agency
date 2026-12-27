extends Node

## Catture QA dell'area di Calari: Monte Calari, sentiero, domus, fonti,
## 2 fiumi, Nuraghe Losa in vetta, Pozzo di Santa Cristina, insediamento e mappa.

func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.modo_visita = false
	GameState.zona_selezionata = "calari"
	GameState.current_area = "calari"
	InputActions.ensure()
	var sc := load("res://worlds/calari/calari_demo.tscn") as PackedScene
	if sc == null:
		print("CAL_CAP_FAIL scena")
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
	# 1) panorama dal punto di partenza: il massiccio a mesa con il Nuraghe Losa
	cam.fov = 82.0
	cam.global_position = Vector3(190.0, 3.2, 548.0)
	cam.look_at(Vector3(190.0, 36.0, 390.0), Vector3.UP)
	await _attendi(14)
	await _scatta("/work/cal_panoramica.png")
	# 1.b) ingresso del sentiero: 2 fuochi e capanna visitabile di fianco
	var monte_ing := world.get_node_or_null("MonteCalari") as Node3D
	if monte_ing != null:
		var ths_c: Array = monte_ing.get("trailheads") as Array
		var fi1 := world.get_node_or_null("FuocoIngresso1") as Node3D
		var fi2 := world.get_node_or_null("FuocoIngresso2") as Node3D
		var cap_i := world.get_node_or_null("CapannaVisitabileIngresso") as Node3D
		if ths_c != null and not ths_c.is_empty() and fi1 != null and fi2 != null and cap_i != null:
			var th_c: Vector2 = ths_c[0] as Vector2
			var out_c := (th_c - Vector2(190.0, 390.0)).normalized()
			var lat_c := Vector2(out_c.y, -out_c.x)
			var centro_i := (fi1.global_position + fi2.global_position + cap_i.global_position) / 3.0
			cam.fov = 66.0
			cam.global_position = Vector3(th_c.x + out_c.x * 20.0 + lat_c.x * 2.0, 4.2, th_c.y + out_c.y * 20.0 + lat_c.y * 2.0)
			cam.look_at(Vector3(centro_i.x, 1.8, centro_i.z), Vector3.UP)
			await _attendi(12)
			await _scatta("/work/cal_ingresso.png")
	# 2) sentiero, domus e fonte lungo la salita
	var monte := world.get_node_or_null("MonteCalari") as Node3D
	if monte != null:
		await _scatta_sentiero(monte, cam, 22, 34, "/work/cal_sentiero_domus.png")
		await _scatta_sentiero(monte, cam, 38, 52, "/work/cal_sentiero_fonte.png")
		await _scatta_fiume(monte, cam, 0, "/work/cal_fiume1.png")
		await _scatta_fiume(monte, cam, 1, "/work/cal_fiume2.png")
		await _scatta_vetta(monte, cam, "NuragheLosa", Vector3(3.0, 17.0, 48.0), "/work/cal_vetta_losa.png")
	# 3) Pozzo di Santa Cristina (davanti all'ingresso)
	var pozzo := world.get_node_or_null("PozzoSantaCristina") as Node3D
	if pozzo != null:
		cam.fov = 70.0
		var fronte := pozzo.global_transform.basis.z.normalized()
		cam.global_position = pozzo.global_position + fronte * 16.0 + Vector3(0.0, 5.5, 0.0)
		cam.look_at(pozzo.global_position + Vector3(0.0, 2.2, 0.0), Vector3.UP)
		await _attendi(12)
		await _scatta("/work/cal_pozzo.png")
	# 4) insediamento nord
	cam.fov = 70.0
	cam.global_position = Vector3(198.0, 7.0, 315.0)
	cam.look_at(Vector3(188.0, 2.5, 250.0), Vector3.UP)
	await _attendi(12)
	await _scatta("/work/cal_insediamento.png")
	# 5) mappa del Giudicato di Calari
	Ui.call("open_map")
	for i in range(16):
		await get_tree().process_frame
	await _scatta("/work/cal_mappa.png")
	Ui.call("close_map")
	print("CAL_CAP_OK")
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


func _scatta_fiume(monte: Node3D, cam: Camera3D, indice: int, file: String) -> void:
	var fiumi_v = monte.get("fiumi_info")
	if fiumi_v == null or typeof(fiumi_v) != TYPE_ARRAY or indice >= (fiumi_v as Array).size():
		return
	var f: Dictionary = (fiumi_v as Array)[indice] as Dictionary
	var c := Vector2(float(f["x"]), float(f["z"]))
	var tang: Vector2 = f["tangente"] as Vector2
	var lat: Vector2 = f["laterale"] as Vector2
	var quota := float(f["quota"])
	var dietro := c - tang * (float(f["gap_half"]) + 2.6) + lat * 1.3
	cam.fov = 72.0
	cam.global_position = Vector3(dietro.x, quota + 2.8, dietro.y)
	var avanti := c + tang * 0.8
	cam.look_at(Vector3(avanti.x, quota - 1.0, avanti.y), Vector3.UP)
	await _attendi(12)
	await _scatta(file)


func _scatta_vetta(monte: Node3D, cam: Camera3D, nome: String, off: Vector3, file: String) -> void:
	var n := monte.get_node_or_null(nome) as Node3D
	if n == null:
		return
	cam.fov = 68.0
	cam.global_position = n.global_position + off
	cam.look_at(n.global_position + Vector3(0.0, 9.0, 0.0), Vector3.UP)
	await _attendi(12)
	await _scatta(file)


func _scatta(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("CAL_CAP_FAIL img ", file)
		return
	var err := img.save_png(file)
	print("CAL_CAP_SHOT ", file, " err=", err)
