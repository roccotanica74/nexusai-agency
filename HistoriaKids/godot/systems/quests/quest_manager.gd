extends Node

## Quest Manager (autoload "Quests"): missioni data-driven con prerequisiti,
## obiettivi, ricompense, stato persistente in GameState e eventi di gioco.
## Predisposto per futura sincronizzazione multiplayer (stato serializzabile).

signal quest_accepted(quest_id: String)
signal quest_progressed(quest_id: String, objective_id: String)
signal quest_completed(quest_id: String)

var quests: Dictionary = {}


func _ready() -> void:
	for q in QuestCatalog.ALL:
		var qd := q as QuestData
		if qd != null:
			quests[qd.id] = qd


func get_quest(id: String) -> QuestData:
	if quests.has(id):
		return quests[id] as QuestData
	var q := QuestCatalog.get_quest(id)
	if q != null:
		quests[id] = q
	return q


func is_active(id: String) -> bool:
	return GameState.is_quest_active(id)


func is_completed(id: String) -> bool:
	return GameState.is_quest_completed(id)


func can_accept(id: String) -> bool:
	var q := get_quest(id)
	if q == null:
		return false
	if is_active(id) or is_completed(id):
		return false
	for pre in q.prerequisites:
		if not GameState.is_quest_completed(str(pre)):
			return false
	return true


func accept(id: String) -> bool:
	if not can_accept(id):
		return false
	var q := get_quest(id)
	if q == null:
		return false
	GameState.active_quests.append(id)
	if not GameState.quest_progress.has(id):
		var prog: Dictionary = {}
		for obj in q.objectives:
			var o := obj as QuestObjective
			if o != null:
				prog[o.id] = 0
		GameState.quest_progress[id] = prog
	GameState.quest_changed.emit()
	quest_accepted.emit(id)
	AudioManager.play_sfx("quest_accept", -2.0)
	if Ui != null:
		Ui.show_toast("Missione accettata: " + q.title)
	return true


func get_progress(id: String, objective_id: String) -> int:
	if not GameState.quest_progress.has(id):
		return 0
	var prog = GameState.quest_progress[id]
	if typeof(prog) != TYPE_DICTIONARY:
		return 0
	return int((prog as Dictionary).get(objective_id, 0))


func get_quest_progress_text(id: String) -> String:
	var q := get_quest(id)
	if q == null:
		return ""
	var righe: Array[String] = []
	for obj in q.objectives:
		var o := obj as QuestObjective
		if o == null:
			continue
		var p := get_progress(id, o.id)
		var fatto := p >= o.required
		var segno := "[x]" if fatto else "[ ]"
		var opt := " (facoltativo)" if o.optional else ""
		righe.append("%s %s%s" % [segno, o.description, opt])
	return "\n".join(righe)


func notify_event(type: String, target_id: String = "", amount: int = 1) -> void:
	for id_v in GameState.active_quests.duplicate():
		var id := str(id_v)
		var q := get_quest(id)
		if q == null:
			continue
		if not GameState.quest_progress.has(id) or typeof(GameState.quest_progress[id]) != TYPE_DICTIONARY:
			GameState.quest_progress[id] = {}
		var prog: Dictionary = GameState.quest_progress[id]
		var changed := false
		for obj in q.objectives:
			var o := obj as QuestObjective
			if o == null:
				continue
			if o.type != type:
				continue
			if o.target_id != "" and o.target_id != target_id:
				continue
			var cur := int(prog.get(o.id, 0))
			if cur < o.required:
				var nuovo := mini(cur + amount, o.required)
				prog[o.id] = nuovo
				changed = true
				quest_progressed.emit(id, o.id)
				AudioManager.play_sfx("quest_progress", -4.0)
				if Ui != null:
					if nuovo >= o.required:
						Ui.show_toast("Obiettivo completato: " + o.description)
					else:
						Ui.show_toast("Progresso missione %s: %d/%d" % [q.title, nuovo, o.required])
		if changed:
			evaluate(id)


func evaluate(id: String) -> bool:
	var q := get_quest(id)
	if q == null or not is_active(id):
		return false
	var tutti := true
	for obj in q.objectives:
		var o := obj as QuestObjective
		if o == null or o.optional:
			continue
		if get_progress(id, o.id) < o.required:
			tutti = false
			break
	if tutti:
		return _complete(id)
	return false


func _complete(id: String) -> bool:
	var q := get_quest(id)
	if q == null:
		return false
	if not GameState.complete_quest(id, q.reward_xp):
		return false
	GameState.active_quests.erase(id)
	if q.reward_tool != "":
		if GameState.add_tool(q.reward_tool) and Ui != null:
			Ui.show_toast("Strumento sbloccato: " + ToolCatalog.display_name(q.reward_tool))
	if q.reward_content != "":
		var nuova_scheda := GameState.discover_content(q.reward_content)
		if nuova_scheda and Ui != null:
			Ui.show_toast("Nuova scheda enciclopedica sbloccata")
	if q.main_quest:
		if GameState.unlock_chapter("capitolo_1", ProgressionRules.points_for("capitolo")):
			AudioManager.play_sfx("chapter", -2.0)
			if Ui != null:
				Ui.show_toast("Capitolo completato: Il torrente e il nuraghe (+%d XP)" % ProgressionRules.points_for("capitolo"))
	GameState.quest_changed.emit()
	AudioManager.play_sfx("quest_complete", -1.0)
	AudioManager.play_music_stinger("ricompensa")
	if Ui != null:
		Ui.show_toast("Missione completata: " + q.title + " (+%d XP)" % q.reward_xp)
	quest_completed.emit(id)
	return true


func reset_all() -> void:
	GameState.active_quests = []
	GameState.completed_quests = []
	GameState.quest_progress = {}
	GameState.quest_changed.emit()
