extends Node3D

## Fuoco notturno sulla cima di una torre nuragica (non entra nel gruppo
## "fuochi" dei Falò di gioco: si accende solo di notte e non altera il
## rapporto ~30% dei fuochi sempre accesi). La dimensione del fuoco varia
## con la proprieta' "dimensione": piccola sui monotorre, media su Santu
## Antine, grande su Nuraghe Losa.

const FIAMMA := preload("res://worlds/village/fiamma_fucina.gd")

var dimensione := 0.55
var _fiamma: Node3D = null
var _luce: OmniLight3D = null
var _alone: MeshInstance3D = null
var _acceso := false
var _inizializzato := false
var _ciclo: Node = null


func _ready() -> void:
	_costruisci_base()
	# fiamma animata (riuso della fiamma della fucina)
	_fiamma = FIAMMA.new() as Node3D
	_fiamma.name = "FiammaTorre"
	_fiamma.position = Vector3(0.0, 0.22 * dimensione, 0.0)
	_fiamma.scale = Vector3.ONE * (1.0 + 1.8 * dimensione)
	add_child(_fiamma)
	# alone luminoso per rendere il fuoco visibile anche da lontano
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = preload("res://assets/textures/fx/fiamma.png")
	mat.albedo_color = Color(1.0, 0.72, 0.32, 0.85)
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var q := QuadMesh.new()
	var lato := 1.5 + 2.2 * dimensione
	q.size = Vector2(lato, lato * 1.25)
	q.material = mat
	_alone = MeshInstance3D.new()
	_alone.name = "AloneFuocoTorre"
	_alone.mesh = q
	_alone.position = Vector3(0.0, (0.45 + 0.4 * dimensione), 0.0)
	_alone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_alone)
	# luce calda ampia sulla cima della torre
	_luce = OmniLight3D.new()
	_luce.name = "LuceFuocoTorre"
	_luce.position = Vector3(0.0, 0.7 * dimensione + 0.4, 0.0)
	_luce.light_color = Color(1.0, 0.55, 0.22)
	_luce.light_energy = 2.0 + 2.6 * dimensione
	_luce.omni_range = 7.5 + 12.0 * dimensione
	_luce.omni_attenuation = 1.0
	_luce.shadow_enabled = false
	add_child(_luce)
	accendi(false)


func _costruisci_base() -> void:
	var base := Node3D.new()
	base.name = "BaseFuocoTorre"
	base.scale = Vector3.ONE * maxf(0.45, dimensione)
	add_child(base)
	var mat_pietra := StandardMaterial3D.new()
	mat_pietra.albedo_color = Color(0.34, 0.32, 0.29)
	mat_pietra.roughness = 1.0
	var mat_legno := StandardMaterial3D.new()
	mat_legno.albedo_color = Color(0.28, 0.17, 0.09)
	mat_legno.roughness = 1.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 4519
	for i in range(7):
		var ang := TAU * float(i) / 7.0
		var s := SphereMesh.new()
		s.radius = 0.20
		s.height = 0.30
		s.radial_segments = 8
		s.rings = 4
		var mi := MeshInstance3D.new()
		mi.name = "PietraTorre%d" % i
		mi.mesh = s
		mi.material_override = mat_pietra
		mi.position = Vector3(cos(ang) * 0.80, 0.10, sin(ang) * 0.80)
		mi.scale = Vector3(1.15, 0.75, 1.0)
		mi.rotation.y = rng.randf_range(0.0, TAU)
		base.add_child(mi)
	var cenere := MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = 0.52
	disco.bottom_radius = 0.58
	disco.height = 0.05
	disco.radial_segments = 12
	var mat_cenere := StandardMaterial3D.new()
	mat_cenere.albedo_color = Color(0.09, 0.07, 0.06)
	mat_cenere.roughness = 1.0
	cenere.mesh = disco
	cenere.material_override = mat_cenere
	cenere.position = Vector3(0.0, 0.04, 0.0)
	base.add_child(cenere)
	for i in range(4):
		var ang := TAU * float(i) / 4.0 + 0.4
		var cil := MeshInstance3D.new()
		var legno := CylinderMesh.new()
		legno.top_radius = 0.075
		legno.bottom_radius = 0.09
		legno.height = 0.95
		legno.radial_segments = 7
		cil.mesh = legno
		cil.material_override = mat_legno
		cil.position = Vector3(cos(ang) * 0.18, 0.16, sin(ang) * 0.18)
		cil.rotation = Vector3(0.95, -ang, 0.35)
		base.add_child(cil)


func is_acceso() -> bool:
	return _acceso


func accendi(acceso: bool) -> void:
	_acceso = acceso
	if _fiamma != null:
		_fiamma.visible = acceso
		_fiamma.process_mode = Node.PROCESS_MODE_INHERIT if acceso else Node.PROCESS_MODE_DISABLED
	if _luce != null:
		_luce.visible = acceso
	if _alone != null:
		_alone.visible = acceso


func _process(_delta: float) -> void:
	if _ciclo == null or not is_instance_valid(_ciclo):
		_ciclo = get_tree().root.find_child("CicloGiornoNotte", true, false)
	if _ciclo == null:
		return
	var acceso := false
	if _ciclo.has_method("e_notte"):
		acceso = bool(_ciclo.call("e_notte"))
	var deve := acceso
	if deve != _acceso:
		accendi(deve)
