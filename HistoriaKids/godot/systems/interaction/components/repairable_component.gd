class_name RepairableComponent
extends Interactable

## Elemento riparabile con il Martello (es. staccionata rotta del recinto).
## Costruisce una piccola staccionata stilizzata: rotta finche' non riceve
## hits_required colpi di martello, poi dritta e completata.

signal repaired_now

@export var repair_id: String = "staccionata"
@export var display_name: String = "Staccionata"
@export var required_tool: String = "martello"
@export var hits_required: int = 3
@export var reward_xp: int = 100

var hits_done: int = 0
var repaired: bool = false
var _posts: Array[MeshInstance3D] = []
var _rails: Array[MeshInstance3D] = []
var _mat_legno: StandardMaterial3D
var _mat_legno_forte: StandardMaterial3D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	_assicura_forma()
	if get_node_or_null("VisualStaccionata") == null:
		_costruisci_visual()
	_update_prompt()


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var box := BoxShape3D.new()
	box.size = Vector3(2.2, 1.2, 1.0)
	cs.shape = box
	cs.position = Vector3(0.0, 0.6, 0.0)
	add_child(cs)


func _costruisci_visual() -> void:
	_mat_legno = StandardMaterial3D.new()
	_mat_legno.albedo_color = Color(0.45, 0.30, 0.17)
	_mat_legno.roughness = 0.9
	_mat_legno_forte = _mat_legno.duplicate() as StandardMaterial3D
	_mat_legno_forte.albedo_color = Color(0.52, 0.35, 0.20)
	var root := Node3D.new()
	root.name = "VisualStaccionata"
	add_child(root)
	for i in range(3):
		var post := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.12, 1.0, 0.12)
		post.mesh = bm
		post.material_override = _mat_legno
		post.position = Vector3(-0.9 + float(i) * 0.9, 0.5, 0.0)
		root.add_child(post)
		_posts.append(post)
	for i in range(2):
		var rail := MeshInstance3D.new()
		var rb := BoxMesh.new()
		rb.size = Vector3(2.0, 0.11, 0.08)
		rail.mesh = rb
		rail.material_override = _mat_legno_forte
		rail.position = Vector3(0.0, 0.35 + float(i) * 0.35, 0.06)
		root.add_child(rail)
		_rails.append(rail)
	# stato rotto: ultimo palo inclinato, stecca superiore caduta
	_posts[2].rotation_degrees.z = -28.0
	_posts[2].position.y = 0.42
	_rails[1].rotation_degrees.z = -24.0
	_rails[1].position.y = 0.20


func _update_visual() -> void:
	if _posts.size() >= 3 and _rails.size() >= 2:
		if not repaired:
			var k := float(hits_done) / float(maxi(hits_required, 1))
			_posts[2].rotation_degrees.z = -28.0 * (1.0 - k)
			_posts[2].position.y = 0.42 + 0.08 * k
			_rails[1].rotation_degrees.z = -24.0 * (1.0 - k)
			_rails[1].position.y = 0.20 + 0.15 * k
		else:
			_posts[2].rotation_degrees.z = 0.0
			_posts[2].position.y = 0.5
			_rails[1].rotation_degrees.z = 0.0
			_rails[1].position.y = 0.70


func _update_prompt() -> void:
	if repaired:
		prompt_text = display_name + " riparata"
	else:
		prompt_text = "Ripara con il martello: %s (%d/%d)" % [display_name, hits_done, hits_required]


func can_interact() -> bool:
	return enabled and not repaired and is_visible_in_tree()


func get_prompt() -> String:
	_update_prompt()
	return prompt_text


func interact() -> void:
	var p = get_tree().get_first_node_in_group("player")
	if p == null:
		return
	usa_strumento(str(p.get("equipped_tool")))


func usa_strumento(tool_id: String) -> bool:
	if repaired:
		if Ui != null:
			Ui.show_toast(display_name + ": gia' riparata")
		return false
	if tool_id != required_tool:
		AudioManager.play_ui("ui_error", -4.0)
		if Ui != null:
			Ui.show_toast("Serve: " + ToolCatalog.display_name(required_tool) + ". Prendilo e selezionalo con I.")
		if Quests != null and Quests.has_method("report_struggle"):
			Quests.report_struggle("strumento_sbagliato")
		return false
	hits_done += 1
	AudioManager.play_sfx_3d("hammer_hit", global_position, "SFX", 2, 0.06, -1.0)
	if hits_done >= hits_required:
		repaired = true
		_update_visual()
		enabled = false
		_update_prompt()
		GameState.award_once("repair." + repair_id, reward_xp)
		Quests.notify_event("repair", repair_id)
		AudioManager.play_sfx_3d("repair_done", global_position, "SFX", 3, 0.04, -1.0)
		if Ui != null:
			Ui.show_toast(display_name + " riparata! (+%d monete)" % reward_xp)
		repaired_now.emit()
	else:
		_update_visual()
		_update_prompt()
		if Ui != null:
			Ui.show_toast("Martello: colpo %d/%d" % [hits_done, hits_required])
	return true
