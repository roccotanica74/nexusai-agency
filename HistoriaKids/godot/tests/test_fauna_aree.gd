extends Node

## Verifica fauna e oggetti nelle nuove aree (Torres, Arborea, Calari):
## stessi animali di montagna della Gallura (5 cinghiali, 2 mufloni, 2 cervi
## per montagna), cinghiale aggressivo vicino alla domus "fate" (tocco -5%,
## cooldown 10 s, difesa con torcia accesa o bastone), torcia nella Capanna
## del Capotribu' e bastone davanti alla prima domus; a Calari 5 cinghiali
## aggressivi in giro con giri ad anello fissi.

var _errori := 0
var _ok := 0


func _ok_msg(msg: String) -> void:
	_ok += 1
	print("FAUNA_OK ", msg)


func _fail(msg: String) -> void:
	_errori += 1
	print("FAUNA_FAIL ", msg)


func _ready() -> void:
	await _esegui()


func _spec_domus(monte: Node3D, tipo: String) -> Dictionary:
	var specs_v = monte.get("domus_specs")
	if specs_v == null or typeof(specs_v) != TYPE_ARRAY:
		return {}
	for s_v in (specs_v as Array):
		var s: Dictionary = s_v as Dictionary
		if String(s.get("tipo", "")) == tipo:
			return s
	return {}


func _verifica_cinghiale_aggressivo(a: AnimalActor, etichetta: String) -> void:
	if a == null:
		_fail(etichetta + ": cinghiale mancante")
		return
	if a.animal_id != "cinghiale" or not a.aggressivo:
		_fail(etichetta + ": non e' un cinghiale aggressivo")
		return
	if absf(a.danno_energia - 5.0) > 0.01 or absf(a.cooldown_tocco - 10.0) > 0.01 or absf(a.raggio_vista - 16.0) > 0.01 or absf(a.distanza_tocco - 1.25) > 0.01 or absf(a.velocita_attacco - 2.6) > 0.01 or absf(a.distanza_fuga_protetta - 11.0) > 0.01:
		_fail(etichetta + ": parametri diversi da Gallura (danno=%.1f cd=%.1f vista=%.1f tocco=%.2f attacco=%.2f fuga=%.1f)" % [a.danno_energia, a.cooldown_tocco, a.raggio_vista, a.distanza_tocco, a.velocita_attacco, a.distanza_fuga_protetta])
		return
	_ok_msg(etichetta + ": cinghiale aggressivo con parametri Gallura (-5%, cooldown 10 s, torcia/bastone lo allontanano)")


func _verifica_area(area: String, scena_path: String, monti_def: Array) -> void:
	GameState.new_game("luca")
	GameState.modo_visita = false
	GameState.zona_selezionata = area
	GameState.current_area = area
	var scn := load(scena_path) as PackedScene
	if scn == null:
		_fail(area + ": scena non caricata")
		return
	var mondo := scn.instantiate() as Node3D
	add_child(mondo)
	for i in range(8):
		await get_tree().process_frame
	# Torcia nella Capanna del Capotribu'
	var cap := mondo.get_node_or_null("CapannaVisitabile") as Node3D
	var torcia: ToolComponent = null
	if cap != null:
		torcia = cap.get_node_or_null("OggettoCapanna_torcia") as ToolComponent
	if torcia != null and torcia.tool_id == "torcia" and torcia.position.distance_to(Vector3(1.27, 0.61, 0.84)) < 0.05:
		_ok_msg(area + ": torcia raccoglibile nella Capanna del Capotribu' (stessa posizione della Gallura)")
	else:
		_fail(area + ": torcia mancante o fuori posto nella Capanna del Capotribu'")
	for m_v in monti_def:
		var mdef: Dictionary = m_v as Dictionary
		var monte := mondo.get_node_or_null(String(mdef["nodo"])) as Node3D
		if monte == null:
			_fail(area + ": monte mancante " + String(mdef["nodo"]))
			continue
		var suff := String(mdef["suff"])
		# Animali di montagna: 5 cinghiali, 2 mufloni, 2 cervi (come Gallura)
		var conta := {"cinghiale": 0, "muflone": 0, "cervo": 0}
		var n_selvatici := 0
		for c in monte.get_children():
			if c is AnimalActor and String(c.name).begins_with("AnimaleMontagna_" + suff + "_"):
				var aa := c as AnimalActor
				n_selvatici += 1
				if conta.has(aa.animal_id):
					conta[aa.animal_id] = int(conta[aa.animal_id]) + 1
				if aa.aggressivo:
					_fail(area + "/" + suff + ": animale di montagna non deve essere aggressivo: " + String(aa.name))
				if not aa.stay_on_path or aa.path_points.size() < 100:
					_fail(area + "/" + suff + ": animale non legato al sentiero: " + String(aa.name))
		if n_selvatici == 9 and int(conta["cinghiale"]) == 5 and int(conta["muflone"]) == 2 and int(conta["cervo"]) == 2:
			_ok_msg(area + "/" + suff + ": animali di montagna come Gallura (5 cinghiali, 2 mufloni, 2 cervi sul sentiero)")
		else:
			_fail(area + "/" + suff + ": animali montagna errati: totale=%d %s" % [n_selvatici, str(conta)])
		# Bastone davanti alla prima domus (tipo "inizio")
		var bastone := monte.get_node_or_null("BastonePrimaDomus") as ToolComponent
		var spec_ini := _spec_domus(monte, "inizio")
		if bastone != null and bastone.tool_id == "bastone" and not spec_ini.is_empty():
			var db := Vector2(bastone.position.x - float(spec_ini["x"]), bastone.position.z - float(spec_ini["z"])).length()
			if db <= 8.0:
				_ok_msg(area + "/" + suff + ": bastone raccoglibile davanti alla prima domus (%.1f m)" % db)
			else:
				_fail(area + "/" + suff + ": bastone troppo lontano dalla prima domus (%.1f m)" % db)
		else:
			_fail(area + "/" + suff + ": bastone davanti alla prima domus mancante")
		# Cinghiale aggressivo vicino alla domus "fate"
		var boar := monte.get_node_or_null("CinghialeDomusFate") as AnimalActor
		_verifica_cinghiale_aggressivo(boar, area + "/" + suff + " CinghialeDomusFate")
		if boar != null:
			var spec_fate := _spec_domus(monte, "fate")
			if not spec_fate.is_empty():
				var df := Vector2(boar.position.x - float(spec_fate["x"]), boar.position.z - float(spec_fate["z"])).length()
				if df <= 12.0:
					_ok_msg(area + "/" + suff + ": cinghiale aggressivo vicino alla domus fate (%.1f m)" % df)
				else:
					_fail(area + "/" + suff + ": cinghiale aggressivo troppo lontano dalla domus fate (%.1f m)" % df)
	# Calari: 5 cinghiali aggressivi in giro con giri fissi ad anello
	if area == "calari":
		var loop_boars: Array = []
		var percorsi_visti: Array = []
		var ok_loop := true
		for i in range(1, 6):
			var cb := mondo.get_node_or_null("CinghialeCalari%d" % i) as AnimalActor
			if cb == null:
				ok_loop = false
				_fail("Calari: CinghialeCalari%d mancante" % i)
				continue
			loop_boars.append(cb)
			if cb.animal_id != "cinghiale" or not cb.aggressivo or not cb.loop_percorso:
				ok_loop = false
				_fail("Calari: CinghialeCalari%d non aggressivo o senza giro" % i)
			if cb.path_points.size() < 100:
				ok_loop = false
				_fail("Calari: CinghialeCalari%d ha un giro troppo corto" % i)
			if absf(cb.danno_energia - 5.0) > 0.01 or absf(cb.cooldown_tocco - 10.0) > 0.01 or absf(cb.raggio_vista - 14.0) > 0.01 or absf(cb.distanza_tocco - 1.3) > 0.01 or absf(cb.velocita_attacco - 2.9) > 0.01 or absf(cb.distanza_fuga_protetta - 11.0) > 0.01 or absf(cb.run_speed - 3.0) > 0.01:
				ok_loop = false
				_fail("Calari: CinghialeCalari%d ha parametri diversi da quelli di Gallura" % i)
			if absf(cb.tempo_inseguimento_max - 5.0) > 0.01:
				ok_loop = false
				_fail("Calari: CinghialeCalari%d non ha il limite di inseguimento di 5 s (%.2f)" % [i, cb.tempo_inseguimento_max])
			if cb.path_points.size() >= 1:
				var p0: Vector2 = cb.path_points[0] as Vector2
				for pv in percorsi_visti:
					if (pv as Vector2).distance_to(p0) < 5.0:
						ok_loop = false
						_fail("Calari: due cinghiali hanno lo stesso giro")
				percorsi_visti.append(p0)
		if ok_loop and loop_boars.size() == 5:
			_ok_msg("Calari: 5 cinghiali aggressivi in giro, ognuno con il proprio giro ad anello fisso (parametri Gallura, inseguimento max 5 s)")
		# Si muovono lungo il proprio giro (sempre attivi, anche di giorno)
		if loop_boars.size() == 5:
			var pos0: Array = []
			for b_v in loop_boars:
				pos0.append((b_v as AnimalActor).global_position)
			for i in range(150):
				await get_tree().physics_frame
			var mossi := 0
			for i in range(5):
				var bb := loop_boars[i] as AnimalActor
				if bb.global_position.distance_to(pos0[i] as Vector3) > 0.8:
					mossi += 1
				# resta vicino al proprio percorso
				var migliore := 1.0e18
				for pv in bb.path_points:
					var p2: Vector2 = pv as Vector2
					var d2 := Vector2(bb.global_position.x - p2.x, bb.global_position.z - p2.y).length_squared()
					if d2 < migliore:
						migliore = d2
				if sqrt(migliore) > 3.5:
					_fail("Calari: %s si e' allontanato dal proprio giro (%.1f m)" % [String(bb.name), sqrt(migliore)])
			if mossi == 5:
				_ok_msg("Calari: tutti i 5 cinghiali percorrono il proprio giro (sempre visibili, anche di giorno)")
			else:
				_fail("Calari: cinghiali del giro non in movimento (%d/5)" % mossi)
			# Comportamento: inseguono il giocatore al massimo 5 s, poi tornano al giro.
			var pl := get_tree().get_first_node_in_group("player") as CharacterBody3D
			var mcal := mondo.get_node_or_null("MonteCalari") as Node3D
			var bb := loop_boars[0] as AnimalActor
			if pl != null and mcal != null and bb != null:
				bb.velocita_attacco = 0.35
				bb.set("_tempo_inseguimento", 0.0)
				bb.set("_pausa_inseguimento", 0.0)
				bb.set("_tocco_cd", 0.0)
				var p_b := bb.global_position
				var via := Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, bb.rotation.y + 0.6)
				var pp := Vector2(p_b.x + via.x * 7.0, p_b.z + via.z * 7.0)
				var yp := maxf(0.0, float(mcal.call("_altezza_rete", pp.x, pp.y))) + 0.4
				pl.global_position = Vector3(pp.x, yp, pp.y)
				pl.velocity = Vector3.ZERO
				var partito := false
				for i in range(60):
					await get_tree().physics_frame
					if float(bb.get("_tempo_inseguimento")) > 0.05:
						partito = true
						break
				var in_pausa := false
				for i in range(420):
					await get_tree().physics_frame
					if float(bb.get("_pausa_inseguimento")) > 0.0:
						in_pausa = true
						break
				if partito and in_pausa:
					var d_start := 1.0e18
					for pv in bb.path_points:
						var p2: Vector2 = pv as Vector2
						var d2 := Vector2(bb.global_position.x - p2.x, bb.global_position.z - p2.y).length_squared()
						if d2 < d_start:
							d_start = d2
					d_start = sqrt(d_start)
					for i in range(180):
						await get_tree().physics_frame
					var d_after := 1.0e18
					for pv in bb.path_points:
						var p2: Vector2 = pv as Vector2
						var d2 := Vector2(bb.global_position.x - p2.x, bb.global_position.z - p2.y).length_squared()
						if d2 < d_after:
							d_after = d2
					d_after = sqrt(d_after)
					if d_after < d_start + 0.3:
						_ok_msg("Calari: i 5 cinghiali inseguono il giocatore max 5 s e poi tornano al proprio giro")
					else:
						_fail("Calari: cinghiale non torna al giro dopo 5 s (%.1f -> %.1f m)" % [d_start, d_after])
				else:
					_fail("Calari: inseguimento max 5 s non verificato (partito=%s pausa=%s)" % [str(partito), str(in_pausa)])
	# Raccolta di torcia e bastone con interazione (come Gallura)
	if torcia != null and not torcia.taken:
		torcia.call("interact")
		await get_tree().physics_frame
		if GameState.has_tool("torcia"):
			_ok_msg(area + ": torcia raccolta dalla Capanna del Capotribu'")
		else:
			_fail(area + ": torcia non raccolta")
	else:
		_fail(area + ": torcia non disponibile nella Capanna")
	var primo_bastone := mondo.find_child("BastonePrimaDomus", true, false) as ToolComponent
	if primo_bastone != null and not primo_bastone.taken:
		primo_bastone.call("interact")
		await get_tree().physics_frame
		if GameState.has_tool("bastone"):
			_ok_msg(area + ": bastone raccolto davanti alla prima domus")
		else:
			_fail(area + ": bastone non raccolto")
	else:
		_fail(area + ": bastone non disponibile")
	mondo.queue_free()
	for i in range(3):
		await get_tree().process_frame


func _esegui() -> void:
	await _verifica_area("torres", "res://worlds/torres/torres_demo.tscn", [
		{"nodo": "MonteTorres", "suff": "Torres"},
	])
	await _verifica_area("arborea", "res://worlds/arborea/arborea_demo.tscn", [
		{"nodo": "MonteArboreaOvest", "suff": "ArboreaOvest"},
		{"nodo": "MonteArboreaEst", "suff": "ArboreaEst"},
	])
	await _verifica_area("calari", "res://worlds/calari/calari_demo.tscn", [
		{"nodo": "MonteCalari", "suff": "Calari"},
	])
	GameState.modo_visita = false
	if _errori == 0:
		print("TEST_FAUNA_AREE_OK (%d controlli)" % _ok)
	else:
		print("TEST_FAUNA_AREE_FAIL (%d errori, %d ok)" % [_errori, _ok])
	await get_tree().process_frame
	get_tree().quit(0 if _errori == 0 else 1)
