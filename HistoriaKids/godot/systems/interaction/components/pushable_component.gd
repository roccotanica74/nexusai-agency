class_name PushableComponent
extends Node

## Componente di spinta: l'oggetto puo' essere spinto camminando verso di esso
## dopo averlo afferrato. Configurabile dall'Inspector.

@export var max_weight: float = 80.0
@export var speed_factor: float = 1.0


func puo_spingere(peso: float) -> bool:
	return peso <= max_weight
