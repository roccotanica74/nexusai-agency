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
		"description": "Ripara la staccionata rotta del recinto con R.",
		"key": "R",
		"use": "Ripara oggetti vicini con R",
		"icon": "res://assets/icons/strumenti/OBJ005_hammer.png",
		"model": "res://assets/models/oggetti/OBJ005_hammer.glb",
		"implemented": true,
	},
	"ascia": {
		"name": "Ascia",
		"description": "Taglia e raccoglie legna dal ceppo con R.",
		"key": "R",
		"use": "Raccogli legna vicino al ceppo con R",
		"icon": "res://assets/icons/strumenti/OBJ006_bronze_axe.png",
		"model": "res://assets/models/oggetti/OBJ006_bronze_axe.glb",
		"implemented": true,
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
		"description": "Raccoglie il grano dal covone vicino con R.",
		"key": "R",
		"use": "Raccogli grano vicino al covone con R",
		"icon": "res://assets/icons/strumenti/OBJ003_basket.png",
		"model": "res://assets/models/oggetti/OBJ003_basket.glb",
		"implemented": true,
	},
	"tavola": {
		"name": "Tavola",
		"description": "Si posa sul torrente per creare un ponte calpestabile.",
		"key": "R",
		"use": "Posa un ponte vicino al torrente con R",
		"icon": "res://assets/icons/strumenti/OBJ001_wooden_plank.png",
		"model": "res://assets/models/oggetti/OBJ001_wooden_plank.glb",
		"implemented": true,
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
		"description": "Inventario personale: apri l'inventario con R o I.",
		"key": "I",
		"use": "Apre l'inventario (R o I)",
		"icon": "res://assets/icons/strumenti/OBJ009_pouch.png",
		"model": "res://assets/models/oggetti/OBJ009_pouch.glb",
		"implemented": true,
	},
	"bastone": {
		"name": "Bastone",
		"description": "Bastone di legno da cammino per i sentieri di montagna.",
		"key": "R",
		"use": "Appoggialo sul sentiero per camminare in montagna",
		"icon": "res://assets/icons/strumenti/OBJ011_bastone.png",
		"model": "res://assets/models/oggetti/OBJ011_bastone.tscn",
		"implemented": true,
	},
	# cibi della casa del pastore (raccoglibili, servono per dopo)
	"pagnotta": {
		"name": "Pagnotta",
		"description": "Pagnotta rustica di pane: selezionala in Strumenti e inventario per recuperare il 70% di energia.",
		"key": "",
		"use": "Seleziona in inventario: Energia +70%",
		"icon": "res://assets/icons/strumenti/Cibo_pagnotta.png",
		"model": "res://assets/models/cibo/Pagnotta.glb",
		"implemented": false,
		"energia": 70.0,
	},
	"formaggio": {
		"name": "Formaggio",
		"description": "Piccola forma di formaggio rustico-paesano: selezionala in Strumenti e inventario per recuperare il 70% di energia.",
		"key": "",
		"use": "Seleziona in inventario: Energia +70%",
		"icon": "res://assets/icons/strumenti/Cibo_formaggio.png",
		"model": "res://assets/models/cibo/Formaggio.glb",
		"implemented": false,
		"energia": 70.0,
	},
	"banchetto": {
		"name": "Banchetto",
		"description": "Piatto del banchetto rustico mediterraneo in terracotta: selezionalo in Strumenti e inventario per recuperare il 70% di energia.",
		"key": "",
		"use": "Seleziona in inventario: Energia +70%",
		"icon": "res://assets/icons/strumenti/Cibo_banchetto.png",
		"model": "res://assets/models/cibo/Banchetto.glb",
		"implemented": false,
		"energia": 70.0,
	},
	"borraccia": {
		"name": "Borraccia",
		"description": "Borraccia in pelle artigianale rustica: selezionala in Strumenti e inventario per recuperare il 70% di energia.",
		"key": "",
		"use": "Seleziona in inventario: Energia +70%",
		"icon": "res://assets/icons/strumenti/Cibo_borraccia.png",
		"model": "res://assets/models/cibo/Borraccia.glb",
		"implemented": false,
		"energia": 70.0,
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
