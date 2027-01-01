extends Node3D

## Interno visitabile della Casa del pastore: sala rettangolare con travi e
## tetto di canne, pilastro centrale dipinto con simboli rossi, focolare in
## pietra, panche in legno, mensole; arredi 3D generati da Replicate dalle
## immagini Desktop\oggetti: focolare nuragico, baule in legno e bronzo,
## grande vaso in terracotta, vaso decorato, macina in granito e telaio.
## Si entra dalla porta esterna della casa e si esce camminando verso l'uscita.

const TEX_TERRA := preload("res://assets/textures/ground/dirt_path.png")
const TEX_ROCCIA := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const FIAMMA := preload("res://assets/textures/fx/fiamma.png")
const FOCOLARE := preload("res://assets/models/casa_pastore/FocolareNuragico.glb")
const BAULE := preload("res://assets/models/casa_pastore/BauleLegnoBronzo.glb")
const VASO_GRANDE := preload("res://assets/models/casa_pastore/VasoGrandeTerracotta.glb")
const VASO_DECORATO := preload("res://assets/models/casa_pastore/VasoDecoratoTerracotta.glb")
const MACINA := preload("res://assets/models/casa_pastore/MacinaGranito.glb")
const TELAIO := preload("res://assets/models/casa_pastore/TelaioLegno.glb")
const TESSITRICE := preload("res://assets/models/personaggi/Tessitrice_sarda_rig.glb")
const TAVOLINO := preload("res://assets/models/cibo/TavolinoRustico.glb")
const TAVOLO_NURAGICO := preload("res://assets/models/cibo/TavoloNuragico.glb")
const PAGNOTTA := preload("res://assets/models/cibo/Pagnotta.glb")
const FORMAGGIO := preload("res://assets/models/cibo/Formaggio.glb")
const BANCHETTO := preload("res://assets/models/cibo/Banchetto.glb")
const BORRACCIA := preload("res://assets/models/cibo/Borraccia.glb")
const GIACIGLIO := preload("res://assets/models/cibo/Giaciglio.glb")

const X0 := -4.2
const X1 := 4.2
const Z0 := -3.6
const Z1 := 3.2
const H_EAVE := 2.7
const H_RIDGE := 4.05
const DOOR_X := 2.6
const DOOR_W := 1.15
const DOOR_H := 2.1
const PILLAR_X := -0.7
const PILLAR_Z := -0.5
const HEARTH_X := 0.35
const HEARTH_Z := 0.75
const TESSITRICE_X := -2.85
const TESSITRICE_Z := -0.95
const TESSITRICE_ROT_Y := 90.0

# configurazione esterna (porta della casa nel mondo)
var esterno_x := 0.0
var esterno_z := 0.0
var esterno_y := 0.0
var esterno_fx := 0.0
var esterno_fz := 1.0

var _player: CharacterBody3D = null
var _dentro := false
var _cooldown := 0.0
var _tempo := 0.0
var _fisica: StaticBody3D = null
var _luce_fuoco: OmniLight3D = null
var _fiamme: Array = []
var _pannello_porta: MeshInstance3D = null
var _mat_luce_porta: StandardMaterial3D = null
var _mat_legno: StandardMaterial3D
var _mat_legno_scuro: StandardMaterial3D
var _mat_legno_chiaro: StandardMaterial3D
var _mat_muro: StandardMaterial3D
var _mat_pietra: StandardMaterial3D
var _mat_pav: StandardMaterial3D
var _mat_canna: StandardMaterial3D
var _mat_paglia: StandardMaterial3D
var _mat_pelo: StandardMaterial3D
var _mat_pelo_scuro: StandardMaterial3D
var _mat_terracotta: StandardMaterial3D
var _mat_ferro: StandardMaterial3D
var _mat_rosso: StandardMaterial3D
var _mat_verde: StandardMaterial3D


func _ready() -> void:
	add_to_group("riparo_pioggia")
	_crea_materiali()
	_fisica = StaticBody3D.new()
	_fisica.name = "CollisioneCasaPastoreInterno"
	_fisica.collision_layer = 1
	_fisica.collision_mask = 0
	add_child(_fisica)
	_costruisci_pavimento()
	_costruisci_mura()
	_costruisci_tetto()
	_costruisci_pilastro()
	_costruisci_focolare()
	_costruisci_arredi()
	_costruisci_tessitrice()
	_costruisci_cibo()
	_costruisci_luci()
	PintadereMondo.popola_interno(self, [
		Vector3(-3.1, 0.05, 2.1),
		Vector3(3.5, 0.05, -2.7),
		Vector3(0.1, 0.05, -2.8),
	])


# ================================================================ materiali
func _mat(tinta: Color, rough: float = 0.95, tex: Texture2D = null, uv: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tinta
	if tex != null:
		m.albedo_texture = tex
		m.uv1_scale = Vector3(uv, uv, uv)
	m.roughness = rough
	m.metallic = 0.0
	m.metallic_specular = 0.16
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _tex_trama(col_base: Color, col_scuro: Color) -> ImageTexture:
	# Tessitura a intreccio per canne, stuoie e graticciato del tetto.
	var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in range(64):
		for x in range(64):
			var riga := int(x / 8) % 2
			var colonna := int(y / 8) % 2
			var lista := ((x + riga * 2) % 8) < 2 or ((y + colonna * 2) % 8) < 2
			var c := col_scuro if lista else col_base
			var v := 0.90 + 0.10 * sin(float(x + y) * 0.7)
			img.set_pixel(x, y, Color(c.r * v, c.g * v, c.b * v, 1.0))
	var txt := ImageTexture.create_from_image(img)
	return txt


func _crea_materiali() -> void:
	_mat_legno = _mat(Color(0.46, 0.30, 0.17), 0.88)
	_mat_legno_scuro = _mat(Color(0.29, 0.18, 0.09), 0.92)
	_mat_legno_chiaro = _mat(Color(0.60, 0.42, 0.24), 0.86)
	_mat_muro = _mat(Color(0.66, 0.53, 0.39), 1.0, TEX_ROCCIA, 1.1)
	_mat_pietra = _mat(Color(0.56, 0.52, 0.47), 1.0, TEX_ROCCIA, 1.3)
	_mat_pav = _mat(Color(0.76, 0.66, 0.53), 1.0, TEX_TERRA, 0.55)
	_mat_canna = _mat(Color(0.74, 0.56, 0.31), 0.95, _tex_trama(Color(0.74, 0.56, 0.31), Color(0.50, 0.35, 0.17)), 5.0)
	_mat_paglia = _mat(Color(0.60, 0.45, 0.26), 0.95, _tex_trama(Color(0.62, 0.47, 0.27), Color(0.36, 0.25, 0.13)), 4.0)
	_mat_pelo = _mat(Color(0.84, 0.76, 0.62), 1.0)
	_mat_pelo_scuro = _mat(Color(0.52, 0.40, 0.28), 1.0)
	_mat_terracotta = _mat(Color(0.55, 0.31, 0.18), 0.86)
	_mat_ferro = _mat(Color(0.14, 0.12, 0.11), 0.7)
	_mat_rosso = _mat(Color(0.58, 0.14, 0.07), 1.0)
	_mat_verde = _mat(Color(0.34, 0.40, 0.19), 0.95)


# ================================================================ helper geometria
func _box(nome: String, centro: Vector3, size: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nome
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = centro
	mi.rotation_degrees = rot
	add_child(mi)
	return mi


func _cil(nome: String, centro: Vector3, r_sup: float, r_inf: float, h: float, mat: Material, rot: Vector3 = Vector3.ZERO, segs: int = 10) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nome
	var cm := CylinderMesh.new()
	cm.top_radius = r_sup
	cm.bottom_radius = r_inf
	cm.height = h
	cm.radial_segments = segs
	cm.rings = 2
	mi.mesh = cm
	mi.material_override = mat
	mi.position = centro
	mi.rotation_degrees = rot
	add_child(mi)
	return mi


func _sfera(nome: String, centro: Vector3, scale: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, segs: int = 12) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nome
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = segs
	sm.rings = maxi(4, int(segs * 0.5))
	mi.mesh = sm
	mi.material_override = mat
	mi.position = centro
	mi.scale = scale
	mi.rotation_degrees = rot
	add_child(mi)
	return mi


func _col_box(centro: Vector3, size: Vector3, rot_y: float = 0.0) -> void:
	var f := BoxShape3D.new()
	f.size = size
	var cs := CollisionShape3D.new()
	cs.shape = f
	cs.position = centro
	cs.rotation.y = rot_y
	_fisica.add_child(cs)


func _col_cil(centro: Vector3, raggio: float, altezza: float) -> void:
	var f := CylinderShape3D.new()
	f.radius = raggio
	f.height = altezza
	var cs := CollisionShape3D.new()
	cs.shape = f
	cs.position = centro
	_fisica.add_child(cs)


func _gable(nome: String, z: float, guarda_avanti: bool) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := Vector3(0.0, 0.0, 1.0 if guarda_avanti else -1.0)
	var a := Vector3(X0 - 0.28, H_EAVE, z)
	var b := Vector3(X1 + 0.28, H_EAVE, z)
	var c := Vector3(0.0, H_RIDGE, z)
	if guarda_avanti:
		st.set_normal(n); st.set_uv(Vector2(0, 0)); st.add_vertex(a)
		st.set_normal(n); st.set_uv(Vector2(1, 0)); st.add_vertex(b)
		st.set_normal(n); st.set_uv(Vector2(0.5, 1)); st.add_vertex(c)
	else:
		st.set_normal(n); st.set_uv(Vector2(0, 0)); st.add_vertex(b)
		st.set_normal(n); st.set_uv(Vector2(1, 0)); st.add_vertex(a)
		st.set_normal(n); st.set_uv(Vector2(0.5, 1)); st.add_vertex(c)
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.mesh = st.commit()
	mi.material_override = _mat_muro
	add_child(mi)


func _metti_oggetto(nome: String, scena: PackedScene, pos: Vector3, rot_y: float = 0.0, scala: float = 1.0) -> Node3D:
	if scena == null:
		return null
	var sc := scena.instantiate() as Node3D
	if sc == null:
		return null
	sc.name = nome
	sc.position = pos
	sc.rotation_degrees = Vector3(0.0, rot_y, 0.0)
	sc.scale = Vector3.ONE * scala
	add_child(sc)
	return sc


# ================================================================ pavimento e mura
func _costruisci_pavimento() -> void:
	var zc := (Z0 - 0.4 + Z1 + 1.3) * 0.5
	var zl := (Z1 + 1.3) - (Z0 - 0.4)
	_box("PavimentoTerra", Vector3(0.0, -0.08, zc), Vector3(X1 - X0 + 0.9, 0.16, zl), _mat_pav)
	_col_box(Vector3(0.0, -0.08, zc), Vector3(X1 - X0 + 0.9, 0.16, zl))


func _muro_due_toni(nome: String, centro: Vector3, size: Vector3) -> void:
	# base in pietra fino a 0,78 m, alzato in terra battuta/intonaco
	var h_pietra := 0.78
	_box(nome + "_Pietra", Vector3(centro.x, h_pietra * 0.5, centro.z), Vector3(size.x, h_pietra, size.z), _mat_pietra)
	var h_sup := size.y - h_pietra
	_box(nome + "_Muro", Vector3(centro.x, h_pietra + h_sup * 0.5, centro.z), Vector3(size.x, h_sup, size.z), _mat_muro)


func _costruisci_mura() -> void:
	var sp := 0.28
	var w := (X1 - X0) + sp * 2.0
	var d := (Z1 - Z0) + sp * 2.0
	var zc := (Z0 + Z1) * 0.5
	# muri di fondo e laterali
	_muro_due_toni("MuroFondo", Vector3(0.0, H_EAVE * 0.5, Z0 - sp * 0.5), Vector3(w, H_EAVE, sp))
	_col_box(Vector3(0.0, H_EAVE * 0.5, Z0 - sp * 0.5), Vector3(w, H_EAVE, sp))
	_muro_due_toni("MuroSinistro", Vector3(X0 - sp * 0.5, H_EAVE * 0.5, zc), Vector3(sp, H_EAVE, d))
	_col_box(Vector3(X0 - sp * 0.5, H_EAVE * 0.5, zc), Vector3(sp, H_EAVE, d))
	_muro_due_toni("MuroDestro", Vector3(X1 + sp * 0.5, H_EAVE * 0.5, zc), Vector3(sp, H_EAVE, d))
	_col_box(Vector3(X1 + sp * 0.5, H_EAVE * 0.5, zc), Vector3(sp, H_EAVE, d))
	# graticciato di canne sul muro destro, sopra il basamento di pietra
	_box("PareteCanne", Vector3(X1 - 0.03, 1.68, zc), Vector3(0.07, 1.78, d - 0.55), _mat_canna)
	_box("CorniceCanneAlta", Vector3(X1 - 0.10, 2.60, zc), Vector3(0.14, 0.12, d - 0.35), _mat_legno_scuro)
	_box("CorniceCanneBassa", Vector3(X1 - 0.10, 0.79, zc), Vector3(0.14, 0.10, d - 0.35), _mat_legno_scuro)
	# muro frontale (Z1) con vano porta
	var dl := DOOR_X - DOOR_W * 0.5 - 0.06
	var dr := DOOR_X + DOOR_W * 0.5 + 0.06
	var x_left := X0 - sp
	var x_right := X1 + sp
	var w_left := dl - x_left
	var w_right := x_right - dr
	_muro_due_toni("MuroFronteSx", Vector3((x_left + dl) * 0.5, H_EAVE * 0.5, Z1 + sp * 0.5), Vector3(w_left, H_EAVE, sp))
	_muro_due_toni("MuroFronteDx", Vector3((dr + x_right) * 0.5, H_EAVE * 0.5, Z1 + sp * 0.5), Vector3(w_right, H_EAVE, sp))
	_box("MuroSopraPorta", Vector3(DOOR_X, (DOOR_H + H_EAVE) * 0.5, Z1 + sp * 0.5), Vector3(dr - dl, H_EAVE - DOOR_H, sp), _mat_muro)
	_col_box(Vector3((x_left + dl) * 0.5, H_EAVE * 0.5, Z1 + sp * 0.5), Vector3(w_left, H_EAVE, sp))
	_col_box(Vector3((dr + x_right) * 0.5, H_EAVE * 0.5, Z1 + sp * 0.5), Vector3(w_right, H_EAVE, sp))
	_col_box(Vector3(DOOR_X, (DOOR_H + H_EAVE) * 0.5, Z1 + sp * 0.5), Vector3(dr - dl, H_EAVE - DOOR_H, sp))
	# timpani triangolari del tetto a due falde
	_gable("TimpanoSx", Z0 - 0.10, true)
	_gable("TimpanoSx2", Z0 + 0.10, true)
	_gable("TimpanoFronte", Z1 + 0.10, false)
	_gable("TimpanoFronte2", Z1 - 0.04, false)
	# cornici di legno del vano porta
	var z_porta := Z1 - 0.02
	_box("StipiteSx", Vector3(dl - 0.06, DOOR_H * 0.5, z_porta), Vector3(0.14, DOOR_H + 0.12, 0.20), _mat_legno_scuro)
	_box("StipiteDx", Vector3(dr + 0.06, DOOR_H * 0.5, z_porta), Vector3(0.14, DOOR_H + 0.12, 0.20), _mat_legno_scuro)
	_box("ArchitravePorta", Vector3(DOOR_X, DOOR_H + 0.14, z_porta), Vector3(dr - dl + 0.34, 0.18, 0.24), _mat_legno_scuro)
	_box("SogliaPorta", Vector3(DOOR_X, 0.025, z_porta), Vector3(dr - dl, 0.05, 0.26), _mat_pietra)
	# luce diurna che entra dalla porta (pannello luminoso trasparente vicino
	# all'uscita) e barriera oltre l'uscita
	var mat_luce := StandardMaterial3D.new()
	mat_luce.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_luce.albedo_color = Color(1.0, 0.95, 0.78, 1.0)
	mat_luce.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_luce.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_luce_porta = mat_luce
	_pannello_porta = _box("LuceEsternaPorta", Vector3(DOOR_X, 1.45, Z1 + 0.95), Vector3(2.8, 3.0, 0.05), mat_luce)
	_col_box(Vector3(DOOR_X, 1.2, Z1 + 0.72), Vector3(DOOR_W + 0.5, 2.4, 0.12))
	# pali verticali e travi orizzontali in legno
	for pz_v in [Z0 + 0.12, Z1 - 0.12]:
		for px_v in [X0 + 0.12, X1 - 0.12]:
			var pzv: float = pz_v
			var pxv: float = px_v
			_cil("PaloAngolare", Vector3(pxv, H_EAVE * 0.5, pzv), 0.11, 0.13, H_EAVE, _mat_legno, Vector3.ZERO, 10)
	for pz_v in [-2.3, -0.1, 2.1]:
		var pzd: float = pz_v
		_cil("PaloDestro", Vector3(X1 - 0.17, H_EAVE * 0.5, pzd), 0.10, 0.12, H_EAVE, _mat_legno, Vector3.ZERO, 9)
	for pz_v in [-2.4, 0.2, 2.5]:
		var pzs: float = pz_v
		_cil("PaloSinistro", Vector3(X0 + 0.17, H_EAVE * 0.5, pzs), 0.10, 0.12, H_EAVE, _mat_legno, Vector3.ZERO, 9)
	_box("TraveSinistra", Vector3(X0 + 0.08, H_EAVE - 0.10, zc), Vector3(0.18, 0.20, d - 0.2), _mat_legno_scuro)
	_box("TraveDestra", Vector3(X1 - 0.08, H_EAVE - 0.10, zc), Vector3(0.18, 0.20, d - 0.2), _mat_legno_scuro)
	_box("TraveFondo", Vector3(0.0, H_EAVE - 0.10, Z0 + 0.08), Vector3(w - 0.2, 0.20, 0.18), _mat_legno_scuro)
	_box("TraveFronte", Vector3(0.0, H_EAVE - 0.10, Z1 - 0.08), Vector3(w - 0.2, 0.20, 0.18), _mat_legno_scuro)


# ================================================================ tetto a due falde
func _costruisci_tetto() -> void:
	var dx := (X1 - X0) * 0.5 + 0.45
	var dy := H_RIDGE - H_EAVE
	var slope_len := sqrt(dx * dx + dy * dy)
	var ang := atan2(dy, dx)
	var z_len := (Z1 - Z0) + 0.95
	var z_mid := (Z0 + Z1) * 0.5
	for side in [-1.0, 1.0]:
		var sg: float = side
		var cx := sg * dx * 0.5
		var cy := (H_RIDGE + H_EAVE) * 0.5 - 0.04
		_box("FaldaPaglia%d" % (0 if sg < 0.0 else 1), Vector3(cx, cy, z_mid), Vector3(slope_len, 0.10, z_len), _mat_paglia, Vector3(0.0, 0.0, -sg * rad_to_deg(ang)))
		# travi secondarie lungo la pendenza
		for k in range(8):
			var zz := -3.1 + float(k) * 0.88
			_box("TraveTetto%d_%d" % [0 if sg < 0.0 else 1, k], Vector3(sg * dx * 0.46, H_RIDGE - dy * 0.46 - 0.12, zz), Vector3(slope_len - 0.25, 0.085, 0.09), _mat_legno_scuro, Vector3(0.0, 0.0, -sg * rad_to_deg(ang)))
		# arcarecci orizzontali
		for f in [0.34, 0.70]:
			var ff: float = f
			var px := sg * dx * ff
			var py := H_RIDGE - dy * ff - 0.20
			_box("Arcareccio%d_%d" % [0 if sg < 0.0 else 1, int(ff * 100.0)], Vector3(px, py, z_mid), Vector3(0.10, 0.10, z_len - 0.15), _mat_legno_scuro)
	_cil("TraveColmo", Vector3(0.0, H_RIDGE - 0.02, z_mid), 0.14, 0.16, z_len, _mat_legno_scuro, Vector3(90.0, 0.0, 0.0), 10)
	# capriate / travi di colmo orizzontali
	for z_v in [-2.3, 0.2, 2.3]:
		var zf: float = z_v
		_box("TraveTrasversale", Vector3(0.0, H_EAVE + 0.02, zf), Vector3((X1 - X0) - 0.1, 0.17, 0.17), _mat_legno, Vector3.ZERO)
		_cil("PuntelloSx", Vector3(-2.1, H_EAVE + 0.65, zf), 0.065, 0.075, 1.55, _mat_legno_scuro, Vector3(0.0, 0.0, -42.0), 8)
		_cil("PuntelloDx", Vector3(2.1, H_EAVE + 0.65, zf), 0.065, 0.075, 1.55, _mat_legno_scuro, Vector3(0.0, 0.0, 42.0), 8)
	# trave orizzontale sopra il focolare per la pentola
	_box("TraveFocolare", Vector3(HEARTH_X - 0.2, 2.82, HEARTH_Z), Vector3(2.3, 0.14, 0.14), _mat_legno_scuro)


# ================================================================ pilastro con simboli
func _crea_crescente(nome: String, centro: Vector3, raggio: float, spessore: float, a0: float, a1: float) -> MeshInstance3D:
	# nastro piano a mezzaluna rivolto verso +Z (simboli dipinti sul tronco)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := Vector3(0.0, 0.0, 1.0)
	var passi := 12
	var r_int := raggio - spessore
	for i in range(passi):
		var ta := lerpf(a0, a1, float(i) / float(passi))
		var tb := lerpf(a0, a1, float(i + 1) / float(passi))
		var pa0 := Vector3(cos(ta) * raggio, sin(ta) * raggio, 0.0)
		var pa1 := Vector3(cos(ta) * r_int, sin(ta) * r_int, 0.0)
		var pb0 := Vector3(cos(tb) * raggio, sin(tb) * raggio, 0.0)
		var pb1 := Vector3(cos(tb) * r_int, sin(tb) * r_int, 0.0)
		for tri in [[pa0, pa1, pb1], [pa0, pb1, pb0]]:
			for v in tri:
				st.set_normal(n)
				st.set_uv(Vector2(0.5, 0.5))
				st.add_vertex(v as Vector3)
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.mesh = st.commit()
	mi.material_override = _mat_rosso
	mi.position = centro
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _costruisci_pilastro() -> void:
	var h_col := H_RIDGE - 0.18
	# tronco principale leggermente rastremato
	_cil("PilastroTronco", Vector3(PILLAR_X, h_col * 0.5, PILLAR_Z), 0.26, 0.36, h_col, _mat_legno_chiaro, Vector3.ZERO, 12)
	# forcella a Y che sostiene il colmo
	_cil("PilastroRamoSx", Vector3(PILLAR_X - 0.30, h_col - 0.28, PILLAR_Z), 0.12, 0.16, 1.10, _mat_legno_chiaro, Vector3(0.0, 0.0, 32.0), 9)
	_cil("PilastroRamoDx", Vector3(PILLAR_X + 0.30, h_col - 0.28, PILLAR_Z), 0.12, 0.16, 1.10, _mat_legno_chiaro, Vector3(0.0, 0.0, -32.0), 9)
	# nodo di raccordo
	_sfera("PilastroNodo", Vector3(PILLAR_X, h_col - 0.78, PILLAR_Z), Vector3(0.62, 0.34, 0.55), _mat_legno_chiaro)
	# simboli dipinti in rosso (mezzelune cornute e barra centrale) sulla faccia +Z
	var z_sim := PILLAR_Z + 0.295
	for i in range(3):
		var y := 1.25 + float(i) * 0.47
		var yc := y
		_crea_crescente("SimboloSx%d" % i, Vector3(PILLAR_X - 0.005, yc, z_sim), 0.140, 0.055, deg_to_rad(200.0), deg_to_rad(340.0))
		# piccola asta verticale sotto la mezzaluna
		var barra := _box("SimboloBarra%d" % i, Vector3(PILLAR_X, yc - 0.16, z_sim), Vector3(0.045, 0.17, 0.014), _mat_rosso)
		barra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_col_cil(Vector3(PILLAR_X, 1.6, PILLAR_Z), 0.38, 2.6)


# ================================================================ focolare nuragico (modello 3D)
func _costruisci_focolare() -> void:
	var cx := HEARTH_X
	var cz := HEARTH_Z
	# focolare in pietra generato da Replicate dall'immagine Desktop\oggetti
	_metti_oggetto("FocolareNuragico", FOCOLARE, Vector3(cx, 0.01, cz), 0.0, 1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7731
	# ciocchi di legna nel braciere
	for i in range(5):
		var ang2 := TAU * float(i) / 5.0 + 0.3
		_cil("CioccoFocolare%d" % i, Vector3(cx + cos(ang2) * 0.10, 0.20 + 0.03 * float(i % 2), cz + sin(ang2) * 0.10), 0.055, 0.065, 0.72, _mat_legno_scuro if i % 2 == 0 else _mat_legno, Vector3(0.0, rad_to_deg(ang2) + 35.0, 86.0 - 8.0 * float(i % 2)), 7)
	# fiamme animate (billboard additivo)
	var mat_fiamma := StandardMaterial3D.new()
	mat_fiamma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_fiamma.albedo_texture = FIAMMA
	mat_fiamma.albedo_color = Color(1.0, 0.86, 0.55, 1.0)
	mat_fiamma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_fiamma.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat_fiamma.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat_fiamma.billboard_keep_scale = true
	mat_fiamma.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in range(3):
		var q := QuadMesh.new()
		var sz := 0.56 - 0.13 * float(i)
		q.size = Vector2(sz, sz * 1.35)
		q.material = mat_fiamma
		var mi := MeshInstance3D.new()
		mi.name = "FiammaFocolare%d" % i
		mi.mesh = q
		mi.position = Vector3(cx + (float(i) - 1.0) * 0.09, 0.52, cz + (float(i) - 1.0) * 0.04)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_fiamme.append({"nodo": mi, "y0": mi.position.y, "base": Vector3.ONE})
	# collisione bassa del focolare
	_col_cil(Vector3(cx, 0.28, cz), 0.86, 0.56)
	# Nel fuoco del focolare (sempre acceso) si puo' accendere la torcia.
	var acc_f := TorchIgnitionComponent.new()
	acc_f.name = "AccensioneTorciaFocolare"
	acc_f.fuel_name = "focolare della Casa del Pastore"
	acc_f.area_radius = 1.65
	acc_f.position = Vector3(cx, 0.58, cz)
	add_child(acc_f)


# ================================================================ arredi
func _crea_panca(x: float, z: float, larghezza: float, id_panca: String) -> void:
	for lx_v in [-1.0, 1.0]:
		for lz_v in [-1.0, 1.0]:
			var lx: float = lx_v
			var lz: float = lz_v
			_cil("GambaPanca_%s_%d_%d" % [id_panca, int(lx), int(lz)], Vector3(x + lx * (larghezza * 0.5 - 0.20), 0.30, z + lz * 0.22), 0.062, 0.075, 0.60, _mat_legno_scuro, Vector3.ZERO, 8)
			_box("TraversaPanca_%s_%d" % [id_panca, int(lz)], Vector3(x, 0.20, z + lz * 0.22), Vector3(larghezza - 0.28, 0.09, 0.09), _mat_legno_scuro)
	# piano di tronchetti affiancati
	for k in range(4):
		var zz := z - 0.25 + float(k) * 0.165
		_cil("TronchettoPanca_%s_%d" % [id_panca, k], Vector3(x, 0.63, zz), 0.075, 0.075, larghezza, _mat_legno_chiaro if k % 2 == 0 else _mat_legno, Vector3(0.0, 0.0, 90.0), 8)
	# traversine di sostegno
	_box("TelaioPanca_" + id_panca, Vector3(x, 0.55, z), Vector3(larghezza + 0.10, 0.08, 0.14), _mat_legno_scuro)
	_col_box(Vector3(x, 0.36, z), Vector3(larghezza + 0.12, 0.72, 0.78))


func _costruisci_arredi() -> void:
	_crea_panca(-2.35, -2.95, 2.15, "Sx")
	_crea_panca(1.65, -2.95, 2.15, "Dx")
	# mensole in legno sulla parete di fondo
	for i in range(2):
		var y := 1.55 + float(i) * 0.45
		_box("MensolaTronco%d" % i, Vector3(-2.30, y, Z0 + 0.20), Vector3(2.05, 0.065, 0.32), _mat_legno_chiaro)
		_box("MensolaSupporto%d" % i, Vector3(-2.30, y - 0.08, Z0 + 0.10), Vector3(1.85, 0.06, 0.10), _mat_legno_scuro)
	_box("CavicchioMensola", Vector3(-2.30, 1.42, Z0 + 0.34), Vector3(0.08, 0.22, 0.08), _mat_legno_scuro)
	# nuovi arredi 3D (generati da Replicate dalle immagini Desktop\oggetti):
	# baule in legno e bronzo, vasi in terracotta, macina in granito, telaio.
	_metti_oggetto("BauleLegnoBronzo", BAULE, Vector3(3.52, 0.01, 1.45), -90.0, 1.0)
	_col_box(Vector3(3.52, 0.30, 1.45), Vector3(0.62, 0.60, 1.08))
	_metti_oggetto("VasoGrandeTerracotta", VASO_GRANDE, Vector3(-2.65, 0.01, 0.55), 20.0, 1.0)
	_col_cil(Vector3(-2.65, 0.32, 0.55), 0.30, 0.62)
	_metti_oggetto("VasoDecoratoTerracotta", VASO_DECORATO, Vector3(-3.68, 0.01, -2.15), -30.0, 1.0)
	_col_cil(Vector3(-3.68, 0.24, -2.15), 0.22, 0.48)
	_metti_oggetto("MacinaGranito", MACINA, Vector3(3.15, 0.01, -2.42), 30.0, 1.0)
	_col_cil(Vector3(3.15, 0.16, -2.42), 0.28, 0.32)
	_metti_oggetto("TelaioLegno", TELAIO, Vector3(-3.80, 0.01, -0.95), 90.0, 1.0)
	_col_box(Vector3(-3.80, 0.75, -0.95), Vector3(0.62, 1.50, 1.45))
	# cinque vasi in terracotta raggruppati nell'angolo sud-ovest della casa
	var vasi_angolo: Array = [
		["VasoAngolo1", VASO_GRANDE, Vector3(-3.64, 0.01, 2.58), 14.0, 1.18],
		["VasoAngolo2", VASO_DECORATO, Vector3(-3.06, 0.01, 2.74), -28.0, 0.94],
		["VasoAngolo3", VASO_GRANDE, Vector3(-3.68, 0.01, 1.98), 138.0, 0.90],
		["VasoAngolo4", VASO_DECORATO, Vector3(-3.14, 0.01, 2.12), 62.0, 0.74],
		["VasoAngolo5", VASO_GRANDE, Vector3(-2.70, 0.01, 2.44), -66.0, 0.62],
	]
	for v in vasi_angolo:
		var vv: Array = v
		var vpos: Vector3 = vv[2]
		var vsc: float = float(vv[4])
		_metti_oggetto(String(vv[0]), vv[1] as PackedScene, vpos, float(vv[3]), vsc)
		_col_cil(Vector3(vpos.x, 0.24 * vsc, vpos.z), 0.23 * vsc, 0.48 * vsc)


# ================================================================ tessitrice al telaio
func _costruisci_tessitrice() -> void:
	# Tessitrice sarda (riggata e animata, dall'immagine Desktop\personaggi
	# "Tessitrice sarda con fuso e lana-6") davanti al telaio, rivolta verso
	# il telaio (parete sinistra, -X), intenta a tessere.
	var radice := Node3D.new()
	radice.name = "TessitriceAlTelaio"
	radice.position = Vector3(TESSITRICE_X, 0.02, TESSITRICE_Z)
	radice.rotation_degrees = Vector3(0.0, TESSITRICE_ROT_Y, 0.0)
	add_child(radice)
	if TESSITRICE != null:
		var mod := TESSITRICE.instantiate() as Node3D
		if mod != null:
			mod.name = "Modello"
			radice.add_child(mod)
			var anim := mod.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if anim != null:
				for nome in ["tessere", "idle", "walk", "talk"]:
					if anim.has_animation(nome):
						anim.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
				if anim.has_animation("tessere"):
					anim.play("tessere")
				elif anim.has_animation("idle"):
					anim.play("idle")
	_col_cil(Vector3(TESSITRICE_X, 0.75, TESSITRICE_Z), 0.30, 1.5)


# ================================================================ tavoli, cibo e giaciglio
func _costruisci_cibo() -> void:
	# grande tavolo nuragico con il banchetto e altro cibo sopra
	_metti_oggetto("TavoloNuragico", TAVOLO_NURAGICO, Vector3(2.45, 0.01, -0.55), 0.0, 1.0)
	_col_box(Vector3(2.45, 0.43, -0.55), Vector3(1.90, 0.86, 0.92))
	# piccolo tavolino rustico con il formaggio
	_metti_oggetto("TavolinoRustico", TAVOLINO, Vector3(-1.75, 0.01, 1.45), 0.0, 1.0)
	_col_box(Vector3(-1.75, 0.38, 1.45), Vector3(1.08, 0.76, 1.10))
	# cibi poggianti sui tavoli: tutti raccoglibili con MANO e inseriti in
	# Strumenti e inventario (ToolCatalog + ToolComponent)
	var cibi: Array = [
		{"nome": "CiboTavolo_Banchetto", "id": "banchetto", "label": "Banchetto", "pos": Vector3(2.45, 0.858, -0.55), "rot": Vector3(0.0, 0.0, 0.0), "scala": 1.0},
		{"nome": "CiboTavolo_Pagnotta", "id": "pagnotta", "label": "Pagnotta", "pos": Vector3(3.13, 0.858, -0.70), "rot": Vector3(0.0, 25.0, 0.0), "scala": 1.0},
		{"nome": "CiboTavolo_Borraccia", "id": "borraccia", "label": "Borraccia", "pos": Vector3(3.14, 0.858, -0.30), "rot": Vector3(0.0, -20.0, 0.0), "scala": 0.95},
		{"nome": "CiboTavolo_Formaggio", "id": "formaggio", "label": "Formaggio", "pos": Vector3(-1.75, 0.754, 1.45), "rot": Vector3(0.0, 15.0, 0.0), "scala": 1.0},
	]
	for cv in cibi:
		var c: Dictionary = cv
		var tc := ToolComponent.new()
		tc.name = String(c["nome"])
		tc.tool_id = String(c["id"])
		tc.display_name = String(c["label"])
		tc.position = c["pos"] as Vector3
		tc.visual_rotation_deg = c["rot"] as Vector3
		tc.visual_scale = float(c["scala"])
		tc.area_height = 0.12
		add_child(tc)
	# giaciglio in paglia e pelliccia in fondo alla sala, tra le due panche
	_metti_oggetto("Giaciglio", GIACIGLIO, Vector3(-0.35, 0.015, -2.97), 90.0, 0.94)
	_col_box(Vector3(-0.35, 0.16, -2.97), Vector3(1.62, 0.32, 0.78))
	var giac := Giaciglio.new()
	giac.name = "GiaciglioInteragibile"
	giac.position = Vector3(-0.35, 0.0, -2.97)
	giac.area_height = 0.2
	add_child(giac)


func _costruisci_luci() -> void:
	# luce calda del focolare
	var lf := OmniLight3D.new()
	lf.name = "LuceFocolare"
	lf.position = Vector3(HEARTH_X, 0.95, HEARTH_Z)
	lf.light_color = Color(1.0, 0.60, 0.28)
	lf.light_energy = 2.6
	lf.omni_range = 8.5
	lf.omni_attenuation = 1.15
	lf.shadow_enabled = false
	add_child(lf)
	_luce_fuoco = lf
	# luce diurna dalla porta
	var ld := OmniLight3D.new()
	ld.name = "LuceGiornoPorta"
	ld.position = Vector3(DOOR_X - 0.35, 1.65, Z1 - 0.75)
	ld.light_color = Color(1.0, 0.93, 0.78)
	ld.light_energy = 1.5
	ld.omni_range = 7.5
	ld.omni_attenuation = 1.2
	ld.shadow_enabled = false
	add_child(ld)
	# riempimento morbido della sala
	var lr := OmniLight3D.new()
	lr.name = "LuceSalaCasaPastore"
	lr.position = Vector3(-0.4, 2.25, -0.2)
	lr.light_color = Color(1.0, 0.86, 0.68)
	lr.light_energy = 0.9
	lr.omni_range = 10.0
	lr.omni_attenuation = 1.0
	lr.shadow_enabled = false
	add_child(lr)


# ================================================================ ingresso / uscita
func is_acceso() -> bool:
	# Il focolare della Casa del Pastore e' sempre acceso: qui si accende la torcia.
	return true


func contiene_player(pos_globale: Vector3) -> bool:
	var p := to_local(pos_globale)
	return p.x > X0 - 0.3 and p.x < X1 + 0.3 and p.z > Z0 - 0.3 and p.z < Z1 + 0.4 and p.y > -1.0 and p.y < H_EAVE


func _entra() -> void:
	_cooldown = 0.55
	_dentro = true
	_player.global_position = to_global(Vector3(DOOR_X, 0.08, Z1 - 0.85))
	_player.velocity = Vector3.ZERO
	_orienta_player(Vector2(0.0, -1.0))
	_player.call("imposta_strisciamento", false)
	_player.call("imposta_prima_persona", true)
	if Ui != null:
		Ui.show_toast("Entri nella Casa del Pastore")


func _esci() -> void:
	_cooldown = 0.55
	_dentro = false
	var front := Vector3(esterno_fx, 0.0, esterno_fz)
	# lontano abbastanza dal trigger d'ingresso (1,0 m) da non rientrare subito
	_player.global_position = Vector3(esterno_x, esterno_y + 0.08, esterno_z) + front * 1.9
	_player.velocity = Vector3.ZERO
	_orienta_player(Vector2(esterno_fx, esterno_fz))
	_player.call("imposta_prima_persona", false)
	if Ui != null:
		Ui.show_toast("Esci dalla Casa del Pastore")


func _orienta_player(dir: Vector2) -> void:
	var yaw := atan2(-dir.x, -dir.y)
	_player.set("yaw", yaw)
	var piv := _player.get_node_or_null("CameraPivot") as Node3D
	if piv != null:
		piv.rotation.y = yaw
	var vis := _player.get_node_or_null("Visual") as Node3D
	if vis != null:
		vis.rotation.y = yaw


func _process(delta: float) -> void:
	_tempo += delta
	if _cooldown > 0.0:
		_cooldown -= delta
	# flicker di fiamme e luce del focolare
	if _luce_fuoco != null:
		_luce_fuoco.light_energy = 2.45 + 0.28 * sin(_tempo * 9.0) + 0.12 * sin(_tempo * 17.3)
	# il pannello luminoso della porta diventa trasparente avvicinandosi all'uscita
	if _mat_luce_porta != null and _pannello_porta != null and _player != null and is_instance_valid(_player):
		var lpp := to_local(_player.global_position)
		var d_porta := Vector2(lpp.x - DOOR_X, lpp.z - Z1).length()
		var a_porta := clampf((d_porta - 0.9) / 1.8, 0.0, 1.0)
		_mat_luce_porta.albedo_color.a = a_porta
		_pannello_porta.visible = a_porta > 0.02 and _dentro
	for i in range(_fiamme.size()):
		var f: Dictionary = _fiamme[i]
		var nodo := f["nodo"] as MeshInstance3D
		if nodo == null or not is_instance_valid(nodo):
			continue
		var s := 0.94 + 0.10 * sin(_tempo * 8.0 + float(i) * 1.9)
		nodo.scale = Vector3(s, s * 1.05, s)
		nodo.position.y = float(f["y0"]) + 0.025 * sin(_tempo * 6.3 + float(i) * 1.3)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
		if _player == null:
			return
	if _cooldown > 0.0:
		return
	var pp := _player.global_position
	if not _dentro:
		var dx := pp.x - esterno_x
		var dz := pp.z - esterno_z
		var dist := sqrt(dx * dx + dz * dz)
		if dist < 1.0 and absf(pp.y - esterno_y) < 1.8:
			_entra()
		return
	# dentro: avvicinandosi alla porta si esce
	var lp := to_local(pp)
	if lp.x > X0 - 0.3 and lp.x < X1 + 0.3 and lp.z > Z0 - 0.3 and lp.z < Z1 + 0.4 and lp.y > -1.0 and lp.y < H_EAVE + 0.5:
		if lp.z > Z1 - 0.55 and absf(lp.x - DOOR_X) < DOOR_W * 0.5 + 0.12:
			_esci()
	elif lp.y < -2.0 or lp.z < Z0 - 1.5 or lp.x < X0 - 2.0 or lp.x > X1 + 2.0:
		# il giocatore e' stato teletrasportato altrove: resetto solo lo stato
		_dentro = false
		_cooldown = 0.5
		_player.call("imposta_prima_persona", false)
