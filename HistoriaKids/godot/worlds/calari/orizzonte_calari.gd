extends Node3D

## Orizzonte montuoso dell'area di Calari: stile fotografico della Sardegna
## (stesse texture) ma con shader e profili propri, diversi da Torres e
## Arborea: guglie piu' appuntite, creste sottili e 26 montagne disposte su
## tre file attorno a tutta l'area.

const MONTAGNA_SHADER := preload("res://worlds/calari/montagna_sfondo_calari.gdshader")
const TEX_PICCO := preload("res://assets/textures/landscape/montagna_picco.png")
const TEX_FB := preload("res://assets/textures/landscape/montagna_crinale_fb.png")
const TEX_IN := preload("res://assets/textures/landscape/montagna_crinale_in.png")

const CENTRO := Vector2(185.0, 380.0)


func _ready() -> void:
	_costruisci_montagne()


func _carta(tex: Texture2D, raggio: float, centro_gradi: float, arco_gradi: float,
		altezza: float, base_y: float, inverti: bool, foschia: float, tinta: Color,
		luminosita: float, priorita: int, picchi: float, fase: float, asimmetria: float,
		frattura: float, prof_altezza: float, forza_profilo: float = 1.0) -> void:
	var a0 := deg_to_rad(centro_gradi - arco_gradi * 0.5)
	var a1 := deg_to_rad(centro_gradi + arco_gradi * 0.5)
	var segs := 16
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(segs):
		var t0 := float(i) / float(segs)
		var t1 := float(i + 1) / float(segs)
		var ang0 := lerpf(a0, a1, t0)
		var ang1 := lerpf(a0, a1, t1)
		var x0 := CENTRO.x + sin(ang0) * raggio
		var z0 := CENTRO.y + cos(ang0) * raggio
		var x1 := CENTRO.x + sin(ang1) * raggio
		var z1 := CENTRO.y + cos(ang1) * raggio
		var u0 := t0
		var u1 := t1
		if inverti:
			u0 = 1.0 - t0
			u1 = 1.0 - t1
		var b0 := Vector3(x0, base_y, z0)
		var b1 := Vector3(x1, base_y, z1)
		var c1 := Vector3(x1, base_y + altezza, z1)
		var c0 := Vector3(x0, base_y + altezza, z0)
		var n0 := Vector3(CENTRO.x - x0, 0.0, CENTRO.y - z0).normalized()
		var n1 := Vector3(CENTRO.x - x1, 0.0, CENTRO.y - z1).normalized()
		for tri in [[b0, Vector2(u0, 1.0), n0], [b1, Vector2(u1, 1.0), n1], [c1, Vector2(u1, 0.0), n1],
				[b0, Vector2(u0, 1.0), n0], [c1, Vector2(u1, 0.0), n1], [c0, Vector2(u0, 0.0), n0]]:
			var ppos: Vector3 = tri[0]
			var puv: Vector2 = tri[1]
			var pn: Vector3 = tri[2]
			st.set_normal(pn)
			st.set_uv(puv)
			st.add_vertex(ppos)
	var mat := ShaderMaterial.new()
	mat.shader = MONTAGNA_SHADER
	mat.set_shader_parameter("tex", tex)
	mat.set_shader_parameter("tinta", tinta)
	mat.set_shader_parameter("foschia", foschia)
	mat.set_shader_parameter("luminosita", luminosita)
	mat.set_shader_parameter("profilo_forza", forza_profilo)
	mat.set_shader_parameter("profilo_picchi", picchi)
	mat.set_shader_parameter("profilo_fase", fase)
	mat.set_shader_parameter("profilo_asimmetria", asimmetria)
	mat.set_shader_parameter("profilo_frattura", frattura)
	mat.set_shader_parameter("profilo_altezza", prof_altezza)
	mat.set_shader_parameter("inverti_uv", 1.0 if inverti else 0.0)
	mat.render_priority = priorita
	var mi := MeshInstance3D.new()
	mi.name = "MontagnaOrizzonte"
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _costruisci_montagne() -> void:
	# ---- fila lontana: 10 guglie alte, azzurre e sfumate
	var lontane: Array = [
		# raggio, centro°, arco°, altezza, tex, picchi, asim, frattura, prof_h, tinta
		[505.0, 15.0, 44.0, 144.0, TEX_PICCO, 1.2, 0.54, 0.06, 0.88, Color(0.86, 0.91, 1.0)],
		[520.0, 62.0, 46.0, 122.0, TEX_IN, 2.5, 0.22, 0.09, 0.90, Color(0.89, 0.92, 1.0)],
		[498.0, 108.0, 42.0, 152.0, TEX_FB, 1.6, 0.44, 0.12, 0.86, Color(0.84, 0.93, 0.95)],
		[514.0, 154.0, 48.0, 132.0, TEX_PICCO, 3.2, 0.16, 0.15, 0.90, Color(0.88, 0.89, 0.98)],
		[502.0, 198.0, 40.0, 148.0, TEX_IN, 1.4, 0.66, 0.07, 0.92, Color(0.94, 0.90, 0.84)],
		[518.0, 242.0, 46.0, 126.0, TEX_FB, 2.1, 0.74, 0.10, 0.86, Color(0.90, 0.92, 1.0)],
		[500.0, 288.0, 42.0, 156.0, TEX_PICCO, 2.8, 0.20, 0.13, 0.89, Color(0.87, 0.92, 0.95)],
		[512.0, 334.0, 44.0, 136.0, TEX_IN, 1.5, 0.50, 0.08, 0.88, Color(0.86, 0.91, 0.98)],
		[504.0, 380.0, 42.0, 150.0, TEX_FB, 3.5, 0.26, 0.16, 0.86, Color(0.94, 0.89, 0.84)],
		[508.0, 426.0, 40.0, 128.0, TEX_IN, 1.8, 0.60, 0.09, 0.88, Color(0.88, 0.92, 0.96)],
	]
	var idx := 0
	for d_v in lontane:
		var d: Array = d_v
		idx += 1
		_carta(d[4] as Texture2D, float(d[0]), float(d[1]), float(d[2]), float(d[3]), -2.4,
			idx % 2 == 0, 0.19, d[9] as Color, 0.91, 0, float(d[5]), float(idx) * 1.61,
			float(d[6]), float(d[7]), float(d[8]))
	# ---- fila intermedia: 9 montagne piu' vicine, colori caldi e sabbiosi
	var medie: Array = [
		[392.0, 25.0, 34.0, 96.0, TEX_PICCO, 2.2, 0.42, 0.11, 0.88, Color(1.00, 0.93, 0.82)],
		[402.0, 78.0, 30.0, 78.0, TEX_IN, 1.6, 0.60, 0.08, 0.85, Color(0.90, 0.92, 0.80)],
		[384.0, 132.0, 36.0, 104.0, TEX_FB, 2.9, 0.18, 0.14, 0.88, Color(0.99, 0.94, 0.84)],
		[396.0, 184.0, 28.0, 84.0, TEX_IN, 1.3, 0.70, 0.07, 0.90, Color(0.96, 0.90, 0.80)],
		[388.0, 232.0, 32.0, 100.0, TEX_PICCO, 1.8, 0.30, 0.10, 0.92, Color(1.00, 0.92, 0.80)],
		[404.0, 280.0, 34.0, 82.0, TEX_FB, 2.5, 0.54, 0.12, 0.84, Color(0.88, 0.92, 0.80)],
		[386.0, 326.0, 30.0, 106.0, TEX_IN, 3.0, 0.22, 0.15, 0.87, Color(0.98, 0.94, 0.84)],
		[398.0, 372.0, 36.0, 76.0, TEX_FB, 1.2, 0.66, 0.08, 0.85, Color(0.92, 0.92, 0.81)],
		[390.0, 420.0, 32.0, 98.0, TEX_PICCO, 2.0, 0.36, 0.09, 0.92, Color(1.00, 0.93, 0.82)],
	]
	idx = 0
	for d_v in medie:
		var d: Array = d_v
		idx += 1
		_carta(d[4] as Texture2D, float(d[0]), float(d[1]), float(d[2]), float(d[3]), -1.7,
			idx % 2 == 1, 0.09, d[9] as Color, 0.96, 1, float(d[5]), float(idx) * 2.29,
			float(d[6]), float(d[7]), float(d[8]))
	# ---- colline vicine: 7 basse e dorate, riempiono i vuoti dell'orizzonte
	var vicine: Array = [
		[308.0, 22.0, 28.0, 54.0, TEX_FB, 1.8, 0.46, 0.07, 0.84, Color(0.92, 0.90, 0.74)],
		[318.0, 82.0, 24.0, 44.0, TEX_IN, 1.4, 0.68, 0.06, 0.82, Color(0.88, 0.92, 0.74)],
		[304.0, 148.0, 30.0, 58.0, TEX_PICCO, 2.3, 0.22, 0.10, 0.86, Color(0.94, 0.90, 0.74)],
		[314.0, 214.0, 26.0, 42.0, TEX_IN, 1.5, 0.52, 0.08, 0.83, Color(0.86, 0.91, 0.72)],
		[320.0, 278.0, 28.0, 50.0, TEX_FB, 2.6, 0.30, 0.11, 0.82, Color(0.93, 0.90, 0.73)],
		[306.0, 338.0, 26.0, 46.0, TEX_IN, 1.1, 0.78, 0.05, 0.87, Color(0.90, 0.92, 0.76)],
		[310.0, 402.0, 24.0, 56.0, TEX_PICCO, 2.0, 0.40, 0.09, 0.85, Color(0.94, 0.91, 0.75)],
	]
	idx = 0
	for d_v in vicine:
		var d: Array = d_v
		idx += 1
		_carta(d[4] as Texture2D, float(d[0]), float(d[1]), float(d[2]), float(d[3]), -1.1,
			idx % 2 == 0, 0.04, d[9] as Color, 0.96, 2, float(d[5]), float(idx) * 1.13,
			float(d[6]), float(d[7]), float(d[8]))
