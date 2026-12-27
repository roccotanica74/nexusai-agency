extends RefCounted

## Fauna e oggetti comuni per le aree di Torres, Arborea e Calari.
## Replica il comportamento della Gallura:
## - animali lungo il sentiero della montagna: 5 cinghiali, 2 mufloni, 2 cervi;
## - 1 cinghiale aggressivo vicino alla domus "fate" (tocco = -5% energia,
##   cooldown 10 s, torcia accesa o bastone lo allontanano);
## - torcia raccoglibile nella Capanna del Capotribu' e bastone vicino alla
##   prima domus (tipo "inizio");
## - a Calari altri 5 cinghiali aggressivi, ognuno con il proprio giro ad anello
##   fisso attorno al Monte Calari (stessi parametri dei cinghiali notturni
##   della Gallura).

const ANIMALE_CINGHIALE := preload("res://assets/models/animali/ANI003_boar.glb")
const ANIMALE_MUFLONE := preload("res://assets/models/animali/ANI002_mouflon.glb")
const ANIMALE_CERVO := preload("res://assets/models/animali/ANI004_deer.glb")
const FALO := preload("res://worlds/village/falo_nuragico.gd")

## Stesso elenco della montagna di Gallura (t, lato, distanza dal sentiero,
## raggio di vagabondaggio, velocita').
const ANIMALI_MONTAGNA := [
	{"id": "cinghiale", "n": "Cinghiale1", "t": 0.16, "lato": -1.0, "dist": 4.4, "r": 4.2, "v": 0.70, "scena": ANIMALE_CINGHIALE},
	{"id": "cinghiale", "n": "Cinghiale2", "t": 0.30, "lato": 1.0, "dist": 4.0, "r": 3.8, "v": 0.62, "scena": ANIMALE_CINGHIALE},
	{"id": "cinghiale", "n": "Cinghiale3", "t": 0.44, "lato": -1.0, "dist": 4.8, "r": 4.6, "v": 0.74, "scena": ANIMALE_CINGHIALE},
	{"id": "cinghiale", "n": "Cinghiale4", "t": 0.58, "lato": 1.0, "dist": 4.2, "r": 4.0, "v": 0.66, "scena": ANIMALE_CINGHIALE},
	{"id": "cinghiale", "n": "Cinghiale5", "t": 0.71, "lato": -1.0, "dist": 4.6, "r": 4.4, "v": 0.72, "scena": ANIMALE_CINGHIALE},
	{"id": "muflone", "n": "Muflone1", "t": 0.20, "lato": 1.0, "dist": 4.6, "r": 4.0, "v": 0.78, "scena": ANIMALE_MUFLONE},
	{"id": "muflone", "n": "Muflone2", "t": 0.52, "lato": -1.0, "dist": 4.3, "r": 3.6, "v": 0.82, "scena": ANIMALE_MUFLONE},
	{"id": "cervo", "n": "Cervo1", "t": 0.37, "lato": 1.0, "dist": 5.2, "r": 5.0, "v": 0.90, "scena": ANIMALE_CERVO},
	{"id": "cervo", "n": "Cervo2", "t": 0.64, "lato": -1.0, "dist": 4.9, "r": 4.6, "v": 0.86, "scena": ANIMALE_CERVO},
]

## Per Calari: stessi animali, con le t spostate lontano dai 2 fiumi
## (t=0.30 e t=0.65) e dalle piazzole di domus/fonti.
const ANIMALI_MONTAGNA_CALARI := [
	{"id": "cinghiale", "n": "Cinghiale1", "t": 0.16, "lato": -1.0, "dist": 4.4, "r": 4.2, "v": 0.70, "scena": ANIMALE_CINGHIALE},
	{"id": "cinghiale", "n": "Cinghiale2", "t": 0.27, "lato": 1.0, "dist": 4.0, "r": 3.8, "v": 0.62, "scena": ANIMALE_CINGHIALE},
	{"id": "cinghiale", "n": "Cinghiale3", "t": 0.44, "lato": -1.0, "dist": 4.8, "r": 4.6, "v": 0.74, "scena": ANIMALE_CINGHIALE},
	{"id": "cinghiale", "n": "Cinghiale4", "t": 0.60, "lato": 1.0, "dist": 4.2, "r": 4.0, "v": 0.66, "scena": ANIMALE_CINGHIALE},
	{"id": "cinghiale", "n": "Cinghiale5", "t": 0.71, "lato": -1.0, "dist": 4.6, "r": 4.4, "v": 0.72, "scena": ANIMALE_CINGHIALE},
	{"id": "muflone", "n": "Muflone1", "t": 0.12, "lato": 1.0, "dist": 4.6, "r": 4.0, "v": 0.78, "scena": ANIMALE_MUFLONE},
	{"id": "muflone", "n": "Muflone2", "t": 0.52, "lato": -1.0, "dist": 4.3, "r": 3.6, "v": 0.82, "scena": ANIMALE_MUFLONE},
	{"id": "cervo", "n": "Cervo1", "t": 0.34, "lato": 1.0, "dist": 5.2, "r": 5.0, "v": 0.90, "scena": ANIMALE_CERVO},
	{"id": "cervo", "n": "Cervo2", "t": 0.80, "lato": -1.0, "dist": 4.9, "r": 4.6, "v": 0.86, "scena": ANIMALE_CERVO},
]


class TerrenoCalari extends Node:
	## quota del terreno per i cinghiali che girano attorno al Monte Calari:
	## dentro il massiccio segue la mesh, fuori resta sul piano a quota 0.
	var monte: Node = null

	func _altezza_rete(x: float, z: float) -> float:
		return maxf(0.0, float(monte.call("_altezza_rete", x, z)))


static func _pos_animale_montagna(monte: Node3D, sentiero_idx: int, t: float, lato: float, dist: float) -> Vector3:
	var sts = monte.get("sentieri_xz")
	if sts == null or typeof(sts) != TYPE_ARRAY or (sts as Array).is_empty():
		return monte.global_position
	var arr: Array = sts as Array
	var si := clampi(sentiero_idx, 0, arr.size() - 1)
	var s: Array = arr[si] as Array
	if s.size() < 5:
		return monte.global_position
	var idx := clampi(int(round(t * float(s.size() - 1))), 2, s.size() - 3)
	var p: Vector2 = s[idx] as Vector2
	var prev: Vector2 = s[idx - 1] as Vector2
	var nxt: Vector2 = s[idx + 1] as Vector2
	var tx := nxt.x - prev.x
	var tz := nxt.y - prev.y
	var l := sqrt(tx * tx + tz * tz)
	if l < 0.0001:
		l = 1.0
	var nx := tz / l
	var nz := -tx / l
	var x := p.x + nx * lato * dist
	var z := p.y + nz * lato * dist
	var y := float(monte.call("_altezza_rete", x, z))
	return Vector3(x, y + 0.03, z)


static func popola_montagna(monte: Node3D, suffisso: String, elenco: Array = []) -> void:
	# 5 cinghiali, 2 mufloni e 2 cervi lungo il sentiero, come in Gallura.
	# Se la montagna ha 2 sentieri (Arborea), gli animali si distribuiscono su entrambi.
	if monte == null:
		return
	var sts = monte.get("sentieri_xz")
	if sts == null or typeof(sts) != TYPE_ARRAY or (sts as Array).is_empty():
		return
	var arr_s: Array = sts as Array
	var num_sent := maxi(1, arr_s.size())
	var lista: Array = elenco if not elenco.is_empty() else ANIMALI_MONTAGNA
	var idx_anim := 0
	for voce_v in lista:
		var voce: Dictionary = voce_v as Dictionary
		var t := float(voce["t"])
		var si := idx_anim % num_sent
		idx_anim += 1
		var s_arr: Array = arr_s[si] as Array
		var a := AnimalActor.new()
		a.name = "AnimaleMontagna_%s_%s" % [suffisso, String(voce["n"])]
		a.animal_id = String(voce["id"])
		a.model_scene = voce["scena"] as PackedScene
		a.position = _pos_animale_montagna(monte, si, t, float(voce["lato"]), float(voce["dist"]))
		a.rotation.y = fposmod(t * 17.0, TAU)
		a.wander_radius = float(voce["r"])
		a.move_speed = float(voce["v"])
		# Restano sul sentiero e ai bordi, seguono la quota del terreno e
		# reagiscono al passaggio del giocatore allontanandosi un po' e guardandolo.
		a.stay_on_path = true
		a.terrain_node = monte
		a.path_points = s_arr.duplicate()
		a.max_path_distance = 3.2
		a.flee_radius = 4.2
		a.look_distance = 10.0
		a.skittish = 0.7
		a.flee_time_min = 0.9
		a.flee_time_max = 1.5
		var id := String(voce["id"])
		a.run_speed = 2.4 if id == "cinghiale" else (2.8 if id == "muflone" else 3.0)
		monte.add_child(a)


static func aggiungi_cinghiale_domus_fate(monte: Node3D, nome: String = "CinghialeDomusFate") -> AnimalActor:
	# Stesso cinghiale aggressivo della Gallura, vicino alla domus "fate".
	if monte == null:
		return null
	var specs_v = monte.get("domus_specs")
	if specs_v == null or typeof(specs_v) != TYPE_ARRAY:
		return null
	var spec: Dictionary = {}
	for s_v in (specs_v as Array):
		var s: Dictionary = s_v as Dictionary
		if String(s.get("tipo", "")) == "fate":
			spec = s
			break
	if spec.is_empty():
		return null
	var centro := Vector3(float(spec["x"]), float(spec["y"]), float(spec["z"]))
	var front: Vector2 = spec["front"] as Vector2
	var lat := Vector2(front.y, -front.x)
	var dim: Vector3 = spec["dim"] as Vector3
	var pos2 := Vector2(centro.x, centro.z) + front * (dim.z * 0.5 + 3.6) + lat * 2.6
	var yq := float(monte.call("_altezza_rete", pos2.x, pos2.y))
	if yq < -0.05:
		yq = centro.y
	var a := AnimalActor.new()
	a.name = nome
	a.animal_id = "cinghiale"
	a.model_scene = ANIMALE_CINGHIALE
	a.position = Vector3(pos2.x, yq + 0.03, pos2.y)
	a.rotation.y = atan2(-front.x, -front.y) + 0.5
	a.wander_radius = 2.0
	a.move_speed = 0.7
	a.stay_on_path = false
	a.terrain_node = monte
	a.aggressivo = true
	a.danno_energia = 5.0
	a.cooldown_tocco = 10.0
	a.raggio_vista = 16.0
	a.distanza_tocco = 1.25
	a.velocita_attacco = 2.6
	a.distanza_fuga_protetta = 11.0
	monte.add_child(a)
	return a


static func assicura_tavolo_capanna(capanna: Node3D) -> void:
	# Stesso tavolino di legno della capanna di Gallura, a destra entrando.
	if capanna == null or capanna.get_node_or_null("TavoloMissione") != null:
		return
	var tavolo := StaticBody3D.new()
	tavolo.name = "TavoloMissione"
	tavolo.position = Vector3(1.55, 0.0, 0.95)
	tavolo.collision_layer = 1
	tavolo.collision_mask = 0
	tavolo.set_meta("superficie_audio", "legno")
	capanna.add_child(tavolo)
	var legno := StandardMaterial3D.new()
	legno.albedo_color = Color(0.42, 0.28, 0.15)
	legno.roughness = 0.9
	var piano := MeshInstance3D.new()
	piano.name = "Piano"
	var bm := BoxMesh.new()
	bm.size = Vector3(1.25, 0.08, 0.75)
	piano.mesh = bm
	piano.material_override = legno
	piano.position = Vector3(0.0, 0.56, 0.0)
	tavolo.add_child(piano)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.25, 0.55, 0.75)
	cs.shape = bs
	cs.position = Vector3(0.0, 0.275, 0.0)
	tavolo.add_child(cs)
	for sx in [-0.52, 0.52]:
		for sz in [-0.28, 0.28]:
			var gamba := MeshInstance3D.new()
			gamba.name = "Gamba"
			var gm := BoxMesh.new()
			gm.size = Vector3(0.08, 0.52, 0.08)
			gamba.mesh = gm
			gamba.material_override = legno
			gamba.position = Vector3(sx, 0.26, sz)
			tavolo.add_child(gamba)


static func aggiungi_torcia_capanna(capanna: Node3D) -> ToolComponent:
	# Torcia raccoglibile dentro la Capanna del Capotribu', sul tavolo come in Gallura.
	if capanna == null:
		return null
	var esistente := capanna.get_node_or_null("OggettoCapanna_torcia") as ToolComponent
	if esistente != null:
		return esistente
	assicura_tavolo_capanna(capanna)
	var tc := ToolComponent.new()
	tc.name = "OggettoCapanna_torcia"
	tc.tool_id = "torcia"
	tc.display_name = "Torcia"
	tc.position = Vector3(1.27, 0.61, 0.84)
	tc.visual_rotation_deg = Vector3(0.0, 0.0, -8.0)
	tc.area_height = 0.45
	capanna.add_child(tc)
	return tc


static func aggiungi_oggetti_capanna_ingresso(capanna: Node3D) -> void:
	# Capanna visitabile all'ingresso del sentiero di Calari: sul tavolino
	# ci sono il bastone e il pane (pagnotta), raccoglibili con MANO.
	if capanna == null:
		return
	assicura_tavolo_capanna(capanna)
	if capanna.get_node_or_null("BastoneCapannaIngresso") == null:
		var b := ToolComponent.new()
		b.name = "BastoneCapannaIngresso"
		b.tool_id = "bastone"
		b.display_name = "Bastone"
		b.position = Vector3(1.27, 0.61, 0.84)
		b.visual_rotation_deg = Vector3(0.0, 0.0, -12.0)
		b.area_height = 0.45
		capanna.add_child(b)
	if capanna.get_node_or_null("OggettoCapannaIngresso_pane") == null:
		var pane := ToolComponent.new()
		pane.name = "OggettoCapannaIngresso_pane"
		pane.tool_id = "pagnotta"
		pane.display_name = "Pane"
		pane.position = Vector3(1.84, 0.61, 0.86)
		pane.visual_rotation_deg = Vector3(0.0, 25.0, 0.0)
		pane.visual_scale = 0.9
		pane.area_height = 0.45
		capanna.add_child(pane)


static func aggiungi_oggetti_prima_domus(monte: Node3D) -> void:
	# Fuori dalla prima domus di Calari (tipo "inizio"): una torcia raccoglibile
	# e un fuoco sempre acceso accanto all'ingresso (per accendere la torcia).
	if monte == null:
		return
	var specs_v = monte.get("domus_specs")
	if specs_v == null or typeof(specs_v) != TYPE_ARRAY:
		return
	var spec: Dictionary = {}
	for s_v in (specs_v as Array):
		var s: Dictionary = s_v as Dictionary
		if String(s.get("tipo", "")) == "inizio":
			spec = s
			break
	if spec.is_empty():
		return
	var dim: Vector3 = spec["dim"] as Vector3
	var front: Vector2 = spec["front"] as Vector2
	var lat := Vector2(front.y, -front.x)
	var centro := Vector3(float(spec["x"]), float(spec["y"]), float(spec["z"]))
	var porta := Vector2(centro.x, centro.z) + lat * 2.75 + front * (dim.z * 0.5)
	if monte.get_node_or_null("TorciaPrimaDomus") == null:
		var pt := porta + front * 1.5 - lat * 1.5
		var yt := float(monte.call("_altezza_rete", pt.x, pt.y))
		if yt < -0.05:
			yt = centro.y
		var tc := ToolComponent.new()
		tc.name = "TorciaPrimaDomus"
		tc.tool_id = "torcia"
		tc.display_name = "Torcia"
		tc.position = Vector3(pt.x, yt + 0.06, pt.y)
		tc.visual_rotation_deg = Vector3(0.0, 0.0, -8.0)
		tc.area_height = 0.45
		monte.add_child(tc)
	if monte.get_node_or_null("FuocoPrimaDomus") == null:
		var pf := porta + front * 2.7 + lat * 2.1
		var yf := float(monte.call("_altezza_rete", pf.x, pf.y))
		if yf < -0.05:
			yf = centro.y
		var f := FALO.new() as Node3D
		f.name = "FuocoPrimaDomus"
		f.position = Vector3(pf.x, yf + 0.02, pf.y)
		f.set("zona", "calari")
		f.set("sempre_acceso", true)
		f.set("nome_fuoco", "fuoco della prima domus")
		monte.add_child(f)
		f.call("accendi", true)


static func aggiungi_bastone_prima_domus(monte: Node3D, nome: String = "BastonePrimaDomus") -> ToolComponent:
	# Bastone raccoglibile davanti alla prima domus visitabile (tipo "inizio"),
	# stessa posizione relativa usata in Gallura.
	if monte == null:
		return null
	var specs_v = monte.get("domus_specs")
	if specs_v == null or typeof(specs_v) != TYPE_ARRAY:
		return null
	var spec: Dictionary = {}
	for s_v in (specs_v as Array):
		var s: Dictionary = s_v as Dictionary
		if String(s.get("tipo", "")) == "inizio":
			spec = s
			break
	if spec.is_empty():
		return null
	var dim: Vector3 = spec["dim"] as Vector3
	var front: Vector2 = spec["front"] as Vector2
	var rr_lat := Vector2(front.y, -front.x)
	var centro := Vector3(float(spec["x"]), float(spec["y"]), float(spec["z"]))
	var pos := centro + Vector3(rr_lat.x, 0.0, rr_lat.y) * 2.9 + Vector3(front.x, 0.0, front.y) * (dim.z * 0.5 + 1.25)
	var yq := float(monte.call("_altezza_rete", pos.x, pos.z))
	if yq < -0.05:
		yq = centro.y
	pos.y = yq + 0.05
	var tc := ToolComponent.new()
	tc.name = nome
	tc.tool_id = "bastone"
	tc.display_name = "Bastone"
	tc.position = pos
	tc.visual_rotation_deg = Vector3(0.0, 0.0, -12.0)
	tc.area_height = 0.45
	monte.add_child(tc)
	return tc


static func crea_cinghiali_calari(mondo: Node3D, monte: Node3D) -> Array:
	# 5 cinghiali aggressivi in giro per Calari: ognuno segue sempre lo stesso
	# giro ad anello attorno al Monte Calari (stessi parametri dei cinghiali
	# notturni di Gallura, ma sempre presenti).
	var out: Array = []
	if mondo == null or monte == null:
		return out
	var centro_v = monte.get("centro_mappa")
	var centro := Vector2(190.0, 390.0)
	if typeof(centro_v) == TYPE_VECTOR2:
		centro = centro_v as Vector2
	var terr := TerrenoCalari.new()
	terr.name = "TerrenoFaunaCalari"
	terr.monte = monte
	monte.add_child(terr)
	var punti := 120
	for i in range(5):
		var rx := 101.0 + 1.5 * float(i)
		var rz := 76.0 + 1.5 * float(i)
		var fase := TAU * float(i) / 5.0
		var verso := 1.0 if i % 2 == 0 else -1.0
		var percorso: Array = []
		for k in range(punti):
			var ang := fase + verso * TAU * float(k) / float(punti)
			var wob := 1.0 + 0.02 * sin(3.0 * ang + float(i) * 0.7)
			percorso.append(Vector2(centro.x + cos(ang) * rx * wob, centro.y + sin(ang) * rz * wob))
		var p0: Vector2 = percorso[0] as Vector2
		var y0 := maxf(0.0, float(monte.call("_altezza_rete", p0.x, p0.y))) + 0.03
		var c := AnimalActor.new()
		c.name = "CinghialeCalari%d" % (i + 1)
		c.animal_id = "cinghiale"
		c.model_scene = ANIMALE_CINGHIALE
		c.position = Vector3(p0.x, y0, p0.y)
		c.rotation.y = fase + (PI * 0.5 if verso > 0.0 else -PI * 0.5)
		c.wander_radius = 2.0
		c.move_speed = 0.7
		c.graze_probability = 0.0
		c.stay_on_path = false
		c.terrain_node = terr
		c.path_points = percorso
		c.loop_percorso = true
		c.velocita_percorso = 1.15 + 0.07 * float(i % 4)
		c.aggressivo = true
		c.danno_energia = 5.0
		c.cooldown_tocco = 10.0
		c.raggio_vista = 14.0
		c.distanza_tocco = 1.3
		c.velocita_attacco = 2.9
		c.distanza_fuga_protetta = 11.0
		c.run_speed = 3.0
		# Inseguono il giocatore al massimo 5 secondi, poi tornano al loro giro.
		c.tempo_inseguimento_max = 5.0
		c.pausa_dopo_inseguimento = 6.0
		mondo.add_child(c)
		out.append(c)
	return out
