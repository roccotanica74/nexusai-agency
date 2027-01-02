class_name Pioggia
extends Node3D

## Pioggia dinamica: la frequenza dipende dal Giudicato (AreaAmbiente):
## Torres ogni 7 minuti, Arborea ~11 minuti, Calari 13 minuti, Gallura ~18 minuti.
## Sotto la pioggia il giocatore perde 5% di energia ogni 5 secondi trascorsi
## allo scoperto. L'unico riparo sono gli interni visitabili (nuraghi, capanne,
## case, pozzi, domus, grotta). Durante la pioggia cambiano musica e ambiente.

signal pioggia_cambiata(attiva: bool)

const INTERVALLO_SECONDI := 780.0
const DURATA_PIOGGIA := 60.0
const SECONDI_ESPOSIZIONE := 5.0
const DANNO_ENERGIA := 5.0
const GRUPPI_RIPARO := ["limite_camera_domus", "limite_camera_pozzo", "interno_ambienti", "riparo_pioggia"]

## Valori effettivi dell'area corrente (impostati da _applica_area).
var intervallo: float = INTERVALLO_SECONDI
var durata: float = DURATA_PIOGGIA

var _timer: float = 0.0
var _pioggia_attiva: bool = false
var _durata_rimasta: float = 0.0
var _esposizione: float = 0.0
var _particelle: CPUParticles3D = null
var _player: Node3D = null
var _check_timer: float = 0.0


func _ready() -> void:
	add_to_group("pioggia")
	_applica_area()
	_crea_particelle()


func _applica_area() -> void:
	var area := GameState.current_area if GameState.current_area != "" else GameState.zona_selezionata
	intervallo = AreaAmbiente.intervallo_pioggia(area)
	durata = AreaAmbiente.durata_pioggia(area)


func _crea_particelle() -> void:
	_particelle = CPUParticles3D.new()
	_particelle.name = "GoccePioggia"
	_particelle.amount = 360
	_particelle.lifetime = 0.9
	_particelle.preprocess = 0.9
	_particelle.local_coords = false
	_particelle.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_particelle.emission_box_extents = Vector3(17.0, 1.5, 17.0)
	_particelle.direction = Vector3(0.18, -1.0, 0.08).normalized()
	_particelle.spread = 2.5
	_particelle.gravity = Vector3(0.0, -22.0, 0.0)
	_particelle.initial_velocity_min = 16.0
	_particelle.initial_velocity_max = 22.0
	_particelle.scale_amount_min = 0.7
	_particelle.scale_amount_max = 1.35
	_particelle.color = Color(0.74, 0.84, 1.0, 0.58)
	var goccia := BoxMesh.new()
	goccia.size = Vector3(0.016, 0.46, 0.016)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.74, 0.84, 1.0, 0.58)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	goccia.material = mat
	_particelle.mesh = goccia
	_particelle.emitting = false
	_particelle.visible = false
	_particelle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_particelle)


func is_pioggia_attiva() -> bool:
	return _pioggia_attiva


func _e_giorno() -> bool:
	if AudioManager == null:
		return true
	if AudioManager.is_notte_audio():
		return false
	var ora := AudioManager.get_time_of_day()
	return ora >= 6.0 and ora < 20.0


func _player_al_riparo(pl: Node3D) -> bool:
	if pl == null:
		return false
	var pos := pl.global_position
	for grp in GRUPPI_RIPARO:
		for n_v in get_tree().get_nodes_in_group(str(grp)):
			if n_v == null or not is_instance_valid(n_v):
				continue
			if n_v.has_method("contiene_player") and bool(n_v.call("contiene_player", pos)):
				return true
	return false


func _process(delta: float) -> void:
	if GameState.modo_visita:
		if _pioggia_attiva:
			_ferma_pioggia()
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player != null:
		global_position = Vector3(_player.global_position.x, _player.global_position.y + 7.5, _player.global_position.z)
	if _player is PlayerController and (_player as PlayerController).frozen:
		return
	if not _pioggia_attiva:
		_timer += delta
		if _timer >= intervallo and _e_giorno():
			_avvia_pioggia()
		return
	_durata_rimasta -= delta
	if _durata_rimasta <= 0.0:
		_ferma_pioggia()
		return
	if _player == null:
		return
	if _player_al_riparo(_player):
		_esposizione = 0.0
		return
	_esposizione += delta
	while _esposizione >= SECONDI_ESPOSIZIONE:
		_esposizione -= SECONDI_ESPOSIZIONE
		if Ui != null and Ui.has_method("danneggia_energia"):
			Ui.call("danneggia_energia", DANNO_ENERGIA)
		if Ui != null and Ui.has_method("show_toast"):
			Ui.show_toast("Pioggia! -5% energia: ripara dentro nuraghi, capanne, case o pozzi.")


func _avvia_pioggia() -> void:
	if _pioggia_attiva:
		return
	_pioggia_attiva = true
	_durata_rimasta = durata
	_esposizione = 0.0
	_timer = 0.0
	_check_timer = 0.0
	if _particelle != null:
		_particelle.visible = true
		_particelle.emitting = true
	if AudioManager != null and AudioManager.has_method("set_pioggia"):
		AudioManager.call("set_pioggia", true)
	if Ui != null:
		Ui.show_toast("Comincia a piovere! Riparati dentro nuraghi, capanne, case o pozzi.")
	pioggia_cambiata.emit(true)


func _ferma_pioggia() -> void:
	if not _pioggia_attiva:
		return
	_pioggia_attiva = false
	_durata_rimasta = 0.0
	_esposizione = 0.0
	if _particelle != null:
		_particelle.emitting = false
		_particelle.visible = false
	if AudioManager != null and AudioManager.has_method("set_pioggia"):
		AudioManager.call("set_pioggia", false)
	pioggia_cambiata.emit(false)


func forza_pioggia(attiva: bool) -> void:
	if attiva:
		_avvia_pioggia()
	else:
		_ferma_pioggia()


func _exit_tree() -> void:
	if _pioggia_attiva:
		_ferma_pioggia()
