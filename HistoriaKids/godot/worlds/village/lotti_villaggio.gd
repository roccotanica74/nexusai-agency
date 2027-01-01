extends Node3D

## Gestore dei primi lotti acquistabili attorno al villaggio.
## Ogni lotto nasce come segnaposto; quando il backend restituisce una
## proprietà approvata, viene costruito l'edificio corrispondente riusando
## i modelli esistenti (Capanna del Capotribù, Casa del Pastore, Nuraghe).
## I prezzi di bottega e fattoria dipendono dalla distanza dal centro piazza.

const CAPANNA_LOTTO := preload("res://worlds/village/lotti/lotto_capanna.gd")
const CASA_LOTTO := preload("res://worlds/village/lotti/lotto_casa.gd")
const NURAGHE_SCENE := preload("res://assets/models/Nuraghe_v01.glb")

const CENTRO_VILLAGGIO := Vector3(-10.0, 0.0, 0.5)
const DISTANZA_VICINA := 15.0
const DISTANZA_LONTANA := 70.0
const PREZZO_BOTTEGA_MAX := 2500
const PREZZO_BOTTEGA_MIN := 800
const PREZZO_FATTORIA_MAX := 1800
const PREZZO_FATTORIA_MIN := 600
const PREZZO_CAPANNA := 500
const PREZZO_CASA := 900
const PREZZO_NURAGHE := 2500
const RAGGIO_VISITA := 8.5

## Codici allineati alla tabella world_slots del portale.
const LOTTI := [
	{
		"code": "DEMO-W01",
		"category": "workshop",
		"name": "Bottega dell'artigiano",
		"description": "Bottega vicina alla piazza del villaggio, con base di capanna nuragica.",
		"pos": Vector3(-24.0, 0.0, 8.0),
		"rot": 25.0,
		"radius": 5.0,
	},
	{
		"code": "DEMO-F01",
		"category": "farm",
		"name": "Fattoria del sole",
		"description": "Fattoria vicina al centro del villaggio, con Casa del Pastore.",
		"pos": Vector3(14.0, 0.0, 2.0),
		"rot": 90.0,
		"radius": 5.5,
	},
	{
		"code": "DEMO-F02",
		"category": "farm",
		"name": "Fattoria delle spighe",
		"description": "Fattoria più lontana dal centro, tra i campi attorno al villaggio.",
		"pos": Vector3(38.0, 0.0, 2.0),
		"rot": 270.0,
		"radius": 5.5,
	},
	{
		"code": "DEMO-H01",
		"category": "hut",
		"name": "Capanna degli ulivi",
		"description": "Capanna con base della Capanna del Capotribù e interno visitabile.",
		"pos": Vector3(-12.0, 0.0, 20.0),
		"rot": 180.0,
		"radius": 5.0,
	},
	{
		"code": "DEMO-H02",
		"category": "hut",
		"name": "Capanna del sentiero",
		"description": "Capanna affacciata sul sentiero, con base della Capanna del Capotribù.",
		"pos": Vector3(-32.0, 0.0, -12.0),
		"rot": 60.0,
		"radius": 5.0,
	},
	{
		"code": "DEMO-C01",
		"category": "house",
		"name": "Casa del Pastore del sole",
		"description": "Casa del Pastore con interno visitabile, vicino al villaggio.",
		"pos": Vector3(24.0, 0.0, -14.0),
		"rot": 90.0,
		"radius": 6.0,
	},
	{
		"code": "DEMO-C02",
		"category": "house",
		"name": "Casa del Pastore degli ulivi",
		"description": "Casa del Pastore con interno visitabile, affacciata sulla campagna.",
		"pos": Vector3(-30.0, 0.0, 32.0),
		"rot": 0.0,
		"radius": 6.0,
	},
	{
		"code": "DEMO-N01",
		"category": "nuraghe",
		"name": "Nuraghe della collina",
		"description": "Nuraghe Monotorre 1 acquisibile come proprietà.",
		"pos": Vector3(30.0, 0.0, 20.0),
		"rot": 135.0,
		"radius": 4.5,
	},
]

var village: Node3D = null
var _slot_nodes: Dictionary = {}
var _defs_by_code: Dictionary = {}
var _built: Dictionary = {}
var _property_by_slot: Dictionary = {}
var _presence_nodes: Dictionary = {}
var _visit_requested: Dictionary = {}
var _visit_timer := 0.0
var _player: Node3D = null


func _ready() -> void:
	for definizione in LOTTI:
		_defs_by_code[str(definizione["code"])] = definizione
		_prepara_slot(definizione)
	var online := get_node_or_null("/root/Online")
	if online != null:
		if online.has_signal("properties_updated"):
			online.connect("properties_updated", _on_properties_updated)
		var cached = online.get("world_properties")
		if typeof(cached) == TYPE_ARRAY and not (cached as Array).is_empty():
			applica_proprieta(cached as Array)


func _prepara_slot(definizione: Dictionary) -> void:
	var code := str(definizione["code"])
	var pos: Vector3 = definizione["pos"]
	var radius := float(definizione["radius"])
	if village != null and village.has_method("_libero"):
		if not bool(village.call("_libero", pos.x, pos.z, radius)):
			push_error("Lotto %s: area occupata vicino a %s" % [code, str(pos)])
			return
	if village != null and village.has_method("_occupa"):
		village.call("_occupa", pos, radius)
	var slot := Node3D.new()
	slot.name = "Lotto_" + code
	slot.position = pos
	slot.rotation_degrees.y = float(definizione["rot"])
	slot.set_meta("slot_code", code)
	slot.set_meta("category", str(definizione["category"]))
	slot.set_meta("price_coins", calcola_prezzo(str(definizione["category"]), pos))
	add_child(slot)
	_slot_nodes[code] = slot
	_crea_marcatore(slot, definizione)


func _on_properties_updated(properties: Array) -> void:
	applica_proprieta(properties)


func posizione_partenza_proprietario() -> Dictionary:
	# Se il giocatore possiede una proprietà approvata, parte davanti all'edificio.
	var online := get_node_or_null("/root/Online")
	if online == null or not bool(online.get("logged_in")):
		return {}
	var proprie = online.get("own_properties")
	if typeof(proprie) != TYPE_ARRAY:
		return {}
	for voce in proprie:
		if typeof(voce) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = voce
		if str(d.get("status", "")) != "approved":
			continue
		var code := str(d.get("slot_code", ""))
		if not _slot_nodes.has(code):
			continue
		var slot: Node3D = _slot_nodes[code]
		var front := slot.global_transform.basis.z.normalized()
		var spawn := slot.global_position + front * 7.2
		spawn.y = 1.0
		return {"pos": spawn, "yaw": atan2(front.x, front.z)}
	return {}


func applica_proprieta(properties: Array) -> void:
	var per_slot := {}
	for voce in properties:
		if typeof(voce) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = voce
		var slot_code := str(d.get("slot_code", ""))
		if slot_code != "":
			per_slot[slot_code] = d
	for code in _slot_nodes.keys():
		var slot: Node3D = _slot_nodes[code]
		if per_slot.has(code):
			var proprieta: Dictionary = per_slot[code]
			if not _built.has(code):
				var marker := slot.get_node_or_null("MarcatoreLotto")
				if marker != null:
					marker.queue_free()
				var definizione: Dictionary = _defs_by_code[code]
				var edificio := _crea_edificio_lotto(definizione)
				slot.add_child(edificio)
				_built[code] = edificio
				_presence_nodes[code] = _crea_luce_presenza(slot)
			_property_by_slot[code] = proprieta
			slot.set_meta("property_id", str(proprieta.get("property_id", "")))
			slot.set_meta("display_name", str(proprieta.get("display_name", "")))
			_aggiorna_luce_presenza(code, bool(proprieta.get("online", false)))
		else:
			if _built.has(code):
				var old: Node3D = _built[code]
				old.queue_free()
				_built.erase(code)
				_presence_nodes.erase(code)
				_property_by_slot.erase(code)
				var definizione_ripristino: Dictionary = _defs_by_code[code]
				_crea_marcatore(slot, definizione_ripristino)


func _crea_edificio_lotto(definizione: Dictionary) -> Node3D:
	var category := str(definizione["category"])
	var variant := category
	var edificio: Node3D
	match category:
		"hut", "workshop":
			edificio = CAPANNA_LOTTO.new() as Node3D
			variant = "capanna_capotribu"
		"house", "farm":
			edificio = CASA_LOTTO.new() as Node3D
			variant = "casa_pastore"
		"nuraghe":
			edificio = _crea_nuraghe_lotto(definizione)
		_:
			edificio = Node3D.new()
	edificio.name = "Edificio"
	edificio.set_meta("slot_code", str(definizione["code"]))
	edificio.set_meta("category", category)
	edificio.set_meta("model_variant", variant)
	return edificio


func _crea_nuraghe_lotto(definizione: Dictionary) -> Node3D:
	var corpo := StaticBody3D.new()
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	var modello := NURAGHE_SCENE.instantiate() as Node3D
	modello.name = "Modello"
	corpo.add_child(modello)
	var forma := CylinderShape3D.new()
	forma.radius = 2.8
	forma.height = 8.5
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(0.0, 4.25, 0.0)
	corpo.add_child(col)
	corpo.set_meta("slot_code", str(definizione["code"]))
	return corpo


func _crea_marcatore(slot: Node3D, definizione: Dictionary) -> void:
	if slot.get_node_or_null("MarcatoreLotto") != null:
		return
	var marker := Node3D.new()
	marker.name = "MarcatoreLotto"
	var legno := StandardMaterial3D.new()
	legno.albedo_color = Color(0.38, 0.25, 0.14)
	legno.roughness = 0.9
	var palo := MeshInstance3D.new()
	palo.name = "Palo"
	var palo_mesh := BoxMesh.new()
	palo_mesh.size = Vector3(0.14, 2.1, 0.14)
	palo.mesh = palo_mesh
	palo.material_override = legno
	palo.position = Vector3(0.0, 1.05, 0.0)
	marker.add_child(palo)
	var cartello := MeshInstance3D.new()
	cartello.name = "Cartello"
	var cartello_mesh := BoxMesh.new()
	cartello_mesh.size = Vector3(2.8, 0.95, 0.08)
	cartello.mesh = cartello_mesh
	cartello.material_override = legno
	cartello.position = Vector3(0.0, 2.0, 0.0)
	marker.add_child(cartello)
	var testo := Label3D.new()
	testo.name = "Testo"
	testo.text = "%s\n%d monete" % [str(definizione["name"]), calcola_prezzo(str(definizione["category"]), definizione["pos"])]
	testo.font_size = 64
	testo.pixel_size = 0.0038
	testo.modulate = Color(1.0, 0.94, 0.72)
	testo.outline_modulate = Color(0.08, 0.05, 0.03)
	testo.outline_size = 12
	testo.position = Vector3(0.0, 2.0, 0.09)
	testo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	testo.no_depth_test = true
	testo.shaded = false
	testo.double_sided = true
	testo.render_priority = 2
	testo.outline_render_priority = 1
	marker.add_child(testo)
	slot.add_child(marker)


func _crea_luce_presenza(slot: Node3D) -> Dictionary:
	var luce := OmniLight3D.new()
	luce.name = "LucePresenza"
	luce.position = Vector3(0.0, 2.8, 4.2)
	luce.light_color = Color(1.0, 0.78, 0.45)
	luce.light_energy = 1.1
	luce.omni_range = 7.0
	luce.shadow_enabled = false
	luce.visible = false
	slot.add_child(luce)
	var sfera := MeshInstance3D.new()
	sfera.name = "LumePresenza"
	var mesh := SphereMesh.new()
	mesh.radius = 0.13
	mesh.height = 0.26
	sfera.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.78, 0.35)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.72, 0.30)
	mat.emission_energy_multiplier = 2.5
	sfera.material_override = mat
	sfera.position = Vector3(0.0, 2.35, 4.1)
	sfera.visible = false
	slot.add_child(sfera)
	return {"luce": luce, "sfera": sfera}


func _aggiorna_luce_presenza(code: String, online_flag: bool) -> void:
	if not _presence_nodes.has(code):
		return
	var n: Dictionary = _presence_nodes[code]
	var luce = n.get("luce")
	var sfera = n.get("sfera")
	if luce is Node3D:
		(luce as Node3D).visible = online_flag
	if sfera is Node3D:
		(sfera as Node3D).visible = online_flag


func _process(delta: float) -> void:
	if village == null or not is_instance_valid(village):
		return
	if _player == null or not is_instance_valid(_player):
		_player = village.get("_player") as Node3D
	if _player == null:
		return
	_visit_timer -= delta
	if _visit_timer > 0.0:
		return
	_visit_timer = 0.5
	var online := get_node_or_null("/root/Online")
	if online == null or not bool(online.get("logged_in")):
		return
	for code in _property_by_slot.keys():
		var proprieta: Dictionary = _property_by_slot[code]
		var property_id := str(proprieta.get("property_id", ""))
		if property_id == "" or _visit_requested.has(property_id):
			continue
		var slot = _slot_nodes.get(code)
		if not (slot is Node3D):
			continue
		var gp: Vector3 = (slot as Node3D).global_position
		var pp := _player.global_position
		if Vector2(pp.x - gp.x, pp.z - gp.z).length() <= RAGGIO_VISITA:
			_visit_requested[property_id] = true
			_invia_visita(online, property_id)


func _invia_visita(online: Node, property_id: String) -> void:
	await online.track_property_visit(property_id)


static func distanza_dal_centro(pos: Vector3) -> float:
	return Vector2(pos.x - CENTRO_VILLAGGIO.x, pos.z - CENTRO_VILLAGGIO.z).length()


static func calcola_prezzo(category: String, pos: Vector3) -> int:
	match category:
		"workshop":
			return _prezzo_lineare(pos, PREZZO_BOTTEGA_MAX, PREZZO_BOTTEGA_MIN)
		"farm":
			return _prezzo_lineare(pos, PREZZO_FATTORIA_MAX, PREZZO_FATTORIA_MIN)
		"hut":
			return PREZZO_CAPANNA
		"house":
			return PREZZO_CASA
		"nuraghe":
			return PREZZO_NURAGHE
		_:
			return 0


static func _prezzo_lineare(pos: Vector3, prezzo_max: int, prezzo_min: int) -> int:
	var distanza := distanza_dal_centro(pos)
	var t := clampf((distanza - DISTANZA_VICINA) / (DISTANZA_LONTANA - DISTANZA_VICINA), 0.0, 1.0)
	var valore := float(prezzo_max) - t * float(prezzo_max - prezzo_min)
	return int(round(valore / 50.0)) * 50
