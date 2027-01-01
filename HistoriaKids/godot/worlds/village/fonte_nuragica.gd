class_name FonteNuragica
extends Interactable

## Fonte nuragica in pietra: cliccando/interagendo (pulsante MANO o E) il
## giocatore recupera +30% di energia (fino al 100%).

const RICARICA_ENERGIA := 30.0

@export var area_radius: float = 2.4
@export var area_height: float = 1.2
## Obiettivo missione (tipo "action") da segnare quando si riempie il vaso qui.
@export var action_target: String = ""


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	prompt_text = "Fonte nuragica: ricarica Energia +30%"
	add_to_group("fonti_nuragiche")
	_assicura_forma()
	_assicura_sorgente_acqua()


func _assicura_sorgente_acqua() -> void:
	# Ogni fonte e' anche un'acqua vera: con il Vaso equipaggiato basta R
	# (AZIONE) per riempirlo, senza dover mirare al punto missione.
	if get_node_or_null("AcquaFonte") != null:
		return
	var ws := WaterSourceComponent.new()
	ws.name = "AcquaFonte"
	ws.water_name = "fonte nuragica"
	ws.is_spring = false
	ws.action_target = action_target
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var cil := CylinderShape3D.new()
	cil.radius = 3.2
	cil.height = 3.2
	cs.shape = cil
	cs.position = Vector3(0.0, 1.2, 0.0)
	ws.add_child(cs)
	add_child(ws)


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var s := SphereShape3D.new()
	s.radius = area_radius
	cs.shape = s
	cs.position = Vector3(0.0, area_height, 0.0)
	add_child(cs)


func can_interact() -> bool:
	return enabled and is_visible_in_tree()


func get_prompt() -> String:
	# clic/interazione: clic sulla fonte = pulsante MANO (o E)
	if Ui != null and Ui.has_method("energia_attuale") and float(Ui.call("energia_attuale")) >= 99.5:
		return "Fonte nuragica: energia gia' al massimo (ricarica +30%)"
	return prompt_text


func interact() -> void:
	if Ui == null or not Ui.has_method("aggiungi_energia"):
		return
	# Con il Vaso nell'inventario (di qualunque provenienza) e vuoto, la fonte
	# lo riempie d'acqua: il giocatore puo' usare gli oggetti che possiede.
	var vaso_riempito := false
	var p := get_tree().get_first_node_in_group("player")
	if p != null and GameState.has_tool("vaso") and p.has_method("get_vaso_stato") and p.has_method("imposta_vaso_stato"):
		if str(p.call("get_vaso_stato")) == "EMPTY":
			p.call("imposta_vaso_stato", "FULL", false)
			vaso_riempito = true
			if AudioManager != null:
				AudioManager.play_sfx("water_fill", -2.0)
			if action_target != "" and Quests != null:
				Quests.notify_event("action", action_target)
	var attuale := float(Ui.call("energia_attuale"))
	if attuale >= 99.5:
		if vaso_riempito:
			if Ui.has_method("show_toast"):
				Ui.show_toast("Vaso riempito alla fonte!")
		else:
			if Ui.has_method("show_toast"):
				Ui.show_toast("Energia gia' al massimo: conserva la fonte per dopo")
			if AudioManager != null:
				AudioManager.play_ui("ui_error", -4.0)
		return
	var nuova := float(Ui.call("aggiungi_energia", RICARICA_ENERGIA))
	if AudioManager != null:
		AudioManager.play_sfx("water_fill", -2.0)
	if Ui.has_method("show_toast"):
		if vaso_riempito:
			Ui.show_toast("Vaso riempito alla fonte! Energia +%d%% (ora %d%%)" % [int(RICARICA_ENERGIA), int(round(nuova))])
		else:
			Ui.show_toast("Fonte nuragica: Energia +%d%% (ora %d%%)" % [int(RICARICA_ENERGIA), int(round(nuova))])
	# Monete del Tempo: prima attivazione della fonte (una tantum).
	var chiave_fonte := "fonte." + str(get_parent().name if get_parent() != null else name) + "." + str(global_position.snapped(Vector3(1.0, 1.0, 1.0)))
	if GameState.award_once(chiave_fonte, ProgressionRules.coins_for("fonte")):
		if Ui.has_method("show_toast"):
			Ui.show_toast("Fonte nuragica: +%d monete" % ProgressionRules.coins_for("fonte"))
	if Quests != null:
		Quests.notify_event("use_fountain", "fonte_nuragica")
