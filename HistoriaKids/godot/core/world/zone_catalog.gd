class_name ZoneCatalog
extends RefCounted

## Catalogo delle aree di gioco (4 Giudicati sardi, mappa Giudicati_sardi_2.svg).
## Prima di iniziare il giocatore sceglie l'area: si carica solo la sua scena.
## Tutti e quattro i Giudicati (Gallura, Torres, Arborea e Calari) sono
## disponibili e hanno una propria scena dedicata.

const ORDINE := ["gallura", "torres", "arborea", "calari"]

const ZONE := {
	"gallura": {
		"nome": "Gallura",
		"colore": Color(0.36, 0.60, 0.85, 1.0),
		"disponibile": true,
		"stato": "Disponibile",
		"descrizione": "Villaggio, nuraghi, pozzi sacri, tombe, domus, Monte Pulchiana, case del pastore e spiaggia.",
		"scena": "res://worlds/village/village_demo.tscn",
	},
	"torres": {
		"nome": "Torres",
		"colore": Color(0.74, 0.55, 0.90, 1.0),
		"disponibile": true,
		"stato": "Disponibile",
		"descrizione": "Grande montagna con 2 sentieri, 4 domus e Nuraghe Monotorre 1 in vetta.",
		"scena": "res://worlds/torres/torres_demo.tscn",
	},
	"arborea": {
		"nome": "Arborea",
		"colore": Color(0.43, 0.75, 0.38, 1.0),
		"disponibile": true,
		"stato": "Disponibile",
		"descrizione": "Due grandi montagne con sentieri, 8 domus e 2 nuraghi in vetta, insediamento, case del pastore e fonti.",
		"scena": "res://worlds/arborea/arborea_demo.tscn",
	},
	"calari": {
		"nome": "Calari",
		"colore": Color(0.90, 0.65, 0.33, 1.0),
		"disponibile": true,
		"stato": "Disponibile",
		"descrizione": "Monte Calari con sentiero, 2 domus, 2 fonti e Nuraghe Trilobato visitabile in vetta; 2 fuochi e capanna visitabile all'ingresso; Pozzo Sacro Cristina, insediamento e territorio.",
		"scena": "res://worlds/calari/calari_demo.tscn",
	},
}


static func get_zona(id: String) -> Dictionary:
	if ZONE.has(id):
		return ZONE[id]
	return ZONE["gallura"]


static func zone_ordinate() -> Array:
	var out: Array = []
	for id in ORDINE:
		out.append({"id": id, "dati": ZONE[id]})
	return out


static func nome_zona(id: String) -> String:
	return str(get_zona(id).get("nome", "Gallura"))


static func disponibile(id: String) -> bool:
	return bool(get_zona(id).get("disponibile", false))


static func scena_zona(id: String) -> String:
	return str(get_zona(id).get("scena", ""))
