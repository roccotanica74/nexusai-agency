class_name GuidaVisita
extends Node3D

## Guida della Visita Divulgativa: personaggio fermo davanti a un monumento.
## Mostra il testo della spiegazione nell'HUD visita e, se il file audio esiste,
## riproduce la voce registrata/TTS (i file vanno in res://assets/audio/visita/).

var guida_id: String = ""
var titolo: String = ""
var nome: String = ""
var testo: String = ""
var audio_path: String = ""
var modello_scene: PackedScene = null
var altezza := 1.55
var raggio_attivazione := 8.5

var _visual: Node3D
var _anim: AnimationPlayer
var _audio: AudioStreamPlayer
var _player: Node3D
var _parlando := false
var _t := 0.0
var _anim_idle := ""
var _anim_talk := ""


func _ready() -> void:
	add_to_group("guide_visita")
	_build()


func _build() -> void:
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)
	if modello_scene != null:
		var modello := modello_scene.instantiate() as Node3D
		if modello != null:
			_visual.add_child(modello)
			_anim = modello.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if _anim != null:
				var nomi: Array = []
				for a in _anim.get_animation_list():
					nomi.append(str(a))
				for candidato in ["idle", "Idle", "respira", "saluta"]:
					if nomi.has(candidato):
						_anim_idle = candidato
						break
				if _anim_idle == "" and nomi.size() > 0:
					_anim_idle = str(nomi[0])
				for candidato in ["talk", "Talk", "parla"]:
					if nomi.has(candidato):
						_anim_talk = candidato
						break
				if _anim_idle != "" and _anim.has_animation(_anim_idle):
					var anim: Animation = _anim.get_animation(_anim_idle)
					anim.loop_mode = Animation.LOOP_LINEAR
					_anim.play(_anim_idle)
	else:
		var corpo_mesh := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.3
		cap.height = 1.4
		corpo_mesh.mesh = cap
		corpo_mesh.position = Vector3(0.0, 0.7, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.62, 0.47, 0.28)
		mat.roughness = 0.9
		corpo_mesh.material_override = mat
		_visual.add_child(corpo_mesh)

	# collisione solida: il visitatore non attraversa la guida
	var corpo := StaticBody3D.new()
	corpo.name = "CollisioneGuida"
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.36
	cyl.height = 1.55
	cs.shape = cyl
	cs.position = Vector3(0.0, 0.78, 0.0)
	corpo.add_child(cs)
	add_child(corpo)

	# etichetta con il nome della guida
	if nome != "":
		var label := Label3D.new()
		label.name = "EtichettaGuida"
		label.text = nome
		label.font_size = 42
		label.outline_size = 10
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(1.0, 0.94, 0.72)
		label.position = Vector3(0.0, 2.15, 0.0)
		label.no_depth_test = true
		_visual.add_child(label)

	_audio = AudioStreamPlayer.new()
	_audio.name = "VoceGuida"
	_audio.bus = &"SFX"
	add_child(_audio)
	_audio.finished.connect(_on_audio_finito)


func ha_voce() -> bool:
	if audio_path == "":
		return false
	return ResourceLoader.exists(audio_path)


func parla() -> bool:
	if _parlando:
		ferma()
		return true
	if not ha_voce():
		return false
	var stream := load(audio_path) as AudioStream
	if stream == null:
		return false
	_audio.stream = stream
	_audio.play()
	_parlando = true
	if _anim != null and _anim_talk != "" and _anim.has_animation(_anim_talk):
		_anim.play(_anim_talk)
	return true


func ferma() -> void:
	_parlando = false
	if _audio != null and _audio.playing:
		_audio.stop()
	if _anim != null and _anim_idle != "" and _anim.has_animation(_anim_idle):
		_anim.play(_anim_idle)


func sta_parlando() -> bool:
	return _parlando


func _on_audio_finito() -> void:
	_parlando = false
	if _anim != null and _anim_idle != "" and _anim.has_animation(_anim_idle):
		_anim.play(_anim_idle)


func _process(delta: float) -> void:
	_t += delta
	if _visual == null:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player != null:
		var d: Vector3 = _player.global_position - global_position
		d.y = 0.0
		if d.length() < 14.0 and d.length_squared() > 0.01:
			var target := atan2(-d.x, -d.z)
			_visual.rotation.y = lerp_angle(_visual.rotation.y, target, clampf(delta * 3.5, 0.0, 1.0))
		else:
			_visual.rotation.y = lerp_angle(_visual.rotation.y, 0.0, clampf(delta * 2.0, 0.0, 1.0))
		if _anim == null:
			_visual.position.y = sin(_t * 1.5) * 0.012
