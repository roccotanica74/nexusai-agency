class_name TorchIgnitionComponent
extends Interactable

## Fuoco presso cui accendere la torcia (es. il fuoco accanto alla seconda domus).
## Riconosciuto dal PlayerController anche dal gruppo "fonti_fuoco".

@export var fuel_name: String = "fuoco"
@export var area_radius: float = 1.25


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	prompt_text = "Accendi la torcia: " + fuel_name
	add_to_group("fonti_fuoco")
	_assicura_forma()


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var s := SphereShape3D.new()
	s.radius = area_radius
	cs.shape = s
	add_child(cs)


func _giocatore() -> Node:
	return get_tree().get_first_node_in_group("player")


func fuoco_acceso() -> bool:
	# La torcia si accende solo a un fuoco acceso: controlla lo stato del
	# falò (FaloNuragico.is_acceso), del braciere (FlammableComponent.lit) o
	# di una fiamma sempre accesa (es. fucina della capanna).
	var n: Node = get_parent()
	while n != null:
		if n.has_method("is_acceso"):
			return bool(n.call("is_acceso"))
		if n is FlammableComponent:
			return (n as FlammableComponent).lit
		n = n.get_parent()
	return true


func can_interact() -> bool:
	if not super.can_interact():
		return false
	if not fuoco_acceso():
		return false
	var p := _giocatore()
	if p != null and p.has_method("is_torch_lit") and bool(p.call("is_torch_lit")):
		return false
	return true


func get_prompt() -> String:
	if not fuoco_acceso():
		return "Fuoco spento: accendilo prima"
	return "Accendi la torcia al " + fuel_name


func interact() -> void:
	var p := _giocatore()
	if p == null:
		return
	if not fuoco_acceso():
		if Ui != null:
			Ui.show_toast("Il fuoco e' spento: la torcia non si accende")
		AudioManager.play_ui("ui_error", -4.0)
		return
	if not GameState.has_tool("torcia"):
		if Ui != null:
			Ui.show_toast("Non hai ancora una torcia")
		return
	if p.has_method("is_torch_lit") and bool(p.call("is_torch_lit")):
		return
	if p.has_method("set_torch_active"):
		p.call("set_torch_active", true)
	if Ui != null:
		Ui.show_toast("Torcia accesa al fuoco!")
