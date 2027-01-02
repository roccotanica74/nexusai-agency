class_name ObiettivoMissione
extends RefCounted

## Trova l'obiettivo corrente della missione che il giocatore sta giocando
## (o il prossimo incaricato se nessuna missione e' attiva) e la sua posizione
## nel mondo. Usato dalla bussola HUD e dal punto luminoso sulla mappa.


static func corrente() -> Dictionary:
	if Quests == null or GameState == null:
		return {}
	var id := ""
	var tipo := ""
	var target := ""
	var steps: Array = []
	if Quests.is_main_active() and not Quests.is_completed(Quests.MAIN_QUEST_ID):
		id = Quests.MAIN_QUEST_ID
		steps = Quests.get_quest_steps(id)
	else:
		var area := MissioniAree.area_per_zona(GameState.current_area if GameState.current_area != "" else GameState.zona_selezionata)
		for qid_v in MissioniAree.percorso(area):
			if str(qid_v) in GameState.active_quests:
				id = str(qid_v)
				break
		if id == "":
			for qid_v in GameState.active_quests:
				if Quests.get_quest(str(qid_v)) != null:
					id = str(qid_v)
					break
		if id != "":
			steps = Quests.get_quest_steps(id)
		else:
			var prossima := MissioniAree.missione_corrente(area, GameState.completed_quests)
			if prossima != "" and Quests.can_accept(prossima):
				id = prossima
				tipo = "giver"
				target = prossima
	if tipo == "":
		for p_v in steps:
			if not (p_v is Dictionary):
				continue
			var p: Dictionary = p_v as Dictionary
			if bool(p.get("fatto", false)) or bool(p.get("facoltativo", false)):
				continue
			tipo = str(p.get("tipo", ""))
			target = str(p.get("target", ""))
			break
	if id == "" or (tipo == "" and target == ""):
		return {}
	var q := Quests.get_quest(id)
	var titolo := q.title if q != null else id
	return {"id": id, "tipo": tipo, "target": target, "titolo": titolo}


static func posizione(mondo: Node) -> Vector3:
	var ob := corrente()
	if ob.is_empty() or mondo == null:
		return Vector3.INF
	var n := trova_nodo(mondo, str(ob.get("tipo", "")), str(ob.get("target", "")))
	if n == null or not is_instance_valid(n):
		return Vector3.INF
	return n.global_position


static func trova_nodo(mondo: Node, tipo: String, target: String) -> Node3D:
	if mondo == null:
		return null
	if tipo == "guida" or target.begins_with("main_"):
		return _trova_main(mondo, target)
	if tipo == "giver":
		var tree := mondo.get_tree()
		if tree != null:
			for n_v in tree.get_nodes_in_group("guida_npc"):
				var npc := n_v as Node3D
				if npc != null and is_instance_valid(npc) and str(npc.get_meta("guida_quest", "")) == target:
					return npc
		return _cerca_npc_ricorsivo(mondo, target)
	var tree2 := mondo.get_tree()
	if tree2 != null:
		for n_v in tree2.get_nodes_in_group("guida_target"):
			var n := n_v as Node3D
			if n == null or not is_instance_valid(n):
				continue
			if str(n.get_meta("guida_tipo", "")) == tipo and str(n.get_meta("guida_id", "")) == target:
				return n
	var nodi := _tutti_nodi(mondo)
	if tipo == "inspect":
		for n in nodi:
			if n is InspectableComponent and (n as InspectableComponent).inspect_id == target:
				return n as Node3D
	elif tipo == "action":
		for n in nodi:
			if n is QuestActionComponent and (n as QuestActionComponent).target_id == target:
				return n as Node3D
	elif tipo == "light":
		for n in nodi:
			if n is FlammableComponent and (n as FlammableComponent).objective_id == target:
				var par := n.get_parent() as Node3D
				return par if par != null else n as Node3D
	elif tipo == "checkpoint":
		for n in nodi:
			if n is CheckpointComponent and (n as CheckpointComponent).checkpoint_id == target:
				return n as Node3D
	elif tipo == "repair":
		for n in nodi:
			if n is RepairableComponent and (n as RepairableComponent).repair_id == target:
				return n as Node3D
	elif tipo == "gather":
		for n in nodi:
			if n is ResourceNodeComponent and (n as ResourceNodeComponent).resource_id == target:
				return n as Node3D
	elif tipo == "collect_tool":
		for n in nodi:
			if n is ToolComponent and (n as ToolComponent).tool_id == target:
				return n as Node3D
	elif tipo == "meet_animal":
		for n in nodi:
			if n is AnimalActor and (n as AnimalActor).animal_id == target:
				return n as Node3D
	elif tipo == "target":
		for n in nodi:
			if n is TargetComponent:
				return n as Node3D
	elif tipo == "bridge":
		var slot := mondo.find_child("SlotTavolaFiume2", true, false) as Node3D
		if slot == null:
			slot = mondo.find_child("SlotTavola", true, false) as Node3D
		return slot
	return null


static func _trova_main(mondo: Node, target: String) -> Node3D:
	var missione := mondo.get_node_or_null("Missione1")
	if missione == null:
		missione = mondo.find_child("Missione1", true, false)
	match target:
		"main_capanna":
			var cap := mondo.find_child("CapannaVisitabile", true, false) as Node3D
			if cap != null:
				return cap
			if missione != null:
				return missione as Node3D
		"main_torcia":
			var t := mondo.find_child("OggettoCapanna_torcia", true, false) as Node3D
			if t == null:
				t = mondo.find_child("Torcia", true, false) as Node3D
			return t
		"main_vaso":
			var v := mondo.find_child("OggettoCapanna_vaso", true, false) as Node3D
			if v == null:
				v = mondo.find_child("Strumento_vaso", true, false) as Node3D
			return v
		"main_domus_fate":
			if missione != null and missione.has_method("get_fuoco_domus"):
				var f := missione.call("get_fuoco_domus") as Node3D
				if f != null:
					return f
			return mondo.find_child("Domus_fate", true, false) as Node3D
		"main_grotta":
			if missione != null and missione.has_method("get_domus_fate"):
				var d := missione.call("get_domus_fate") as Node3D
				if d != null:
					return d
			return mondo.find_child("FuocoDomusFate", true, false) as Node3D
		"main_pozzo":
			if missione != null and missione.has_method("get_pozzo"):
				var p := missione.call("get_pozzo") as Node3D
				if p != null:
					return p
			var pp := mondo.find_child("PozzoSantaCristina", true, false) as Node3D
			if pp == null:
				pp = mondo.find_child("Sorgente", true, false) as Node3D
			return pp
		"main_vasca":
			if missione != null and missione.has_method("get_pozzo_interno"):
				var pi := missione.call("get_pozzo_interno") as Node3D
				if pi != null:
					return pi
			return mondo.find_child("PozzoInterno", true, false) as Node3D
	return null


static func _tutti_nodi(root: Node) -> Array:
	var out: Array = []
	for c in root.get_children():
		out.append(c)
		out.append_array(_tutti_nodi(c))
	return out


static func _cerca_npc_ricorsivo(root: Node, quest_id: String) -> Node3D:
	for c in root.get_children():
		if c is QuestNPC and (c as QuestNPC).quest_offer_id == quest_id:
			return c as Node3D
		var r := _cerca_npc_ricorsivo(c, quest_id)
		if r != null:
			return r
	return null
