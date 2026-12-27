extends Node3D

## Casa del pastore sul lato nord-ovest della montagna di Torres: replica
## completa di quella del Monte Pulchiana in Gallura (modello, interno con
## oggetti raccoglibili, focolare, tessitrice, madre con bambino, contadino
## con zappa, fumo dal tetto e 5 pecore che pascolano attorno alla casa).

const CASA_PASTORE := preload("res://assets/models/env/CasaPastore_v01.glb")
const CASA_PASTORE_INTERNO := preload("res://worlds/village/casa_pastore_interno.gd")
const CASA_PASTORE_VITA := preload("res://worlds/village/casa_pastore_vita.gd")
const ANIMALE_PECORA := preload("res://assets/models/animali/ANI001_sheep.glb")
const CASA_DIM := Vector3(8.5, 4.646, 6.926)

var interno: Node3D = null
var _pecore_casa: Array = []
var _ciclo: Node = null
var _ultimo_stato_notte := -1


func _ready() -> void:
	_costruisci_casa()
	# Le pecore vengono aggiunte al mondo (non alla casa ruotata) per usare
	# correttamente il cortile in coordinate mondo.
	_costruisci_pecore_casa()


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
	# collisione scatolare della casa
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
	# luce calda del focolare visibile nell'ingresso rotondo
	var luce := OmniLight3D.new()
	luce.name = "LuceIngressoCasaPastore"
	luce.position = Vector3(2.85, 1.65, CASA_DIM.z * 0.5 + 0.25)
	luce.light_color = Color(1.0, 0.62, 0.30)
	luce.light_energy = 1.1
	luce.omni_range = 5.0
	luce.omni_attenuation = 1.4
	luce.shadow_enabled = false
	add_child(luce)
	# Interno visitabile completo (focolare, baule, vasi, macina, telaio,
	# tessitrice, tavoli, cibi raccoglibili, giaciglio, luci).
	var porta_w := to_global(Vector3(2.7, 0.0, CASA_DIM.z * 0.5 + 0.10))
	var fronte_w := global_transform.basis.z.normalized()
	interno = CASA_PASTORE_INTERNO.new() as Node3D
	interno.name = "CasaPastoreInterno"
	interno.set("esterno_x", porta_w.x)
	interno.set("esterno_z", porta_w.z)
	interno.set("esterno_y", global_position.y)
	interno.set("esterno_fx", fronte_w.x)
	interno.set("esterno_fz", fronte_w.z)
	interno.position = Vector3(0.0, -28.0, 0.0)
	add_child(interno)
	# Vita attorno alla casa: fumo, madre con bambino, contadino con zappa.
	var vita := CASA_PASTORE_VITA.new() as Node3D
	vita.name = "VitaCasaPastore"
	vita.set("interno", interno)
	add_child(vita)


func _costruisci_pecore_casa() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var base := Vector3(global_position.x, 0.0, global_position.z)
	var front := global_transform.basis.z
	front.y = 0.0
	if front.length() < 0.001:
		front = Vector3(0.0, 0.0, 1.0)
	front = front.normalized()
	var lat := Vector3(front.z, 0.0, -front.x)
	var posizioni: Array = [
		Vector2(5.45, 1.25), Vector2(5.45, -2.20), Vector2(-5.45, 1.35),
		Vector2(-5.45, -2.00), Vector2(0.30, 4.85),
	]
	var indice := 0
	for off_v in posizioni:
		indice += 1
		var o: Vector2 = off_v
		var x := base.x + lat.x * o.x + front.x * o.y
		var z := base.z + lat.z * o.x + front.z * o.y
		var pecora := AnimalActor.new()
		pecora.name = "PecoraCasaPastore_%d" % indice
		pecora.animal_id = "pecora"
		pecora.model_scene = ANIMALE_PECORA
		pecora.position = Vector3(x, 0.02, z)
		pecora.rotation.y = fposmod(float(indice) * 1.31, TAU)
		pecora.wander_radius = 2.0 + 0.15 * float(indice % 3)
		pecora.move_speed = 0.46 + 0.04 * float(indice % 3)
		pecora.graze_probability = 0.68
		pecora.stay_on_path = false
		pecora.terrain_node = null
		pecora.flee_radius = 3.8
		pecora.look_distance = 11.5
		pecora.skittish = 0.85
		pecora.flee_time_min = 1.0
		pecora.flee_time_max = 1.6
		pecora.run_speed = 2.7
		pecora.use_yard = true
		pecora.yard_center = base
		pecora.yard_front = front
		pecora.yard_half_lat = 6.3
		pecora.yard_min_front = -3.2
		pecora.yard_max_front = 5.3
		pecora.avoid_center = base
		pecora.avoid_front = front
		pecora.avoid_half_lat = 4.75
		pecora.avoid_half_front = 4.05
		parent.add_child(pecora)
		_pecore_casa.append(pecora)


func _process(_delta: float) -> void:
	# Di notte le pecore del cortile sono ricoverate e non si vedono.
	if _pecore_casa.is_empty():
		return
	if _ciclo == null or not is_instance_valid(_ciclo):
		_ciclo = get_tree().root.find_child("CicloGiornoNotte", true, false)
	var notte := false
	if _ciclo != null and _ciclo.has_method("e_notte"):
		notte = bool(_ciclo.call("e_notte"))
	var stato := 1 if notte else 0
	if stato != _ultimo_stato_notte:
		_ultimo_stato_notte = stato
		for p in _pecore_casa:
			if p != null and is_instance_valid(p):
				(p as Node3D).visible = not notte
