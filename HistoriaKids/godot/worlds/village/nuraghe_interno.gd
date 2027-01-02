extends Node3D

## Nuraghe monotorre visitabile (ricostruzione dalle immagini Desktop/nuraghe):
## - camera circolare a tholos con grandi conci arrotondati e pavimento a lastre;
## - porta bassa con architrave monolitico e finestrino soprastante;
## - due nicchie laterali con panca in pietra;
## - scala in pietra (senza corridoi) che sale dalla camera alla terrazza sommitale;
## - terrazza lastricata con parapetto, merli, portale della scala e panorama.
## Si entra dalla porta della torre; dalla camera si sale la scala fino in cima;
## dalla terrazza si scende per la scala e si esce dalla porta.

const MODELLO := preload("res://assets/models/nuraghe_visitabile/NuragheInterno_v01.glb")
const MODELLO_TERRAZZA := preload("res://assets/models/nuraghe_visitabile/NuragheTerrazza_v01.glb")
const TEX_ROCCIA := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const TEX_ROCCIA_NOR := preload("res://assets/textures/spiaggia/roccia_rosata_normal.jpg")
const TEX_ROCCIA_ROUGH := preload("res://assets/textures/spiaggia/roccia_rosata_rough.jpg")

# camera
const R_FLOOR := 2.85
const R_DOOR := 2.795
const Z_FONDO_PORTA := 3.86
const Z_FINESTRA_CIELO := 3.34
const NICHE_PHI := 1.012291  # 58 gradi
const Y_INTERNO := -30.0

# scala (stesse quote del modello Blender)
const STAIR_S0 := 3.25
const STAIR_RISE := 0.19
const STAIR_TREAD := 0.30
const STAIR_N := 25
const STAIR_H := 4.75
const STAIR_S_END := 10.75
const STAIR_S_BACK := 11.90
const STAIR_WALL_TOP := 6.90
const STAIR_SLIT_Y0 := 4.40
const STAIR_SLIT_Y1 := 4.62
const STAIR_SLIT_Z0 := 1.65
const STAIR_SLIT_Z1 := 2.25
const SUOLO_CAMERA := 0.055

# terrazza e quota sommitale della torre (modello esterno scalato 1,30)
const TERR_R := 3.95
const TERR_PARA_R := 3.72
const TERR_SUOLO := 0.055

# configurazione sommità (impostata da village_demo per ogni torre)
var sommita_altezza := 10.085 * 1.3   # quota della terrazza rispetto alla base torre
var terrazza_scala := Vector3.ONE
var terrazza_offset := Vector2.ZERO  # spostamento orizzontale (x, z) della sommità
var _terrazza_y := 0.0

# configurazione esterna (posizione mondiale della soglia della porta)
var esterno_x := 0.0
var esterno_z := 0.0
var esterno_y := 0.0
var esterno_fx := 0.0
var esterno_fz := 1.0

var _player: CharacterBody3D = null
var _modo := "fuori"
var _dentro := false
var _cooldown := 0.0
var _fisica: StaticBody3D = null
var _fisica_terrazza: StaticBody3D = null
var _modello: Node3D = null
var _terrazza: Node3D = null
var _ciclo: Node = null
var _notte := 0.0
var _notte_vis := -1.0

var _luce_finestra: SpotLight3D = null
var _luce_porta: SpotLight3D = null
var _luce_riempimento: OmniLight3D = null
var _luce_scala: SpotLight3D = null
var _luce_scala_bassa: OmniLight3D = null
var _materiali_int: Dictionary = {}
var _materiali_terr: Dictionary = {}
var _tinte_base: Dictionary = {}
var _tinte_base_terr: Dictionary = {}
var _mat_finestra: StandardMaterial3D = null
var _mat_fondo: StandardMaterial3D = null
var _mat_cielo_scala: StandardMaterial3D = null
var _mat_feritoia: StandardMaterial3D = null
var _mat_fondo_scala: StandardMaterial3D = null
var _mat_fondo_terrazza: StandardMaterial3D = null
var _portali: Array = []
var _tex_finestra_giorno: ImageTexture = null
var _tex_finestra_notte: ImageTexture = null
var _tex_fondo_giorno: ImageTexture = null
var _tex_fondo_notte: ImageTexture = null
var _tex_cielo_giorno: ImageTexture = null
var _tex_cielo_notte: ImageTexture = null
var _tex_panorama_giorno: ImageTexture = null
var _tex_panorama_notte: ImageTexture = null


func _ready() -> void:
	add_to_group("limite_camera_domus")
	_crea_materiali()
	_fisica = StaticBody3D.new()
	_fisica.name = "CollisioneNuragheInterno"
	_fisica.collision_layer = 1
	_fisica.collision_mask = 0
	add_child(_fisica)
	_istanzia_modelli()
	_costruisci_collisione()
	_costruisci_collisione_terrazza()
	_costruisci_vedute()
	_costruisci_luci()
	# il nuraghe monotorre principale ha nella camera la tavola e la pagnotta
	if get_parent() != null and get_parent().name == "Nuraghe":
		_aggiungi_oggetti_camera()
	# 3 pintadere nella stanza + 3 lungo la scala del nuraghe.
	var pin_camera: Array = [
		Vector3(-1.55, 0.58, 0.35),
		Vector3(1.45, 0.58, -0.20),
		Vector3(0.0, 0.58, 1.55),
	]
	pin_camera.append_array(_pintadere_scala())
	PintadereMondo.popola_interno(self, pin_camera)
	if _terrazza != null:
		# 3 pintadere in cima, sulla terrazza.
		PintadereMondo.popola_interno(_terrazza, [
			Vector3(1.4, TERR_SUOLO + 0.58, -1.2),
			Vector3(-1.6, TERR_SUOLO + 0.58, 1.2),
			Vector3(1.3, TERR_SUOLO + 0.58, 1.8),
		])


func _pintadere_scala() -> Array:
	var out: Array = []
	var run := STAIR_S_END - STAIR_S0
	for sv in [2.2, 4.2, 6.2]:
		var s := float(sv)
		var y := SUOLO_CAMERA + (STAIR_H - SUOLO_CAMERA) * (s / run) + 0.55
		out.append(Vector3(0.0, y, -(STAIR_S0 + s)))
	return out


func _aggiungi_oggetti_camera() -> void:
	# oggetti raccoglibili nella camera a tholos del nuraghe monotorre
	var tavola := ToolComponent.new()
	tavola.name = "OggettoNuraghe_tavola"
	tavola.tool_id = "tavola"
	tavola.display_name = "Tavola"
	tavola.position = Vector3(-1.35, 0.16, 0.55)
	tavola.visual_rotation_deg = Vector3(0.0, 65.0, 84.0)
	tavola.visual_scale = 0.62
	tavola.area_height = 0.25
	add_child(tavola)
	var pagnotta := ToolComponent.new()
	pagnotta.name = "OggettoNuraghe_pagnotta"
	pagnotta.tool_id = "pagnotta"
	pagnotta.display_name = "Pagnotta"
	pagnotta.position = Vector3(1.15, 0.07, 0.95)
	pagnotta.visual_rotation_deg = Vector3(0.0, 20.0, 0.0)
	pagnotta.visual_scale = 1.0
	pagnotta.area_height = 0.2
	add_child(pagnotta)


# ---------------------------------------------------------------- materiali
func _crea_set_materiali() -> Dictionary:
	var res := {}
	var tints := {
		"PietraA": Color(0.86, 0.80, 0.71),
		"PietraB": Color(0.84, 0.75, 0.63),
		"PietraC": Color(0.74, 0.68, 0.59),
		"PietraD": Color(0.62, 0.56, 0.49),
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
	_materiali_terr = _crea_set_materiali()
	for nome in ["PietraA", "PietraB", "PietraC", "PietraD", "Terra"]:
		var mi := _materiali_int[nome] as StandardMaterial3D
		var mt := _materiali_terr[nome] as StandardMaterial3D
		_tinte_base[nome] = mi.albedo_color
		_tinte_base_terr[nome] = mt.albedo_color


func _applica_materiali(radice: Node3D, materiali: Dictionary) -> void:
	for n in radice.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var orig := mi.mesh.surface_get_material(s)
			var nome := ""
			if orig != null:
				nome = orig.resource_name
			if materiali.has(nome):
				mi.set_surface_override_material(s, materiali[nome] as Material)


func _istanzia_modelli() -> void:
	_modello = MODELLO.instantiate() as Node3D
	_modello.name = "Modello"
	add_child(_modello)
	_applica_materiali(_modello, _materiali_int)
	_terrazza = MODELLO_TERRAZZA.instantiate() as Node3D
	_terrazza.name = "Terrazza"
	_terrazza_y = 30.0 + sommita_altezza - TERR_SUOLO * terrazza_scala.y
	_terrazza.position = Vector3(terrazza_offset.x, _terrazza_y, terrazza_offset.y)
	_terrazza.scale = terrazza_scala
	add_child(_terrazza)
	_applica_materiali(_terrazza, _materiali_terr)
	# fondo scuro della scala della terrazza (non si vede il vuoto oltre i gradini)
	var fondo := StandardMaterial3D.new()
	fondo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fondo.albedo_color = Color(0.03, 0.024, 0.020, 1.0)
	fondo.cull_mode = BaseMaterial3D.CULL_DISABLED
	fondo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_fondo_terrazza = fondo
	var q := QuadMesh.new()
	q.size = Vector2(1.8, 2.4)
	var mq := MeshInstance3D.new()
	mq.name = "FondoPortaTerrazza"
	mq.mesh = q
	mq.material_override = fondo
	mq.position = Vector3(0.0, 0.55, -4.55)
	mq.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_terrazza.add_child(mq)
	_portali.append({"mat": fondo, "nodo": mq, "d0": 1.4, "d1": 3.2})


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
				var c2 := Color(0.012, 0.022, 0.062).lerp(Color(0.045, 0.075, 0.170), clampf(fy, 0.0, 1.0))
				img.set_pixel(x, y, c2)
	if giorno:
		for x in range(size):
			var fx2 := float(x) / float(size)
			var alt := 0.055 + 0.045 * sin(fx2 * 19.0) + 0.025 * sin(fx2 * 41.0 + 0.7)
			for y in range(int((1.0 - alt) * float(size)), size):
				img.set_pixel(x, y, Color(0.25, 0.36, 0.17).lerp(Color(0.42, 0.52, 0.26), float(y) / float(size)))
	else:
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
				if d < float(mr) * 2.6:
					var a := clampf(1.0 - (d - float(mr)) / (float(mr) * 1.6), 0.0, 1.0)
					img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color(0.55, 0.68, 0.96), 0.35 * a * a))
				if d <= float(mr):
					img.set_pixel(x, y, Color(0.93, 0.94, 0.97))
	return ImageTexture.create_from_image(img)


func _crea_tex_fondo(giorno: bool) -> ImageTexture:
	# Veduta esterna attraverso la porta: cielo, muro di pietre al sole e terra.
	var size := 192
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
					var nuvola := 0.5 + 0.5 * sin(fx * 15.0 + fy * 9.0) * sin(fx * 8.0 - fy * 12.0 + 0.8)
					c = c.lerp(Color(1.0, 1.0, 0.98), 0.30 * smoothstep(0.55, 0.95, nuvola))
				else:
					c = Color(0.010, 0.018, 0.050).lerp(Color(0.035, 0.060, 0.140), clampf(fy / 0.34, 0.0, 1.0))
					if rng.randf() < 0.018:
						var br := rng.randf_range(0.6, 1.0)
						c = Color(br, br, minf(1.0, br * 1.04))
			elif fy < 0.90:
				# muro di conci al sole, corsi sottili e poco contrastati
				var rh := 0.055
				var row := int(floor((fy - 0.34) / rh))
				var col_f := (fx * 7.0) + (0.5 if row % 2 == 0 else 0.0)
				var col := int(floor(col_f))
				var in_row := ((fy - 0.34) / rh) - float(row)
				var in_col := col_f - float(col)
				var giunto := in_row < 0.055 or in_row > 0.945 or in_col < 0.022 or in_col > 0.978
				var h := fposmod(float(row * 37 + col * 17) * 0.6180339, 1.0)
				if giorno:
					if giunto:
						c = Color(0.82, 0.74, 0.61)
					else:
						c = Color(0.90, 0.82, 0.68).lerp(Color(0.99, 0.93, 0.81), h)
						c = c.lerp(Color(1.0, 0.97, 0.89), clampf(0.38 - fy, 0.0, 0.38) * 0.9)
				else:
					if giunto:
						c = Color(0.035, 0.042, 0.062)
					else:
						c = Color(0.10, 0.12, 0.17).lerp(Color(0.19, 0.22, 0.30), h)
			else:
				if giorno:
					c = Color(0.66, 0.55, 0.38).lerp(Color(0.80, 0.69, 0.50), fposmod(fx * 9.0 + fy * 5.0, 1.0))
				else:
					c = Color(0.020, 0.022, 0.030)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _crea_tex_cielo(giorno: bool) -> ImageTexture:
	# Cielo aperto sopra la scala (di giorno azzurro con nuvole, di notte stellato).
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
	var rng := RandomNumberGenerator.new()
	rng.seed = 9931
	if not giorno:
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
				var d := Vector2(float(x - mx), float(y - my)).length()
				if d <= float(mr):
					img.set_pixel(x, y, Color(0.93, 0.94, 0.97))
	return ImageTexture.create_from_image(img)


func _crea_tex_panorama(giorno: bool) -> ImageTexture:
	# Panorama del paesaggio sardo visto dalla feritoia e dall'uscita della scala:
	# cielo, mare azzurro, colline verdi e macchia.
	var size := 192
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
					var n := 0.5 + 0.5 * sin(fx * 16.0 + fy * 9.0) * sin(fx * 8.0 - fy * 13.0 + 0.5)
					c = c.lerp(Color(1.0, 1.0, 0.98), 0.40 * smoothstep(0.55, 0.95, n))
				else:
					c = Color(0.010, 0.018, 0.055).lerp(Color(0.036, 0.062, 0.150), clampf(fy / 0.40, 0.0, 1.0))
					if rng.randf() < 0.02:
						var br := rng.randf_range(0.6, 1.0)
						c = Color(br, br, minf(1.0, br * 1.04))
			elif fy < 0.52:
				# mare con riflessi
				var onda := 0.5 + 0.5 * sin(fx * 37.0 + fy * 80.0)
				if giorno:
					c = Color(0.12, 0.42, 0.68).lerp(Color(0.35, 0.66, 0.86), onda * 0.55)
				else:
					c = Color(0.020, 0.045, 0.085).lerp(Color(0.06, 0.10, 0.16), onda * 0.5)
			else:
				# colline e macchia mediterranea
				var h := fposmod(fx * 9.0 + 0.4 * sin(fx * 23.0 + fy * 7.0), 1.0)
				var h2 := fposmod(fy * 17.0 + fx * 5.0, 1.0)
				if giorno:
					if fy < 0.60:
						c = Color(0.20, 0.34, 0.16).lerp(Color(0.34, 0.46, 0.22), h * 0.7)
					else:
						c = Color(0.34, 0.44, 0.20).lerp(Color(0.60, 0.52, 0.34), clampf((fy - 0.60) * 1.6, 0.0, 1.0) * h2)
				else:
					c = Color(0.030, 0.040, 0.028).lerp(Color(0.070, 0.068, 0.050), h)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------- collisioni interne
func _col_box(pos: Vector3, size: Vector3, yaw: float = 0.0, corpo: StaticBody3D = null) -> void:
	var forma := BoxShape3D.new()
	forma.size = size
	var cs := CollisionShape3D.new()
	cs.shape = forma
	cs.position = pos
	cs.rotation.y = yaw
	if corpo == null:
		_fisica.add_child(cs)
	else:
		corpo.add_child(cs)


func _col_box_ruotata(pos: Vector3, size: Vector3, rot_x: float, corpo: StaticBody3D = null) -> void:
	var forma := BoxShape3D.new()
	forma.size = size
	var cs := CollisionShape3D.new()
	cs.shape = forma
	cs.position = pos
	cs.rotation.x = rot_x
	if corpo == null:
		_fisica.add_child(cs)
	else:
		corpo.add_child(cs)


func _costruisci_collisione() -> void:
	# pavimento solido della camera (lastre) + soglia del tunnel e imbocco scala
	_col_box(Vector3(0.0, SUOLO_CAMERA - 0.10, 0.45), Vector3(6.6, 0.20, 7.6))
	# anello delle pareti della camera con varco porta (davanti) e varco scala (dietro)
	var r_col := 3.06
	var ang_gap := 0.185
	var ang_stair := 0.185
	_costruisci_arco_pareti(r_col, ang_gap, PI - ang_stair, 13)
	_costruisci_arco_pareti(r_col, PI + ang_stair, TAU - ang_gap, 13)
	# spalle del tunnel della porta
	for side in [-1.0, 1.0]:
		_col_box(Vector3(side * 0.63, 1.0, 3.30), Vector3(0.16, 2.0, 1.20))
	_col_box(Vector3(0.0, 1.95, 3.30), Vector3(1.40, 0.20, 1.20))
	# panche e nicchie
	for pn in [NICHE_PHI, -NICHE_PHI]:
		var er := Vector3(sin(pn), 0.0, cos(pn))
		_col_box(er * (R_FLOOR - 0.55) + Vector3(0.0, 0.30, 0.0), Vector3(1.90, 0.60, 0.48), pn)
		_col_box(er * (R_FLOOR + 0.20) + Vector3(0.0, 1.20, 0.0), Vector3(1.90, 1.30, 0.45), pn)
	# vano scala dietro la camera: pareti laterali, testata, fondo e blocco di fondo
	var z0 := -2.45
	var z1 := -(STAIR_S_BACK + 0.45)
	var len_z := z0 - z1
	var zc := (z0 + z1) * 0.5
	for side in [-1.0, 1.0]:
		_col_box(Vector3(side * 0.70, STAIR_WALL_TOP * 0.5, zc), Vector3(0.22, STAIR_WALL_TOP, len_z))
		# stipiti del passaggio nello spessore della parete della camera
		_col_box(Vector3(side * 0.62, 1.01, -3.05), Vector3(0.16, 2.02, 0.95))
	_col_box(Vector3(0.0, 2.42, -3.05), Vector3(1.50, 0.80, 0.95))
	_col_box(Vector3(0.0, 1.3, z1 - 0.08), Vector3(1.6, 2.8, 0.18))
	# rampa liscia di collisione (dal suolo della camera al pianerottolo)
	var run := STAIR_S_END - STAIR_S0
	var dy := STAIR_H - SUOLO_CAMERA
	var lung := sqrt(run * run + dy * dy)
	var ang := atan2(dy, run)
	var ny := cos(ang)
	var nz := sin(ang)
	var pm := Vector3(0.0, (SUOLO_CAMERA + STAIR_H) * 0.5, -(STAIR_S0 + STAIR_S_END) * 0.5)
	_col_box_ruotata(pm - Vector3(0.0, 0.10 * ny, 0.10 * nz), Vector3(1.24, 0.20, lung + 0.10), ang)
	# pianerottolo in cima alla scala
	_col_box(Vector3(0.0, STAIR_H - 0.10, -(STAIR_S_END + STAIR_S_BACK) * 0.5 - 0.02),
		Vector3(1.30, 0.20, STAIR_S_BACK - STAIR_S_END + 0.24))


func _costruisci_arco_pareti(r_col: float, a_start: float, a_end: float, n_seg: int) -> void:
	var span := a_end - a_start
	for i in range(n_seg):
		var a0 := a_start + span * float(i) / float(n_seg)
		var a1 := a_start + span * float(i + 1) / float(n_seg)
		var am := (a0 + a1) * 0.5
		var chord := 2.0 * r_col * sin((a1 - a0) * 0.5) * 1.12
		_col_box(Vector3(sin(am) * r_col, 2.4, cos(am) * r_col), Vector3(chord, 4.8, 0.55), am)


func _costruisci_collisione_terrazza() -> void:
	_fisica_terrazza = StaticBody3D.new()
	_fisica_terrazza.name = "CollisioneTerrazza"
	_fisica_terrazza.position = Vector3(terrazza_offset.x, _terrazza_y, terrazza_offset.y)
	_fisica_terrazza.scale = terrazza_scala
	_fisica_terrazza.collision_layer = 1
	_fisica_terrazza.collision_mask = 0
	add_child(_fisica_terrazza)
	# disco del pavimento
	var forma := CylinderShape3D.new()
	forma.radius = 4.02
	forma.height = 0.30
	var cs := CollisionShape3D.new()
	cs.shape = forma
	cs.position = Vector3(0.0, TERR_SUOLO - 0.15, 0.0)
	_fisica_terrazza.add_child(cs)
	# parapetto ad anello interrotto sul fondo (portale della scala)
	var gap_half := asin(1.25 / TERR_PARA_R)
	var a0 := PI + gap_half
	var a1 := TAU + PI - gap_half
	var n_seg := 26
	var span := a1 - a0
	for i in range(n_seg):
		var b0 := a0 + span * float(i) / float(n_seg)
		var b1 := a0 + span * float(i + 1) / float(n_seg)
		var am := (b0 + b1) * 0.5
		var chord := 2.0 * TERR_PARA_R * sin((b1 - b0) * 0.5) * 1.12
		_col_box(Vector3(sin(am) * TERR_PARA_R, 0.62, cos(am) * TERR_PARA_R),
			Vector3(chord, 1.24, 0.46), am, _fisica_terrazza)
	# stipiti del portale e blocco di fondo del vano scala
	for side in [-1.0, 1.0]:
		_col_box(Vector3(side * 0.90, 0.95, -TERR_PARA_R), Vector3(0.64, 1.90, 0.90), 0.0, _fisica_terrazza)
	_col_box(Vector3(0.0, 2.05, -TERR_PARA_R), Vector3(2.62, 0.46, 0.98), 0.0, _fisica_terrazza)
	_col_box(Vector3(0.0, 1.0, -TERR_PARA_R - 0.62), Vector3(1.8, 2.0, 0.20), 0.0, _fisica_terrazza)


# ---------------------------------------------------------------- vedute (quad non illuminati)
func _nuovo_quad(nome: String, size: Vector2, pos: Vector3, rot_deg: Vector3,
		materiale: StandardMaterial3D, genitore: Node3D = null) -> MeshInstance3D:
	var qm := QuadMesh.new()
	qm.size = size
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.mesh = qm
	mi.material_override = materiale
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if genitore == null:
		add_child(mi)
	else:
		genitore.add_child(mi)
	return mi


func _nuovo_mat_unshaded(tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = tex
	m.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _aggiorna_portali_trasparenza() -> void:
	# I pannelli delle uscite (porta, cima scala, cielo scala, terrazza)
	# diventano trasparenti quando il giocatore si avvicina, cosi' l'uscita
	# non appare piu' come un pannello opaco.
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


func _costruisci_vedute() -> void:
	_tex_finestra_giorno = _crea_tex_finestra(true)
	_tex_finestra_notte = _crea_tex_finestra(false)
	_tex_fondo_giorno = _crea_tex_fondo(true)
	_tex_fondo_notte = _crea_tex_fondo(false)
	_tex_cielo_giorno = _crea_tex_cielo(true)
	_tex_cielo_notte = _crea_tex_cielo(false)
	_tex_panorama_giorno = _crea_tex_panorama(true)
	_tex_panorama_notte = _crea_tex_panorama(false)
	_mat_finestra = _nuovo_mat_unshaded(_tex_finestra_giorno)
	_nuovo_quad("FinestraCielo", Vector2(0.92, 0.92), Vector3(0.0, 2.92, Z_FINESTRA_CIELO),
		Vector3(0.0, 180.0, 0.0), _mat_finestra)
	_mat_fondo = _nuovo_mat_unshaded(_tex_fondo_giorno)
	var q_fp := _nuovo_quad("FondoPorta", Vector2(3.4, 3.4), Vector3(0.0, 1.55, Z_FONDO_PORTA),
		Vector3(0.0, 180.0, 0.0), _mat_fondo)
	_portali.append({"mat": _mat_fondo, "nodo": q_fp, "d0": 1.7, "d1": 3.8})
	# cielo aperto sopra la scala
	_mat_cielo_scala = _nuovo_mat_unshaded(_tex_cielo_giorno)
	var z_scala_centro := -((2.55 + STAIR_S_BACK) * 0.5 + 0.1)
	var q_ts := _nuovo_quad("TettoScala", Vector2(1.9, STAIR_S_BACK - 2.4 + 0.9),
		Vector3(0.0, STAIR_WALL_TOP + 0.02, z_scala_centro), Vector3(90.0, 0.0, 0.0), _mat_cielo_scala)
	_portali.append({"mat": _mat_cielo_scala, "nodo": q_ts, "d0": 3.0, "d1": 6.2})
	# feritoia-panorama sulla parete sinistra della scala
	_mat_feritoia = _nuovo_mat_unshaded(_tex_panorama_giorno)
	_nuovo_quad("FeritoiaScala", Vector2(0.26, 0.66),
		Vector3(-0.545, (STAIR_SLIT_Z0 + STAIR_SLIT_Z1) * 0.5, -(STAIR_SLIT_Y0 + STAIR_SLIT_Y1) * 0.5),
		Vector3(0.0, 90.0, 0.0), _mat_feritoia)
	# uscita luminosa in cima alla scala (verso la terrazza)
	_mat_fondo_scala = _nuovo_mat_unshaded(_tex_panorama_giorno)
	var q_fs := _nuovo_quad("FondoScala", Vector2(1.70, 2.35),
		Vector3(0.0, STAIR_H + 0.98, -(STAIR_S_BACK + 0.62)),
		Vector3(0.0, 180.0, 0.0), _mat_fondo_scala)
	_portali.append({"mat": _mat_fondo_scala, "nodo": q_fs, "d0": 1.7, "d1": 3.8})
	# cielo visibile dal finestrino laterale della terrazza? nessun quad extra


# ---------------------------------------------------------------- luci
func _crea_spot(nome: String, pos_loc: Vector3, target_loc: Vector3, colore: Color,
		energia: float, raggio: float, angolo: float) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.name = nome
	l.light_color = colore
	l.light_energy = energia
	l.spot_range = raggio
	l.spot_angle = angolo
	l.spot_angle_attenuation = 1.15
	l.spot_attenuation = 1.0
	l.shadow_enabled = false
	add_child(l)
	l.global_position = to_global(pos_loc)
	var tw := to_global(target_loc)
	if l.global_position.distance_to(tw) > 0.01:
		l.look_at(tw, Vector3.UP)
	return l


func _costruisci_luci() -> void:
	_luce_finestra = _crea_spot("LuceFinestra", Vector3(0.0, 3.10, 2.92),
		Vector3(0.0, 0.55, -0.55), Color(1.0, 0.93, 0.82), 2.9, 11.0, 48.0)
	_luce_porta = _crea_spot("LucePorta", Vector3(0.0, 1.35, 3.05),
		Vector3(0.0, 1.00, -1.20), Color(1.0, 0.92, 0.78), 1.4, 9.0, 62.0)
	_luce_riempimento = OmniLight3D.new()
	_luce_riempimento.name = "LuceRiempimento"
	_luce_riempimento.position = Vector3(0.0, 3.0, -0.2)
	_luce_riempimento.light_color = Color(1.0, 0.87, 0.70)
	_luce_riempimento.light_energy = 0.50
	_luce_riempimento.omni_range = 8.5
	_luce_riempimento.omni_attenuation = 1.1
	_luce_riempimento.shadow_enabled = false
	add_child(_luce_riempimento)
	# luce dall'alto della scala verso i gradini
	_luce_scala = _crea_spot("LuceScala", Vector3(0.0, STAIR_WALL_TOP - 0.35, -(STAIR_S_BACK - 0.55)),
		Vector3(0.0, STAIR_H * 0.45, -(STAIR_S0 + 2.0)), Color(0.92, 0.96, 1.0), 2.8, 12.0, 42.0)
	_luce_scala_bassa = OmniLight3D.new()
	_luce_scala_bassa.name = "LuceScalaBassa"
	_luce_scala_bassa.position = Vector3(0.0, STAIR_H * 0.55, -(STAIR_S0 + 2.4))
	_luce_scala_bassa.light_color = Color(1.0, 0.91, 0.78)
	_luce_scala_bassa.light_energy = 0.55
	_luce_scala_bassa.omni_range = 6.5
	_luce_scala_bassa.omni_attenuation = 1.1
	_luce_scala_bassa.shadow_enabled = false
	add_child(_luce_scala_bassa)


# ---------------------------------------------------------------- ingresso / uscita / scale / terrazza
func contiene_player(pos_globale: Vector3) -> bool:
	# true solo nella camera e nel vano scala (non sulla terrazza all'aperto)
	var p := to_local(pos_globale)
	if p.y >= 10.0:
		return false
	var piano := Vector2(p.x, p.z)
	if piano.length() <= R_FLOOR + 0.25 and p.y > -0.6 and p.y < 5.6:
		return true
	if absf(p.x) <= 0.80 and p.z <= 2.2 and p.z >= -4.2 and p.y > -0.6 and p.y < 2.4:
		return true
	if absf(p.x) <= 0.80 and p.z < -2.2 and p.z >= -(STAIR_S_BACK + 0.45) and p.y > -0.6 and p.y < STAIR_WALL_TOP + 0.4:
		return true
	return false


func _orienta_player(dir: Vector3) -> void:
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
	_orienta_player(direzione)


func _entra() -> void:
	_cooldown = 0.9
	_modo = "camera"
	_dentro = true
	_teletrasporta(to_global(Vector3(0.0, SUOLO_CAMERA + 0.06, 1.60)),
		global_transform.basis * Vector3(0.0, 0.0, -1.0))
	_player.call("imposta_strisciamento", false)
	_player.call("imposta_prima_persona", true)
	if Ui != null:
		Ui.show_toast("Entri nel Nuraghe Monotorre")


func _esci() -> void:
	_cooldown = 1.0
	_modo = "fuori"
	_dentro = false
	var front := Vector3(esterno_fx, 0.0, esterno_fz).normalized()
	var fuori := Vector3(esterno_x, esterno_y, esterno_z) + front * 1.35
	fuori.y = esterno_y + 0.06
	_teletrasporta(fuori, front)
	_player.call("imposta_prima_persona", false)
	_player.call("imposta_strisciamento", false)
	if Ui != null:
		Ui.show_toast("Esci dal nuraghe")


func _sali_in_terrazza() -> void:
	_cooldown = 1.0
	_modo = "terrazza"
	_dentro = true
	var pos_t := _terrazza.to_global(Vector3(0.0, TERR_SUOLO + 0.07, -2.62))
	var avanti := _terrazza.global_transform.basis * Vector3(0.0, 0.0, 1.0)
	_teletrasporta(pos_t, avanti)
	_player.call("imposta_prima_persona", true)
	if Ui != null:
		Ui.show_toast("Sei sulla sommita' del nuraghe: ammira il panorama")


func _scendi_in_camera() -> void:
	_cooldown = 1.0
	_modo = "camera"
	_dentro = true
	var pos_l := to_global(Vector3(0.0, STAIR_H + 0.08, -(STAIR_S_BACK - 0.72)))
	var avanti := global_transform.basis * Vector3(0.0, 0.0, 1.0)
	_teletrasporta(pos_l, avanti)
	_player.call("imposta_prima_persona", true)
	if Ui != null:
		Ui.show_toast("Scendi la scala del nuraghe")


func _aggiorna_ciclo() -> void:
	if _ciclo == null or not is_instance_valid(_ciclo):
		_ciclo = get_tree().root.find_child("CicloGiornoNotte", true, false)
	if _ciclo != null and _ciclo.has_method("grado_notte"):
		_notte = clampf(float(_ciclo.call("grado_notte")), 0.0, 1.0)
	else:
		_notte = 0.0


func _aggiorna_luci_notte(n: float) -> void:
	var k := smoothstep(0.25, 0.75, n)
	if _luce_finestra != null:
		_luce_finestra.light_energy = lerpf(2.9, 0.08, k)
		_luce_finestra.light_color = Color(1.0, 0.93, 0.82).lerp(Color(0.55, 0.68, 1.0), k)
	if _luce_porta != null:
		_luce_porta.light_energy = lerpf(1.4, 0.015, k)
		_luce_porta.light_color = Color(1.0, 0.92, 0.78).lerp(Color(0.50, 0.62, 1.0), k)
	if _luce_riempimento != null:
		_luce_riempimento.light_energy = lerpf(0.50, 0.0, k)
	if _luce_scala != null:
		_luce_scala.light_energy = lerpf(2.8, 0.07, k)
		_luce_scala.light_color = Color(0.92, 0.96, 1.0).lerp(Color(0.52, 0.64, 1.0), k)
	if _luce_scala_bassa != null:
		_luce_scala_bassa.light_energy = lerpf(0.55, 0.0, k)
	# scurisce i materiali interni di notte (l'ambiente del mondo non deve illuminare la camera)
	var fatt := lerpf(1.0, 0.26, k)
	for nome in ["PietraA", "PietraB", "PietraC", "PietraD"]:
		var mi := _materiali_int.get(nome) as StandardMaterial3D
		if mi != null:
			mi.albedo_color = (_tinte_base[nome] as Color) * fatt
	var mt := _materiali_int.get("Terra") as StandardMaterial3D
	if mt != null:
		mt.albedo_color = (_tinte_base["Terra"] as Color) * lerpf(1.0, 0.35, k)
	if _mat_finestra != null and _mat_fondo != null and _mat_cielo_scala != null \
			and _mat_feritoia != null and _mat_fondo_scala != null:
		var notte_vis := 1.0 if n > 0.5 else 0.0
		if not is_equal_approx(notte_vis, _notte_vis):
			_notte_vis = notte_vis
			var notte := n > 0.5
			_mat_finestra.albedo_texture = _tex_finestra_notte if notte else _tex_finestra_giorno
			_mat_fondo.albedo_texture = _tex_fondo_notte if notte else _tex_fondo_giorno
			_mat_cielo_scala.albedo_texture = _tex_cielo_notte if notte else _tex_cielo_giorno
			_mat_feritoia.albedo_texture = _tex_panorama_notte if notte else _tex_panorama_giorno
			_mat_fondo_scala.albedo_texture = _tex_panorama_notte if notte else _tex_panorama_giorno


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
		if absf(pp.y - esterno_y) < 1.4 and lateral < 0.60 and signed > -0.55 and signed < 0.28:
			_entra()
		return
	if _modo == "terrazza":
		var tl := _terrazza.to_local(pp)
		if tl.y < -3.0 or Vector2(tl.x, tl.z).length() > 5.8:
			_modo = "fuori"
			_dentro = false
			_cooldown = 0.6
			_player.call("imposta_prima_persona", false)
			return
		if _cooldown <= 0.0 and tl.z < -3.05 and absf(tl.x) < 0.62 and tl.y > -0.6 and tl.y < 1.9:
			_scendi_in_camera()
		return
	# _modo == "camera"
	var lp := to_local(pp)
	if lp.y < -2.5 or Vector2(lp.x, lp.z).length() > 13.0:
		_modo = "fuori"
		_dentro = false
		_cooldown = 0.6
		_player.call("imposta_prima_persona", false)
		return
	if _cooldown <= 0.0:
		# uscita dalla porta verso l'esterno
		if lp.z > 2.18 and absf(lp.x) < 0.68 and lp.y < 2.3:
			_esci()
			return
		# arrivato in cima alla scala: si passa sulla terrazza sommitale
		if lp.y > STAIR_H - 0.45 and lp.z < -(STAIR_S_BACK - 0.50) and absf(lp.x) < 0.65:
			_sali_in_terrazza()
