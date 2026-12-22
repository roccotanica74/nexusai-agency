extends Node3D

## Missione 1 nel paesaggio reale: usa solo elementi gia' presenti nel mondo.
## - Capanna del Capotribu (capanna visitabile del villaggio) con indicatore di aiuto.
## - Seconda Domus de Janas sul Monte Pulchiana (Tomba delle Fate):
##     * fuoco accanto alla domus (FaloNuragico): spento di giorno, acceso di notte
##       come i falò del villaggio, con punto per accendere la torcia;
##     * grotta nella montagna = camera interna visitabile della domus
##       (DomusInterno, ingresso strisciando dal portello basso);
##     * vaso nuragico da prendere in un angolo della camera interna.
## - Prima Domus: bastone da raccogliere vicino alla facciata.
## - Pozzo di Santa Cristina in cima al sentiero del monte, con un fuoco sempre
##   acceso vicino al pozzo e la vasca d'acqua (WaterSourceComponent).
## Nessuna geometria inventata: niente torrente, barriere, scatole o sorgenti finte.

const MAIN_QUEST := "prova_capotribu"
const HUT_POS := Vector3(-44.0, 0.0, 46.0)
const FALO := preload("res://worlds/village/falo_nuragico.gd")
const ACCENSIONE := preload("res://systems/interaction/components/torch_ignition_component.gd")

var village: Node = null
var _player: CharacterBody3D = null
var _beacon: Node3D = null
var _collegato := false
var _monte: Node3D = null
var _domus_fate: Node3D = null
var _domus_interno: Node3D = null
var _fuoco_domus: Node3D = null
var _punto_accensione: TorchIgnitionComponent = null
var _vaso_camera: ToolComponent = null
var _bastone: ToolComponent = null
var _pozzo: Node3D = null
var _pozzo_interno: Node3D = null
var _fuoco_pozzo: Node3D = null
var _punto_accensione_pozzo: TorchIgnitionComponent = null
var _ciclo: Node = null
var _fuoco_pos := Vector3.ZERO


func _ready() -> void:
	_costruisci_indicatore_capanna()
	if Quests != null:
		if not Quests.mission_help_triggered.is_connected(_on_help_triggered):
			Quests.mission_help_triggered.connect(_on_help_triggered)
		if not Quests.quest_state_changed.is_connected(_on_quest_state_changed):
			Quests.quest_state_changed.connect(_on_quest_state_changed)
	call_deferred("_collega_mondo")


func _collega_mondo() -> void:
	if _collegato:
		return
	_collegato = true
	if village == null:
		return
	_ciclo = village.get_node_or_null("CicloGiornoNotte")
	_monte = village.get_node_or_null("TerritorioExtra/MontePulchiana") as Node3D
	if _monte != null:
		_collega_prima_domus()
		_collega_seconda_domus()
	_pozzo = village.get_node_or_null("PozzoSantaCristina") as Node3D
	if _pozzo != null:
		_pozzo_interno = _pozzo.get_node_or_null("PozzoInterno") as Node3D
		_collega_pozzo()
	_aggiorna_fuoco_domus()
	_ripristina_stato()


func _spec_domus(tipo: String) -> Dictionary:
	if _monte == null:
		return {}
	var specs = _monte.get("domus_specs")
	if specs != null and typeof(specs) == TYPE_ARRAY:
		for s_v in specs:
			var s: Dictionary = s_v
			if String(s.get("tipo", "")) == tipo:
				return s
	return {}


func _collega_prima_domus() -> void:
	var spec := _spec_domus("inizio")
	if spec.is_empty():
		return
	var dim: Vector3 = spec["dim"]
	var front: Vector2 = spec["front"]
	var rr_lat := Vector2(front.y, -front.x)
	var centro := Vector3(float(spec["x"]), float(spec["y"]), float(spec["z"]))
	var pos := centro + Vector3(rr_lat.x, 0.0, rr_lat.y) * 2.9 + Vector3(front.x, 0.0, front.y) * (dim.z * 0.5 + 1.25)
	pos.y = centro.y + 0.04
	_bastone = ToolComponent.new()
	_bastone.name = "BastonePrimaDomus"
	_bastone.tool_id = "bastone"
	_bastone.display_name = "Bastone"
	_bastone.position = pos
	_bastone.visual_rotation_deg = Vector3(0.0, 0.0, -12.0)
	_bastone.area_height = 0.45
	add_child(_bastone)


func _collega_pozzo() -> void:
	if _pozzo == null:
		return
	# Fuoco sempre acceso accanto al Pozzo di Santa Cristina
	_fuoco_pozzo = FALO.new() as Node3D
	_fuoco_pozzo.name = "FuocoPozzoSantaCristina"
	_fuoco_pozzo.position = _pozzo.to_global(Vector3(2.4, 0.02, 9.8))
	add_child(_fuoco_pozzo)
	if _fuoco_pozzo.has_method("accendi"):
		_fuoco_pozzo.call("accendi", true)
	var fiamma_pozzo := _fuoco_pozzo.get_node_or_null("FiammaFalo") as Node3D
	if fiamma_pozzo != null:
		fiamma_pozzo.scale = Vector3.ONE * 2.9
	_punto_accensione_pozzo = ACCENSIONE.new() as TorchIgnitionComponent
	_punto_accensione_pozzo.name = "AccensioneTorciaPozzo"
	_punto_accensione_pozzo.fuel_name = "fuoco del Pozzo di Santa Cristina"
	_punto_accensione_pozzo.position = Vector3(0.0, 0.85, 0.0)
	_fuoco_pozzo.add_child(_punto_accensione_pozzo)


func _collega_seconda_domus() -> void:
	var spec: Dictionary = {}
	var specs = _monte.get("domus_specs")
	if specs != null and typeof(specs) == TYPE_ARRAY:
		for s_v in specs:
			var s: Dictionary = s_v
			if String(s.get("tipo", "")) == "fate":
				spec = s
				break
	if spec.is_empty():
		return
	_domus_fate = _monte.get_node_or_null("Domus_fate") as Node3D
	_domus_interno = _monte.get_node_or_null("DomusInterno") as Node3D
	var dim: Vector3 = spec["dim"]
	var front: Vector2 = spec["front"]
	var rr_lat := Vector2(front.y, -front.x)
	var centro := Vector3(float(spec["x"]), float(spec["y"]), float(spec["z"]))
	# fuoco accanto alla facciata, sul lato sinistro della piazzola (il portello
	# della grotta e' sul lato destro): riusa lo stesso falo' del villaggio.
	_fuoco_pos = centro + Vector3(rr_lat.x, 0.0, rr_lat.y) * -2.2 + Vector3(front.x, 0.0, front.y) * (dim.z * 0.5 + 1.9)
	_fuoco_pos.y = centro.y + 0.02
	_fuoco_domus = FALO.new() as Node3D
	_fuoco_domus.name = "FuocoDomusFate"
	_fuoco_domus.position = _fuoco_pos
	add_child(_fuoco_domus)
	# Il fuoco della domus segue il ciclo giorno/notte: spento di giorno, acceso di notte.
	_aggiorna_fuoco_domus()
	_punto_accensione = ACCENSIONE.new() as TorchIgnitionComponent
	_punto_accensione.name = "AccensioneTorciaDomus"
	_punto_accensione.fuel_name = "fuoco accanto alla seconda domus"
	_punto_accensione.position = Vector3(0.0, 0.85, 0.0)
	_fuoco_domus.add_child(_punto_accensione)
	# Vaso nuragico da prendere in un angolo della camera della seconda domus
	if _domus_interno != null:
		_vaso_camera = ToolComponent.new()
		_vaso_camera.name = "VasoCameraSecondaDomus"
		_vaso_camera.tool_id = "vaso"
		_vaso_camera.display_name = "Vaso nuragico"
		_vaso_camera.position = Vector3(2.65, 0.02, -3.55)
		_vaso_camera.visual_rotation_deg = Vector3(0.0, 35.0, 0.0)
		_vaso_camera.area_height = 0.35
		_domus_interno.add_child(_vaso_camera)


func _aggiorna_fuoco_domus() -> void:
	if _fuoco_domus == null or _ciclo == null:
		return
	if not _ciclo.has_method("e_notte"):
		return
	var acceso := bool(_ciclo.call("e_notte"))
	if bool(_fuoco_domus.get("_acceso")) != acceso:
		_fuoco_domus.call("accendi", acceso)


func _process(_delta: float) -> void:
	if _collegato:
		_aggiorna_fuoco_domus()


func _ripristina_stato() -> void:
	if Quests == null:
		return
	if Quests.get_main_quest_state(MAIN_QUEST) == "FIND_HUT" and bool(Quests.get("_help_emesso")):
		if _beacon != null:
			_beacon.visible = true


# ---------------------------------------------------------------- indicatore capanna

func _costruisci_indicatore_capanna() -> void:
	_beacon = Node3D.new()
	_beacon.name = "IndicatoreCapanna"
	_beacon.position = HUT_POS + Vector3(0.0, 6.2, 0.0)
	_beacon.visible = false
	add_child(_beacon)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.86, 0.35, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var col := MeshInstance3D.new()
	col.name = "ColonnaLuce"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.14
	cyl.bottom_radius = 0.32
	cyl.height = 5.5
	col.mesh = cyl
	col.material_override = mat
	col.position = Vector3(0.0, 0.0, 0.0)
	_beacon.add_child(col)
	var label := Label3D.new()
	label.name = "Etichetta"
	label.text = "Capanna del Capotribu"
	label.font_size = 52
	label.outline_size = 12
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1.0, 0.92, 0.55)
	label.position = Vector3(0.0, 3.1, 0.0)
	_beacon.add_child(label)
	var luce := OmniLight3D.new()
	luce.name = "LuceIndicatore"
	luce.light_color = Color(1.0, 0.85, 0.45)
	luce.light_energy = 2.0
	luce.omni_range = 9.0
	luce.shadow_enabled = false
	_beacon.add_child(luce)


func _on_help_triggered(quest_id: String) -> void:
	if quest_id != MAIN_QUEST:
		return
	if Quests.get_main_quest_state(MAIN_QUEST) == "FIND_HUT":
		if _beacon != null:
			_beacon.visible = true
		if Ui != null:
			Ui.show_reward("Aiuto: la capanna del Capotribu e' segnata dall'indicatore luminoso a ovest!")


func _on_quest_state_changed(quest_id: String, new_state: String) -> void:
	if quest_id != MAIN_QUEST:
		return
	if new_state != "FIND_HUT" and _beacon != null:
		_beacon.visible = false


# ---------------------------------------------------------------- eventi missione

func _physics_process(_delta: float) -> void:
	if not _collegato:
		_collega_mondo()
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
	if _player == null or Quests == null:
		return
	if not Quests.is_active(MAIN_QUEST) and not (GameState.missione_1_attiva and not Quests.is_completed(MAIN_QUEST)):
		return
	var p := _player.global_position
	# 1. torcia accesa al fuoco accanto alla seconda domus
	if Quests.get_progress(MAIN_QUEST, "supera_torrente") < 1:
		if _torcia_accesa() and _vicino_fuoco(p):
			Quests.notify_event("checkpoint", "playground_sponda_nord")
	# 2. ingresso nella grotta (interno visitabile della seconda domus)
	if Quests.get_progress(MAIN_QUEST, "raggiungi_grotta") < 1 and _in_grotta(p):
		Quests.notify_event("enter_cave", "grotta_playground")
	# 3. vaso raccolto nella camera: si prosegue verso il Pozzo
	if Quests.get_progress(MAIN_QUEST, "prendi_vaso") >= 1 and Quests.get_progress(MAIN_QUEST, "accendi_braciere") < 1:
		Quests.notify_event("light", "braciere_grotta")
	# 4. arrivo al Pozzo di Santa Cristina in cima al sentiero
	if Quests.get_progress(MAIN_QUEST, "accendi_braciere") >= 1 and Quests.get_progress(MAIN_QUEST, "risolvi_enigma") < 1 and _al_pozzo(p):
		Quests.notify_event("solve_puzzle", "playground_pressione")
	# 5. discesa nella camera a tholos davanti alla vasca
	if Quests.get_progress(MAIN_QUEST, "scopri_sorgente") < 1 and _nella_camera_vasca(p):
		Quests.notify_event("discover", "sorgente")


func _torcia_accesa() -> bool:
	return _player != null and _player.has_method("is_torch_lit") and bool(_player.call("is_torch_lit"))


func _vicino_fuoco(p: Vector3) -> bool:
	if _fuoco_domus == null:
		return false
	var d2 := Vector2(p.x - _fuoco_pos.x, p.z - _fuoco_pos.z).length()
	return d2 <= 4.8 and absf(p.y - _fuoco_pos.y) <= 3.5


func _in_grotta(p: Vector3) -> bool:
	if _domus_interno == null:
		return false
	if not _domus_interno.has_method("contiene_player"):
		return false
	return bool(_domus_interno.call("contiene_player", p))


func _al_pozzo(p: Vector3) -> bool:
	if _pozzo == null:
		return false
	if _pozzo_interno != null and _pozzo_interno.has_method("contiene_player"):
		if bool(_pozzo_interno.call("contiene_player", p)):
			return true
	var d2 := Vector2(p.x - _pozzo.global_position.x, p.z - _pozzo.global_position.z).length()
	return d2 <= 8.5 and absf(p.y - _pozzo.global_position.y) <= 8.0


func _nella_camera_vasca(p: Vector3) -> bool:
	if _pozzo_interno == null or not _pozzo_interno.has_method("nella_camera_vasca"):
		return false
	return bool(_pozzo_interno.call("nella_camera_vasca", p))


# ---------------------------------------------------------------- API per test

func get_indicatore() -> Node3D:
	return _beacon


func get_monte() -> Node3D:
	return _monte


func get_domus_fate() -> Node3D:
	return _domus_fate


func get_domus_interno() -> Node3D:
	return _domus_interno


func get_fuoco_domus() -> Node3D:
	return _fuoco_domus


func get_punto_accensione() -> TorchIgnitionComponent:
	return _punto_accensione


func get_fuoco_pos() -> Vector3:
	return _fuoco_pos


func get_pozzo() -> Node3D:
	return _pozzo


func get_pozzo_interno() -> Node3D:
	return _pozzo_interno


func get_fuoco_pozzo() -> Node3D:
	return _fuoco_pozzo


func get_bastone() -> ToolComponent:
	return _bastone


func get_vaso_camera() -> ToolComponent:
	return _vaso_camera


func is_inside_cave(pos: Vector3) -> bool:
	return _in_grotta(pos)


func is_nella_camera_vasca(pos: Vector3) -> bool:
	return _nella_camera_vasca(pos)
