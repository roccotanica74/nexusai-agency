class_name FlammableComponent
extends Interactable

## Braciere / oggetto infiammabile: si accende con una torcia accesa.
## Costruisce da solo luce calda, particelle e nucleo della fiamma.

const SPRITE_FIAMMA := preload("res://assets/textures/fx/fiamma.png")

signal ignited
signal estinto

@export var fuel_name: String = "braciere"
@export var objective_id: String = ""
@export var lit: bool = false
@export var needs_torch: bool = true
@export var light_energy: float = 2.8
@export var light_range: float = 7.0
@export var light_color: Color = Color(1.0, 0.58, 0.22)
## true quando il fuoco usa gia' una fiamma propria (es. FaloNuragico):
## il componente resta solo l'interazione, senza aggiungere un'altra fiamma.
@export var senza_visuale: bool = false

var _luce: OmniLight3D
var _particelle: CPUParticles3D
var _nucleo: MeshInstance3D
var _t := 0.0
var _rampa_luce := 1.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	prompt_text = "Accendi: " + fuel_name
	_assicura_forma()
	if not senza_visuale:
		_costruisci_visivo()
	_applica_stato()


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var s := SphereShape3D.new()
	s.radius = 0.95
	cs.shape = s
	cs.position = Vector3(0.0, 0.2, 0.0)
	add_child(cs)


func _costruisci_visivo() -> void:
	_luce = OmniLight3D.new()
	_luce.name = "LuceFuoco"
	_luce.position = Vector3(0.0, 0.55, 0.0)
	_luce.light_color = light_color
	_luce.light_energy = light_energy
	_luce.omni_range = light_range
	_luce.omni_attenuation = 1.1
	_luce.shadow_enabled = false
	add_child(_luce)

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = SPRITE_FIAMMA
	mat.albedo_color = Color(1.0, 0.92, 0.72, 1.0)
	mat.vertex_color_use_as_albedo = true
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := QuadMesh.new()
	quad.size = Vector2(0.22, 0.38)
	quad.material = mat

	_particelle = CPUParticles3D.new()
	_particelle.name = "ParticelleFuoco"
	_particelle.mesh = quad
	_particelle.amount = 18
	_particelle.lifetime = 0.55
	_particelle.preprocess = 1.0
	_particelle.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_particelle.emission_sphere_radius = 0.08
	_particelle.direction = Vector3.UP
	_particelle.spread = 12.0
	_particelle.gravity = Vector3(0.0, 0.5, 0.0)
	_particelle.initial_velocity_min = 0.25
	_particelle.initial_velocity_max = 0.6
	_particelle.scale_amount_min = 0.5
	_particelle.scale_amount_max = 1.0
	add_child(_particelle)

	_nucleo = MeshInstance3D.new()
	_nucleo.name = "NucleoFiamma"
	var q2 := QuadMesh.new()
	q2.size = Vector2(0.30, 0.46)
	var m2 := StandardMaterial3D.new()
	m2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m2.albedo_texture = SPRITE_FIAMMA
	m2.albedo_color = Color(1.0, 0.95, 0.8, 1.0)
	m2.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m2.billboard_keep_scale = true
	m2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m2.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m2.cull_mode = BaseMaterial3D.CULL_DISABLED
	q2.material = m2
	_nucleo.mesh = q2
	_nucleo.position = Vector3(0.0, 0.22, 0.0)
	add_child(_nucleo)


func _applica_stato() -> void:
	if _luce != null:
		_luce.visible = lit
		_luce.light_energy = light_energy * (maxf(_rampa_luce, 0.0) if lit else 0.0)
	if _particelle != null:
		_particelle.emitting = lit
		_particelle.visible = lit
	if _nucleo != null:
		_nucleo.visible = lit


func _process(delta: float) -> void:
	_t += delta
	if not lit or _luce == null:
		return
	# illuminazione graduale dopo l'accensione (circa 1,2 s)
	_rampa_luce = minf(1.0, _rampa_luce + delta * 0.85)
	var rampa := _rampa_luce * _rampa_luce * (3.0 - 2.0 * _rampa_luce)
	_luce.light_energy = light_energy * rampa * (0.88 + 0.12 * sin(_t * 11.0) + 0.05 * sin(_t * 17.3))
	if _particelle != null:
		_particelle.amount = int(round(18.0 * maxf(rampa, 0.25)))


func can_interact() -> bool:
	return enabled and not lit and is_visible_in_tree()


func get_prompt() -> String:
	return "Accendi con la torcia: " + fuel_name


func interact() -> void:
	if lit:
		return
	if needs_torch:
		var p = get_tree().get_first_node_in_group("player")
		var acceso := false
		if p != null and p.has_method("is_torch_lit"):
			acceso = bool(p.call("is_torch_lit"))
		if not acceso:
			if Ui != null:
				Ui.show_toast("Serve una torcia accesa: premi F")
			return
	ignite()


func ignite() -> void:
	if lit:
		return
	lit = true
	enabled = false
	_rampa_luce = 0.0
	_applica_stato()
	AudioManager.play_sfx_3d("torch_ignite", global_position, "SFX", 2, 0.05, -2.0)
	ignited.emit()
	if objective_id != "":
		Quests.notify_event("light", objective_id)
	# Monete del Tempo: prima accensione di ogni fuoco (una tantum).
	var chiave_fuoco := "fuoco." + (objective_id if objective_id != "" else str(global_position.snapped(Vector3(0.5, 0.5, 0.5))))
	if GameState.award_once(chiave_fuoco, ProgressionRules.coins_for("fuoco")):
		if Ui != null:
			Ui.show_toast("Fuoco acceso! (+%d monete)" % ProgressionRules.coins_for("fuoco"))
	elif Ui != null:
		Ui.show_toast("Fuoco acceso!")


func ripristina_acceso(v: bool) -> void:
	lit = v
	enabled = not v
	_rampa_luce = 1.0 if v else 0.0
	_applica_stato()


func estingui() -> void:
	if not lit:
		return
	lit = false
	enabled = true
	_rampa_luce = 0.0
	_applica_stato()
	estinto.emit()
	AudioManager.play_sfx_3d("fire_out", global_position, "SFX", 2, 0.05, -2.0)
