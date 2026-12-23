extends Node3D

## Clone della Casa del pastore (con tutti gli oggetti interni visitabili) vicino
## al fiume e al Nuraghe 12, con recinto per 8 pecore e 5 pecore fuori attorno
## alla casa. Di notte le pecore fuori non si vedono (sono ricoverate), mentre
## quelle nel recinto restano visibili.

const CASA_PASTORE := preload("res://assets/models/env/CasaPastore_v01.glb")
const CASA_INTERNO := preload("res://worlds/village/casa_pastore_interno.gd")
const ANIMALE_PECORA := preload("res://assets/models/animali/ANI001_sheep.glb")

const CASA_DIM := Vector3(8.5, 4.646, 6.926)
## Recinto a ovest/avanti rispetto alla casa (coordinate locali della casa).
const RECINTO_POS := Vector3(-9.6, 0.0, 7.4)
const RECINTO_HALF_X := 4.8
const RECINTO_HALF_Z := 4.2
## 8 posizioni delle pecore dentro il recinto (lat, front).
const PECORE_DENTRO := [
	Vector2(-3.0, -2.4), Vector2(0.0, -2.6), Vector2(3.0, -2.4),
	Vector2(-3.1, 0.1), Vector2(0.1, 0.0), Vector2(3.1, 0.2),
	Vector2(-2.5, 2.6), Vector2(2.5, 2.5),
]
## 5 posizioni delle pecore fuori, intorno alla casa (x, z rispetto al centro casa).
const PECORE_FUORI := [
	Vector2(0.5, 6.8), Vector2(4.5, 6.5), Vector2(8.5, 2.5),
	Vector2(8.0, -3.5), Vector2(3.0, -6.5),
]

var interno: Node3D = null
var recinto: Node3D = null
var _pecore_fuori: Array = []
var _pecore_dentro: Array = []
var _ciclo: Node = null
var _ultimo_stato_notte := -1
var _mat_legno: StandardMaterial3D


func _ready() -> void:
	_costruisci_casa()
	_costruisci_recinto()
	_costruisci_pecore()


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
	corpo.name = "CollisioneCasaPastoreFiume"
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
	luce.name = "LuceIngressoCasaPastoreFiume"
	luce.position = Vector3(2.85, 1.65, CASA_DIM.z * 0.5 + 0.25)
	luce.light_color = Color(1.0, 0.62, 0.30)
	luce.light_energy = 1.1
	luce.omni_range = 5.0
	luce.omni_attenuation = 1.4
	luce.shadow_enabled = false
	add_child(luce)
	# Interno visitabile clonato (stessi oggetti: focolare, baule, vasi, macina,
	# telaio, tessitrice, tavoli, cibi raccoglibili, giaciglio, luci).
	var porta_w := to_global(Vector3(2.7, 0.0, CASA_DIM.z * 0.5 + 0.10))
	var fronte_w := global_transform.basis.z
	interno = CASA_INTERNO.new() as Node3D
	interno.name = "CasaPastoreInternoFiume"
	interno.set("esterno_x", porta_w.x)
	interno.set("esterno_z", porta_w.z)
	interno.set("esterno_y", global_position.y)
	interno.set("esterno_fx", fronte_w.x)
	interno.set("esterno_fz", fronte_w.z)
	interno.position = Vector3(0.0, -28.0, 0.0)
	add_child(interno)


func _costruisci_recinto() -> void:
	recinto = Node3D.new()
	recinto.name = "RecintoPecoreFiume"
	recinto.position = RECINTO_POS
	add_child(recinto)
	_mat_legno = StandardMaterial3D.new()
	_mat_legno.albedo_color = Color(0.45, 0.30, 0.17)
	_mat_legno.roughness = 0.92
	_mat_legno.metallic = 0.0
	_mat_legno.metallic_specular = 0.15
	var corpo := StaticBody3D.new()
	corpo.name = "CollisioneRecintoFiume"
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	recinto.add_child(corpo)
	var hx := RECINTO_HALF_X
	var hz := RECINTO_HALF_Z
	# pali ai 4 lati
	var n_pali_x := 5
	for i in range(n_pali_x + 1):
		var px := -hx + 2.0 * hx * float(i) / float(n_pali_x)
		_palo(recinto, Vector3(px, 0.0, -hz))
		_palo(recinto, Vector3(px, 0.0, hz))
	var n_pali_z := 4
	for i in range(1, n_pali_z):
		var pz := -hz + 2.0 * hz * float(i) / float(n_pali_z)
		_palo(recinto, Vector3(-hx, 0.0, pz))
		_palo(recinto, Vector3(hx, 0.0, pz))
	# traversine orizzontali (due file)
	for y in [0.50, 0.95]:
		_traversa(recinto, Vector3(0.0, float(y), -hz), Vector3(2.0 * hx, 0.08, 0.06))
		_traversa(recinto, Vector3(0.0, float(y), hz), Vector3(2.0 * hx, 0.08, 0.06))
		_traversa(recinto, Vector3(-hx, float(y), 0.0), Vector3(0.06, 0.08, 2.0 * hz))
		_traversa(recinto, Vector3(hx, float(y), 0.0), Vector3(0.06, 0.08, 2.0 * hz))
	# collisione dei 4 lati del recinto
	_col_box(corpo, Vector3(0.0, 0.65, -hz), Vector3(2.0 * hx + 0.2, 1.3, 0.18))
	_col_box(corpo, Vector3(0.0, 0.65, hz), Vector3(2.0 * hx + 0.2, 1.3, 0.18))
	_col_box(corpo, Vector3(-hx, 0.65, 0.0), Vector3(0.18, 1.3, 2.0 * hz + 0.2))
	_col_box(corpo, Vector3(hx, 0.65, 0.0), Vector3(0.18, 1.3, 2.0 * hz + 0.2))


func _palo(radice: Node3D, pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Palo"
	var bm := BoxMesh.new()
	bm.size = Vector3(0.14, 1.30, 0.14)
	mi.mesh = bm
	mi.material_override = _mat_legno
	mi.position = pos + Vector3(0.0, 0.65, 0.0)
	radice.add_child(mi)


func _traversa(radice: Node3D, pos: Vector3, size: Vector3) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Traversa"
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = _mat_legno
	mi.position = pos
	radice.add_child(mi)


func _col_box(radice: Node3D, pos: Vector3, size: Vector3) -> void:
	var forma := BoxShape3D.new()
	forma.size = size
	var cs := CollisionShape3D.new()
	cs.shape = forma
	cs.position = pos
	radice.add_child(cs)


func _costruisci_pecore() -> void:
	var base := Vector3(global_position.x, 0.0, global_position.z)
	var c_rec := base + RECINTO_POS
	# 8 pecore dentro il recinto (restano dentro e visibili anche di notte)
	for i in range(PECORE_DENTRO.size()):
		var off: Vector2 = PECORE_DENTRO[i]
		# coordinate locali al nodo casa (figlio di CasaPastoreFiume)
		var pos := Vector3(RECINTO_POS.x + off.x, 0.02, RECINTO_POS.z + off.y)
		var pecora := _nuova_pecora("PecoraFiume_Dentro%d" % (i + 1), pos, i)
		pecora.use_yard = true
		pecora.yard_center = c_rec
		pecora.yard_front = Vector3(0.0, 0.0, 1.0)
		pecora.yard_half_lat = RECINTO_HALF_X - 0.9
		pecora.yard_min_front = -(RECINTO_HALF_Z - 0.9)
		pecora.yard_max_front = RECINTO_HALF_Z - 0.9
		add_child(pecora)
		_pecore_dentro.append(pecora)
	# 5 pecore fuori, intorno alla casa (di notte non si vedono)
	var yard_c := base + Vector3(5.0, 0.0, 0.0)
	var f3 := Vector3(0.0, 0.0, 1.0)
	for i in range(PECORE_FUORI.size()):
		var off2: Vector2 = PECORE_FUORI[i]
		# coordinate locali al nodo casa (figlio di CasaPastoreFiume)
		var pos2 := Vector3(off2.x, 0.02, off2.y)
		var pecora2 := _nuova_pecora("PecoraFiume_Fuori%d" % (i + 1), pos2, i + 8)
		pecora2.use_yard = true
		pecora2.yard_center = yard_c
		pecora2.yard_front = f3
		pecora2.yard_half_lat = 5.5
		pecora2.yard_min_front = -7.5
		pecora2.yard_max_front = 8.0
		pecora2.avoid_center = base
		pecora2.avoid_front = f3
		pecora2.avoid_half_lat = CASA_DIM.x * 0.5 + 0.65
		pecora2.avoid_half_front = CASA_DIM.z * 0.5 + 0.75
		add_child(pecora2)
		_pecore_fuori.append(pecora2)


func _nuova_pecora(nome: String, pos: Vector3, seme: int) -> AnimalActor:
	var pecora := AnimalActor.new()
	pecora.name = nome
	pecora.animal_id = "pecora"
	pecora.model_scene = ANIMALE_PECORA
	pecora.position = pos
	pecora.rotation.y = fposmod(float(seme) * 1.37, TAU)
	pecora.wander_radius = 1.5 + 0.12 * float(seme % 3)
	pecora.move_speed = 0.42 + 0.04 * float(seme % 3)
	pecora.graze_probability = 0.68
	pecora.stay_on_path = false
	pecora.terrain_node = null
	pecora.flee_radius = 3.2
	pecora.look_distance = 10.5
	pecora.skittish = 0.80
	pecora.flee_time_min = 0.9
	pecora.flee_time_max = 1.5
	pecora.run_speed = 2.3
	return pecora


func _process(_delta: float) -> void:
	# Di notte le sole pecore fuori (intorno alla casa) non si devono vedere.
	if _pecore_fuori.is_empty():
		return
	if _ciclo == null or not is_instance_valid(_ciclo):
		_ciclo = get_tree().root.find_child("CicloGiornoNotte", true, false)
	var notte := false
	if _ciclo != null and _ciclo.has_method("e_notte"):
		notte = bool(_ciclo.call("e_notte"))
	var stato := 1 if notte else 0
	if stato != _ultimo_stato_notte:
		_ultimo_stato_notte = stato
		for p in _pecore_fuori:
			if p != null and is_instance_valid(p):
				(p as Node3D).visible = not notte
