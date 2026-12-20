class_name EducationalNPC
extends Interactable

## Personaggio narrante: nessuna IA, animazione ciclica e spiegazione preregistrata.

@export var data: EducationalNPCData

var _t := 0.0
var _visual: Node3D
var _marker: Label3D
var _anim: AnimationPlayer
var _modello: Node3D
var _player: Node3D
var _saluto_attivo := false
var focused := false


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	if data != null:
		prompt_text = "Parla con " + data.display_name
	_build_visual()


func _build_visual() -> void:
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)

	if data != null and data.character_model != null:
		# modello 3D animato (es. sacerdote nuragico) al posto del segnaposto
		var modello := data.character_model.instantiate() as Node3D
		if modello != null:
			_modello = modello
			_visual.add_child(modello)
			_anim = modello.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if _anim != null:
				for nome in [data.idle_animation, "saluta", data.talk_animation]:
					if _anim.has_animation(nome):
						var a: Animation = _anim.get_animation(nome)
						a.loop_mode = Animation.LOOP_LINEAR
				if _anim.has_animation(data.idle_animation):
					_anim.play(data.idle_animation)
			# collisione solida: il giocatore non attraversa il personaggio
			var corpo := StaticBody3D.new()
			corpo.name = "CollisioneCorpo"
			corpo.collision_layer = 1
			corpo.collision_mask = 0
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = 0.38
			cyl.height = 1.55
			cs.shape = cyl
			cs.position = Vector3(0.0, 0.78, 0.0)
			corpo.add_child(cs)
			add_child(corpo)
			_aggiungi_etichette()
			return

	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.32
	cap.height = 1.25
	body.mesh = cap
	body.position = Vector3(0, 0.75, 0)
	body.material_override = _cloth()
	_visual.add_child(body)

	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.22
	sph.height = 0.44
	head.mesh = sph
	head.position = Vector3(0, 1.55, 0)
	head.material_override = _skin()
	_visual.add_child(head)

	var hat := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.30
	cone.height = 0.28
	hat.mesh = cone
	hat.position = Vector3(0, 1.82, 0)
	hat.material_override = _cloth()
	_visual.add_child(hat)
	_aggiungi_etichette()


func _aggiungi_etichette() -> void:

	if data != null and data.display_name != "":
		var name_label := Label3D.new()
		name_label.text = data.display_name
		name_label.font_size = 48
		name_label.outline_size = 10
		name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		name_label.modulate = Color(1, 1, 0.85)
		name_label.position = Vector3(0, 2.25, 0)
		_visual.add_child(name_label)

	_marker = Label3D.new()
	_marker.text = "!"
	_marker.font_size = 110
	_marker.outline_size = 18
	_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marker.modulate = Color(1, 0.9, 0.3)
	_marker.position = Vector3(0, 2.7, 0)
	_marker.visible = false
	_visual.add_child(_marker)


func _cloth() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.45, 0.30, 0.18)
	m.roughness = 0.9
	return m


func _skin() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.66, 0.50)
	m.roughness = 0.8
	return m


func _process(delta: float) -> void:
	_t += delta
	if _visual != null:
		var ampiezza := 0.006 if _anim != null else 0.03
		_visual.position.y = sin(_t * 1.4) * ampiezza
	if data != null and data.character_model != null:
		if _player == null:
			_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player != null:
			var vicino := global_position.distance_to(_player.global_position) < 4.5
			if vicino != _saluto_attivo:
				_saluto_attivo = vicino
				if _anim != null:
					var nome_anim: String = "saluta" if (vicino and _anim.has_animation("saluta")) else data.idle_animation
					if _anim.has_animation(nome_anim):
						_anim.play(nome_anim, 0.25)
			if vicino:
				var d: Vector3 = _player.global_position - global_position
				d.y = 0.0
				if d.length_squared() > 0.01:
					var target := atan2(-d.x, -d.z)
					_visual.rotation.y = lerp_angle(_visual.rotation.y, target, clamp(delta * 5.0, 0.0, 1.0))
			else:
				_visual.rotation.y = lerp_angle(_visual.rotation.y, 0.0, clamp(delta * 3.0, 0.0, 1.0))
			if _modello != null:
				if _anim != null:
					_visual.rotation.z = 0.0
					_visual.rotation.x = 0.0
				else:
					# modello statico in posa di saluto: quando il giocatore e' vicino
					# il sacerdote oscilla e muove le braccia in segno di benvenuto
					if vicino:
						_visual.rotation.z = sin(_t * 7.0) * 0.055
						_visual.rotation.x = sin(_t * 3.5) * 0.022
					else:
						_visual.rotation.z = lerp_angle(_visual.rotation.z, 0.0, clamp(delta * 5.0, 0.0, 1.0))
						_visual.rotation.x = lerp_angle(_visual.rotation.x, 0.0, clamp(delta * 5.0, 0.0, 1.0))
	if _marker != null:
		_marker.visible = focused
		_marker.position.y = 2.7 + sin(_t * 2.2) * 0.06


func set_focused(v: bool) -> void:
	focused = v
	if _marker != null:
		_marker.visible = v


func interact() -> void:
	if data == null or data.narration_content == null:
		return
	GameState.mark_heard(data.narration_content.id)
	Ui.show_education(data.narration_content, data)
