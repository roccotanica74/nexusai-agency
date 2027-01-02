extends StaticBody3D

## Lotto riutilizzabile "Capanna": base della Capanna del Capotribù con interno
## visitabile, senza NPC, missione o oggetti della Missione 1.
## Usato per i lotti acquistabili di categoria hut e, come base, workshop.

const MURO := preload("res://assets/models/capanna_visitabile/Muro_v01.glb")
const TETTO := preload("res://assets/models/capanna_visitabile/Tetto_v01.glb")
const PAVIMENTO := preload("res://assets/models/capanna_visitabile/Pavimento_v01.glb")
const ARREDI := preload("res://assets/models/capanna_visitabile/Arredi_v01.glb")
const FORNO := preload("res://assets/models/capanna_visitabile/Forno_v01.glb")
const SCAFFALE := preload("res://assets/models/capanna_visitabile/Scaffale_v01.glb")
const FIAMMA := preload("res://worlds/village/fiamma_fucina.gd")

var _fumo: CPUParticles3D = null


func contiene_player(pos_globale: Vector3) -> bool:
	# Riparo dalla pioggia: dentro il cerchio della capanna.
	var lp := to_local(pos_globale)
	return Vector2(lp.x, lp.z).length() < 2.65 and lp.y > -0.3 and lp.y < 3.0


func _ready() -> void:
	add_to_group("riparo_pioggia")
	collision_layer = 1
	collision_mask = 0
	_costruisci()
	PintadereMondo.popola_interno(self, [
		Vector3(-2.2, 0.05, 1.6),
		Vector3(2.2, 0.05, 1.4),
		Vector3(0.0, 0.05, 1.9),
	])


func _costruisci() -> void:
	var muro := MURO.instantiate() as Node3D
	muro.name = "Muro"
	add_child(muro)
	var pavimento := PAVIMENTO.instantiate() as Node3D
	pavimento.name = "Pavimento"
	add_child(pavimento)
	var tetto := TETTO.instantiate() as Node3D
	tetto.name = "Tetto"
	tetto.position.y = 2.4
	add_child(tetto)
	var arredi := ARREDI.instantiate() as Node3D
	arredi.name = "ArrediInterni"
	arredi.position = Vector3(0.0, 0.0, -0.85)
	add_child(arredi)

	var forno := FORNO.instantiate() as Node3D
	forno.name = "FornoFucina"
	forno.position = Vector3(-1.70, 0.02, -0.40)
	forno.rotation.y = deg_to_rad(35.0)
	add_child(forno)
	var fiamma := FIAMMA.new() as Node3D
	fiamma.name = "FuocoFucina"
	fiamma.position = Vector3(0.0, 0.36, 0.56)
	forno.add_child(fiamma)
	var acc_fucina := TorchIgnitionComponent.new()
	acc_fucina.name = "AccensioneTorciaFucina"
	acc_fucina.fuel_name = "fuoco della fucina"
	acc_fucina.position = Vector3(0.0, 0.25, 0.05)
	fiamma.add_child(acc_fucina)

	var scaffale := SCAFFALE.instantiate() as Node3D
	scaffale.name = "ScaffaleVasi"
	scaffale.position = Vector3(1.55, 0.02, -1.95)
	scaffale.rotation.y = deg_to_rad(-38.5)
	add_child(scaffale)

	var luce := OmniLight3D.new()
	luce.name = "LuceInterna"
	luce.position = Vector3(0.0, 2.05, 0.15)
	luce.light_color = Color(1.0, 0.78, 0.50)
	luce.light_energy = 1.2
	luce.omni_range = 5.5
	luce.shadow_enabled = false
	add_child(luce)

	# Collisione muratura: 24 settori con varco frontale (+Z locale), come la capanna del Capotribù.
	var r_medio := 3.2
	var spessore := 0.6
	var altezza := 2.4
	var gap := deg_to_rad(11.5)
	var settori := 24
	var passo := (TAU - 2.0 * gap) / float(settori)
	for i in range(settori):
		var a0 := gap + passo * float(i)
		var ac := a0 + passo * 0.5
		var larghezza := 2.0 * r_medio * sin(passo * 0.5) * 1.05
		var forma := BoxShape3D.new()
		forma.size = Vector3(larghezza, altezza, spessore)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(sin(ac) * r_medio, altezza * 0.5, cos(ac) * r_medio)
		col.rotation.y = ac
		add_child(col)
	var architrave := BoxShape3D.new()
	architrave.size = Vector3(1.5, 0.5, spessore)
	var col_arch := CollisionShape3D.new()
	col_arch.shape = architrave
	col_arch.position = Vector3(0.0, 1.9 + 0.25, r_medio)
	add_child(col_arch)
	var forma_tetto := CylinderShape3D.new()
	forma_tetto.radius = 3.4
	forma_tetto.height = 2.4
	var col_tetto := CollisionShape3D.new()
	col_tetto.shape = forma_tetto
	col_tetto.position = Vector3(0.0, 2.4 + 1.2, 0.0)
	add_child(col_tetto)
	var forma_banco := BoxShape3D.new()
	forma_banco.size = Vector3(1.15, 0.55, 1.9)
	var col_banco := CollisionShape3D.new()
	col_banco.shape = forma_banco
	col_banco.position = Vector3(0.0, 0.28, -0.30)
	add_child(col_banco)
	var forma_forno := CylinderShape3D.new()
	forma_forno.radius = 0.86
	forma_forno.height = 1.25
	var col_forno := CollisionShape3D.new()
	col_forno.shape = forma_forno
	col_forno.position = Vector3(-1.70, 0.625, -0.40)
	add_child(col_forno)
	var forma_scaffale := BoxShape3D.new()
	forma_scaffale.size = Vector3(1.65, 1.55, 0.36)
	var col_scaffale := CollisionShape3D.new()
	col_scaffale.shape = forma_scaffale
	col_scaffale.position = Vector3(1.55, 0.80, -1.95)
	col_scaffale.rotation.y = deg_to_rad(-38.5)
	add_child(col_scaffale)

	_aggiungi_fumo()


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
	mat.albedo_color = Color(0.74, 0.76, 0.80, 1.0)
	mat.vertex_color_use_as_albedo = true
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := QuadMesh.new()
	quad.size = Vector2(1.9, 1.9)
	quad.material = mat
	_fumo = CPUParticles3D.new()
	_fumo.name = "FumoCapanna"
	_fumo.mesh = quad
	_fumo.amount = 32
	_fumo.lifetime = 9.5
	_fumo.preprocess = 4.5
	_fumo.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_fumo.emission_sphere_radius = 0.50
	_fumo.direction = Vector3(0.05, 1.0, 0.0)
	_fumo.spread = 11.0
	_fumo.gravity = Vector3(0.42, 0.55, 0.08)
	_fumo.initial_velocity_min = 0.55
	_fumo.initial_velocity_max = 1.20
	_fumo.scale_amount_min = 1.0
	_fumo.scale_amount_max = 2.2
	var curva := Curve.new()
	curva.add_point(Vector2(0.0, 0.55))
	curva.add_point(Vector2(0.25, 1.25))
	curva.add_point(Vector2(0.65, 3.0))
	curva.add_point(Vector2(1.0, 5.8))
	_fumo.scale_amount_curve = curva
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.80, 0.81, 0.84, 0.0))
	ramp.set_color(1, Color(0.66, 0.68, 0.72, 0.0))
	ramp.add_point(0.10, Color(0.92, 0.93, 0.96, 0.88))
	ramp.add_point(0.55, Color(0.78, 0.80, 0.84, 0.68))
	ramp.add_point(0.82, Color(0.68, 0.70, 0.74, 0.32))
	_fumo.color_ramp = ramp
	_fumo.emitting = true
	_fumo.position = Vector3(0.0, 5.1, 0.0)
	add_child(_fumo)
