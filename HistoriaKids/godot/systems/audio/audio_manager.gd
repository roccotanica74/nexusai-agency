extends Node

## AudioManager globale (Autoload).
## Gestisce bus, impostazioni, pool di voci simultanee con priorita', audio 3D,
## riverbero per ambienti interni e coordina MusicManager, AmbienceManager e
## FootstepManager. Tutti i suoni sono OGG Vorbis (compatibili Web/Android).

const BUS_NAMES := ["Master", "Music", "Ambience", "SFX", "Animals", "Footsteps", "UI", "Voice"]
const BUS_SETTINGS := {
	"master": "Master",
	"music": "Music",
	"ambience": "Ambience",
	"sfx": "SFX",
	"animals": "Animals",
	"footsteps": "Footsteps",
	"ui": "UI",
	"voice": "Voice",
}
const DEFAULT_VOLUMES := {
	"master": 0.9,
	"music": 0.8,
	"ambience": 0.75,
	"sfx": 0.85,
	"animals": 0.75,
	"footsteps": 0.75,
	"ui": 0.8,
	"voice": 0.85,
}

const MAX_UI_PLAYERS := 6
const MAX_SFX_PLAYERS := 8
const MAX_3D_VOICES := 16

var music: MusicManager
var ambience: AmbienceManager
var footsteps: FootstepManager

var _streams: Dictionary = {}
var _ui_players: Array[AudioStreamPlayer] = []
var _sfx_players: Array[AudioStreamPlayer] = []
var _voices_3d: Array[Dictionary] = []
var _ui_index := 0
var _sfx_index := 0
var _last_variant: Dictionary = {}
var _reverb_effects: Array[AudioEffectReverb] = []
var _reverb_buses: Array[int] = []

var _zona: String = "playground"
var _area: String = ""
var _ora: float = 10.0
var _notte: bool = false
var _ambience_base: String = "prato"
var _interno: bool = false
var _tipo_interno: String = "mistero"
var _pioggia: bool = false
var _pericolo_timer: float = 0.0
var _energia_bassa: bool = false
var _rumore_timer: float = 6.0
var _rumori_attivi: bool = true

var ui_played := 0
var sfx_played := 0
var sfx_3d_played := 0
var sfx_3d_skipped := 0
var rumori_played := 0
var _last_rumore_zona: Dictionary = {}


func _ready() -> void:
	_ensure_buses()
	_setup_reverb()
	_setup_pools()
	music = MusicManager.new()
	music.name = "MusicManager"
	add_child(music)
	ambience = AmbienceManager.new()
	ambience.name = "AmbienceManager"
	add_child(ambience)
	footsteps = FootstepManager.new()
	footsteps.name = "FootstepManager"
	add_child(footsteps)
	if GameState != null and not GameState.settings_changed.is_connected(_on_settings_changed):
		GameState.settings_changed.connect(_on_settings_changed)
	apply_settings()
	_apply_reverb()
	_aggiorna_musica()
	set_ambience("prato", 1.0)


func _process(delta: float) -> void:
	if _pericolo_timer > 0.0:
		_pericolo_timer = maxf(_pericolo_timer - delta, 0.0)
		if _pericolo_timer <= 0.0:
			_aggiorna_musica()
	for v in _voices_3d:
		if bool(v.get("busy", false)):
			var p := v.get("node") as AudioStreamPlayer3D
			if p != null and not p.playing:
				v["busy"] = false
	_aggiorna_rumori(delta)


# ---------------------------------------------------------------- bus e impostazioni

func _ensure_buses() -> void:
	for nome in BUS_NAMES:
		if AudioServer.get_bus_index(nome) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, nome)
			AudioServer.set_bus_send(idx, "Master")


func _prestazioni_web() -> bool:
	return OS.has_feature("web") and GameState != null and GameState.web_performance_attiva()


func _setup_reverb() -> void:
	_reverb_effects.clear()
	_reverb_buses.clear()
	# In Prestazioni Web niente riverberi sui bus: risparmia CPU audio.
	if _prestazioni_web():
		return
	for nome in ["SFX", "Footsteps", "Ambience"]:
		var idx := AudioServer.get_bus_index(nome)
		if idx < 0:
			continue
		var trovato: AudioEffectReverb = null
		for i in range(AudioServer.get_bus_effect_count(idx)):
			var eff := AudioServer.get_bus_effect(idx, i)
			if eff is AudioEffectReverb:
				trovato = eff as AudioEffectReverb
				break
		if trovato == null:
			trovato = AudioEffectReverb.new()
			AudioServer.add_bus_effect(idx, trovato)
		_reverb_effects.append(trovato)
		_reverb_buses.append(idx)


func _apply_reverb() -> void:
	if _prestazioni_web():
		return
	for eff in _reverb_effects:
		if eff == null:
			continue
		if _interno:
			eff.room_size = 0.55
			eff.damping = 0.45
			eff.wet = 0.30
			eff.dry = 0.95
			eff.spread = 1.0
			eff.hipass = 0.12
			eff.predelay_msec = 24.0
			eff.predelay_feedback = 0.0
		else:
			eff.room_size = 0.35
			eff.damping = 0.5
			eff.wet = 0.0
			eff.dry = 1.0
			eff.predelay_msec = 15.0


func is_interno() -> bool:
	return _interno


func get_reverb_wet() -> float:
	for eff in _reverb_effects:
		if eff != null:
			return eff.wet
	return 0.0


func apply_settings() -> void:
	if GameState == null:
		return
	for chiave in BUS_SETTINGS.keys():
		var bus_name := str(BUS_SETTINGS[chiave])
		var idx := AudioServer.get_bus_index(bus_name)
		if idx < 0:
			continue
		var value := float(GameState.settings.get(chiave, DEFAULT_VOLUMES.get(chiave, 0.8)))
		value = clampf(value, 0.0, 1.0)
		AudioServer.set_bus_mute(idx, value <= 0.001)
		if value > 0.001:
			AudioServer.set_bus_volume_linear(idx, value * value)


func set_volume(key: String, value: float) -> void:
	if not BUS_SETTINGS.has(key):
		return
	var v := clampf(value, 0.0, 1.0)
	if GameState != null:
		GameState.settings[key] = v
	apply_settings()
	if GameState != null:
		GameState.save_game()


func _on_settings_changed() -> void:
	apply_settings()


func get_bus_volume_linear(key: String) -> float:
	if not BUS_SETTINGS.has(key):
		return 0.0
	var idx := AudioServer.get_bus_index(str(BUS_SETTINGS[key]))
	if idx < 0:
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(idx))


func is_bus_muted(key: String) -> bool:
	if not BUS_SETTINGS.has(key):
		return true
	var idx := AudioServer.get_bus_index(str(BUS_SETTINGS[key]))
	return idx < 0 or AudioServer.is_bus_mute(idx)


# ---------------------------------------------------------------- pool

func _setup_pools() -> void:
	for i in range(MAX_UI_PLAYERS):
		var p := AudioStreamPlayer.new()
		p.name = "VoiceUI%d" % i
		p.bus = &"UI"
		p.max_polyphony = 1
		add_child(p)
		_ui_players.append(p)
	for i in range(MAX_SFX_PLAYERS):
		var p := AudioStreamPlayer.new()
		p.name = "VoiceSFX%d" % i
		p.bus = &"SFX"
		p.max_polyphony = 1
		add_child(p)
		_sfx_players.append(p)
	for i in range(MAX_3D_VOICES):
		var p3 := AudioStreamPlayer3D.new()
		p3.name = "Voice3D%d" % i
		p3.bus = &"SFX"
		p3.max_distance = 26.0
		p3.unit_size = 4.0
		p3.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		p3.max_polyphony = 1
		add_child(p3)
		_voices_3d.append({"node": p3, "busy": false, "priority": 0, "started": 0.0, "sound_id": ""})


func _stream_da_path(path: String) -> AudioStream:
	if _streams.has(path):
		return _streams[path] as AudioStream
	if not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path) as AudioStream
	if s != null:
		_streams[path] = s
	return s


func _scegli_stream(id: String) -> AudioStream:
	var paths: Array = AudioBank.paths(id)
	if paths.is_empty():
		return null
	var scelta := 0
	if paths.size() > 1:
		var last := int(_last_variant.get(id, -1))
		for tentativi in range(4):
			scelta = randi() % paths.size()
			if scelta != last:
				break
		_last_variant[id] = scelta
	return _stream_da_path(str(paths[scelta]))


# ---------------------------------------------------------------- riproduzione 2D / UI

func play_ui(id: String, volume_db: float = 0.0, pitch_jitter: float = 0.02) -> bool:
	var stream := _scegli_stream(id)
	if stream == null or _ui_players.is_empty():
		return false
	var p: AudioStreamPlayer = null
	for i in range(_ui_players.size()):
		var candidato := _ui_players[(_ui_index + i) % _ui_players.size()]
		if not candidato.playing:
			p = candidato
			_ui_index = (_ui_index + i + 1) % _ui_players.size()
			break
	if p == null:
		p = _ui_players[_ui_index]
		_ui_index = (_ui_index + 1) % _ui_players.size()
	p.stop()
	p.stream = stream
	p.bus = &"UI"
	p.volume_db = clampf(volume_db + randf_range(-0.8, 0.8), -24.0, 3.0)
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()
	ui_played += 1
	return true


func play_sfx(id: String, volume_db: float = 0.0, pitch_jitter: float = 0.04) -> bool:
	var stream := _scegli_stream(id)
	if stream == null or _sfx_players.is_empty():
		return false
	var p: AudioStreamPlayer = null
	for i in range(_sfx_players.size()):
		var candidato := _sfx_players[(_sfx_index + i) % _sfx_players.size()]
		if not candidato.playing:
			p = candidato
			_sfx_index = (_sfx_index + i + 1) % _sfx_players.size()
			break
	if p == null:
		p = _sfx_players[_sfx_index]
		_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	p.stop()
	p.stream = stream
	p.bus = &"SFX"
	p.volume_db = clampf(volume_db + randf_range(-1.5, 1.5), -24.0, 3.0)
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()
	sfx_played += 1
	return true


# ---------------------------------------------------------------- riproduzione 3D con priorita'

func play_sfx_3d(id: String, pos: Vector3, bus: String = "SFX", priority: int = 2, pitch_jitter: float = 0.06, volume_db: float = 0.0) -> bool:
	var stream := _scegli_stream(id)
	if stream == null or _voices_3d.is_empty():
		return false
	var scelta: Dictionary = {}
	for v in _voices_3d:
		var p := v.get("node") as AudioStreamPlayer3D
		if p != null and not bool(v.get("busy", false)) and not p.playing:
			scelta = v
			break
	if scelta.is_empty():
		var peggiore: Dictionary = {}
		var min_prior := 999
		for v in _voices_3d:
			var pr := int(v.get("priority", 0))
			if pr < min_prior:
				min_prior = pr
				peggiore = v
		if peggiore.is_empty():
			sfx_3d_skipped += 1
			return false
		if priority < min_prior:
			sfx_3d_skipped += 1
			return false
		scelta = peggiore
		var pv := scelta.get("node") as AudioStreamPlayer3D
		if pv != null:
			pv.stop()
	var node := scelta.get("node") as AudioStreamPlayer3D
	if node == null:
		return false
	node.stop()
	node.stream = stream
	node.bus = StringName(bus)
	node.global_position = pos
	node.volume_db = clampf(volume_db + randf_range(-1.5, 1.5), -30.0, 3.0)
	node.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	node.play()
	scelta["busy"] = true
	scelta["priority"] = priority
	scelta["started"] = float(Time.get_ticks_msec()) / 1000.0
	scelta["sound_id"] = id
	sfx_3d_played += 1
	return true


func get_active_3d_voices() -> int:
	var n := 0
	for v in _voices_3d:
		var p := v.get("node") as AudioStreamPlayer3D
		if bool(v.get("busy", false)) and p != null and p.playing:
			n += 1
	return n


func get_max_3d_voices() -> int:
	return _voices_3d.size()


func reset_test_counters() -> void:
	ui_played = 0
	sfx_played = 0
	sfx_3d_played = 0
	sfx_3d_skipped = 0
	rumori_played = 0
	_rumore_timer = 6.0
	_last_rumore_zona.clear()
	for v in _voices_3d:
		var p := v.get("node") as AudioStreamPlayer3D
		if p != null:
			p.stop()
		v["busy"] = false
		v["priority"] = 0
	for p in _ui_players:
		p.stop()
	for p in _sfx_players:
		p.stop()


# ---------------------------------------------------------------- musica / ambiente / passi

func set_zone(zona: String) -> void:
	if _zona == zona:
		return
	_zona = zona
	_aggiorna_musica()


func get_zone() -> String:
	return _zona


func set_area(area: String) -> void:
	## Area/Giudicato corrente ("gallura", "torres", "arborea", "calari",
	## "playground", "menu"): cambia il tema musicale dell'area.
	if _area == area:
		return
	_area = area
	_aggiorna_musica()


func get_area() -> String:
	return _area


func set_time_of_day(ora: float) -> void:
	var nuova := fposmod(ora, 24.0)
	if absf(nuova - _ora) < 0.01:
		return
	_ora = nuova
	var notte_ora := _ora >= 20.0 or _ora < 6.0
	if notte_ora != _notte:
		_notte = notte_ora
		_aggiorna_ambiente()
	_aggiorna_musica()


func get_time_of_day() -> float:
	return _ora


func set_notte(attivo: bool) -> void:
	# Impostato dal ciclo giorno/notte (allineato a e_notte()).
	if _notte == attivo:
		return
	_notte = attivo
	_aggiorna_ambiente()
	_aggiorna_musica()


func is_notte_audio() -> bool:
	return _notte


func set_interno(attivo: bool, tipo: String = "mistero") -> void:
	## tipo: "pozzo" (interno del pozzo sacro), "grotta" (grotta) o "mistero"
	## (domus e nuraghi visitabili). Cambia musica, ambiente e riverbero.
	var nuovo_tipo := tipo if attivo else ""
	if _interno == attivo and _tipo_interno == nuovo_tipo:
		return
	_interno = attivo
	_tipo_interno = nuovo_tipo
	_apply_reverb()
	_aggiorna_ambiente(1.4)
	_aggiorna_musica()


func get_tipo_interno() -> String:
	return _tipo_interno


func set_pioggia(attiva: bool) -> void:
	## Pioggia: cambia musica e ambiente (pioggia fuori, ambiente interno
	## riparato dentro nuraghi/capanne/case/pozzi).
	if _pioggia == attiva:
		return
	_pioggia = attiva
	_aggiorna_ambiente(1.5)
	_aggiorna_musica()


func is_pioggia() -> bool:
	return _pioggia


func _ambience_effettivo(id: String) -> String:
	# Di notte il prato e il bosco lasciano il posto ai suoni notturni.
	if _notte and (id == "prato" or id == "bosco" or id == "villaggio"):
		return "notte"
	return id


func _ambiente_desiderato() -> String:
	if _interno:
		return "pozzo" if _tipo_interno == "pozzo" else "grotta"
	if _pioggia:
		return "pioggia"
	return _ambience_effettivo(_ambience_base)


func _aggiorna_ambiente(fade: float = 1.8) -> void:
	if ambience == null:
		return
	var eff := _ambiente_desiderato()
	if ambience.get_ambiente() != eff:
		ambience.set_ambiente(eff, fade)


func set_ambience(id: String, fade: float = 2.5) -> void:
	_ambience_base = id
	if ambience != null:
		_aggiorna_ambiente(fade)


func flash_pericolo(durata: float = 1.6) -> void:
	_pericolo_timer = maxf(_pericolo_timer, durata)
	_aggiorna_musica()


func set_energia_bassa(attivo: bool) -> void:
	# Energia del giocatore al 30% o meno: musica drammatica (stato "pericolo").
	if _energia_bassa == attivo:
		return
	_energia_bassa = attivo
	_aggiorna_musica()


func is_energia_bassa() -> bool:
	return _energia_bassa


func _tema_area() -> String:
	match _area:
		"gallura":
			return "gallura"
		"torres":
			return "torres"
		"arborea":
			return "arborea"
		"calari":
			return "calari"
		_:
			return "esplorazione"


func _tema_villaggio_area() -> String:
	match _area:
		"gallura":
			return "gallura_villaggio"
		"torres":
			return "torres_villaggio"
		"arborea":
			return "arborea_villaggio"
		"calari":
			return "calari_villaggio"
		_:
			return "villaggio"


func _calcola_stato_musica() -> String:
	if _energia_bassa:
		return "pericolo"
	if _pericolo_timer > 0.0:
		return "pericolo"
	if _area == "menu":
		return "menu"
	if _pioggia:
		return "pioggia"
	if _zona == "silenzio" and not _interno:
		return "nessuna"
	if _interno:
		# Interni visitabili: pozzo sacro con tema dedicato, grotta/domus/nuraghe
		# con il tema del mistero.
		if _tipo_interno == "pozzo":
			return "pozzo"
		return "mistero"
	if _notte:
		# Di notte musica piu' paurosa (drone, dissonanze, rintocchi).
		return "notte"
	var giorno := _ora >= 6.0 and _ora < 20.0
	if not giorno:
		return "notte"
	match _zona:
		"villaggio":
			return _tema_villaggio_area()
		"spiaggia", "costa":
			return "spiaggia"
		"montagna", "foresta", "bosco", "torrente", "esplorazione":
			return _tema_area()
		"pozzo":
			return "mistero"
		"nuraghe", "mistero":
			return "mistero"
		"playground":
			return "esplorazione" if _area == "" else _tema_area()
		_:
			return _tema_area()


func _aggiorna_musica() -> void:
	if music == null:
		return
	var stato := _calcola_stato_musica()
	if music.get_state() != stato:
		music.set_state(stato, 1.5 if _interno else 2.2)


func get_desired_music_state() -> String:
	return _calcola_stato_musica()


func play_music_stinger(state: String = "ricompensa") -> void:
	if music != null:
		music.play_stinger(state)


func play_footstep(surface: String = "erba", running: bool = false, extra_db: float = 0.0) -> bool:
	if footsteps == null:
		return false
	return footsteps.play_footstep(surface, running, extra_db)


# ---------------------------------------------------------------- utilita' di gioco

func play_checkpoint() -> void:
	var ok := play_sfx("checkpoint", -2.0)
	if not ok:
		play_ui("ui_confirm2")


# ---------------------------------------------------------------- rumori ambientali (one-shot)

func imposta_rumori_attivi(attivo: bool) -> void:
	_rumori_attivi = attivo


func zona_rumori_effettiva() -> String:
	if _area == "menu":
		return "silenzio"
	if _interno:
		return "pozzo" if _tipo_interno == "pozzo" else "nuraghe"
	var z := _zona
	if z == "costa":
		z = "spiaggia"
	if z == "" or z == "esplorazione":
		if _area == "gallura" or _area == "arborea":
			z = "bosco"
		elif _area == "calari" or _area == "torres":
			z = "montagna"
	return z


func play_rumore_ambiente(zona_forzata: String = "") -> bool:
	## Riproduce un rumore ambientale (ramo, uccellino, goccia, attrezzo...)
	## in un punto casuale attorno al giocatore. Usato ogni 4-9 secondi.
	var z := _zona if zona_forzata == "" else zona_forzata
	if z == "costa":
		z = "spiaggia"
	if z == "esplorazione" or z == "foresta":
		z = "bosco" if (_area == "gallura" or _area == "arborea") else z
	var ids: Array = AudioBank.rumori_zona(z)
	if ids.is_empty():
		return false
	var scelta := ""
	var ultimo := str(_last_rumore_zona.get(z, ""))
	for _tentativo in range(4):
		scelta = str(ids[randi() % ids.size()])
		if scelta != ultimo or ids.size() <= 1:
			break
	_last_rumore_zona[z] = scelta
	var pl: Node3D = null
	if is_inside_tree():
		pl = get_tree().get_first_node_in_group("player") as Node3D
	var pos := Vector3.ZERO
	if pl != null:
		var ang := randf_range(0.0, TAU)
		var dist := randf_range(5.0, 13.0)
		pos = pl.global_position + Vector3(cos(ang) * dist, randf_range(0.4, 2.6), sin(ang) * dist)
	if not play_sfx_3d(scelta, pos, "SFX", 1, 0.1, -10.0):
		return false
	rumori_played += 1
	return true


func _aggiorna_rumori(delta: float) -> void:
	if not _rumori_attivi:
		return
	_rumore_timer -= delta
	if _rumore_timer > 0.0:
		return
	_rumore_timer = randf_range(4.5, 9.5)
	if _area == "menu" or _zona == "silenzio" or _prestazioni_web():
		return
	if not is_inside_tree():
		return
	var z := zona_rumori_effettiva()
	if z == "silenzio":
		return
	play_rumore_ambiente(z)


func _exit_tree() -> void:
	if music != null:
		music.stop_all()
	if ambience != null:
		ambience.stop_all()
	if footsteps != null:
		footsteps.stop_all()
	for p in _ui_players:
		if p != null:
			p.stop()
			p.stream = null
	for p in _sfx_players:
		if p != null:
			p.stop()
			p.stream = null
	for v in _voices_3d:
		var p3 := v.get("node") as AudioStreamPlayer3D
		if p3 != null:
			p3.stop()
			p3.stream = null
	_streams.clear()
