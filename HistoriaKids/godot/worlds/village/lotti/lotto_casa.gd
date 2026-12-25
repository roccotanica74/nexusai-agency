extends Node3D

## Lotto riutilizzabile "Casa del pastore": riusa il modello esterno e
## l'interno visitabile già presenti nel villaggio, senza recinto/pecore/NPC.
## Usato per i lotti acquistabili di categoria house e, come base, farm.

const CASA_PASTORE := preload("res://assets/models/env/CasaPastore_v01.glb")
const CASA_INTERNO := preload("res://worlds/village/casa_pastore_interno.gd")
const CASA_DIM := Vector3(8.5, 4.646, 6.926)

var interno: Node3D = null
var _fumo: CPUParticles3D = null


func _ready() -> void:
	_costruisci_casa()
	_aggiungi_fumo()


func _costruisci_casa() -> void:
	var modello := CASA_PASTORE.instantiate() as Node3D
	modello.name = "Modello"
	add_child(modello)
	for nodo_m in modello.find_children("*", "MeshInstance3D", true, false):
		var mi := nodo_m as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for si in range(mi.mesh.get_surface_count()):
			var mat := mi.get_active_material(si) as BaseMaterial3D
			if mat != null:
				var m2 := mat.duplicate() as BaseMaterial3D
				m2.metallic = 0.0
				m2.roughness = 0.92
				m2.metallic_specular = 0.22
				mi.set_surface_override_material(si, m2)

	var corpo := StaticBody3D.new()
	corpo.name = "CollisioneCasaPastore"
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	add_child(corpo)
	var forma := BoxShape3D.new()
	forma.size = Vector3(CASA_DIM.x * 0.93, 4.2, CASA_DIM.z * 0.92)
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(0.0, forma.size.y * 0.5, 0.0)
	corpo.add_child(col)

	var luce := OmniLight3D.new()
	luce.name = "LuceIngressoCasaPastore"
	luce.position = Vector3(2.85, 1.65, CASA_DIM.z * 0.5 + 0.25)
	luce.light_color = Color(1.0, 0.62, 0.30)
	luce.light_energy = 0.9
	luce.omni_range = 4.5
	luce.omni_attenuation = 1.4
	luce.shadow_enabled = false
	add_child(luce)

	# Interno visitabile riutilizzato dalla Casa del pastore.
	var porta_w := to_global(Vector3(2.7, 0.0, CASA_DIM.z * 0.5 + 0.10))
	var fronte_w := global_transform.basis.z
	interno = CASA_INTERNO.new() as Node3D
	interno.name = "CasaPastoreInterno"
	interno.set("esterno_x", porta_w.x)
	interno.set("esterno_z", porta_w.z)
	interno.set("esterno_y", global_position.y)
	interno.set("esterno_fx", fronte_w.x)
	interno.set("esterno_fz", fronte_w.z)
	interno.position = Vector3(0.0, -28.0, 0.0)
	add_child(interno)


func _aggiungi_fumo() -> void:
	var tex := GradientTexture2D.new()
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	var gtext := Gradient.new()
	gtext.set_color(0, Color(1, 1, 1, 1))
	gtext.set_color(1, Color(1, 1, 1, 0))
	gtext.add_point(0.45, Color(1, 1, 1, 0.55))
	tex.gradient = gtext
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = tex
	mat.albedo_color = Color(0.78, 0.79, 0.82, 1.0)
	mat.vertex_color_use_as_albedo = true
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := QuadMesh.new()
	quad.size = Vector2(1.35, 1.35)
	quad.material = mat
	_fumo = CPUParticles3D.new()
	_fumo.name = "FumoCasaPastore"
	_fumo.mesh = quad
	_fumo.amount = 28
	_fumo.lifetime = 5.8
	_fumo.preprocess = 3.0
	_fumo.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_fumo.emission_sphere_radius = 0.38
	_fumo.direction = Vector3(0.0, 1.0, 0.0)
	_fumo.spread = 10.0
	_fumo.gravity = Vector3(0.18, 0.26, 0.04)
	_fumo.initial_velocity_min = 0.45
	_fumo.initial_velocity_max = 0.95
	_fumo.scale_amount_min = 0.80
	_fumo.scale_amount_max = 1.7
	var curva := Curve.new()
	curva.add_point(Vector2(0.0, 0.40))
	curva.add_point(Vector2(0.4, 1.15))
	curva.add_point(Vector2(1.0, 2.8))
	_fumo.scale_amount_curve = curva
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.78, 0.79, 0.82, 0.0))
	ramp.set_color(1, Color(0.62, 0.64, 0.68, 0.0))
	ramp.add_point(0.14, Color(0.86, 0.87, 0.90, 0.74))
	ramp.add_point(0.65, Color(0.66, 0.68, 0.72, 0.44))
	_fumo.color_ramp = ramp
	_fumo.emitting = true
	_fumo.position = Vector3(-0.8, 4.55, 0.05)
	add_child(_fumo)
