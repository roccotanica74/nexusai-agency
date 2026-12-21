class_name CarryableComponent
extends Node

## Componente di trasporto: abilita un InteractiveProp a essere raccolto
## e portato davanti al giocatore. Configurabile dall'Inspector.

@export var max_weight: float = 30.0
@export var carry_distance: float = 0.78
@export var carry_height: float = 1.05


func puo_trasportare(peso: float) -> bool:
	return peso <= max_weight
