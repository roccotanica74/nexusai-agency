extends Node3D

## Paesaggio esteso attorno al perimetro del villaggio:
## - montagne fotorealistiche da foto reali della Sardegna (Monte Pulchiana, colline del Lago Omodeo)
##   disposte su due file di quinte curve a 265-330 m, con foschia atmosferica;
## - fiume ad anello (rettangolo arrotondato con meandri) attorno all'area di gioco + due affluenti,
##   con acqua corrente animata, sponde in terra/ghiaia, sassi, cespugli, felci e alberi.

const MONTAGNA_SHADER := preload("res://worlds/village/montagna_sfondo.gdshader")
const FIUME_SHADER := preload("res://worlds/village/fiume.gdshader")
const TEX_PICCO := preload("res://assets/textures/landscape/montagna_picco.png")
const TEX_FB := preload("res://assets/textures/landscape/montagna_crinale_fb.png")
const TEX_IN := preload("res://assets/textures/landscape/montagna_crinale_in.png")
const TEX_TERRA := preload("res://assets/textures/ground/dirt_path.png")

const ENV_SASSO := preload("res://assets/models/env/Sasso_v01.glb")
const ENV_BOULDER := preload("res://assets/models/env/Boulder_v01.glb")
const ENV_CESPUGLIO := preload("res://assets/models/env/Cespuglio_v01.glb")
const ENV_ARBUSTO := preload("res://assets/models/env/Arbusto_v01.glb")
const ENV_FELCE := preload("res://assets/models/env/Felce_v01.glb")
const ENV_PINO := preload("res://assets/models/env/Pino_v01.glb")
const ENV_QUERCIA := preload("res://assets/models/env/Quercia_v01.glb")
const ENV_ULIVO := preload("res://assets/models/env/Ulivo_v01.glb")
const PLANK_SCENE := preload("res://assets/models/oggetti/OBJ001_wooden_plank.glb")
const PONTE_ANTICO := preload("res://assets/models/env/PonteAntico_v01.glb")

const FIUME_HALF := 152.0
const FIUME_RACCORDO := 46.0
const ACQUA_Y := 0.050
const TERRA_Y_SCALA := 2.8
const LARGHEZZA_BASE := 6.4
const LARGHEZZA_VAR := 1.8

## passaggi dei ponti di legno sul fiume ad anello (coordinate mondo x,z)
const PASSAGGI_FIUME := [Vector2(42.0, -152.0), Vector2(152.0, 82.0)]
## area del Monte Pulchiana visitabile (per non far intersecare quinte e vegetazione)
const MONTE_CENTRO_XZ := Vector2(245.0, 130.0)
const MONTE_RAGGIO_BASE := 78.0

var _rng := RandomNumberGenerator.new()
var _fisica: StaticBody3D
var _mat_sponda: StandardMaterial3D
var _mat_fiume: ShaderMaterial
var _corsi: Array = []
var _indici_ponti: Array = []
var _ponti_info: Array = []
var _mat_legno_ponte: StandardMaterial3D
## Ponte antico (est): dati per caduta in acqua e ritorno a 10 secondi dal ponte.
var _ponte_antico_centro := Vector2.ZERO
var _ponte_antico_n := Vector2(1.0, 0.0)
var _ponte_antico_t := Vector2(0.0, 1.0)
var _ponte_antico_w := 5.0
var _ponte_antico_H := 0.66
var _ponte_antico_gap_half := 2.8
var _ponte_antico_L_end := 6.2
var _ponte_antico_acqua_half := 3.5
var _ponte_antico_lato_half := 3.2
var _ponte_antico_attivo := false
var _ponte_antico_slot: PlankBridgeSlot = null
var _punto_ritorno_ponte := Vector3.ZERO
var _ha_punto_ritorno_ponte := false
var _player_ponte: Node3D = null
var _respawn_ponte_cd := 0.0


func _ready() -> void:
	_rng.seed = 20261220
	_fisica = StaticBody3D.new()
	_fisica.name = "CollisioneFiumi"
	_fisica.collision_layer = 2
	_fisica.collision_mask = 0
	add_child(_fisica)
	_mat_sponda = StandardMaterial3D.new()
	_mat_sponda.albedo_texture = TEX_TERRA
	_mat_sponda.vertex_color_use_as_albedo = true
	_mat_sponda.roughness = 1.0
	_mat_sponda.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_sponda.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mat_fiume = ShaderMaterial.new()
	_mat_fiume.shader = FIUME_SHADER
	_costruisci_fiume_anello()
	_costruisci_ponti()
	_costruisci_tributari()
	_costruisci_vegetazione_rive()
	_costruisci_montagne()


func punti_ponti() -> Array:
	return _ponti_info


func dati_anello() -> Array:
	if _corsi.is_empty():
		return []
	return _corsi[0]["dati"]


# ================================================================ fiumi
func _bordo_rettangolo(half: float, rc: float, passo: float) -> Array:
	# anello a rettangolo arrotondato in senso antiorario (normale esterna = (t.y, -t.x))
	var c := half - rc
	var segs: Array = [
		{"tipo": "lato", "a": Vector2(half, -c), "b": Vector2(half, c), "n": Vector2(1.0, 0.0)},
		{"tipo": "arco", "centro": Vector2(c, c), "r": rc, "a0": 0.0, "a1": PI * 0.5},
		{"tipo": "lato", "a": Vector2(c, half), "b": Vector2(-c, half), "n": Vector2(0.0, 1.0)},
		{"tipo": "arco", "centro": Vector2(-c, c), "r": rc, "a0": PI * 0.5, "a1": PI},
		{"tipo": "lato", "a": Vector2(-half, c), "b": Vector2(-half, -c), "n": Vector2(-1.0, 0.0)},
		{"tipo": "arco", "centro": Vector2(-c, -c), "r": rc, "a0": PI, "a1": PI * 1.5},
		{"tipo": "lato", "a": Vector2(-c, -half), "b": Vector2(c, -half), "n": Vector2(0.0, -1.0)},
		{"tipo": "arco", "centro": Vector2(c, -c), "r": rc, "a0": PI * 1.5, "a1": TAU},
	]
	var punti: Array = []
	for seg in segs:
		var tipo: String = String(seg["tipo"])
		if tipo == "lato":
			var a: Vector2 = seg["a"]
			var b: Vector2 = seg["b"]
			var nn: Vector2 = seg["n"]
			var lung := (b - a).length()
			var passi := int(maxf(1.0, roundf(lung / passo)))
			for i in range(passi):
				punti.append({"p": a.lerp(b, float(i) / float(passi)), "n": nn})
		else:
			var cen: Vector2 = seg["centro"]
			var rr: float = float(seg["r"])
			var a0: float = float(seg["a0"])
			var a1: float = float(seg["a1"])
			var lung := absf(a1 - a0) * rr
			var passi := int(maxf(2.0, roundf(lung / passo)))
			for i in range(passi):
				var ang := lerpf(a0, a1, float(i) / float(passi))
				var dirr := Vector2(cos(ang), sin(ang))
				punti.append({"p": cen + dirr * rr, "n": dirr})
	return punti


func _centri_anello() -> Array:
	var base := _bordo_rettangolo(FIUME_HALF, FIUME_RACCORDO, 5.0)
	var n := base.size()
	var tmp: Array = []
	for i in range(n):
		var p: Vector2 = base[i]["p"]
		var nn: Vector2 = base[i]["n"]
		var s := float(i) * 5.0
		var off := 4.0 * sin(s * 0.055) + 2.0 * sin(s * 0.131 + 1.1)
		tmp.append(p + nn * off)
	return tmp


func _catmull(ctrl: Array, passo: float) -> Array:
	var pts: Array = []
	var nc := ctrl.size()
	for i in range(nc - 1):
		var p0: Vector2 = ctrl[maxi(i - 1, 0)]
		var p1: Vector2 = ctrl[i]
		var p2: Vector2 = ctrl[i + 1]
		var p3: Vector2 = ctrl[mini(i + 2, nc - 1)]
		var lung := (p2 - p1).length()
		var passi := int(maxf(2.0, roundf(lung / passo)))
		for k in range(passi):
			var t := float(k) / float(passi)
			var t2 := t * t
			var t3 := t2 * t
			var q := 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
			pts.append(q)
	pts.append(ctrl[nc - 1])
	return pts


func _costruisci_fiume_anello() -> void:
	var centri := _centri_anello()
	_indici_ponti = []
	for passaggio in PASSAGGI_FIUME:
		var pp: Vector2 = passaggio
		var migliore := 0
		var md := 1.0e12
		for i in range(centri.size()):
			var c: Vector2 = centri[i]
			var d := c.distance_squared_to(pp)
			if d < md:
				md = d
				migliore = i
		_indici_ponti.append(migliore)
	# Il fiume si restringe dolcemente attorno al ponte antico est: il modello
	# 3D (due tronconi di legno e pietra) lo attraversa con proporzioni fedeli
	# all'immagine e il varco centrale resta sopra l'acqua.
	var restringi: Array = []
	if _indici_ponti.size() >= 2:
		restringi.append({"idx": int(_indici_ponti[1]), "w": 2.45, "raggio": 26.0})
	_costruisci_corso("FiumeAnello", centri, true, LARGHEZZA_BASE, LARGHEZZA_VAR, true, 1.0, restringi)


func _costruisci_tributari() -> void:
	var ctrl1: Array = [
		Vector2(165.0, 35.0), Vector2(195.0, 58.0), Vector2(220.0, 42.0), Vector2(248.0, 78.0),
		Vector2(278.0, 66.0), Vector2(305.0, 102.0), Vector2(338.0, 92.0),
	]
	var ctrl2: Array = [
		Vector2(-165.0, -42.0), Vector2(-196.0, -64.0), Vector2(-222.0, -48.0), Vector2(-250.0, -86.0),
		Vector2(-282.0, -72.0), Vector2(-308.0, -112.0), Vector2(-340.0, -104.0),
	]
	_costruisci_corso("FiumeEst", _catmull(ctrl1, 5.0), false, 4.8, 1.3, true, 0.7)
	_costruisci_corso("FiumeOvest", _catmull(ctrl2, 5.0), false, 4.8, 1.3, true, 0.7)


func _add_v(st: SurfaceTool, pos: Vector3, uv: Vector2, col: Color = Color.WHITE) -> void:
	st.set_normal(Vector3.UP)
	st.set_uv(uv)
	st.set_color(col)
	st.add_vertex(pos)


func _costruisci_corso(nome: String, centri: Array, chiuso: bool, base_w: float, var_w: float, collisione: bool, densita: float, restringi: Array = []) -> void:
	var n := centri.size()
	if n < 3:
		return
	var s_arr: Array = []
	var s := 0.0
	for i in range(n):
		if i > 0:
			s += (centri[i] - centri[i - 1]).length()
		s_arr.append(s)
	var s_perimetro := s
	if chiuso and n > 1:
		s_perimetro += (centri[0] - centri[n - 1]).length()
	var dati: Array = []
	for i in range(n):
		var p: Vector2 = centri[i]
		var prev: Vector2 = centri[(i - 1 + n) % n] if chiuso else centri[maxi(i - 1, 0)]
		var nxt: Vector2 = centri[(i + 1) % n] if chiuso else centri[mini(i + 1, n - 1)]
		var tan := (nxt - prev).normalized()
		var nor := Vector2(tan.y, -tan.x)
		var s_i: float = float(s_arr[i])
		var w := base_w + var_w * (0.7 * sin(s_i * 0.041 + 0.6) + 0.35 * sin(s_i * 0.097 + 2.1) + 0.25 * sin(s_i * 0.23 + 0.3))
		for r_v in restringi:
			var r: Dictionary = r_v
			var ri: int = int(r.get("idx", -1))
			if ri < 0 or ri >= n:
				continue
			var sr: float = float(s_arr[ri])
			var ds := absf(s_i - sr)
			if chiuso:
				ds = minf(ds, absf(s_perimetro - ds))
			var raggio: float = float(r.get("raggio", 20.0))
			if ds < raggio:
				var k := 1.0 - smoothstep(raggio * 0.45, raggio, ds)
				w = lerpf(w, float(r.get("w", w)), k)
		w = maxf(w, 1.0)
		dati.append({"p": p, "n": nor, "w": w, "s": s_i, "t": tan})
	var n_seg := n if chiuso else n - 1
	var st_a := SurfaceTool.new()
	st_a.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_s := SurfaceTool.new()
	st_s.begin(Mesh.PRIMITIVE_TRIANGLES)

	# ---- acqua
	for i in range(n_seg):
		var d0: Dictionary = dati[i]
		var d1: Dictionary = dati[(i + 1) % n]
		var p0: Vector2 = d0["p"]
		var p1: Vector2 = d1["p"]
		var nn0: Vector2 = d0["n"]
		var nn1: Vector2 = d1["n"]
		var w0: float = float(d0["w"]) + 0.8
		var w1: float = float(d1["w"]) + 0.8
		var v0: float = float(d0["s"]) / 9.0
		var v1: float = float(d1["s"]) / 9.0
		if chiuso and i == n_seg - 1:
			v1 = s / 9.0 + 0.55
		var l0 := p0 - nn0 * w0
		var r0 := p0 + nn0 * w0
		var l1 := p1 - nn1 * w1
		var r1 := p1 + nn1 * w1
		var L0 := Vector3(l0.x, ACQUA_Y, l0.y)
		var R0 := Vector3(r0.x, ACQUA_Y, r0.y)
		var L1 := Vector3(l1.x, ACQUA_Y, l1.y)
		var R1 := Vector3(r1.x, ACQUA_Y, r1.y)
		_add_v(st_a, L0, Vector2(0.0, v0))
		_add_v(st_a, R0, Vector2(1.0, v0))
		_add_v(st_a, R1, Vector2(1.0, v1))
		_add_v(st_a, L0, Vector2(0.0, v0))
		_add_v(st_a, R1, Vector2(1.0, v1))
		_add_v(st_a, L1, Vector2(0.0, v1))

	# ---- sponde (profilo: bordo acqua, ciglio, scarpata, prato)
	var offs: Array[float] = [0.35, 1.5, 3.6, 7.2]
	var alts: Array[float] = [0.058, 0.068, 0.040, 0.006]
	var cols: Array[Color] = [
		Color(0.40, 0.37, 0.32), Color(0.80, 0.75, 0.64),
		Color(0.70, 0.67, 0.55), Color(0.48, 0.58, 0.36),
	]
	for lato in [-1.0, 1.0]:
		var sg: float = float(lato)
		for k in range(offs.size() - 1):
			for i in range(n_seg):
				var d0: Dictionary = dati[i]
				var d1: Dictionary = dati[(i + 1) % n]
				var p0: Vector2 = d0["p"]
				var p1: Vector2 = d1["p"]
				var nn0: Vector2 = d0["n"]
				var nn1: Vector2 = d1["n"]
				var w0: float = float(d0["w"])
				var w1: float = float(d1["w"])
				var s0: float = float(d0["s"])
				var s1: float = float(d1["s"])
				if chiuso and i == n_seg - 1:
					s1 = s + 0.55
				var o0: float = offs[k]
				var o1: float = offs[k + 1]
				var q0 := p0 + nn0 * sg * (w0 + o0)
				var q1 := p1 + nn1 * sg * (w1 + o0)
				var q2 := p1 + nn1 * sg * (w1 + o1)
				var q3 := p0 + nn0 * sg * (w0 + o1)
				var a0 := Vector3(q0.x, alts[k], q0.y)
				var a1 := Vector3(q1.x, alts[k], q1.y)
				var b1 := Vector3(q2.x, alts[k + 1], q2.y)
				var b0 := Vector3(q3.x, alts[k + 1], q3.y)
				var u0: float = o0 / TERRA_Y_SCALA
				var u1: float = o1 / TERRA_Y_SCALA
				var cv0: float = s0 / TERRA_Y_SCALA
				var cv1: float = s1 / TERRA_Y_SCALA
				var c0: Color = cols[k]
				var c1: Color = cols[k + 1]
				if sg > 0.0:
					# lato esterno: ordine invertito per avere la faccia rivolta in alto
					_add_v(st_s, a0, Vector2(u0, cv0), c0)
					_add_v(st_s, b1, Vector2(u1, cv1), c1)
					_add_v(st_s, a1, Vector2(u0, cv1), c0)
					_add_v(st_s, a0, Vector2(u0, cv0), c0)
					_add_v(st_s, b0, Vector2(u1, cv0), c1)
					_add_v(st_s, b1, Vector2(u1, cv1), c1)
				else:
					_add_v(st_s, a0, Vector2(u0, cv0), c0)
					_add_v(st_s, a1, Vector2(u0, cv1), c0)
					_add_v(st_s, b1, Vector2(u1, cv1), c1)
					_add_v(st_s, a0, Vector2(u0, cv0), c0)
					_add_v(st_s, b1, Vector2(u1, cv1), c1)
					_add_v(st_s, b0, Vector2(u1, cv0), c1)

	var mi_a := MeshInstance3D.new()
	mi_a.name = nome + "_Acqua"
	mi_a.mesh = st_a.commit()
	mi_a.material_override = _mat_fiume
	mi_a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi_a)
	var mi_s := MeshInstance3D.new()
	mi_s.name = nome + "_Sponde"
	mi_s.mesh = st_s.commit()
	mi_s.material_override = _mat_sponda
	mi_s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi_s)

	# ---- barriera invisibile sul corso (layer 2: blocca il player, non la telecamera)
	if collisione:
		if chiuso:
			# un box centrato su ogni punto dell'anello, con varco ampio ai ponti
			# (i box vicini sono larghi e inclinati: saltare anche i due adiacenti)
			var salta := {}
			for idx in _indici_ponti:
				salta[int(idx)] = true
				salta[(int(idx) - 1 + n) % n] = true
				salta[(int(idx) + 1) % n] = true
			for i in range(n):
				if salta.has(i):
					continue
				var d0: Dictionary = dati[i]
				var p0: Vector2 = d0["p"]
				var tan0: Vector2 = d0["t"]
				var w0: float = float(d0["w"])
				var ip := (i - 1 + n) % n
				var inx := (i + 1) % n
				var pprev: Vector2 = dati[ip]["p"]
				var pnext: Vector2 = dati[inx]["p"]
				var lun := (pprev.distance_to(p0) + pnext.distance_to(p0)) * 0.5 * 1.18
				var forma := BoxShape3D.new()
				forma.size = Vector3(lun, 2.4, (w0 + 7.6) * 2.0)
				var col := CollisionShape3D.new()
				col.shape = forma
				col.position = Vector3(p0.x, 1.2, p0.y)
				col.rotation.y = atan2(-tan0.y, tan0.x)
				_fisica.add_child(col)
		else:
			var passo_col := 3
			var i := 0
			while i < n:
				var j := (i + passo_col) % n
				if i + passo_col >= n:
					break
				var d0: Dictionary = dati[i]
				var d1: Dictionary = dati[j]
				var p0: Vector2 = d0["p"]
				var p1: Vector2 = d1["p"]
				var mid := (p0 + p1) * 0.5
				var tan0: Vector2 = d0["t"]
				var lun := (p1 - p0).length() + 1.6
				var wmax := maxf(float(d0["w"]), float(d1["w"]))
				var forma := BoxShape3D.new()
				forma.size = Vector3(lun, 2.4, (wmax + 7.6) * 2.0)
				var col := CollisionShape3D.new()
				col.shape = forma
				col.position = Vector3(mid.x, 1.2, mid.y)
				col.rotation.y = atan2(-tan0.y, tan0.x)
				_fisica.add_child(col)
				i += passo_col
	_corsi.append({"dati": dati, "chiuso": chiuso, "densita": densita, "nome": nome})


# ================================================================ ponti di legno
func _ponte_box_st(st: SurfaceTool, centro: Vector3, dim: Vector3, rx: float, col: Color) -> void:
	var bx := Basis(Vector3(1.0, 0.0, 0.0), rx)
	var hx := dim.x * 0.5
	var hy := dim.y * 0.5
	var hz := dim.z * 0.5
	var facce := [
		[Vector3(0, 1, 0), [Vector3(-hx, hy, -hz), Vector3(hx, hy, -hz), Vector3(hx, hy, hz), Vector3(-hx, hy, hz)]],
		[Vector3(0, -1, 0), [Vector3(-hx, -hy, hz), Vector3(hx, -hy, hz), Vector3(hx, -hy, -hz), Vector3(-hx, -hy, -hz)]],
		[Vector3(0, 0, 1), [Vector3(-hx, -hy, hz), Vector3(hx, -hy, hz), Vector3(hx, hy, hz), Vector3(-hx, hy, hz)]],
		[Vector3(0, 0, -1), [Vector3(hx, -hy, -hz), Vector3(-hx, -hy, -hz), Vector3(-hx, hy, -hz), Vector3(hx, hy, -hz)]],
		[Vector3(1, 0, 0), [Vector3(hx, -hy, hz), Vector3(hx, -hy, -hz), Vector3(hx, hy, -hz), Vector3(hx, hy, hz)]],
		[Vector3(-1, 0, 0), [Vector3(-hx, -hy, -hz), Vector3(-hx, -hy, hz), Vector3(-hx, hy, hz), Vector3(-hx, hy, -hz)]],
	]
	for f in facce:
		var n: Vector3 = f[0]
		var pts: Array = f[1]
		var p0: Vector3 = centro + bx * (pts[0] as Vector3)
		var p1: Vector3 = centro + bx * (pts[1] as Vector3)
		var p2: Vector3 = centro + bx * (pts[2] as Vector3)
		var p3: Vector3 = centro + bx * (pts[3] as Vector3)
		var nn := (bx * n).normalized()
		for tri in [[p0, p1, p2], [p0, p2, p3]]:
			for v in tri:
				st.set_normal(nn)
				st.set_color(col)
				st.add_vertex(v as Vector3)


func _ponte_col(parent: Node3D, pos: Vector3, size: Vector3, rx: float = 0.0, layer: int = 1) -> void:
	var corpo := StaticBody3D.new()
	corpo.collision_layer = layer
	corpo.collision_mask = 0
	var forma := BoxShape3D.new()
	forma.size = size
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = pos
	col.rotation.x = rx
	corpo.add_child(col)
	parent.add_child(corpo)


func _costruisci_ponti() -> void:
	if _corsi.is_empty():
		return
	var dati: Array = _corsi[0]["dati"]
	if _mat_legno_ponte == null:
		_mat_legno_ponte = StandardMaterial3D.new()
		_mat_legno_ponte.vertex_color_use_as_albedo = true
		_mat_legno_ponte.roughness = 0.95
		_mat_legno_ponte.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ponti_info = []
	for k in range(_indici_ponti.size()):
		var idx: int = int(_indici_ponti[k])
		var d: Dictionary = dati[idx]
		var p: Vector2 = d["p"]
		var n: Vector2 = d["n"]
		var t: Vector2 = d["t"]
		var w: float = float(d["w"])
		var ponte := Node3D.new()
		ponte.name = "PonteLegno%d" % k
		ponte.position = Vector3(p.x, 0.0, p.y)
		ponte.rotation.y = atan2(n.x, n.y)
		add_child(ponte)
		if k == 1:
			_costruisci_ponte_antico(ponte, p, n, t, w)
			_ponti_info.append({
				"centro": p, "normale": n, "tangente": t, "w": w,
				"inizio": p - n * _ponte_antico_L_end, "fine": p + n * _ponte_antico_L_end, "quota": 0.66,
			})
			continue
		var L_flat := w + 2.2
		var L_tot := w + 9.0
		var H := 0.90
		var H_end := 0.03
		var ramp_run := L_tot - L_flat
		var rise := H - H_end
		var ang := atan2(rise, ramp_run)
		var ramp_len3 := sqrt(ramp_run * ramp_run + rise * rise)
		# Il ponte est verso il Monte Pulchiana e' antico e rotto al centro:
		# per attraversarlo serve la Tavola (PlankBridgeSlot).
		var ponte_rotto := k == 1
		var gap_half := 1.55
		var wood := Color(0.56, 0.40, 0.25)
		var wood_scuro := Color(0.32, 0.20, 0.11)
		if ponte_rotto:
			wood = Color(0.40, 0.31, 0.22)
			wood_scuro = Color(0.21, 0.16, 0.11)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		if not ponte_rotto:
			# assi del piano centrale (il ponte antico usa il modello 3D dedicato)
			var z := -L_flat + 0.16
			while z < L_flat:
				var variaz := 0.92 + 0.16 * absf(sin(z * 12.9898))
				var c := Color(wood.r * variaz, wood.g * variaz, wood.b * variaz)
				_ponte_box_st(st, Vector3(0.0, H - 0.04, z), Vector3(2.8, 0.08, 0.30), 0.0, c)
				z += 0.34
		# assi delle rampe
		for seg in [-1.0, 1.0]:
			var sg: float = seg
			var zr := L_flat + 0.17
			while zr < L_tot:
				var y := H - (zr - L_flat) * (rise / ramp_run) - 0.04
				var variaz := 0.92 + 0.16 * absf(sin(zr * 9.7 + sg))
				var c := Color(wood.r * variaz, wood.g * variaz, wood.b * variaz)
				var rx_r := sg * ang
				if ponte_rotto:
					c = c.darkened(0.12 + 0.12 * absf(sin(zr * 6.1 + sg)))
					if int(absf(round(zr * 100.0))) % 8 == 0:
						c = c.lerp(Color(0.23, 0.34, 0.17), 0.30)
					rx_r += 0.025 * sin(zr * 5.0 + sg)
				_ponte_box_st(st, Vector3(0.0, y, sg * zr), Vector3(2.8, 0.08, 0.30), rx_r, c)
				zr += 0.34
		# pali verticali e corrimano (solo rampe per il ponte antico)
		for lato in [-1.32, 1.32]:
			var xl: float = lato
			if not ponte_rotto:
				var zp := -L_flat + 0.15
				while zp <= L_flat:
					_ponte_box_st(st, Vector3(xl, H + 0.50, zp), Vector3(0.11, 1.10, 0.11), 0.0, wood_scuro)
					zp += 2.2
				_ponte_box_st(st, Vector3(xl, H + 1.02, 0.0), Vector3(0.10, 0.12, 2.0 * L_flat + 0.25), 0.0, wood_scuro)
				_ponte_box_st(st, Vector3(xl, H + 0.55, 0.0), Vector3(0.08, 0.10, 2.0 * L_flat + 0.15), 0.0, wood_scuro)
			for seg in [-1.0, 1.0]:
				var sg: float = seg
				var nrm := Vector3(0.0, cos(ang), sg * sin(ang))
				var zm := sg * (L_flat + ramp_run * 0.5)
				var ym := (H + H_end) * 0.5
				for dist_rail in [1.02, 0.55]:
					var cc: Vector3 = Vector3(xl, ym, zm) + nrm * float(dist_rail)
					_ponte_box_st(st, cc, Vector3(0.10, 0.12, ramp_len3 + 0.2), sg * ang, wood_scuro)
				for q in [2.2, 4.5]:
					if q < ramp_run:
						var zq: float = L_flat + q
						var yq: float = H - q * (rise / ramp_run)
						_ponte_box_st(st, Vector3(xl, yq + 0.50, sg * zq), Vector3(0.11, 1.05, 0.11), 0.0, wood_scuro)
		# piloni nell'acqua (il ponte antico ha i suoi piloni in pietra nel modello)
		if not ponte_rotto:
			for sx in [-0.95, 0.95]:
				for sz in [-w * 0.5, w * 0.5]:
					_ponte_box_st(st, Vector3(sx, 0.15, sz), Vector3(0.22, 1.15, 0.22), 0.0, wood_scuro)
		var mi := MeshInstance3D.new()
		mi.name = "StrutturaPonte"
		mi.mesh = st.commit()
		mi.material_override = _mat_legno_ponte
		ponte.add_child(mi)
		if ponte_rotto:
			# modello 3D del ponte antico spezzato (da immagine Desktop\oggetti2)
			var antico := PONTE_ANTICO.instantiate() as Node3D
			if antico != null:
				antico.name = "PonteAnticoModello"
				var larg_mod := 3.1
				var alt_mod := 2.35
				var lun_mod := 2.0 * L_flat
				# dimensioni normalizzate in Blender: X 0.4823, Y 0.3934, Z 1.0
				antico.scale = Vector3(larg_mod / 0.4823, alt_mod / 0.3934, lun_mod)
				antico.position = Vector3(0.0, H - alt_mod * 0.50, 0.0)
				for nodo in antico.find_children("*", "MeshInstance3D", true, false):
					var mi_a := nodo as MeshInstance3D
					if mi_a == null or mi_a.mesh == null:
						continue
					for si in range(mi_a.mesh.get_surface_count()):
						var mat_a := mi_a.get_active_material(si) as BaseMaterial3D
						if mat_a != null:
							var m2 := mat_a.duplicate() as BaseMaterial3D
							# texture del ponte antico piu' calda/scura sotto il sole
							m2.albedo_color = Color(0.50, 0.40, 0.30, 1.0)
							m2.metallic = 0.0
							m2.roughness = 0.95
							mi_a.set_surface_override_material(si, m2)
				ponte.add_child(antico)
		# collisioni: piano, rampe, sponde
		if ponte_rotto:
			var seg_len := L_flat - gap_half
			for seg in [-1.0, 1.0]:
				var sg: float = seg
				_ponte_col(ponte, Vector3(0.0, H - 0.10, sg * (gap_half + seg_len * 0.5)), Vector3(2.8, 0.2, seg_len))
		else:
			_ponte_col(ponte, Vector3(0.0, H - 0.10, 0.0), Vector3(2.8, 0.2, 2.0 * L_flat))
		for lato in [-1.34, 1.34]:
			if ponte_rotto:
				var seg_len2 := L_flat - gap_half
				for seg in [-1.0, 1.0]:
					var sg: float = seg
					if float(lato) < 0.0 and sg < 0.0:
						continue
					_ponte_col(ponte, Vector3(float(lato), H + 0.55, sg * (gap_half + seg_len2 * 0.5)), Vector3(0.12, 1.1, seg_len2 + 0.15))
			else:
				_ponte_col(ponte, Vector3(float(lato), H + 0.55, 0.0), Vector3(0.12, 1.1, 2.0 * L_flat + 0.3))
		for seg in [-1.0, 1.0]:
			var sg: float = seg
			var nrm := Vector3(0.0, cos(ang), sg * sin(ang))
			var zm := sg * (L_flat + ramp_run * 0.5)
			var ym := (H + H_end) * 0.5
			_ponte_col(ponte, Vector3(0.0, ym, zm) - nrm * 0.10, Vector3(2.8, 0.2, ramp_len3), sg * ang)
			for lato in [-1.34, 1.34]:
				var cc: Vector3 = Vector3(float(lato), ym, zm) + nrm * 0.55
				_ponte_col(ponte, cc, Vector3(0.12, 1.1, ramp_len3 + 0.2), sg * ang)
		if ponte_rotto:
			# punto in cui posare la Tavola per chiudere il varco centrale
			var slot := PlankBridgeSlot.new()
			slot.name = "SlotTavolaPonte"
			slot.plank_scene = PLANK_SCENE
			slot.bridge_size = Vector3(1.35, 0.10, 3.6)
			slot.bridge_y_offset = 0.02
			slot.reward_xp = 100
			slot.position = Vector3(0.0, H - 0.04, 0.0)
			var cs_slot := CollisionShape3D.new()
			cs_slot.name = "Shape"
			var bs_slot := BoxShape3D.new()
			bs_slot.size = Vector3(2.2, 1.6, 5.2)
			cs_slot.shape = bs_slot
			cs_slot.position = Vector3(0.0, 0.55, 0.0)
			slot.add_child(cs_slot)
			ponte.add_child(slot)
		# barriere laterali invisibili (layer 2) per chiudere il varco della barriera fiume
		for lato in [-2.05, 2.05]:
			_ponte_col(ponte, Vector3(float(lato), 1.3, 0.0), Vector3(1.0, 2.6, 2.0 * (w + 10.0)), 0.0, 2)
		# tappano lo spazio tra le spallette e i box della barriera fiume ai lati del ponte
		for lato in [-3.9, 3.9]:
			_ponte_col(ponte, Vector3(float(lato), 1.3, 0.0), Vector3(4.8, 2.6, 2.0 * (w + 9.5)), 0.0, 2)
		var p_in := p - n * L_tot
		var p_out := p + n * L_tot
		_ponti_info.append({
			"centro": p, "normale": n, "tangente": t, "w": w,
			"inizio": p_in, "fine": p_out, "quota": H,
		})


func _costruisci_ponte_antico(ponte: Node3D, p: Vector2, n: Vector2, t: Vector2, w: float) -> void:
	# Ponte antico da immagine (Desktop\oggetti2): SOLO modello 3D diviso in due
	# tronconi, senza rampe procedurali e senza stiramenti: il GLB e' gia'
	# normalizzato in Blender alle proporzioni dell'immagine (larghezza 2,6 m,
	# altezza 2,05 m, ciascun troncone lungo 3,4 m; piano a 1,079 m dalla base).
	# In gioco i tronconi poggiano sulle rive (L_end 6,2 m), il piano e' a
	# H=0,66 m (si sale con un salto) e al centro c'e' un varco di 5,6 m che si
	# attraversa solo con la Tavola.
	var H := 0.66
	var gap_half := 2.8
	var half_len := 3.4
	var L_end := gap_half + half_len
	var quota_piano := 1.074
	_ponte_antico_centro = p
	_ponte_antico_n = n
	_ponte_antico_t = t
	_ponte_antico_w = w
	_ponte_antico_H = H
	_ponte_antico_gap_half = gap_half
	_ponte_antico_L_end = L_end
	_ponte_antico_attivo = true
	var antico := PONTE_ANTICO.instantiate() as Node3D
	antico.name = "PonteAnticoModello"
	ponte.add_child(antico)
	for nodo in antico.find_children("*", "MeshInstance3D", true, false):
		var mi := nodo as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		mi.scale = Vector3.ONE
		var nome := String(mi.name)
		if nome.contains("NegZ"):
			mi.position = Vector3(0.0, H - quota_piano, -(gap_half + half_len * 0.5))
		elif nome.contains("PosZ"):
			mi.position = Vector3(0.0, H - quota_piano, gap_half + half_len * 0.5)
		# si mantengono i materiali originali: pietra e legno restano riconoscibili
	# collisione solo sui due tronconi (niente rampe): piano a quota H
	for seg in [-1.0, 1.0]:
		var sg: float = seg
		_ponte_col(ponte, Vector3(0.0, H - 0.10, sg * (gap_half + half_len * 0.5)), Vector3(2.3, 0.20, half_len))
	# punto per posare la Tavola: il varco centrale e' largo 5,6 m, la tavola
	# (allungata) lo copre e collega i due tronconi.
	var slot := PlankBridgeSlot.new()
	slot.name = "SlotTavolaPonte"
	slot.plank_scene = PLANK_SCENE
	slot.bridge_size = Vector3(1.35, 0.10, 6.2)
	slot.bridge_y_offset = 0.02
	slot.reward_xp = 100
	slot.position = Vector3(0.0, H - 0.04, 0.0)
	var cs_slot := CollisionShape3D.new()
	cs_slot.name = "Shape"
	var bs_slot := BoxShape3D.new()
	bs_slot.size = Vector3(2.4, 2.4, 8.5)
	cs_slot.shape = bs_slot
	cs_slot.position = Vector3(0.0, 0.8, 0.0)
	slot.add_child(cs_slot)
	ponte.add_child(slot)
	_ponte_antico_slot = slot


func imposta_punto_ritorno_ponte(pos_xz: Vector2) -> void:
	# punto sicuro sul sentiero a 10 secondi di cammino dal ponte (3,6 m/s * 10 s = 36 m)
	_punto_ritorno_ponte = Vector3(pos_xz.x, 0.25, pos_xz.y)
	_ha_punto_ritorno_ponte = true


func _physics_process(delta: float) -> void:
	if _respawn_ponte_cd > 0.0:
		_respawn_ponte_cd -= delta
	if not _ponte_antico_attivo:
		return
	if _player_ponte == null or not is_instance_valid(_player_ponte):
		_player_ponte = get_tree().get_first_node_in_group("player") as Node3D
	if _player_ponte == null:
		return
	var pos := _player_ponte.global_position
	var d := Vector2(pos.x - _ponte_antico_centro.x, pos.z - _ponte_antico_centro.y)
	var lungo := absf(d.dot(_ponte_antico_n))
	var late := absf(d.dot(_ponte_antico_t))
	# caduto nell'acqua del fiume nel varco/ai piedi del ponte antico
	if _respawn_ponte_cd <= 0.0 and late <= _ponte_antico_lato_half and lungo <= _ponte_antico_acqua_half and pos.y < _ponte_antico_H - 0.38:
		_respawn_ponte_cd = 1.5
		var destinazione := _punto_ritorno_ponte
		if not _ha_punto_ritorno_ponte:
			# fallback: 36 m indietro lungo il lato villaggio del ponte
			var q := _ponte_antico_centro - _ponte_antico_n * (_ponte_antico_w + 7.6 + 36.0)
			destinazione = Vector3(q.x, 0.25, q.y)
		_player_ponte.global_position = destinazione
		if _player_ponte is CharacterBody3D:
			(_player_ponte as CharacterBody3D).velocity = Vector3.ZERO
		var dir := Vector3(_ponte_antico_centro.x - destinazione.x, 0.0, _ponte_antico_centro.y - destinazione.z)
		if dir.length() > 0.01:
			dir = dir.normalized()
			var yaw := atan2(-dir.x, -dir.z)
			_player_ponte.set("yaw", yaw)
			var piv := _player_ponte.get_node_or_null("CameraPivot") as Node3D
			if piv != null:
				piv.rotation.y = yaw
			var vis := _player_ponte.get_node_or_null("Visual") as Node3D
			if vis != null:
				vis.rotation.y = yaw
		if Ui != null:
			Ui.show_toast("Sei caduto nell'acqua! Torna al sentiero, a 10 secondi dal ponte.")


# ================================================================ vegetazione sulle rive
func _vicino_ponte(pos: Vector2, margine: float = 2.4) -> bool:
	# vero se il punto cade sopra un ponte o sulla sua rampa/accesso:
	# niente alberi, cespugli o massi in mezzo ai ponti di legno
	for info in _ponti_info:
		var c: Vector2 = info["centro"]
		var n: Vector2 = info["normale"]
		var t: Vector2 = info["tangente"]
		var w: float = float(info["w"])
		var d := pos - c
		var lungo := absf(d.dot(n))
		var perp := absf(d.dot(t))
		if perp <= 4.0 + margine and lungo <= w + 18.0 + margine:
			return true
	return false


func _piazza_modello(scena: PackedScene, x: float, z: float, scala: float, yaw: float, billboard: bool = false, y: float = 0.0) -> void:
	# lascia libere la zona del Monte Pulchiana visitabile e la fascia costiera
	if Vector2(x, z).distance_to(MONTE_CENTRO_XZ) < MONTE_RAGGIO_BASE + 6.0:
		return
	if z < -172.0:
		return
	if _vicino_ponte(Vector2(x, z), 2.4):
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


func _costruisci_vegetazione_rive() -> void:
	var conteggio := 0
	for corso in _corsi:
		var dati: Array = corso["dati"]
		var chiuso: bool = bool(corso["chiuso"])
		var dens: float = float(corso["densita"])
		var n := dati.size()
		var n_seg := n if chiuso else n - 1
		var nome: String = String(corso["nome"])
		# sassi piccoli e massi sui bordi
		for i in range(0, n_seg, maxi(1, int(roundf(2.0 / dens)))):
			var d: Dictionary = dati[i]
			var p: Vector2 = d["p"]
			var nn: Vector2 = d["n"]
			var w: float = float(d["w"])
			var sg := 1.0 if (i / 2) % 2 == 0 else -1.0
			var o := 0.8 + _rng.randf_range(0.0, 3.0)
			var pos := p + nn * sg * (w + o)
			var sc := _rng.randf_range(0.18, 0.42)
			_piazza_modello(ENV_SASSO, pos.x, pos.y, sc, _rng.randf_range(0.0, TAU), false, 0.02 + _rng.randf_range(0.0, 0.04))
			conteggio += 1
			if i % 6 == 0:
				var o2 := 2.0 + _rng.randf_range(0.0, 5.0)
				var pos2 := p + nn * (-sg) * (w + o2)
				if pos2.distance_to(p) < w + 7.0:
					_piazza_modello(ENV_SASSO, pos2.x, pos2.y, _rng.randf_range(0.15, 0.34), _rng.randf_range(0.0, TAU), false, 0.02)
		for i in range(0, n_seg, maxi(2, int(roundf(9.0 / dens)))):
			var d: Dictionary = dati[i]
			var p: Vector2 = d["p"]
			var nn: Vector2 = d["n"]
			var w: float = float(d["w"])
			var sg := -1.0 if (i / 5) % 2 == 0 else 1.0
			var o := 1.6 + _rng.randf_range(0.0, 4.0)
			var pos := p + nn * sg * (w + o)
			_piazza_modello(ENV_BOULDER, pos.x, pos.y, _rng.randf_range(0.45, 0.95), _rng.randf_range(0.0, TAU), false, 0.03)
		# felci e cespugli sulla riva interna (lato giocabile) e esterna
		for i in range(0, n_seg, maxi(1, int(roundf(2.2 / dens)))):
			var d: Dictionary = dati[i]
			var p: Vector2 = d["p"]
			var nn: Vector2 = d["n"]
			var w: float = float(d["w"])
			var lato := -1.0 if (i % 2 == 0) else 1.0
			var o := 1.8 + _rng.randf_range(0.0, 4.2)
			var pos := p + nn * lato * (w + o)
			var sc := _rng.randf_range(0.8, 1.35)
			if i % 3 == 0:
				_piazza_modello(ENV_FELCE, pos.x, pos.y, sc, _rng.randf_range(0.0, TAU), false, 0.04)
			else:
				_piazza_modello(ENV_CESPUGLIO, pos.x, pos.y, sc * 1.05, _rng.randf_range(0.0, TAU), false, 0.04)
		for i in range(0, n_seg, maxi(1, int(roundf(3.8 / dens)))):
			var d: Dictionary = dati[i]
			var p: Vector2 = d["p"]
			var nn: Vector2 = d["n"]
			var w: float = float(d["w"])
			var o := 3.2 + _rng.randf_range(0.0, 4.0)
			var pos := p + nn * (w + o)
			_piazza_modello(ENV_ARBUSTO, pos.x, pos.y, _rng.randf_range(0.9, 1.45), _rng.randf_range(0.0, TAU), false, 0.03)
		# alberi (billboard) sul lato esterno del corso, a gruppi e con dimensioni variabili
		for i in range(0, n_seg, maxi(1, int(roundf(4.5 / dens)))):
			var d: Dictionary = dati[i]
			var p: Vector2 = d["p"]
			var nn: Vector2 = d["n"]
			var w: float = float(d["w"])
			var quanti := 2 if (i / 5) % 3 == 0 else 1
			for k in range(quanti):
				var o := 8.0 + _rng.randf_range(0.0, 16.0)
				var pos := p + nn * (w + o) + Vector2(_rng.randf_range(-2.5, 2.5), _rng.randf_range(-2.5, 2.5))
				var sc := _rng.randf_range(1.0, 1.8)
				var scelta := _rng.randi_range(0, 3)
				if scelta == 0:
					_piazza_modello(ENV_PINO, pos.x, pos.y, sc, 0.0, true)
				elif scelta == 1:
					_piazza_modello(ENV_QUERCIA, pos.x, pos.y, sc * 0.9, 0.0, true)
				elif scelta == 2:
					_piazza_modello(ENV_ULIVO, pos.x, pos.y, sc * 0.95, 0.0, true)
				else:
					_piazza_modello(ENV_PINO, pos.x, pos.y, sc * 1.15, 0.0, true)


# ================================================================ montagne (quinte fotografiche)
func _interseca_monte(raggio: float, centro_gradi: float, arco_gradi: float) -> bool:
	for k in range(9):
		var a := deg_to_rad(centro_gradi - arco_gradi * 0.5 + arco_gradi * float(k) / 8.0)
		var p := Vector2(sin(a) * raggio, cos(a) * raggio)
		if p.distance_to(MONTE_CENTRO_XZ) < MONTE_RAGGIO_BASE + 9.0:
			return true
	return false


func _carta_montagna(tex: Texture2D, raggio: float, centro_gradi: float, arco_gradi: float, altezza: float, base_y: float, inverti: bool, foschia: float, tinta: Color, luminosita: float, priorita: int, _fade: float, controlla_monte: bool = true) -> void:
	if controlla_monte and _interseca_monte(raggio, centro_gradi, arco_gradi):
		return
	# settore sud lasciato aperto sul mare (orizzonte marino)
	if controlla_monte:
		for k in range(9):
			var a_sud := fposmod(centro_gradi - arco_gradi * 0.5 + arco_gradi * float(k) / 8.0, 360.0)
			if a_sud > 116.0 and a_sud < 244.0:
				return
	var a0 := deg_to_rad(centro_gradi - arco_gradi * 0.5)
	var a1 := deg_to_rad(centro_gradi + arco_gradi * 0.5)
	var segs := 14
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(segs):
		var t0 := float(i) / float(segs)
		var t1 := float(i + 1) / float(segs)
		var ang0 := lerpf(a0, a1, t0)
		var ang1 := lerpf(a0, a1, t1)
		var x0 := sin(ang0) * raggio
		var z0 := cos(ang0) * raggio
		var x1 := sin(ang1) * raggio
		var z1 := cos(ang1) * raggio
		var u0 := t0
		var u1 := t1
		if inverti:
			u0 = 1.0 - t0
			u1 = 1.0 - t1
		var b0 := Vector3(x0, base_y, z0)
		var b1 := Vector3(x1, base_y, z1)
		var c1 := Vector3(x1, base_y + altezza, z1)
		var c0 := Vector3(x0, base_y + altezza, z0)
		# triangoli (materiale non illuminato, cull_disabled)
		# nella texture Godot v=0 e' in cima (cielo/montagna), v=1 in basso (base)
		st.set_normal(Vector3(-x0, 0.0, -z0).normalized())
		st.set_uv(Vector2(u0, 1.0)); st.add_vertex(b0)
		st.set_normal(Vector3(-x1, 0.0, -z1).normalized())
		st.set_uv(Vector2(u1, 1.0)); st.add_vertex(b1)
		st.set_normal(Vector3(-x1, 0.0, -z1).normalized())
		st.set_uv(Vector2(u1, 0.0)); st.add_vertex(c1)
		st.set_normal(Vector3(-x0, 0.0, -z0).normalized())
		st.set_uv(Vector2(u0, 1.0)); st.add_vertex(b0)
		st.set_normal(Vector3(-x1, 0.0, -z1).normalized())
		st.set_uv(Vector2(u1, 0.0)); st.add_vertex(c1)
		st.set_normal(Vector3(-x0, 0.0, -z0).normalized())
		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(c0)
	var mat := ShaderMaterial.new()
	mat.shader = MONTAGNA_SHADER
	mat.set_shader_parameter("tex", tex)
	mat.set_shader_parameter("tinta", tinta)
	mat.set_shader_parameter("foschia", foschia)
	mat.set_shader_parameter("luminosita", luminosita)
	mat.render_priority = priorita
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _costruisci_montagne() -> void:
	# ---- fila lontana (raggio 320-332 m): piu' azzurra e sfumata
	for i in range(8):
		_carta_montagna(TEX_IN, 332.0, float(i) * 45.0 + 12.0, 58.0 + _rng.randf_range(-3.0, 3.0),
			76.0 + _rng.randf_range(-8.0, 14.0), -2.5, i % 2 == 1, 0.16, Color(0.96, 0.97, 1.0), 0.95, 0, 0.07)
	for i in range(7):
		_carta_montagna(TEX_FB, 326.0, float(i) * 51.4 + 36.0, 60.0 + _rng.randf_range(-4.0, 4.0),
			60.0 + _rng.randf_range(-6.0, 11.0), -2.5, i % 2 == 1, 0.12, Color(0.72, 0.84, 0.76), 0.88, 0, 0.07)
	for i in range(4):
		_carta_montagna(TEX_PICCO, 320.0, float(i) * 90.0 + 62.0, 27.0 + _rng.randf_range(-2.0, 3.0),
			112.0 + _rng.randf_range(-12.0, 16.0), -2.5, i % 2 == 1, 0.12, Color(0.98, 0.90, 0.82), 0.95, 0, 0.06)
	# ---- fila intermedia (raggio 264-272 m): meno foschia, colori piu' caldi
	for i in range(8):
		_carta_montagna(TEX_IN, 266.0, float(i) * 45.0 + 26.0, 52.0 + _rng.randf_range(-4.0, 4.0),
			54.0 + _rng.randf_range(-6.0, 12.0), -1.5, i % 2 == 0, 0.05, Color(1.03, 0.99, 0.92), 0.98, 1, 0.08)
	for i in range(8):
		_carta_montagna(TEX_FB, 270.0, float(i) * 45.0 + 4.0, 54.0 + _rng.randf_range(-4.0, 4.0),
			40.0 + _rng.randf_range(-5.0, 9.0), -1.5, i % 2 == 1, 0.06, Color(0.76, 0.86, 0.78), 0.90, 1, 0.08)
	for i in range(3):
		_carta_montagna(TEX_PICCO, 268.0, float(i) * 120.0 + 150.0, 21.0 + _rng.randf_range(-2.0, 2.0),
			80.0 + _rng.randf_range(-8.0, 10.0), -1.5, i % 2 == 1, 0.05, Color(1.02, 0.92, 0.82), 0.96, 1, 0.07)
	# ---- quinte di riempimento dietro il Monte Pulchiana visitabile (raggio 372-374 m)
	_carta_montagna(TEX_IN, 374.0, 22.0, 62.0, 96.0, -2.5, false, 0.16, Color(0.94, 0.97, 1.0), 0.95, -1, 0.07, false)
	_carta_montagna(TEX_IN, 374.0, 64.0, 56.0, 112.0, -2.5, true, 0.15, Color(0.98, 0.95, 0.90), 0.95, -1, 0.07, false)
	_carta_montagna(TEX_FB, 372.0, 94.0, 56.0, 76.0, -2.5, false, 0.14, Color(0.80, 0.88, 0.84), 0.92, -1, 0.07, false)
