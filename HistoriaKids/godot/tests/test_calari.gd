extends Node

## Test dell'area di Calari: Monte Calari (massiccio diverso dalle altre
## montagne) con UN sentiero fino in vetta, 2 domus visitabili, 2 fonti che
## ricaricano energia, Nuraghe 12 in cima e Pozzo di Santa Cristina; nel
## territorio le stesse strutture di Torres/Arborea (insediamento, Santu
## Antine, capanne, Nuraghe 2, case del pastore, fonti, vegetazione, erba,
## uccelli, orizzonte dedicato) e mappa del Giudicato.

var _errori := 0
var _ok := 0


func _ok_msg(msg: String) -> void:
	_ok += 1
	print("CALARI_OK ", msg)


func _fail(msg: String) -> void:
	_errori += 1
	print("CALARI_FAIL ", msg)


func _ready() -> void:
	await _esegui()


func _dentro_poligono(pt: Vector2, poly: Array) -> bool:
	var dentro := false
	var n := poly.size()
	var j := n - 1
	for i in range(n):
		var pi: Vector2 = poly[i] as Vector2
		var pj: Vector2 = poly[j] as Vector2
		if ((pi.y > pt.y) != (pj.y > pt.y)) and (pt.x < (pj.x - pi.x) * (pt.y - pi.y) / (pj.y - pi.y) + pi.x):
			dentro = not dentro
		j = i
	return dentro


func _esegui() -> void:
	GameState.new_game("luca")
	GameState.modo_visita = false
	GameState.zona_selezionata = "calari"
	GameState.current_area = "calari"
	var scn := load("res://worlds/calari/calari_demo.tscn") as PackedScene
	if scn == null:
		_fail("scena calari_demo non caricata")
		_concludi()
		return
	var mondo := scn.instantiate() as Node3D
	add_child(mondo)
	for i in range(6):
		await get_tree().process_frame
	if GameState.current_area == "calari":
		_ok_msg("current_area calari")
	else:
		_fail("current_area=" + GameState.current_area)
	var monte := mondo.get_node_or_null("MonteCalari") as Node3D
	if monte == null:
		_fail("MonteCalari mancante")
		_concludi()
		return
	_ok_msg("MonteCalari presente")
	var centro_v = monte.get("centro_mappa")
	if not (centro_v is Vector2):
		_fail("centro_mappa mancante")
		_concludi()
		return
	var centro: Vector2 = centro_v as Vector2
	var raggio := float(monte.get("raggio_mappa"))
	var altezza := float(monte.get("altezza_mappa"))
	if raggio > 100.0 and altezza > 64.0:
		_ok_msg("Monte Calari grande e alto (R mappa=%.1f, H=%.1f)" % [raggio, altezza])
	else:
		_fail("dimensioni Monte Calari insufficienti: R=%.1f H=%.1f" % [raggio, altezza])
	# Forma diversa da tutte le altre montagne: mesa con fianchi ripidi,
	# impronta allungata/lobata e speroni, non la cupola di Torres/Arborea.
	var fp := float(monte.get("forma_pendio"))
	var f_sud := float(monte.call("_fattore_forma", 0.0))
	var f_lobo := float(monte.call("_fattore_forma", 0.62))
	var f_est := float(monte.call("_fattore_forma", 1.57))
	if fp < 0.95 and absf(f_lobo - f_sud) > 0.03 and absf(f_est - f_lobo) > 0.05:
		_ok_msg("profilo a mesa (esponente %.2f) e impronta allungata/lobata diversa dalle cupole" % fp)
	else:
		_fail("forma del Monte Calari non abbastanza distinta: p=%.2f fattori %.2f/%.2f/%.2f" % [fp, f_sud, f_lobo, f_est])
	var c_mid := float(monte.call("_cupola", 0.5))
	if c_mid > 0.70:
		_ok_msg("fianchi ripidi e cima ampia (quota a meta' raggio %.2f)" % c_mid)
	else:
		_fail("profilo non a mesa: cupola(0.5)=%.2f" % c_mid)
	var h_centro := float(monte.call("_altezza", centro.x, centro.y))
	if absf(h_centro - altezza) < 0.5:
		_ok_msg("spianata sommitale alla quota massima (%.1f m)" % altezza)
	else:
		_fail("quota sommitale incoerente: %.2f vs %.2f" % [h_centro, altezza])
	# Un solo sentiero fino in cima
	var sts_v = monte.get("sentieri_xz")
	if sts_v == null or typeof(sts_v) != TYPE_ARRAY or (sts_v as Array).size() != 1:
		_fail("sentieri_xz non contiene esattamente 1 sentiero")
		_concludi()
		return
	var sentieri: Array = sts_v as Array
	var sent0: Array = sentieri[0] as Array
	_ok_msg("1 solo sentiero presente")
	if sent0.size() >= 100:
		_ok_msg("il sentiero ha almeno 100 punti (%d)" % sent0.size())
	else:
		_fail("sentiero troppo corto: %d punti" % sent0.size())
	var p0: Vector2 = sent0[0] as Vector2
	var p_last: Vector2 = sent0[sent0.size() - 1] as Vector2
	var r_atteso_base := float(monte.get("raggio")) * float(monte.call("_fattore_forma", 0.10)) * 0.985
	if absf(p0.distance_to(centro) - r_atteso_base) < 1.0:
		_ok_msg("il sentiero parte ai piedi del Monte Calari")
	else:
		_fail("partenza sentiero errata: dist=%.1f attesa=%.1f" % [p0.distance_to(centro), r_atteso_base])
	if p_last.distance_to(centro) <= 15.0:
		_ok_msg("il sentiero arriva sulla spianata in vetta (dist=%.1f m)" % p_last.distance_to(centro))
	else:
		_fail("il sentiero non arriva in vetta: dist=%.1f" % p_last.distance_to(centro))
	var ang_fine := 0.10 + TAU
	var h_cima := float(monte.call("_h_sentiero", 1.0, 13.5, ang_fine))
	if absf(h_cima - altezza) < 0.2:
		_ok_msg("quota del sentiero in vetta coerente con l'altezza")
	else:
		_fail("quota sentiero in vetta %.2f vs altezza %.2f" % [h_cima, altezza])
	if monte.get_node_or_null("SentieroMonte_sud") != null:
		_ok_msg("SentieroMonte_sud visibile")
	else:
		_fail("SentieroMonte_sud mancante")
	if monte.get_node_or_null("CartelloSud") != null:
		_ok_msg("cartello del sentiero presente")
	else:
		_fail("cartello del sentiero mancante")
	# 2 domus visitabili lungo il sentiero
	var domus_specs_v = monte.get("domus_specs")
	if domus_specs_v == null or typeof(domus_specs_v) != TYPE_ARRAY:
		_fail("domus_specs mancante")
	else:
		var domus_specs: Array = domus_specs_v as Array
		if domus_specs.size() == 2:
			_ok_msg("2 domus lungo il sentiero")
		else:
			_fail("domus totali %d (attese 2)" % domus_specs.size())
		var max_aria := -999.0
		var peggiore := ""
		var tipi_d: Array = []
		for d_v in domus_specs:
			var d: Dictionary = d_v as Dictionary
			tipi_d.append(String(d.get("tipo", "")))
			var x := float(d["x"])
			var y := float(d["y"])
			var z := float(d["z"])
			var fr: Vector2 = d["front"] as Vector2
			var lat := Vector2(fr.y, -fr.x)
			var dim: Vector3 = d["dim"] as Vector3
			for ix in [-1.0, 0.0, 1.0]:
				for iz in [-1.0, 0.0, 1.0]:
					var px := x + fr.x * float(iz) * dim.z * 0.5 + lat.x * float(ix) * dim.x * 0.5
					var pz := z + fr.y * float(iz) * dim.z * 0.5 + lat.y * float(ix) * dim.x * 0.5
					var aria := y - float(monte.call("_altezza_rete", px, pz))
					if aria > max_aria:
						max_aria = aria
						peggiore = String(d["nome"])
		if tipi_d.has("inizio") and tipi_d.has("fate"):
			_ok_msg("le 2 domus sono di tipo visitabile (inizio e fate)")
		else:
			_fail("tipi domus non visitabili: %s" % str(tipi_d))
		if max_aria <= 0.45:
			_ok_msg("domus appoggiate/infossate nella parete (max fuori terra %.2f m)" % max_aria)
		else:
			_fail("domus sollevata dal terreno: %s max %.2f m" % [peggiore, max_aria])
	for nome_d in ["DomusCalari1", "DomusCalari2"]:
		if monte.get_node_or_null(nome_d) != null:
			_ok_msg(nome_d + " presente")
		else:
			_fail(nome_d + " mancante")
		if monte.get_node_or_null(nome_d + "/DomusInterno") != null or monte.get_node_or_null(nome_d + "/DomusInternoInizio") != null:
			pass
	if monte.get_node_or_null("DomusInterno") != null and monte.get_node_or_null("DomusInternoInizio") != null:
		_ok_msg("interne visitabili presenti per entrambe le domus (DomusInterno e DomusInternoInizio)")
	else:
		_fail("interni visitabili delle 2 domus mancanti")
	# 2 fonti lungo il sentiero (sulla parete) + 3 nel territorio = 5
	var fonti_s = monte.get("fonti_sentieri")
	if fonti_s != null and typeof(fonti_s) == TYPE_ARRAY and (fonti_s as Array).size() == 2:
		var fm: Array = fonti_s as Array
		var ok_quota := true
		var ok_parete := true
		var ys: Array = []
		for f_v in fm:
			var fd: Dictionary = f_v as Dictionary
			ys.append(float(fd["y"]))
			if float(fd["y"]) < 8.0 or float(fd["y"]) > altezza:
				ok_quota = false
			if Vector2(float(fd["x"]), float(fd["z"])).distance_to(centro) > float(monte.get("raggio")) * 0.75:
				ok_parete = false
		if ok_quota and absf(float(ys[0]) - float(ys[1])) > 3.0:
			_ok_msg("2 fonti lungo il sentiero a quote diverse (%.1f m e %.1f m)" % [float(ys[0]), float(ys[1])])
		else:
			_fail("quote delle 2 fonti lungo il sentiero errate")
		if ok_parete:
			_ok_msg("le 2 fonti lungo il sentiero sono addossate alla parete")
		else:
			_fail("fonti del sentiero non sulla parete della montagna")
	else:
		_fail("fonti_sentieri non contiene 2 elementi")
	var fonti_nomi: Array = []
	for c in mondo.get_children():
		if c is Node3D and String(c.name).begins_with("FonteNuragica_"):
			fonti_nomi.append(String(c.name))
			if (c as Node3D).get_node_or_null("FonteInteragibile") == null:
				_fail("fonte senza parte interagibile: " + String(c.name))
	if fonti_nomi.size() == 5:
		_ok_msg("5 fonti nuragiche nel mondo di Calari (2 sul sentiero + 3 territorio)")
	else:
		_fail("fonti trovate: %d (attese 5): %s" % [fonti_nomi.size(), str(fonti_nomi)])
	for nome_f in ["FonteNuragica_CalariSentiero1", "FonteNuragica_CalariSentiero2", "FonteNuragica_Nord", "FonteNuragica_Ovest", "FonteNuragica_Sud"]:
		if not fonti_nomi.has(nome_f):
			_fail("fonte mancante: " + nome_f)
	if fonti_nomi.size() == 5:
		_ok_msg("nomi delle 5 fonti di Calari corretti")
	# Le fonti del sentiero ricaricano davvero l'energia (+30%)
	var f1 := mondo.get_node_or_null("FonteNuragica_CalariSentiero1/FonteInteragibile")
	var f2 := mondo.get_node_or_null("FonteNuragica_CalariSentiero2/FonteInteragibile")
	if f1 != null and f2 != null:
		Ui.imposta_energia(40.0)
		f1.call("interact")
		var e1 := float(Ui.call("energia_attuale"))
		Ui.imposta_energia(55.0)
		f2.call("interact")
		var e2 := float(Ui.call("energia_attuale"))
		Ui.call("reset_energia")
		if absf(e1 - 70.0) < 0.5 and absf(e2 - 85.0) < 0.5:
			_ok_msg("le 2 fonti del sentiero recuperano energia (+30%%)")
		else:
			_fail("ricarica energia delle fonti errata: %.1f / %.1f" % [e1, e2])
	else:
		_fail("parti interagibili delle 2 fonti del sentiero mancanti")
	# Nuraghe 12 in cima al Monte Calari
	var nuraghe := monte.get_node_or_null("Nuraghe12") as Node3D
	if nuraghe == null:
		_fail("Nuraghe12 in vetta mancante")
	else:
		_ok_msg("Nuraghe12 presente")
		var d_c := Vector2(nuraghe.position.x, nuraghe.position.z).distance_to(centro)
		if d_c < 0.5 and absf(nuraghe.position.y - altezza) < 0.5:
			_ok_msg("Nuraghe 12 in cima alla vetta (y=%.1f)" % nuraghe.position.y)
		else:
			_fail("Nuraghe12 non in vetta: pos=%s centro=%s H=%.1f" % [str(nuraghe.position), str(centro), altezza])
		var modello_n := nuraghe.get_node_or_null("Modello") as Node3D
		if modello_n != null and absf(modello_n.scale.x - 1.30) < 0.02 and nuraghe.get_node_or_null("CollisioneNuraghe12") != null:
			_ok_msg("Nuraghe 12 in scala 1.30 con collisione cilindrica")
		else:
			_fail("modello/collisione Nuraghe 12 in vetta errati")
		if absf(nuraghe.rotation.y - 0.10) < 0.03:
			_ok_msg("Nuraghe 12 rivolto verso il sentiero")
		else:
			_fail("orientamento Nuraghe 12 errato: %.2f" % nuraghe.rotation.y)
	if mondo.get_node_or_null("Nuraghe12") == null:
		_ok_msg("nessun Nuraghe 12 duplicato nel territorio")
	else:
		_fail("Nuraghe12 duplicato nel territorio")
	# Pozzo di Santa Cristina con interno visitabile
	var pozzo := mondo.get_node_or_null("PozzoSantaCristina") as Node3D
	if pozzo == null:
		_fail("PozzoSantaCristina mancante")
	else:
		var ok_p := pozzo.get_node_or_null("Modello") != null and pozzo.get_node_or_null("PozzoInterno") != null and pozzo.get_node_or_null("CollisioneTorreBase") != null
		if ok_p:
			_ok_msg("Pozzo di Santa Cristina presente con modello, interno visitabile e collisione")
		else:
			_fail("Pozzo di Santa Cristina incompleto")
		if _dentro_poligono(Vector2(pozzo.position.x, pozzo.position.z), monde_poly()) and Vector2(pozzo.position.x, pozzo.position.z).distance_to(centro) > raggio:
			_ok_msg("Pozzo di Santa Cristina nel territorio di Calari, fuori dal massiccio")
		else:
			_fail("Pozzo di Santa Cristina fuori posto: %s" % str(pozzo.position))
	# Insediamento nord: Capanna del Capotribu, Santu Antine, 28 capanne sparse
	if mondo.get_node_or_null("CapannaVisitabile") != null:
		_ok_msg("Capanna del Capotribu presente")
	else:
		_fail("Capanna del Capotribu mancante")
	if mondo.get_node_or_null("NuragheSantuAntine") != null:
		_ok_msg("Nuraghe Santu Antine presente")
	else:
		_fail("Nuraghe Santu Antine mancante")
	var capanne_tot := 0
	var capanne_sa := 0
	var capanne_n2 := 0
	var capanne_n12 := 0
	var tipi_n2: Dictionary = {}
	var tipi_n12: Dictionary = {}
	var per_tipo := {"Capanna1": 0, "Capanna2": 0, "Riunioni": 0}
	for c in mondo.get_children():
		var cn := String(c.name)
		if cn.begins_with("CapannaCalari_"):
			capanne_tot += 1
			if cn.contains("_SantuAntine_"):
				capanne_sa += 1
			if cn.contains("_Nuraghe2_"):
				capanne_n2 += 1
			if cn.contains("_Nuraghe12_"):
				capanne_n12 += 1
			for k in per_tipo.keys():
				if cn.contains("_" + String(k) + "_"):
					per_tipo[k] = int(per_tipo[k]) + 1
					if cn.contains("_Nuraghe2_"):
						tipi_n2[k] = true
					if cn.contains("_Nuraghe12_"):
						tipi_n12[k] = true
	if capanne_tot == 28 and int(per_tipo["Capanna1"]) == 10 and int(per_tipo["Capanna2"]) == 10 and int(per_tipo["Riunioni"]) == 8:
		_ok_msg("28 capanne nel territorio di Calari: 10 Capanna1, 10 Capanna2, 8 Riunioni")
	else:
		_fail("capanne Calari errate: totale=%d tipi=%s" % [capanne_tot, str(per_tipo)])
	if capanne_sa == 6:
		_ok_msg("6 capanne vicino all'ingresso di Santu Antine")
	else:
		_fail("capanne vicino a Santu Antine: %d (attese 6)" % capanne_sa)
	if capanne_n2 == 5 and tipi_n2.size() == 3:
		_ok_msg("5 capanne di tipologie miste vicino a Nuraghe 2")
	else:
		_fail("capanne Nuraghe 2 errate: %d (tipi %d)" % [capanne_n2, tipi_n2.size()])
	if capanne_n12 == 5 and tipi_n12.size() == 3:
		_ok_msg("5 capanne di tipologie miste nel borgo ai piedi del Nuraghe 12")
	else:
		_fail("capanne borgo Nuraghe 12 errate: %d (tipi %d)" % [capanne_n12, tipi_n12.size()])
	var n2 := mondo.get_node_or_null("Nuraghe2") as Node3D
	if n2 != null and n2.position.x > 300.0 and n2.position.z > 300.0:
		_ok_msg("Nuraghe 2 presente nel settore est di Calari")
	else:
		_fail("Nuraghe 2 mancante o fuori posizione")
	# Orizzonte dedicato di Calari
	var oriz := mondo.get_node_or_null("AmbienteEsteso")
	var n_mont := 0
	var forme: Dictionary = {}
	var solo_calari := true
	if oriz != null:
		for c in oriz.get_children():
			if c is MeshInstance3D:
				var mm := (c as MeshInstance3D).material_override as ShaderMaterial
				if mm != null and mm.shader != null:
					var sp := String(mm.shader.resource_path)
					if sp.contains("montagna_sfondo_torres") or sp.contains("montagna_sfondo_arborea"):
						solo_calari = false
					if sp.contains("montagna_sfondo_calari"):
						n_mont += 1
						var fk := "%.2f_%.2f_%.2f" % [float(mm.get_shader_parameter("profilo_picchi")), float(mm.get_shader_parameter("profilo_asimmetria")), float(mm.get_shader_parameter("profilo_frattura"))]
						forme[fk] = true
	if n_mont >= 24 and forme.size() >= 12 and solo_calari:
		_ok_msg("orizzonte montuoso Calari: %d montagne con %d sagome diverse e shader dedicato" % [n_mont, forme.size()])
	else:
		_fail("orizzonte Calari insufficiente: montagne=%d sagome=%d shader_proprio=%s" % [n_mont, forme.size(), str(solo_calari)])
	# Case del pastore
	var casa_m := mondo.get_node_or_null("CasaPastore")
	if casa_m != null:
		var ok_cm := casa_m.get_node_or_null("CasaPastoreInterno") != null and casa_m.get_node_or_null("VitaCasaPastore") != null
		var pecore_cm := 0
		for c in mondo.get_children():
			if String(c.name).begins_with("PecoraCasaPastore_"):
				pecore_cm += 1
		var cibi_ok := casa_m.find_child("CiboTavolo_Pagnotta", true, false) != null and casa_m.find_child("CiboTavolo_Formaggio", true, false) != null and casa_m.find_child("CiboTavolo_Banchetto", true, false) != null and casa_m.find_child("CiboTavolo_Borraccia", true, false) != null
		if ok_cm and pecore_cm == 5 and cibi_ok:
			_ok_msg("Casa del pastore ovest (variante Calari): interno, personaggi, 5 pecore e cibi raccoglibili")
		else:
			_fail("casa pastore ovest incompleta: ok=%s pecore=%d cibi=%s" % [str(ok_cm), pecore_cm, cibi_ok])
	else:
		_fail("CasaPastore mancante")
	var casa_r := mondo.get_node_or_null("CasaPastoreRecinto")
	if casa_r != null:
		var ok_cr := casa_r.get_node_or_null("CasaPastoreInternoFiume") != null and casa_r.get_node_or_null("RecintoPecoreFiume") != null
		var dentro := 0
		var fuori := 0
		for c in casa_r.get_children():
			if String(c.name).begins_with("PecoraFiume_Dentro"):
				dentro += 1
			elif String(c.name).begins_with("PecoraFiume_Fuori"):
				fuori += 1
		var cibi_r := casa_r.find_child("CiboTavolo_Pagnotta", true, false) != null
		if ok_cr and dentro == 8 and fuori == 5 and cibi_r:
			_ok_msg("Casa del pastore con recinto (est): interno, 8 pecore dentro, 5 fuori e oggetti")
		else:
			_fail("casa pastore con recinto incompleta: ok=%s dentro=%d fuori=%d cibi=%s" % [str(ok_cr), dentro, fuori, cibi_r])
	else:
		_fail("CasaPastoreRecinto mancante")
	# Vegetazione, erba, uccelli
	var n_alberi := 0
	var n_sotto := 0
	for c in mondo.get_children():
		var nn := String(c.name)
		if nn.begins_with("Albero"):
			n_alberi += 1
		elif nn.begins_with("Sottobosco"):
			n_sotto += 1
	if n_alberi >= 100 and n_sotto >= 200:
		_ok_msg("alberi e vegetazione di vario tipo nel territorio (%d alberi, %d sottobosco)" % [n_alberi, n_sotto])
	else:
		_fail("vegetazione territorio insufficiente: alberi=%d sottobosco=%d" % [n_alberi, n_sotto])
	var erba_ok := 0
	var erba_ok_istanze := 0
	for nome_e in ["ErbaBassaTerritorio", "ErbaAltaTerritorio", "ErbaDorataTerritorio", "ErbaSeccaTerritorio"]:
		var nn_erba := mondo.get_node_or_null(nome_e)
		if nn_erba is MultiMeshInstance3D:
			erba_ok += 1
			var mmi := nn_erba as MultiMeshInstance3D
			if mmi.multimesh != null and mmi.multimesh.instance_count > 0:
				erba_ok_istanze += 1
	if erba_ok == 4 and erba_ok_istanze == 4:
		_ok_msg("erba di 4 tipi diversi nel territorio, con istanze presenti")
	else:
		_fail("tipi di erba territorio presenti: %d (istanze %d, attesi 4)" % [erba_ok, erba_ok_istanze])
	var ciclo := mondo.get_node_or_null("CicloGiornoNotte")
	var uccelli: Node = null
	if ciclo != null:
		uccelli = ciclo.get_node_or_null("Uccelli")
	if uccelli != null:
		var c_u = uccelli.get("centro")
		if c_u is Vector3 and absf((c_u as Vector3).x - 190.0) < 1.0:
			_ok_msg("uccelli e aquile in cielo centrati su Calari")
		else:
			_fail("uccelli presenti ma centro errato: " + str(c_u))
	else:
		_fail("Uccelli mancanti in cielo a Calari")
	# Player: parte a sud, fuori dal massiccio, e guarda la montagna
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player != null:
		_ok_msg("player presente")
		var pp := Vector2(player.position.x, player.position.z)
		if pp.distance_to(centro) > raggio + 5.0 and pp.y > centro.y:
			_ok_msg("player parte ai piedi sud del Monte Calari, fuori dal massiccio")
		else:
			_fail("player troppo vicino/dentro il Monte Calari")
		if absf(float(player.get("yaw"))) < 0.01:
			_ok_msg("player guarda verso il Monte Calari e il sentiero")
		else:
			_fail("orientamento iniziale player errato")
	else:
		_fail("player mancante")
	# Mappa del Giudicato di Calari
	var script_mappa := load("res://ui/mappa_gioco.gd") as Script
	if script_mappa == null:
		_fail("script mappa_gioco non caricato")
	else:
		var mappa := script_mappa.new() as Control
		mappa.visible = false
		mappa.size = Vector2(960.0, 680.0)
		add_child(mappa)
		mappa.call("apri", mondo)
		await get_tree().process_frame
		if String(mappa.call("nome_zona_attiva")) == "Calari" and String(mappa.get("_zona_mappa")) == "calari":
			_ok_msg("mappa: mostra solo il Giudicato di Calari, con titolo dinamico")
		else:
			_fail("mappa: zona attiva errata '%s' / '%s'" % [String(mappa.call("nome_zona_attiva")), String(mappa.get("_zona_mappa"))])
		var gruppi = mappa.get("_sentieri_monti")
		if gruppi != null and typeof(gruppi) == TYPE_ARRAY and (gruppi as Array).size() == 1:
			var gr0: Dictionary = (gruppi as Array)[0] as Dictionary
			var sents_m: Array = gr0["sentieri"] as Array
			var nomi_m: Array = gr0["nomi"] as Array
			if sents_m.size() == 1 and nomi_m.size() == 1 and String(nomi_m[0]) == "Sentiero del Calari":
				_ok_msg("mappa: sentiero del Calari disegnato sul Giudicato")
			else:
				_fail("mappa: dati sentiero Calari errati")
		else:
			_fail("mappa: gruppo sentiero Calari mancante")
		var conta_m := {"nuraghe": 0, "domus": 0, "fonte": 0, "capanna": 0, "casa_pastore": 0, "pozzo": 0}
		var labels_m: Array = []
		for mv in (mappa.get("_markers") as Array):
			var md: Dictionary = mv as Dictionary
			var tp := String(md.get("tipo", ""))
			if conta_m.has(tp):
				conta_m[tp] = int(conta_m[tp]) + 1
			labels_m.append(String(md.get("label", "")))
		if int(conta_m["nuraghe"]) == 3 and int(conta_m["domus"]) == 2 and int(conta_m["fonte"]) == 5 and int(conta_m["capanna"]) == 29 and int(conta_m["casa_pastore"]) == 2 and int(conta_m["pozzo"]) == 1:
			_ok_msg("mappa: marker di Calari corretti (3 nuraghi, 2 domus, 5 fonti, 29 capanne, 2 case, 1 pozzo)")
		else:
			_fail("mappa: marker di Calari errati: %s" % str(conta_m))
		for lab_att in ["Nuraghe 12", "Nuraghe 2", "Santu Antine", "Domus 1", "Domus 2", "Pozzo di Santa Cristina", "Capanna del Capotribu", "Casa del pastore (monte)", "Casa del pastore (recinto)"]:
			if not labels_m.has(lab_att):
				_fail("mappa: etichetta mancante " + lab_att)
		mappa.queue_free()
	# Velocita' camminata sul sentiero del Monte Calari
	if player != null:
		var idxv := int(round(0.45 * float(sent0.size() - 1)))
		var pa: Vector2 = sent0[idxv] as Vector2
		var pb: Vector2 = sent0[mini(idxv + 3, sent0.size() - 1)] as Vector2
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
			_ok_msg("velocita' camminata sul sentiero normale (%.2f m/s)" % vel_h)
		else:
			_fail("velocita' camminata anomala sul sentiero: %.2f m/s" % vel_h)
	_concludi()


func monde_poly() -> Array:
	return [
		Vector2(-25, 216), Vector2(120, 220), Vector2(332, 214), Vector2(410, 290),
		Vector2(420, 390), Vector2(310, 500), Vector2(120, 540), Vector2(-30, 500),
		Vector2(-200, 490), Vector2(-60, 360),
	]


func _concludi() -> void:
	GameState.modo_visita = false
	if _errori == 0:
		print("TEST_CALARI_OK (%d controlli)" % _ok)
	else:
		print("TEST_CALARI_FAIL (%d errori, %d ok)" % [_errori, _ok])
	await get_tree().process_frame
	get_tree().quit(0 if _errori == 0 else 1)
