extends Node3D

## Montagna dell'area di Arborea: cupola di granito con forma, raggio e altezza
## propri (diversi da Torres), DUE sentieri che salgono fino alla spianata
## sommitale, 2 domus lungo ciascun sentiero (4 in totale) e un nuraghe
## monotorre sulla vetta con ingresso rivolto verso i sentieri.

const TERRENO_SHADER := preload("res://worlds/village/monte_terreno.gdshader")
const TEX_TERRA := preload("res://assets/textures/ground/dirt_path.png")
const TEX_ERBA := preload("res://assets/textures/ground/grass_ground_diff_1k.jpg")
const TEX_ROCCIA := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const DOMUS_NURAGICA := preload("res://assets/models/domus/DomusNuragica.glb")
const DOMUS_FATE := preload("res://assets/models/domus/DomusDelleFate.glb")
const DOMUS_NECROPOLI := preload("res://assets/models/domus/DomusNecropoli.glb")
const DOMUS_INTERNO := preload("res://worlds/village/domus_interno.gd")
const DOMUS_INTERNO_1 := preload("res://worlds/village/domus_interno_1.gd")
const ENV_SASSO := preload("res://assets/models/env/Sasso_v01.glb")
const ENV_BOULDER := preload("res://assets/models/env/Boulder_v01.glb")
const ENV_CESPUGLIO := preload("res://assets/models/env/Cespuglio_v01.glb")
const ENV_ARBUSTO := preload("res://assets/models/env/Arbusto_v01.glb")
const ENV_FELCE := preload("res://assets/models/env/Felce_v01.glb")
const ENV_FIORE := preload("res://assets/models/env/Fiore_v01.glb")
const ENV_PINO := preload("res://assets/models/env/Pino_v01.glb")
const ENV_QUERCIA := preload("res://assets/models/env/Quercia_v01.glb")
const ENV_ULIVO := preload("res://assets/models/env/Ulivo_v01.glb")
const NURAGHE_SCENE := preload("res://assets/models/Nuraghe_v01.glb")
const NURAGHE_INTERNO := preload("res://worlds/village/nuraghe_interno.gd")
const FALO := preload("res://worlds/village/falo_nuragico.gd")

## Area di Arborea: centro, raggio e altezza vengono impostati dalla scena
## per ciascuna delle due montagne (Ovest ed Est).
var centro := Vector2(-432.0, 270.0)
var raggio := 84.0
var altezza := 92.0
const PUNTI_SENTIERO := 120
const RAGGIO_VETTA := 11.0
const VETTA_PIANA_R := 17.0
const VETTA_PIANA_BLEND := 5.5
const NURAGHE_SCALA := 1.30
const NURAGHE_RAGGIO_COLLISIONE := 3.4
const NURAGHE_SOMMITA_MODELLO := 10.085
const NURAGHE_TAGLIO_BALAUSTRA := 10.10

## I due sentieri partono dal lato rivolto verso il centro di Arborea e salgono
## in direzioni opposte fino alla spianata della vetta, dove si ricongiungono
## davanti al nuraghe. Questi valori di default sono quelli della montagna Ovest;
## la scena li imposta per Ovest ed Est.
var sentieri_def: Array = [
	{"id": "est_sud", "nome": "Sentiero Sud-Est", "ang_start": 1.25, "giri": -1.0},
	{"id": "est_nord", "nome": "Sentiero Nord-Est", "ang_start": 1.75, "giri": 1.0},
]

## 4 domus: 2 sul primo sentiero e 2 sul secondo (default montagna Ovest).
var domus_defs: Array = [
	{"sentiero": 0, "t": 0.23, "tipo": "inizio", "nome": "DomusArboreaOvest1", "modello": DOMUS_NURAGICA,
		"dim": Vector3(8.086, 4.2, 1.966), "zona": 5.3, "tappo": true, "masso_retro": true},
	{"sentiero": 0, "t": 0.54, "tipo": "fate", "nome": "DomusArboreaOvest2", "modello": DOMUS_FATE,
		"dim": Vector3(8.577, 2.5, 3.825), "zona": 5.8, "tappo": false, "masso_retro": false},
	{"sentiero": 1, "t": 0.27, "tipo": "necropoli", "nome": "DomusArboreaOvest3", "modello": DOMUS_NECROPOLI,
		"dim": Vector3(8.327, 3.0, 8.563), "zona": 6.6, "tappo": false, "masso_retro": false},
	{"sentiero": 1, "t": 0.58, "tipo": "nuragica", "nome": "DomusArboreaOvest4", "modello": DOMUS_NURAGICA,
		"dim": Vector3(8.086, 4.2, 1.966), "zona": 5.8, "tappo": true, "masso_retro": true},
]

const _TERRENO_NS := 240
const _TERRENO_NR := 92


var sentieri_xz: Array = []
var trailheads: Array = []
var domus_specs: Array = []
## Posizioni delle 2 fonti d'acqua a metà dei sentieri: {x,y,z,nome,sentiero}.
var fonti_sentieri: Array = []
var nuraghe_vetta_pos: Vector3 = Vector3.ZERO
## Valori esposti anche come proprieta' (letti dai test e dalla mappa).
var centro_mappa: Vector2 = Vector2.ZERO
var raggio_mappa: float = 0.0
var altezza_mappa: float = 0.0

var _rng := RandomNumberGenerator.new()
var seme := 77123
var forma_pendio := 1.22
var rumore_amp := 3.8
var cresta_amp := 0.08
var nome_nuraghe := "NuragheArborea"
var yaw_nuraghe := 0.0
var _sentieri: Array = []
const SENT_GRID_CELL := 8.0
const SENT_GRID_RAGGIO := 14.0
var _sent_grid: Dictionary = {}
var _sent_seg: Array = []
var _mat_terreno: ShaderMaterial
var _mat_roccia: ShaderMaterial
var _mat_sentiero: StandardMaterial3D
var _mat_tappo: StandardMaterial3D
var _fisica: StaticBody3D
var _piazzole: Array = []
var _domus_zone: Array = []
var _rocce_pos: Array = []
var _griglia_y: Array = []


func _ready() -> void:
	_rng.seed = seme
	centro_mappa = centro
	raggio_mappa = raggio
	altezza_mappa = altezza
	nuraghe_vetta_pos = Vector3(centro.x, altezza, centro.y)
	_mat_terreno = ShaderMaterial.new()
	_mat_terreno.shader = TERRENO_SHADER
	_mat_terreno.set_shader_parameter("tex_erba", TEX_ERBA)
	_mat_terreno.set_shader_parameter("tex_roccia", TEX_ROCCIA)
	_mat_roccia = ShaderMaterial.new()
	_mat_roccia.shader = TERRENO_SHADER
	_mat_roccia.set_shader_parameter("tex_erba", TEX_ERBA)
	_mat_roccia.set_shader_parameter("tex_roccia", TEX_ROCCIA)
	_mat_roccia.set_shader_parameter("forza_roccia", 1.0)
	_mat_sentiero = StandardMaterial3D.new()
	_mat_sentiero.albedo_texture = TEX_TERRA
	_mat_sentiero.albedo_color = Color(0.68, 0.58, 0.45)
	_mat_sentiero.roughness = 1.0
	_mat_sentiero.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_sentiero.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mat_tappo = StandardMaterial3D.new()
	_mat_tappo.albedo_texture = TEX_ROCCIA
	_mat_tappo.albedo_color = Color(0.17, 0.13, 0.10)
	_mat_tappo.roughness = 1.0
	_mat_tappo.metallic = 0.0
	_mat_tappo.metallic_specular = 0.1
	_fisica = StaticBody3D.new()
	_fisica.name = "CollisioneMonte"
	_fisica.collision_layer = 1
	_fisica.collision_mask = 0
	add_child(_fisica)
	_costruisci_sentieri_dati()
	_costruisci_piazzole_domus()
	_costruisci_piazzole_fonti_sentieri()
	_costruisci_terreno()
	_costruisci_sentieri_visivi()
	_costruisci_domus()
	_costruisci_nuraghe_vetta()
	_costruisci_fuochi()
	_costruisci_cartelli()
	_costruisci_rocce()
	_costruisci_vegetazione()


# ---------------------------------------------------------------- dati sentieri
func _cupola(u: float) -> float:
	return pow(maxf(cos(clampf(u, 0.0, 1.0) * PI * 0.5), 0.0001), forma_pendio)


func _h_sentiero(_t: float, r: float) -> float:
	# Il sentiero segue la quota naturale della cupola lungo il raggio, cosi'
	# scavalcando il pendio senza trincee profonde (le domus restano terrazzate).
	var u_edge := 0.985
	var u_top := RAGGIO_VETTA / raggio
	var b_edge := _cupola(u_edge)
	var b_top := _cupola(u_top)
	var b := _cupola(r / raggio)
	var f := clampf((b - b_edge) / maxf(b_top - b_edge, 0.0001), 0.0, 1.0)
	return altezza * f


func _costruisci_sentieri_dati() -> void:
	_sentieri = []
	sentieri_xz = []
	trailheads = []
	for def_v in sentieri_def:
		var def: Dictionary = def_v
		var ang0: float = float(def["ang_start"])
		var giri: float = float(def["giri"])
		var pts: Array = []
		var xz: Array = []
		for i in range(PUNTI_SENTIERO + 1):
			var t := float(i) / float(PUNTI_SENTIERO)
			var ang := ang0 + TAU * giri * t
			var r := lerpf(raggio * 0.985, RAGGIO_VETTA, t)
			var x := centro.x + sin(ang) * r
			var z := centro.y + cos(ang) * r
			pts.append({"x": x, "z": z, "h": _h_sentiero(minf(t, 1.0), r), "t": t})
			if i < PUNTI_SENTIERO:
				xz.append(Vector2(x, z))
		_sentieri.append(pts)
		sentieri_xz.append(xz)
		var p0: Dictionary = pts[0]
		trailheads.append(Vector2(float(p0["x"]), float(p0["z"])))
	_costruisci_griglia_sentieri()


func _costruisci_griglia_sentieri() -> void:
	# Griglia spaziale dei segmenti del sentiero per _info_sentieri.
	_sent_grid = {}
	_sent_seg = []
	for s_v in _sentieri:
		var sent: Array = s_v as Array
		for i in range(sent.size() - 1):
			var a: Dictionary = sent[i] as Dictionary
			var b: Dictionary = sent[i + 1] as Dictionary
			var ax := float(a["x"])
			var az := float(a["z"])
			var bx := float(b["x"])
			var bz := float(b["z"])
			var abx := bx - ax
			var abz := bz - az
			var l2 := abx * abx + abz * abz
			var idx := _sent_seg.size()
			_sent_seg.append([ax, az, abx, abz, l2, float(a["h"]), float(b["h"])])
			var cx0 := int(floor((minf(ax, bx) - SENT_GRID_RAGGIO) / SENT_GRID_CELL))
			var cx1 := int(floor((maxf(ax, bx) + SENT_GRID_RAGGIO) / SENT_GRID_CELL))
			var cz0 := int(floor((minf(az, bz) - SENT_GRID_RAGGIO) / SENT_GRID_CELL))
			var cz1 := int(floor((maxf(az, bz) + SENT_GRID_RAGGIO) / SENT_GRID_CELL))
			for cx in range(cx0, cx1 + 1):
				for cz in range(cz0, cz1 + 1):
					var key := Vector2i(cx, cz)
					var lst = _sent_grid.get(key)
					if lst == null:
						_sent_grid[key] = [idx]
					else:
						lst.append(idx)


func _info_sentieri(x: float, z: float) -> Vector2:
	# Distanza dal sentiero piu' vicino e quota interpolata lungo il segmento
	# (x = distanza, y = altezza del sentiero): il terreno segue il sentiero
	# in modo continuo, senza gradini.
	var key := Vector2i(int(floor(x / SENT_GRID_CELL)), int(floor(z / SENT_GRID_CELL)))
	var cand = _sent_grid.get(key)
	if cand == null:
		return Vector2(999.0, 0.0)
	var migliore := 1.0e18
	var h_migliore := 0.0
	for idx_v in cand:
		var seg: Array = _sent_seg[int(idx_v)] as Array
		var ax: float = float(seg[0])
		var az: float = float(seg[1])
		var abx: float = float(seg[2])
		var abz: float = float(seg[3])
		var l2: float = float(seg[4])
		var t := 0.0
		if l2 > 1.0e-9:
			t = clampf(((x - ax) * abx + (z - az) * abz) / l2, 0.0, 1.0)
		var dx := x - (ax + abx * t)
		var dz := z - (az + abz * t)
		var d2 := dx * dx + dz * dz
		if d2 < migliore:
			migliore = d2
			h_migliore = lerpf(float(seg[5]), float(seg[6]), t)
	return Vector2(sqrt(migliore), h_migliore)


func _dist_sentieri(x: float, z: float) -> float:
	return _info_sentieri(x, z).x


func _candidato_vicino_sentieri(rng: RandomNumberGenerator, raggio_min: float, raggio_max: float) -> Vector2:
	if _sentieri.is_empty():
		return centro
	var si := rng.randi_range(0, _sentieri.size() - 1)
	var sent: Array = _sentieri[si]
	var i := rng.randi_range(1, PUNTI_SENTIERO - 1)
	var p: Dictionary = sent[i]
	var prev: Dictionary = sent[maxi(0, i - 1)]
	var nxt: Dictionary = sent[mini(PUNTI_SENTIERO, i + 1)]
	var tx: float = float(nxt["x"]) - float(prev["x"])
	var tz: float = float(nxt["z"]) - float(prev["z"])
	var l := sqrt(tx * tx + tz * tz)
	if l < 0.0001:
		return Vector2(float(p["x"]), float(p["z"]))
	tx /= l
	tz /= l
	var nx := tz
	var nz := -tx
	var lato := 1.0 if rng.randf() < 0.5 else -1.0
	var d := rng.randf_range(raggio_min, raggio_max) * lato
	return Vector2(float(p["x"]) + nx * d, float(p["z"]) + nz * d)


func _candidato_casuale(rng: RandomNumberGenerator, u_min: float, u_max: float) -> Vector2:
	var ang := rng.randf_range(0.0, TAU)
	var u := sqrt(rng.randf_range(u_min * u_min, u_max * u_max))
	return Vector2(centro.x + sin(ang) * raggio * u, centro.y + cos(ang) * raggio * u)


func _in_domus(x: float, z: float, margine: float) -> bool:
	for dz in _domus_zone:
		var dx := x - float(dz["x"])
		var dz2 := z - float(dz["z"])
		var rr := float(dz["r"]) + margine
		if dx * dx + dz2 * dz2 < rr * rr:
			return true
	return false


func _in_roccia(x: float, z: float, margine: float) -> bool:
	for rp in _rocce_pos:
		var dx := x - float(rp["x"])
		var dz := z - float(rp["z"])
		var rr := float(rp["r"]) + margine
		if dx * dx + dz * dz < rr * rr:
			return true
	return false


func _in_area_vetta(x: float, z: float, margine: float = 0.0) -> bool:
	var dx := x - centro.x
	var dz := z - centro.y
	var r := VETTA_PIANA_R + margine
	return dx * dx + dz * dz < r * r


# ---------------------------------------------------------------- piazzole e domus
func _costruisci_piazzole_domus() -> void:
	_piazzole = []
	_domus_zone = []
	domus_specs = []
	for def_v in domus_defs:
		var d: Dictionary = def_v
		var si: int = int(d["sentiero"])
		var sent: Array = _sentieri[si]
		var t: float = float(d["t"])
		var idx := clampi(int(round(t * float(PUNTI_SENTIERO))), 0, PUNTI_SENTIERO)
		var p: Dictionary = sent[idx]
		var i0 := clampi(idx - 1, 0, PUNTI_SENTIERO)
		var i1 := clampi(idx + 1, 0, PUNTI_SENTIERO)
		if i1 == i0:
			i1 = mini(PUNTI_SENTIERO, i0 + 1)
		var punto := Vector2(float(p["x"]), float(p["z"]))
		var inward := centro - punto
		if inward.length() < 0.001:
			inward = Vector2.DOWN
		inward = inward.normalized()
		var dim: Vector3 = d["dim"]
		# facciata rivolta verso il sentiero; corpo incassato nella parete
		# della montagna (lato interno/ripido), con piazzola ampia che
		# appoggia tutta la base della domus sulla roccia.
		var off: float = 4.6 + dim.z * 0.5
		var casa_c := punto + inward * off
		var front := (punto - casa_c)
		if front.length() < 0.001:
			front = -inward
		front = front.normalized()
		var yaw := atan2(front.x, front.y)
		var base_y: float = float(p["h"])
		var spec := {
			"tipo": String(d["tipo"]), "nome": String(d["nome"]), "sentiero": si,
			"x": casa_c.x, "z": casa_c.y, "y": base_y, "yaw": yaw, "front": front,
			"modello": d["modello"], "dim": dim, "tappo": bool(d["tappo"]),
			"masso_retro": bool(d.get("masso_retro", false)),
		}
		domus_specs.append(spec)
		_domus_zone.append({"x": casa_c.x, "z": casa_c.y, "r": float(d["zona"])})
		_piazzole.append({
			"x": casa_c.x, "z": casa_c.y, "fx": front.x, "fz": front.y,
			"hw": dim.x * 0.5 + 2.2,
			"ab": -(dim.z * 0.5 + 2.0),
			"af": dim.z * 0.5 + 3.8,
			"blend": 5.0, "h": base_y,
		})


func _costruisci_piazzole_fonti_sentieri() -> void:
	# Una fonte d'acqua a metà di ciascuno dei 2 sentieri, su una piccola
	# spianata a lato del percorso (fuori dalla carreggiata).
	fonti_sentieri = []
	for si in range(_sentieri.size()):
		var sent: Array = _sentieri[si]
		var idx := clampi(int(round(0.5 * float(PUNTI_SENTIERO))), 0, PUNTI_SENTIERO)
		var p: Dictionary = sent[idx]
		var punto := Vector2(float(p["x"]), float(p["z"]))
		var inward := centro - punto
		if inward.length() < 0.001:
			inward = Vector2.DOWN
		inward = inward.normalized()
		# La fonte va addossata alla parete della montagna (lato interno/ripido),
		# con la facciata rivolta verso il sentiero.
		var front := -inward
		var fpos := punto + inward * 5.4
		var base_y: float = float(p["h"])
		var nome := "Sentiero1" if si == 0 else "Sentiero2"
		fonti_sentieri.append({"x": fpos.x, "y": base_y, "z": fpos.y, "nome": nome, "sentiero": si, "fx": front.x, "fz": front.y})
		_domus_zone.append({"x": fpos.x, "z": fpos.y, "r": 3.4})
		_piazzole.append({
			"x": fpos.x, "z": fpos.y, "fx": front.x, "fz": front.y,
			"hw": 2.0, "ab": -2.0, "af": 2.0, "blend": 2.4,
			"h": base_y, "forza": true,
		})


# ---------------------------------------------------------------- altezza
func _altezza(x: float, z: float) -> float:
	var dx := x - centro.x
	var dz := z - centro.y
	var r := sqrt(dx * dx + dz * dz)
	var u := r / raggio
	if u >= 1.0:
		return -0.10
	var ang := atan2(dx, dz)
	# cupola di granito piu' imponente, con creste e irregolarita'
	var base := altezza * _cupola(u)
	var rumore := (sin(ang * 5.0 + u * 8.0) * 0.55 + sin(ang * 9.0 - u * 6.0 + 1.3) * 0.32) * rumore_amp * sin(u * PI)
	var creste := 1.0 + cresta_amp * sin(ang * 4.0 + 0.6) * sin(u * PI)
	var h := maxf(0.0, base * creste + rumore)
	# sentieri scavati/rilevati fino alla vetta (quota interpolata sul segmento)
	var info_s := _info_sentieri(x, z)
	var d_s := info_s.x
	var h_sent := info_s.y
	var w := 1.0 - smoothstep(4.8, 9.6, d_s)
	h = lerpf(h, h_sent, w)
	# spianata sommitale per il Nuraghe Monotorre 1
	if r < VETTA_PIANA_R + VETTA_PIANA_BLEND:
		var wv := 1.0 - smoothstep(VETTA_PIANA_R, VETTA_PIANA_R + VETTA_PIANA_BLEND, r)
		h = lerpf(h, altezza, wv)
	# piazzole pianeggianti per le 4 domus
	if not _piazzole.is_empty():
		# La piazzola deve appiattire tutto il sedime della domus (che inizia
		# a ~4,6 m dal centro del sentiero): il sentiero conserva la sua quota
		# solo nella carreggiata e nel breve raccordo (1,2-2,9 m).
		var w_sent := 1.0 - smoothstep(1.2, 2.9, d_s)
		for pz in _piazzole:
			var px: float = float(pz["x"])
			var pz2: float = float(pz["z"])
			var pfx: float = float(pz["fx"])
			var pfz: float = float(pz["fz"])
			var hw: float = float(pz["hw"])
			var ab: float = float(pz["ab"])
			var af: float = float(pz["af"])
			var bl: float = float(pz["blend"])
			var dxp := x - px
			var dzp := z - pz2
			var along := dxp * pfx + dzp * pfz
			var lat := dxp * (-pfz) + dzp * pfx
			var fuori := maxf(maxf(absf(lat) - hw, along - af), ab - along)
			if fuori < bl:
				var wp := 1.0 - smoothstep(0.0, bl, maxf(fuori, 0.0))
				h = lerpf(h, float(pz["h"]), wp * (1.0 - w_sent))
	if u > 0.985:
		h = lerpf(h, -0.10, smoothstep(0.985, 1.0, u))
	return h


func _normale(x: float, z: float) -> Vector3:
	var e := 0.7
	var hl := _altezza(x - e, z)
	var hr := _altezza(x + e, z)
	var hd := _altezza(x, z - e)
	var hu := _altezza(x, z + e)
	var dx := (hr - hl) / (2.0 * e)
	var dz := (hu - hd) / (2.0 * e)
	return Vector3(-dx, 1.0, -dz).normalized()


func _normale_rete(x: float, z: float) -> Vector3:
	# Normale veloce dalla griglia del terreno gia' calcolata.
	var e := 0.9
	var hl := _altezza_rete(x - e, z)
	var hr := _altezza_rete(x + e, z)
	var hd := _altezza_rete(x, z - e)
	var hu := _altezza_rete(x, z + e)
	return Vector3(-(hr - hl) / (2.0 * e), 1.0, -(hu - hd) / (2.0 * e)).normalized()


# ---------------------------------------------------------------- mesh terreno
func _costruisci_terreno() -> void:
	# Griglia polare: quote in un solo passaggio, normali dai vicini e mesh
	# indicizzata (avvio piu' rapido rispetto a 5 _altezza per vertice).
	var ns := _TERRENO_NS
	var nr := _TERRENO_NR
	var dr := raggio / float(nr)
	var da := TAU / float(ns)
	var totale := (nr + 1) * ns
	_griglia_y = []
	for j in range(nr + 1):
		var rr := raggio * float(j) / float(nr)
		var riga_y: Array = []
		riga_y.resize(ns)
		for i in range(ns):
			var ang := TAU * float(i) / float(ns)
			var x := centro.x + sin(ang) * rr
			var z := centro.y + cos(ang) * rr
			var y := _altezza(x, z)
			if j == nr:
				y = -0.12
			if j == 0:
				y = altezza
			riga_y[i] = y
		_griglia_y.append(riga_y)
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	verts.resize(totale)
	norms.resize(totale)
	uvs.resize(totale)
	for j in range(nr + 1):
		var rr := raggio * float(j) / float(nr)
		var riga_y: Array = _griglia_y[j]
		for i in range(ns):
			var ang := TAU * float(i) / float(ns)
			var sin_a := sin(ang)
			var cos_a := cos(ang)
			var x := centro.x + sin_a * rr
			var z := centro.y + cos_a * rr
			var y: float = float(riga_y[i])
			var idx := j * ns + i
			verts[idx] = Vector3(x, y, z)
			uvs[idx] = Vector2(x / 10.0, z / 10.0)
			if j <= 0 or j >= nr:
				norms[idx] = Vector3.UP
			else:
				var riga_su: Array = _griglia_y[j + 1]
				var riga_giu: Array = _griglia_y[j - 1]
				var dhdr := (float(riga_su[i]) - float(riga_giu[i])) / (2.0 * dr)
				var h_ap: float = float(riga_y[(i + 1) % ns])
				var h_am: float = float(riga_y[(i - 1 + ns) % ns])
				var r_qui := maxf(rr, 0.001)
				var dhda := (h_ap - h_am) / (2.0 * r_qui * da)
				var dhdx := dhdr * sin_a + (dhda / r_qui) * cos_a
				var dhdz := dhdr * cos_a - (dhda / r_qui) * sin_a
				norms[idx] = Vector3(-dhdx, 1.0, -dhdz).normalized()
	var idxs := PackedInt32Array()
	idxs.resize(ns * 3 + (nr - 1) * ns * 6)
	var w := 0
	for i in range(ns):
		var i1 := (i + 1) % ns
		idxs[w] = 0
		idxs[w + 1] = ns + i1
		idxs[w + 2] = ns + i
		w += 3
	for j in range(1, nr):
		for i in range(ns):
			var i1 := (i + 1) % ns
			var a := j * ns + i
			var b := j * ns + i1
			var c := (j + 1) * ns + i
			var d := (j + 1) * ns + i1
			idxs[w] = a
			idxs[w + 1] = b
			idxs[w + 2] = c
			w += 3
			idxs[w] = b
			idxs[w + 1] = d
			idxs[w + 2] = c
			w += 3
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idxs
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.name = "TerrenoMonte"
	mi.mesh = mesh
	mi.material_override = _mat_terreno
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)
	var forma := mesh.create_trimesh_shape()
	forma.backface_collision = true
	var col := CollisionShape3D.new()
	col.shape = forma
	_fisica.add_child(col)


func _altezza_rete(x: float, z: float) -> float:
	if _griglia_y.is_empty():
		return _altezza(x, z)
	var dx := x - centro.x
	var dz := z - centro.y
	var r := sqrt(dx * dx + dz * dz)
	if r >= raggio:
		return -0.12
	var ang := atan2(dx, dz)
	if ang < 0.0:
		ang += TAU
	var dr := raggio / float(_TERRENO_NR)
	var da := TAU / float(_TERRENO_NS)
	var rf := r / dr
	var af := ang / da
	var j0 := int(floor(rf))
	if j0 >= _TERRENO_NR:
		j0 = _TERRENO_NR - 1
	var fr := rf - float(j0)
	var fa := af - floorf(af)
	var i0 := int(floorf(af)) % _TERRENO_NS
	var i1 := (i0 + 1) % _TERRENO_NS
	var row0: Array = _griglia_y[j0]
	var row1: Array = _griglia_y[j0 + 1]
	var ha: float = float(row0[i0])
	var hb: float = float(row0[i1])
	var hc: float = float(row1[i0])
	var hd: float = float(row1[i1])
	if j0 == 0:
		return lerpf(ha, lerpf(hc, hd, fa), fr)
	if fa + fr <= 1.0:
		return ha + fa * (hb - ha) + fr * (hc - ha)
	return hb * (1.0 - fr) + hd * (fa + fr - 1.0) + hc * (1.0 - fa)


# ---------------------------------------------------------------- sentieri visivi
func _costruisci_sentieri_visivi() -> void:
	for si in range(_sentieri.size()):
		var sent: Array = _sentieri[si]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var semilarg := 1.3
		var colonne := 4
		var quota_extra := 0.08
		var sub := 4
		for i in range(sent.size() - 1):
			var p0: Dictionary = sent[i]
			var p1: Dictionary = sent[i + 1]
			var q0 := Vector2(float(p0["x"]), float(p0["z"]))
			var q1 := Vector2(float(p1["x"]), float(p1["z"]))
			var dir := q1 - q0
			var ln := dir.length()
			if ln < 0.0001:
				continue
			var tdir := dir / ln
			var nor := Vector2(tdir.y, -tdir.x)
			for k in range(sub):
				var f0 := float(k) / float(sub)
				var f1 := float(k + 1) / float(sub)
				var a2 := q0.lerp(q1, f0)
				var b2 := q0.lerp(q1, f1)
				var spts: Array = []
				var epts: Array = []
				for c in range(colonne):
					var cf := float(c) / float(colonne - 1)
					var off := (cf * 2.0 - 1.0) * semilarg
					var sa := a2 + nor * off
					var sb := b2 + nor * off
					spts.append(Vector3(sa.x, _altezza_rete(sa.x, sa.y) + quota_extra, sa.y))
					epts.append(Vector3(sb.x, _altezza_rete(sb.x, sb.y) + quota_extra, sb.y))
				var v0: float = lerpf(float(p0["t"]), float(p1["t"]), f0) * 170.0
				var v1: float = lerpf(float(p0["t"]), float(p1["t"]), f1) * 170.0
				for c in range(colonne - 1):
					var s0: Vector3 = spts[c]
					var s1: Vector3 = spts[c + 1]
					var e1: Vector3 = epts[c + 1]
					var e0: Vector3 = epts[c]
					var u0 := float(c) / float(colonne - 1)
					var u1 := float(c + 1) / float(colonne - 1)
					for tri in [[s0, Vector2(u0, v0)], [s1, Vector2(u1, v0)], [e1, Vector2(u1, v1)], [s0, Vector2(u0, v0)], [e1, Vector2(u1, v1)], [e0, Vector2(u0, v1)]]:
						var pp: Vector3 = tri[0]
						var uu: Vector2 = tri[1]
						st.set_normal(Vector3.UP)
						st.set_uv(uu)
						st.add_vertex(pp)
		var mi := MeshInstance3D.new()
		mi.name = "SentieroMonte_" + String(sentieri_def[si]["id"])
		mi.mesh = st.commit()
		mi.material_override = _mat_sentiero
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


# ---------------------------------------------------------------- rocce e piante
func _crea_roccia_mesh(seme: int, rx: float, ry: float, rz: float) -> ArrayMesh:
	var anelli := 13
	var seg := 22
	var riga := seg + 1
	var pos: Array = []
	var nrm: Array = []
	var uvs: Array = []
	var sx := float(seme) * 1.173
	for j in range(anelli + 1):
		var v := float(j) / float(anelli)
		var lat := (v - 0.5) * PI
		var cl := cos(lat)
		var sl := sin(lat)
		for i in range(riga):
			var u := float(i) / float(seg)
			var lon := u * TAU
			var dx := cl * cos(lon)
			var dz := cl * sin(lon)
			var nz := 0.18 * sin(dx * 3.1 + sx) * cos(dz * 2.7 - sx * 0.4)
			nz += 0.12 * sin(sl * 4.3 + sx * 1.6) * cos(dx * 3.6 - dz * 2.2 + sx * 0.8)
			nz += 0.07 * sin(dx * 6.8 + sl * 5.2 + sx * 2.2) * sin(dz * 6.1 - sx * 1.1)
			nz += 0.045 * sin((dx + dz) * 8.5 + sl * 5.7 + sx)
			var r := 1.0 + nz
			var p := Vector3(dx * rx * r, sl * ry * r, dz * rz * r)
			var fondo := -ry * 0.46
			if p.y < fondo:
				p.y = fondo + (p.y - fondo) * 0.10
			pos.append(p)
			nrm.append(Vector3.ZERO)
			uvs.append(Vector2(u * 2.0, v * 1.4))
	var tris: Array = []
	for j in range(anelli):
		for i in range(seg):
			var a := j * riga + i
			var b := a + 1
			var c := a + riga
			var d := c + 1
			for tri in [[a, b, c], [b, d, c]]:
				tris.append(tri)
				var p0: Vector3 = pos[int(tri[0])]
				var p1: Vector3 = pos[int(tri[1])]
				var p2: Vector3 = pos[int(tri[2])]
				var fn := (p2 - p0).cross(p1 - p0)
				nrm[int(tri[0])] = (nrm[int(tri[0])] as Vector3) + fn
				nrm[int(tri[1])] = (nrm[int(tri[1])] as Vector3) + fn
				nrm[int(tri[2])] = (nrm[int(tri[2])] as Vector3) + fn
	for j in range(anelli + 1):
		for i in range(riga):
			var idx := j * riga + i
			var n := (nrm[idx] as Vector3).normalized()
			if n == Vector3.ZERO:
				n = Vector3.UP
			nrm[idx] = n
		nrm[j * riga + seg] = nrm[j * riga]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tri in tris:
		for k in tri:
			var idx := int(k)
			st.set_normal(nrm[idx])
			st.set_uv(uvs[idx])
			st.add_vertex(pos[idx])
	return st.commit()


func _roccia_monte(x: float, z: float, rx: float, ry: float, rz: float, seme: int, collide: bool = true) -> void:
	var y0 := _altezza_rete(x, z)
	var mi := MeshInstance3D.new()
	mi.name = "RocciaMonte"
	mi.mesh = _crea_roccia_mesh(seme, rx, ry, rz)
	mi.material_override = _mat_roccia
	mi.position = Vector3(x, y0 + ry * 0.20, z)
	mi.rotation.y = _rng.randf_range(0.0, TAU)
	add_child(mi)
	if rx >= 1.0:
		_rocce_pos.append({"x": x, "z": z, "r": maxf(rx, rz) * 0.66})
	if collide:
		var forma := CylinderShape3D.new()
		forma.radius = maxf(rx, rz) * 0.58
		forma.height = maxf(ry * 1.3, 1.0)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(x, y0 + forma.height * 0.36, z)
		_fisica.add_child(col)


func _piazza_modello(scena: PackedScene, x: float, z: float, scala: float, yaw: float, billboard: bool = false, forza_y: float = -999.0) -> void:
	var y := forza_y
	if y < -900.0:
		y = _altezza_rete(x, z)
	if y < -0.05:
		return
	var n := scena.instantiate() as Node3D
	n.position = Vector3(x, y, z)
	n.scale = Vector3.ONE * scala
	n.rotation.y = yaw
	add_child(n)
	if billboard:
		_prepara_billboard(n)


func _prepara_billboard(n: Node3D) -> void:
	var lista: Array = []
	if n is MeshInstance3D:
		lista.append(n)
	lista.append_array(n.find_children("*", "MeshInstance3D", true, false))
	for nodo in lista:
		var mi := nodo as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.get_active_material(s)
			if mat is StandardMaterial3D:
				var m := mat as StandardMaterial3D
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				m.alpha_scissor_threshold = 0.35
				m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
				m.billboard_keep_scale = true
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				m.albedo_color = Color(1.0, 1.0, 1.0)


func _costruisci_rocce() -> void:
	# pareti rocciose e grossi massi sui fianchi, lontani da sentieri, domus e vetta
	var grandi: Array = [
		[0.05, 0.56, 14.0, 7.2, 10.5], [0.72, 0.61, 12.0, 6.2, 9.0], [1.35, 0.55, 13.0, 6.8, 9.5],
		[2.05, 0.68, 11.0, 5.8, 8.5], [2.80, 0.57, 14.0, 7.4, 10.0], [3.55, 0.64, 12.0, 6.2, 9.0],
		[4.25, 0.72, 10.5, 5.5, 8.5], [5.00, 0.60, 12.5, 6.6, 9.0], [5.72, 0.74, 10.0, 5.2, 8.0],
		[0.34, 0.84, 7.5, 4.3, 6.2], [2.46, 0.86, 7.0, 4.0, 5.8],
	]
	var sidx := 0
	for g in grandi:
		var ang: float = float(g[0])
		var u: float = float(g[1])
		var x := centro.x + sin(ang) * raggio * u
		var z := centro.y + cos(ang) * raggio * u
		var rx_g: float = float(g[2])
		var ry_g: float = float(g[3])
		var rz_g: float = float(g[4])
		if _dist_sentieri(x, z) < maxf(rx_g, rz_g) * 0.95 + 2.5:
			continue
		if _in_domus(x, z, maxf(rx_g, rz_g) * 0.85 + 1.8):
			continue
		if _in_area_vetta(x, z, maxf(rx_g, rz_g) * 0.85):
			continue
		_roccia_monte(x, z, rx_g, ry_g, rz_g, 800 + sidx, true)
		sidx += 1
	# massi e sassi vicino ai sentieri e sui pendii
	for i in range(120):
		var ang := _rng.randf_range(0.0, TAU)
		var u := _rng.randf_range(0.10, 0.96)
		var x := centro.x + sin(ang) * raggio * u
		var z := centro.y + cos(ang) * raggio * u
		var ds := _dist_sentieri(x, z)
		if ds < 2.4:
			continue
		if _in_domus(x, z, 1.6):
			continue
		if _in_area_vetta(x, z, 0.6):
			continue
		if _in_roccia(x, z, 0.8):
			continue
		if i % 9 == 0 and ds > 3.2:
			_roccia_monte(x, z, _rng.randf_range(1.4, 3.0), _rng.randf_range(1.1, 2.7), _rng.randf_range(1.4, 2.7), 900 + i, false)
		else:
			var sc := _rng.randf_range(0.3, 1.1)
			_piazza_modello(ENV_BOULDER if i % 5 == 0 else ENV_SASSO, x, z, sc, _rng.randf_range(0.0, TAU), false)


func _costruisci_vegetazione() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 88422 + seme
	var tipi_albero: Array = [
		{"scena": ENV_PINO, "quanti": 78, "smin": 0.95, "smax": 1.85},
		{"scena": ENV_QUERCIA, "quanti": 36, "smin": 0.9, "smax": 1.65},
		{"scena": ENV_ULIVO, "quanti": 28, "smin": 0.85, "smax": 1.45},
	]
	for t_v in tipi_albero:
		var t: Dictionary = t_v
		var scena: PackedScene = t["scena"]
		var quanti: int = int(t["quanti"])
		var smin: float = float(t["smin"])
		var smax: float = float(t["smax"])
		var posati := 0
		var tentativi := 0
		while posati < quanti and tentativi < quanti * 16:
			tentativi += 1
			var p: Vector2
			if tentativi % 3 != 0:
				p = _candidato_vicino_sentieri(rng, 3.4, 18.0)
			else:
				p = _candidato_casuale(rng, 0.10, 0.93)
			if p.distance_to(centro) < raggio * 0.07 or p.distance_to(centro) > raggio * 0.945:
				continue
			if _in_area_vetta(p.x, p.y, 2.0):
				continue
			if _dist_sentieri(p.x, p.y) < 2.9:
				continue
			if _in_domus(p.x, p.y, 2.4):
				continue
			if _in_roccia(p.x, p.y, 0.7):
				continue
			if _normale_rete(p.x, p.y).y < 0.56:
				continue
			var yq := _altezza_rete(p.x, p.y)
			if yq < 0.15:
				continue
			_piazza_modello(scena, p.x, p.y, rng.randf_range(smin, smax), 0.0, true, yq)
			posati += 1
	var tipi_sotto: Array = [
		{"scena": ENV_CESPUGLIO, "quanti": 65, "smin": 0.8, "smax": 1.55, "ds": 1.75, "vico": 10.5},
		{"scena": ENV_ARBUSTO, "quanti": 54, "smin": 0.8, "smax": 1.5, "ds": 1.8, "vico": 11.0},
		{"scena": ENV_FELCE, "quanti": 40, "smin": 0.85, "smax": 1.55, "ds": 1.6, "vico": 9.0},
		{"scena": ENV_FIORE, "quanti": 58, "smin": 0.8, "smax": 1.45, "ds": 1.5, "vico": 8.5},
	]
	for t_v in tipi_sotto:
		var t: Dictionary = t_v
		var scena: PackedScene = t["scena"]
		var quanti: int = int(t["quanti"])
		var smin: float = float(t["smin"])
		var smax: float = float(t["smax"])
		var ds_min: float = float(t["ds"])
		var vico: float = float(t["vico"])
		var posati := 0
		var tentativi := 0
		while posati < quanti and tentativi < quanti * 18:
			tentativi += 1
			var p: Vector2
			if tentativi % 4 != 0:
				p = _candidato_vicino_sentieri(rng, 2.0, vico)
			else:
				p = _candidato_casuale(rng, 0.10, 0.93)
			if p.distance_to(centro) < raggio * 0.08 or p.distance_to(centro) > raggio * 0.94:
				continue
			if _in_area_vetta(p.x, p.y, 1.0):
				continue
			if _dist_sentieri(p.x, p.y) < ds_min:
				continue
			if _in_domus(p.x, p.y, 0.6):
				continue
			if _in_roccia(p.x, p.y, 0.25):
				continue
			if _normale_rete(p.x, p.y).y < 0.52:
				continue
			var yq := _altezza_rete(p.x, p.y)
			if yq < 0.15:
				continue
			_piazza_modello(scena, p.x, p.y, rng.randf_range(smin, smax), rng.randf_range(0.0, TAU), false, yq - 0.02)
			posati += 1
	# prato: erba bassa, alta e dorata in MultiMesh
	var mat_erba := StandardMaterial3D.new()
	mat_erba.vertex_color_use_as_albedo = true
	mat_erba.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_erba.roughness = 1.0
	mat_erba.normal_enabled = false
	var mesh_bassa := _mesh_ciuffo_erba(12, 0.22, 0.46, 0.020, 0.035, Color(0.18, 0.30, 0.10), Color(0.42, 0.64, 0.24))
	var mesh_alta := _mesh_ciuffo_erba(15, 0.48, 0.98, 0.022, 0.038, Color(0.20, 0.30, 0.09), Color(0.58, 0.66, 0.28))
	var mesh_dorata := _mesh_ciuffo_erba(13, 0.42, 0.85, 0.022, 0.036, Color(0.38, 0.34, 0.14), Color(0.78, 0.68, 0.36))
	_crea_erba_monte("ErbaBassaMonte", mesh_bassa, 1600, rng, 0.75, 1.7, mat_erba)
	var perf_web := OS.has_feature("web") and GameState.web_performance_attiva()
	if not perf_web:
		_crea_erba_monte("ErbaAltaMonte", mesh_alta, 800, rng, 0.75, 1.5, mat_erba)
		_crea_erba_monte("ErbaDorataMonte", mesh_dorata, 450, rng, 0.75, 1.45, mat_erba)
	_crea_fiori_multi("FioriBianchiMonte", Color(0.96, 0.94, 0.86), 72, rng)
	_crea_fiori_multi("FioriGialliMonte", Color(0.97, 0.82, 0.20), 72, rng)
	if not perf_web:
		_crea_fiori_multi("FioriRosaMonte", Color(0.90, 0.48, 0.64), 66, rng)
		_crea_fiori_multi("FioriRossiMonte", Color(0.84, 0.24, 0.18), 54, rng)


func _crea_erba_monte(nome: String, mesh: ArrayMesh, quanti: int, rng: RandomNumberGenerator, scala_min: float, scala_max: float, mat: StandardMaterial3D) -> void:
	if OS.has_feature("web") and GameState.web_performance_attiva():
		var fatt := 0.18 if GameState.es_ultra_compatibile() else 0.35
		quanti = maxi(0, int(round(float(quanti) * fatt)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var posizioni: Array[Transform3D] = []
	var colori: Array[Color] = []
	var tentativi := 0
	while posizioni.size() < quanti and tentativi < quanti * 18:
		tentativi += 1
		var p: Vector2
		if tentativi % 3 != 0:
			p = _candidato_vicino_sentieri(rng, 1.55, 18.0)
		else:
			p = _candidato_casuale(rng, 0.06, 0.94)
		if p.distance_to(centro) < raggio * 0.06 or p.distance_to(centro) > raggio * 0.955:
			continue
		if _in_area_vetta(p.x, p.y, 0.0):
			continue
		if _dist_sentieri(p.x, p.y) < 1.5:
			continue
		if _in_domus(p.x, p.y, 0.35):
			continue
		if _in_roccia(p.x, p.y, 0.15):
			continue
		if _normale_rete(p.x, p.y).y < 0.48:
			continue
		var yq := _altezza_rete(p.x, p.y)
		if yq < 0.12:
			continue
		var s := rng.randf_range(scala_min, scala_max)
		var b := Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * s)
		posizioni.append(Transform3D(b, Vector3(p.x, yq - 0.01, p.y)))
		var g := rng.randf_range(0.78, 1.16)
		colori.append(Color(g, g, g))
	mm.instance_count = posizioni.size()
	for i in range(posizioni.size()):
		mm.set_instance_transform(i, posizioni[i])
		mm.set_instance_color(i, colori[i])
	var inst := MultiMeshInstance3D.new()
	inst.name = nome
	inst.multimesh = mm
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)


func _mesh_ciuffo_erba(n_fili: int, h_min: float, h_max: float, w_min: float, w_max: float, c_bassa: Color, c_alta: Color) -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = 11
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(n_fili):
		var ang := r.randf_range(0.0, TAU)
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-dir.z, 0.0, dir.x)
		var h := r.randf_range(h_min, h_max)
		var w := r.randf_range(w_min, w_max)
		var base := dir * r.randf_range(0.0, 0.07)
		var piega := dir * r.randf_range(0.04, 0.20)
		var a := base - side * w
		var b := base + side * w
		var e := base + Vector3(0.0, h, 0.0) + piega
		st.set_normal(Vector3.UP)
		st.set_color(c_bassa)
		st.add_vertex(a)
		st.set_normal(Vector3.UP)
		st.set_color(c_bassa)
		st.add_vertex(b)
		st.set_normal(Vector3.UP)
		st.set_color(c_alta)
		st.add_vertex(e)
	return st.commit()


func _crea_fiori_multi(nome: String, colore: Color, quanti: int, rng: RandomNumberGenerator) -> void:
	var mesh := _mesh_mazzetto_fiori(colore)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.9
	mat.normal_enabled = false
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	var posizioni: Array[Transform3D] = []
	var tentativi := 0
	while posizioni.size() < quanti and tentativi < quanti * 18:
		tentativi += 1
		var p: Vector2
		if tentativi % 5 != 0:
			p = _candidato_vicino_sentieri(rng, 1.55, 12.0)
		else:
			p = _candidato_casuale(rng, 0.08, 0.94)
		if p.distance_to(centro) < raggio * 0.06 or p.distance_to(centro) > raggio * 0.955:
			continue
		if _in_area_vetta(p.x, p.y, 0.0):
			continue
		if _dist_sentieri(p.x, p.y) < 1.45:
			continue
		if _in_domus(p.x, p.y, 0.3):
			continue
		if _in_roccia(p.x, p.y, 0.15):
			continue
		if _normale_rete(p.x, p.y).y < 0.5:
			continue
		var yq := _altezza_rete(p.x, p.y)
		if yq < 0.12:
			continue
		var s := rng.randf_range(0.8, 1.35)
		var b := Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * s)
		posizioni.append(Transform3D(b, Vector3(p.x, yq, p.y)))
	mm.instance_count = posizioni.size()
	for i in range(posizioni.size()):
		mm.set_instance_transform(i, posizioni[i])
	var inst := MultiMeshInstance3D.new()
	inst.name = nome
	inst.multimesh = mm
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)


func _mesh_mazzetto_fiori(colore: Color) -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = 37
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var col_stelo := Color(0.22, 0.36, 0.14)
	var col_centro := Color(0.96, 0.78, 0.20)
	for f in range(3):
		var base := Vector3(r.randf_range(-0.16, 0.16), 0.0, r.randf_range(-0.16, 0.16))
		var h := r.randf_range(0.20, 0.40)
		var cima := base + Vector3(r.randf_range(-0.06, 0.06), h, r.randf_range(-0.06, 0.06))
		for ang in [0.0, PI * 0.5]:
			var side := Vector3(cos(float(ang)), 0.0, sin(float(ang))) * 0.012
			st.set_normal(Vector3.UP)
			st.set_color(col_stelo)
			st.add_vertex(base - side)
			st.set_normal(Vector3.UP)
			st.set_color(col_stelo)
			st.add_vertex(base + side)
			st.set_normal(Vector3.UP)
			st.set_color(col_stelo)
			st.add_vertex(cima)
		var raggio := r.randf_range(0.07, 0.11)
		for k in range(5):
			var a0 := TAU * float(k) / 5.0
			var a1 := TAU * (float(k) + 1.0) / 5.0
			var am := (a0 + a1) * 0.5
			var p0 := cima
			var p1 := cima + Vector3(cos(a0), 0.25, sin(a0)) * raggio
			var p2 := cima + Vector3(cos(am), 0.30, sin(am)) * raggio * 1.35
			var p3 := cima + Vector3(cos(a1), 0.25, sin(a1)) * raggio
			for tri in [[p0, p1, p2], [p0, p2, p3]]:
				for v in tri:
					var pp: Vector3 = v
					st.set_normal(Vector3.UP)
					st.set_color(colore)
					st.add_vertex(pp)
		for k in range(5):
			var a0b := TAU * float(k) / 5.0
			var a1b := TAU * (float(k) + 1.0) / 5.0
			st.set_normal(Vector3.UP)
			st.set_color(col_centro)
			st.add_vertex(cima + Vector3(0.0, 0.012, 0.0))
			st.set_normal(Vector3.UP)
			st.set_color(col_centro)
			st.add_vertex(cima + Vector3(cos(a0b), 0.22, sin(a0b)) * 0.03)
			st.set_normal(Vector3.UP)
			st.set_color(col_centro)
			st.add_vertex(cima + Vector3(cos(a1b), 0.22, sin(a1b)) * 0.03)
	return st.commit()


# ---------------------------------------------------------------- domus
func _costruisci_domus() -> void:
	for s_v in domus_specs:
		var s: Dictionary = s_v
		var tipo: String = String(s["tipo"])
		var x: float = float(s["x"])
		var z: float = float(s["z"])
		var y: float = float(s["y"])
		var yaw: float = float(s["yaw"])
		var dim: Vector3 = s["dim"]
		var radice := Node3D.new()
		radice.name = String(s["nome"])
		radice.position = Vector3(x, y - 0.04, z)
		radice.rotation.y = yaw
		add_child(radice)
		var scena: PackedScene = s["modello"]
		var modello := scena.instantiate() as Node3D
		modello.name = "Modello"
		radice.add_child(modello)
		for nodo_m in modello.find_children("*", "MeshInstance3D", true, false):
			var mi_m := nodo_m as MeshInstance3D
			if mi_m == null or mi_m.mesh == null:
				continue
			for si in range(mi_m.mesh.get_surface_count()):
				var mat_m := mi_m.get_active_material(si) as StandardMaterial3D
				if mat_m != null:
					mat_m.metallic = 0.0
					mat_m.metallic_texture = null
					mat_m.roughness = 0.96
					mat_m.roughness_texture = null
					mat_m.metallic_specular = 0.16
					if tipo == "inizio":
						mat_m.albedo_color = Color(0.60, 0.50, 0.42)
					elif tipo == "fate":
						mat_m.albedo_color = Color(0.56, 0.46, 0.38)
					else:
						mat_m.albedo_color = Color(0.60, 0.48, 0.39)
		if bool(s.get("masso_retro", false)):
			var mr := MeshInstance3D.new()
			mr.name = "MassoRetro"
			mr.mesh = _crea_roccia_mesh(777, dim.x * 0.48, 2.8, 1.9)
			mr.material_override = _mat_roccia
			mr.position = Vector3(0.0, 1.0, -(dim.z * 0.5) - 2.35)
			mr.rotation.y = 0.35
			radice.add_child(mr)
		var sr := Vector3(dim.x * 0.17, dim.y * 0.46, maxf(1.2, dim.z * 0.38))
		var sx := dim.x * 0.5 - 0.35 + sr.x * 1.15
		var sz := -dim.z * 0.08
		var sy := dim.y * 0.38
		for lato in [-1.0, 1.0]:
			var sg: float = lato
			var mr_s := MeshInstance3D.new()
			mr_s.name = "RocciaIngloboLato%d" % (0 if sg < 0.0 else 1)
			mr_s.mesh = _crea_roccia_mesh(910 + (0 if sg < 0.0 else 17), sr.x, sr.y, sr.z)
			mr_s.material_override = _mat_roccia
			mr_s.position = Vector3(sg * sx, sy, sz)
			mr_s.rotation.y = 0.4 + (0.7 if sg > 0.0 else 0.0)
			radice.add_child(mr_s)
		if not bool(s.get("masso_retro", false)):
			var cr := Vector3(dim.x * 0.27, dim.y * 0.44, maxf(1.5, dim.z * 0.22))
			for lato in [-1.0, 1.0]:
				var sg2: float = lato
				var mr_c := MeshInstance3D.new()
				mr_c.name = "RocciaIngloboRetro%d" % (0 if sg2 < 0.0 else 1)
				mr_c.mesh = _crea_roccia_mesh(940 + (0 if sg2 < 0.0 else 23), cr.x, cr.y, cr.z)
				mr_c.material_override = _mat_roccia
				mr_c.position = Vector3(sg2 * dim.x * 0.24, dim.y * 0.52, -(dim.z * 0.5) - cr.z * 1.05)
				mr_c.rotation.y = 0.9 if sg2 > 0.0 else 0.2
				radice.add_child(mr_c)
		var corpo := StaticBody3D.new()
		corpo.name = "CollisioneDomus"
		corpo.collision_layer = 1
		corpo.collision_mask = 0
		radice.add_child(corpo)
		var forma := BoxShape3D.new()
		forma.size = Vector3(dim.x * 0.82, dim.y * 0.92, dim.z * 0.86)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(0.0, forma.size.y * 0.5, -dim.z * 0.05)
		corpo.add_child(col)
		for lato in [-1.0, 1.0]:
			var sg3: float = lato
			var cil := CylinderShape3D.new()
			cil.radius = maxf(sr.x, sr.z) * 0.62
			cil.height = sr.y * 1.4
			var ccs := CollisionShape3D.new()
			ccs.shape = cil
			ccs.position = Vector3(sg3 * sx, sr.y * 0.55, sz)
			corpo.add_child(ccs)
		if bool(s["tappo"]):
			var bm := BoxMesh.new()
			bm.size = Vector3(dim.x * 0.62, dim.y * 0.66, 0.08)
			var mi := MeshInstance3D.new()
			mi.name = "FondoScuro"
			mi.mesh = bm
			mi.material_override = _mat_tappo
			mi.position = Vector3(0.0, dim.y * 0.33, -(dim.z * 0.5) - 0.10)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			radice.add_child(mi)
		if tipo == "inizio" or tipo == "fate":
			var fdir: Vector2 = s["front"]
			var rr_lat := Vector2(fdir.y, -fdir.x)
			var lx_porta := 1.30 if tipo == "fate" else 2.75
			var door_w := Vector2(x, z) + rr_lat * lx_porta + fdir * (dim.z * 0.5)
			var interno: Node3D
			if tipo == "fate":
				interno = DOMUS_INTERNO.new() as Node3D
				interno.name = "DomusInterno"
			else:
				interno = DOMUS_INTERNO_1.new() as Node3D
				interno.name = "DomusInternoInizio"
			# Uscita sulla quota reale della mesh di collisione davanti alla porta:
			# evita di rinascere sotto la superficie del monte (e cadere in aria).
			var uscita_w := door_w + fdir * 1.15
			var y_uscita := _altezza_rete(uscita_w.x, uscita_w.y)
			if y_uscita < -0.05:
				y_uscita = y
			interno.set("esterno_x", door_w.x)
			interno.set("esterno_z", door_w.y)
			interno.set("esterno_y", y_uscita)
			interno.set("esterno_fx", fdir.x)
			interno.set("esterno_fz", fdir.y)
			interno.position = Vector3(x, -28.0, z)
			add_child(interno)


# ---------------------------------------------------------------- nuraghe in vetta
func _costruisci_nuraghe_vetta() -> void:
	var corpo := StaticBody3D.new()
	corpo.name = nome_nuraghe
	corpo.position = nuraghe_vetta_pos
	corpo.rotation.y = yaw_nuraghe
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	var modello := NURAGHE_SCENE.instantiate() as Node3D
	modello.name = "Modello"
	modello.scale = Vector3.ONE * NURAGHE_SCALA
	_rimuovi_balaustra_sommita(modello, NURAGHE_TAGLIO_BALAUSTRA)
	corpo.add_child(modello)
	# collisione ad anello con varco sul fronte +Z locale (porta rivolta verso i sentieri)
	var r_col := 3.60
	var ang_gap := 0.20
	var n_seg := 26
	var span := TAU - 2.0 * ang_gap
	for i in range(n_seg):
		var a0 := ang_gap + span * float(i) / float(n_seg)
		var a1 := ang_gap + span * float(i + 1) / float(n_seg)
		var am := (a0 + a1) * 0.5
		var chord := 2.0 * r_col * sin((a1 - a0) * 0.5) * 1.12
		_aggiungi_col_box(corpo, Vector3(sin(am) * r_col, 2.3, cos(am) * r_col), Vector3(chord, 4.6, 0.78), am)
	for side in [-1.0, 1.0]:
		_aggiungi_col_box(corpo, Vector3(side * 0.63, 1.1, 3.55), Vector3(0.16, 2.2, 0.95))
	add_child(corpo)
	var interno := NURAGHE_INTERNO.new() as Node3D
	interno.name = "NuragheInterno"
	var porta_w := corpo.to_global(Vector3(0.0, 0.05, 3.72))
	var fronte_w := corpo.global_transform.basis.z.normalized()
	interno.set("esterno_x", porta_w.x)
	interno.set("esterno_z", porta_w.z)
	interno.set("esterno_y", porta_w.y)
	interno.set("esterno_fx", fronte_w.x)
	interno.set("esterno_fz", fronte_w.z)
	interno.set("sommita_altezza", NURAGHE_SOMMITA_MODELLO * NURAGHE_SCALA)
	interno.set("terrazza_scala", Vector3.ONE)
	interno.set("terrazza_offset", Vector2.ZERO)
	interno.position = Vector3(0.0, -30.0, 0.0)
	corpo.add_child(interno)


func _aggiungi_col_box(radice: Node3D, pos: Vector3, size: Vector3, yaw: float = 0.0) -> void:
	var forma := BoxShape3D.new()
	forma.size = size
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = pos
	col.rotation.y = yaw
	radice.add_child(col)


func _rimuovi_balaustra_sommita(modello: Node3D, soglia: float = 10.10) -> void:
	for n in modello.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var nuova := ArrayMesh.new()
		for s in range(mi.mesh.get_surface_count()):
			var arr := mi.mesh.surface_get_arrays(s)
			var verts := arr[Mesh.ARRAY_VERTEX] as PackedVector3Array
			var idx = arr[Mesh.ARRAY_INDEX]
			if idx != null:
				var src := idx as PackedInt32Array
				var out := PackedInt32Array()
				for t in range(0, src.size(), 3):
					var a := src[t]
					var b := src[t + 1]
					var c := src[t + 2]
					if verts[a].y > soglia and verts[b].y > soglia and verts[c].y > soglia:
						continue
					out.append(a)
					out.append(b)
					out.append(c)
				arr[Mesh.ARRAY_INDEX] = out
				nuova.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			else:
				nuova.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			var mat := mi.mesh.surface_get_material(s)
			if mat != null:
				nuova.surface_set_material(nuova.get_surface_count() - 1, mat)
		mi.mesh = nuova


# ---------------------------------------------------------------- fuochi e cartelli
func _costruisci_fuochi() -> void:
	var f_vetta := FALO.new() as Node3D
	f_vetta.name = "FuocoVetta"
	f_vetta.position = Vector3(nuraghe_vetta_pos.x + 3.8, altezza + 0.02, nuraghe_vetta_pos.z + 6.4)
	f_vetta.set("zona", "arborea")
	f_vetta.set("sempre_acceso", true)
	f_vetta.set("nome_fuoco", "fuoco della vetta")
	add_child(f_vetta)
	for i in range(trailheads.size()):
		var th: Vector2 = trailheads[i]
		var out_dir := (th - centro)
		if out_dir.length() < 0.001:
			out_dir = Vector2(0.0, 1.0)
		out_dir = out_dir.normalized()
		var f_base := FALO.new() as Node3D
		f_base.name = "FuocoSentiero%d" % (i + 1)
		f_base.position = Vector3(th.x + out_dir.x * 4.2, 0.02, th.y + out_dir.y * 4.2)
		f_base.set("zona", "arborea")
		f_base.set("sempre_acceso", false)
		f_base.set("nome_fuoco", "fuoco del sentiero")
		add_child(f_base)


func _costruisci_cartelli() -> void:
	var legno := StandardMaterial3D.new()
	legno.albedo_color = Color(0.36, 0.24, 0.13)
	legno.roughness = 1.0
	for i in range(trailheads.size()):
		var th: Vector2 = trailheads[i]
		var def: Dictionary = sentieri_def[i]
		var out_dir := (th - centro)
		if out_dir.length() < 0.001:
			out_dir = Vector2(0.0, 1.0)
		out_dir = out_dir.normalized()
		var radice := Node3D.new()
		radice.name = "Cartello" + String(def["id"]).capitalize()
		radice.position = Vector3(th.x + out_dir.x * 2.7, 0.0, th.y + out_dir.y * 2.7)
		radice.rotation.y = atan2(out_dir.x, out_dir.y)
		add_child(radice)
		var palo := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.14, 2.1, 0.14)
		palo.mesh = bm
		palo.material_override = legno
		palo.position = Vector3(0.0, 1.05, 0.0)
		radice.add_child(palo)
		var asse := MeshInstance3D.new()
		var bm2 := BoxMesh.new()
		bm2.size = Vector3(2.1, 0.56, 0.10)
		asse.mesh = bm2
		asse.material_override = legno
		asse.position = Vector3(0.0, 1.85, 0.0)
		radice.add_child(asse)
		var lab := Label3D.new()
		lab.name = "Testo"
		lab.text = String(def["nome"]) + "\n2 domus · nuraghe in vetta"
		lab.font_size = 44
		lab.pixel_size = 0.0085
		lab.modulate = Color(1.0, 0.94, 0.78)
		lab.outline_modulate = Color(0.12, 0.08, 0.03)
		lab.outline_size = 8
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lab.position = Vector3(0.0, 1.9, 0.07)
		radice.add_child(lab)
