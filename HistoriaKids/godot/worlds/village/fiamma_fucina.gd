class_name FiammaFucina
extends Node3D

## Fuoco animato della fucina: particelle a forma di fiamma, lingua centrale
## pulsante e luce calda tremolante.

const SPRITE_FIAMMA := preload("res://assets/textures/fx/fiamma.png")

var _tempo := 0.0
var _luce: OmniLight3D
var _nucleo: MeshInstance3D
var _particelle: CPUParticles3D


func _ready() -> void:
	_luce = OmniLight3D.new()
	_luce.light_color = Color(1.0, 0.50, 0.15)
	_luce.light_energy = 2.4
	_luce.omni_range = 4.2
	_luce.position = Vector3(0.0, 0.18, 0.05)
	_luce.shadow_enabled = false
	add_child(_luce)

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = SPRITE_FIAMMA
	mat.albedo_color = Color(1.0, 0.92, 0.75, 1.0)
	mat.vertex_color_use_as_albedo = true
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := QuadMesh.new()
	quad.size = Vector2(0.16, 0.28)
	quad.material = mat

	_particelle = CPUParticles3D.new()
	_particelle.mesh = quad
	_particelle.amount = 26
	_particelle.lifetime = 0.65
	_particelle.preprocess = 1.0
	_particelle.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_particelle.emission_sphere_radius = 0.08
	_particelle.direction = Vector3(0.0, 1.0, 0.0)
	_particelle.spread = 13.0
	_particelle.gravity = Vector3(0.0, 0.6, 0.0)
	_particelle.initial_velocity_min = 0.30
	_particelle.initial_velocity_max = 0.72
	_particelle.scale_amount_min = 0.55
	_particelle.scale_amount_max = 1.15
	var scala := Curve.new()
	scala.add_point(Vector2(0.0, 0.55))
	scala.add_point(Vector2(0.30, 1.10))
	scala.add_point(Vector2(1.0, 0.08))
	_particelle.scale_amount_curve = scala
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.90, 0.55, 1.0))
	grad.set_color(1, Color(1.0, 0.20, 0.02, 0.0))
	grad.add_point(0.45, Color(1.0, 0.55, 0.12, 0.9))
	_particelle.color_ramp = grad
	_particelle.emitting = true
	add_child(_particelle)

	# lingua di fuoco centrale (sprite animato)
	_nucleo = MeshInstance3D.new()
	var quad_nucleo := QuadMesh.new()
	quad_nucleo.size = Vector2(0.30, 0.50)
	var mat_nucleo := StandardMaterial3D.new()
	mat_nucleo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_nucleo.albedo_texture = SPRITE_FIAMMA
	mat_nucleo.albedo_color = Color(1.0, 0.95, 0.80, 1.0)
	mat_nucleo.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat_nucleo.billboard_keep_scale = true
	mat_nucleo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_nucleo.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat_nucleo.cull_mode = BaseMaterial3D.CULL_DISABLED
	quad_nucleo.material = mat_nucleo
	_nucleo.mesh = quad_nucleo
	_nucleo.position = Vector3(0.0, 0.10, 0.0)
	add_child(_nucleo)


func _process(delta: float) -> void:
	_tempo += delta
	var f := sin(_tempo * 11.0) * 0.5 + sin(_tempo * 17.3 + 1.2) * 0.3 + sin(_tempo * 5.1) * 0.2
	_luce.light_energy = 2.1 + f * 0.7
	_nucleo.scale = Vector3(0.85 + 0.12 * sin(_tempo * 13.0), 0.90 + 0.25 * f, 1.0)
	_nucleo.rotation.z = 0.10 * sin(_tempo * 7.0)
