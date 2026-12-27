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
	_concludi()


func _concludi() -> void:
	GameState.modo_visita = false
	if _errori == 0:
		print("TEST_TORRES_OK (%d controlli)" % _ok)
	else:
		print("TEST_TORRES_FAIL (%d errori, %d ok)" % [_errori, _ok])
	await get_tree().process_frame
	get_tree().quit(0 if _errori == 0 else 1)
