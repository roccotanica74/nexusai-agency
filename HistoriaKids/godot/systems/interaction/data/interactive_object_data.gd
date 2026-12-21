class_name InteractiveObjectData
extends Resource

## Descrizione dichiarativa di un oggetto interattivo fisico.
## Le proprieta' determinano il comportamento tramite i componenti generici:
## non serve uno script dedicato per ogni modello.

@export var id: String = ""
@export var display_name: String = "Oggetto"
@export var material_type: String = "legno"
@export var weight: float = 5.0
@export var carryable: bool = false
@export var pushable: bool = false
@export var pullable: bool = false
@export var floating: bool = false
@export var flammable: bool = false
@export var climbable: bool = false
@export var inspectable: bool = false
@export var interaction_radius: float = 0.9
@export_multiline var description: String = ""
