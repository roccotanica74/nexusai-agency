extends Node

## Test funzionale della Fase 1. Eseguibile con:
##   godot --headless res://tests/test_phase1.tscn

var _fails: Array[String] = []


func _ready() -> void:
	SaveSystem.erase()
	await get_tree().process_frame

	# 1. catalogo
	if Catalog.total_collectibles() < 1:
		_fails.append("catalogo collectible vuoto")
	if Catalog.CONTENT.size() < 3:
		_fails.append("contenuti enciclopedia insufficienti")

	# 2. NPC narrante
	GameState.new_game("luca")
	var npc: Node = (load("res://components/educational_npc/educational_npc.tscn") as PackedScene).instantiate()
	npc.set("data", load("res://resources/npcs/sacerdote.tres"))
	add_child(npc)
	await get_tree().process_frame
	npc.interact()
	if not GameState.has_heard("content.bronzetti"):
		_fails.append("NPC: contenuto non registrato come ascoltato")
	var popup_visible: bool = Ui.get("_popup").visible
	if not popup_visible:
		_fails.append("NPC: scheda educativa non mostrata")
	Ui.close_popup()

	# 3. reperto collezionabile
	var item: Node = (load("res://components/collectible/collectible.tscn") as PackedScene).instantiate()
	item.set("data", load("res://resources/collectibles/bronzetto.tres"))
	add_child(item)
	await get_tree().process_frame
	item.interact()
	if not GameState.is_collected("village.bronzetto"):
		_fails.append("collectible: reperto non registrato")
	if GameState.collected.size() != 1:
		_fails.append("collectible: contatore errato (%d)" % GameState.collected.size())
	Ui.close_popup()

	# 4. interazione doppia non deve duplicare
	var item2: Node = (load("res://components/collectible/collectible.tscn") as PackedScene).instantiate()
	item2.set("data", load("res://resources/collectibles/bronzetto.tres"))
	add_child(item2)
	await get_tree().process_frame
	if not GameState.collect("village.bronzetto"):
		pass# atteso: rifiutato
	if GameState.collected.size() != 1:
		_fails.append("collectible: duplicato registrato")

	# 5. salvataggio e ripristino
	GameState.set_character("sofia")
	if not GameState.save_game():
		_fails.append("save: scrittura fallita")
	GameState.new_game("luca")
	if not GameState.load_game():
		_fails.append("save: lettura fallita")
	if GameState.selected_character != "sofia":
		_fails.append("save: personaggio non ripristinato")
	if not GameState.is_collected("village.bronzetto"):
		_fails.append("save: reperto non ripristinato")
	if not GameState.has_heard("content.bronzetti"):
		_fails.append("save: contenuto ascoltato non ripristinato")

	# 6. enciclopedia apre un contenuto
	Ui.open_encyclopedia()
	await get_tree().process_frame
	if not Ui.get("_panel_encyclopedia").visible:
		_fails.append("enciclopedia: pannello non visibile")
	if Ui.get("_detail_title").text == "":
		_fails.append("enciclopedia: titolo non impostato")
	Ui.close_encyclopedia()

	# 7. collezione mostra le voci
	Ui.open_collection()
	await get_tree().process_frame
	if not Ui.get("_panel_collection").visible:
		_fails.append("collezione: pannello non visibile")
	Ui.close_collection()

	# 8. personaggio giocabile con modello 3D animato e cambio personaggio
	var player_scene: PackedScene = load("res://player/controller/player.tscn") as PackedScene
	var player: Node = player_scene.instantiate()
	add_child(player)
	await get_tree().process_frame
	player.set_physics_process(false)
	if not player.is_in_group("player"):
		_fails.append("player: non nel gruppo player")
	var anim: AnimationPlayer = player.get("_anim") as AnimationPlayer
	if anim == null:
		_fails.append("player: AnimationPlayer assente")
	else:
		for nome in ["idle", "walk", "run", "jump", "talk", "pickup"]:
			if not anim.has_animation(nome):
				_fails.append("player: animazione mancante " + nome)
	var tree: AnimationTree = player.get("_tree") as AnimationTree
	var playback: AnimationNodeStateMachinePlayback = player.get("_playback") as AnimationNodeStateMachinePlayback
	if tree == null or not tree.active:
		_fails.append("player: AnimationTree assente o non attivo")
	elif playback == null:
		_fails.append("player: playback della state machine assente")
	else:
		tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		for stato in ["walk", "run", "jump", "talk", "pickup", "idle"]:
			player.call("_go_state", StringName(stato))
			for i in 10:
				tree.advance(0.05)
			if str(playback.get_current_node()) != stato:
				_fails.append("player: la state machine non raggiunge %s (stato=%s)" % [stato, str(playback.get_current_node())])
	GameState.set_character("sofia")
	await get_tree().process_frame
	var model: Node3D = player.get("_model") as Node3D
	if model == null:
		_fails.append("player: modello Sofia non istanziato")
	elif not model.scene_file_path.contains("Sofia_v01"):
		_fails.append("player: modello sbagliato dopo il cambio personaggio (%s)" % model.scene_file_path)
	var tree2: AnimationTree = player.get("_tree") as AnimationTree
	if tree2 == null or not tree2.active:
		_fails.append("player: albero animazioni assente dopo il cambio a Sofia")
	player.queue_free()

	# 9. nuraghi 3D (GLB) caricabili e con mesh
	for percorso in ["res://assets/models/Nuraghe_v01.glb", "res://assets/models/Nuraghe2_v01.glb",
			"res://assets/models/SantuAntine_v01.glb", "res://assets/models/Losa_v01.glb"]:
		var sc: PackedScene = load(percorso) as PackedScene
		if sc == null or not sc.can_instantiate():
			_fails.append("nuraghe non caricabile: " + percorso)
			continue
		var nur: Node3D = sc.instantiate() as Node3D
		add_child(nur)
		await get_tree().process_frame
		var mesh_nodes: Array = nur.find_children("*", "MeshInstance3D", true, false)
		if mesh_nodes.is_empty():
			_fails.append("nuraghe senza mesh: " + percorso)
		else:
			var mi: MeshInstance3D = mesh_nodes[0] as MeshInstance3D
			if mi.mesh == null or mi.mesh.get_surface_count() < 1:
				_fails.append("nuraghe mesh vuota: " + percorso)
		nur.queue_free()

	# 10. capanne 3D (GLB) e asset ambientali caricabili
	for percorso in ["res://assets/models/Capanna_v01.glb", "res://assets/models/Capanna2_v01.glb",
			"res://assets/models/CapannaRiunioni_v01.glb"]:
		var sc: PackedScene = load(percorso) as PackedScene
		if sc == null or not sc.can_instantiate():
			_fails.append("capanna non caricabile: " + percorso)
			continue
		var cap: Node3D = sc.instantiate() as Node3D
		add_child(cap)
		await get_tree().process_frame
		if cap.find_children("*", "MeshInstance3D", true, false).is_empty():
			_fails.append("capanna senza mesh: " + percorso)
		cap.queue_free()
	for risorsa in ["res://assets/models/env/Boulder_v01.glb", "res://assets/models/env/Sasso_v01.glb",
			"res://assets/models/env/Felce_v01.glb", "res://assets/models/env/Fiore_v01.glb",
			"res://assets/models/env/Leccio_v01.glb", "res://assets/models/env/Cespuglio_v01.glb",
			"res://assets/models/env/Arbusto_v01.glb", "res://assets/models/env/Pino_v01.glb",
			"res://assets/models/env/Quercia_v01.glb", "res://assets/models/env/Ulivo_v01.glb",
			"res://assets/textures/well/pietra_nuraghe.png", "res://assets/textures/well/pietra_nuraghe_normal.png",
			"res://assets/textures/well/pool_bottom.png",
			"res://worlds/village/acqua_pozzo.gdshader", "res://worlds/village/raggio_pozzo.gdshader",
			"res://worlds/village/ambiente_esteso.gd", "res://worlds/village/fiume.gdshader",
			"res://worlds/village/montagna_sfondo.gdshader", "res://worlds/village/cielo.gdshader",
			"res://worlds/village/uccello.gdshader", "res://worlds/village/uccelli.gd",
			"res://worlds/village/falo_nuragico.gd", "res://worlds/village/ciclo_giorno_notte.gd",
			"res://worlds/village/spiaggia.gd", "res://worlds/village/fenicotteri.gd",
			"res://worlds/village/monte_visitabile.gd", "res://worlds/village/territorio_extra.gd",
			"res://assets/models/domus/DomusNuragica.glb", "res://assets/models/domus/DomusDelleFate.glb",
			"res://assets/models/domus/DomusNecropoli.glb", "res://worlds/village/domus_interno.gd",
			"res://worlds/village/domus_interno_1.gd",
			"res://worlds/village/mare.gdshader", "res://worlds/village/laguna.gdshader",
			"res://worlds/village/monte_terreno.gdshader", "res://worlds/village/fenicottero.gdshader",
			"res://assets/textures/spiaggia/sabbia.jpg", "res://assets/textures/spiaggia/sabbia_normal.jpg",
			"res://assets/textures/spiaggia/sabbia_rough.jpg", "res://assets/textures/spiaggia/roccia_rosata.jpg",
			"res://assets/textures/spiaggia/roccia_rosata_normal.jpg", "res://assets/textures/spiaggia/roccia_rosata_rough.jpg",
			"res://assets/textures/landscape/montagna_picco.png", "res://assets/textures/landscape/montagna_crinale_fb.png",
			"res://assets/textures/landscape/montagna_crinale_in.png",
			"res://assets/textures/ground/grass_ground_diff_1k.jpg"]:
		if not ResourceLoader.exists(risorsa):
			_fails.append("risorsa ambiente mancante: " + risorsa)

	# 11. capanna visitabile: parti GLB caricabili e con mesh
	for percorso in ["res://assets/models/capanna_visitabile/Muro_v01.glb",
			"res://assets/models/capanna_visitabile/Tetto_v01.glb",
			"res://assets/models/capanna_visitabile/Pavimento_v01.glb",
			"res://assets/models/capanna_visitabile/Arredi_v01.glb",
			"res://assets/models/capanna_visitabile/Forno_v01.glb",
			"res://assets/models/capanna_visitabile/Scaffale_v01.glb"]:
		var sc: PackedScene = load(percorso) as PackedScene
		if sc == null or not sc.can_instantiate():
			_fails.append("capanna visitabile non caricabile: " + percorso)
			continue
		var parte: Node3D = sc.instantiate() as Node3D
		add_child(parte)
		await get_tree().process_frame
		if parte.find_children("*", "MeshInstance3D", true, false).is_empty():
			_fails.append("capanna visitabile senza mesh: " + percorso)
		parte.queue_free()

	# 12. fabbro animato e tomba dei giganti
	for percorso in ["res://assets/models/Fabbro_v01.glb", "res://assets/models/TombaGiganti_v01.glb",
			"res://assets/models/Nuraghe12_v01.glb", "res://assets/models/PozzoTempiesu_v01.glb",
			"res://assets/models/TombaGiganti2_v01.glb", "res://assets/models/Sacerdote_v01.glb",
			"res://assets/models/PozzoSantaCristina_v01.glb", "res://assets/models/oggetti/Pintadera_v01.glb"]:
		var sc: PackedScene = load(percorso) as PackedScene
		if sc == null or not sc.can_instantiate():
			_fails.append("modello non caricabile: " + percorso)
			continue
		var nodo: Node3D = sc.instantiate() as Node3D
		add_child(nodo)
		await get_tree().process_frame
		if nodo.find_children("*", "MeshInstance3D", true, false).is_empty():
			_fails.append("modello senza mesh: " + percorso)
		if percorso.contains("Fabbro"):
			var anims: Array = nodo.find_children("*", "AnimationPlayer", true, false)
			if anims.is_empty():
				_fails.append("fabbro senza AnimationPlayer")
			else:
				var ap: AnimationPlayer = anims[0] as AnimationPlayer
				if not ap.has_animation("work") or not ap.has_animation("idle"):
					_fails.append("fabbro: animazioni work/idle mancanti")
		nodo.queue_free()

	# 13. sistemi Fase 2-3 (input, interazione, enigmi, progressione, Playground)
	for risorsa in [
			"res://core/input/input_actions.gd",
			"res://systems/progression/progression_rules.gd",
			"res://systems/inventory/tool_catalog.gd",
			"res://systems/interaction/data/interactive_object_data.gd",
			"res://systems/interaction/interactive_prop.gd",
			"res://systems/interaction/prop_interactable.gd",
			"res://systems/interaction/components/carryable_component.gd",
			"res://systems/interaction/components/pushable_component.gd",
			"res://systems/interaction/components/pullable_component.gd",
			"res://systems/interaction/components/floating_component.gd",
			"res://systems/interaction/components/flammable_component.gd",
			"res://systems/interaction/components/torch_ignition_component.gd",
			"res://systems/interaction/components/tool_component.gd",
			"res://systems/interaction/components/inspectable_component.gd",
			"res://systems/interaction/components/climbable_component.gd",
			"res://systems/puzzles/weight_trigger.gd",
			"res://systems/puzzles/pressure_plate.gd",
			"res://systems/puzzles/door_controller.gd",
			"res://systems/puzzles/puzzle_manager.gd",
			"res://systems/puzzles/object_socket.gd",
			"res://systems/save_game/checkpoint_component.gd",
			"res://systems/interaction/components/water_source_component.gd",
			"res://systems/interaction/components/target_component.gd",
			"res://components/animal/animal_actor.gd",
			"res://assets/models/props/Bersaglio_v01.glb",
			"res://assets/models/props/Bronzetto_v01.glb",
			"res://assets/models/props/Ciotola_offerta_v01.glb",
			"res://assets/models/props/Fascio_grano_v01.glb",
			"res://assets/models/props/Fuso_lana_v01.glb",
			"res://resources/props/tronco.tres",
			"res://resources/props/pietra.tres",
			"res://resources/content/playground_acqua.tres",
			"res://worlds/nuragic_age/gameplay_playground.gd",
			"res://worlds/nuragic_age/gameplay_playground.tscn",
			"res://tests/test_playground.gd", "res://tests/test_playground.tscn",
			"res://assets/models/oggetti/OBJ001_wooden_plank.glb",
			"res://assets/models/oggetti/OBJ002_rope.glb",
			"res://assets/models/oggetti/OBJ003_basket.glb",
			"res://assets/models/oggetti/OBJ004_nuragic_vase.glb",
			"res://assets/models/oggetti/OBJ005_hammer.glb",
			"res://assets/models/oggetti/OBJ006_bronze_axe.glb",
			"res://assets/models/oggetti/OBJ007_bow.glb",
			"res://assets/models/oggetti/OBJ009_pouch.glb",
			"res://assets/models/oggetti/OBJ010_torch.glb",
			"res://assets/models/oggetti/OBJ011_bastone.tscn",
			"res://assets/icons/strumenti/OBJ001_wooden_plank.png",
			"res://assets/icons/strumenti/OBJ002_rope.png",
			"res://assets/icons/strumenti/OBJ003_basket.png",
			"res://assets/icons/strumenti/OBJ004_nuragic_vase.png",
			"res://assets/icons/strumenti/OBJ005_hammer.png",
			"res://assets/icons/strumenti/OBJ006_bronze_axe.png",
			"res://assets/icons/strumenti/OBJ007_bow.png",
			"res://assets/icons/strumenti/OBJ009_pouch.png",
			"res://assets/icons/strumenti/OBJ010_torch.png",
			"res://assets/icons/strumenti/OBJ011_bastone.png",
			"res://assets/models/animali/ANI001_sheep.glb",
			"res://assets/models/animali/ANI002_mouflon.glb",
			"res://assets/models/animali/ANI003_boar.glb",
			"res://assets/models/animali/ANI004_deer.glb",
			"res://assets/icons/animali/ANI001_sheep.png",
			"res://assets/icons/animali/ANI002_mouflon.png",
			"res://assets/icons/animali/ANI003_boar.png",
			"res://assets/icons/animali/ANI004_deer.png",
			"res://assets/models/personaggi/Capotribu_nuragico.glb",
			"res://assets/models/personaggi/Pastore_antico.glb",
			"res://assets/models/personaggi/Contadino_nuragico.glb",
			"res://assets/models/personaggi/Artigiana_ceramica.glb",
			"res://assets/models/personaggi/Pellegrino_nuragico.glb",
			"res://assets/models/personaggi/Arciere_mediterraneo.glb",
			"res://assets/models/personaggi/Tessitrice_sarda.glb",
			"res://assets/models/personaggi/Sacerdotessa_nuragica.glb",
			"res://assets/models/personaggi/Suonatore_sardo.glb",
			"res://assets/models/personaggi/Donna_offerente.glb",
			"res://systems/quests/quest_data.gd",
			"res://systems/quests/quest_objective.gd",
			"res://systems/quests/quest_catalog.gd",
			"res://systems/quests/quest_manager.gd",
			"res://systems/dialogue/quest_npc.gd",
			"res://systems/progression/medal_catalog.gd",
			"res://systems/interaction/components/resource_node_component.gd",
			"res://systems/interaction/components/repairable_component.gd",
			"res://systems/puzzles/plank_bridge_slot.gd",
			"res://resources/quests/prova_capotribu.tres",
			"res://resources/quests/pastore_recinto.tres",
			"res://resources/quests/contadino_raccolto.tres",
			"res://resources/quests/artigiana_forno.tres",
			"res://resources/quests/arciere_bersaglio.tres",
			"res://resources/quests/tessitrice_fuso.tres",
			"res://resources/quests/sacerdotessa_offerta.tres",
			"res://systems/audio/audio_bank.gd",
			"res://systems/audio/audio_manager.gd",
			"res://systems/audio/music_manager.gd",
			"res://systems/audio/ambience_manager.gd",
			"res://systems/audio/footstep_manager.gd",
			"res://components/audio/animal_audio_component.gd",
			"res://components/audio/interaction_audio_component.gd",
			"res://default_bus_layout.tres",
			"res://assets/audio/music/mus_esplorazione.ogg",
			"res://assets/audio/music/mus_villaggio.ogg",
			"res://assets/audio/music/mus_mistero.ogg",
			"res://assets/audio/music/mus_pericolo.ogg",
			"res://assets/audio/music/mus_ricompensa.ogg",
			"res://assets/audio/music/mus_notte.ogg",
			"res://assets/audio/music/mus_menu.ogg",
			"res://assets/audio/music/mus_gallura.ogg",
			"res://assets/audio/music/mus_gallura_villaggio.ogg",
			"res://assets/audio/music/mus_torres.ogg",
			"res://assets/audio/music/mus_torres_villaggio.ogg",
			"res://assets/audio/music/mus_arborea.ogg",
			"res://assets/audio/music/mus_arborea_villaggio.ogg",
			"res://assets/audio/music/mus_calari.ogg",
			"res://assets/audio/music/mus_calari_villaggio.ogg",
			"res://assets/audio/music/mus_spiaggia.ogg",
			"res://assets/audio/music/mus_pozzo.ogg",
			"res://assets/audio/music/mus_pioggia.ogg",
			"res://assets/audio/ambience/amb_prato.ogg",
			"res://assets/audio/ambience/amb_torrente.ogg",
			"res://assets/audio/ambience/amb_grotta.ogg",
			"res://assets/audio/ambience/amb_notte.ogg",
			"res://assets/audio/ambience/amb_mare.ogg",
			"res://assets/audio/ambience/amb_vento.ogg",
			"res://assets/audio/ambience/amb_bosco.ogg",
			"res://assets/audio/ambience/amb_villaggio.ogg",
			"res://assets/audio/ambience/amb_pozzo.ogg",
			"res://assets/audio/ambience/amb_pioggia.ogg",
			"res://assets/audio/ui/click_001.ogg",
			"res://assets/audio/sfx/chop.ogg",
			"res://assets/audio/sfx/sfx_uccellino_0.ogg",
			"res://assets/audio/kenney/impacts/impactBell_heavy_000.ogg",
			"res://assets/audio/kenney/rpg/metalPot1.ogg",
			"res://assets/audio/kenney/notifications/rollover1.ogg",
			"res://assets/audio/footsteps/footstep_grass_000.ogg",
			"res://assets/audio/animals/animal_pecora_0.ogg"]:
		if not ResourceLoader.exists(risorsa):
			_fails.append("risorsa Fase 2-3 mancante: " + risorsa)
	for azione in InputActions.action_names():
		if not InputMap.has_action(str(azione)):
			_fails.append("InputMap: azione mancante " + str(azione))
	var dati_tronco: InteractiveObjectData = load("res://resources/props/tronco.tres") as InteractiveObjectData
	if dati_tronco == null or not dati_tronco.pushable or not dati_tronco.pullable or not dati_tronco.floating or dati_tronco.carryable:
		_fails.append("dati tronco non coerenti (spingibile/trascinabile/galleggiante)")
	var dati_pietra: InteractiveObjectData = load("res://resources/props/pietra.tres") as InteractiveObjectData
	if dati_pietra == null or not dati_pietra.carryable or dati_pietra.weight <= 0.0:
		_fails.append("dati pietra non coerenti (trasportabile con peso)")
	if ProgressionRules.points_for("enigma") != 200 or ProgressionRules.points_for("principale") != 500:
		_fails.append("punteggi progressione non coerenti")
	if Catalog.total_content() < 4:
		_fails.append("contenuto enciclopedico del playground non in catalogo")
	if ToolCatalog.ids().size() < 10:
		_fails.append("catalogo strumenti: attesi almeno 10 strumenti, trovati %d" % ToolCatalog.ids().size())
	for cibo_id in ["pagnotta", "formaggio", "banchetto", "borraccia"]:
		if not ToolCatalog.exists(cibo_id):
			_fails.append("catalogo strumenti: cibo mancante " + cibo_id)
	for id_str in ToolCatalog.ids():
		var tool_info: Dictionary = ToolCatalog.get_tool(str(id_str))
		for chiave in ["icon", "model"]:
			var p := str(tool_info.get(chiave, ""))
			if p == "" or not ResourceLoader.exists(p):
				_fails.append("strumento %s: %s mancante (%s)" % [str(id_str), chiave, p])
	# Audio: bus, catalogo e file
	for b in ["Master", "Music", "Ambience", "SFX", "Animals", "Footsteps", "UI", "Voice"]:
		if AudioServer.get_bus_index(b) == -1:
			_fails.append("audio bus mancante: " + b)
	for suono_id in AudioBank.all_ids():
		for p_audio in AudioBank.paths(str(suono_id)):
			if not ResourceLoader.exists(str(p_audio)):
				_fails.append("file audio mancante per %s: %s" % [str(suono_id), str(p_audio)])
	# Audio: musica per area/zona/scena, ambienti e rumori
	for stato_m in ["menu", "villaggio", "esplorazione", "gallura", "gallura_villaggio", "torres", "torres_villaggio", "arborea", "arborea_villaggio", "calari", "calari_villaggio", "spiaggia", "pozzo", "pioggia", "mistero", "notte", "pericolo", "ricompensa", "scoperta"]:
		var mp := AudioBank.music_path(stato_m)
		if mp == "" or not ResourceLoader.exists(mp):
			_fails.append("musica mancante per stato %s: %s" % [stato_m, mp])
	for amb_id in ["prato", "torrente", "grotta", "notte", "mare", "vento", "bosco", "villaggio", "pozzo", "pioggia"]:
		var ap := AudioBank.ambience_path(amb_id)
		if ap == "" or not ResourceLoader.exists(ap):
			_fails.append("ambiente mancante: " + amb_id)
	for zona_r in ["villaggio", "foresta", "bosco", "montagna", "spiaggia", "nuraghe", "mistero", "pozzo", "torrente", "esplorazione", "playground"]:
		var ids_r := AudioBank.rumori_zona(zona_r)
		if ids_r.is_empty():
			_fails.append("rumori ambientali mancanti per zona " + zona_r)
		for id_r in ids_r:
			if AudioBank.paths(str(id_r)).is_empty():
				_fails.append("rumore senza file: " + str(id_r))
	# Audio: regia per area e zona (musica che cambia con zona e scena)
	var zone_attese := [
		["gallura", Vector3(0, 0, 16), "villaggio"],
		["gallura", Vector3(50, 0, -200), "spiaggia"],
		["gallura", Vector3(245, 60, 130), "montagna"],
		["gallura", Vector3(-62, 0, 10), "nuraghe"],
		["gallura", Vector3(-100, 0, -120), "foresta"],
		["torres", Vector3(-245, 0, -135), "villaggio"],
		["torres", Vector3(-300, 50, 35), "montagna"],
		["torres", Vector3(-455, 0, -100), "nuraghe"],
		["arborea", Vector3(-260, 0, 190), "villaggio"],
		["arborea", Vector3(-432, 40, 270), "montagna"],
		["arborea", Vector3(-385, 0, 410), "nuraghe"],
		["calari", Vector3(195, 0, 252), "villaggio"],
		["calari", Vector3(190, 50, 300), "montagna"],
		["calari", Vector3(-68, 0, 400), "pozzo"],
		["calari", Vector3(345, 0, 345), "nuraghe"],
	]
	for za_v in zone_attese:
		var za: Array = za_v as Array
		var z_get := AudioZoneDirector.zona_per_posizione(str(za[0]), za[1] as Vector3)
		if z_get != str(za[2]):
			_fails.append("AudioZoneDirector: %s in %s -> '%s' (atteso '%s')" % [str(za[0]), str(za[1]), z_get, str(za[2])])
	var amb_mare := AudioZoneDirector.ambiente_per_zona("gallura", "spiaggia")
	var amb_vill := AudioZoneDirector.ambiente_per_zona("torres", "villaggio")
	var amb_bosco := AudioZoneDirector.ambiente_per_zona("gallura", "foresta")
	if amb_mare != "mare" or amb_vill != "villaggio" or amb_bosco != "bosco":
		_fails.append("AudioZoneDirector: ambienti per zona errati (%s, %s, %s)" % [amb_mare, amb_vill, amb_bosco])
	var area_prima := AudioManager.get_area()
	var zona_prima := AudioManager.get_zone()
	var ora_prima := AudioManager.get_time_of_day()
	var notte_prima := AudioManager.is_notte_audio()
	AudioManager.set_interno(false)
	AudioManager.set_energia_bassa(false)
	AudioManager.set_notte(false)
	AudioManager.set_time_of_day(10.0)
	var stati_attesi := [
		["gallura", "villaggio", "gallura_villaggio", false, ""],
		["gallura", "foresta", "gallura", false, ""],
		["torres", "villaggio", "torres_villaggio", false, ""],
		["torres", "montagna", "torres", false, ""],
		["arborea", "villaggio", "arborea_villaggio", false, ""],
		["arborea", "foresta", "arborea", false, ""],
		["calari", "villaggio", "calari_villaggio", false, ""],
		["calari", "montagna", "calari", false, ""],
		["calari", "spiaggia", "spiaggia", false, ""],
		["calari", "villaggio", "pozzo", true, "pozzo"],
		["calari", "villaggio", "mistero", true, "mistero"],
		["menu", "villaggio", "menu", false, ""],
	]
	for sa_v in stati_attesi:
		var sa: Array = sa_v as Array
		AudioManager.set_interno(false)
		AudioManager.set_area(str(sa[0]))
		AudioManager.set_zone(str(sa[1]))
		if bool(sa[3]):
			AudioManager.set_interno(true, str(sa[4]))
		var st_get := AudioManager.get_desired_music_state()
		if st_get != str(sa[2]):
			_fails.append("AudioManager: area=%s zona=%s interno=%s/%s -> '%s' (atteso '%s')" % [str(sa[0]), str(sa[1]), str(sa[3]), str(sa[4]), st_get, str(sa[2])])
	AudioManager.set_interno(false)
	AudioManager.set_area("gallura")
	AudioManager.set_zone("villaggio")
	AudioManager.set_time_of_day(10.0)
	AudioManager.set_pioggia(true)
	if AudioManager.get_desired_music_state() != "pioggia":
		_fails.append("AudioManager: con pioggia attesa musica pioggia, trovato " + AudioManager.get_desired_music_state())
	if AudioManager.ambience.get_ambiente() != "pioggia":
		_fails.append("AudioManager: con pioggia atteso ambiente pioggia, trovato " + AudioManager.ambience.get_ambiente())
	AudioManager.set_pioggia(false)
	AudioManager.set_time_of_day(22.0)
	if AudioManager.get_desired_music_state() != "notte":
		_fails.append("AudioManager: di notte atteso stato notte, trovato " + AudioManager.get_desired_music_state())
	AudioManager.set_time_of_day(10.0)
	AudioManager.reset_test_counters()
	if not AudioManager.play_rumore_ambiente("villaggio") or AudioManager.rumori_played < 1:
		_fails.append("AudioManager: rumore ambientale non riprodotto")
	AudioManager.set_interno(false)
	AudioManager.set_area(area_prima)
	AudioManager.set_zone(zona_prima)
	AudioManager.set_time_of_day(ora_prima)
	AudioManager.set_notte(notte_prima)
	AudioManager.reset_test_counters()

	# riepilogo
	if _fails.is_empty():
		print("TEST_RESULT: PASS - 13 gruppi di verifica superati")
		get_tree().quit(0)
	else:
		for f in _fails:
			print("TEST_FAIL: ", f)
		print("TEST_RESULT: FAIL (%d)" % _fails.size())
		get_tree().quit(1)
