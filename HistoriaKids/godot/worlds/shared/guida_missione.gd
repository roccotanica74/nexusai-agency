class_name GuidaMissione
extends Node3D

## Guida visiva nel mondo: dopo un paio di minuti sullo stesso passo (o dopo
## errori ripetuti) fa comparire una freccia dorata davanti al giocatore che
## punta all'obiettivo della missione, con la distanza e una colonna luminosa
## sul punto da raggiungere.

const RITARDO_SECONDI := 120.0
const RITARDO_DOPO_ERRORE := 2.0
const DISTANZA_MINIMA := 2.6

var _mondo: Node3D
var _player: Node3D
var _freccia: Node3D
var _etichetta: Label3D
var _colonna: MeshInstance3D
var _chiave := ""
var _timer := 0.0
var _tempo := 0.0
var _target_pos := Vector3.ZERO
var _target_ok := false
var _target_timer := 0.0
var _mostrata_per_chiave := false


func _ready() -> void:
	_mondo = get_parent() as Node3D
	_costruisci_freccia()


func _costruisci_freccia() -> void:
	var oro := StandardMaterial3D.new()
	oro.albedo_color = Color(1.0, 0.82, 0.22)
	oro.emission_enabled = true
	oro.emission = Color(1.0, 0.72, 0.15)
	oro.emission_energy_multiplier = 3.0
	oro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	oro.no_depth_test = true

	_freccia = Node3D.new()
	_freccia.name = "FrecciaGuida"
	_freccia.visible = false
	add_child(_freccia)
	# Punta lungo -Z locale (direzione "avanti" di Godot).
	var asta := MeshInstance3D.new()
	asta.name = "Asta"
	var c_asta := CylinderMesh.new()
	c_asta.top_radius = 0.13
	c_asta.bottom_radius = 0.13
	c_asta.height = 0.9
	c_asta.radial_segments = 10
	asta.mesh = c_asta
	asta.material_override = oro
	asta.rotation_degrees.x = 90.0
	asta.position = Vector3(0.0, 0.0, 0.45)
	asta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_freccia.add_child(asta)
	var punta := MeshInstance3D.new()
	punta.name = "Punta"
	var c_punta := CylinderMesh.new()
	c_punta.top_radius = 0.0
	c_punta.bottom_radius = 0.42
	c_punta.height = 0.72
	c_punta.radial_segments = 12
	punta.mesh = c_punta
	punta.material_override = oro
	punta.rotation_degrees.x = 90.0
	punta.position = Vector3(0.0, 0.0, -0.36)
	punta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_freccia.add_child(punta)

	_etichetta = Label3D.new()
	_etichetta.name = "EtichettaGuida"
	_etichetta.font_size = 64
	_etichetta.outline_size = 14
	_etichetta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_etichetta.no_depth_test = true
	_etichetta.modulate = Color(1.0, 0.90, 0.42)
	_etichetta.outline_modulate = Color(0.05, 0.04, 0.02, 0.95)
	_etichetta.position = Vector3(0.0, 0.95, 0.0)
	_freccia.add_child(_etichetta)

	# Colonna luminosa sul punto esatto da raggiungere.
	var mat_col := StandardMaterial3D.new()
	mat_col.albedo_color = Color(1.0, 0.82, 0.25, 0.55)
	mat_col.emission_enabled = true
	mat_col.emission = Color(1.0, 0.75, 0.2)
	mat_col.emission_energy_multiplier = 2.0
	mat_col.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_col.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_col.cull_mode = BaseMaterial3D.CULL_DISABLED
	_colonna = MeshInstance3D.new()
	_colonna.name = "ColonnaGuida"
	var cil := CylinderMesh.new()
	cil.top_radius = 0.22
	cil.bottom_radius = 0.22
	cil.height = 12.0
	cil.radial_segments = 12
	_colonna.mesh = cil
	_colonna.material_override = mat_col
	_colonna.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_colonna.visible = false
	add_child(_colonna)


func _process(delta: float) -> void:
	_tempo += delta
	if _freccia == null or Quests == null:
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	# Determina missione attiva e passo corrente.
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
			# Nessuna missione attiva: guida verso il prossimo incaricato.
			var prossima := MissioniAree.missione_corrente(area, GameState.completed_quests)
			if prossima != "" and Quests.can_accept(prossima):
				id = prossima
				tipo = "giver"
				target = prossima
	var passo_idx := -1
	if id != "" and steps.is_empty() and tipo == "":
		steps = Quests.get_quest_steps(id)
	if tipo == "":
		for i in range(steps.size()):
			var p := steps[i] as Dictionary
			if bool(p.get("fatto", false)) or bool(p.get("facoltativo", false)):
				continue
			passo_idx = i
			tipo = str(p.get("tipo", ""))
			target = str(p.get("target", ""))
			break
		if passo_idx < 0:
			_freccia.visible = false
			_colonna.visible = false
			_chiave = ""
			return
	var chiave := "%s|%d|%s|%s" % [id, passo_idx, tipo, target]
	if chiave != _chiave:
		_chiave = chiave
		_timer = 0.0
		_target_timer = 0.0
		_mostrata_per_chiave = false
		_target_ok = false
		_freccia.visible = false
		_colonna.visible = false
		_risolvi_target(tipo, target)
	_timer += delta
	_target_timer += delta
	if _target_timer >= 0.75:
		_target_timer = 0.0
		_risolvi_target(tipo, target)
	if _player == null or not _target_ok:
		_freccia.visible = false
		_colonna.visible = false
		return
	var pp := _player.global_position
	var dir := _target_pos - pp
	dir.y = 0.0
	var dist := dir.length()
	var anticipata := bool(Quests.get("guida_anticipata")) if Quests.get("guida_anticipata") != null else false
	var soglia := RITARDO_DOPO_ERRORE if anticipata else RITARDO_SECONDI
	if _timer < soglia or dist < DISTANZA_MINIMA:
		_freccia.visible = false
		_colonna.visible = false
		return
	var dir_n := dir / maxf(dist, 0.001)
	_freccia.visible = true
	_freccia.global_position = pp + dir_n * 2.7 + Vector3(0.0, 1.45 + sin(_tempo * 3.5) * 0.12, 0.0)
	_freccia.rotation.y = atan2(-dir_n.x, -dir_n.z)
	_freccia.scale = Vector3.ONE * (1.25 + 0.08 * sin(_tempo * 5.0))
	var testo := "SEGUI LA FRECCIA - %d m" % int(round(dist))
	if anticipata:
		testo = "VAI QUI - %d m" % int(round(dist))
	_etichetta.text = testo
	# Colonna luminosa sul target, solo se alla stessa quota del giocatore.
	var stessa_quota := absf(_target_pos.y - pp.y) < 7.0 and dist < 140.0
	_colonna.visible = stessa_quota
	if stessa_quota:
		_colonna.global_position = Vector3(_target_pos.x, _target_pos.y + 6.0, _target_pos.z)
	if not _mostrata_per_chiave:
		_mostrata_per_chiave = true
		if Ui != null:
			Ui.show_toast("Suggerimento: segui la freccia dorata, ti porta all'obiettivo!")


func _risolvi_target(tipo: String, target: String) -> void:
	_target_ok = false
	var n := _trova_nodo(tipo, target)
	if n != null and is_instance_valid(n):
		_target_pos = n.global_position
		_target_ok = true


func _trova_nodo(tipo: String, target: String) -> Node3D:
	if _mondo == null:
		return null
	if tipo == "guida" or target.begins_with("main_"):
		return _trova_main(target)
	if tipo == "giver":
		for n_v in get_tree().get_nodes_in_group("guida_npc"):
			var npc := n_v as Node3D
			if npc != null and is_instance_valid(npc) and str(npc.get_meta("guida_quest", "")) == target:
				return npc
		var found := _cerca_npc_ricorsivo(_mondo, target)
		return found
	# 1) Nodi registrati dalle missioni (gruppo guida_target).
	for n_v in get_tree().get_nodes_in_group("guida_target"):
		var n := n_v as Node3D
		if n == null or not is_instance_valid(n):
			continue
		if str(n.get_meta("guida_tipo", "")) == tipo and str(n.get_meta("guida_id", "")) == target:
			return n
	# 2) Fallback: scansione dell'albero per i componenti noti.
	if tipo == "inspect":
		for n in _tutti_nodi(_mondo):
			if n is InspectableComponent and (n as InspectableComponent).inspect_id == target:
				return n as Node3D
	elif tipo == "action":
		for n in _tutti_nodi(_mondo):
			if n is QuestActionComponent and (n as QuestActionComponent).target_id == target:
				return n as Node3D
	elif tipo == "light":
		for n in _tutti_nodi(_mondo):
			if n is FlammableComponent and (n as FlammableComponent).objective_id == target:
				var par := n.get_parent() as Node3D
				return par if par != null else n as Node3D
	elif tipo == "checkpoint":
		for n in _tutti_nodi(_mondo):
			if n is CheckpointComponent and (n as CheckpointComponent).checkpoint_id == target:
				return n as Node3D
	elif tipo == "repair":
		for n in _tutti_nodi(_mondo):
			if n is RepairableComponent and (n as RepairableComponent).repair_id == target:
				return n as Node3D
	elif tipo == "gather":
		for n in _tutti_nodi(_mondo):
			if n is ResourceNodeComponent and (n as ResourceNodeComponent).resource_id == target:
				return n as Node3D
	elif tipo == "collect_tool":
		for n in _tutti_nodi(_mondo):
			if n is ToolComponent and (n as ToolComponent).tool_id == target:
				return n as Node3D
	elif tipo == "meet_animal":
		for n in _tutti_nodi(_mondo):
			if n is AnimalActor and (n as AnimalActor).animal_id == target:
				return n as Node3D
	elif tipo == "target":
		for n in _tutti_nodi(_mondo):
			if n is TargetComponent:
				return n as Node3D
	elif tipo == "bridge":
		var slot := _mondo.find_child("SlotTavolaFiume2", true, false) as Node3D
		if slot == null:
			slot = _mondo.find_child("SlotTavola", true, false) as Node3D
		return slot
	return null


func _trova_main(target: String) -> Node3D:
	if _mondo == null:
		return null
	var missione := _mondo.get_node_or_null("Missione1")
	match target:
		"main_capanna":
			var cap := _mondo.find_child("CapannaVisitabile", true, false) as Node3D
			if cap != null:
				return cap
			if missione != null:
				return missione as Node3D
		"main_torcia":
			var t := _mondo.find_child("OggettoCapanna_torcia", true, false) as Node3D
			if t == null:
				t = _mondo.find_child("Torcia", true, false) as Node3D
			return t
		"main_vaso":
			var v := _mondo.find_child("OggettoCapanna_vaso", true, false) as Node3D
			if v == null:
				v = _mondo.find_child("Strumento_vaso", true, false) as Node3D
			return v
		"main_domus_fate":
			if missione != null and missione.has_method("get_fuoco_domus"):
				var f := missione.call("get_fuoco_domus") as Node3D
				if f != null:
					return f
			return _mondo.find_child("Domus_fate", true, false) as Node3D
		"main_grotta":
			if missione != null and missione.has_method("get_domus_fate"):
				var d := missione.call("get_domus_fate") as Node3D
				if d != null:
					return d
			return _mondo.find_child("FuocoDomusFate", true, false) as Node3D
		"main_pozzo":
			if missione != null and missione.has_method("get_pozzo"):
				var p := missione.call("get_pozzo") as Node3D
				if p != null:
					return p
			var pp := _mondo.find_child("PozzoSantaCristina", true, false) as Node3D
			if pp == null:
				pp = _mondo.find_child("Sorgente", true, false) as Node3D
			return pp
		"main_vasca":
			if missione != null and missione.has_method("get_pozzo_interno"):
				var pi := missione.call("get_pozzo_interno") as Node3D
				if pi != null:
					return pi
			return _mondo.find_child("PozzoInterno", true, false) as Node3D
	return null


func _tutti_nodi(root: Node) -> Array:
	var out: Array = []
	for c in root.get_children():
		out.append(c)
		out.append_array(_tutti_nodi(c))
	return out


func _cerca_npc_ricorsivo(root: Node, quest_id: String) -> Node3D:
	for c in root.get_children():
		if c is QuestNPC and (c as QuestNPC).quest_offer_id == quest_id:
			return c as Node3D
		var r := _cerca_npc_ricorsivo(c, quest_id)
		if r != null:
			return r
	return null
