class_name QuestData
extends Resource

## Definizione dati di una missione (Fase 6). Gli obiettivi sono risorse
## QuestObjective; lo stato vivo e' in GameState/Quests.

@export var id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""
@export var area_id: String = "village"
@export var difficulty: String = ""
@export var giver_id: String = ""
@export var giver_name: String = ""
## Suggerimenti progressivi (usati dal tracker HUD e dal dialogo NPC).
@export_multiline var hint1: String = ""
@export_multiline var hint2: String = ""
@export_multiline var hint3: String = ""
@export var badge_id: String = ""
@export var main_quest: bool = true
@export var prerequisites: Array = []
@export var objectives: Array = []
@export var reward_xp: int = 500
@export var reward_tool: String = ""
@export var reward_content: String = ""
@export var educational_content_id: String = ""
@export var single_player: bool = true
@export var multiplayer_shared: bool = false
## Missione principale con stato ordinato e tracker HUD (un obiettivo alla volta).
@export var sequential: bool = false
## Se false, il dialogo di accettazione non elenca in anticipo tutti gli obiettivi.
@export var show_objectives_in_dialogue: bool = true
