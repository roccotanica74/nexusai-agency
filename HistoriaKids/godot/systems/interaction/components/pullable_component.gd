class_name PullableComponent
extends Node

## Componente di trascinamento: l'oggetto puo' essere tirato verso il
## giocatore allontanandosi. Configurabile dall'Inspector.

@export var max_weight: float = 80.0
@export var speed_factor: float = 0.9


func puo_tirare(peso: float) -> bool:
	return peso <= max_weight
