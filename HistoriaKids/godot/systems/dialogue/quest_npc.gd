class_name QuestNPC
extends Interactable

## NPC dialogante con eventuale missione associata (Fase 6).
## Usa un modello GLB (riggato con animazioni o statico con ondeggiamento),
## una collisione solida e una scheda dialogo con azione "Accetta missione".

@export var npc_id: String = ""
@export var display_name: String = "Abitante"
@export var model_scene: PackedScene
@export var model_scale: float = 1.0
@export var model_base_rotation_deg: float = 0.0
@export var quest_offer_id: String = ""
@export_multiline var dialogue_text: String = "Ciao, piccolo esploratore!"
@export_multiline var active_text: String = "La missione e' in corso: ecco a che punto sei."
@export_multiline var completed_text: String = "Grazie per il tuo aiuto, giovane esploratore!"
@export_multiline var delivery_text: String = "Hai riportato l'acqua della sorgente al villaggio! Consegnala a me: il nostro popolo non avra' piu' sete."
@export var solid_collision: bool = true
@export var body_height: float = 1.6
@export var body_radius: float = 0.38
@export var idle_animation: StringName = &"idle"
@export var talk_animation: StringName = &"talk"
@export var greet_animation: StringName = &"saluta"
@export var greet_radius: float = 4.2
@export var greet_cooldown: float = 5.0
@export var greet_duration: float = 2.4
## Animazione da seduto (es. Capotribu nella capanna vicino al fuoco).
@export var seated_animation: StringName = &""
## Se true, all'ingresso del giocatore si alza e apre da solo il dialogo.
@export var auto_explain_on_enter: bool = false
@export var explain_radius: float = 2.9

var _visual: Node3D
var _model: Node3D
var _anim: AnimationPlayer
var _marker: Label3D
var _player: Node3D
var _t: float = 0.0
var _focused: bool = false
var _audio: InteractionAudioComponent = null
var _saluto_in_corso := false
var _saluto_timer := 0.0
var _saluto_cooldown_timer := 0.0
var _era_vicino := false
var _seduto := false
var _spiegato_vicino := false


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	prompt_text = "Parla con " + display_name
	_assicura_forma()
	_costruisci_visual()
	_audio = get_node_or_null("AudioInterazione") as InteractionAudioComponent
	if _audio == null:
		_audio = InteractionAudioComponent.new()
		_audio.name = "AudioInterazione"
		_audio.sound_id = "npc_talk"
		_audio.bus = "Voice"
		_audio.priority = 2
		_audio.cooldown = 0.6
		_audio.volume_db = -2.0
		add_child(_audio)


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var s := CapsuleShape3D.new()
	s.radius = 0.55
	s.height = 2.0
	cs.shape = s
	cs.position = Vector3(0.0, 1.0, 0.0)
	add_child(cs)


func _costruisci_visual() -> void:
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)
	if model_scene != null:
		_model = model_scene.instantiate() as Node3D
		if _model != null:
			_model.name = "Modello"
			_model.scale = Vector3.ONE * model_scale
			_model.rotation_degrees.y = model_base_rotation_deg
			_visual.add_child(_model)
			_anim = _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if _anim != null:
				var animazioni_loop: Array = [idle_animation, talk_animation, greet_animation]
				if seated_animation != &"":
					animazioni_loop.append(seated_animation)
				for n in animazioni_loop:
					if _anim.has_animation(n):
						var a: Animation = _anim.get_animation(n)
						a.loop_mode = Animation.LOOP_LINEAR
				if seated_animation != &"" and _anim.has_animation(seated_animation):
					_anim.play(seated_animation)
					_seduto = true
				elif _anim.has_animation(idle_animation):
					_anim.play(idle_animation)
	else:
		var body := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.30
		cap.height = 1.25
		body.mesh = cap
		body.position = Vector3(0.0, 0.75, 0.0)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.62, 0.44, 0.26)
		m.roughness = 0.9
		body.material_override = m
		_visual.add_child(body)

	if solid_collision:
		var corpo := StaticBody3D.new()
		corpo.name = "CollisioneCorpo"
		corpo.collision_layer = 1
		corpo.collision_mask = 0
		var cs := CollisionShape3D.new()
		cs.name = "Shape"
		var cyl := CylinderShape3D.new()
		cyl.radius = body_radius
		cyl.height = body_height
		cs.shape = cyl
		cs.position = Vector3(0.0, body_height * 0.5, 0.0)
		corpo.add_child(cs)
		add_child(corpo)

	var name_label := Label3D.new()
	name_label.text = display_name
	name_label.font_size = 46
	name_label.outline_size = 10
	name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_label.modulate = Color(1.0, 1.0, 0.85)
	name_label.position = Vector3(0.0, body_height + 0.55, 0.0)
	_visual.add_child(name_label)

	_marker = Label3D.new()
	_marker.text = "!"
	_marker.font_size = 100
	_marker.outline_size = 16
	_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marker.modulate = Color(1.0, 0.88, 0.30)
	_marker.position = Vector3(0.0, body_height + 1.05, 0.0)
	_marker.visible = false
	_visual.add_child(_marker)
	_aggiorna_marker()


func _aggiorna_marker() -> void:
	if _marker == null:
		return
	if quest_offer_id == "":
		_marker.visible = false
		return
	if Quests.is_completed(quest_offer_id):
		_marker.visible = false
		_marker.text = ""
	elif Quests.is_active(quest_offer_id):
		_marker.visible = true
		_marker.text = "?"
		_marker.modulate = Color(0.75, 0.92, 1.0)
	elif Quests.can_accept(quest_offer_id):
		_marker.visible = true
		_marker.text = "!"
		_marker.modulate = Color(1.0, 0.88, 0.30)
	else:
		_marker.visible = false
		_marker.text = ""


func _process(delta: float) -> void:
	_t += delta
	_saluto_cooldown_timer = maxf(0.0, _saluto_cooldown_timer - delta)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	var vicino := false
	var dist_player := 9999.0
	if _player != null:
		var d := _player.global_position - global_position
		d.y = 0.0
		dist_player = d.length()
		vicino = dist_player < greet_radius
		if dist_player < 6.5 and d.length_squared() > 0.01:
			# lo sguardo va calcolato in coordinate locali: il Capotribu e altri NPC
			# possono essere ruotati (capanna a 135 gradi) e devono guardare il giocatore.
			var target_mondo := atan2(-d.x, -d.z)
			var target := target_mondo - global_rotation.y
			_visual.rotation.y = lerp_angle(_visual.rotation.y, target, clampf(delta * 9.0, 0.0, 1.0))
		else:
			_visual.rotation.y = lerp_angle(_visual.rotation.y, 0.0, clampf(delta * 2.0, 0.0, 1.0))
	var congelato := _player is PlayerController and (_player as PlayerController).frozen
	# Capotribu seduto: quando il giocatore entra si alza e spiega la missione.
	if auto_explain_on_enter:
		var dentro := _player != null and dist_player < explain_radius
		if dentro and not congelato:
			if _seduto:
				_alzati()
			if not _spiegato_vicino:
				_spiegato_vicino = true
				interact()
		elif not dentro:
			if _spiegato_vicino:
				_spiegato_vicino = false
				_saluto_in_corso = false
				_siediti()
	# quando il giocatore si avvicina il personaggio sorride e lo saluta:
	# i riggati usano l'animazione "saluta" (braccio alzato, inchino, oscillazione),
	# gli statici muovono tutto il corpo con un saluto allegro procedurale.
	# Se il giocatore e' fermo vicino, il saluto si ripete dopo il cooldown.
	var puo_salutare := vicino and not auto_explain_on_enter and not congelato
	if puo_salutare and _saluto_cooldown_timer <= 0.0 and not _saluto_in_corso:
		_avvia_saluto()
	_era_vicino = vicino
	var hop_statico := 0.0
	if _saluto_in_corso:
		_saluto_timer -= delta
		if _saluto_timer <= 0.0:
			_saluto_in_corso = false
			_reset_gesto_statico()
			if _anim != null and _anim.current_animation == String(greet_animation):
				_ripristina_idle()
		elif _anim == null:
			hop_statico = _gesto_statico(delta)
	if _visual != null:
		if _anim != null:
			_visual.position.y = sin(_t * 1.4) * 0.006
			_visual.rotation.x = 0.0
			_visual.rotation.z = 0.0
		else:
			_visual.position.y = sin(_t * 1.4) * 0.012 + hop_statico
	if _marker != null:
		_marker.position.y = body_height + 1.05 + sin(_t * 2.2) * 0.06
	# il marcatore puo' cambiare dopo eventi di missione
	if quest_offer_id != "":
		_aggiorna_marker()


func _alzati() -> void:
	if not _seduto:
		return
	_seduto = false
	if _anim != null:
		if _anim.has_animation(idle_animation):
			_anim.play(idle_animation, 0.25)
		elif _anim.has_animation(talk_animation):
			_anim.play(talk_animation, 0.25)


func _siediti() -> void:
	if seated_animation == &"" or _anim == null or not _anim.has_animation(seated_animation):
		return
	_seduto = true
	_anim.play(seated_animation, 0.35)


func _avvia_saluto() -> void:
	_saluto_in_corso = true
	_saluto_timer = greet_duration
	_saluto_cooldown_timer = greet_duration + greet_cooldown
	if _seduto:
		_alzati()
	if _anim != null and _anim.has_animation(greet_animation):
		_anim.play(greet_animation, 0.22)
	elif _anim != null and _anim.has_animation(idle_animation):
		_anim.play(idle_animation, 0.2)


func _gesto_statico(_delta: float) -> float:
	# 0..1 lungo il saluto; inviluppo morbido che parte e finisce a zero
	var durata := maxf(greet_duration, 0.1)
	var avanzamento := clampf(1.0 - _saluto_timer / durata, 0.0, 1.0)
	var env := sin(PI * avanzamento)
	var onde := avanzamento * TAU * 2.0
	var hop := maxf(0.0, sin(onde)) * 0.065 * env
	var nod := (sin(onde + 0.6) * 0.075) * env
	var sway := (sin(avanzamento * TAU * 1.5) * 0.085) * env
	if _visual != null:
		_visual.rotation.x = nod
		_visual.rotation.z = sway
	return hop


func _reset_gesto_statico() -> void:
	if _visual != null and _anim == null:
		_visual.rotation.x = 0.0
		_visual.rotation.z = 0.0


func set_focused(v: bool) -> void:
	_focused = v


func can_interact() -> bool:
	return enabled and is_visible_in_tree()


func get_prompt() -> String:
	return "Parla con " + display_name


func _riproduci_talk() -> void:
	_saluto_in_corso = false
	_saluto_timer = 0.0
	_reset_gesto_statico()
	if _anim != null and _anim.has_animation(talk_animation):
		_anim.play(talk_animation, 0.2)


func interact() -> void:
	if _seduto:
		_alzati()
	if _audio != null:
		_audio.play("npc_talk")
	_riproduci_talk()
	if quest_offer_id == "":
		if Ui != null:
			Ui.show_dialogue_card(display_name, dialogue_text)
		return
	var q := Quests.get_quest(quest_offer_id)
	if q == null:
		if Ui != null:
			Ui.show_dialogue_card(display_name, dialogue_text)
		return
	var principale := Quests.is_main_quest(quest_offer_id)
	if Quests.is_completed(quest_offer_id):
		if Ui != null:
			Ui.show_dialogue_card(display_name, completed_text)
	elif Quests.is_active(quest_offer_id):
		if principale and Quests.can_deliver_main():
			if Ui != null:
				Ui.show_dialogue_card(display_name, delivery_text, "Consegna il vaso", Callable(self, "_consegna_vaso"))
			return
		if principale:
			var corpo_p := active_text + "\n\nObiettivo attuale: " + Quests.get_current_objective_text(quest_offer_id)
			corpo_p += "\n" + Quests.get_progress_indicator(quest_offer_id)
			var hint_p := Quests.get_current_hint(quest_offer_id)
			if hint_p != "":
				corpo_p += "\nSuggerimento: " + hint_p
			else:
				var hp := str(Quests.FASI_MAIN.get(Quests.get_main_quest_state(quest_offer_id), {}).get("hint1", ""))
				if hp != "":
					corpo_p += "\nSuggerimento: " + hp
			if Ui != null:
				Ui.show_dialogue_card(display_name, corpo_p)
		else:
			var corpo := active_text + "\n\n" + Quests.get_quest_progress_text(quest_offer_id)
			var hint_att := Quests.get_current_hint(quest_offer_id)
			if hint_att == "" and q.hint1 != "":
				hint_att = q.hint1
			if hint_att != "":
				corpo += "\n\nSuggerimento: " + hint_att
			if Ui != null:
				Ui.show_dialogue_card(display_name, corpo)
	elif Quests.can_accept(quest_offer_id):
		var etichetta_m := "Missione"
		if Quests.has_method("get_mission_label"):
			etichetta_m = str(Quests.call("get_mission_label", quest_offer_id))
		var righe: Array[String] = [dialogue_text, "", etichetta_m + ": " + q.title, q.description, ""]
		if q.show_objectives_in_dialogue and not principale:
			righe.append("Obiettivi:")
			for obj in q.objectives:
				var o := obj as QuestObjective
				if o == null:
					continue
				var opt := " (facoltativo)" if o.optional else ""
				righe.append("- " + o.description + opt)
			righe.append("")
		righe.append("Ricompensa: %d monete + distintivo" % q.reward_xp)
		if q.hint1 != "":
			righe.append("Suggerimento: " + q.hint1)
		if Ui != null:
			Ui.show_dialogue_card(display_name, "\n".join(righe), "Accetta la missione", Callable(self, "_accetta_missione"))
	else:
		if Ui != null:
			var msg_blocco := "Prima devi completare un'altra impresa, giovane esploratore."
			if Quests.has_method("get_blocco_messaggio"):
				msg_blocco = str(Quests.call("get_blocco_messaggio", quest_offer_id))
			Ui.show_dialogue_card(display_name, msg_blocco)


func _accetta_missione() -> void:
	if quest_offer_id == "":
		return
	if Quests.accept(quest_offer_id):
		Quests.notify_event("talk", npc_id)
	_aggiorna_marker()


func _consegna_vaso() -> void:
	if not Quests.deliver_main_quest():
		return
	var p := get_tree().get_first_node_in_group("player")
	if p != null and p.has_method("svuota_vaso"):
		p.call("svuota_vaso")
	_aggiorna_marker()


func _ripristina_idle() -> void:
	if _anim != null and _anim.has_animation(idle_animation):
		_anim.play(idle_animation, 0.25)
