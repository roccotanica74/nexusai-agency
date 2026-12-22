class_name FaloNuragico
extends Node3D

## Falò di legna con cerchio di pietre: di giorno spento (solo legna e pietre),
## di notte acceso con fiamma animata e luce calda che illumina l'ambiente.

const FIAMMA := preload("res://worlds/village/fiamma_fucina.gd")
const ACCENSIONE := preload("res://systems/interaction/components/torch_ignition_component.gd")
const STONE_TEX := preload("res://assets/textures/well/pietra_nuraghe.png")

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
	# cerchio di pietre
	var mat_pietra := StandardMaterial3D.new()
	mat_pietra.albedo_color = Color(0.42, 0.39, 0.35)
	mat_pietra.roughness = 1.0
	var mat_pietra2 := StandardMaterial3D.new()
	mat_pietra2.albedo_color = Color(0.34, 0.32, 0.29)
	mat_pietra2.roughness = 1.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in range(9):
		var ang := TAU * float(i) / 9.0 + rng.randf_range(-0.12, 0.12)
		var sfera := SphereMesh.new()
		sfera.radius = 0.20 * rng.randf_range(0.85, 1.25)
		sfera.height = 0.30 * rng.randf_range(0.8, 1.15)
		sfera.radial_segments = 8
		sfera.rings = 4
		var mi := MeshInstance3D.new()
		mi.name = "PietraFalo%d" % i
		mi.mesh = sfera
		mi.material_override = mat_pietra if i % 2 == 0 else mat_pietra2
		mi.position = Vector3(cos(ang) * 0.86, 0.10, sin(ang) * 0.86)
		mi.scale = Vector3(1.15, 0.75, 1.0)
		mi.rotation.y = rng.randf_range(0.0, TAU)
		add_child(mi)
	# cenere / braci al centro
	var cenere := MeshInstance3D.new()
	cenere.name = "Cenere"
	var disco := CylinderMesh.new()
	disco.top_radius = 0.55
	disco.bottom_radius = 0.60
	disco.height = 0.045
	disco.radial_segments = 12
	var mat_cenere := StandardMaterial3D.new()
	mat_cenere.albedo_color = Color(0.10, 0.08, 0.07)
	mat_cenere.roughness = 1.0
	cenere.mesh = disco
	cenere.material_override = mat_cenere
	cenere.position = Vector3(0.0, 0.03, 0.0)
	add_child(cenere)
	# legna: ciocchi in piedi a capanna + due appoggiati
	var mat_legna := StandardMaterial3D.new()
	mat_legna.albedo_color = Color(0.26, 0.16, 0.09)
	mat_legna.roughness = 1.0
	var mat_legna_chiara := StandardMaterial3D.new()
	mat_legna_chiara.albedo_color = Color(0.36, 0.23, 0.13)
	mat_legna_chiara.roughness = 1.0
	for i in range(5):
		var ang := TAU * float(i) / 5.0 + 0.25
		var legno := CylinderMesh.new()
		legno.top_radius = 0.085
		legno.bottom_radius = 0.105
		legno.height = 1.15
		legno.radial_segments = 7
		var cil := MeshInstance3D.new()
		cil.name = "Ciocco%d" % i
		cil.mesh = legno
		cil.material_override = mat_legna if i % 2 == 0 else mat_legna_chiara
		var incl := 0.50
		cil.position = Vector3(cos(ang) * 0.26, 0.50, sin(ang) * 0.26)
		cil.rotation = Vector3(0.0, -ang, 0.0)
		cil.rotate_object_local(Vector3(1.0, 0.0, 0.0), 0.0)
		# inclina verso il centro
		cil.rotation = Vector3(sin(ang) * incl, 0.0, -cos(ang) * incl)
		cil.position = Vector3(cos(ang) * 0.30, 0.48, sin(ang) * 0.30)
		add_child(cil)
	for k in range(2):
		var legno2 := CylinderMesh.new()
		legno2.top_radius = 0.08
		legno2.bottom_radius = 0.09
		legno2.height = 1.25
		legno2.radial_segments = 7
		var cil2 := MeshInstance3D.new()
		cil2.name = "CioccoSdraiato%d" % k
		cil2.mesh = legno2
		cil2.material_override = mat_legna if k == 0 else mat_legna_chiara
		cil2.position = Vector3(0.0, 0.10 + 0.10 * k, 0.0)
		cil2.rotation = Vector3(PI * 0.5, 0.6 + k * 1.2, 0.0)
		add_child(cil2)

	# fiamma animata (riuso della fiamma della fucina, ingrandita)
	_fiamma = FIAMMA.new() as Node3D
	_fiamma.name = "FiammaFalo"
	_fiamma.position = Vector3(0.0, 0.18, 0.0)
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
