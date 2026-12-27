extends Node

## Test dell'area di Torres: montagna piu' grande/alta del Monte Pulchiana,
## 2 sentieri dal lato basso (sud), 4 domus (2 per sentiero), nuraghe
## monotorre sulla sommita' piu' alta, scena dedicata caricabile.

var _errori := 0
var _ok := 0


func _ok_msg(msg: String) -> void:
	_ok += 1
	print("TORRES_OK ", msg)


func _fail(msg: String) -> void:
	_errori += 1
	print("TORRES_FAIL ", msg)


func _ready() -> void:
	await _esegui()


func _esegui() -> void:
	GameState.modo_visita = false
	GameState.zona_selezionata = "torres"
	GameState.current_area = "torres"
	var scn := load("res://worlds/torres/torres_demo.tscn") as PackedScene
	if scn == null:
		_fail("scena torres_demo non caricata")
		_concludi()
		return
	var mondo := scn.instantiate() as Node3D
	add_child(mondo)
	for i in range(4):
		await get_tree().process_frame
	if GameState.current_area == "torres":
		_ok_msg("current_area torres")
	else:
		_fail("current_area=" + GameState.current_area)
	var monte := mondo.get_node_or_null("MonteTorres") as Node3D
	if monte == null:
		_fail("MonteTorres mancante")
		_concludi()
		return
	_ok_msg("MonteTorres presente")
	var raggio := float(monte.get("raggio_mappa"))
	var altezza := float(monte.get("altezza_mappa"))
	if raggio > 78.0 and altezza > 64.0:
		_ok_msg("montagna piu' grande e piu' alta del Monte Pulchiana (R=%.1f, H=%.1f)" % [raggio, altezza])
	else:
		_fail("dimensioni non maggiori del Monte Pulchiana: R=%.1f H=%.1f" % [raggio, altezza])
	var centro_v = monte.get("centro_mappa")
	var centro: Vector2 = centro_v as Vector2
	var sts = monte.get("sentieri_xz")
	if sts != null and typeof(sts) == TYPE_ARRAY and (sts as Array).size() == 2:
		_ok_msg("2 sentieri presenti")
		var sentieri: Array = sts as Array
		var ok_lung := true
		var ok_sud := true
		for s_v in sentieri:
			var s: Array = s_v
			if s.size() < 100:
				ok_lung = false
			var p0: Vector2 = s[0]
			if p0.y <= centro.y + raggio * 0.5:
				ok_sud = false
		if ok_lung:
			_ok_msg("entrambi i sentieri hanno almeno 100 punti")
		else:
			_fail("sentieri troppo corti")
		if ok_sud:
			_ok_msg("entrambi i sentieri partono dal lato basso/sud")
		else:
			_fail("sentieri non partono dal lato sud")
	else:
		_fail("sentieri_xz non contiene 2 sentieri")
	var domus_specs_v = monte.get("domus_specs")
	if domus_specs_v != null and typeof(domus_specs_v) == TYPE_ARRAY:
		var domus_specs: Array = domus_specs_v as Array
		if domus_specs.size() == 4:
			_ok_msg("4 domus totali")
		else:
			_fail("domus totali: %d (attese 4)" % domus_specs.size())
		var per_sentiero := [0, 0]
		for d_v in domus_specs:
			var d: Dictionary = d_v
			var si: int = int(d.get("sentiero", -1))
			if si >= 0 and si < 2:
				per_sentiero[si] += 1
		if per_sentiero[0] == 2 and per_sentiero[1] == 2:
			_ok_msg("2 domus sul sentiero ovest e 2 sul sentiero est")
		else:
			_fail("domus per sentiero errate: %s" % str(per_sentiero))
	else:
		_fail("domus_specs mancante")
	for i in range(1, 5):
		if mondo.get_node_or_null("MonteTorres/DomusTorres%d" % i) != null:
			_ok_msg("DomusTorres%d presente" % i)
		else:
			_fail("DomusTorres%d mancante" % i)
	for nome_s in ["SentieroMonte_ovest", "SentieroMonte_est"]:
		if monte.get_node_or_null(nome_s) != null:
			_ok_msg(nome_s + " visibile")
		else:
			_fail(nome_s + " mancante")
	var nuraghe := monte.get_node_or_null("NuragheTorres") as Node3D
	if nuraghe == null:
		_fail("NuragheTorres mancante")
	else:
		_ok_msg("NuragheTorres presente")
		var d_c := Vector2(nuraghe.position.x, nuraghe.position.z).distance_to(centro)
		if d_c < 0.5 and absf(nuraghe.position.y - altezza) < 0.5:
			_ok_msg("nuraghe monotorre in cima alla sommita' piu' alta (y=%.1f)" % nuraghe.position.y)
		else:
			_fail("nuraghe non in vetta: pos=%s centro=%s H=%.1f" % [str(nuraghe.position), str(centro), altezza])
		var h_centro := float(monte.call("_altezza", centro.x, centro.y))
		if absf(h_centro - altezza) < 0.5:
			_ok_msg("spianata sommitale alla quota massima")
		else:
			_fail("quota sommitale incoerente: %.2f vs %.2f" % [h_centro, altezza])
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player != null:
		_ok_msg("player presente")
		if Vector2(player.position.x, player.position.z).distance_to(centro) > raggio:
			_ok_msg("player parte ai piedi della montagna")
		else:
			_fail("player dentro la montagna")
	else:
		_fail("player mancante")
	# Domus appoggiate/infossate nella parete: nessun angolo sollevato dal terreno
	if domus_specs_v != null and typeof(domus_specs_v) == TYPE_ARRAY:
		var domus_specs2: Array = domus_specs_v as Array
		var max_aria := -999.0
		var peggiore := ""
		for d_v in domus_specs2:
			var d: Dictionary = d_v
			var x := float(d["x"]); var y := float(d["y"]); var z := float(d["z"])
			var fr: Vector2 = d["front"]; var lat := Vector2(fr.y, -fr.x); var dim: Vector3 = d["dim"]
			for ix in [-1.0, 0.0, 1.0]:
				for iz in [-1.0, 0.0, 1.0]:
					var px := x + fr.x * float(iz) * dim.z * 0.5 + lat.x * float(ix) * dim.x * 0.5
					var pz := z + fr.y * float(iz) * dim.z * 0.5 + lat.y * float(ix) * dim.x * 0.5
					var aria := y - float(monte.call("_altezza_rete", px, pz))
					if aria > max_aria:
						max_aria = aria; peggiore = String(d["nome"])
		if max_aria <= 0.45:
			_ok_msg("tutte le domus appoggiate/infossate nella montagna (max fuori terra %.2f m)" % max_aria)
		else:
			_fail("domus sollevata dal terreno: %s max %.2f m" % [peggiore, max_aria])
	# Insediamento nord: Capanna del Capotribu, Santu Antine, 12 capanne (4 per tipo)
	if mondo.get_node_or_null("CapannaVisitabile") != null:
		_ok_msg("Capanna del Capotribu presente nella zona nord")
	else:
		_fail("Capanna del Capotribu mancante a nord")
	if mondo.get_node_or_null("NuragheSantuAntine") != null:
		_ok_msg("Nuraghe Santu Antine presente a nord")
	else:
		_fail("Nuraghe Santu Antine mancante a nord")
	var capanne_tot := 0
	var per_tipo := {"Capanna1": 0, "Capanna2": 0, "Riunioni": 0}
	for c in mondo.get_children():
		var cn := String(c.name)
		if cn.begins_with("CapannaTorres_"):
			capanne_tot += 1
			for k in per_tipo.keys():
				if cn.contains("_" + String(k) + "_"):
					per_tipo[k] = int(per_tipo[k]) + 1
	if capanne_tot == 12 and int(per_tipo["Capanna1"]) == 4 and int(per_tipo["Capanna2"]) == 4 and int(per_tipo["Riunioni"]) == 4:
		_ok_msg("12 capanne attorno all'insediamento: 4 per ciascuna delle 3 tipologie")
	else:
		_fail("capanne nord errate: totale=%d tipi=%s" % [capanne_tot, str(per_tipo)])
	# Fonti: 2 a metà dei sentieri + 3 nelle aree del territorio = 5
	var fonti_nomi: Array = []
	for c in mondo.get_children():
		if c is Node3D and String(c.name).begins_with("FonteNuragica_"):
			fonti_nomi.append(String(c.name))
			var fc := c as Node3D
			if fc.get_node_or_null("FonteInteragibile") == null:
				_fail("fonte senza parte interagibile: " + String(c.name))
	if fonti_nomi.size() == 5:
		_ok_msg("5 fonti nuragiche nel mondo di Torres")
	else:
		_fail("fonti trovate: %d (attese 5): %s" % [fonti_nomi.size(), str(fonti_nomi)])
	for nome_f in ["FonteNuragica_MonteSentieroOvest", "FonteNuragica_MonteSentieroEst", "FonteNuragica_Nord", "FonteNuragica_Est", "FonteNuragica_Ovest"]:
		if not fonti_nomi.has(nome_f):
			_fail("fonte mancante: " + nome_f)
	var fonti_s = monte.get("fonti_sentieri")
	if fonti_s != null and typeof(fonti_s) == TYPE_ARRAY and (fonti_s as Array).size() == 2:
		var fm: Array = fonti_s as Array
		var ok_quota := true
		for f_v in fm:
			var fd: Dictionary = f_v
			if float(fd["y"]) < 10.0 or float(fd["y"]) > altezza:
				ok_quota = false
		if ok_quota:
			_ok_msg("2 fonti a metà dei sentieri, sulla montagna")
		else:
			_fail("quota fonti sentieri errata")
	else:
		_fail("fonti_sentieri non contiene 2 elementi")
	# Velocità camminata sul sentiero come nel resto del gioco (~3 m/s)
	if player != null and sts != null and typeof(sts) == TYPE_ARRAY and (sts as Array).size() >= 1:
		var sent0: Array = (sts as Array)[0]
		var idxv := int(round(0.40 * float(sent0.size() - 1)))
		var pa: Vector2 = sent0[idxv]
		var pb: Vector2 = sent0[mini(idxv + 3, sent0.size() - 1)]
		var dv: Vector2 = (pb - pa).normalized()
		var yv := float(monte.call("_altezza_rete", pa.x, pa.y))
		player.global_position = Vector3(pa.x, yv + 0.5, pa.y)
		(player as CharacterBody3D).velocity = Vector3.ZERO
		var yawv := atan2(-dv.x, -dv.y)
		player.set("yaw", yawv)
		(player.get_node("CameraPivot") as Node3D).rotation.y = yawv
		for i in range(30):
			await get_tree().physics_frame
		var q0 := player.global_position
		Input.action_press("move_forward")
		for i in range(90):
			await get_tree().physics_frame
		Input.action_release("move_forward")
		var q1 := player.global_position
		var vel_h := Vector2(q1.x - q0.x, q1.z - q0.z).length() / 1.5
		if vel_h >= 2.3 and vel_h <= 3.6:
			_ok_msg("velocità camminata sul sentiero normale (%.2f m/s)" % vel_h)
		else:
			_fail("velocità camminata anomala sul sentiero: %.2f m/s" % vel_h)
	_concludi()


func _concludi() -> void:
	GameState.modo_visita = false
	if _errori == 0:
		print("TEST_TORRES_OK (%d controlli)" % _ok)
	else:
		print("TEST_TORRES_FAIL (%d errori, %d ok)" % [_errori, _ok])
	await get_tree().process_frame
	get_tree().quit(0 if _errori == 0 else 1)
