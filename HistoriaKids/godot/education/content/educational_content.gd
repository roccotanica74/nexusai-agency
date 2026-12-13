class_name EducationalContent
extends Resource

## Contenuto educativo riutilizzabile da NPC ed enciclopedia.

@export var id: String = ""
@export var title: String = ""
@export var category: String = ""
@export var thumbnail: Texture2D
@export_multiline var description: String = ""
@export var narrator_id: String = ""
@export var narration_audio: AudioStream
@export_multiline var subtitles: String = ""
@export var images: Array[Texture2D] = []
@export var model_scene: PackedScene
@export var video: String = ""
@export_multiline var source_references: String = ""
@export var historical_period: String = ""
@export var area_id: String = "village"
