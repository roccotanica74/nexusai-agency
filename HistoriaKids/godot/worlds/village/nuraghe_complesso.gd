extends Node3D

## Nuraghe complesso visitabile:
## - Nuraghe Quadrilobato: ingresso al piano terra (camera1) con la scala che porta al
##   primo piano e due ingressi dei corridoi che portano al cortile all'aperto
##   (corridoio1 e corridoio2 collegano camera1 <-> cortile); al primo piano
##   (camera2) c'e' solo una camera con la scala per il secondo piano
##   (camera3); al secondo piano solo una camera con la scala che porta in cima
##   alla terrazza. Nessun corridoio ai piani superiori.
## - Losa: 2 camere + scala + terrazza.
## Ogni camera riusa il modulo del Nuraghe Monotorre 1 (camera a tholos, porta,
## finestrino, nicchie e scala a 25 gradini); i corridoi usano il modulo di
## pietra a volta ogivale; il cortile e' uno spazio circolare in pietra a cielo
## aperto con due portali d'ingresso. I moduli sono collegati da passaggi
## (porta, cima della scala, estremita' del corridoio) con teletrasporto.

const MODELLO_CAMERA := preload("res://assets/models/nuraghe_visitabile/NuragheInterno_v01.glb")
const MODELLO_CORRIDOIO := preload("res://assets/models/nuraghe_visitabile/NuragheCorridoio_v01.glb")
const MODELLO_TERRAZZA := preload("res://assets/models/nuraghe_visitabile/NuragheTerrazzaGrande_v01.glb")
const TEX_ROCCIA := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const TEX_ROCCIA_NOR := preload("res://assets/textures/spiaggia/roccia_rosata_normal.jpg")
const TEX_ROCCIA_ROUGH := preload("res://assets/textures/spiaggia/roccia_rosata_rough.jpg")

# camera (stesse quote del monotorre)
const R_FLOOR := 2.85
const R_DOOR := 2.795
const Z_FONDO_PORTA := 3.86
const Z_FINESTRA_CIELO := 3.34
const NICHE_PHI := 1.012291
const STAIR_S0 := 3.25
const STAIR_RISE := 0.19
const STAIR_TREAD := 0.30
const STAIR_N := 25
const STAIR_H := 4.75
const STAIR_S_END := 10.75
const STAIR_S_BACK := 11.90
const STAIR_WALL_TOP := 6.90
const STAIR_SLIT_Z0 := 1.65
const STAIR_SLIT_Z1 := 2.25
const SUOLO_CAMERA := 0.055

# corridoio
const COR_L := 5.0
const COR_FLOOR := 0.05
const COR_TRIG := 2.02

# cortile all'aperto del Nuraghe Quadrilobato (due corridoi arrivano qui)
const COR_R := 7.2
const COR_WALL_R := 7.55
const COR_WALL_OUT := 8.35
const COR_WALL_H := 4.6
const COR_SUOLO := 0.055
const COR_DOOR_HALF := 0.105
const COR_DOOR_H := 2.25
const COR_DOOR_HALF_LAT := 0.72
const COR_Y := 32.0
# angolo delle due porte dei corridoi nella prima camera (piano terra)
const ANG_CORRIDOIO := 0.43

# terrazza grande
const TERR_R := 12.90
const TERR_PARA_R := 12.55
const TERR_SUOLO := 0.055
const TERR_GAP_HALF := 0.0997

# configurazione esterna
var tipo := "santuantine"
var esterno_x := 0.0
var esterno_z := 0.0
var esterno_y := 0.0
var esterno_fx := 0.0
var esterno_fz := 1.0
var sommita_altezza := 0.0
var terrazza_offset := Vector2.ZERO

var _player: CharacterBody3D = null
var _modo := "fuori"
var _dentro := false
var _zona := ""
var _cooldown := 0.0
var _ciclo: Node = null
var _notte := 0.0
var _notte_vis := -1.0
var _terrazza: Node3D = null
var _terrazza_y := 0.0
var _fisica_terrazza: StaticBody3D = null
var _zones: Dictionary = {}
var _ordine_zone: Array = []
var _zona_finale := ""
var _portali: Array = []
var _materiali_int: Dictionary = {}
var _materiali_cam1: Dictionary = {}
var _materiali_terr: Dictionary = {}
var _tinte_base: Dictionary = {}
var _tinte_base_cam1: Dictionary = {}
var _mat_terra_corridoio: StandardMaterial3D = null
var _tinta_terra_corr := Color(0.62, 0.48, 0.33)
var _mat_finestra: StandardMaterial3D = null
var _mat_fondo_est: StandardMaterial3D = null
var _mat_fondo_int: StandardMaterial3D = null
var _mat_cielo_scala: StandardMaterial3D = null
var _mat_feritoia: StandardMaterial3D = null
var _mat_fondo_scala: StandardMaterial3D = null
var _mat_fondo_corridoio: StandardMaterial3D = null
var _tex_finestra_g: ImageTexture = null
var _tex_finestra_n: ImageTexture = null
var _tex_fondo_est_g: ImageTexture = null
var _tex_fondo_est_n: ImageTexture = null
var _tex_int_g: ImageTexture = null
var _tex_int_n: ImageTexture = null
var _tex_cielo_g: ImageTexture = null
var _tex_cielo_n: ImageTexture = null
var _tex_panorama_g: ImageTexture = null
var _tex_panorama_n: ImageTexture = null


func _ready() -> void:
	add_to_group("limite_camera_domus")
	_crea_materiali()
	_definisci_zone()
	_istanzia_terrazza()
	_costruisci_vedute()
	_costruisci_zone()
	if _terrazza != null:
		# 3 pintadere in cima, sulla terrazza grande.
		PintadereMondo.popola_interno(_terrazza, [
			Vector3(2.0, TERR_SUOLO + 0.58, 1.5),
			Vector3(-2.2, TERR_SUOLO + 0.58, 1.8),
			Vector3(0.6, TERR_SUOLO + 0.58, 3.4),
		])
	_aggiorna_ciclo()
	_aggiorna_luci_notte(_notte)


# ---------------------------------------------------------------- materiali
func _crea_set_materiali(ocra: bool = false) -> Dictionary:
	var res := {}
	var tints := {
		"PietraA": Color(0.86, 0.80, 0.71),
		"PietraB": Color(0.84, 0.75, 0.63),
		"PietraC": Color(0.74, 0.68, 0.59),
		"PietraD": Color(0.62, 0.56, 0.49),
	}
	if ocra:
		# prima camera del Nuraghe Quadrilobato: pietre tinte di rosso ocra
		tints = {
			"PietraA": Color(0.86, 0.43, 0.25),
			"PietraB": Color(0.80, 0.37, 0.21),
			"PietraC": Color(0.70, 0.33, 0.19),
			"PietraD": Color(0.58, 0.27, 0.16),
		}
	for nome in tints:
		var m := StandardMaterial3D.new()
		m.albedo_texture = TEX_ROCCIA
		m.albedo_color = tints[nome]
		m.roughness = 0.93
		m.roughness_texture = TEX_ROCCIA_ROUGH
		m.metallic = 0.0
		m.metallic_specular = 0.22
		m.normal_enabled = true
		m.normal_texture = TEX_ROCCIA_NOR
		m.normal_scale = 0.95
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		res[nome] = m
	var terra := StandardMaterial3D.new()
	terra.albedo_texture = TEX_ROCCIA
	terra.albedo_color = Color(0.22, 0.17, 0.13)
	terra.roughness = 1.0
	terra.metallic = 0.0
	terra.metallic_specular = 0.06
	terra.normal_enabled = true
	terra.normal_texture = TEX_ROCCIA_NOR
	terra.normal_scale = 0.35
	terra.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	res["Terra"] = terra
	var scuro := StandardMaterial3D.new()
	scuro.albedo_color = Color(0.16, 0.125, 0.095)
	scuro.roughness = 1.0
	scuro.metallic = 0.0
	scuro.metallic_specular = 0.0
	scuro.cull_mode = BaseMaterial3D.CULL_DISABLED
	res["MuroScuro"] = scuro
	return res


func _crea_materiali() -> void:
	_materiali_int = _crea_set_materiali()
	_materiali_cam1 = _crea_set_materiali(true)
	_materiali_terr = _crea_set_materiali()
	# materiali del cortile all'aperto (pietra chiara, doppia faccia)
	var mc_muro := StandardMaterial3D.new()
	mc_muro.albedo_texture = TEX_ROCCIA
	mc_muro.albedo_color = Color(0.78, 0.72, 0.62)
	mc_muro.roughness = 0.95
	mc_muro.roughness_texture = TEX_ROCCIA_ROUGH
	mc_muro.metallic = 0.0
	mc_muro.metallic_specular = 0.20
	mc_muro.normal_enabled = true
	mc_muro.normal_texture = TEX_ROCCIA_NOR
	mc_muro.normal_scale = 0.9
	mc_muro.cull_mode = BaseMaterial3D.CULL_DISABLED
	mc_muro.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_materiali_int["CortileMuro"] = mc_muro
	var mc_pav := StandardMaterial3D.new()
	mc_pav.albedo_texture = TEX_ROCCIA
	mc_pav.albedo_color = Color(0.64, 0.60, 0.53)
	mc_pav.roughness = 0.97
	mc_pav.roughness_texture = TEX_ROCCIA_ROUGH
	mc_pav.metallic = 0.0
	mc_pav.metallic_specular = 0.16
	mc_pav.normal_enabled = true
	mc_pav.normal_texture = TEX_ROCCIA_NOR
	mc_pav.normal_scale = 0.6
	mc_pav.cull_mode = BaseMaterial3D.CULL_DISABLED
	mc_pav.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_materiali_int["CortilePav"] = mc_pav
	for nome in ["PietraA", "PietraB", "PietraC", "PietraD", "Terra", "CortileMuro", "CortilePav"]:
		_tinte_base[nome] = (_materiali_int[nome] as StandardMaterial3D).albedo_color
		if _materiali_cam1.has(nome):
			_tinte_base_cam1[nome] = (_materiali_cam1[nome] as StandardMaterial3D).albedo_color
	_mat_terra_corridoio = StandardMaterial3D.new()
	_mat_terra_corridoio.albedo_texture = _crea_tex_terra_corridoio()
	_mat_terra_corridoio.albedo_color = Color(1.0, 0.97, 0.92)
	_mat_terra_corridoio.roughness = 1.0
	_mat_terra_corridoio.metallic = 0.0
	_mat_terra_corridoio.metallic_specular = 0.05
	_mat_terra_corridoio.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


func _crea_tex_terra_corridoio() -> ImageTexture:
	var size := 96
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	var g := 12
	var vals: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 44117
	for i in range(g * g):
		vals.append(rng.randf())
	var c1 := Color(0.44, 0.34, 0.24)
	var c2 := Color(0.64, 0.51, 0.36)
	for y in range(size):
		for x in range(size):
			var fx := float(x) * float(g) / float(size)
			var fy := float(y) * float(g) / float(size)
			var ix := int(floor(fx)) % g
			var iy := int(floor(fy)) % g
			var tx: float = fx - floorf(fx)
			var ty: float = fy - floorf(fy)
			var ix1 := (ix + 1) % g
			var iy1 := (iy + 1) % g
			var a: float = float(vals[iy * g + ix])
			var b: float = float(vals[iy * g + ix1])
			var cc: float = float(vals[iy1 * g + ix])
			var d: float = float(vals[iy1 * g + ix1])
			var n := lerpf(lerpf(a, b, tx), lerpf(cc, d, tx), ty)
			n = clampf(0.5 + (n - 0.5) * 0.75 + 0.08 * sin(float(x) * 0.7 + float(y) * 0.5), 0.0, 1.0)
			img.set_pixel(x, y, c1.lerp(c2, n))
	return ImageTexture.create_from_image(img)


func _applica_materiali(radice: Node3D, materiali: Dictionary, terra_override: Material = null) -> void:
	for n in radice.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null or not (mi.mesh is ArrayMesh):
			continue
		for s in range(mi.mesh.get_surface_count()):
			var orig := mi.mesh.surface_get_material(s)
			var nome := ""
			if orig != null:
				nome = orig.resource_name
			if nome == "Terra" and terra_override != null:
				mi.set_surface_override_material(s, terra_override)
			elif materiali.has(nome):
				mi.set_surface_override_material(s, materiali[nome] as Material)


# ---------------------------------------------------------------- texture procedurali
func _crea_tex_finestra(giorno: bool) -> ImageTexture:
	var size := 128
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	for y in range(size):
		var fy := float(y) / float(size)
		for x in range(size):
			var fx := float(x) / float(size)
			if giorno:
				var c := Color(0.98, 0.95, 0.86).lerp(Color(0.58, 0.80, 1.0), clampf(fy * 1.15, 0.0, 1.0))
				var nuvola := 0.5 + 0.5 * sin(fx * 13.0 + fy * 4.0) * sin(fx * 7.0 - fy * 6.0 + 1.0)
				c = c.lerp(Color(1.0, 1.0, 0.98), 0.35 * smoothstep(0.55, 0.95, nuvola))
				img.set_pixel(x, y, c)
			else:
				img.set_pixel(x, y, Color(0.012, 0.022, 0.062).lerp(Color(0.045, 0.075, 0.170), clampf(fy, 0.0, 1.0)))
	if not giorno:
		var rng := RandomNumberGenerator.new()
		rng.seed = 55219
		for i in range(90):
			var sx := rng.randi_range(2, size - 3)
			var sy := rng.randi_range(2, size - 3)
			var br := rng.randf_range(0.55, 1.0)
			img.set_pixel(sx, sy, Color(br, br, minf(1.0, br * 1.06)))
		var mx := int(float(size) * 0.62)
		var my := int(float(size) * 0.58)
		var mr := int(float(size) * 0.105)
		for y in range(maxi(0, my - mr * 3), mini(size, my + mr * 3)):
			for x in range(maxi(0, mx - mr * 3), mini(size, mx + mr * 3)):
				var d := Vector2(float(x - mx), float(y - my)).length()
				if d <= float(mr):
					img.set_pixel(x, y, Color(0.93, 0.94, 0.97))
	return ImageTexture.create_from_image(img)


func _crea_tex_fondo_est(giorno: bool) -> ImageTexture:
	var size := 160
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7719
	for y in range(size):
		var fy := float(y) / float(size)
		for x in range(size):
			var fx := float(x) / float(size)
			var c: Color
			if fy < 0.34:
				if giorno:
					c = Color(0.97, 0.95, 0.88).lerp(Color(0.56, 0.79, 1.0), clampf(fy / 0.34, 0.0, 1.0))
				else:
					c = Color(0.010, 0.018, 0.050).lerp(Color(0.035, 0.060, 0.140), clampf(fy / 0.34, 0.0, 1.0))
					if rng.randf() < 0.018:
						var br := rng.randf_range(0.6, 1.0)
						c = Color(br, br, minf(1.0, br * 1.04))
			elif fy < 0.90:
				var rh := 0.055
				var row := int(floor((fy - 0.34) / rh))
				var col_f := (fx * 7.0) + (0.5 if row % 2 == 0 else 0.0)
				var col := int(floor(col_f))
				var in_row := ((fy - 0.34) / rh) - float(row)
				var in_col := col_f - float(col)
				var giunto := in_row < 0.055 or in_row > 0.945 or in_col < 0.022 or in_col > 0.978
				var h := fposmod(float(row * 37 + col * 17) * 0.6180339, 1.0)
				if giorno:
					c = Color(0.82, 0.74, 0.61) if giunto else Color(0.90, 0.82, 0.68).lerp(Color(0.99, 0.93, 0.81), h)
				else:
					c = Color(0.035, 0.042, 0.062) if giunto else Color(0.10, 0.12, 0.17).lerp(Color(0.19, 0.22, 0.30), h)
			else:
				c = Color(0.66, 0.55, 0.38) if giorno else Color(0.020, 0.022, 0.030)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _crea_tex_interna(giorno: bool) -> ImageTexture:
	# Vista di un vano/corridoio interno in pietra (usato dietro le porte
	# delle camere superiori e alle estremita' dei corridoi).
	var size := 128
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	for y in range(size):
		var fy := float(y) / float(size)
		for x in range(size):
			var fx := float(x) / float(size)
			var rh := 0.16
			var row := int(floor(fy / rh))
			var col_f := fx * 4.5 + (0.5 if row % 2 == 0 else 0.0)
			var col := int(floor(col_f))
			var in_row := (fy / rh) - float(row)
			var in_col := col_f - float(col)
			var giunto := in_row < 0.12 or in_row > 0.88 or in_col < 0.05 or in_col > 0.95
			var h := fposmod(float(row * 23 + col * 11) * 0.6180339, 1.0)
			var dx := fx - 0.5
			var dy := (fy - 0.48) * 1.25
			var vig := clampf(1.0 - (dx * dx + dy * dy) * 1.6, 0.25, 1.0)
			var c: Color
			if giorno:
				c = Color(0.22, 0.18, 0.13) if giunto else Color(0.50, 0.43, 0.34).lerp(Color(0.72, 0.63, 0.51), h)
				var f := 0.55 + 0.55 * vig
				c = Color(c.r * f, c.g * f, c.b * f)
			else:
				c = Color(0.025, 0.03, 0.045) if giunto else Color(0.07, 0.085, 0.12).lerp(Color(0.16, 0.18, 0.24), h)
				c = Color(c.r * vig, c.g * vig, c.b * vig)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _crea_tex_cielo(giorno: bool) -> ImageTexture:
	var size := 128
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	for y in range(size):
		var fy := float(y) / float(size)
		for x in range(size):
			var fx := float(x) / float(size)
			if giorno:
				var c := Color(0.55, 0.79, 1.0).lerp(Color(0.94, 0.97, 1.0), clampf(1.0 - fy * 1.2, 0.0, 1.0))
				var n := 0.5 + 0.5 * sin(fx * 14.0 + fy * 6.0) * sin(fx * 7.0 - fy * 11.0 + 1.3)
				c = c.lerp(Color(1.0, 1.0, 0.99), 0.45 * smoothstep(0.58, 0.95, n))
				img.set_pixel(x, y, c)
			else:
				img.set_pixel(x, y, Color(0.010, 0.018, 0.050).lerp(Color(0.030, 0.048, 0.110), fx))
	if not giorno:
		var rng := RandomNumberGenerator.new()
		rng.seed = 9931
		for i in range(120):
			var sx := rng.randi_range(2, size - 3)
			var sy := rng.randi_range(2, size - 3)
			var br := rng.randf_range(0.55, 1.0)
			img.set_pixel(sx, sy, Color(br, br, minf(1.0, br * 1.05)))
		var mx := int(float(size) * 0.30)
		var my := int(float(size) * 0.28)
		var mr := int(float(size) * 0.075)
		for y in range(maxi(0, my - mr * 3), mini(size, my + mr * 3)):
			for x in range(maxi(0, mx - mr * 3), mini(size, mx + mr * 3)):
				if Vector2(float(x - mx), float(y - my)).length() <= float(mr):
					img.set_pixel(x, y, Color(0.93, 0.94, 0.97))
	return ImageTexture.create_from_image(img)


func _crea_tex_panorama(giorno: bool) -> ImageTexture:
	var size := 160
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3187
	for y in range(size):
		var fy := float(y) / float(size)
		for x in range(size):
			var fx := float(x) / float(size)
			var c: Color
			if fy < 0.40:
				if giorno:
					c = Color(0.96, 0.95, 0.88).lerp(Color(0.50, 0.76, 1.0), clampf(fy / 0.40, 0.0, 1.0))
				else:
					c = Color(0.010, 0.018, 0.055).lerp(Color(0.036, 0.062, 0.150), clampf(fy / 0.40, 0.0, 1.0))
					if rng.randf() < 0.02:
						var br := rng.randf_range(0.6, 1.0)
						c = Color(br, br, minf(1.0, br * 1.04))
			elif fy < 0.52:
				var onda := 0.5 + 0.5 * sin(fx * 37.0 + fy * 80.0)
				if giorno:
					c = Color(0.12, 0.42, 0.68).lerp(Color(0.35, 0.66, 0.86), onda * 0.55)
				else:
					c = Color(0.020, 0.045, 0.085).lerp(Color(0.06, 0.10, 0.16), onda * 0.5)
			else:
				var h := fposmod(fx * 9.0 + 0.4 * sin(fx * 23.0 + fy * 7.0), 1.0)
				if giorno:
					if fy < 0.60:
						c = Color(0.20, 0.34, 0.16).lerp(Color(0.34, 0.46, 0.22), h * 0.7)
					else:
						c = Color(0.34, 0.44, 0.20).lerp(Color(0.60, 0.52, 0.34), clampf((fy - 0.60) * 1.6, 0.0, 1.0))
				else:
					c = Color(0.030, 0.040, 0.028).lerp(Color(0.070, 0.068, 0.050), h)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _nuovo_mat_unshaded(tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = tex
	m.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _aggiorna_portali_trasparenza() -> void:
	# I pannelli di ingressi/uscite (porte, corridoi, vani, cima scala, cielo
	# scala, terrazza) diventano trasparenti avvicinandosi all'uscita.
	if _player == null or not is_instance_valid(_player):
		return
	var testa := _player.global_position + Vector3(0.0, 1.2, 0.0)
	var alpha_min := {}
	for pv in _portali:
		var info: Dictionary = pv
		var nodo := info["nodo"] as Node3D
		var mat := info["mat"] as StandardMaterial3D
		if nodo == null or mat == null or not is_instance_valid(nodo):
			continue
		var d := testa.distance_to(nodo.global_position)
		var a := clampf((d - float(info["d0"])) / maxf(float(info["d1"]) - float(info["d0"]), 0.1), 0.0, 1.0)
		var chiave := mat.get_instance_id()
		if not alpha_min.has(chiave) or a < float(alpha_min[chiave]):
			alpha_min[chiave] = a
	for pv in _portali:
		var info: Dictionary = pv
		var nodo := info["nodo"] as Node3D
		var mat := info["mat"] as StandardMaterial3D
		if nodo == null or mat == null or not is_instance_valid(nodo):
			continue
		var a: float = float(alpha_min.get(mat.get_instance_id(), 1.0))
		mat.albedo_color.a = a
		nodo.visible = a > 0.02


func _nuovo_quad(parent: Node3D, nome: String, size: Vector2, pos: Vector3, rot_deg: Vector3,
		materiale: StandardMaterial3D) -> MeshInstance3D:
	var qm := QuadMesh.new()
	qm.size = size
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.mesh = qm
	mi.material_override = materiale
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _costruisci_vedute() -> void:
	_tex_finestra_g = _crea_tex_finestra(true)
	_tex_finestra_n = _crea_tex_finestra(false)
	_tex_fondo_est_g = _crea_tex_fondo_est(true)
	_tex_fondo_est_n = _crea_tex_fondo_est(false)
	_tex_int_g = _crea_tex_interna(true)
	_tex_int_n = _crea_tex_interna(false)
	_tex_cielo_g = _crea_tex_cielo(true)
	_tex_cielo_n = _crea_tex_cielo(false)
	_tex_panorama_g = _crea_tex_panorama(true)
	_tex_panorama_n = _crea_tex_panorama(false)
	_mat_finestra = _nuovo_mat_unshaded(_tex_finestra_g)
	_mat_fondo_est = _nuovo_mat_unshaded(_tex_fondo_est_g)
	_mat_fondo_int = _nuovo_mat_unshaded(_tex_int_g)
	_mat_cielo_scala = _nuovo_mat_unshaded(_tex_cielo_g)
	_mat_feritoia = _nuovo_mat_unshaded(_tex_panorama_g)
	_mat_fondo_scala = _nuovo_mat_unshaded(_tex_panorama_g)
	_mat_fondo_corridoio = _nuovo_mat_unshaded(_tex_int_g)


# ---------------------------------------------------------------- terrazza grande
func _istanzia_terrazza() -> void:
	_terrazza = MODELLO_TERRAZZA.instantiate() as Node3D
	_terrazza.name = "Terrazza"
	_terrazza_y = 30.0 + sommita_altezza - TERR_SUOLO
	_terrazza.position = Vector3(terrazza_offset.x, _terrazza_y, terrazza_offset.y)
	add_child(_terrazza)
	_applica_materiali(_terrazza, _materiali_terr)
	var fondo := StandardMaterial3D.new()
	fondo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fondo.albedo_color = Color(0.03, 0.024, 0.020, 1.0)
	fondo.cull_mode = BaseMaterial3D.CULL_DISABLED
	fondo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var q := QuadMesh.new()
	q.size = Vector2(1.8, 2.6)
	var mq := MeshInstance3D.new()
	mq.name = "FondoPortaTerrazza"
	mq.mesh = q
	mq.material_override = fondo
	mq.position = Vector3(0.0, 0.55, -(TERR_PARA_R + 0.95))
	mq.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_terrazza.add_child(mq)
	_portali.append({"mat": fondo, "nodo": mq, "d0": 1.4, "d1": 3.2})
	# collisione della terrazza
	_fisica_terrazza = StaticBody3D.new()
	_fisica_terrazza.name = "CollisioneTerrazza"
	_fisica_terrazza.position = _terrazza.position
	_fisica_terrazza.collision_layer = 1
	_fisica_terrazza.collision_mask = 0
	add_child(_fisica_terrazza)
	var forma := CylinderShape3D.new()
	forma.radius = TERR_R + 0.05
	forma.height = 0.30
	var cs := CollisionShape3D.new()
	cs.shape = forma
	cs.position = Vector3(0.0, TERR_SUOLO - 0.15, 0.0)
	_fisica_terrazza.add_child(cs)
	var n_seg := 64
	var span := TAU - 2.0 * TERR_GAP_HALF
	for i in range(n_seg):
		var a0 := TERR_GAP_HALF + span * float(i) / float(n_seg)
		var a1 := TERR_GAP_HALF + span * float(i + 1) / float(n_seg)
		var am := (a0 + a1) * 0.5
		var chord := 2.0 * TERR_PARA_R * sin((a1 - a0) * 0.5) * 1.12
		_col_box_terr(Vector3(sin(am) * TERR_PARA_R, 0.62, cos(am) * TERR_PARA_R),
			Vector3(chord, 1.24, 0.46), am)
	for side in [-1.0, 1.0]:
		_col_box_terr(Vector3(side * 0.90, 0.95, -TERR_PARA_R), Vector3(0.64, 1.90, 0.90))
	_col_box_terr(Vector3(0.0, 2.05, -TERR_PARA_R), Vector3(2.62, 0.46, 0.98))
	_col_box_terr(Vector3(0.0, 1.0, -TERR_PARA_R - 0.90), Vector3(2.0, 2.4, 0.20))


func _col_box_terr(pos: Vector3, size: Vector3, yaw: float = 0.0) -> void:
	var forma := BoxShape3D.new()
	forma.size = size
	var cs := CollisionShape3D.new()
	cs.shape = forma
	cs.position = pos
	cs.rotation.y = yaw
	_fisica_terrazza.add_child(cs)


# ---------------------------------------------------------------- zone (camere e corridoi)
func _definisci_zone() -> void:
	var defs: Array = []
	if tipo == "santuantine":
		# piano terra: camera1 con scala per il primo piano e due porte dei
		# corridoi che portano al cortile all'aperto; primo piano: solo camera2
		# con scala per il secondo piano; secondo piano: solo camera3 con scala
		# per la terrazza. Nessun corridoio ai piani superiori.
		defs = [
			{"id": "camera1", "kind": "camera", "off": Vector2(0, 0), "prev": "fuori", "next": "camera2", "label": "Camera 1 - pianoterra"},
			{"id": "corridoio1", "kind": "corridoio", "off": Vector2(40, 0), "prev": "camera1", "next": "cortile"},
			{"id": "corridoio2", "kind": "corridoio", "off": Vector2(80, 0), "prev": "camera1", "next": "cortile"},
			{"id": "cortile", "kind": "cortile", "off": Vector2(120, 0), "y": COR_Y, "prev": "corridoio1", "next": "corridoio2", "label": "Cortile all'aperto"},
			{"id": "camera2", "kind": "camera", "off": Vector2(160, 0), "prev": "camera1", "next": "camera3", "label": "Camera 2 - primo piano"},
			{"id": "camera3", "kind": "camera", "off": Vector2(200, 0), "prev": "camera2", "next": "terrazza", "label": "Camera 3 - secondo piano"},
		]
		_zona_finale = "camera3"
	else:
		defs = [
			{"id": "camera1", "kind": "camera", "off": Vector2(0, 0), "prev": "fuori", "next": "camera2", "label": "Camera 1 - pianoterra"},
			{"id": "camera2", "kind": "camera", "off": Vector2(80, 0), "prev": "camera1", "next": "terrazza", "label": "Camera 2 - primo piano"},
		]
		_zona_finale = "camera2"
	for d in defs:
		var id := str(d["id"])
		_zones[id] = d
		_zones[id]["lights"] = []
		_ordine_zone.append(id)


func _col_box_z(body: StaticBody3D, pos: Vector3, size: Vector3, yaw: float = 0.0) -> void:
	var forma := BoxShape3D.new()
	forma.size = size
	var cs := CollisionShape3D.new()
	cs.shape = forma
	cs.position = pos
	cs.rotation.y = yaw
	body.add_child(cs)


func _col_box_ruotata_z(body: StaticBody3D, pos: Vector3, size: Vector3, rot_x: float) -> void:
	var forma := BoxShape3D.new()
	forma.size = size
	var cs := CollisionShape3D.new()
	cs.shape = forma
	cs.position = pos
	cs.rotation.x = rot_x
	body.add_child(cs)


func _costruisci_collisione_camera(body: StaticBody3D) -> void:
	_col_box_z(body, Vector3(0.0, SUOLO_CAMERA - 0.10, 0.45), Vector3(6.6, 0.20, 7.6))
	var r_col := 3.06
	var ang_gap := 0.185
	var ang_stair := 0.185
	_arco_camera(body, r_col, ang_gap, PI - ang_stair, 13)
	_arco_camera(body, r_col, PI + ang_stair, TAU - ang_gap, 13)
	for side in [-1.0, 1.0]:
		_col_box_z(body, Vector3(side * 0.63, 1.0, 3.30), Vector3(0.16, 2.0, 1.20))
	_col_box_z(body, Vector3(0.0, 1.95, 3.30), Vector3(1.40, 0.20, 1.20))
	for pn in [NICHE_PHI, -NICHE_PHI]:
		var er := Vector3(sin(pn), 0.0, cos(pn))
		_col_box_z(body, er * (R_FLOOR - 0.55) + Vector3(0.0, 0.30, 0.0), Vector3(1.90, 0.60, 0.48), pn)
		_col_box_z(body, er * (R_FLOOR + 0.20) + Vector3(0.0, 1.20, 0.0), Vector3(1.90, 1.30, 0.45), pn)
	var z0 := -2.45
	var z1 := -(STAIR_S_BACK + 0.45)
	var len_z := z0 - z1
	var zc := (z0 + z1) * 0.5
	for side in [-1.0, 1.0]:
		_col_box_z(body, Vector3(side * 0.70, STAIR_WALL_TOP * 0.5, zc), Vector3(0.22, STAIR_WALL_TOP, len_z))
		_col_box_z(body, Vector3(side * 0.62, 1.01, -3.05), Vector3(0.16, 2.02, 0.95))
	_col_box_z(body, Vector3(0.0, 2.42, -3.05), Vector3(1.50, 0.80, 0.95))
	_col_box_z(body, Vector3(0.0, 1.3, z1 - 0.08), Vector3(1.6, 2.8, 0.18))
	var run := STAIR_S_END - STAIR_S0
	var dy := STAIR_H - SUOLO_CAMERA
	var lung := sqrt(run * run + dy * dy)
	var ang := atan2(dy, run)
	var ny := cos(ang)
	var nz := sin(ang)
	var pm := Vector3(0.0, (SUOLO_CAMERA + STAIR_H) * 0.5, -(STAIR_S0 + STAIR_S_END) * 0.5)
	_col_box_ruotata_z(body, pm - Vector3(0.0, 0.10 * ny, 0.10 * nz), Vector3(1.24, 0.20, lung + 0.10), ang)
	_col_box_z(body, Vector3(0.0, STAIR_H - 0.10, -(STAIR_S_END + STAIR_S_BACK) * 0.5 - 0.02),
		Vector3(1.30, 0.20, STAIR_S_BACK - STAIR_S_END + 0.24))


func _arco_camera(body: StaticBody3D, r_col: float, a_start: float, a_end: float, n_seg: int) -> void:
	var span := a_end - a_start
	for i in range(n_seg):
		var a0 := a_start + span * float(i) / float(n_seg)
		var a1 := a_start + span * float(i + 1) / float(n_seg)
		var am := (a0 + a1) * 0.5
		var chord := 2.0 * r_col * sin((a1 - a0) * 0.5) * 1.12
		_col_box_z(body, Vector3(sin(am) * r_col, 2.4, cos(am) * r_col), Vector3(chord, 4.8, 0.55), am)


func _costruisci_collisione_corridoio(body: StaticBody3D) -> void:
	_col_box_z(body, Vector3(0.0, COR_FLOOR - 0.10, 0.0), Vector3(2.0, 0.20, COR_L + 0.5))
	for side in [-1.0, 1.0]:
		_col_box_z(body, Vector3(side * 0.86, 1.4, 0.0), Vector3(0.28, 2.8, COR_L + 0.5))
	for sz in [-1.0, 1.0]:
		_col_box_z(body, Vector3(0.0, 1.4, sz * (COR_L * 0.5 + 0.22)), Vector3(2.0, 2.8, 0.30))


func _crea_spot_z(root: Node3D, nome: String, pos_loc: Vector3, target_loc: Vector3,
		colore: Color, energia: float, raggio: float, angolo: float) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.name = nome
	l.light_color = colore
	l.light_energy = energia
	l.spot_range = raggio
	l.spot_angle = angolo
	l.spot_angle_attenuation = 1.15
	l.spot_attenuation = 1.0
	l.shadow_enabled = false
	l.position = pos_loc
	root.add_child(l)
	l.look_at(root.to_global(target_loc), Vector3.UP)
	return l


func _costruisci_zone() -> void:
	for id_v in _ordine_zone:
		var id := str(id_v)
		var d: Dictionary = _zones[id]
		var root := Node3D.new()
		root.name = "Zona_" + id
		root.position = Vector3(float((d["off"] as Vector2).x), float(d.get("y", 0.0)), float((d["off"] as Vector2).y))
		add_child(root)
		d["node"] = root
		var body := StaticBody3D.new()
		body.name = "Collisione_" + id
		body.collision_layer = 1
		body.collision_mask = 0
		root.add_child(body)
		if String(d["kind"]) == "camera":
			var mod := MODELLO_CAMERA.instantiate() as Node3D
			mod.name = "CameraModulo"
			root.add_child(mod)
			var ocra := (id == "camera1" and tipo == "santuantine")
			_applica_materiali(mod, _materiali_cam1 if ocra else _materiali_int)
			_costruisci_collisione_camera(body)
			_costruisci_vedute_camera(root, id, body)
			_costruisci_luci_camera(root, id)
			if ocra:
				_costruisci_spirali_camera1(root)
				_costruisci_porte_corridoio_camera1(root)
			# 3 pintadere nella stanza + 3 lungo la scala della camera.
			var pin_cam: Array = [
				Vector3(-1.35, SUOLO_CAMERA + 0.58, 0.25),
				Vector3(1.25, SUOLO_CAMERA + 0.58, -0.45),
				Vector3(0.0, SUOLO_CAMERA + 0.58, 1.55),
			]
			pin_cam.append_array(_pintadere_scala_camera())
			PintadereMondo.popola_interno(root, pin_cam)
		elif String(d["kind"]) == "cortile":
			_costruisci_cortile(root, id, body)
			PintadereMondo.popola_interno(root, [
				Vector3(0.0, COR_SUOLO + 0.58, 0.0),
				Vector3(2.4, COR_SUOLO + 0.58, 1.8),
				Vector3(-2.4, COR_SUOLO + 0.58, -1.8),
			])
		else:
			var mod := MODELLO_CORRIDOIO.instantiate() as Node3D
			mod.name = "CorridoioModulo"
			root.add_child(mod)
			_applica_materiali(mod, _materiali_int, _mat_terra_corridoio)
			_costruisci_collisione_corridoio(body)
			_costruisci_vedute_corridoio(root)
			_costruisci_luci_corridoio(root, id)
			PintadereMondo.popola_interno(root, [
				Vector3(0.0, COR_FLOOR + 0.58, -1.4),
				Vector3(0.0, COR_FLOOR + 0.58, 0.0),
				Vector3(0.0, COR_FLOOR + 0.58, 1.4),
			])


func _pintadere_scala_camera() -> Array:
	var out: Array = []
	var run := STAIR_S_END - STAIR_S0
	for sv in [2.2, 4.2, 6.2]:
		var s := float(sv)
		var y := SUOLO_CAMERA + (STAIR_H - SUOLO_CAMERA) * (s / run) + 0.55
		out.append(Vector3(0.0, y, -(STAIR_S0 + s)))
	return out


func _costruisci_vedute_camera(root: Node3D, id: String, body: StaticBody3D) -> void:
	_nuovo_quad(root, "FinestraCielo", Vector2(0.92, 0.92), Vector3(0.0, 2.92, Z_FINESTRA_CIELO),
		Vector3(0.0, 180.0, 0.0), _mat_finestra)
	var mat_porta := _mat_fondo_est if id == "camera1" else _mat_fondo_int
	var q_fp := _nuovo_quad(root, "FondoPorta", Vector2(3.2, 3.2), Vector3(0.0, 1.55, Z_FONDO_PORTA),
		Vector3(0.0, 180.0, 0.0), mat_porta)
	_portali.append({"mat": mat_porta, "nodo": q_fp, "d0": 1.7, "d1": 3.8})
	var zc := -((2.55 + STAIR_S_BACK) * 0.5 + 0.1)
	var q_ts := _nuovo_quad(root, "TettoScala", Vector2(1.9, STAIR_S_BACK - 2.4 + 0.9),
		Vector3(0.0, STAIR_WALL_TOP + 0.02, zc), Vector3(90.0, 0.0, 0.0), _mat_cielo_scala)
	_portali.append({"mat": _mat_cielo_scala, "nodo": q_ts, "d0": 3.0, "d1": 6.2})
	_nuovo_quad(root, "FeritoiaScala", Vector2(0.26, 0.66), Vector3(-0.545, 1.95, -4.51),
		Vector3(0.0, 90.0, 0.0), _mat_feritoia)
	var q_fs := _nuovo_quad(root, "FondoScala", Vector2(1.70, 2.35),
		Vector3(0.0, STAIR_H + 0.98, -(STAIR_S_BACK + 0.62)),
		Vector3(0.0, 180.0, 0.0), _mat_fondo_scala)
	_portali.append({"mat": _mat_fondo_scala, "nodo": q_fs, "d0": 1.7, "d1": 3.8})


func _raggio_camera_interno(y: float) -> float:
	if y <= 2.2:
		return 2.85 - (2.85 - 2.74) * (y / 2.2)
	var t := clampf((y - 2.2) / (5.18 - 2.2), 0.0, 1.0)
	return 2.74 * pow(cos(t * PI * 0.5), 0.80)


func _crea_spirale_camera1(root: Node3D, nome: String, phi_c: float, y_c: float,
		raggio: float, giri: float, larghezza: float, mat: Material) -> void:
	# simbolo neolitico a spirale dipinto di bianco sulla parete della camera
	var passi := 110
	var centri: Array = []
	for i in range(passi + 1):
		var t := float(i) / float(passi) * giri * TAU
		var rr := raggio * (1.0 - 0.93 * float(i) / float(passi))
		centri.append(Vector2(rr * cos(t), rr * sin(t)))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var left_pts: Array = []
	var right_pts: Array = []
	for i in range(passi + 1):
		var p: Vector2 = centri[i]
		var p_prev: Vector2 = centri[maxi(0, i - 1)]
		var p_next: Vector2 = centri[mini(passi, i + 1)]
		var tang := (p_next - p_prev)
		if tang.length() < 0.0001:
			tang = Vector2(1.0, 0.0)
		tang = tang.normalized()
		var norm := Vector2(-tang.y, tang.x)
		for side_v in [-1.0, 1.0]:
			var off: Vector2 = p + norm * (larghezza * 0.5 * float(side_v))
			var yy := y_c + off.y
			var rad := _raggio_camera_interno(yy) - 0.10
			var ang := phi_c + off.x / maxf(rad, 0.5)
			var pos := Vector3(sin(ang) * rad, yy, cos(ang) * rad)
			if side_v < 0.0:
				left_pts.append(pos)
			else:
				right_pts.append(pos)
	for i in range(passi):
		var l0: Vector3 = left_pts[i + 1]
		var l1: Vector3 = left_pts[i]
		var r0: Vector3 = right_pts[i + 1]
		var r1: Vector3 = right_pts[i]
		for v in [l0, l1, r0, l1, r1, r0]:
			st.add_vertex(v)
	st.generate_normals()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)


func _costruisci_spirali_camera1(root: Node3D) -> void:
	# Disegni piccoli e grandi con spirali neolitiche bianche sulle pareti
	# libere della prima camera (tra nicchie, porta e scala).
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.93, 0.86)
	mat.roughness = 1.0
	mat.metallic = 0.0
	mat.metallic_specular = 0.05
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.emission_enabled = true
	mat.emission = Color(0.95, 0.92, 0.84)
	mat.emission_energy_multiplier = 0.06
	mat.name = "PitturaBiancaSpirali"
	var disegni := [
		{"n": "Spirale_grande_1", "phi": deg_to_rad(112.0), "y": 1.50, "r": 0.44, "giri": 2.3, "w": 0.055},
		{"n": "Spirale_grande_2", "phi": deg_to_rad(-118.0), "y": 1.45, "r": 0.38, "giri": 2.1, "w": 0.050},
		{"n": "Spirale_piccola_1", "phi": deg_to_rad(92.0), "y": 2.0, "r": 0.19, "giri": 1.8, "w": 0.040},
		{"n": "Spirale_piccola_2", "phi": deg_to_rad(-96.0), "y": 2.0, "r": 0.17, "giri": 1.8, "w": 0.038},
		{"n": "Spirale_piccola_3", "phi": deg_to_rad(138.0), "y": 0.88, "r": 0.18, "giri": 1.6, "w": 0.038},
		{"n": "Spirale_piccola_4", "phi": deg_to_rad(-142.0), "y": 0.88, "r": 0.20, "giri": 1.7, "w": 0.040},
	]
	for d_v in disegni:
		var d: Dictionary = d_v
		_crea_spirale_camera1(root, str(d["n"]), float(d["phi"]), float(d["y"]),
			float(d["r"]), float(d["giri"]), float(d["w"]), mat)


func _costruisci_vedute_corridoio(root: Node3D) -> void:
	for sz in [-1.0, 1.0]:
		var q_c := _nuovo_quad(root, "FondoCorridoio", Vector2(1.9, 2.5),
			Vector3(0.0, 1.25, sz * (COR_L * 0.5 + 0.14)),
			Vector3(0.0, 180.0 if sz < 0.0 else 0.0, 0.0), _mat_fondo_corridoio)
		_portali.append({"mat": _mat_fondo_corridoio, "nodo": q_c, "d0": 1.6, "d1": 3.6})


func _costruisci_luci_camera(root: Node3D, id: String) -> void:
	var luci: Array = _zones[id]["lights"]
	var lf := _crea_spot_z(root, "LuceFinestra_" + id, Vector3(0.0, 3.10, 2.92),
		Vector3(0.0, 0.55, -0.55), Color(1.0, 0.93, 0.82), 2.9, 11.0, 48.0)
	luci.append({"node": lf, "day": 2.9, "night": 0.08, "dcol": Color(1.0, 0.93, 0.82), "ncol": Color(0.55, 0.68, 1.0)})
	var lp := _crea_spot_z(root, "LucePorta_" + id, Vector3(0.0, 1.35, 3.05),
		Vector3(0.0, 1.00, -1.20), Color(1.0, 0.92, 0.78), 1.4, 9.0, 62.0)
	luci.append({"node": lp, "day": 1.4, "night": 0.015, "dcol": Color(1.0, 0.92, 0.78), "ncol": Color(0.50, 0.62, 1.0)})
	var lr := OmniLight3D.new()
	lr.name = "LuceRiempimento_" + id
	lr.position = Vector3(0.0, 3.0, -0.2)
	lr.light_color = Color(1.0, 0.87, 0.70)
	lr.light_energy = 0.50
	lr.omni_range = 8.5
	lr.omni_attenuation = 1.1
	lr.shadow_enabled = false
	root.add_child(lr)
	luci.append({"node": lr, "day": 0.50, "night": 0.0, "dcol": Color(1.0, 0.87, 0.70), "ncol": Color(0.55, 0.68, 1.0)})
	var ls := _crea_spot_z(root, "LuceScala_" + id, Vector3(0.0, STAIR_WALL_TOP - 0.35, -(STAIR_S_BACK - 0.55)),
		Vector3(0.0, STAIR_H * 0.45, -(STAIR_S0 + 2.0)), Color(0.92, 0.96, 1.0), 2.8, 12.0, 42.0)
	luci.append({"node": ls, "day": 2.8, "night": 0.07, "dcol": Color(0.92, 0.96, 1.0), "ncol": Color(0.52, 0.64, 1.0)})
	var lb := OmniLight3D.new()
	lb.name = "LuceScalaBassa_" + id
	lb.position = Vector3(0.0, STAIR_H * 0.55, -(STAIR_S0 + 2.4))
	lb.light_color = Color(1.0, 0.91, 0.78)
	lb.light_energy = 0.55
	lb.omni_range = 6.5
	lb.omni_attenuation = 1.1
	lb.shadow_enabled = false
	root.add_child(lb)
	luci.append({"node": lb, "day": 0.55, "night": 0.0, "dcol": Color(1.0, 0.91, 0.78), "ncol": Color(0.55, 0.68, 1.0)})


func _costruisci_luci_corridoio(root: Node3D, id: String) -> void:
	var luci: Array = _zones[id]["lights"]
	for k in range(3):
		var z := -1.5 + float(k) * 1.5
		var l := OmniLight3D.new()
		l.name = "LuceCorridoio_%s_%d" % [id, k]
		l.position = Vector3(0.0, 1.75, z)
		l.light_color = Color(1.0, 0.88, 0.72)
		l.light_energy = 0.0
		l.omni_range = 3.4
		l.omni_attenuation = 1.2
		l.shadow_enabled = false
		root.add_child(l)
		luci.append({"node": l, "day": 0.55, "night": 0.0, "dcol": Color(1.0, 0.88, 0.72), "ncol": Color(0.55, 0.68, 1.0)})


# ---------------------------------------------------------------- cortile all'aperto e porte corridoi
func _costruisci_porte_corridoio_camera1(root: Node3D) -> void:
	# Due ingressi dei corridoi sulla parete della prima camera (piano terra),
	# ai lati della porta d'ingresso: a sinistra (angolo +) corridoio1,
	# a destra (angolo -) corridoio2.
	var idx := 0
	for seg in [1.0, -1.0]:
		idx += 1
		var sg: float = seg
		var a := ANG_CORRIDOIO * sg
		var dir_out := Vector3(sin(a), 0.0, cos(a))
		var tangent := Vector3(cos(a), 0.0, -sin(a))
		var nodo := Node3D.new()
		nodo.name = "PortaCorridoio%d" % idx
		root.add_child(nodo)
		var r_vis := R_FLOOR - 0.10
		# vano scuro del corridoio (vista interna del corridoio)
		var q_v := _nuovo_quad(nodo, "VanoCorridoio", Vector2(0.86, 2.0),
			dir_out * (R_FLOOR - 0.03) + Vector3(0.0, 1.05, 0.0),
			Vector3(0.0, rad_to_deg(a) + 180.0, 0.0), _mat_fondo_corridoio)
		_portali.append({"mat": _mat_fondo_corridoio, "nodo": q_v, "d0": 1.4, "d1": 3.3})
		# stipiti e architrave in pietra ocra come la camera
		var m_stipite := _materiali_cam1["PietraC"] as Material
		var m_arco := _materiali_cam1["PietraD"] as Material
		for lato in [-1.0, 1.0]:
			var box := MeshInstance3D.new()
			box.name = "StipiteCorridoio_%d" % idx
			var bm := BoxMesh.new()
			bm.size = Vector3(0.17, 2.16, 0.36)
			box.mesh = bm
			box.material_override = m_stipite
			box.position = dir_out * r_vis + tangent * (0.53 * float(lato)) + Vector3(0.0, 1.08, 0.0)
			box.rotation.y = a
			nodo.add_child(box)
		var arch := MeshInstance3D.new()
		arch.name = "ArchitraveCorridoio_%d" % idx
		var am := BoxMesh.new()
		am.size = Vector3(1.36, 0.24, 0.38)
		arch.mesh = am
		arch.material_override = m_arco
		arch.position = dir_out * r_vis + Vector3(0.0, 2.28, 0.0)
		arch.rotation.y = a
		nodo.add_child(arch)


func _quad_muro(st: SurfaceTool, a0: float, a1: float, r: float, y0: float, y1: float) -> void:
	var p00 := Vector3(sin(a0) * r, y0, cos(a0) * r)
	var p01 := Vector3(sin(a0) * r, y1, cos(a0) * r)
	var p10 := Vector3(sin(a1) * r, y0, cos(a1) * r)
	var p11 := Vector3(sin(a1) * r, y1, cos(a1) * r)
	var u0 := a0 * r / 1.6
	var u1 := a1 * r / 1.6
	var v0 := y0 / 1.6
	var v1 := y1 / 1.6
	var tris := [
		[p00, Vector2(u0, v1)], [p10, Vector2(u1, v1)], [p11, Vector2(u1, v0)],
		[p00, Vector2(u0, v1)], [p11, Vector2(u1, v0)], [p01, Vector2(u0, v0)],
	]
	for t in tris:
		var p: Vector3 = t[0]
		var uv: Vector2 = t[1]
		st.set_uv(uv)
		st.set_normal(Vector3.UP)
		st.add_vertex(p)


func _quad_cima(st: SurfaceTool, a0: float, a1: float, r0: float, r1: float, y: float) -> void:
	var p00 := Vector3(sin(a0) * r0, y, cos(a0) * r0)
	var p01 := Vector3(sin(a0) * r1, y, cos(a0) * r1)
	var p10 := Vector3(sin(a1) * r0, y, cos(a1) * r0)
	var p11 := Vector3(sin(a1) * r1, y, cos(a1) * r1)
	for p in [p00, p10, p11, p00, p11, p01]:
		var pv: Vector3 = p
		st.set_uv(Vector2(pv.x / 1.6, pv.z / 1.6))
		st.set_normal(Vector3.UP)
		st.add_vertex(pv)


func _costruisci_collisione_cortile(body: StaticBody3D) -> void:
	# pavimento calpestabile
	var f := CylinderShape3D.new()
	f.radius = COR_WALL_OUT + 1.2
	f.height = 0.30
	var cs := CollisionShape3D.new()
	cs.shape = f
	cs.position = Vector3(0.0, COR_SUOLO - 0.15, 0.0)
	body.add_child(cs)
	# muro ad anello con due varchi (angoli 0 e PI)
	var r_col := (COR_WALL_R + COR_WALL_OUT) * 0.5
	var n_seg := 64
	var step := TAU / float(n_seg)
	for i in range(n_seg):
		var a0 := -PI + step * float(i)
		var a1 := a0 + step
		var am := (a0 + a1) * 0.5
		var da := absf(wrapf(am, -PI, PI))
		var chord := 2.0 * r_col * sin(step * 0.5) * 1.12
		if da < COR_DOOR_HALF + 0.03 or absf(da - PI) < COR_DOOR_HALF + 0.03:
			# architrave sopra il varco (non blocca il passaggio a terra)
			_col_box_z(body, Vector3(sin(am) * r_col, (COR_DOOR_H + COR_WALL_H) * 0.5, cos(am) * r_col),
				Vector3(chord, COR_WALL_H - COR_DOOR_H + 0.2, 1.1), am)
			continue
		_col_box_z(body, Vector3(sin(am) * r_col, COR_WALL_H * 0.5 + COR_SUOLO, cos(am) * r_col),
			Vector3(chord, COR_WALL_H + 0.2, 1.1), am)


func _costruisci_luci_cortile(root: Node3D, id: String) -> void:
	var luci: Array = _zones[id]["lights"]
	var l := OmniLight3D.new()
	l.name = "LuceCortile_" + id
	l.position = Vector3(0.0, 3.4, 0.0)
	l.light_color = Color(1.0, 0.94, 0.82)
	l.light_energy = 0.0
	l.omni_range = 16.0
	l.omni_attenuation = 1.0
	l.shadow_enabled = false
	root.add_child(l)
	luci.append({"node": l, "day": 1.15, "night": 0.16, "dcol": Color(1.0, 0.94, 0.82), "ncol": Color(0.55, 0.68, 1.0)})
	var l2 := OmniLight3D.new()
	l2.name = "LuceCieloCortile_" + id
	l2.position = Vector3(0.0, 8.5, 0.0)
	l2.light_color = Color(0.95, 0.97, 1.0)
	l2.light_energy = 0.0
	l2.omni_range = 20.0
	l2.omni_attenuation = 0.9
	l2.shadow_enabled = false
	root.add_child(l2)
	luci.append({"node": l2, "day": 0.9, "night": 0.12, "dcol": Color(0.95, 0.97, 1.0), "ncol": Color(0.50, 0.62, 1.0)})


func _costruisci_cortile(root: Node3D, id: String, body: StaticBody3D) -> void:
	var mat_muro := _materiali_int["CortileMuro"] as Material
	var mat_pav := _materiali_int["CortilePav"] as Material
	# pavimento lastricato circolare
	var disco := MeshInstance3D.new()
	disco.name = "PavimentoCortile"
	var cil := CylinderMesh.new()
	cil.top_radius = COR_R + 0.05
	cil.bottom_radius = COR_R + 0.05
	cil.height = 0.14
	cil.radial_segments = 64
	cil.rings = 1
	disco.mesh = cil
	disco.material_override = mat_pav
	disco.position = Vector3(0.0, COR_SUOLO - 0.07, 0.0)
	root.add_child(disco)
	# muro circolare a cielo aperto con due aperture (angoli 0 e PI)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_seg := 72
	var step := TAU / float(n_seg)
	for i in range(n_seg):
		var a0 := -PI + step * float(i)
		var a1 := a0 + step
		var am := (a0 + a1) * 0.5
		var da_m := absf(wrapf(am, -PI, PI))
		var in_porta := da_m < COR_DOOR_HALF or absf(da_m - PI) < COR_DOOR_HALF
		var y0 := COR_SUOLO
		if in_porta:
			y0 = COR_DOOR_H
		_quad_muro(st, a0, a1, COR_WALL_R, y0, COR_WALL_H)
		_quad_muro(st, a1, a0, COR_WALL_OUT, y0, COR_WALL_H)
		_quad_cima(st, a0, a1, COR_WALL_R, COR_WALL_OUT, COR_WALL_H)
		if in_porta:
			_quad_cima(st, a0, a1, COR_WALL_R, COR_WALL_OUT, COR_DOOR_H)
	st.generate_normals()
	var mesh := st.commit()
	var muro := MeshInstance3D.new()
	muro.name = "MuroCortile"
	muro.mesh = mesh
	muro.material_override = mat_muro
	root.add_child(muro)
	# merli in cima al muro
	var n_merli := 14
	for i in range(n_merli):
		var ang := TAU * float(i) / float(n_merli) + 0.12
		var da := absf(wrapf(ang, -PI, PI))
		if da < 0.28 or absf(da - PI) < 0.28:
			continue
		var r_m := (COR_WALL_R + COR_WALL_OUT) * 0.5
		var mb := MeshInstance3D.new()
		mb.name = "MerloCortile%d" % i
		var bmesh := BoxMesh.new()
		bmesh.size = Vector3(1.15, 0.55, 0.80)
		mb.mesh = bmesh
		mb.material_override = mat_muro
		mb.position = Vector3(sin(ang) * r_m, COR_WALL_H + 0.275, cos(ang) * r_m)
		mb.rotation.y = ang
		root.add_child(mb)
	# stipiti, architravi e varchi scuri dei due portali
	# (angolo 0, +Z = corridoio1; angolo PI, -Z = corridoio2)
	for sz in [1.0, -1.0]:
		var s: float = sz
		var zc := s * (COR_WALL_R + 0.40)
		var idx_p := 1 if s > 0.0 else 2
		for lx in [-1.0, 1.0]:
			var jamb := MeshInstance3D.new()
			jamb.name = "StipiteCortile_%d" % idx_p
			var jm := BoxMesh.new()
			jm.size = Vector3(0.34, COR_DOOR_H, 0.78)
			jamb.mesh = jm
			jamb.material_override = mat_muro
			jamb.position = Vector3(float(lx) * 0.86, COR_DOOR_H * 0.5, zc)
			root.add_child(jamb)
		var arch := MeshInstance3D.new()
		arch.name = "ArchitraveCortile_%d" % idx_p
		var am := BoxMesh.new()
		am.size = Vector3(2.10, 0.34, 0.82)
		arch.mesh = am
		arch.material_override = mat_muro
		arch.position = Vector3(0.0, COR_DOOR_H + 0.17, zc)
		root.add_child(arch)
		var q_vc := _nuovo_quad(root, "VanoCortile_%d" % idx_p, Vector2(1.75, 2.5),
			Vector3(0.0, 1.22, s * (COR_WALL_OUT + 0.60)),
			Vector3(0.0, 180.0 if s > 0.0 else 0.0, 0.0), _mat_fondo_corridoio)
		_portali.append({"mat": _mat_fondo_corridoio, "nodo": q_vc, "d0": 1.4, "d1": 3.3})
	_costruisci_collisione_cortile(body)
	_costruisci_luci_cortile(root, id)


# ---------------------------------------------------------------- transizioni
func _orienta_giocatore(dir: Vector3) -> void:
	var d := Vector3(dir.x, 0.0, dir.z)
	if d.length() < 0.001:
		return
	d = d.normalized()
	var yaw := atan2(-d.x, -d.z)
	_player.set("yaw", yaw)
	var piv := _player.get_node_or_null("CameraPivot") as Node3D
	if piv != null:
		piv.rotation.y = yaw
	var vis := _player.get_node_or_null("Visual") as Node3D
	if vis != null:
		vis.rotation.y = yaw


func _teletrasporta(pos_globale: Vector3, direzione: Vector3) -> void:
	_player.global_position = pos_globale
	_player.velocity = Vector3.ZERO
	_orienta_giocatore(direzione)


func _zona_root(id: String) -> Node3D:
	return _zones[id]["node"] as Node3D


func _metti_in_zona(id: String, pos_loc: Vector3, dir_loc: Vector3) -> void:
	_zona = id
	_modo = "interno"
	_dentro = true
	var zr := _zona_root(id)
	_teletrasporta(zr.to_global(pos_loc), zr.global_transform.basis * dir_loc)
	_player.call("imposta_strisciamento", false)
	_player.call("imposta_prima_persona", true)


func _entra() -> void:
	_cooldown = 0.95
	_metti_in_zona("camera1", Vector3(0.0, SUOLO_CAMERA + 0.06, 1.60), Vector3(0.0, 0.0, -1.0))
	if Ui != null:
		var nome := "Nuraghe Quadrilobato" if tipo == "santuantine" else "Nuraghe Trilobato"
		Ui.show_toast("Entri nel " + nome)


func _esci() -> void:
	_cooldown = 1.0
	_modo = "fuori"
	_dentro = false
	_zona = ""
	var front := Vector3(esterno_fx, 0.0, esterno_fz).normalized()
	var fuori := Vector3(esterno_x, esterno_y, esterno_z) + front * 1.35
	fuori.y = esterno_y + 0.06
	_teletrasporta(fuori, front)
	_player.call("imposta_prima_persona", false)
	_player.call("imposta_strisciamento", false)
	if Ui != null:
		Ui.show_toast("Esci dal nuraghe")


func _sali_terrazza() -> void:
	_cooldown = 1.0
	_modo = "terrazza"
	_dentro = true
	_zona = "terrazza"
	var pos_t := _terrazza.to_global(Vector3(0.0, TERR_SUOLO + 0.07, -(TERR_PARA_R - 1.65)))
	_teletrasporta(pos_t, _terrazza.global_transform.basis * Vector3(0.0, 0.0, 1.0))
	_player.call("imposta_prima_persona", true)
	if Ui != null:
		Ui.show_toast("Sei sulla sommita' del nuraghe: ammira il panorama")


func _scendi_terrazza() -> void:
	_cooldown = 1.0
	_metti_in_zona(_zona_finale, Vector3(0.0, STAIR_H + 0.08, -(STAIR_S_BACK - 0.72)), Vector3(0.0, 0.0, 1.0))
	if Ui != null:
		Ui.show_toast("Scendi la scala del nuraghe")


func _attraversa_camera(id: String, da_scala: bool) -> void:
	var d: Dictionary = _zones[id]
	var dest := str(d["next"]) if da_scala else str(d["prev"])
	_cooldown = 0.95
	if dest == "fuori":
		_esci()
		return
	if dest == "terrazza":
		_sali_terrazza()
		return
	if dest.begins_with("corridoio"):
		if da_scala:
			_metti_in_zona(dest, Vector3(0.0, COR_FLOOR + 0.07, -1.45), Vector3(0.0, 0.0, 1.0))
		else:
			_metti_in_zona(dest, Vector3(0.0, COR_FLOOR + 0.07, 1.45), Vector3(0.0, 0.0, -1.0))
		return
	# camera successiva (Losa) o camera precedente: si arriva dalla porta o dal pianerottolo
	if da_scala:
		_metti_in_zona(dest, Vector3(0.0, SUOLO_CAMERA + 0.06, 1.60), Vector3(0.0, 0.0, -1.0))
	else:
		_metti_in_zona(dest, Vector3(0.0, STAIR_H + 0.08, -(STAIR_S_BACK - 0.72)), Vector3(0.0, 0.0, 1.0))


func _entra_corridoio_da_camera1(dest: String) -> void:
	# dal piano terra si entra nel corridoio e si cammina verso il cortile
	_cooldown = 0.95
	_metti_in_zona(dest, Vector3(0.0, COR_FLOOR + 0.07, -1.45), Vector3(0.0, 0.0, 1.0))
	if Ui != null:
		Ui.show_toast("Entri nel corridoio del nuraghe")


func _metti_in_cortile(da_corridoio: String) -> void:
	_cooldown = 0.95
	var pos := Vector3(0.0, COR_SUOLO + 0.07, COR_R - 1.35)
	var dir_in := Vector3(0.0, 0.0, -1.0)
	if da_corridoio != "corridoio1":
		pos = Vector3(0.0, COR_SUOLO + 0.07, -(COR_R - 1.35))
		dir_in = Vector3(0.0, 0.0, 1.0)
	_metti_in_zona("cortile", pos, dir_in)
	if Ui != null:
		Ui.show_toast("Sei nel cortile all'aperto del nuraghe")


func _entra_nel_corridoio(id: String) -> void:
	# dal cortile si rientra nel corridoio e si torna verso il piano terra
	_cooldown = 0.95
	_metti_in_zona(id, Vector3(0.0, COR_FLOOR + 0.07, 1.45), Vector3(0.0, 0.0, -1.0))


func _attraversa_corridoio(id: String, avanti: bool) -> void:
	var d: Dictionary = _zones[id]
	if avanti:
		var dest := str(d["next"])
		if dest == "cortile":
			_metti_in_cortile(id)
		else:
			_cooldown = 0.95
			_metti_in_zona(dest, Vector3(0.0, SUOLO_CAMERA + 0.06, 1.60), Vector3(0.0, 0.0, -1.0))
	else:
		var prev := str(d["prev"])
		_cooldown = 0.95
		if prev == "camera1" and tipo == "santuantine":
			var seg := 1.0 if id == "corridoio1" else -1.0
			var a := ANG_CORRIDOIO * seg
			_metti_in_zona("camera1",
				Vector3(sin(a) * (R_FLOOR - 1.0), SUOLO_CAMERA + 0.06, cos(a) * (R_FLOOR - 1.0)),
				Vector3(-sin(a), 0.0, -cos(a)))
		else:
			_metti_in_zona(prev, Vector3(0.0, STAIR_H + 0.08, -(STAIR_S_BACK - 0.72)), Vector3(0.0, 0.0, 1.0))


# ---------------------------------------------------------------- ciclo giorno/notte e luci
func _aggiorna_ciclo() -> void:
	if _ciclo == null or not is_instance_valid(_ciclo):
		_ciclo = get_tree().root.find_child("CicloGiornoNotte", true, false)
	if _ciclo != null and _ciclo.has_method("grado_notte"):
		_notte = clampf(float(_ciclo.call("grado_notte")), 0.0, 1.0)
	else:
		_notte = 0.0


func _aggiorna_luci_notte(n: float) -> void:
	var k := smoothstep(0.25, 0.75, n)
	var fatt := lerpf(1.0, 0.26, k)
	for nome in ["PietraA", "PietraB", "PietraC", "PietraD", "CortileMuro", "CortilePav"]:
		var mi := _materiali_int.get(nome) as StandardMaterial3D
		if mi != null:
			mi.albedo_color = (_tinte_base[nome] as Color) * fatt
		var mc := _materiali_cam1.get(nome) as StandardMaterial3D
		if mc != null:
			mc.albedo_color = (_tinte_base_cam1[nome] as Color) * fatt
	var mt := _materiali_int.get("Terra") as StandardMaterial3D
	if mt != null:
		mt.albedo_color = (_tinte_base["Terra"] as Color) * lerpf(1.0, 0.35, k)
	var mt1 := _materiali_cam1.get("Terra") as StandardMaterial3D
	if mt1 != null:
		mt1.albedo_color = (_tinte_base_cam1["Terra"] as Color) * lerpf(1.0, 0.35, k)
	if _mat_terra_corridoio != null:
		_mat_terra_corridoio.albedo_color = Color(1.0, 0.97, 0.92) * fatt
	var attiva := _modo == "interno"
	for id_v in _ordine_zone:
		var id := str(id_v)
		var luci: Array = _zones[id]["lights"]
		for lv in luci:
			var info := lv as Dictionary
			var node := info["node"] as Light3D
			if node == null:
				continue
			if attiva and id == _zona:
				node.light_energy = lerpf(float(info["day"]), float(info["night"]), k)
				node.light_color = (info["dcol"] as Color).lerp(info["ncol"] as Color, k)
			else:
				node.light_energy = 0.0
	var notte_vis := 1.0 if n > 0.5 else 0.0
	if not is_equal_approx(notte_vis, _notte_vis):
		_notte_vis = notte_vis
		var notte := n > 0.5
		_mat_finestra.albedo_texture = _tex_finestra_n if notte else _tex_finestra_g
		_mat_fondo_est.albedo_texture = _tex_fondo_est_n if notte else _tex_fondo_est_g
		_mat_fondo_int.albedo_texture = _tex_int_n if notte else _tex_int_g
		_mat_cielo_scala.albedo_texture = _tex_cielo_n if notte else _tex_cielo_g
		_mat_feritoia.albedo_texture = _tex_panorama_n if notte else _tex_panorama_g
		_mat_fondo_scala.albedo_texture = _tex_panorama_n if notte else _tex_panorama_g
		_mat_fondo_corridoio.albedo_texture = _tex_int_n if notte else _tex_int_g


func contiene_player(pos_globale: Vector3) -> bool:
	if _modo != "interno" or _zona == "" or not _zones.has(_zona):
		return false
	var zr := _zona_root(_zona)
	var p := zr.to_local(pos_globale)
	var kind := String(_zones[_zona]["kind"])
	if kind == "corridoio":
		return absf(p.x) < 1.2 and absf(p.z) < 3.0 and p.y > -0.6 and p.y < 2.8
	if kind == "cortile":
		return Vector2(p.x, p.z).length() < COR_WALL_R + 0.8 and p.y > -0.6 and p.y < COR_WALL_H + 1.0
	return Vector2(p.x, p.z).length() < 14.0 and p.y > -0.6 and p.y < STAIR_WALL_TOP + 0.5


func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta
	_aggiorna_ciclo()
	_aggiorna_luci_notte(_notte)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
		if _player == null:
			return
	var pp := _player.global_position
	_aggiorna_portali_trasparenza()
	if _modo == "fuori":
		if _cooldown > 0.0:
			return
		var dx := pp.x - esterno_x
		var dz := pp.z - esterno_z
		var front := Vector2(esterno_fx, esterno_fz)
		if front.length() < 0.001:
			front = Vector2(0.0, 1.0)
		front = front.normalized()
		var signed := dx * front.x + dz * front.y
		var lateral := absf(dx * (-front.y) + dz * front.x)
		if absf(pp.y - esterno_y) < 1.8 and lateral < 1.45 and signed > -0.65 and signed < 0.35:
			_entra()
		return
	if _modo == "terrazza":
		var tl := _terrazza.to_local(pp)
		if tl.y < -3.0 or Vector2(tl.x, tl.z).length() > 16.5:
			_modo = "fuori"
			_dentro = false
			_zona = ""
			_cooldown = 0.6
			_player.call("imposta_prima_persona", false)
			return
		if _cooldown <= 0.0 and tl.z < -(TERR_PARA_R - 0.70) and absf(tl.x) < 0.62 and tl.y > -0.6 and tl.y < 2.0:
			_scendi_terrazza()
		return
	if _modo != "interno" or _zona == "":
		return
	var d: Dictionary = _zones[_zona]
	var zr := d["node"] as Node3D
	var lp := zr.to_local(pp)
	if lp.y < -2.5 or Vector2(lp.x, lp.z).length() > 15.5:
		_modo = "fuori"
		_dentro = false
		_zona = ""
		_cooldown = 0.6
		_player.call("imposta_prima_persona", false)
		return
	if _cooldown > 0.0:
		return
	var kind_z := String(d["kind"])
	if kind_z == "camera":
		# piano terra del Nuraghe Quadrilobato: due porte dei corridoi sulla parete
		if tipo == "santuantine" and _zona == "camera1" and lp.y < 2.25 and lp.y > -0.3:
			var rr := Vector2(lp.x, lp.z).length()
			if rr > R_FLOOR - 1.15:
				var ang_p := atan2(lp.x, lp.z)
				if absf(ang_p - ANG_CORRIDOIO) < 0.16:
					_entra_corridoio_da_camera1("corridoio1")
					return
				if absf(ang_p + ANG_CORRIDOIO) < 0.16:
					_entra_corridoio_da_camera1("corridoio2")
					return
		if lp.z > 2.18 and absf(lp.x) < 0.68 and lp.y < 2.3:
			_attraversa_camera(_zona, false)
		elif lp.y > STAIR_H - 0.45 and lp.z < -(STAIR_S_BACK - 0.50) and absf(lp.x) < 0.65:
			_attraversa_camera(_zona, true)
	elif kind_z == "cortile":
		# dai due portali del cortile si rientra nei corridoi
		var rc := Vector2(lp.x, lp.z).length()
		if rc > COR_R - 0.55 and lp.y < COR_DOOR_H:
			if lp.z > 0.0 and absf(lp.x) < COR_DOOR_HALF_LAT:
				_entra_nel_corridoio("corridoio1")
			elif lp.z < 0.0 and absf(lp.x) < COR_DOOR_HALF_LAT:
				_entra_nel_corridoio("corridoio2")
	else:
		if lp.z > COR_TRIG and absf(lp.x) < 0.72:
			_attraversa_corridoio(_zona, true)
		elif lp.z < -COR_TRIG and absf(lp.x) < 0.72:
			_attraversa_corridoio(_zona, false)
