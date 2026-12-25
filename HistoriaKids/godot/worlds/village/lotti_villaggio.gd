extends Node3D

## Gestore dei primi lotti acquistabili attorno al villaggio.
## Riusa i modelli già presenti: Capanna del Capotribù, Casa del pastore,
## Nuraghe. Le posizioni sono validate con la griglia di occupazione del
## villaggio prima di essere marcate come occupate.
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
		"description": "Fattoria vicina al centro del villaggio, con casa del pastore.",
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
		"name": "Casa del pastore del sole",
		"description": "Casa del pastore con interno visitabile, vicino al villaggio.",
		"pos": Vector3(24.0, 0.0, -14.0),
		"rot": 90.0,
		"radius": 6.0,
	},
	{
		"code": "DEMO-C02",
		"category": "house",
		"name": "Casa del pastore degli ulivi",
		"description": "Casa del pastore con interno visitabile, affacciata sulla campagna.",
		"pos": Vector3(-30.0, 0.0, 32.0),
		"rot": 0.0,
		"radius": 6.0,
	},
	{
		"code": "DEMO-N01",
		"category": "nuraghe",
		"name": "Nuraghe della collina",
		"description": "Nuraghe monotorre acquisibile come proprietà.",
		"pos": Vector3(30.0, 0.0, 20.0),
		"rot": 135.0,
		"radius": 4.5,
	},
]

var village: Node3D = null


func _ready() -> void:
	for definizione in LOTTI:
		_crea_lotto(definizione)


func _crea_lotto(definizione: Dictionary) -> void:
	var code := str(definizione["code"])
	var pos: Vector3 = definizione["pos"]
	var radius := float(definizione["radius"])
	if village != null and village.has_method("_libero"):
		if not bool(village.call("_libero", pos.x, pos.z, radius)):
			push_error("Lotto %s: area occupata vicino a %s" % [code, str(pos)])
			return
	if village != null and village.has_method("_occupa"):
		village.call("_occupa", pos, radius)

	var category := str(definizione["category"])
	var lot: Node3D
	var variant := category
	match category:
		"hut":
			lot = CAPANNA_LOTTO.new() as Node3D
			variant = "capanna_capotribu"
		"workshop":
			lot = CAPANNA_LOTTO.new() as Node3D
			variant = "capanna_capotribu"
		"house":
			lot = CASA_LOTTO.new() as Node3D
			variant = "casa_pastore"
		"farm":
			lot = CASA_LOTTO.new() as Node3D
			variant = "casa_pastore"
		"nuraghe":
			lot = _crea_nuraghe_lotto(definizione) as Node3D
		_:
			lot = Node3D.new()
	lot.name = "Lotto_" + code
	lot.position = pos
	lot.rotation_degrees.y = float(definizione["rot"])
	lot.set_meta("slot_code", code)
	lot.set_meta("category", category)
	lot.set_meta("model_variant", variant)
	lot.set_meta("price_coins", calcola_prezzo(category, pos))
	add_child(lot)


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
