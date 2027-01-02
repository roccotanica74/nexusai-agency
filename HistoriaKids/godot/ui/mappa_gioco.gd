extends Control

## Mappa a schermo quasi intero di tutto il gioco: villaggio, nuraghi, capanne,
## domus, ponti, fiume, Monte Pulchiana, Casa del Pastore, Pozzo di Santa
## Cristina e posizione del giocatore. Gli obiettivi della Missione 1 in corso
## lampeggiano (capanna del Capotribu, ponte antico, domus, Pozzo).

## Confini mappa ingranditi: il territorio è diviso nei 4 Giudicati sardi
## (riferimento Giudicati_sardi_2.svg), il fiume segue perimetro e confini.
## Tutti e quattro i Giudicati (Gallura, Torres, Arborea, Calari) hanno le
## proprie costruzioni. La spiaggia a nord resta fuori mappa.
const MONDO_MIN := Vector2(-545.0, -260.0)
const MONDO_MAX := Vector2(440.0, 565.0)

## Contorno esterno del territorio (senso orario): il fiume scorre lungo il
## perimetro della mappa.
const RIVER_ESTERNO := [
	Vector2(-350, -220), Vector2(-80, -170), Vector2(-75, -162), Vector2(285, -162),
	Vector2(330, -110), Vector2(332, 214), Vector2(410, 290), Vector2(420, 390),
	Vector2(310, 500), Vector2(120, 540), Vector2(-30, 500), Vector2(-200, 490),
	Vector2(-410, 450), Vector2(-525, 310), Vector2(-525, 150), Vector2(-525, -125),
]

## Confini interni tra i quattro Giudicati: anche qui scorre il fiume.
const RIVER_CONFINI := [
	# Torres - Gallura
	[Vector2(-75, -162), Vector2(-75, 100), Vector2(-146, 100), Vector2(-146, 150)],
	# Torres - Arborea
	[Vector2(-525, 150), Vector2(-146, 150)],
	# Gallura - Arborea
	[Vector2(-146, 150), Vector2(-75, 150), Vector2(-75, 190), Vector2(-25, 216)],
	# Gallura - Calari
	[Vector2(-25, 216), Vector2(120, 220), Vector2(332, 214)],
	# Arborea - Calari
	[Vector2(-25, 216), Vector2(-60, 360), Vector2(-200, 490)],
]

## Fiume che da sud di Calari risale fino al Ponte antico (152, 82): rende di
## nuovo visibile il fiume su cui passa il ponte antico.
const RIVER_PONTE_ANTICO := [
	Vector2(135, 552), Vector2(175, 480), Vector2(140, 410), Vector2(175, 330),
	Vector2(150, 245), Vector2(160, 180), Vector2(152, 82),
]

## Quattro Giudicati sardi (riferimento: Giudicati_sardi_2.svg, Wikimedia Commons),
## con aree di grandezza simile. Tutti e quattro i Giudicati hanno le proprie
## costruzioni e una scena dedicata.
const ZONE_GUIDICATI := [
	{
		"id": "gallura", "nome": "Gallura", "colore": Color(0.36, 0.60, 0.85, 0.86),
		"label": Vector2(245.0, -110.0),
		"poly": [Vector2(-75, -162), Vector2(285, -162), Vector2(330, -110), Vector2(332, 214),
			Vector2(120, 220), Vector2(-25, 216), Vector2(-75, 190), Vector2(-75, 150),
			Vector2(-146, 150), Vector2(-146, 100), Vector2(-75, 100)],
	},
	{
		"id": "torres", "nome": "Torres", "colore": Color(0.74, 0.55, 0.90, 0.86),
		"label": Vector2(-290.0, -158.0),
		"poly": [Vector2(-525, -125), Vector2(-350, -220), Vector2(-80, -170), Vector2(-75, -162),
			Vector2(-75, 100), Vector2(-146, 100), Vector2(-146, 150), Vector2(-525, 150)],
	},
	{
		"id": "arborea", "nome": "Arborea", "colore": Color(0.43, 0.75, 0.38, 0.86),
		"label": Vector2(-275.0, 290.0),
		"poly": [Vector2(-525, 150), Vector2(-146, 150), Vector2(-75, 150), Vector2(-75, 190),
			Vector2(-25, 216), Vector2(-60, 360), Vector2(-200, 490), Vector2(-410, 450),
			Vector2(-525, 310)],
	},
	{
		"id": "calari", "nome": "Calari", "colore": Color(0.90, 0.65, 0.33, 0.86),
		"label": Vector2(85.0, 305.0),
		"poly": [Vector2(-25, 216), Vector2(120, 220), Vector2(332, 214), Vector2(410, 290),
			Vector2(420, 390), Vector2(310, 500), Vector2(120, 540), Vector2(-30, 500),
			Vector2(-200, 490), Vector2(-60, 360)],
	},
]

## Spiaggia a nord: resta FUORI dal territorio/dai confini della mappa (in mare,
## oltre il fiume perimetrale), non dentro le quattro aree.
const SPIAGGIA_ESTERNA := Rect2(Vector2(-40.0, -246.0), Vector2(240.0, 22.0))

## Grande montagna di Torres (lato basso/sud del Giudicato di Torres):
## piu' grande e piu' alta del Monte Pulchiana, con 2 sentieri, 4 domus e
## il Nuraghe Monotorre 1 in vetta.
const MONTE_TORRES_CENTRO := Vector2(-300.0, 35.0)
const MONTE_TORRES_RAGGIO := 104.0

## Le due grandi montagne di Arborea (lati opposti del Giudicato): Ovest ed Est.
const MONTI_ARBOREA := [
	{"nome": "Montagna Ovest", "centro": Vector2(-432.0, 270.0), "raggio": 84.0},
	{"nome": "Montagna Est", "centro": Vector2(-160.0, 308.0), "raggio": 76.0},
]

## Massiccio di Calari (impronta allungata, raggio mappa comprensivo dei lobi).
const MONTE_CALARI_CENTRO := Vector2(190.0, 390.0)
const MONTE_CALARI_RAGGIO := 110.0

var _world: Node = null
var _markers: Array = []
var _sentiero: Array = []
## Gruppi di sentieri delle montagne: {nodo, centro, sentieri, nomi}.
var _sentieri_monti: Array = []
## Area/Giudicato mostrato nella mappa: si vede SOLO l'area scelta dal giocatore.
var _zona_mappa: String = "gallura"
var _area_min := Vector2.ZERO
var _area_max := Vector2.ZERO
var _fase := 0.0
var _sc := 1.0
var _ox := 16.0
var _oy := 16.0
var _font: Font = null
var _ha_world := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	set_process(true)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_fase += delta
	queue_redraw()


func apri(world_node: Node) -> void:
	_world = world_node
	_markers = []
	_sentiero = []
	_sentieri_monti = []
	_ha_world = _world != null
	# Riconosce l'area dall'oggetto mondo caricato (visita o gioco), con
	# fallback sulla zona selezionata salvata in GameState.
	_zona_mappa = ""
	if _world != null:
		if _world.get_node_or_null("MonteTorres") != null:
			_zona_mappa = "torres"
		elif _world.get_node_or_null("MonteArboreaOvest") != null or _world.get_node_or_null("MonteArboreaEst") != null:
			_zona_mappa = "arborea"
		elif _world.get_node_or_null("MonteCalari") != null:
			_zona_mappa = "calari"
		elif _world.find_child("MontePulchiana", true, false) != null:
			_zona_mappa = "gallura"
	if _zona_mappa == "":
		_zona_mappa = GameState.get_zona_selezionata()
	if _world != null:
		_raccogli_marker()
		var monte := _nodo("MontePulchiana")
		if monte != null:
			var pts = monte.get("sentiero_xz")
			if pts != null and typeof(pts) == TYPE_ARRAY:
				for p_v in pts:
					var p: Vector2 = p_v
					_sentiero.append(p)
		for nome_m in ["MonteTorres", "MonteArboreaOvest", "MonteArboreaEst", "MonteCalari"]:
			var monte_m := _nodo(nome_m)
			if monte_m == null:
				continue
			var sts = monte_m.get("sentieri_xz")
			if sts == null or typeof(sts) != TYPE_ARRAY:
				continue
			var sents: Array = []
			var nomi_s: Array = []
			var arr_st: Array = sts as Array
			var defs_st = monte_m.get("sentieri_def")
			for si in range(arr_st.size()):
				var s_arr: Array = arr_st[si] as Array
				var poly: Array = []
				for p_v in s_arr:
					poly.append(p_v as Vector2)
				sents.append(poly)
				var nome_s := "Sentiero %d" % (si + 1)
				if defs_st != null and typeof(defs_st) == TYPE_ARRAY and si < (defs_st as Array).size():
					var d_def = (defs_st as Array)[si]
					if d_def is Dictionary:
						nome_s = String((d_def as Dictionary).get("nome", nome_s))
				nomi_s.append(nome_s)
			var centro_g := Vector2.ZERO
			var cc = monte_m.get("centro_mappa")
			if cc is Vector2:
				centro_g = cc as Vector2
			_sentieri_monti.append({"nodo": nome_m, "centro": centro_g, "sentieri": sents, "nomi": nomi_s})
		# percorso dal villaggio ai ponti
	_fase = 0.0
	queue_redraw()


func ottieni_obiettivi_missione() -> Array:
	var out: Array = []
	if not _missione_attiva():
		return out
	for m_v in _markers:
		var m: Dictionary = m_v
		if bool(m.get("missione", false)) and String(m.get("label", "")) != "":
			out.append(String(m["label"]))
	return out


func ottieni_posizione_giocatore() -> Vector2:
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl == null:
		return Vector2.INF
	return Vector2(pl.global_position.x, pl.global_position.z)


## Posizione (x,z) dell'obiettivo corrente della missione giocata: e' il punto
## luminoso da raggiungere sulla mappa.
func ottieni_obiettivo_posizione() -> Vector2:
	if _world == null:
		return Vector2.INF
	var ob := ObiettivoMissione.corrente()
	if ob.is_empty():
		return Vector2.INF
	var n := ObiettivoMissione.trova_nodo(_world, str(ob.get("tipo", "")), str(ob.get("target", "")))
	if n == null or not is_instance_valid(n):
		return Vector2.INF
	return Vector2(n.global_position.x, n.global_position.z)


func ottieni_missione_attiva() -> bool:
	return _missione_attiva()


func _missione_attiva() -> bool:
	if Quests == null:
		return false
	if Quests.has_method("is_main_active"):
		return bool(Quests.call("is_main_active")) and not bool(Quests.call("is_completed", "prova_capotribu"))
	return GameState.missione_1_attiva and not GameState.is_quest_completed("prova_capotribu")


func _obiettivo_corrente() -> String:
	if not _missione_attiva() or Quests == null or not Quests.has_method("get_main_quest_state"):
		return ""
	var st := String(Quests.call("get_main_quest_state"))
	match st:
		"FIND_HUT", "ACCEPTED", "EQUIPMENT_READY", "RETURNED_TO_CHIEF":
			return "Capanna del Capotribu"
		"RIVER_CROSSED", "CAVE_REACHED", "BRAZIER_LIT":
			return "Seconda domus (fuoco e grotta)"
		"PUZZLE_SOLVED", "SPRING_DISCOVERED", "WATER_COLLECTED":
			return "Pozzo Sacro Cristina"
	return ""


func _nodo(nome: String) -> Node3D:
	if _world == null:
		return null
	var n := _world.get_node_or_null(nome)
	if n is Node3D:
		return n as Node3D
	var f := _world.find_child(nome, true, false)
	if f is Node3D:
		return f as Node3D
	return null


func _aggiungi(pos: Vector3, tipo: String, label: String, missione: bool = false, off: Vector2 = Vector2(11.0, 5.0)) -> void:
	_markers.append({"pos": Vector2(pos.x, pos.z), "tipo": tipo, "label": label, "missione": missione, "off": off})


func _raccogli_marker() -> void:
	# Nuraghi
	for def_v in [
		["Nuraghe", "Nuraghe Monotorre 1", Vector2(-128.0, 5.0)],
		["Nuraghe2", "Nuraghe Monotorre 2", Vector2(11.0, 5.0)],
		["NuragheSantuAntine", "Nuraghe Quadrilobato", Vector2(11.0, 5.0)],
		["NuragheLosa", "Nuraghe Trilobato", Vector2(-110.0, 6.0)],
		["Nuraghe12", "Nuraghe Monotorre 12", Vector2(11.0, 5.0)],
		["NuragheArboreaOvest", "Nuraghe Monotorre 1 (Ovest)", Vector2(10.0, 25.0)],
		["NuragheArboreaEst", "Nuraghe Monotorre 1 (Est)", Vector2(10.0, 25.0)],
	]:
		var n := _nodo(String(def_v[0]))
		if n != null:
			var off_n: Vector2 = def_v[2]
			if _zona_mappa == "calari" and String(def_v[0]) == "NuragheLosa":
				off_n = Vector2(12.0, 24.0)
			_aggiungi(n.global_position, "nuraghe", String(def_v[1]), false, off_n)
	# Torres: Nuraghe Monotorre 1 in vetta e 4 domus (2 per sentiero)
	var nuraghe_t := _nodo("NuragheTorres")
	if nuraghe_t != null:
		_aggiungi(nuraghe_t.global_position, "nuraghe", "Nuraghe Monotorre 1", false, Vector2(-78.0, 26.0))
	for def_dt in [
		["DomusTorres1", "Domus 1", Vector2(14.0, -12.0)],
		["DomusTorres2", "Domus 2", Vector2(-66.0, -14.0)],
		["DomusTorres3", "Domus 3", Vector2(14.0, -12.0)],
		["DomusTorres4", "Domus 4", Vector2(-66.0, 10.0)],
	]:
		var ndt := _nodo(String(def_dt[0]))
		if ndt != null:
			var off_dt: Vector2 = def_dt[2]
			_aggiungi(ndt.global_position, "domus", String(def_dt[1]), false, off_dt)
	# Arborea: 2 nuraghi in vetta e 8 domus (4 per montagna, 2 per sentiero)
	for def_da in [
		["DomusArboreaOvest1", "Domus Ovest 1", Vector2(14.0, -10.0)],
		["DomusArboreaOvest2", "Domus Ovest 2", Vector2(-74.0, -12.0)],
		["DomusArboreaOvest3", "Domus Ovest 3", Vector2(14.0, -10.0)],
		["DomusArboreaOvest4", "Domus Ovest 4", Vector2(-74.0, 8.0)],
		["DomusArboreaEst1", "Domus Est 1", Vector2(14.0, -10.0)],
		["DomusArboreaEst2", "Domus Est 2", Vector2(-74.0, -12.0)],
		["DomusArboreaEst3", "Domus Est 3", Vector2(14.0, -10.0)],
		["DomusArboreaEst4", "Domus Est 4", Vector2(-74.0, 8.0)],
	]:
		var nda := _nodo(String(def_da[0]))
		if nda != null:
			var off_da: Vector2 = def_da[2]
			if _zona_mappa == "arborea":
				# Etichetta spostata verso l'esterno della montagna, cosi' non
				# copre il nuraghe in vetta ne' le altre domus.
				var mpad := nda.get_parent() as Node3D
				if mpad != null:
					var cc_a = mpad.get("centro_mappa")
					if cc_a is Vector2:
						var dv: Vector2 = Vector2(nda.global_position.x, nda.global_position.z) - (cc_a as Vector2)
						if dv.length() > 0.1:
							var dirx := dv.normalized()
							if String(def_da[0]) == "DomusArboreaEst4":
								off_da = Vector2(-84.0, 14.0)
							elif dirx.x < -0.22:
								off_da = Vector2(-86.0, dirx.y * 10.0 + 5.0)
							elif dirx.x > 0.22:
								off_da = Vector2(14.0, dirx.y * 10.0 + 5.0)
							elif dirx.y >= 0.0:
								off_da = Vector2(-42.0, 24.0)
							else:
								off_da = Vector2(-42.0, -10.0)
			_aggiungi(nda.global_position, "domus", String(def_da[1]), false, off_da)
	# Calari: 2 domus visitabili lungo il sentiero del Monte Calari
	for def_dc in [
		["DomusCalari1", "Domus 1", Vector2(14.0, -10.0)],
		["DomusCalari2", "Domus 2", Vector2(-74.0, 8.0)],
		["DomusCalari3", "Domus 3", Vector2(-42.0, 24.0)],
	]:
		var ndc := _nodo(String(def_dc[0]))
		if ndc != null:
			var off_dc: Vector2 = def_dc[2]
			if _zona_mappa == "calari":
				var mpadc := ndc.get_parent() as Node3D
				if mpadc != null:
					var cc_c = mpadc.get("centro_mappa")
					if cc_c is Vector2:
						var dvc: Vector2 = Vector2(ndc.global_position.x, ndc.global_position.z) - (cc_c as Vector2)
						if dvc.length() > 0.1:
							var dir_c := dvc.normalized()
							if dir_c.x < -0.22:
								off_dc = Vector2(-86.0, dir_c.y * 10.0 + 5.0)
							elif dir_c.x > 0.22:
								off_dc = Vector2(14.0, dir_c.y * 10.0 + 5.0)
							elif dir_c.y >= 0.0:
								off_dc = Vector2(-42.0, 24.0)
							else:
								off_dc = Vector2(-42.0, -10.0)
			_aggiungi(ndc.global_position, "domus", String(def_dc[1]), false, off_dc)
	# Capanne e case
	for c in _world.get_children():
		if not (c is Node3D):
			continue
		var nome := String(c.name)
		if nome.begins_with("Capanna") and nome != "CapannaVisitabile":
			_aggiungi((c as Node3D).global_position, "capanna", "")
	var cap := _nodo("CapannaVisitabile")
	if cap != null:
		var off_cap := Vector2(-168.0, 5.0)
		if _zona_mappa == "arborea" or _zona_mappa == "calari":
			off_cap = Vector2(-168.0, -12.0)
		_aggiungi(cap.global_position, "capanna", "Capanna del Capotribu", true, off_cap)
	var casa := _nodo("CasaPastore")
	if casa != null:
		var lab_casa := "Casa del Pastore (monte)"
		var off_casa := Vector2(-118.0, 5.0)
		if _zona_mappa == "arborea":
			lab_casa = "Casa del Pastore (ovest)"
			off_casa = Vector2(6.0, 24.0)
		_aggiungi(casa.global_position, "casa_pastore", lab_casa, false, off_casa)
	var casa_f := _nodo("CasaPastoreFiume")
	if casa_f != null:
		_aggiungi(casa_f.global_position, "casa_pastore", "Casa del Pastore (fiume)", false, Vector2(14.0, -10.0))
	var casa_rec := _nodo("CasaPastoreRecinto")
	if casa_rec != null:
		var off_rec := Vector2(14.0, -10.0)
		if _zona_mappa == "arborea" or _zona_mappa == "calari":
			off_rec = Vector2(-168.0, -14.0)
		_aggiungi(casa_rec.global_position, "casa_pastore", "Casa del Pastore (recinto)", false, off_rec)
	# Tombe dei giganti
	for def_t in [
		["TombaGiganti", "Tomba dei giganti 1", Vector2(12.0, 6.0)],
		["TombaGiganti2", "Tomba dei giganti 2", Vector2(12.0, 5.0)],
	]:
		var nt := _nodo(String(def_t[0]))
		if nt != null:
			_aggiungi(nt.global_position, "tomba", String(def_t[1]), false, def_t[2])
	# Pozzo Tempiesu
	var pozzo_st := _nodo("PozzoSuTempiesu")
	if pozzo_st != null:
		_aggiungi(pozzo_st.global_position, "pozzo", "Pozzo Tempiesu", false, Vector2(13.0, 5.0))
	# Fonti nuragiche (ad Arborea le 4 sui sentieri non hanno etichetta per non affollare la mappa)
	for c in _world.get_children():
		if c is Node3D and String(c.name).begins_with("FonteNuragica_"):
			var lab_f := "Fonte"
			var off_f := Vector2(-42.0, 5.0)
			if _zona_mappa == "arborea" and String(c.name).contains("Sentiero"):
				lab_f = ""
			if _zona_mappa == "calari":
				if String(c.name).contains("Sentiero"):
					lab_f = ""
				elif String(c.name) == "FonteNuragica_Nord":
					off_f = Vector2(10.0, -4.0)
			_aggiungi((c as Node3D).global_position, "fonte", lab_f, false, off_f)
	# Guide della Visita Divulgativa
	for g_v in get_tree().get_nodes_in_group("guide_visita"):
		if g_v is Node3D:
			_aggiungi((g_v as Node3D).global_position, "guida", "", false, Vector2(8.0, 4.0))
	# Domus de Janas
	for def_d in [
		["Domus_inizio", "Prima domus", true, Vector2(-98.0, -8.0)],
		["Domus_fate", "Seconda domus (fuoco e grotta)", true, Vector2(-175.0, 16.0)],
		["Domus_necropoli", "Necropoli", false, Vector2(13.0, 6.0)],
	]:
		var nd := _nodo(String(def_d[0]))
		if nd != null:
			var off_d: Vector2 = def_d[3]
			_aggiungi(nd.global_position, "domus", String(def_d[1]), bool(def_d[2]), off_d)
	# Ponti sul fiume
	var p0 := _nodo("PonteLegno0")
	if p0 != null:
		_aggiungi(p0.global_position, "ponte", "Ponte ovest", false, Vector2(13.0, -9.0))
	var p1 := _nodo("PonteLegno1")
	if p1 != null:
		_aggiungi(p1.global_position, "ponte", "Ponte antico (Tavola)", true, Vector2(-58.0, -15.0))
	# Pozzo Sacro Cristina
	var pozzo := _nodo("PozzoSantaCristina")
	if pozzo != null:
		_aggiungi(pozzo.global_position, "pozzo", "Pozzo Sacro Cristina", true, Vector2(-70.0, 34.0))


# ================================================================ coordinate mappa
func _zona_attiva() -> Dictionary:
	for z_v in ZONE_GUIDICATI:
		var z: Dictionary = z_v
		if String(z["id"]) == _zona_mappa:
			return z
	return ZONE_GUIDICATI[0]


func nome_zona_attiva() -> String:
	return String(_zona_attiva().get("nome", "Gallura"))


func _aggiorna_trasformazione() -> void:
	# La mappa mostra SOLO l'area scelta: si calcolano i confini del suo
	# poligono (piu' un piccolo margine per il fiume) e si ingrandisce fino
	# a riempire il pannello.
	var z := _zona_attiva()
	var poly: Array = z["poly"]
	var mn := Vector2(1.0e9, 1.0e9)
	var mx := Vector2(-1.0e9, -1.0e9)
	for pv in poly:
		var p: Vector2 = pv
		mn.x = minf(mn.x, p.x)
		mn.y = minf(mn.y, p.y)
		mx.x = maxf(mx.x, p.x)
		mx.y = maxf(mx.y, p.y)
	var margine := Vector2(14.0, 14.0)
	_area_min = mn - margine
	_area_max = mx + margine
	var pad := 16.0
	var mw := maxf(_area_max.x - _area_min.x, 10.0)
	var mh := maxf(_area_max.y - _area_min.y, 10.0)
	var w := maxf(size.x - pad * 2.0, 10.0)
	var h := maxf(size.y - pad * 2.0, 10.0)
	_sc = minf(w / mw, h / mh)
	_ox = pad + (w - mw * _sc) * 0.5
	_oy = pad + (h - mh * _sc) * 0.5


func _p(x: float, z: float) -> Vector2:
	return Vector2(_ox + (x - _area_min.x) * _sc, _oy + (z - _area_min.y) * _sc)


func _p2(v: Vector2) -> Vector2:
	return _p(v.x, v.y)


func _punti_poligono_world(z: Dictionary) -> PackedVector2Array:
	var out := PackedVector2Array()
	for pv in (z["poly"] as Array):
		out.append(pv as Vector2)
	return out


func _disegna_fiume_in_zona(punti_world: PackedVector2Array, poly_world: PackedVector2Array) -> void:
	# Ritaglia il fiume sul poligono dell'area scelta (nessun tratto fuori area).
	var parti: Array = Geometry2D.intersect_polyline_with_polygon(punti_world, poly_world)
	for parte_v in parti:
		var parte: PackedVector2Array = parte_v
		if parte.size() < 2:
			continue
		var sp := PackedVector2Array()
		for pv in parte:
			sp.append(_p2(pv))
		draw_polyline(sp, Color(0.46, 0.38, 0.24, 0.95), maxf(4.0, 9.0 * _sc), true)
		draw_polyline(sp, Color(0.20, 0.50, 0.82, 1.0), maxf(2.5, 5.5 * _sc), true)


func _testo_mappa(pos: Vector2, txt: String, colore: Color, taglia: int = 13, outlinesize: int = 4) -> void:
	if _font == null:
		return
	# Tiene sempre le etichette dentro il pannello della mappa (nessun testo tagliato).
	var larg := _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, taglia).x
	var px := clampf(pos.x, 8.0, maxf(8.0, size.x - larg - 8.0))
	var py := clampf(pos.y, float(taglia) + 5.0, maxf(float(taglia) + 5.0, size.y - 8.0))
	var pos_c := Vector2(px, py)
	var c_out := Color(0.03, 0.04, 0.05, 0.92)
	draw_string_outline(_font, pos_c, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, taglia, outlinesize, c_out)
	draw_string(_font, pos_c, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, taglia, colore)


func _testo_centrato(pos: Vector2, txt: String, colore: Color, taglia: int = 20, outlinesize: int = 5) -> void:
	if _font == null:
		return
	var w := _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, taglia).x
	_testo_mappa(pos - Vector2(w * 0.5, 0.0), txt, colore, taglia, outlinesize)


func _punti_rett_arrotondato(half: float, rc: float) -> PackedVector2Array:
	var c := half - rc
	var out := PackedVector2Array()
	var passi_arco := 8
	var passi_lato := 8
	var lati := [
		[Vector2(half, -c), Vector2(half, c)],
		[Vector2(c, half), Vector2(-c, half)],
		[Vector2(-half, c), Vector2(-half, -c)],
		[Vector2(-c, -half), Vector2(c, -half)],
	]
	var archi := [
		[Vector2(c, c), 0.0, PI * 0.5],
		[Vector2(-c, c), PI * 0.5, PI],
		[Vector2(-c, -c), PI, PI * 1.5],
		[Vector2(c, -c), PI * 1.5, TAU],
	]
	for i in range(4):
		var a: Vector2 = lati[i][0]
		var b: Vector2 = lati[i][1]
		for k in range(passi_lato):
			out.append(_p2(a.lerp(b, float(k) / float(passi_lato))))
		var cen: Vector2 = archi[i][0]
		var a0: float = archi[i][1]
		var a1: float = archi[i][2]
		for k in range(passi_arco + 1):
			var ang := lerpf(a0, a1, float(k) / float(passi_arco))
			out.append(_p2(cen + Vector2(cos(ang), sin(ang)) * rc))
	out.append(out[0])
	return out


# ================================================================ disegno
func _draw() -> void:
	_font = get_theme_default_font()
	if _font == null:
		_font = ThemeDB.fallback_font
	_aggiorna_trasformazione()
	var rect_mappa := Rect2(Vector2(4, 4), size - Vector2(8, 8))
	draw_rect(rect_mappa, Color(0.05, 0.09, 0.13, 1.0), true)
	draw_rect(rect_mappa, Color(0.72, 0.62, 0.38, 0.65), false, 2.0)
	# SOLO l'area scelta (Giudicato): poligono ingrandito a tutto pannello.
	var zona := _zona_attiva()
	var zona_id := String(zona["id"])
	var poly_attivo := _punti_poligono_world(zona)
	var pts_z := PackedVector2Array()
	for pz in poly_attivo:
		pts_z.append(_p2(pz))
	draw_colored_polygon(pts_z, zona["colore"] as Color)
	# fiume lungo il confine dell'area (bordo del poligono)
	var bordo_z := PackedVector2Array(pts_z)
	bordo_z.append(pts_z[0])
	draw_polyline(bordo_z, Color(0.46, 0.38, 0.24, 0.95), maxf(5.0, 11.0 * _sc), true)
	draw_polyline(bordo_z, Color(0.20, 0.50, 0.82, 1.0), maxf(3.0, 6.5 * _sc), true)
	# prato/macchia attorno al villaggio (solo Gallura)
	if zona_id == "gallura":
		draw_circle(_p(0.0, 0.0), 42.0 * _sc, Color(0.24, 0.32, 0.19, 0.55))
	# fiumi interni all'area scelta, ritagliati sul poligono
	for conf_v in RIVER_CONFINI:
		var conf: Array = conf_v
		var pts_conf := PackedVector2Array()
		for pv in conf:
			pts_conf.append(pv as Vector2)
		_disegna_fiume_in_zona(pts_conf, poly_attivo)
	var pts_pa := PackedVector2Array()
	for pv in RIVER_PONTE_ANTICO:
		pts_pa.append(pv as Vector2)
	_disegna_fiume_in_zona(pts_pa, poly_attivo)
	# montagna Monte Pulchiana (solo Gallura)
	if zona_id == "gallura":
		var cm := _p(245.0, 130.0)
		draw_circle(cm, 78.0 * _sc, Color(0.40, 0.33, 0.22, 1.0))
		draw_circle(cm, 78.0 * _sc, Color(0.75, 0.60, 0.36, 0.8), false, 2.0)
		draw_circle(cm, 52.0 * _sc, Color(0.47, 0.39, 0.26, 1.0))
		draw_circle(cm, 25.0 * _sc, Color(0.55, 0.46, 0.30, 1.0))
	# grande montagna di Torres (solo Torres)
	if zona_id == "torres":
		var cmt := _p2(MONTE_TORRES_CENTRO)
		draw_circle(cmt, MONTE_TORRES_RAGGIO * _sc, Color(0.40, 0.33, 0.22, 1.0))
		draw_circle(cmt, MONTE_TORRES_RAGGIO * _sc, Color(0.75, 0.60, 0.36, 0.85), false, 2.2)
		draw_circle(cmt, MONTE_TORRES_RAGGIO * 0.68 * _sc, Color(0.47, 0.39, 0.26, 1.0))
		draw_circle(cmt, MONTE_TORRES_RAGGIO * 0.38 * _sc, Color(0.55, 0.46, 0.30, 1.0))
		draw_circle(cmt, MONTE_TORRES_RAGGIO * 0.16 * _sc, Color(0.64, 0.54, 0.36, 1.0))
	# le due grandi montagne di Arborea (Ovest ed Est), con colori distinti
	if zona_id == "arborea":
		var tinte_m := [Color(0.42, 0.34, 0.23, 1.0), Color(0.39, 0.35, 0.24, 1.0)]
		for mi in range(MONTI_ARBOREA.size()):
			var mm: Dictionary = MONTI_ARBOREA[mi]
			var cmm := _p2(mm["centro"] as Vector2)
			var rmm := float(mm["raggio"]) * _sc
			draw_circle(cmm, rmm, tinte_m[mi])
			draw_circle(cmm, rmm, Color(0.75, 0.60, 0.36, 0.85), false, 2.2)
			draw_circle(cmm, rmm * 0.68, Color(0.47, 0.39, 0.26, 1.0))
			draw_circle(cmm, rmm * 0.38, Color(0.55, 0.46, 0.30, 1.0))
			draw_circle(cmm, rmm * 0.16, Color(0.64, 0.54, 0.36, 1.0))
	# massiccio di Calari: impronta allungata con due lobi e cima piatta
	if zona_id == "calari":
		var cmc := _p2(MONTE_CALARI_CENTRO)
		var rmc := MONTE_CALARI_RAGGIO * _sc
		draw_circle(cmc, rmc, Color(0.45, 0.42, 0.34, 1.0))
		draw_circle(cmc + Vector2(-9.0, 5.0) * _sc, rmc * 0.80, Color(0.52, 0.48, 0.39, 1.0))
		draw_circle(cmc + Vector2(10.0, -6.0) * _sc, rmc * 0.58, Color(0.59, 0.54, 0.43, 1.0))
		draw_circle(cmc, rmc * 0.30, Color(0.68, 0.62, 0.48, 1.0))
		draw_circle(cmc, rmc, Color(0.80, 0.68, 0.42, 0.85), false, 2.2)
	# sentiero del monte (Gallura)
	if zona_id == "gallura" and _sentiero.size() >= 2:
		var pts_s := PackedVector2Array()
		for pv in _sentiero:
			var pp: Vector2 = pv
			pts_s.append(_p2(pp))
		draw_polyline(pts_s, Color(0.86, 0.72, 0.44, 0.95), maxf(2.6, 3.2 * _sc), true)
	# sentieri delle montagne (Torres, Arborea, Calari): fino in vetta
	if zona_id == "torres" or zona_id == "arborea" or zona_id == "calari":
		for g_v in _sentieri_monti:
			var gr: Dictionary = g_v
			for st_v in (gr["sentieri"] as Array):
				var st_poly: Array = st_v as Array
				if st_poly.size() >= 2:
					var pts_st := PackedVector2Array()
					for pv in st_poly:
						var pst: Vector2 = pv
						pts_st.append(_p2(pst))
					draw_polyline(pts_st, Color(0.90, 0.76, 0.46, 0.98), maxf(2.8, 3.6 * _sc), true)
					draw_polyline(pts_st, Color(0.36, 0.25, 0.12, 0.55), maxf(1.0, 1.4 * _sc), true)
	# collegamenti villaggio-bridge (solo Gallura)
	if zona_id == "gallura":
		var p_o := _p(42.0, -152.0)
		var p_e := _p(152.0, 82.0)
		draw_line(_p(0.0, 0.0), p_o, Color(0.78, 0.66, 0.42, 0.75), 2.2, true)
		draw_line(_p(0.0, 0.0), p_e, Color(0.78, 0.66, 0.42, 0.75), 2.2, true)
		if _sentiero.size() >= 1:
			draw_line(p_e, _p2(_sentiero[0]), Color(0.78, 0.66, 0.42, 0.75), 2.2, true)
	# etichette dell'area scelta
	var pl_zona := _p2(zona["label"] as Vector2)
	_testo_centrato(pl_zona, String(zona["nome"]), Color(0.99, 0.97, 0.90, 0.96), 24, 6)
	if zona_id == "gallura":
		_testo_mappa(_p(60.0, 118.0), "Fiume → Ponte antico", Color(0.70, 0.88, 1.0), 12)
		_testo_mappa(_p(245.0, 130.0) + Vector2(108, -4), "Monte Pulchiana", Color(1.0, 0.88, 0.66), 15)
		_testo_mappa(_p(0.0, 0.0) + Vector2(-105, 40), "Villaggio nuragico", Color(0.92, 0.90, 0.74), 14)
	if zona_id == "torres":
		_testo_centrato(_p(MONTE_TORRES_CENTRO.x, MONTE_TORRES_CENTRO.y - MONTE_TORRES_RAGGIO - 14.0), "Montagna di Torres", Color(1.0, 0.88, 0.66), 15, 4)
		for g_v in _sentieri_monti:
			var gr: Dictionary = g_v
			if String(gr["nodo"]) != "MonteTorres":
				continue
			var sents_t: Array = gr["sentieri"] as Array
			if sents_t.size() >= 2:
				var st0: Array = sents_t[0] as Array
				var st1: Array = sents_t[1] as Array
				if st0.size() > 8 and st1.size() > 8:
					var p0t: Vector2 = st0[8]
					var p1t: Vector2 = st1[8]
					_testo_mappa(_p2(p0t) + Vector2(-118.0, 16.0), "Sentiero Ovest", Color(0.95, 0.82, 0.54), 12)
					_testo_mappa(_p2(p1t) + Vector2(12.0, 16.0), "Sentiero Est", Color(0.95, 0.82, 0.54), 12)
	if zona_id == "arborea":
		for mi in range(MONTI_ARBOREA.size()):
			var mm: Dictionary = MONTI_ARBOREA[mi]
			var cmm := _p2(mm["centro"] as Vector2)
			var rmm := float(mm["raggio"]) * _sc
			_testo_centrato(cmm - Vector2(0.0, rmm + 7.0), String(mm["nome"]), Color(1.0, 0.88, 0.66), 14, 4)
		for g_v in _sentieri_monti:
			var gr: Dictionary = g_v
			var sents_a: Array = gr["sentieri"] as Array
			var nomi_a: Array = gr["nomi"] as Array
			var centro_a: Vector2 = gr["centro"] as Vector2
			for si in range(sents_a.size()):
				var sa: Array = sents_a[si] as Array
				if sa.size() <= 25:
					continue
				var pa: Vector2 = sa[25]
				var etichetta := "Sentiero"
				if si < nomi_a.size():
					etichetta = String(nomi_a[si])
				var off_a := Vector2(-146.0, 28.0) if pa.x < centro_a.x else Vector2(14.0, 32.0)
				_testo_mappa(_p2(pa) + off_a, etichetta, Color(0.95, 0.82, 0.54), 11)
	if zona_id == "calari":
		_testo_centrato(_p(MONTE_CALARI_CENTRO.x - 115.0, MONTE_CALARI_CENTRO.y - 55.0), "Monte Calari", Color(1.0, 0.88, 0.66), 15, 4)
		for g_v in _sentieri_monti:
			var gr: Dictionary = g_v
			var sents_c: Array = gr["sentieri"] as Array
			var nomi_c: Array = gr["nomi"] as Array
			if sents_c.size() >= 1 and (sents_c[0] as Array).size() > 25:
				var sc0: Array = sents_c[0] as Array
				var pc0: Vector2 = sc0[25] as Vector2
				var et_c := "Sentiero del Calari"
				if nomi_c.size() >= 1:
					et_c = String(nomi_c[0])
				_testo_mappa(_p2(pc0) + Vector2(14.0, -22.0), et_c, Color(0.95, 0.82, 0.54), 12)

	# lampeggio obiettivi missione
	var missione_attiva := _missione_attiva()
	var ob_corrente := _obiettivo_corrente()
	var idx_ob := 0
	if missione_attiva:
		for m_v in _markers:
			var m: Dictionary = m_v
			if not bool(m.get("missione", false)):
				continue
			if not Geometry2D.is_point_in_polygon(m["pos"] as Vector2, poly_attivo):
				continue
			var pm := _p2(m["pos"] as Vector2)
			var pulse := 0.5 + 0.5 * sin(_fase * 4.4 + float(idx_ob) * 0.8)
			var corrente := String(m.get("label", "")) == ob_corrente
			var raggio := (15.0 + 7.0 * pulse) if corrente else (11.0 + 5.0 * pulse)
			var col := Color(1.0, 0.72, 0.20, 0.45 + 0.55 * pulse) if corrente else Color(1.0, 0.88, 0.30, 0.35 + 0.60 * pulse)
			draw_circle(pm, raggio + 3.0, Color(col.r, col.g, col.b, 0.13 + 0.10 * pulse))
			draw_arc(pm, raggio, 0.0, TAU, 30, col, 3.0 if corrente else 2.2, true)
			if corrente:
				draw_arc(pm, raggio + 5.0 + 2.0 * pulse, 0.0, TAU, 30, Color(1.0, 0.95, 0.75, 0.25 + 0.35 * pulse), 1.5, true)
			idx_ob += 1

	# marker statici (solo quelli dentro l'area scelta)
	for m_v in _markers:
		var m: Dictionary = m_v
		if not Geometry2D.is_point_in_polygon(m["pos"] as Vector2, poly_attivo):
			continue
		var tipo := String(m.get("tipo", ""))
		var pm := _p2(m["pos"] as Vector2)
		var label := String(m.get("label", ""))
		var off: Vector2 = m.get("off", Vector2(11.0, 5.0))
		match tipo:
			"nuraghe":
				var pts := PackedVector2Array([pm + Vector2(0, -9), pm + Vector2(-8, 8), pm + Vector2(8, 8)])
				draw_colored_polygon(pts, Color(0.98, 0.74, 0.28))
				draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[0]]), Color(0.18, 0.11, 0.04), 2.0, true)
				draw_rect(Rect2(pm + Vector2(-2.5, 0), Vector2(5, 6)), Color(0.24, 0.14, 0.06))
				_testo_mappa(pm + off, label, Color(1.0, 0.86, 0.55), 13)
			"capanna":
				if label == "":
					draw_rect(Rect2(pm - Vector2(4, 1), Vector2(8, 6)), Color(0.74, 0.54, 0.33))
					draw_colored_polygon(PackedVector2Array([pm + Vector2(-5, -1), pm + Vector2(0, -7), pm + Vector2(5, -1)]), Color(0.86, 0.66, 0.40))
				else:
					draw_rect(Rect2(pm - Vector2(6, 2), Vector2(12, 9)), Color(0.80, 0.58, 0.34))
					draw_colored_polygon(PackedVector2Array([pm + Vector2(-8, -2), pm + Vector2(0, -11), pm + Vector2(8, -2)]), Color(0.95, 0.76, 0.44))
					draw_rect(Rect2(pm + Vector2(-2, 2), Vector2(4, 5)), Color(0.25, 0.15, 0.08))
					_testo_mappa(pm + off, label, Color(1.0, 0.90, 0.62), 14)
			"casa_pastore":
				draw_rect(Rect2(pm - Vector2(6, 2), Vector2(12, 9)), Color(0.72, 0.60, 0.42))
				draw_colored_polygon(PackedVector2Array([pm + Vector2(-8, -2), pm + Vector2(0, -10), pm + Vector2(8, -2)]), Color(0.90, 0.80, 0.55))
				_testo_mappa(pm + off, label, Color(0.96, 0.88, 0.68), 13)
			"domus":
				draw_circle(pm + Vector2(0, -2), 8.0, Color(0.66, 0.55, 0.80))
				draw_rect(Rect2(pm + Vector2(-8, -2), Vector2(16, 9)), Color(0.58, 0.47, 0.72))
				draw_rect(Rect2(pm + Vector2(-2, 1), Vector2(4, 6)), Color(0.16, 0.10, 0.22))
				_testo_mappa(pm + off, label, Color(0.86, 0.78, 1.0), 13)
			"ponte":
				draw_line(pm + Vector2(-9, -4), pm + Vector2(9, -4), Color(0.48, 0.80, 0.98), 3.0, true)
				draw_line(pm + Vector2(-9, 4), pm + Vector2(9, 4), Color(0.48, 0.80, 0.98), 3.0, true)
				draw_line(pm + Vector2(-6, -6), pm + Vector2(-6, 6), Color(0.95, 0.80, 0.45), 2.0)
				draw_line(pm + Vector2(6, -6), pm + Vector2(6, 6), Color(0.95, 0.80, 0.45), 2.0)
				_testo_mappa(pm + off, label, Color(0.72, 0.90, 1.0), 13)
			"pozzo":
				draw_circle(pm, 9.0, Color(0.24, 0.66, 0.92))
				draw_circle(pm, 5.5, Color(0.72, 0.92, 1.0))
				draw_circle(pm, 2.5, Color(0.10, 0.34, 0.62))
				draw_arc(pm, 9.0, 0.0, TAU, 24, Color(0.85, 0.95, 1.0), 2.0, true)
				_testo_mappa(pm + off, label, Color(0.78, 0.94, 1.0), 14)
			"tomba":
				# dolmen / tomba dei giganti
				draw_rect(Rect2(pm + Vector2(-10, -2), Vector2(5, 11)), Color(0.78, 0.72, 0.62))
				draw_rect(Rect2(pm + Vector2(5, -2), Vector2(5, 11)), Color(0.78, 0.72, 0.62))
				draw_rect(Rect2(pm + Vector2(-12, -7), Vector2(24, 6)), Color(0.90, 0.84, 0.72))
				draw_polyline(PackedVector2Array([pm + Vector2(-12, -7), pm + Vector2(12, -7), pm + Vector2(12, -1), pm + Vector2(-12, -1), pm + Vector2(-12, -7)]), Color(0.20, 0.16, 0.10), 1.8, true)
				_testo_mappa(pm + off, label, Color(0.94, 0.88, 0.76), 13)
			"fonte":
				draw_circle(pm, 5.5, Color(0.36, 0.78, 0.95))
				draw_circle(pm + Vector2(-1.5, -1.5), 2.0, Color(0.85, 0.97, 1.0))
				draw_arc(pm, 5.5, 0.0, TAU, 16, Color(0.08, 0.28, 0.40), 1.6, true)
				if label != "":
					_testo_mappa(pm + off, label, Color(0.74, 0.92, 1.0), 11)
			"guida":
				draw_circle(pm, 4.5, Color(1.0, 0.88, 0.42))
				draw_arc(pm, 6.5, 0.0, TAU, 16, Color(0.20, 0.14, 0.04), 1.5, true)

	# Punto luminoso dell'obiettivo corrente della missione giocata.
	var ob_pos := ottieni_obiettivo_posizione()
	if ob_pos != Vector2.INF:
		var pob := _p2(ob_pos)
		var pul_ob := 0.5 + 0.5 * sin(_fase * 5.0)
		draw_circle(pob, 27.0 + 8.0 * pul_ob, Color(1.0, 0.84, 0.20, 0.10 + 0.12 * pul_ob))
		draw_circle(pob, 18.0 + 5.0 * pul_ob, Color(1.0, 0.88, 0.25, 0.18 + 0.18 * pul_ob))
		draw_arc(pob, 15.0 + 4.0 * pul_ob, 0.0, TAU, 30, Color(1.0, 0.95, 0.55, 0.60 + 0.38 * pul_ob), 2.6, true)
		for k in range(8):
			var a_ob := TAU * float(k) / 8.0 + _fase * 0.7
			var dir_ob := Vector2(cos(a_ob), sin(a_ob))
			var r0_ob := 21.0 + 4.0 * pul_ob
			var r1_ob := r0_ob + (6.0 if k % 2 == 0 else 3.5)
			draw_line(pob + dir_ob * r0_ob, pob + dir_ob * r1_ob, Color(1.0, 0.93, 0.48, 0.55 + 0.40 * pul_ob), 2.0, true)
		var rb_ob := 8.0 + 1.6 * pul_ob
		draw_colored_polygon(PackedVector2Array([
			pob + Vector2(0.0, -rb_ob), pob + Vector2(rb_ob * 0.68, 0.0),
			pob + Vector2(0.0, rb_ob), pob + Vector2(-rb_ob * 0.68, 0.0),
		]), Color(1.0, 0.95, 0.55))
		draw_circle(pob, 3.2, Color(1.0, 1.0, 0.92))
		_testo_mappa(pob + Vector2(22.0, -16.0), "OBIETTIVO", Color(1.0, 0.95, 0.62), 12)

	# giocatore (posizione e direzione)
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl != null:
		var pf := _p(pl.global_position.x, pl.global_position.z)
		var yaw := 0.0
		if "yaw" in pl:
			yaw = float(pl.get("yaw"))
		var dir := Vector2(-sin(yaw), -cos(yaw))
		var perp := Vector2(-dir.y, dir.x)
		var vert := PackedVector2Array([pf + dir * 12.0, pf - dir * 6.0 + perp * 7.0, pf - dir * 2.0, pf - dir * 6.0 - perp * 7.0])
		draw_circle(pf, 12.0, Color(0.25, 1.0, 0.55, 0.22))
		draw_arc(pf, 12.0, 0.0, TAU, 26, Color(0.55, 1.0, 0.75, 0.95), 2.0, true)
		draw_colored_polygon(vert, Color(0.45, 1.0, 0.65))
		draw_polyline(PackedVector2Array([vert[0], vert[1], vert[2], vert[3], vert[0]]), Color(0.04, 0.18, 0.10), 2.0, true)
		_testo_mappa(pf + Vector2(15, 7), "Tu sei qui", Color(0.78, 1.0, 0.88), 15, 5)

	# cornice e indicazione missione in alto a sinistra nella mappa
	if missione_attiva:
		var pul := 0.6 + 0.4 * sin(_fase * 4.4)
		_testo_mappa(Vector2(18, 26), "Obiettivi Missione 1: cerchi lampeggianti", Color(1.0, 0.86, 0.36, pul), 14)
	else:
		_testo_mappa(Vector2(18, 26), "Mappa di " + String(zona["nome"]) + " · area selezionata", Color(0.92, 0.88, 0.72), 14)
