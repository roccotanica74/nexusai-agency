class_name ToolCatalog
extends RefCounted

## Catalogo degli strumenti del giocatore. Nel primo milestone e' funzionante
## la Torcia; gli altri strumenti sono definiti come contratto per le fasi
## successive (nessun modello o script dedicato richiesto).

const TOOLS := {
	"torcia": {
		"name": "Torcia",
		"description": "Illumina gli ambienti bui e accende i bracieri.",
		"key": "F",
		"implemented": true,
	},
	"corda": {
		"name": "Corda",
		"description": "Trascinamento e interazioni ambientali.",
		"key": "",
		"implemented": false,
	},
	"martello": {
		"name": "Martello",
		"description": "Riparazioni e interazioni artigianali.",
		"key": "",
		"implemented": false,
	},
	"ascia": {
		"name": "Ascia",
		"description": "Interazioni con risorse di legno.",
		"key": "",
		"implemented": false,
	},
	"vaso": {
		"name": "Vaso",
		"description": "Trasporto dell'acqua.",
		"key": "",
		"implemented": false,
	},
	"cesta": {
		"name": "Cesta",
		"description": "Trasporto delle risorse.",
		"key": "",
		"implemented": false,
	},
	"tavola": {
		"name": "Tavola",
		"description": "Superamento di ostacoli.",
		"key": "",
		"implemented": false,
	},
	"arco": {
		"name": "Arco",
		"description": "Prove di precisione su bersagli.",
		"key": "",
		"implemented": false,
	},
	"sacca": {
		"name": "Sacca",
		"description": "Inventario personale.",
		"key": "",
		"implemented": false,
	},
}


static func get_tool(id: String) -> Dictionary:
	return TOOLS.get(id, {})


static func display_name(id: String) -> String:
	var d: Dictionary = get_tool(id)
	return str(d.get("name", id))


static func exists(id: String) -> bool:
	return TOOLS.has(id)
