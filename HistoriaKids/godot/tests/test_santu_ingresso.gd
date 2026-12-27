extends Node

func _ready() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.percorso_strict = false
	InputActions.ensure()
	Quests.start_mission_1()
	var sc: PackedScene = load("res://worlds/village/village_demo.tscn") as PackedScene
	var w := sc.instantiate() as Node3D
	add_child(w)
	for i in range(30):
		await get_tree().process_frame
	var pl := get_tree().get_first_node_in_group("player") as CharacterBody3D
	var n := w.get_node("NuragheSantuAntine") as Node3D
	var intr := n.get_node("NuragheInterno") as Node3D
	for caso in [["Santu", intr], ["Losa", (w.get_node("NuragheLosa") as Node3D).get_node("NuragheInterno") as Node3D]]:
		var it := caso[1] as Node3D
		var ex := float(it.get("esterno_x"))
		var ez := float(it.get("esterno_z"))
		var ey := float(it.get("esterno_y"))
		var fx := float(it.get("esterno_fx"))
		var fz := float(it.get("esterno_fz"))
		it.set("_modo", "fuori")
		it.set("_dentro", false)
		it.set("_zona", "")
		it.set("_cooldown", 0.0)
		var p := Vector3(ex + fx * 6.0, ey + 0.2, ez + fz * 6.0)
		pl.global_position = p
		pl.velocity = Vector3.ZERO
		var yaw := atan2(-(-fx), -(-fz))
		pl.set("yaw", yaw)
		var piv := pl.get_node_or_null("CameraPivot") as Node3D
		if piv != null:
			piv.rotation.y = yaw
		await get_tree().physics_frame
		Input.action_press("move_forward")
		var entrato := false
		for i in range(220):
			await get_tree().physics_frame
			if String(it.get("_modo")) == "interno":
				entrato = true
				break
		Input.action_release("move_forward")
		print("TEST_INGRESSO ", caso[0], " entrato=", entrato, " modo=", String(it.get("_modo")), " pos=", str(pl.global_position))
		if entrato:
			it.set("_cooldown", 0.0)
			pl.global_position = it.to_global(Vector3(0.0, 0.12, 2.30))
			await get_tree().process_frame
			await get_tree().process_frame
			it.set("_modo", "fuori")
			it.set("_dentro", false)
			it.set("_zona", "")
			it.set("_cooldown", 0.0)
			await get_tree().physics_frame
	get_tree().quit(0)
