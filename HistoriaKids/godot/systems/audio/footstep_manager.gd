class_name FootstepManager
extends Node

## Passi con superfici differenti (erba, pietra, legno, terra), pool di player
## e variazione casuale controllata di pitch/volume.

const POOL_SIZE := 4

var _players: Array[AudioStreamPlayer] = []
var _index := 0
var _cache: Dictionary = {}
var _last_variant: Dictionary = {}
var _surface_counts: Dictionary = {}
var _play_count := 0


func _ready() -> void:
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "Passo%d" % i
		p.bus = &"Footsteps"
		p.max_polyphony = 1
		add_child(p)
		_players.append(p)


func stop_all() -> void:
	for p in _players:
		if p != null:
			p.stop()
			p.stream = null
	_cache.clear()


func get_play_count() -> int:
	return _play_count


func get_surface_play_count(surface: String) -> int:
	return int(_surface_counts.get(surface, 0))


func _carica(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path] as AudioStream
	if not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path) as AudioStream
	if s != null:
		_cache[path] = s
	return s


func play_footstep(surface: String = "erba", running: bool = false, extra_db: float = 0.0) -> bool:
	if _players.is_empty():
		return false
	var paths: Array = AudioBank.footstep_paths(surface)
	if paths.is_empty():
		paths = AudioBank.footstep_paths("erba")
	var scelta := 0
	if paths.size() > 1:
		var last := int(_last_variant.get(surface, -1))
		for tentativi in range(4):
			scelta = randi() % paths.size()
			if scelta != last:
				break
		_last_variant[surface] = scelta
	var stream := _carica(str(paths[scelta]))
	if stream == null:
		return false
	var p := _players[_index]
	_index = (_index + 1) % _players.size()
	p.stop()
	p.stream = stream
	p.bus = &"Footsteps"
	var db := (-5.0 if not running else -2.5) + extra_db + randf_range(-1.5, 1.5)
	p.volume_db = clampf(db, -24.0, 3.0)
	p.pitch_scale = randf_range(0.94, 1.06) * (1.06 if running else 1.0)
	p.play()
	_play_count += 1
	_surface_counts[surface] = int(_surface_counts.get(surface, 0)) + 1
	return true
