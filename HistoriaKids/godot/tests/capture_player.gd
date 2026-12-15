extends Node

## Cattura uno screenshot del giocatore con il modello 3D (Luca_v01.glb).
## Serve a verificare che l'asset esterno sia importato e visibile in scena.
## Uso: xvfb-run godot --rendering-driver opengl3 res://tests/capture_player.tscn

func _ready() -> void:
	var scene: PackedScene = load("res://worlds/village/village_demo.tscn")
	if scene == null:
		print("SHOT_FAIL: scena non caricata")
		get_tree().quit(1)
		return
	var inst: Node = scene.instantiate()
	get_tree().root.add_child.call_deferred(inst)
	for i in range(60):
		await get_tree().process_frame

	# il modello gioca in terza persona: per la verifica lo giro verso la camera
	var player: Node = get_tree().get_first_node_in_group("player")
	if player == null:
		player = _find_player(inst)
	if player == null:
		print("SHOT_FAIL: giocatore non trovato")
	else:
		var visual: Node3D = player.get_node_or_null("Visual")
		if visual != null:
			visual.rotation.y = PI
		print("PLAYER_FOUND: ", player.name)
		var model: Node = player.get("_model")
		print("MODELLO_PRESENTE: ", model != null)
		if model is Node3D:
			print("MODELLO_SCALA: ", (model as Node3D).scale)
			print("MODELLO_FILE: ", (model as Node3D).scene_file_path)
			var anim: AnimationPlayer = player.get("_anim") as AnimationPlayer
			print("ANIM_PLAYER: ", anim != null, " anim_in_corso: ", anim.current_animation if anim != null else "-")
		for child in player.get_node("Visual").get_children():
			print("  visual child: ", child.name, " visibile=", (child as Node3D).visible if child is Node3D else "?")
	for i in range(30):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img == null:
		print("SHOT_FAIL: nessuna immagine")
		get_tree().quit(1)
		return
	var err := img.save_png("/work/shot_luca.png")
	print("SHOT_RESULT: ", err, " size=", img.get_size())
	get_tree().quit(0 if err == OK else 1)


func _find_player(node: Node) -> Node:
	if node is CharacterBody3D:
		return node
	for c in node.get_children():
		var r: Node = _find_player(c)
		if r != null:
			return r
	return null
