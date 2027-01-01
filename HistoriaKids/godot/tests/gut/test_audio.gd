extends GutTest

## Test del sistema audio (Fase audio): bus, impostazioni, musica dinamica,
## ambienti, passi, audio 3D con priorita', componenti e agganci UI/missioni.

func before_each() -> void:
	SaveSystem.erase()
	GameState.new_game("luca")
	GameState.percorso_strict = false
	GameState.settings = GameState.DEFAULT_SETTINGS.duplicate(true)
	AudioManager.apply_settings()
	AudioManager.set_interno(false)
	AudioManager.set_zone("playground")
	AudioManager.set_time_of_day(10.0)
	AudioManager.set_ambience("prato", 0.05)
	AudioManager.reset_test_counters()


func after_all() -> void:
	if Ui != null:
		Ui.hide_all()
	AudioManager.set_interno(false)
	AudioManager.set_zone("playground")
	AudioManager.set_time_of_day(10.0)
	AudioManager.set_ambience("prato", 0.05)


func test_bus_audio_e_riverbero() -> void:
	for b in AudioManager.BUS_NAMES:
		assert_ne(AudioServer.get_bus_index(str(b)), -1, "bus mancante: " + str(b))
	for b in ["Music", "Ambience", "SFX", "Animals", "Footsteps", "UI", "Voice"]:
		var idx := AudioServer.get_bus_index(str(b))
		assert_eq(str(AudioServer.get_bus_send(idx)), "Master", "send errato per " + str(b))
	assert_true(AudioServer.get_bus_effect_count(AudioServer.get_bus_index("SFX")) >= 1, "riverbero assente su SFX")
	assert_true(AudioServer.get_bus_effect_count(AudioServer.get_bus_index("Footsteps")) >= 1, "riverbero assente su Footsteps")
	AudioManager.set_interno(false)
	assert_lt(AudioManager.get_reverb_wet(), 0.05, "riverbero non asciutto all'aperto")
	AudioManager.set_interno(true)
	assert_true(AudioManager.is_interno(), "stato interno non attivo")
	assert_gt(AudioManager.get_reverb_wet(), 0.2, "riverbero non attivo all'interno")
	AudioManager.set_interno(false)


func test_catalogo_file_audio_esistenti() -> void:
	assert_gt(AudioBank.all_ids().size(), 40, "catalogo audio troppo piccolo")
	for id in AudioBank.all_ids():
		var paths := AudioBank.paths(str(id))
		assert_false(paths.is_empty(), "nessun file per il suono " + str(id))
		for p in paths:
			assert_true(ResourceLoader.exists(str(p)), "file audio mancante: " + str(p))
	for stato in AudioBank.MUSIC_FILES.keys():
		assert_true(ResourceLoader.exists(AudioBank.music_path(str(stato))), "musica mancante: " + str(stato))
	for amb in AudioBank.AMBIENCE_FILES.keys():
		assert_true(ResourceLoader.exists(AudioBank.ambience_path(str(amb))), "ambiente mancante: " + str(amb))
	for sup in ["erba", "pietra", "legno", "terra"]:
		assert_gt(AudioBank.footstep_paths(sup).size(), 0, "passi mancanti per " + sup)
		for p in AudioBank.footstep_paths(sup):
			assert_true(ResourceLoader.exists(str(p)), "file passo mancante: " + str(p))


func test_impostazioni_volume_e_salvataggio() -> void:
	AudioManager.set_volume("music", 0.5)
	assert_almost_eq(AudioManager.get_bus_volume_linear("music"), 0.25, 0.02, "volume lineare musica errato")
	assert_false(AudioManager.is_bus_muted("music"), "musica mutata a 0.5")
	AudioManager.set_volume("sfx", 0.0)
	assert_true(AudioManager.is_bus_muted("sfx"), "SFX non mutati a volume 0")
	AudioManager.set_volume("sfx", 0.85)
	assert_false(AudioManager.is_bus_muted("sfx"), "SFX ancora mutati")
	AudioManager.set_volume("music", 0.4)
	AudioManager.set_volume("ambience", 0.6)
	GameState.save_game()
	GameState.settings["music"] = 0.1
	AudioManager.apply_settings()
	assert_true(GameState.load_game(), "caricamento salvataggio fallito")
	assert_almost_eq(float(GameState.settings.get("music", 0.0)), 0.4, 0.001, "impostazione musica non ripristinata")
	assert_almost_eq(AudioManager.get_bus_volume_linear("music"), 0.16, 0.02, "bus musica non riapplicato dopo load")
	assert_almost_eq(AudioManager.get_bus_volume_linear("ambience"), 0.36, 0.03, "bus ambiente non riapplicato dopo load")


func test_musica_dinamica_e_silenzio() -> void:
	AudioManager.set_interno(false)
	AudioManager.set_zone("playground")
	AudioManager.set_time_of_day(12.0)
	assert_eq(AudioManager.get_desired_music_state(), "esplorazione", "stato giorno playground")
	assert_eq(AudioManager.music.get_state(), "esplorazione", "musica non impostata su esplorazione")
	AudioManager.set_zone("villaggio")
	assert_eq(AudioManager.get_desired_music_state(), "villaggio", "stato villaggio giorno")
	assert_eq(AudioManager.music.get_state(), "villaggio")
	AudioManager.set_time_of_day(22.0)
	assert_eq(AudioManager.get_desired_music_state(), "notte", "stato notte villaggio")
	assert_eq(AudioManager.music.get_state(), "notte")
	AudioManager.set_zone("mistero")
	assert_eq(AudioManager.get_desired_music_state(), "notte", "di notte anche mistero usa la musica notturna paurosa")
	AudioManager.set_interno(true)
	assert_eq(AudioManager.get_desired_music_state(), "mistero", "interno domus/nuraghe: tema mistero")
	assert_eq(AudioManager.music.get_state(), "mistero")
	AudioManager.set_interno(true, "pozzo")
	assert_eq(AudioManager.get_desired_music_state(), "pozzo", "interno pozzo sacro: tema dedicato")
	assert_eq(AudioManager.music.get_state(), "pozzo")
	AudioManager.set_interno(false)
	AudioManager.set_zone("playground")
	AudioManager.set_time_of_day(12.0)
	AudioManager.flash_pericolo(1.0)
	assert_eq(AudioManager.music.get_state(), "pericolo", "stato pericolo non attivato")
	AudioManager._process(1.2)
	await get_tree().process_frame
	assert_eq(AudioManager.music.get_state(), "esplorazione", "ritorno a esplorazione dopo pericolo")
	var stinger_prima := AudioManager.music.get_stinger_count()
	AudioManager.play_music_stinger("ricompensa")
	assert_gt(AudioManager.music.get_stinger_count(), stinger_prima, "stinger ricompensa non riprodotto")
	assert_true(AudioManager.music.is_stinger_playing(), "player stinger non in riproduzione")
	var storico := AudioManager.music.get_state_history()
	assert_true("esplorazione" in storico and "villaggio" in storico and "notte" in storico and "pericolo" in storico, "storico stati musica incompleto")


func test_ambienti_e_passi() -> void:
	AudioManager.set_ambience("torrente", 0.05)
	assert_eq(AudioManager.ambience.get_ambiente(), "torrente")
	# di notte il prato (uccellini) diventa ambiente notturno (grilli, vento, gufi)
	AudioManager.set_time_of_day(22.0)
	AudioManager.set_ambience("prato", 0.05)
	assert_eq(AudioManager.ambience.get_ambiente(), "notte", "di notte l'ambiente prato deve lasciare il posto a amb_notte")
	assert_eq(AudioManager.get_desired_music_state(), "notte", "di notte musica paurosa")
	AudioManager.set_time_of_day(10.0)
	assert_eq(AudioManager.ambience.get_ambiente(), "prato", "di giorno torna l'ambiente prato")
	AudioManager.set_ambience("torrente", 0.05)
	await get_tree().create_timer(0.15).timeout
	AudioManager.set_ambience("grotta", 0.05)
	assert_eq(AudioManager.ambience.get_ambiente(), "grotta")
	await get_tree().create_timer(0.15).timeout
	AudioManager.reset_test_counters()
	for s in ["erba", "pietra", "legno", "terra"]:
		var ok := AudioManager.play_footstep(str(s), false)
		assert_true(ok, "passo non riprodotto su " + str(s))
		assert_true(AudioManager.footsteps.get_surface_play_count(str(s)) >= 1, "conteggio passi errato per " + str(s))
	assert_true(AudioManager.play_footstep("erba", true, 3.0), "passo di atterraggio non riprodotto")
	assert_gt(AudioManager.footsteps.get_play_count(), 4, "pool passi non usato")
	var p := AudioManager.footsteps.get_node_or_null("Passo0") as AudioStreamPlayer
	assert_not_null(p, "player passi mancante")
	if p != null:
		assert_eq(p.bus, &"Footsteps", "player passi non instradato su Footsteps")


func test_audio_3d_priorita_e_limite() -> void:
	AudioManager.reset_test_counters()
	var massimo := AudioManager.get_max_3d_voices()
	assert_eq(massimo, 16, "limite voci 3D inatteso")
	for i in range(massimo):
		assert_true(AudioManager.play_sfx_3d("hammer_hit", Vector3(float(i), 0.0, 0.0), "SFX", 2), "voce 3D %d rifiutata" % i)
	assert_eq(AudioManager.sfx_3d_played, massimo, "conteggio voci 3D pieno errato")
	var skip_prima := AudioManager.sfx_3d_skipped
	assert_false(AudioManager.play_sfx_3d("hammer_hit", Vector3.ZERO, "SFX", 1), "voce a bassa priorita' non saltata a pool pieno")
	assert_eq(AudioManager.sfx_3d_skipped, skip_prima + 1, "conteggio salti priorita' errato")
	assert_true(AudioManager.play_sfx_3d("target_hit", Vector3(1, 0, 1), "SFX", 5), "voce ad alta priorita' non rubata")
	assert_eq(AudioManager.sfx_3d_played, massimo + 1, "furto priorita' non riuscito")
	assert_true(AudioManager.get_active_3d_voices() <= massimo, "limite voci 3D superato")
	AudioManager.reset_test_counters()


func test_componenti_audio_animale_e_interazione() -> void:
	var anim := AnimalAudioComponent.new()
	anim.animal_id = "pecora"
	add_child(anim)
	await get_tree().process_frame
	assert_true(anim.is_in_group("audio_animali"), "componente animale non in gruppo")
	AudioManager.reset_test_counters()
	assert_true(anim.forzare_verso(), "verso animale non riprodotto")
	assert_eq(anim.play_count, 1, "contatore versi animale errato")
	assert_eq(anim.last_sound_id, "animal_pecora", "id suono animale errato")
	anim.queue_free()

	var inter := InteractionAudioComponent.new()
	inter.sound_id = "item_pickup"
	inter.cooldown = 0.2
	add_child(inter)
	await get_tree().process_frame
	AudioManager.reset_test_counters()
	assert_true(inter.play("item_pickup"), "suono interazione non riprodotto")
	assert_false(inter.play("item_pickup"), "cooldown interazione non rispettato")
	assert_eq(inter.play_count, 1, "contatore interazione errato")
	await get_tree().create_timer(0.25).timeout
	assert_true(inter.play(), "suono interazione non riprodotto dopo cooldown")
	assert_eq(inter.play_count, 2, "secondo suono interazione non contato")
	inter.queue_free()
	AudioManager.reset_test_counters()


func test_ui_e_missioni_audio() -> void:
	AudioManager.reset_test_counters()
	var player_scene: PackedScene = load("res://player/controller/player.tscn") as PackedScene
	var pl := player_scene.instantiate() as Node
	add_child(pl)
	await get_tree().process_frame
	Ui.open_inventory()
	await get_tree().process_frame
	assert_gt(AudioManager.ui_played, 0, "nessun suono UI all'apertura inventario")
	Ui.close_inventory()
	await get_tree().process_frame
	pl.queue_free()
	Ui.hide_all()

	AudioManager.reset_test_counters()
	GameState.new_game("luca")
	GameState.percorso_strict = false
	assert_true(Quests.accept("pastore_recinto"), "missione pastore non accettata")
	assert_gt(AudioManager.sfx_played, 0, "nessun suono all'accettazione missione")
	var stinger_prima := AudioManager.music.get_stinger_count()
	Quests.notify_event("repair", "staccionata")
	Quests.notify_event("meet_animal", "pecora")
	assert_true(GameState.is_quest_completed("pastore_recinto"), "missione pastore non completata")
	assert_gt(AudioManager.sfx_played, 1, "nessun suono di progresso/completamento")
	assert_gt(AudioManager.music.get_stinger_count(), stinger_prima, "stinger ricompensa non suonato a fine missione")
	AudioManager.reset_test_counters()
