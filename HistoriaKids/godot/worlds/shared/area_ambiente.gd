class_name AreaAmbiente
extends RefCounted

## Identita' ambientale dei 4 Giudicati: pioggia, musica, ambiente e carattere
## del paesaggio. I valori sono letti da Pioggia, AudioManager e dai mondi.

const DEFAULT := {
	"pioggia_intervallo": 780.0,
	"pioggia_durata": 60.0,
	"musica": "esplorazione",
	"musica_villaggio": "villaggio",
	"ambiente": "prato",
	"nome": "Sardegna",
	"clima": "temperato",
}

const AREE := {
	"gallura": {
		"pioggia_intervallo": 1080.0,   # pioggia rara (~18 min)
		"pioggia_durata": 50.0,
		"musica": "gallura",
		"musica_villaggio": "gallura_villaggio",
		"ambiente": "bosco",
		"nome": "Gallura",
		"clima": "mediterraneo luminoso",
	},
	"torres": {
		"pioggia_intervallo": 420.0,    # pioggia frequente ogni 7 minuti
		"pioggia_durata": 70.0,
		"musica": "torres",
		"musica_villaggio": "torres_villaggio",
		"ambiente": "torrente",
		"nome": "Torres",
		"clima": "bosco umido e piovoso",
	},
	"arborea": {
		"pioggia_intervallo": 660.0,    # pioggia media (~11 min)
		"pioggia_durata": 60.0,
		"musica": "arborea",
		"musica_villaggio": "arborea_villaggio",
		"ambiente": "bosco",
		"nome": "Arborea",
		"clima": "altopiano ventilato d'autunno",
	},
	"calari": {
		"pioggia_intervallo": 780.0,    # pioggia ogni 13 minuti
		"pioggia_durata": 55.0,
		"musica": "calari",
		"musica_villaggio": "calari_villaggio",
		"ambiente": "vento",
		"nome": "Calari",
		"clima": "mesa arida e assolata",
	},
}

const ALIAS := {
	"village": "gallura",
	"visita": "gallura",
	"gallura": "gallura",
	"torres": "torres",
	"arborea": "arborea",
	"calari": "calari",
}


static func chiave(area: String) -> String:
	return str(ALIAS.get(area, ""))


static func per_area(area: String) -> Dictionary:
	var k := chiave(area)
	var out: Dictionary = DEFAULT.duplicate(true)
	if AREE.has(k):
		var d: Dictionary = AREE[k]
		for key in d.keys():
			out[key] = d[key]
	return out


static func intervallo_pioggia(area: String) -> float:
	return float(per_area(area).get("pioggia_intervallo", 780.0))


static func durata_pioggia(area: String) -> float:
	return float(per_area(area).get("pioggia_durata", 60.0))


static func nome(area: String) -> String:
	return str(per_area(area).get("nome", "Sardegna"))
