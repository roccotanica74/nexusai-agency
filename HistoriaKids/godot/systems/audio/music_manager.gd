class_name MusicManager
extends Node

## Musica dinamica con due player in crossfade.
## Stati: esplorazione, villaggio, mistero, pericolo, nessuna (solo ambiente)
## piu' stinger temporaneo "ricompensa".

signal state_changed(new_state: String)

const FADE_DB := -40.0
const STINGER_DUCK_DB := -14.0

var _player_a: AudioStreamPlayer
var _player_b: AudioStreamPlayer
var _stinger: AudioStreamPlayer
var _active: AudioStreamPlayer
var _inactive: AudioStreamPlayer
var _state: String = ""
var _stinger_timer: float = 0.0
var _duck_tween: Tween
var _fade_tween: Tween
var _streams_cache: Dictionary = {}
var _state_history: Array = []
var _stinger_count := 0


func _ready() -> void:
	_player_a = _crea_player("MusicA")
	_player_b = _crea_player("MusicB")
	_stinger = _crea_player("MusicStinger")
	_active = _player_a
	_inactive = _player_b
	set_process(true)


func _crea_player(nome: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = nome
	p.bus = &"Music"
	p.volume_db = FADE_DB
	p.max_polyphony = 1
	add_child(p)
	return p


func get_state() -> String:
	return _state


func get_state_history() -> Array:
	return _state_history


func is_stinger_playing() -> bool:
	return _stinger != null and _stinger.playing


func get_stinger_count() -> int:
	return _stinger_count


func _carica_musica(nome: String) -> AudioStream:
	if _streams_cache.has(nome):
		return _streams_cache[nome] as AudioStream
	var path := AudioBank.music_path(nome)
	if path == "" or not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path) as AudioStream
	if s == null:
		return null
	var non_in_loop := nome == "ricompensa" or nome == "scoperta"
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = not non_in_loop
	if s is AudioStreamWAV:
		(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED if non_in_loop else AudioStreamWAV.LOOP_FORWARD
	_streams_cache[nome] = s
	return s


func set_state(state: String, fade: float = 2.0) -> void:
	if state == "ricompensa":
		play_stinger("ricompensa")
		return
	if state == _state:
		return
	_state = state
	_state_history.append(state)
	state_changed.emit(state)
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	# stato senza musica: dissolvi il player attivo, resta l'ambiente
	if state == "" or state == "nessuna":
		var old := _active
		if old != null and old.playing:
			_fade_tween = create_tween()
			_fade_tween.tween_property(old, "volume_db", FADE_DB, maxf(fade, 0.05))
			_fade_tween.tween_callback(old.stop)
		return
	var stream := _carica_musica(state)
	if stream == null:
		return
	# scambio player per il crossfade
	var old_active := _active
	var new_active := _inactive
	_inactive = old_active
	_active = new_active
	if old_active != null and old_active.playing:
		old_active.volume_db = clampf(old_active.volume_db, FADE_DB, 0.0)
	new_active.stop()
	new_active.stream = stream
	new_active.volume_db = FADE_DB
	new_active.play()
	_fade_tween = create_tween().set_parallel(true)
	_fade_tween.tween_property(new_active, "volume_db", 0.0, maxf(fade, 0.05))
	if old_active != null and old_active.playing:
		_fade_tween.tween_property(old_active, "volume_db", FADE_DB, maxf(fade, 0.05))
		_fade_tween.chain().tween_callback(old_active.stop)


func play_stinger(state: String = "ricompensa") -> void:
	var stream := _carica_musica(state)
	if stream == null or _stinger == null:
		return
	_stinger_count += 1
	_stinger.stop()
	_stinger.stream = stream
	_stinger.volume_db = 0.0
	_stinger.play()
	_stinger_timer = maxf(0.5, stream.get_length())
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	if _active != null:
		_duck_tween = create_tween()
		_duck_tween.tween_property(_active, "volume_db", STINGER_DUCK_DB, 0.15)


func _process(delta: float) -> void:
	if _stinger_timer > 0.0:
		_stinger_timer -= delta
		if _stinger_timer <= 0.0:
			if _active != null and _active.playing:
				if _duck_tween != null and _duck_tween.is_valid():
					_duck_tween.kill()
				_duck_tween = create_tween()
				_duck_tween.tween_property(_active, "volume_db", 0.0, 0.5)


func stop_all() -> void:
	for p in [_player_a, _player_b, _stinger]:
		if p != null:
			p.stop()
			p.stream = null
	_state = ""
	_stinger_timer = 0.0
	_streams_cache.clear()
