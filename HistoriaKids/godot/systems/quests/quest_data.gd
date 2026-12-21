class_name QuestData
extends Resource

## Definizione dati di una missione (Fase 6). Gli obiettivi sono risorse
## QuestObjective; lo stato vivo e' in GameState/Quests.

@export var id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""
@export var giver_id: String = ""
@export var giver_name: String = ""
@export var main_quest: bool = true
@export var prerequisites: Array = []
@export var objectives: Array = []
@export var reward_xp: int = 500
@export var reward_tool: String = ""
@export var reward_content: String = ""
@export var educational_content_id: String = ""
@export var single_player: bool = true
@export var multiplayer_shared: bool = false
