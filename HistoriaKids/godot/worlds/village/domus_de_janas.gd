extends RefCounted

## Costruttore procedurale di Domus de Janas (tombe rupestri della Sardegna)
## ispirate alle foto di riferimento: rocce di granito/trachite con facciata
## scavata, portelli rettangolari o ad arco, nicchie ovali, camere interne
## visitabili o visibili dall'esterno, cornici e architravi in pietra.

const TEX_ROCCIA := preload("res://assets/textures/spiaggia/roccia_rosata.jpg")
const TEX_ROCCIA_NOR := preload("res://assets/textures/spiaggia/roccia_rosata_normal.jpg")
const TEX_ROCCIA_R := preload("res://assets/textures/spiaggia/roccia_rosata_rough.jpg")

const UV_SCALA := 0.42


static func costruisci(parent: Node3D, origine: Vector3, yaw: float, tipo: String) -> Node3D:
	var radice := Node3D.new()
	radice.name = "Domus_" + tipo
	radice.position = origine
	radice.rotation.y = yaw
	parent.add_child(radice)
	var corpo := StaticBody3D.new()
	corpo.name = "CollisioneDomus"
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	radice.add_child(corpo)
	match tipo:
		"inizio":
			_costruisci_inizio(radice, corpo)
		"venti":
			_costruisci_venti(radice, corpo)
		"quaranta":
			_costruisci_quaranta(radice, corpo)
		"alto":
			_costruisci_alto(radice, corpo)
		"basso":
			_costruisci_basso(radice, corpo)
		_:
			_costruisci_inizio(radice, corpo)
	return radice


# ================================================================ materiali e mesh
static func _mat(tinta: Color, tinta_emissione: Color = Color(0, 0, 0), energia: float = 0.0, normale: float = 1.15) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = TEX_ROCCIA
	m.albedo_color = tinta
	m.normal_enabled = true
	m.normal_texture = TEX_ROCCIA_NOR
	m.normal_scale = normale
	m.roughness_texture = TEX_ROCCIA_R
	m.roughness = 1.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if energia > 0.0:
		m.emission_enabled = true
		m.emission = tinta_emissione
		m.emission_energy_multiplier = energia
	return m


static func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _aggiungi_mesh(radice: Node3D, nome: String, st: SurfaceTool, mat: StandardMaterial3D) -> void:
	var mesh := st.commit()
	if mesh == null:
		return
	if mesh.get_surface_count() == 0:
		return
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.mesh = mesh
	mi.material_override = mat
	radice.add_child(mi)


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, ua: Vector2, ub: Vector2, uc: Vector2) -> void:
	st.set_normal(n)
	st.set_uv(ua)
	st.add_vertex(a)
	st.set_normal(n)
	st.set_uv(ub)
	st.add_vertex(b)
	st.set_normal(n)
	st.set_uv(uc)
	st.add_vertex(c)


static func _quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n: Vector3, u0: Vector2, u1: Vector2, u2: Vector2, u3: Vector2) -> void:
	# p0,p1,p2,p3 in senso antiorario visti dal lato della normale n.
	# Godot usa avvolgimento orario per le facce frontali: invertiamo l'ordine.
	_tri(st, p0, p2, p1, n, u0, u2, u1)
	_tri(st, p0, p3, p2, n, u0, u3, u2)


static func _quad_auto(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n: Vector3, scala: float = UV_SCALA, off: Vector2 = Vector2.ZERO) -> void:
	var u0: Vector2 = _uv_auto(p0, n, scala, off)
	var u1: Vector2 = _uv_auto(p1, n, scala, off)
	var u2: Vector2 = _uv_auto(p2, n, scala, off)
	var u3: Vector2 = _uv_auto(p3, n, scala, off)
	_quad(st, p0, p1, p2, p3, n, u0, u1, u2, u3)


static func _uv_auto(p: Vector3, n: Vector3, scala: float, off: Vector2) -> Vector2:
	if absf(n.z) >= absf(n.x) and absf(n.z) >= absf(n.y):
		return Vector2(p.x * scala + off.x, p.y * scala + off.y)
	if absf(n.x) >= absf(n.y):
		return Vector2(p.z * scala + off.x, p.y * scala + off.y)
	return Vector2(p.x * scala + off.x, p.z * scala + off.y)


static func _box(st: SurfaceTool, centro: Vector3, size: Vector3, scala: float = UV_SCALA) -> void:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	var cx := centro.x
	var cy := centro.y
	var cz := centro.z
	var off := Vector2(cx * scala, cy * scala + cz * scala)
	# +Z
	_quad_auto(st, Vector3(cx - hx, cy - hy, cz + hz), Vector3(cx + hx, cy - hy, cz + hz), Vector3(cx + hx, cy + hy, cz + hz), Vector3(cx - hx, cy + hy, cz + hz), Vector3(0, 0, 1), scala, off)
	# -Z
	_quad_auto(st, Vector3(cx + hx, cy - hy, cz - hz), Vector3(cx - hx, cy - hy, cz - hz), Vector3(cx - hx, cy + hy, cz - hz), Vector3(cx + hx, cy + hy, cz - hz), Vector3(0, 0, -1), scala, off)
	# +X
	_quad_auto(st, Vector3(cx + hx, cy - hy, cz + hz), Vector3(cx + hx, cy - hy, cz - hz), Vector3(cx + hx, cy + hy, cz - hz), Vector3(cx + hx, cy + hy, cz + hz), Vector3(1, 0, 0), scala, off)
	# -X
	_quad_auto(st, Vector3(cx - hx, cy - hy, cz - hz), Vector3(cx - hx, cy - hy, cz + hz), Vector3(cx - hx, cy + hy, cz + hz), Vector3(cx - hx, cy + hy, cz - hz), Vector3(-1, 0, 0), scala, off)
	# +Y
	_quad_auto(st, Vector3(cx - hx, cy + hy, cz + hz), Vector3(cx + hx, cy + hy, cz + hz), Vector3(cx + hx, cy + hy, cz - hz), Vector3(cx - hx, cy + hy, cz - hz), Vector3(0, 1, 0), scala, off)
	# -Y
	_quad_auto(st, Vector3(cx - hx, cy - hy, cz - hz), Vector3(cx + hx, cy - hy, cz - hz), Vector3(cx + hx, cy - hy, cz + hz), Vector3(cx - hx, cy - hy, cz + hz), Vector3(0, -1, 0), scala, off)


static func _masso(st: SurfaceTool, centro: Vector3, raggi: Vector3, seme: int, yaw: float = 0.0, fondo: float = 0.42, anelli: int = 9, seg: int = 15) -> void:
	# masso tondeggiante dello stesso stile delle rocce del monte, fuso in un unico SurfaceTool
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
			var nz := 0.19 * sin(dx * 3.1 + sx) * cos(dz * 2.7 - sx * 0.4)
			nz += 0.13 * sin(sl * 4.2 + sx * 1.6) * cos(dx * 3.6 - dz * 2.2 + sx * 0.8)
			nz += 0.075 * sin(dx * 6.8 + sl * 5.2 + sx * 2.2) * sin(dz * 6.1 - sx * 1.1)
			nz += 0.045 * sin((dx + dz) * 8.5 + sl * 5.7 + sx)
			var r := 1.0 + nz
			var p := Vector3(dx * raggi.x * r, sl * raggi.y * r, dz * raggi.z * r)
			var bf := -raggi.y * fondo
			if p.y < bf:
				p.y = bf + (p.y - bf) * 0.10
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
			var nn := (nrm[idx] as Vector3).normalized()
			if nn == Vector3.ZERO:
				nn = Vector3.UP
			nrm[idx] = nn
		nrm[j * riga + seg] = nrm[j * riga]
	var rot := Basis(Vector3.UP, yaw)
	for tri in tris:
		for k in tri:
			var idx := int(k)
			var p: Vector3 = pos[idx]
			var nn: Vector3 = nrm[idx]
			st.set_normal(rot * nn)
			st.set_uv(uvs[idx])
			st.add_vertex(centro + rot * p)


# ================================================================ aperture
static func _rect(x0: float, x1: float, y0: float, y1: float, walk: bool = false, profondita: float = 0.0) -> Dictionary:
	return {"tipo": "rect", "x0": x0, "x1": x1, "y0": y0, "y1": y1, "walk": walk, "prof": profondita}


static func _arco(x0: float, x1: float, y0: float, y1: float, walk: bool = false, profondita: float = 0.0) -> Dictionary:
	return {"tipo": "arco", "x0": x0, "x1": x1, "y0": y0, "y1": y1, "walk": walk, "prof": profondita}


static func _ellisse(cx: float, cy: float, rx: float, ry: float, profondita: float = 1.4) -> Dictionary:
	return {"tipo": "ellisse", "cx": cx, "cy": cy, "rx": rx, "ry": ry, "walk": false, "prof": profondita}


static func _intervallo(ap: Dictionary, y: float) -> Array:
	var tipo: String = String(ap["tipo"])
	if tipo == "rect" or tipo == "arco":
		var x0: float = float(ap["x0"])
		var x1: float = float(ap["x1"])
		var y0: float = float(ap["y0"])
		var y1: float = float(ap["y1"])
		if y < y0 or y > y1:
			return []
		if tipo == "rect":
			return [x0, x1]
		var r := (x1 - x0) * 0.5
		var ys := y1 - r
		if y <= ys:
			return [x0, x1]
		var dy := y - ys
		if dy >= r:
			return []
		var hw := sqrt(maxf(0.0, r * r - dy * dy))
		var xc := (x0 + x1) * 0.5
		return [xc - hw, xc + hw]
	if tipo == "ellisse":
		var cx: float = float(ap["cx"])
		var cy: float = float(ap["cy"])
		var rx: float = float(ap["rx"])
		var ry: float = float(ap["ry"])
		if absf(y - cy) >= ry:
			return []
		var q := (y - cy) / ry
		var hw2 := rx * sqrt(maxf(0.0, 1.0 - q * q))
		return [cx - hw2, cx + hw2]
	return []


static func _limiti_apertura(ap: Dictionary) -> Dictionary:
	var tipo: String = String(ap["tipo"])
	if tipo == "ellisse":
		var cx: float = float(ap["cx"])
		var cy: float = float(ap["cy"])
		var rx: float = float(ap["rx"])
		var ry: float = float(ap["ry"])
		return {"x0": cx - rx, "x1": cx + rx, "y0": cy - ry, "y1": cy + ry}
	return {"x0": float(ap["x0"]), "x1": float(ap["x1"]), "y0": float(ap["y0"]), "y1": float(ap["y1"])}


static func _facciata(st: SurfaceTool, larghezza: float, altezza: float, spessore: float, aperture: Array) -> void:
	# muro frontale a griglia di righe: ogni riga lascia il vuoto delle aperture
	var dy := 0.07
	var hw := larghezza * 0.5
	# zoccolo interrato per non lasciare fessure sul terreno
	var base_y := -0.35
	_quad_auto(st, Vector3(-hw, base_y, 0), Vector3(hw, base_y, 0), Vector3(hw, 0, 0), Vector3(-hw, 0, 0), Vector3(0, 0, 1))
	var y := 0.0
	while y < altezza - 0.001:
		var ya := y
		var yb := minf(y + dy, altezza)
		var ym := (ya + yb) * 0.5
		var buchi: Array = []
		for ap in aperture:
			var rng: Array = _intervallo(ap, ym)
			if rng.size() == 2:
				buchi.append([float(rng[0]), float(rng[1])])
		# unisci i buchi
		buchi.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		var uniti: Array = []
		for b in buchi:
			if uniti.is_empty():
				uniti.append([float(b[0]), float(b[1])])
			else:
				var last: Array = uniti[uniti.size() - 1]
				if float(b[0]) <= float(last[1]) + 0.001:
					last[1] = maxf(float(last[1]), float(b[1]))
				else:
					uniti.append([float(b[0]), float(b[1])])
		# intervalli di muro = complemento
		var cursore := -hw
		for u in uniti:
			var xa: float = float(u[0])
			var xb: float = float(u[1])
			if xa > cursore + 0.002:
				_quad_auto(st, Vector3(cursore, ya, 0), Vector3(xa, ya, 0), Vector3(xa, yb, 0), Vector3(cursore, yb, 0), Vector3(0, 0, 1))
			cursore = maxf(cursore, xb)
		if cursore < hw - 0.002:
			_quad_auto(st, Vector3(cursore, ya, 0), Vector3(hw, ya, 0), Vector3(hw, yb, 0), Vector3(cursore, yb, 0), Vector3(0, 0, 1))
		y = yb
	# bordo superiore e laterali dello spessore del muro
	_quad_auto(st, Vector3(-hw, altezza, 0), Vector3(hw, altezza, 0), Vector3(hw, altezza, -spessore), Vector3(-hw, altezza, -spessore), Vector3(0, 1, 0))
	_quad_auto(st, Vector3(-hw, 0, -spessore), Vector3(-hw, 0, 0), Vector3(-hw, altezza, 0), Vector3(-hw, altezza, -spessore), Vector3(-1, 0, 0))
	_quad_auto(st, Vector3(hw, 0, 0), Vector3(hw, 0, -spessore), Vector3(hw, altezza, -spessore), Vector3(hw, altezza, 0), Vector3(1, 0, 0))


static func _rivelazioni(st: SurfaceTool, ap: Dictionary, spessore: float) -> void:
	var lim: Dictionary = _limiti_apertura(ap)
	var ymin: float = float(lim["y0"])
	var ymax: float = float(lim["y1"])
	var dy := 0.07
	var y := ymin
	while y < ymax - 0.001:
		var ya := y
		var yb := minf(y + dy, ymax)
		var ym := (ya + yb) * 0.5
		var rng: Array = _intervallo(ap, ym)
		if rng.size() == 2:
			var xa: float = float(rng[0])
			var xb: float = float(rng[1])
			# spalla sinistra, normale +X (verso l'interno del varco)
			_quad(st, Vector3(xa, ya, 0), Vector3(xa, ya, -spessore), Vector3(xa, yb, -spessore), Vector3(xa, yb, 0), Vector3(1, 0, 0),
				Vector2(0, ya * 0.5), Vector2(-spessore * 0.5, ya * 0.5), Vector2(-spessore * 0.5, yb * 0.5), Vector2(0, yb * 0.5))
			# spalla destra, normale -X
			_quad(st, Vector3(xb, ya, -spessore), Vector3(xb, ya, 0), Vector3(xb, yb, 0), Vector3(xb, yb, -spessore), Vector3(-1, 0, 0),
				Vector2(-spessore * 0.5, ya * 0.5), Vector2(0, ya * 0.5), Vector2(0, yb * 0.5), Vector2(-spessore * 0.5, yb * 0.5))
		y = yb
	# davanzale e architrave per le aperture rettangolari
	var tipo: String = String(ap["tipo"])
	if tipo == "rect":
		var x0: float = float(ap["x0"])
		var x1: float = float(ap["x1"])
		var y0: float = float(ap["y0"])
		var y1: float = float(ap["y1"])
		_quad(st, Vector3(x0, y1, 0), Vector3(x0, y1, -spessore), Vector3(x1, y1, -spessore), Vector3(x1, y1, 0), Vector3(0, -1, 0),
			Vector2(x0 * 0.5, 0), Vector2(x0 * 0.5, -spessore * 0.5), Vector2(x1 * 0.5, -spessore * 0.5), Vector2(x1 * 0.5, 0))
		if y0 > 0.08:
			_quad(st, Vector3(x0, y0, 0), Vector3(x1, y0, 0), Vector3(x1, y0, -spessore), Vector3(x0, y0, -spessore), Vector3(0, 1, 0),
				Vector2(x0 * 0.5, 0), Vector2(x1 * 0.5, 0), Vector2(x1 * 0.5, -spessore * 0.5), Vector2(x0 * 0.5, -spessore * 0.5))


static func _camera(st: SurfaceTool, ap: Dictionary, spessore: float, profondita: float) -> Dictionary:
	# camera interna dietro l'apertura: pavimento, soffitto, pareti e fondo
	var lim: Dictionary = _limiti_apertura(ap)
	var x0: float = float(lim["x0"]) - 0.03
	var x1: float = float(lim["x1"]) + 0.03
	var y0: float = float(lim["y0"])
	var y1: float = float(lim["y1"]) + 0.02
	var yf := maxf(y0 + 0.03, 0.03)
	if y0 < 0.05:
		yf = 0.03
	var zf := -spessore + 0.005
	var zb := -maxf(profondita, spessore + 0.6)
	var uvs := 0.55
	# fondo (normale +Z)
	_quad_auto(st, Vector3(x0, yf, zb), Vector3(x1, yf, zb), Vector3(x1, y1, zb), Vector3(x0, y1, zb), Vector3(0, 0, 1), uvs)
	# parete sinistra (normale +X)
	_quad_auto(st, Vector3(x0, yf, zf), Vector3(x0, yf, zb), Vector3(x0, y1, zb), Vector3(x0, y1, zf), Vector3(1, 0, 0), uvs)
	# parete destra (normale -X)
	_quad_auto(st, Vector3(x1, yf, zb), Vector3(x1, yf, zf), Vector3(x1, y1, zf), Vector3(x1, y1, zb), Vector3(-1, 0, 0), uvs)
	# soffitto (normale -Y)
	_quad_auto(st, Vector3(x0, y1, zf), Vector3(x0, y1, zb), Vector3(x1, y1, zb), Vector3(x1, y1, zf), Vector3(0, -1, 0), uvs)
	# pavimento (normale +Y)
	_quad_auto(st, Vector3(x0, yf, zf), Vector3(x1, yf, zf), Vector3(x1, yf, zb), Vector3(x0, yf, zb), Vector3(0, 1, 0), uvs)
	return {"xl": x0, "xr": x1, "y": yf, "top": y1, "back": zb, "front": zf}


# ================================================================ collisioni
static func _coll_box(corpo: StaticBody3D, centro: Vector3, size: Vector3) -> void:
	var forma := BoxShape3D.new()
	forma.size = size
	var cs := CollisionShape3D.new()
	cs.shape = forma
	cs.position = centro
	corpo.add_child(cs)


static func _coll_cilindro(corpo: StaticBody3D, centro: Vector3, raggio: float, altezza: float) -> void:
	var forma := CylinderShape3D.new()
	forma.radius = raggio
	forma.height = altezza
	var cs := CollisionShape3D.new()
	cs.shape = forma
	cs.position = centro
	corpo.add_child(cs)


static func _coll_facciata(corpo: StaticBody3D, larghezza: float, altezza: float, spessore: float, aperture: Array) -> void:
	var hw := larghezza * 0.5
	var porte: Array = []
	for ap in aperture:
		if bool(ap["walk"]):
			var lim: Dictionary = _limiti_apertura(ap)
			porte.append(lim)
	porte.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["x0"]) < float(b["x0"]))
	var cur := -hw
	var zc := -spessore * 0.5
	for pt in porte:
		var x0: float = float(pt["x0"])
		var x1: float = float(pt["x1"])
		var y1: float = float(pt["y1"])
		if x0 > cur + 0.01:
			_coll_box(corpo, Vector3((cur + x0) * 0.5, altezza * 0.5, zc), Vector3(x0 - cur, altezza, spessore + 0.12))
		if y1 < altezza - 0.01:
			_coll_box(corpo, Vector3((x0 + x1) * 0.5, (y1 + altezza) * 0.5, zc), Vector3(x1 - x0, altezza - y1, spessore + 0.12))
		cur = maxf(cur, x1)
	if cur < hw - 0.01:
		_coll_box(corpo, Vector3((cur + hw) * 0.5, altezza * 0.5, zc), Vector3(hw - cur, altezza, spessore + 0.12))


static func _coll_camera(corpo: StaticBody3D, ap: Dictionary, cam: Dictionary, spessore: float) -> void:
	var xl: float = float(cam["xl"])
	var xr: float = float(cam["xr"])
	var top: float = float(cam["top"])
	var zb: float = float(cam["back"])
	var z_len := -zb
	var zc := zb * 0.5
	var hgt := top + 0.3
	# pareti laterali
	_coll_box(corpo, Vector3(xl - 0.12, hgt * 0.5, zc), Vector3(0.24, hgt + 0.4, z_len + 0.2))
	_coll_box(corpo, Vector3(xr + 0.12, hgt * 0.5, zc), Vector3(0.24, hgt + 0.4, z_len + 0.2))
	# fondo
	_coll_box(corpo, Vector3((xl + xr) * 0.5, hgt * 0.5, zb - 0.14), Vector3(xr - xl + 0.6, hgt + 0.4, 0.28))
	# soffitto
	_coll_box(corpo, Vector3((xl + xr) * 0.5, top + 0.12, zc), Vector3(xr - xl + 0.5, 0.24, z_len + 0.2))


static func _coll_massiccio(corpo: StaticBody3D, larghezza: float, altezza: float, profondita_max: float, spessore: float) -> void:
	# roccia piena dietro le camere e ai lati della facciata
	var hw := larghezza * 0.5
	var z_back_c := -(profondita_max + 2.2)
	_coll_box(corpo, Vector3(0, (altezza + 1.2) * 0.5, z_back_c), Vector3(larghezza + 5.0, altezza + 1.2, 4.4))
	_coll_box(corpo, Vector3(-hw - 1.4, (altezza + 0.6) * 0.5, -2.2), Vector3(2.8, altezza + 0.6, 5.2))
	_coll_box(corpo, Vector3(hw + 1.4, (altezza + 0.6) * 0.5, -2.2), Vector3(2.8, altezza + 0.6, 5.2))
	# sopra le camere
	_coll_box(corpo, Vector3(0, altezza + 1.0, -2.0), Vector3(larghezza + 4.0, 2.0, 5.0))


# ================================================================ tipologie
static func _costruisci_inizio(radice: Node3D, corpo: StaticBody3D) -> void:
	# "domus all'inizio": grande masso tondeggiante con portello ad arco,
	# circondato da massi e macchia come nella foto di riferimento
	var st_est := _st()
	var st_int := _st()
	var st_moss := _st()
	var W := 5.2
	var H := 2.9
	var spess := 0.46
	var ap := _arco(-0.68, 0.68, 0.0, 1.98, true, 2.5)
	var aperture: Array = [ap]
	_facciata(st_est, W, H, spess, aperture)
	_rivelazioni(st_est, ap, spess)
	var cam: Dictionary = _camera(st_int, ap, spess, 2.5)
	# massa principale dietro la camera
	_masso(st_est, Vector3(0.1, 1.7, -6.6), Vector3(3.9, 3.1, 2.6), 11, 0.3)
	# cupola e spalle che avvolgono la facciata
	_masso(st_est, Vector3(-2.8, 2.1, -1.15), Vector3(1.55, 1.65, 1.75), 12, 0.2)
	_masso(st_est, Vector3(2.85, 2.15, -1.15), Vector3(1.55, 1.65, 1.75), 13, 0.5)
	_masso(st_est, Vector3(0.1, 3.35, -1.35), Vector3(2.15, 1.05, 1.8), 14, 0.1)
	_masso(st_est, Vector3(-2.75, 0.9, -1.0), Vector3(1.35, 1.45, 1.8), 15, 0.7)
	_masso(st_est, Vector3(2.75, 0.9, -1.0), Vector3(1.35, 1.45, 1.8), 16, 0.4)
	_masso(st_est, Vector3(-3.0, 1.8, -3.2), Vector3(1.9, 1.9, 1.9), 17, 0.2)
	_masso(st_est, Vector3(3.0, 1.8, -3.2), Vector3(1.9, 1.9, 1.9), 18, 0.6)
	# massi vicini come nella foto
	_masso(st_est, Vector3(-4.7, 0.8, 1.3), Vector3(1.75, 1.35, 1.45), 19, 0.4)
	_masso(st_est, Vector3(-3.1, 0.55, 2.1), Vector3(1.15, 0.95, 1.05), 20, 1.1)
	_masso(st_est, Vector3(3.7, 0.6, 1.6), Vector3(1.5, 1.05, 1.25), 21, 0.9)
	_masso(st_moss, Vector3(-4.1, 1.75, 0.6), Vector3(0.85, 0.55, 0.85), 22, 0.3, 0.25)
	_masso(st_moss, Vector3(3.3, 1.25, 1.0), Vector3(0.75, 0.5, 0.75), 23, 0.8, 0.25)
	# citazioni visive
	var est := _mat(Color(0.68, 0.58, 0.48))
	var interno := _mat(Color(0.34, 0.28, 0.23))
	var moss := _mat(Color(0.36, 0.43, 0.25))
	_aggiungi_mesh(radice, "Roccia", st_est, est)
	_aggiungi_mesh(radice, "Interno", st_int, interno)
	_aggiungi_mesh(radice, "Muschio", st_moss, moss)
	_coll_facciata(corpo, W, H, spess, aperture)
	_coll_camera(corpo, ap, cam, spess)
	_coll_massiccio(corpo, W, H, 2.5, spess)
	_coll_cilindro(corpo, Vector3(-4.7, 0.8, 1.3), 1.35, 2.4)
	_coll_cilindro(corpo, Vector3(-3.1, 0.55, 2.1), 0.95, 1.6)
	_coll_cilindro(corpo, Vector3(3.7, 0.6, 1.6), 1.15, 1.7)


static func _costruisci_venti(radice: Node3D, corpo: StaticBody3D) -> void:
	# "domus dopo 20 secondi di percorso": parete di granito rosastro con
	# portale quadrato incorniciato e ampio vestibolo
	var st_est := _st()
	var st_cornice := _st()
	var st_int := _st()
	var W := 5.8
	var H := 3.35
	var spess := 0.48
	var ap := _rect(-0.82, 0.82, 0.0, 2.05, true, 2.7)
	var aperture: Array = [ap]
	_facciata(st_est, W, H, spess, aperture)
	_rivelazioni(st_est, ap, spess)
	var cam: Dictionary = _camera(st_int, ap, spess, 2.7)
	# cornice in pietra scavata attorno al portale
	_box(st_cornice, Vector3(-0.94, 1.02, 0.12), Vector3(0.24, 2.05, 0.32))
	_box(st_cornice, Vector3(0.94, 1.02, 0.12), Vector3(0.24, 2.05, 0.32))
	_box(st_cornice, Vector3(0.0, 2.15, 0.12), Vector3(2.12, 0.24, 0.32))
	_box(st_cornice, Vector3(0.0, 2.4, 0.16), Vector3(2.5, 0.22, 0.38))
	# grande parete-tondeggiante dietro e ai lati
	_masso(st_est, Vector3(0.0, 1.7, -7.0), Vector3(4.0, 3.0, 2.5), 31, 0.2)
	_masso(st_est, Vector3(-3.5, 2.45, -1.5), Vector3(1.85, 2.0, 1.85), 32, 0.3)
	_masso(st_est, Vector3(3.65, 1.65, -1.5), Vector3(1.95, 2.05, 1.85), 33, 0.6)
	_masso(st_est, Vector3(0.0, 3.85, -1.9), Vector3(3.0, 1.2, 1.8), 34, 0.1)
	_masso(st_est, Vector3(5.45, 0.8, -1.8), Vector3(2.1, 1.35, 2.0), 35, 0.8)
	_masso(st_est, Vector3(-5.2, 1.35, -2.0), Vector3(1.85, 1.75, 1.9), 36, 0.5)
	_masso(st_est, Vector3(-2.95, 0.62, -0.7), Vector3(1.25, 1.1, 1.45), 37, 0.2)
	_masso(st_est, Vector3(3.05, 0.55, -0.6), Vector3(1.2, 0.95, 1.4), 38, 0.7)
	_masso(st_est, Vector3(-0.2, -0.08, 1.2), Vector3(0.95, 0.32, 0.65), 39, 0.4, 0.2)
	var est := _mat(Color(0.74, 0.48, 0.34))
	var cornice := _mat(Color(0.82, 0.58, 0.42))
	var interno := _mat(Color(0.56, 0.42, 0.31), Color(0.6, 0.33, 0.16), 0.10)
	_aggiungi_mesh(radice, "Roccia", st_est, est)
	_aggiungi_mesh(radice, "Cornice", st_cornice, cornice)
	_aggiungi_mesh(radice, "Interno", st_int, interno)
	_coll_facciata(corpo, W, H, spess, aperture)
	_coll_camera(corpo, ap, cam, spess)
	_coll_massiccio(corpo, W, H, 2.7, spess)


static func _costruisci_quaranta(radice: Node3D, corpo: StaticBody3D) -> void:
	# "domus dopo 40 secondi di percorso": lungo masso muschioso con celle multiple,
	# alcune con interno caldo illuminato
	var st_est := _st()
	var st_moss := _st()
	var st_int := _st()
	var st_warm := _st()
	var W := 8.4
	var H := 2.75
	var spess := 0.45
	var ap_a := _ellisse(-3.25, 0.72, 0.34, 0.46, 1.3)
	var ap_b := _rect(-2.38, -1.56, 0.92, 1.72, false, 1.6)
	var ap_c := _rect(-0.88, 0.02, 0.92, 1.72, false, 1.6)
	var ap_d := _rect(1.16, 2.52, 0.04, 1.96, true, 2.8)
	var aperture: Array = [ap_a, ap_b, ap_c, ap_d]
	_facciata(st_est, W, H, spess, aperture)
	for ap in aperture:
		_rivelazioni(st_est, ap, spess)
	var cam_d: Dictionary = _camera(st_warm, ap_d, spess, 2.8)
	_camera(st_int, ap_a, spess, float(ap_a["prof"]))
	_camera(st_warm, ap_b, spess, float(ap_b["prof"]))
	_camera(st_warm, ap_c, spess, float(ap_c["prof"]))
	# lunga massa rocciosa
	_masso(st_est, Vector3(-2.6, 1.35, -6.5), Vector3(3.1, 1.75, 2.4), 41, 0.2)
	_masso(st_est, Vector3(0.2, 1.45, -6.8), Vector3(3.3, 1.9, 2.5), 42, 0.5)
	_masso(st_est, Vector3(2.9, 1.3, -6.5), Vector3(3.0, 1.75, 2.4), 43, 0.1)
	# cupole muschiose sopra e ai lati (dietro lo spessore del muro, sopra le aperture)
	_masso(st_moss, Vector3(-3.1, 2.85, -2.35), Vector3(2.0, 0.95, 1.4), 44, 0.3, 0.35)
	_masso(st_moss, Vector3(-0.9, 2.95, -2.4), Vector3(1.9, 1.0, 1.4), 45, 0.6, 0.35)
	_masso(st_moss, Vector3(1.4, 2.98, -2.4), Vector3(2.1, 1.02, 1.4), 46, 0.2, 0.35)
	_masso(st_moss, Vector3(3.5, 2.82, -2.35), Vector3(2.0, 0.95, 1.4), 47, 0.8, 0.35)
	_masso(st_est, Vector3(-4.45, 1.0, -1.35), Vector3(1.3, 1.45, 1.8), 48, 0.4)
	_masso(st_est, Vector3(4.45, 0.95, -1.35), Vector3(1.3, 1.4, 1.8), 49, 0.7)
	_masso(st_est, Vector3(-4.25, 0.5, 1.2), Vector3(1.25, 0.82, 1.05), 50, 0.2)
	_masso(st_moss, Vector3(-4.55, 0.82, 0.7), Vector3(0.75, 0.55, 0.75), 51, 0.5, 0.25)
	_masso(st_moss, Vector3(4.05, 0.55, 0.9), Vector3(0.85, 0.52, 0.8), 52, 0.3, 0.25)
	var est := _mat(Color(0.60, 0.56, 0.49))
	var moss := _mat(Color(0.38, 0.46, 0.24))
	var interno := _mat(Color(0.22, 0.18, 0.15))
	var warm := _mat(Color(0.50, 0.36, 0.25))
	_aggiungi_mesh(radice, "Roccia", st_est, est)
	_aggiungi_mesh(radice, "Muschio", st_moss, moss)
	_aggiungi_mesh(radice, "InternoScuro", st_int, interno)
	_aggiungi_mesh(radice, "InternoCaldo", st_warm, warm)
	# luci calde dentro le celle, come nella foto della necropoli illuminata
	var luce := OmniLight3D.new()
	luce.name = "LuceCaldaPortale"
	luce.position = Vector3(1.84, 1.2, -1.25)
	luce.light_color = Color(1.0, 0.56, 0.24)
	luce.light_energy = 1.7
	luce.omni_range = 4.6
	luce.shadow_enabled = false
	radice.add_child(luce)
	var luce2 := OmniLight3D.new()
	luce2.name = "LuceCaldaFinestra"
	luce2.position = Vector3(-0.43, 1.25, -1.15)
	luce2.light_color = Color(1.0, 0.58, 0.26)
	luce2.light_energy = 1.25
	luce2.omni_range = 3.0
	luce2.shadow_enabled = false
	radice.add_child(luce2)
	_coll_facciata(corpo, W, H, spess, aperture)
	_coll_camera(corpo, ap_d, cam_d, spess)
	_coll_massiccio(corpo, W, H, 2.8, spess)


static func _costruisci_alto(radice: Node3D, corpo: StaticBody3D) -> void:
	# "domus in alto nella roccia": portello ad arco alto su una parete verticale
	var st_est := _st()
	var st_cornice := _st()
	var st_int := _st()
	var W := 4.9
	var H := 5.2
	var spess := 0.46
	var ap := _arco(-0.56, 0.56, 1.72, 3.1, false, 1.5)
	var aperture: Array = [ap]
	_facciata(st_est, W, H, spess, aperture)
	_rivelazioni(st_est, ap, spess)
	_camera(st_int, ap, spess, 1.5)
	# cornice scavata e mensola sotto il portello
	_box(st_cornice, Vector3(-0.68, 2.4, 0.1), Vector3(0.2, 1.42, 0.24))
	_box(st_cornice, Vector3(0.68, 2.4, 0.1), Vector3(0.2, 1.42, 0.24))
	_box(st_cornice, Vector3(0.0, 3.12, 0.1), Vector3(1.56, 0.2, 0.24))
	_box(st_cornice, Vector3(0.0, 1.62, 0.16), Vector3(1.9, 0.18, 0.38))
	# parete verticale a lastroni
	_masso(st_est, Vector3(0.0, 2.6, -5.4), Vector3(3.3, 3.8, 2.3), 61, 0.2)
	_masso(st_est, Vector3(-2.85, 2.8, -1.9), Vector3(1.55, 3.35, 1.9), 62, 0.4)
	_masso(st_est, Vector3(2.85, 2.8, -1.9), Vector3(1.55, 3.4, 1.9), 63, 0.7)
	_masso(st_est, Vector3(0.0, 5.15, -2.1), Vector3(2.7, 1.55, 1.9), 64, 0.1)
	_masso(st_est, Vector3(-3.0, 4.1, -1.8), Vector3(1.55, 1.65, 1.75), 65, 0.3)
	_masso(st_est, Vector3(3.0, 4.2, -1.8), Vector3(1.55, 1.7, 1.75), 66, 0.6)
	_masso(st_est, Vector3(-2.95, 1.0, -1.4), Vector3(1.45, 1.6, 1.8), 67, 0.2)
	_masso(st_est, Vector3(2.95, 1.0, -1.4), Vector3(1.45, 1.6, 1.8), 68, 0.8)
	_masso(st_est, Vector3(0.0, 0.35, -1.15), Vector3(1.7, 0.85, 1.55), 69, 0.5)
	var est := _mat(Color(0.72, 0.60, 0.51))
	var cornice := _mat(Color(0.80, 0.68, 0.57))
	var interno := _mat(Color(0.30, 0.25, 0.21))
	_aggiungi_mesh(radice, "Roccia", st_est, est)
	_aggiungi_mesh(radice, "Cornice", st_cornice, cornice)
	_aggiungi_mesh(radice, "Interno", st_int, interno)
	# collisione piena (tomba alta, solo visibile)
	_coll_box(corpo, Vector3(0.0, H * 0.5, -1.9), Vector3(W, H, 4.2))
	_coll_box(corpo, Vector3(-3.4, 2.4, -1.6), Vector3(2.6, 4.8, 4.4))
	_coll_box(corpo, Vector3(3.4, 2.4, -1.6), Vector3(2.6, 4.8, 4.4))


static func _costruisci_basso(radice: Node3D, corpo: StaticBody3D) -> void:
	# "domus in basso": fronte roccioso largo con nicchie, ovali e grande portale
	var st_est := _st()
	var st_moss := _st()
	var st_int := _st()
	var W := 9.2
	var H := 3.1
	var spess := 0.46
	var ap_a := _ellisse(-3.95, 0.78, 0.34, 0.46, 1.2)
	var ap_b := _rect(-2.82, -1.42, 0.28, 1.42, false, 1.5)
	var ap_c := _ellisse(-0.55, 1.02, 0.52, 0.62, 1.5)
	var ap_d := _rect(0.66, 2.34, 0.04, 1.96, true, 2.4)
	var ap_e := _ellisse(3.32, 1.55, 0.4, 0.46, 1.2)
	var aperture: Array = [ap_a, ap_b, ap_c, ap_d, ap_e]
	_facciata(st_est, W, H, spess, aperture)
	for ap in aperture:
		_rivelazioni(st_est, ap, spess)
	var cam_d: Dictionary = _camera(st_int, ap_d, spess, 2.4)
	_camera(st_int, ap_a, spess, float(ap_a["prof"]))
	_camera(st_int, ap_b, spess, float(ap_b["prof"]))
	_camera(st_int, ap_c, spess, float(ap_c["prof"]))
	_camera(st_int, ap_e, spess, float(ap_e["prof"]))
	# massa lunga e bassa
	_masso(st_est, Vector3(-3.3, 1.35, -6.3), Vector3(3.2, 1.9, 2.4), 71, 0.2)
	_masso(st_est, Vector3(-0.3, 1.5, -6.7), Vector3(3.4, 2.0, 2.5), 72, 0.5)
	_masso(st_est, Vector3(2.9, 1.4, -6.3), Vector3(3.3, 1.9, 2.4), 73, 0.1)
	# cupole e lobi superiori (sopra le aperture)
	_masso(st_est, Vector3(-3.6, 3.35, -1.6), Vector3(2.2, 1.05, 1.5), 74, 0.3)
	_masso(st_est, Vector3(-1.2, 3.45, -1.65), Vector3(2.05, 1.08, 1.5), 75, 0.6)
	_masso(st_est, Vector3(1.4, 3.48, -1.65), Vector3(2.15, 1.08, 1.5), 76, 0.2)
	_masso(st_est, Vector3(3.8, 3.38, -1.6), Vector3(2.2, 1.05, 1.5), 77, 0.8)
	_masso(st_est, Vector3(-5.45, 1.15, -1.5), Vector3(1.35, 1.65, 1.85), 78, 0.3)
	_masso(st_est, Vector3(5.45, 1.15, -1.5), Vector3(1.35, 1.65, 1.85), 79, 0.7)
	# lastroni e muschio
	_masso(st_moss, Vector3(-3.9, 3.55, -2.25), Vector3(1.6, 0.58, 1.15), 80, 0.4, 0.25)
	_masso(st_moss, Vector3(3.5, 3.58, -2.25), Vector3(1.6, 0.58, 1.15), 81, 0.7, 0.25)
	_masso(st_moss, Vector3(-0.2, 3.75, -2.3), Vector3(1.8, 0.62, 1.2), 82, 0.2, 0.25)
	_masso(st_est, Vector3(-4.9, 0.32, 2.0), Vector3(1.15, 0.62, 0.95), 83, 0.4)
	_masso(st_moss, Vector3(-5.1, 0.55, 1.5), Vector3(0.85, 0.48, 0.8), 84, 0.6, 0.25)
	var est := _mat(Color(0.64, 0.57, 0.50))
	var moss := _mat(Color(0.36, 0.44, 0.24))
	var interno := _mat(Color(0.24, 0.20, 0.17))
	_aggiungi_mesh(radice, "Roccia", st_est, est)
	_aggiungi_mesh(radice, "Muschio", st_moss, moss)
	_aggiungi_mesh(radice, "InternoScuro", st_int, interno)
	_coll_facciata(corpo, W, H, spess, aperture)
	_coll_camera(corpo, ap_d, cam_d, spess)
	_coll_massiccio(corpo, W, H, 2.4, spess)
