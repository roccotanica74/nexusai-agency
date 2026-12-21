class_name QuestObjective
extends Resource

## Singolo obiettivo di una missione, configurabile da Inspector/.tres.
## type: "goal", "solve_puzzle", "light", "collect_tool", "checkpoint",
## "inspect", "talk", "deliver" (le altre tipologie si aggiungono via codice).

@export var id: String = ""
@export var type: String = ""
@export var target_id: String = ""
@export_multiline var description: String = ""
@export var required: int = 1
@export var optional: bool = false
