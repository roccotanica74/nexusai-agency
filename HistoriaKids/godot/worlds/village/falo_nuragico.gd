class_name FaloNuragico
extends Node3D

## Falò di legna con cerchio di pietre: di giorno spento (solo legna e pietre),
## di notte acceso con fiamma animata e luce calda che illumina l'ambiente.

const FIAMMA := preload("res://worlds/village/fiamma_fucina.gd")
const ACCENSIONE := preload("res://systems/interaction/components/torch_ignition_component.gd")
const MODELLO_FOCOLARE := preload("res://assets/models/env/FocolareRustico.glb")

## Zona del mondo e regola giorno/notte: solo una minoranza dei fuochi e'
## sempre accesa; gli altri seguono il ciclo giorno/notte.
var zona: String = "villaggio"
var sempre_acceso: bool = false
var nome_fuoco: String = "falo"

var _fiamma: Node3D
var _luce: OmniLight3D
var _acceso := false
var _inizializzato := false
var _tempo := 0.0
var _particelle: CPUParticles3D


func _ready() -> void:
	add_to_group("fuochi")
	# nuovo modello 3D del focolare rustico (pietre + legna + braci)
	var modello := MODELLO_FOCOLARE.instantiate() as Node3D
	modello.name = "ModelloFocolare"
	add_child(modello)

	# fiamma animata (riuso della fiamma della fucina, ingrandita)
	_fiamma = FIAMMA.new() as Node3D
	_fiamma.name = "FiammaFalo"
	_fiamma.position = Vector3(0.0, 0.30, 0.0)
	_fiamma.scale = Vector3.ONE * 2.2
	add_child(_fiamma)
	for c in _fiamma.get_children():
		if c is CPUParticles3D:
			_particelle = c as CPUParticles3D
	# luce calda del falò (illumina l'ambiente attorno)
	_luce = OmniLight3D.new()
	_luce.name = "LuceFalo"
	_luce.position = Vector3(0.0, 1.25, 0.0)
	_luce.light_color = Color(1.0, 0.56, 0.24)
	_luce.light_energy = 0.0
	_luce.omni_range = 13.5
	_luce.omni_attenuation = 1.1
	_luce.shadow_enabled = false
	add_child(_luce)

	# collisione: non si cammina attraverso il falò
	var corpo := StaticBody3D.new()
	corpo.name = "CollisioneFalo"
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	var forma := CylinderShape3D.new()
	forma.radius = 0.82
	forma.height = 0.75
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(0.0, 0.375, 0.0)
	corpo.add_child(col)
	add_child(corpo)

	# Ogni fuoco del gioco permette di accendere la torcia.
	if get_node_or_null("AccensioneTorcia") == null:
		var accensione := ACCENSIONE.new() as TorchIgnitionComponent
		accensione.name = "AccensioneTorcia"
		accensione.fuel_name = nome_fuoco
		accensione.position = Vector3(0.0, 0.85, 0.0)
		add_child(accensione)

	accendi(false)


func is_acceso() -> bool:
	return _acceso


func accendi(acceso: bool) -> void:
	if acceso == _acceso and _fiamma != null and _inizializzato:
		return
	_acceso = acceso
	if _fiamma == null:
		return
	_inizializzato = true
	_fiamma.visible = acceso
	_fiamma.process_mode = Node.PROCESS_MODE_INHERIT if acceso else Node.PROCESS_MODE_DISABLED
	if _particelle != null:
		_particelle.emitting = acceso
	_luce.visible = acceso
	_luce.light_energy = 3.2 if acceso else 0.0
	if not acceso:
		_tempo = 0.0


func _process(delta: float) -> void:
	if not _acceso:
		return
	_tempo += delta
	var f := sin(_tempo * 9.7) * 0.5 + sin(_tempo * 15.3 + 1.1) * 0.3 + sin(_tempo * 4.3) * 0.2
	_luce.light_energy = 3.1 + f * 0.65
