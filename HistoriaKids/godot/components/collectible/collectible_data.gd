class_name CollectibleData
extends Resource

## Dati di un oggetto collezionabile.

@export var id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var category: String = "reperto"
@export var historical_period: String = ""
@export var model_scene: PackedScene
@export var thumbnail: Texture2D
@export var narration_audio: AudioStream
@export var area_id: String = "village"
@export_multiline var source_references: String = ""
