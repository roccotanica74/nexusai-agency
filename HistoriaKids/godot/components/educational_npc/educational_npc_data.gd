class_name EducationalNPCData
extends Resource

## Dati di un personaggio narrante.

@export var id: String = ""
@export var display_name: String = ""
@export var character_model: PackedScene
@export var portrait: Texture2D
@export var idle_animation: String = "idle"
@export var work_animation: String = "work"
@export var talk_animation: String = "talk"
@export var narration_content: EducationalContent
@export var role: String = ""
