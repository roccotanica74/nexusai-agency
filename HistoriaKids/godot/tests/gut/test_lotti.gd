extends GutTest

## Test dei lotti acquistabili: codici, categorie e prezzi in base alla distanza.

const Lotti := preload("res://worlds/village/lotti_villaggio.gd")


func _lotto(code: String) -> Dictionary:
	for definizione in Lotti.LOTTI:
		if str(definizione["code"]) == code:
			return definizione
	return {}


func test_otto_lotti_con_codici_unici() -> void:
	assert_eq(Lotti.LOTTI.size(), 8, "devono esserci 8 lotti iniziali")
	var codici := {}
	for definizione in Lotti.LOTTI:
		var code := str(definizione["code"])
		assert_false(codici.has(code), "codice lotto duplicato: " + code)
		codici[code] = true
		assert_gt(float(definizione["radius"]), 0.0, "raggio mancante per " + code)


func test_categorie_previste() -> void:
	var categorie := {}
	for definizione in Lotti.LOTTI:
		var categoria := str(definizione["category"])
		categorie[categoria] = int(categorie.get(categoria, 0)) + 1
	assert_eq(int(categorie.get("hut", 0)), 2, "devono esserci 2 capanne")
	assert_eq(int(categorie.get("house", 0)), 2, "devono esserci 2 case del pastore")
	assert_eq(int(categorie.get("farm", 0)), 2, "devono esserci 2 fattorie")
	assert_eq(int(categorie.get("workshop", 0)), 1, "deve esserci 1 bottega")
	assert_eq(int(categorie.get("nuraghe", 0)), 1, "deve esserci 1 nuraghe")


func test_prezzi_bottega_e_fattoria_per_distanza() -> void:
	var bottega := _lotto("DEMO-W01")
	var fattoria_vicina := _lotto("DEMO-F01")
	var fattoria_lontana := _lotto("DEMO-F02")
	assert_false(bottega.is_empty(), "bottega mancante")
	assert_false(fattoria_vicina.is_empty(), "fattoria vicina mancante")
	assert_false(fattoria_lontana.is_empty(), "fattoria lontana mancante")
	assert_eq(Lotti.calcola_prezzo("workshop", bottega["pos"]), 2450, "prezzo bottega vicino al centro")
	assert_eq(Lotti.calcola_prezzo("farm", fattoria_vicina["pos"]), 1600, "prezzo fattoria vicina")
	assert_eq(Lotti.calcola_prezzo("farm", fattoria_lontana["pos"]), 1100, "prezzo fattoria lontana")
	assert_gt(
		Lotti.calcola_prezzo("farm", fattoria_vicina["pos"]),
		Lotti.calcola_prezzo("farm", fattoria_lontana["pos"]),
		"la fattoria vicina deve costare più di quella lontana"
	)


func test_prezzi_fissi_case_capanne_nuraghe() -> void:
	var capanna := _lotto("DEMO-H01")
	var casa := _lotto("DEMO-C01")
	var nuraghe := _lotto("DEMO-N01")
	assert_eq(Lotti.calcola_prezzo("hut", capanna["pos"]), 500)
	assert_eq(Lotti.calcola_prezzo("house", casa["pos"]), 900)
	assert_eq(Lotti.calcola_prezzo("nuraghe", nuraghe["pos"]), 2500)
