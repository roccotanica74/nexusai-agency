extends Node3D

## Orizzonte montuoso dell'area di Arborea: stile fotografico della Gallura
## (stesse texture della Sardegna) ma con shader e profili propri, diversi da
## Torres: creste piu' seghettate, vette multiple e 29 montagne disposte su
## tre file attorno a tutta l'area.

const MONTAGNA_SHADER := preload("res://worlds/arborea/montagna_sfondo_arborea.gdshader")
const TEX_PICCO := preload("res://assets/textures/landscape/montagna_picco.png")
const TEX_FB := preload("res://assets/textures/landscape/montagna_crinale_fb.png")
const TEX_IN := preload("res://assets/textures/landscape/montagna_crinale_in.png")

const CENTRO := Vector2(-280.0, 310.0)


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
	# ---- fila lontana: 11 vette alte, azzurre e sfumate, sagome tutte diverse
	var lontane: Array = [
		# raggio, centro°, arco°, altezza, tex, picchi, asim, frattura, prof_h, tinta
		[492.0, 12.0, 44.0, 112.0, TEX_FB, 1.1, 0.62, 0.05, 0.86, Color(0.86, 0.92, 1.0)],
		[508.0, 58.0, 46.0, 138.0, TEX_IN, 2.2, 0.28, 0.08, 0.90, Color(0.88, 0.94, 1.0)],
		[486.0, 104.0, 42.0, 98.0, TEX_FB, 2.7, 0.12, 0.12, 0.85, Color(0.84, 0.94, 0.92)],
		[512.0, 150.0, 48.0, 124.0, TEX_IN, 1.6, 0.58, 0.14, 0.89, Color(0.88, 0.90, 0.98)],
		[494.0, 195.0, 40.0, 106.0, TEX_PICCO, 1.0, 0.40, 0.04, 0.93, Color(0.94, 0.90, 0.86)],
		[505.0, 238.0, 46.0, 130.0, TEX_FB, 1.9, 0.78, 0.06, 0.88, Color(0.90, 0.93, 1.0)],
		[488.0, 282.0, 42.0, 96.0, TEX_IN, 3.1, 0.22, 0.11, 0.84, Color(0.86, 0.93, 0.92)],
		[510.0, 324.0, 44.0, 122.0, TEX_IN, 2.4, 0.48, 0.13, 0.87, Color(0.86, 0.93, 0.96)],
		[492.0, 366.0, 40.0, 102.0, TEX_FB, 1.5, 0.72, 0.07, 0.86, Color(0.88, 0.94, 0.92)],
		[504.0, 408.0, 44.0, 118.0, TEX_PICCO, 1.2, 0.32, 0.05, 0.92, Color(0.94, 0.90, 0.86)],
		[496.0, 448.0, 42.0, 94.0, TEX_FB, 2.9, 0.18, 0.10, 0.85, Color(0.88, 0.92, 1.0)],
	]
	var idx := 0
	for d_v in lontane:
		var d: Array = d_v
		idx += 1
		_carta(d[4] as Texture2D, float(d[0]), float(d[1]), float(d[2]), float(d[3]), -2.5,
			idx % 2 == 0, 0.20, d[9] as Color, 0.90, 0, float(d[5]), float(idx) * 1.43,
			float(d[6]), float(d[7]), float(d[8]))
	# ---- fila intermedia: 10 montagne piu' vicine, colori caldi/verdi
	var medie: Array = [
		[380.0, 22.0, 34.0, 76.0, TEX_IN, 2.0, 0.52, 0.09, 0.87, Color(0.98, 0.95, 0.86)],
		[388.0, 78.0, 30.0, 64.0, TEX_FB, 2.3, 0.18, 0.11, 0.83, Color(0.82, 0.92, 0.82)],
		[374.0, 128.0, 36.0, 92.0, TEX_IN, 1.3, 0.74, 0.06, 0.90, Color(1.00, 0.96, 0.88)],
		[386.0, 180.0, 28.0, 68.0, TEX_PICCO, 1.0, 0.42, 0.04, 0.94, Color(1.00, 0.92, 0.82)],
		[378.0, 224.0, 32.0, 84.0, TEX_FB, 2.9, 0.30, 0.14, 0.84, Color(0.84, 0.93, 0.82)],
		[390.0, 270.0, 34.0, 72.0, TEX_IN, 1.7, 0.62, 0.10, 0.86, Color(0.98, 0.96, 0.88)],
		[376.0, 316.0, 30.0, 88.0, TEX_IN, 2.5, 0.16, 0.12, 0.88, Color(0.99, 0.94, 0.86)],
		[388.0, 362.0, 36.0, 66.0, TEX_FB, 1.4, 0.68, 0.08, 0.82, Color(0.82, 0.93, 0.84)],
		[380.0, 406.0, 32.0, 80.0, TEX_PICCO, 1.1, 0.26, 0.05, 0.95, Color(1.00, 0.93, 0.84)],
		[386.0, 444.0, 30.0, 70.0, TEX_IN, 2.1, 0.56, 0.09, 0.87, Color(0.98, 0.95, 0.87)],
	]
	idx = 0
	for d_v in medie:
		var d: Array = d_v
		idx += 1
		_carta(d[4] as Texture2D, float(d[0]), float(d[1]), float(d[2]), float(d[3]), -1.8,
			idx % 2 == 1, 0.10, d[9] as Color, 0.96, 1, float(d[5]), float(idx) * 2.17,
			float(d[6]), float(d[7]), float(d[8]))
	# ---- colline vicine: 8 basse e verdi, riempiono i vuoti dell'orizzonte
	var vicine: Array = [
		[296.0, 20.0, 28.0, 42.0, TEX_FB, 1.7, 0.52, 0.07, 0.82, Color(0.86, 0.94, 0.80)],
		[304.0, 78.0, 24.0, 50.0, TEX_IN, 1.3, 0.70, 0.06, 0.80, Color(0.92, 0.94, 0.80)],
		[292.0, 150.0, 30.0, 36.0, TEX_FB, 2.1, 0.24, 0.10, 0.84, Color(0.84, 0.93, 0.78)],
		[300.0, 212.0, 26.0, 48.0, TEX_IN, 1.6, 0.44, 0.08, 0.82, Color(0.90, 0.94, 0.80)],
		[306.0, 282.0, 28.0, 40.0, TEX_FB, 2.5, 0.28, 0.11, 0.80, Color(0.84, 0.92, 0.76)],
		[294.0, 342.0, 26.0, 52.0, TEX_IN, 1.1, 0.78, 0.05, 0.86, Color(0.92, 0.94, 0.82)],
		[302.0, 394.0, 24.0, 38.0, TEX_FB, 1.9, 0.50, 0.08, 0.82, Color(0.86, 0.93, 0.78)],
		[300.0, 448.0, 26.0, 46.0, TEX_IN, 1.4, 0.36, 0.09, 0.84, Color(0.88, 0.94, 0.81)],
	]
	idx = 0
	for d_v in vicine:
		var d: Array = d_v
		idx += 1
		_carta(d[4] as Texture2D, float(d[0]), float(d[1]), float(d[2]), float(d[3]), -1.2,
			idx % 2 == 0, 0.045, d[9] as Color, 0.96, 2, float(d[5]), float(idx) * 0.97,
			float(d[6]), float(d[7]), float(d[8]))
