class_name ToolCatalog
extends RefCounted

## Catalogo degli strumenti del giocatore, con icone UI e modelli GLB.
## "implemented" indica gli strumenti con un uso contestuale gia' operativo;
## gli altri sono gia' raccoglibili/equipaggiabili e pronti per le fasi successive.

const TOOLS := {
	"torcia": {
		"name": "Torcia",
		"description": "Illumina gli ambienti bui e accende i bracieri.",
		"key": "F",
		"use": "Accendi/spegni con F",
		"icon": "res://assets/icons/strumenti/OBJ010_torch.png",
		"model": "res://assets/models/oggetti/OBJ010_torch.glb",
		"implemented": true,
	},
	"corda": {
		"name": "Corda",
		"description": "Allunga la portata di presa per spingere e trascinare oggetti pesanti.",
		"key": "R",
		"use": "Presa a distanza maggiore",
		"icon": "res://assets/icons/strumenti/OBJ002_rope.png",
		"model": "res://assets/models/oggetti/OBJ002_rope.glb",
		"implemented": true,
	},
	"martello": {
		"name": "Martello",
		"description": "Riparazioni e interazioni artigianali.",
		"key": "R",
		"use": "Uso contestuale in arrivo",
		"icon": "res://assets/icons/strumenti/OBJ005_hammer.png",
		"model": "res://assets/models/oggetti/OBJ005_hammer.glb",
		"implemented": false,
	},
	"ascia": {
		"name": "Ascia",
		"description": "Interazioni con risorse di legno.",
		"key": "R",
		"use": "Uso contestuale in arrivo",
		"icon": "res://assets/icons/strumenti/OBJ006_bronze_axe.png",
		"model": "res://assets/models/oggetti/OBJ006_bronze_axe.glb",
		"implemented": false,
	},
	"vaso": {
		"name": "Vaso",
		"description": "Raccoglie l'acqua dal torrente e puo' spegnere un fuoco.",
		"key": "R",
		"use": "Riempi vicino all'acqua / versa sul fuoco",
		"icon": "res://assets/icons/strumenti/OBJ004_nuragic_vase.png",
		"model": "res://assets/models/oggetti/OBJ004_nuragic_vase.glb",
		"implemented": true,
	},
	"cesta": {
		"name": "Cesta",
		"description": "Trasporto delle risorse.",
		"key": "R",
		"use": "Uso contestuale in arrivo",
		"icon": "res://assets/icons/strumenti/OBJ003_basket.png",
		"model": "res://assets/models/oggetti/OBJ003_basket.glb",
		"implemented": false,
	},
	"tavola": {
		"name": "Tavola",
		"description": "Superamento di ostacoli.",
		"key": "R",
		"use": "Uso contestuale in arrivo",
		"icon": "res://assets/icons/strumenti/OBJ001_wooden_plank.png",
		"model": "res://assets/models/oggetti/OBJ001_wooden_plank.glb",
		"implemented": false,
	},
	"arco": {
		"name": "Arco",
		"description": "Prove di precisione su bersagli: mira e scocca con R.",
		"key": "R",
		"use": "Mira e scocca con R verso un bersaglio",
		"icon": "res://assets/icons/strumenti/OBJ007_bow.png",
		"model": "res://assets/models/oggetti/OBJ007_bow.glb",
		"implemented": true,
	},
	"sacca": {
		"name": "Sacca",
		"description": "Inventario personale.",
		"key": "I",
		"use": "Apre l'inventario",
		"icon": "res://assets/icons/strumenti/OBJ009_pouch.png",
		"model": "res://assets/models/oggetti/OBJ009_pouch.glb",
		"implemented": true,
	},
}


static func get_tool(id: String) -> Dictionary:
	return TOOLS.get(id, {})


static func display_name(id: String) -> String:
	var d: Dictionary = get_tool(id)
	return str(d.get("name", id))


static func exists(id: String) -> bool:
	return TOOLS.has(id)


static func ids() -> Array:
	return TOOLS.keys()


static func icon_path(id: String) -> String:
	var d: Dictionary = get_tool(id)
	return str(d.get("icon", ""))


static func model_path(id: String) -> String:
	var d: Dictionary = get_tool(id)
	return str(d.get("model", ""))
