extends GutTest

## Test dei nuovi animali realistici (rig + animazioni + locomozione) e del
## saluto dei personaggi quando il giocatore si avvicina.

const ANIMALI := ["ANI001_sheep", "ANI002_mouflon", "ANI003_boar", "ANI004_deer"]
const RIGGATI := ["Artigiana_ceramica", "Capotribu_nuragico", "Contadino_nuragico", "Pastore_antico", "Pellegrino_nuragico"]


func before_each() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")


func test_animali_hanno_rig_e_animazioni() -> void:
	for nome in ANIMALI:
		var sc: PackedScene = load("res://assets/models/animali/%s.glb" % nome) as PackedScene
		assert_not_null(sc, "modello animale non caricato: " + nome)
		var inst: Node3D = sc.instantiate() as Node3D
		add_child_autofree(inst)
		await get_tree().process_frame
		var anim := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
		assert_not_null(anim, "AnimationPlayer mancante in " + nome)
		if anim != null:
			for azione in ["idle", "graze", "walk", "trot", "run"]:
				assert_true(anim.has_animation(azione), "%s: animazione mancante %s" % [nome, azione])
		var scheletri := inst.find_children("*", "Skeleton3D", true, false)
		assert_gt(scheletri.size(), 0, "scheletro mancante in " + nome)


func test_animal_actor_cammina_e_fugge() -> void:
	var sc: PackedScene = load("res://assets/models/animali/ANI004_deer.glb") as PackedScene
	var animale := AnimalActor.new()
	animale.animal_id = "cervo"
	animale.model_scene = sc
	animale.wander_radius = 3.0
	animale.move_speed = 0.75
	add_child_autofree(animale)
	await get_tree().process_frame
	assert_not_null(animale.get("_anim"), "animale senza AnimationPlayer")
	# camminata verso un bersaglio
	animale.set("_state", "walk")
	animale.set("_wander_target", Vector3(2.0, 0.0, 0.0))
	animale.set("_state_timer", 10.0)
	var partenza := animale.global_position
	for i in range(90):
		await get_tree().physics_frame
	var spostamento := animale.global_position.distance_to(partenza)
	assert_gt(spostamento, 0.35, "l'animale non si e' mosso (%.2f m)" % spostamento)
	assert_eq(animale.get_anim_state(), "walk", "animazione di camminata non attiva")
	assert_gt(animale.get_speed(), 0.15, "velocita' animale troppo bassa")
	# un giocatore vicino fa fuggire il cervo (diffidente)
	animale.global_position = Vector3.ZERO
	animale.set("_home", Vector3.ZERO)
	animale.set("_state", "idle")
	animale.set("_state_timer", 10.0)
	animale.set("_flee_cooldown", 0.0)
	animale.set("_speed", 0.0)
	var finto := Node3D.new()
	finto.add_to_group("player")
	finto.position = Vector3(0.0, 0.0, 1.6)
	add_child_autofree(finto)
	for i in range(45):
		await get_tree().physics_frame
	assert_eq(animale.get("_state"), "flee", "l'animale non e' fuggito con il giocatore vicino")
	assert_eq(animale.get_anim_state(), "run", "animazione di fuga non attiva")
	var dist := Vector2(animale.global_position.x, animale.global_position.z).distance_to(Vector2(0.0, 1.6))
	assert_gt(dist, 1.8, "l'animale non si e' allontanato dal giocatore (%.2f m)" % dist)


func test_personaggi_riggati_hanno_saluta() -> void:
	for nome in RIGGATI:
		var sc: PackedScene = load("res://assets/models/personaggi/%s.glb" % nome) as PackedScene
		assert_not_null(sc, "personaggio non caricato: " + nome)
		var inst: Node3D = sc.instantiate() as Node3D
		add_child_autofree(inst)
		await get_tree().process_frame
		var anim := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
		assert_not_null(anim, "AnimationPlayer mancante in " + nome)
		if anim != null:
			assert_true(anim.has_animation("idle"), "idle mancante in " + nome)
			assert_true(anim.has_animation("saluta"), "saluta mancante in " + nome)
			if nome == "Capotribu_nuragico":
				assert_true(anim.has_animation("seduto"), "animazione seduto mancante nel Capotribu")


func test_quest_npc_saluta_quando_il_giocatore_si_avvicina() -> void:
	# personaggio riggato: usa l'animazione saluta
	var sc_capo: PackedScene = load("res://assets/models/personaggi/Capotribu_nuragico.glb") as PackedScene
	var capo := QuestNPC.new()
	capo.display_name = "Capotribu test"
	capo.model_scene = sc_capo
	capo.position = Vector3(0.0, 0.0, 0.0)
	add_child_autofree(capo)
	var finto := Node3D.new()
	finto.add_to_group("player")
	finto.position = Vector3(0.0, 0.0, 12.0)
	add_child_autofree(finto)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_false(bool(capo.get("_saluto_in_corso")), "saluto partito con il giocatore lontano")
	finto.position = Vector3(0.0, 0.0, 2.0)
	for i in range(6):
		await get_tree().process_frame
	assert_true(bool(capo.get("_saluto_in_corso")), "il personaggio riggato non saluta all'avvicinarsi")
	var anim := capo.get("_anim") as AnimationPlayer
	assert_not_null(anim, "AnimationPlayer mancante sul QuestNPC")
	if anim != null:
		assert_eq(anim.current_animation, "saluta", "animazione saluta non in esecuzione")
	finto.queue_free()
	capo.queue_free()
	await get_tree().process_frame
	# personaggio statico: saluto procedurale di tutto il corpo
	var sc_arc: PackedScene = load("res://assets/models/personaggi/Arciere_mediterraneo.glb") as PackedScene
	var arciere := QuestNPC.new()
	arciere.display_name = "Arciere test"
	arciere.npc_id = "arciere"
	arciere.model_scene = sc_arc
	arciere.position = Vector3(5.0, 0.0, 0.0)
	add_child_autofree(arciere)
	var finto2 := Node3D.new()
	finto2.add_to_group("player")
	finto2.position = Vector3(5.0, 0.0, 14.0)
	add_child_autofree(finto2)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_false(bool(arciere.get("_saluto_in_corso")), "saluto statico partito da lontano")
	finto2.position = Vector3(5.0, 0.0, 2.0)
	for i in range(14):
		await get_tree().process_frame
	assert_true(bool(arciere.get("_saluto_in_corso")), "il personaggio statico non saluta all'avvicinarsi")
	var visual := arciere.get("_visual") as Node3D
	assert_not_null(visual, "Visual mancante sul QuestNPC statico")
	if visual != null:
		var movimento := absf(visual.rotation.x) + absf(visual.rotation.z)
		assert_gt(movimento, 0.005, "il personaggio statico non si muove durante il saluto")
