class_name Catalog
extends RefCounted

## Catalogo statico dei contenuti disponibili (Fase 1: un'area).

const COLLECTIBLES := [
	preload("res://resources/collectibles/bronzetto.tres"),
	preload("res://resources/collectibles/ceramica.tres"),
	preload("res://resources/collectibles/fuso.tres"),
]

const CONTENT := [
	preload("res://resources/content/nuraghe.tres"),
	preload("res://resources/content/bronzetti.tres"),
	preload("res://resources/content/vita.tres"),
	preload("res://resources/content/playground_acqua.tres"),
]

const AREAS := ["village", "monuments", "coast"]


static func total_collectibles() -> int:
	return COLLECTIBLES.size()


static func total_content() -> int:
	return CONTENT.size()
