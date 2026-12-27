class_name GuidaVisita
extends Node3D

## Guida della Visita Divulgativa: personaggio fermo davanti a un monumento.
## Mostra il testo della spiegazione nell'HUD visita e, se il file audio esiste,
## riproduce la voce registrata/TTS (i file vanno in res://assets/audio/visita/).

var guida_id: String = ""
var titolo: String = ""
var nome: String = ""
var testo: String = ""
## Tipologia del monumento mostrata nella visita, es. "Visita un nuraghe".
var tipo_monumento: String = ""
var audio_path: String = ""
var modello_scene: PackedScene = null
var altezza := 1.55
var raggio_attivazione := 8.5

var _visual: Node3D
var _anim: AnimationPlayer
var _audio: AudioStreamPlayer
var _player: Node3D
var _parlando := false
var _vicino := false
var _t := 0.0
var _anim_idle := ""
var _anim_talk := ""
var _anim_saluto := ""
var raggio_saluto := 10.0


func _ready() -> void:
	add_to_group("guide_visita")
	raggio_saluto = maxf(10.0, raggio_attivazione + 2.0)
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
				# Animazione di saluto/gesto con le braccia quando il visitatore si avvicina:
				# prima "saluta", altrimenti "work"/"talk" o la prima animazione non idle.
				for candidato in ["saluta", "Saluta", "work", "lavora", "talk", "Talk", "parla"]:
					if nomi.has(candidato):
						_anim_saluto = candidato
						break
				if _anim_saluto == "":
					for n in nomi:
						if str(n) != _anim_idle:
							_anim_saluto = str(n)
							break
				if _anim_idle != "" and _anim.has_animation(_anim_idle):
					var anim: Animation = _anim.get_animation(_anim_idle)
					anim.loop_mode = Animation.LOOP_LINEAR
					_anim.play(_anim_idle)
				if _anim_saluto != "" and _anim.has_animation(_anim_saluto):
					var anim_s: Animation = _anim.get_animation(_anim_saluto)
					anim_s.loop_mode = Animation.LOOP_LINEAR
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
	_riproduci_stato()
	return true


func ferma() -> void:
	_parlando = false
	if _audio != null and _audio.playing:
		_audio.stop()
	_riproduci_stato()


func sta_parlando() -> bool:
	return _parlando


func ha_animazione_saluto() -> bool:
	return _anim != null and _anim_saluto != "" and _anim.has_animation(_anim_saluto)


func sta_salutando() -> bool:
	return _vicino and ha_animazione_saluto()


func _riproduci_stato() -> void:
	if _anim == null:
		return
	var nome := _anim_idle
	if _vicino and not _parlando and _anim_saluto != "":
		nome = _anim_saluto
	elif _parlando and _anim_talk != "":
		nome = _anim_talk
	elif _vicino and _anim_saluto != "":
		nome = _anim_saluto
	if nome != "" and _anim.has_animation(nome):
		if String(_anim.current_animation) != nome:
			_anim.play(nome, 0.25)


func _on_audio_finito() -> void:
	_parlando = false
	_riproduci_stato()


func _process(delta: float) -> void:
	_t += delta
	if _visual == null:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player != null:
		var d: Vector3 = _player.global_position - global_position
		d.y = 0.0
		var vicino := d.length() < raggio_saluto and d.length_squared() > 0.01
		if vicino != _vicino:
			_vicino = vicino
			if not _parlando:
				_riproduci_stato()
		if vicino:
			# si gira verso il visitatore che si avvicina. Attenzione: _visual e'
			# figlio della guida (che ha gia' la rotazione iniziale verso il
			# monumento), quindi il target va convertito in coordinate locali.
			var target_mondo := atan2(-d.x, -d.z)
			var target_locale := wrapf(target_mondo - rotation.y, -PI, PI)
			_visual.rotation.y = lerp_angle(_visual.rotation.y, target_locale, clampf(delta * 4.5, 0.0, 1.0))
		else:
			_visual.rotation.y = lerp_angle(_visual.rotation.y, 0.0, clampf(delta * 2.0, 0.0, 1.0))
		# Piccoli movimenti (respiro/oscillazione) quando il visitatore e' vicino.
		var y_target := 0.0
		if vicino:
			y_target = 0.012 + 0.018 * (0.5 + 0.5 * sin(_t * 2.2))
		_visual.position.y = lerpf(_visual.position.y, y_target, clampf(delta * 5.0, 0.0, 1.0))
		if _anim == null and vicino:
			_visual.position.y += sin(_t * 1.8) * 0.004
