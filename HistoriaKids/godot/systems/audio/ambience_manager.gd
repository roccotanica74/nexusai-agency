class_name AmbienceManager
extends Node

## Ambienti naturali in loop con crossfade (prato, torrente, grotta).

const FADE_DB := -40.0

var _a: AudioStreamPlayer
var _b: AudioStreamPlayer
var _active: AudioStreamPlayer
var _inactive: AudioStreamPlayer
var _current: String = ""
var _fade_tween: Tween
var _cache: Dictionary = {}


func _ready() -> void:
	_a = _crea_player("AmbienceA")
	_b = _crea_player("AmbienceB")
	_active = _a
	_inactive = _b


func _crea_player(nome: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = nome
	p.bus = &"Ambience"
	p.volume_db = FADE_DB
	p.max_polyphony = 1
	add_child(p)
	return p


func get_ambiente() -> String:
	return _current


func _carica(id: String) -> AudioStream:
	if _cache.has(id):
		return _cache[id] as AudioStream
	var path := AudioBank.ambience_path(id)
	if path == "" or not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path) as AudioStream
	if s == null:
		return null
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	if s is AudioStreamWAV:
		(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	_cache[id] = s
	return s


func set_ambiente(id: String, fade: float = 2.0) -> void:
	if id == _current:
		return
	_current = id
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if id == "" or id == "nessuna":
		if _active != null and _active.playing:
			_fade_tween = create_tween()
			_fade_tween.tween_property(_active, "volume_db", FADE_DB, maxf(fade, 0.05))
			_fade_tween.tween_callback(_active.stop)
		return
	var stream := _carica(id)
	if stream == null:
		return
	var old_active := _active
	var new_active := _inactive
	_inactive = old_active
	_active = new_active
	new_active.stop()
	new_active.stream = stream
	new_active.volume_db = FADE_DB
	new_active.play()
	_fade_tween = create_tween().set_parallel(true)
	_fade_tween.tween_property(new_active, "volume_db", 0.0, maxf(fade, 0.05))
	if old_active != null and old_active.playing:
		_fade_tween.tween_property(old_active, "volume_db", FADE_DB, maxf(fade, 0.05))
		_fade_tween.chain().tween_callback(old_active.stop)


func stop_all() -> void:
	for p in [_a, _b]:
		if p != null:
			p.stop()
			p.stream = null
	_current = ""
	_cache.clear()
