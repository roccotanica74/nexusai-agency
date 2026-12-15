class_name CharacterVisualData
extends Resource

## Dati visivi di un personaggio giocabile: modello GLB, scala e nomi delle animazioni.
## Aggiungere un personaggio = aggiungere un .tres in resources/characters/ e
## metterlo in PlayerController.CHARACTERS; nessun codice da scrivere.

@export var id: String = ""
@export var display_name: String = ""
@export var model_scene: PackedScene
@export var model_scale: float = 1.0
@export var anim_idle: StringName = &"idle"
@export var anim_walk: StringName = &"walk"
@export var anim_run: StringName = &"run"
@export var anim_jump: StringName = &"jump"
@export var anim_talk: StringName = &"talk"
@export var anim_pickup: StringName = &"pickup"
@export var pickup_duration: float = 0.73
