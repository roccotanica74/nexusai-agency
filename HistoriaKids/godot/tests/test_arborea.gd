extends Node

## Test dell'area di Arborea: due grandi montagne ai lati opposti (Ovest ed Est),
## ciascuna con 2 sentieri fino in vetta, 4 domus (2 per sentiero) e un nuraghe
## monotorre in cima; poi insediamento, nuraghi 12 e 2, case del pastore, fonti,
## vegetazione, erba, uccelli, orizzonte dedicato e mappa del Giudicato.

var _errori := 0
var _ok := 0


func _ok_msg(msg: String) -> void:
	_ok += 1
	print("ARBOREA_OK ", msg)


func _fail(msg: String) -> void:
	_errori += 1
	print("ARBOREA_FAIL ", msg)


func _ready() -> void:
	await _esegui()


func _verifica_monte(monte: Node3D, nome: String, domus_attese: Array) -> void:
	var raggio := float(monte.get("raggio_mappa"))
	var altezza := float(monte.get("altezza_mappa"))
	var centro_v = monte.get("centro_mappa")
	if not (centro_v is Vector2):
		_fail(nome + ": centro_mappa mancante")
		return
	var centro: Vector2 = centro_v as Vector2
	if raggio > 64.0 and altezza > 64.0:
		_ok_msg("%s grande e alta (R=%.1f, H=%.1f)" % [nome, raggio, altezza])
	else:
		_fail("%s dimensioni insufficienti: R=%.1f H=%.1f" % [nome, raggio, altezza])
	var sts = monte.get("sentieri_xz")
	if sts == null or typeof(sts) != TYPE_ARRAY or (sts as Array).size() != 2:
		_fail(nome + ": sentieri_xz non contiene 2 sentieri")
		return
	var sentieri: Array = sts as Array
	var ok_lung := true
	var ok_cima := true
	for s_v in sentieri:
		var s: Array = s_v as Array
		if s.size() < 100:
			ok_lung = false
		var p0: Vector2 = s[0]
		var p_last: Vector2 = s[s.size() - 1]
		if absf(p0.distance_to(centro) - raggio * 0.985) > 0.6:
			ok_cima = false
		if p_last.distance_to(centro) > 12.5:
			ok_cima = false
	if ok_lung:
		_ok_msg(nome + ": 2 sentieri con almeno 100 punti")
	else:
		_fail(nome + ": sentieri troppo corti")
	if ok_cima:
		_ok_msg(nome + ": entrambi i sentieri partono ai piedi e arrivano in vetta")
	else:
		_fail(nome + ": i sentieri non collegano base e vetta")
	var h_cima := float(monte.call("_h_sentiero", 1.0, 11.0))
	if absf(h_cima - altezza) < 0.2:
		_ok_msg(nome + ": quota del sentiero in vetta coerente con l'altezza")
	else:
		_fail(nome + ": quota sentiero in vetta %.2f vs altezza %.2f" % [h_cima, altezza])
	var domus_specs_v = monte.get("domus_specs")
	if domus_specs_v == null or typeof(domus_specs_v) != TYPE_ARRAY:
		_fail(nome + ": domus_specs mancante")
		return
	var domus_specs: Array = domus_specs_v as Array
	if domus_specs.size() == 4:
		_ok_msg(nome + ": 4 domus totali")
	else:
		_fail(nome + ": domus totali %d (attese 4)" % domus_specs.size())
	var per_sentiero := [0, 0]
	var max_aria := -999.0
	var peggiore := ""
	for d_v in domus_specs:
		var d: Dictionary = d_v as Dictionary
		var si: int = int(d.get("sentiero", -1))
		if si >= 0 and si < 2:
			per_sentiero[si] += 1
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
	if per_sentiero[0] == 2 and per_sentiero[1] == 2:
		_ok_msg(nome + ": 2 domus per ciascuno dei 2 sentieri")
	else:
		_fail(nome + ": domus per sentiero errate: %s" % str(per_sentiero))
	if max_aria <= 0.45:
		_ok_msg(nome + ": domus appoggiate/infossate nella parete (max fuori terra %.2f m)" % max_aria)
	else:
		_fail(nome + ": domus sollevata dal terreno: %s max %.2f m" % [peggiore, max_aria])
	var ok_nomi := true
	for nome_d in domus_attese:
		if monte.get_node_or_null(String(nome_d)) == null:
			ok_nomi = false
			_fail(nome + ": nodo domus mancante " + String(nome_d))
	if ok_nomi:
		_ok_msg(nome + ": le 4 domus sono presenti come nodi della montagna")
	var h_centro := float(monte.call("_altezza", centro.x, centro.y))
	if absf(h_centro - altezza) < 0.5:
		_ok_msg(nome + ": spianata sommitale alla quota massima")
	else:
		_fail(nome + ": quota sommitale incoerente %.2f vs %.2f" % [h_centro, altezza])
	var fonti_s = monte.get("fonti_sentieri")
	if fonti_s != null and typeof(fonti_s) == TYPE_ARRAY and (fonti_s as Array).size() == 2:
		var fm: Array = fonti_s as Array
		var ok_quota := true
		var ok_parete := true
		for f_v in fm:
			var fd: Dictionary = f_v as Dictionary
			if float(fd["y"]) < 8.0 or float(fd["y"]) > altezza:
				ok_quota = false
			if Vector2(float(fd["x"]), float(fd["z"])).distance_to(centro) > raggio * 0.62:
				ok_parete = false
		if ok_quota:
			_ok_msg(nome + ": 2 fonti a meta' dei sentieri, sulla montagna")
		else:
			_fail(nome + ": quota fonti sentieri errata")
		if ok_parete:
			_ok_msg(nome + ": fonti dei sentieri addossate alla parete")
		else:
			_fail(nome + ": fonti non sulla parete della montagna")
	else:
		_fail(nome + ": fonti_sentieri non contiene 2 elementi")


func _prova_velocita(monte: Node3D, player: Node3D, nome: String) -> void:
	var sts = monte.get("sentieri_xz")
	if player == null or sts == null or typeof(sts) != TYPE_ARRAY or (sts as Array).size() < 1:
		_fail(nome + ": dati per prova velocita' mancanti")
		return
	var sent0: Array = (sts as Array)[0] as Array
	var idxv := int(round(0.40 * float(sent0.size() - 1)))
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
		_ok_msg(nome + ": velocita' camminata sul sentiero normale (%.2f m/s)" % vel_h)
	else:
		_fail(nome + ": velocita' camminata anomala sul sentiero: %.2f m/s" % vel_h)


func _esegui() -> void:
	GameState.new_game("luca")
	GameState.modo_visita = false
	GameState.zona_selezionata = "arborea"
	GameState.current_area = "arborea"
	var scn := load("res://worlds/arborea/arborea_demo.tscn") as PackedScene
	if scn == null:
		_fail("scena arborea_demo non caricata")
		_concludi()
		return
	var mondo := scn.instantiate() as Node3D
	add_child(mondo)
	for i in range(6):
		await get_tree().process_frame
	if GameState.current_area == "arborea":
		_ok_msg("current_area arborea")
	else:
		_fail("current_area=" + GameState.current_area)
	var m_o := mondo.get_node_or_null("MonteArboreaOvest") as Node3D
	var m_e := mondo.get_node_or_null("MonteArboreaEst") as Node3D
	if m_o == null or m_e == null:
		_fail("una delle due montagne di Arborea manca")
		_concludi()
		return
	_ok_msg("MonteArboreaOvest e MonteArboreaEst presenti")
	var co: Vector2 = m_o.get("centro_mappa") as Vector2
	var ce: Vector2 = m_e.get("centro_mappa") as Vector2
	var ro := float(m_o.get("raggio_mappa"))
	var re := float(m_e.get("raggio_mappa"))
	var ho := float(m_o.get("altezza_mappa"))
	var he := float(m_e.get("altezza_mappa"))
	if co.x < -380.0 and ce.x > -220.0:
		_ok_msg("le due montagne sono ai lati opposti (Ovest x=%.0f, Est x=%.0f)" % [co.x, ce.x])
	else:
		_fail("montagne non ai lati opposti: O=%s E=%s" % [str(co), str(ce)])
	if co.distance_to(ce) > ro + re + 80.0:
		_ok_msg("le due montagne sono separate (distanza %.0f m)" % co.distance_to(ce))
	else:
		_fail("montagne troppo vicine/sovrapposte")
	if absf(ro - re) > 4.0 and absf(ho - he) > 4.0:
		_ok_msg("le due montagne hanno forme e dimensioni diverse (R %.0f/%.0f, H %.0f/%.0f)" % [ro, re, ho, he])
	else:
		_fail("le due montagne sono identiche")
	if absf(ro - 104.0) > 4.0 and absf(ho - 96.0) > 4.0 and absf(re - 104.0) > 4.0 and absf(he - 96.0) > 4.0:
		_ok_msg("montagne diverse dalla montagna di Torres (R=104, H=96)")
	else:
		_fail("montagne troppo simili a Torres")
	var fo := float(m_o.get("forma_pendio"))
	var fe := float(m_e.get("forma_pendio"))
	if absf(fo - fe) > 0.03 and absf(fo - 1.22) > 0.01:
		_ok_msg("profilo della cupola distinto tra le due montagne e da Torres")
	else:
		_fail("profili cupola non distinti: %.2f / %.2f" % [fo, fe])
	_verifica_monte(m_o, "Monte Ovest", ["DomusArboreaOvest1", "DomusArboreaOvest2", "DomusArboreaOvest3", "DomusArboreaOvest4"])
	_verifica_monte(m_e, "Monte Est", ["DomusArboreaEst1", "DomusArboreaEst2", "DomusArboreaEst3", "DomusArboreaEst4"])
	for coppia in [["Monte Ovest", m_o, co, ho, PI * 0.5, 1.0], ["Monte Est", m_e, ce, he, -PI * 0.5, -1.0]]:
		var nm := String(coppia[0])
		var monte := coppia[1] as Node3D
		var cen := coppia[2] as Vector2
		var alt := float(coppia[3])
		var yaw_att := float(coppia[4])
		var dir_att := float(coppia[5])
		var nome_nur := "NuragheArboreaOvest" if dir_att > 0.0 else "NuragheArboreaEst"
		var nuraghe := monte.get_node_or_null(nome_nur) as Node3D
		if nuraghe == null:
			_fail(nm + ": nuraghe monotorre in vetta mancante")
			continue
		_ok_msg(nm + ": " + nome_nur + " presente")
		var d_c := Vector2(nuraghe.position.x, nuraghe.position.z).distance_to(cen)
		if d_c < 0.5 and absf(nuraghe.position.y - alt) < 0.5:
			_ok_msg(nm + ": nuraghe monotorre in cima alla vetta (y=%.1f)" % nuraghe.position.y)
		else:
			_fail(nm + ": nuraghe non in vetta: pos=%s" % str(nuraghe.position))
		if absf(nuraghe.rotation.y - yaw_att) < 0.05 and nuraghe.global_transform.basis.z.x * dir_att > 0.9:
			_ok_msg(nm + ": ingresso del nuraghe rivolto verso i propri sentieri")
		else:
			_fail(nm + ": ingresso nuraghe non rivolto verso i sentieri (rot=%.2f)" % nuraghe.rotation.y)
		for sfx in ["SentieroMonte_est_sud", "SentieroMonte_est_nord", "SentieroMonte_ovest_sud", "SentieroMonte_ovest_nord"]:
			if sfx.contains("ovest") and dir_att > 0.0:
				continue
			if sfx.contains("est") and dir_att < 0.0:
				continue
			if monte.get_node_or_null(sfx) != null:
				_ok_msg(nm + ": " + sfx + " visibile")
			else:
				_fail(nm + ": " + sfx + " mancante")
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player != null:
		_ok_msg("player presente")
		var pp := Vector2(player.position.x, player.position.z)
		if pp.distance_to(co) > ro + 5.0 and pp.distance_to(ce) > re + 5.0:
			_ok_msg("player parte ai piedi delle due montagne, con entrambe in vista")
		else:
			_fail("player troppo vicino/dentro una montagna")
		if pp.y > maxf(co.y, ce.y) and absf(float(player.get("yaw"))) < 0.01:
			_ok_msg("player parte a sud e guarda verso le due montagne")
		else:
			_fail("posizione/orientamento iniziale non corretto")
	else:
		_fail("player mancante")
	# Insediamento nord: Capanna del Capotribu, Santu Antine, 12 capanne + 6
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
	var capanne_n12 := 0
	var capanne_n2 := 0
	var tipi_n12: Dictionary = {}
	var tipi_n2: Dictionary = {}
	var per_tipo := {"Capanna1": 0, "Capanna2": 0, "Riunioni": 0}
	for c in mondo.get_children():
		var cn := String(c.name)
		if cn.begins_with("CapannaArborea_"):
			capanne_tot += 1
			if cn.contains("_SantuAntine_"):
				capanne_sa += 1
			if cn.contains("_Nuraghe12_"):
				capanne_n12 += 1
			if cn.contains("_Nuraghe2_"):
				capanne_n2 += 1
			for k in per_tipo.keys():
				if cn.contains("_" + String(k) + "_"):
					per_tipo[k] = int(per_tipo[k]) + 1
					if cn.contains("_Nuraghe12_"):
						tipi_n12[k] = true
					if cn.contains("_Nuraghe2_"):
						tipi_n2[k] = true
	if capanne_tot == 28 and int(per_tipo["Capanna1"]) == 10 and int(per_tipo["Capanna2"]) == 10 and int(per_tipo["Riunioni"]) == 8:
		_ok_msg("28 capanne nel territorio di Arborea: 10 Capanna1, 10 Capanna2, 8 Riunioni")
	else:
		_fail("capanne Arborea errate: totale=%d tipi=%s" % [capanne_tot, str(per_tipo)])
	if capanne_sa == 6:
		_ok_msg("6 capanne vicino all'ingresso di Santu Antine")
	else:
		_fail("capanne vicino a Santu Antine: %d (attese 6)" % capanne_sa)
	var n12 := mondo.get_node_or_null("Nuraghe12") as Node3D
	var n2 := mondo.get_node_or_null("Nuraghe2") as Node3D
	if n12 != null and n2 != null and n12.position.z > maxf(co.y, ce.y) and n2.position.z < minf(co.y, ce.y):
		_ok_msg("Nuraghe 12 a sud e Nuraghe 2 a nord (disposizione diversa da Torres)")
	else:
		_fail("nuraghi 12/2 mancanti o fuori posizione")
	if capanne_n12 == 5 and capanne_n2 == 5 and tipi_n12.size() == 3 and tipi_n2.size() == 3:
		_ok_msg("5 capanne di tipologie miste vicino a Nuraghe 12 e 5 vicino a Nuraghe 2")
	else:
		_fail("capanne nuraghi errate: N12=%d (tipi %d), N2=%d (tipi %d)" % [capanne_n12, tipi_n12.size(), capanne_n2, tipi_n2.size()])
	# Orizzonte: shader e profili propri di Arborea (diversi da Torres)
	var oriz := mondo.get_node_or_null("AmbienteEsteso")
	var n_mont := 0
	var forme: Dictionary = {}
	var solo_arborea := true
	if oriz != null:
		for c in oriz.get_children():
			if c is MeshInstance3D:
				var mm := (c as MeshInstance3D).material_override as ShaderMaterial
				if mm != null and mm.shader != null:
					var sp := String(mm.shader.resource_path)
					if sp.contains("montagna_sfondo_torres"):
						solo_arborea = false
					if sp.contains("montagna_sfondo_arborea"):
						n_mont += 1
						var fk := "%.2f_%.2f_%.2f" % [float(mm.get_shader_parameter("profilo_picchi")), float(mm.get_shader_parameter("profilo_asimmetria")), float(mm.get_shader_parameter("profilo_frattura"))]
						forme[fk] = true
	if n_mont >= 24 and forme.size() >= 12 and solo_arborea:
		_ok_msg("orizzonte montuoso Arborea: %d montagne con %d sagome diverse e shader dedicato" % [n_mont, forme.size()])
	else:
		_fail("orizzonte Arborea insufficiente: montagne=%d sagome=%d shader_proprio=%s" % [n_mont, forme.size(), str(solo_arborea)])
	# Case del pastore: Monte Pulchiana (ovest) e recinto (est, ruotata)
	var casa_m := mondo.get_node_or_null("CasaPastore")
	if casa_m != null:
		var ok_cm := casa_m.get_node_or_null("CasaPastoreInterno") != null and casa_m.get_node_or_null("VitaCasaPastore") != null
		var pecore_cm := 0
		for c in mondo.get_children():
			if String(c.name).begins_with("PecoraCasaPastore_"):
				pecore_cm += 1
		var cibi_ok := casa_m.find_child("CiboTavolo_Pagnotta", true, false) != null and casa_m.find_child("CiboTavolo_Formaggio", true, false) != null and casa_m.find_child("CiboTavolo_Banchetto", true, false) != null and casa_m.find_child("CiboTavolo_Borraccia", true, false) != null
		if ok_cm and pecore_cm == 5 and cibi_ok:
			_ok_msg("Casa del pastore ovest (variante Arborea): interno, personaggi, 5 pecore e cibi raccoglibili")
		else:
			_fail("casa pastore ovest incompleta: ok=%s pecore=%d cibi=%s" % [str(ok_cm), pecore_cm, cibi_ok])
	else:
		_fail("CasaPastore (stile Monte Pulchiana) mancante")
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
		if ok_cr and dentro == 8 and fuori == 5 and cibi_r and absf((casa_r as Node3D).rotation.y) > 0.2:
			_ok_msg("Casa del pastore con recinto (est, ruotata): interno, 8 pecore dentro, 5 fuori e oggetti")
		else:
			_fail("casa pastore con recinto incompleta: ok=%s dentro=%d fuori=%d cibi=%s" % [str(ok_cr), dentro, fuori, cibi_r])
	else:
		_fail("CasaPastoreRecinto mancante")
	# Alberi, sottobosco ed erba di vario tipo nel territorio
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
	# Uccelli e aquile centrati su Arborea
	var ciclo := mondo.get_node_or_null("CicloGiornoNotte")
	var uccelli: Node = null
	if ciclo != null:
		uccelli = ciclo.get_node_or_null("Uccelli")
	if uccelli != null:
		var c_u = uccelli.get("centro")
		if c_u is Vector3 and absf((c_u as Vector3).x - (-280.0)) < 1.0:
			_ok_msg("uccelli e aquile in cielo centrati sull'area di Arborea")
		else:
			_fail("uccelli presenti ma centro errato: " + str(c_u))
	else:
		_fail("Uccelli mancanti in cielo ad Arborea")
	# Fonti: 2 per montagna (4) + 3 nel territorio = 7
	var fonti_nomi: Array = []
	for c in mondo.get_children():
		if c is Node3D and String(c.name).begins_with("FonteNuragica_"):
			fonti_nomi.append(String(c.name))
			if (c as Node3D).get_node_or_null("FonteInteragibile") == null:
				_fail("fonte senza parte interagibile: " + String(c.name))
	if fonti_nomi.size() == 7:
		_ok_msg("7 fonti nuragiche nel mondo di Arborea (4 sui sentieri + 3 territorio)")
	else:
		_fail("fonti trovate: %d (attese 7): %s" % [fonti_nomi.size(), str(fonti_nomi)])
	for nome_f in ["FonteNuragica_OvestSentiero1", "FonteNuragica_OvestSentiero2", "FonteNuragica_EstSentiero1", "FonteNuragica_EstSentiero2", "FonteNuragica_Nord", "FonteNuragica_Centro", "FonteNuragica_Sud"]:
		if not fonti_nomi.has(nome_f):
			_fail("fonte mancante: " + nome_f)
	if fonti_nomi.size() == 7:
		_ok_msg("nomi delle 7 fonti di Arborea corretti")
	# Mappa del Giudicato: mostra solo Arborea con 2 montagne, 4 sentieri e marker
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
		if String(mappa.call("nome_zona_attiva")) == "Arborea" and String(mappa.get("_zona_mappa")) == "arborea":
			_ok_msg("mappa: mostra solo il Giudicato di Arborea, con titolo dinamico")
		else:
			_fail("mappa: zona attiva errata '%s' / '%s'" % [String(mappa.call("nome_zona_attiva")), String(mappa.get("_zona_mappa"))])
		var gruppi = mappa.get("_sentieri_monti")
		if gruppi != null and typeof(gruppi) == TYPE_ARRAY and (gruppi as Array).size() == 2:
			var gru: Array = gruppi as Array
			var g0: Dictionary = gru[0] as Dictionary
			var g1: Dictionary = gru[1] as Dictionary
			if (g0["sentieri"] as Array).size() == 2 and (g1["sentieri"] as Array).size() == 2:
				_ok_msg("mappa: 4 sentieri (2 per montagna) disegnati sul Giudicato")
			else:
				_fail("mappa: numero sentieri per montagna errato")
			var nomi_m: Array = []
			for nv in (g0["nomi"] as Array):
				nomi_m.append(String(nv))
			for nv in (g1["nomi"] as Array):
				nomi_m.append(String(nv))
			for nome_att in ["Sentiero Sud-Est", "Sentiero Nord-Est", "Sentiero Sud-Ovest", "Sentiero Nord-Ovest"]:
				if not nomi_m.has(nome_att):
					_fail("mappa: nome sentiero mancante " + nome_att)
		else:
			_fail("mappa: gruppi sentieri di Arborea mancanti")
		var conta_m := {"nuraghe": 0, "domus": 0, "fonte": 0, "capanna": 0, "casa_pastore": 0}
		var labels_m: Array = []
		for mv in (mappa.get("_markers") as Array):
			var md: Dictionary = mv as Dictionary
			var tp := String(md.get("tipo", ""))
			if conta_m.has(tp):
				conta_m[tp] = int(conta_m[tp]) + 1
			labels_m.append(String(md.get("label", "")))
		if int(conta_m["nuraghe"]) == 6 and int(conta_m["domus"]) == 8 and int(conta_m["fonte"]) == 7 and int(conta_m["capanna"]) == 29 and int(conta_m["casa_pastore"]) == 2:
			_ok_msg("mappa: marker di Arborea corretti (6 nuraghi, 8 domus, 7 fonti, 29 capanne, 2 case)")
		else:
			_fail("mappa: marker di Arborea errati: %s" % str(conta_m))
		for lab_att in ["Nuraghe Monotorre 1 (Ovest)", "Nuraghe Monotorre 1 (Est)", "Nuraghe Trilobato", "Domus Ovest 1", "Domus Est 4", "Casa del Pastore (ovest)", "Casa del Pastore (recinto)", "Tomba dei giganti 1", "Tomba dei giganti 2", "Pozzo Sacro Cristina", "Pozzo Tempiesu"]:
			if not labels_m.has(lab_att):
				_fail("mappa: etichetta mancante " + lab_att)
		mappa.queue_free()
	# Velocita' camminata sui sentieri di entrambe le montagne
	if player != null:
		await _prova_velocita(m_o, player, "Monte Ovest")
		await _prova_velocita(m_e, player, "Monte Est")
	_concludi()


func _concludi() -> void:
	GameState.modo_visita = false
	if _errori == 0:
		print("TEST_ARBOREA_OK (%d controlli)" % _ok)
	else:
		print("TEST_ARBOREA_FAIL (%d errori, %d ok)" % [_errori, _ok])
	await get_tree().process_frame
	get_tree().quit(0 if _errori == 0 else 1)
