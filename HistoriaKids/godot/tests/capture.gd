extends Node

## Cattura uno screenshot della scena dimostrativa (per la documentazione).
## Uso: xvfb-run godot --rendering-driver opengl3 res://tests/capture.tscn

func _ready() -> void:
	var scene: PackedScene = load("res://worlds/village/village_demo.tscn")
	if scene == null:
		print("SHOT_FAIL: scena non caricata")
		get_tree().quit(1)
		return
	var inst: Node = scene.instantiate()
	get_tree().root.add_child.call_deferred(inst)
	for i in range(90):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img == null:
		print("SHOT_FAIL: nessuna immagine")
		get_tree().quit(1)
		return
	var err := img.save_png("/work/shot_village.png")
	print("SHOT_RESULT: ", err, " size=", img.get_size())
	get_tree().quit(0 if err == OK else 1)
