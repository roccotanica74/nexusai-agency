extends Node3D

## Orizzonte montuoso dell'area di Torres: stile fotografico della Gallura
## (stesso shader di base e stesse texture della Sardegna) ma con montagne
## nuove e sagome differenti (vette singole inclinate, doppie cime, creste
## dentellate) disposte su piu' file attorno a tutta l'area.

const MONTAGNA_SHADER := preload("res://worlds/torres/montagna_sfondo_torres.gdshader")
const TEX_PICCO := preload("res://assets/textures/landscape/montagna_picco.png")
const TEX_FB := preload("res://assets/textures/landscape/montagna_crinale_fb.png")
const TEX_IN := preload("res://assets/textures/landscape/montagna_crinale_in.png")

const CENTRO := Vector2(-300.0, -35.0)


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
	# ---- fila lontana: vette alte, azzurre e sfumate, sagome tutte diverse
	var lontane: Array = [
		# raggio, centro°, arco°, altezza, tex, picchi, asim, frattura, prof_h, tinta
		[485.0, 8.0, 46.0, 108.0, TEX_FB, 1.0, 0.65, 0.04, 0.84, Color(0.86, 0.92, 1.0)],
		[500.0, 52.0, 42.0, 132.0, TEX_IN, 2.0, 0.25, 0.07, 0.90, Color(0.88, 0.94, 1.0)],
		[480.0, 96.0, 44.0, 94.0, TEX_FB, 2.6, 0.10, 0.11, 0.86, Color(0.84, 0.94, 0.92)],
		[505.0, 142.0, 48.0, 118.0, TEX_IN, 1.5, 0.55, 0.13, 0.88, Color(0.88, 0.90, 0.98)],
		[490.0, 188.0, 40.0, 102.0, TEX_IN, 3.0, 0.20, 0.10, 0.82, Color(0.86, 0.93, 0.92)],
		[498.0, 232.0, 44.0, 126.0, TEX_FB, 1.8, 0.80, 0.05, 0.88, Color(0.90, 0.93, 1.0)],
		[482.0, 278.0, 42.0, 90.0, TEX_PICCO, 1.0, 0.35, 0.03, 0.92, Color(0.94, 0.90, 0.86)],
		[502.0, 318.0, 46.0, 120.0, TEX_IN, 2.3, 0.45, 0.12, 0.86, Color(0.86, 0.93, 0.96)],
		[488.0, 358.0, 40.0, 100.0, TEX_FB, 1.4, 0.70, 0.06, 0.85, Color(0.88, 0.94, 0.92)],
		[496.0, 400.0, 43.0, 112.0, TEX_IN, 2.7, 0.15, 0.09, 0.90, Color(0.88, 0.92, 1.0)],
	]
	var idx := 0
	for d_v in lontane:
		var d: Array = d_v
		idx += 1
		_carta(d[4] as Texture2D, float(d[0]), float(d[1]), float(d[2]), float(d[3]), -2.5,
			idx % 2 == 0, 0.20, d[9] as Color, 0.90, 0, float(d[5]), float(idx) * 1.37,
			float(d[6]), float(d[7]), float(d[8]))
	# ---- fila intermedia: montagne piu' vicine, colori caldi/verdi
	var medie: Array = [
		[372.0, 26.0, 34.0, 72.0, TEX_IN, 1.8, 0.55, 0.08, 0.86, Color(0.98, 0.95, 0.86)],
		[384.0, 82.0, 30.0, 58.0, TEX_FB, 2.2, 0.20, 0.10, 0.82, Color(0.82, 0.92, 0.82)],
		[368.0, 130.0, 36.0, 88.0, TEX_IN, 1.2, 0.75, 0.06, 0.90, Color(1.00, 0.96, 0.88)],
		[380.0, 182.0, 28.0, 62.0, TEX_PICCO, 1.0, 0.45, 0.03, 0.94, Color(1.00, 0.92, 0.82)],
		[374.0, 226.0, 32.0, 78.0, TEX_FB, 2.8, 0.30, 0.13, 0.84, Color(0.84, 0.93, 0.82)],
		[386.0, 272.0, 34.0, 66.0, TEX_IN, 1.6, 0.60, 0.09, 0.85, Color(0.98, 0.96, 0.88)],
		[370.0, 318.0, 30.0, 84.0, TEX_IN, 2.4, 0.15, 0.11, 0.88, Color(0.99, 0.94, 0.86)],
		[382.0, 364.0, 36.0, 60.0, TEX_FB, 1.3, 0.70, 0.07, 0.82, Color(0.82, 0.93, 0.84)],
		[372.0, 414.0, 32.0, 76.0, TEX_PICCO, 1.0, 0.25, 0.04, 0.96, Color(1.00, 0.93, 0.84)],
	]
	idx = 0
	for d_v in medie:
		var d: Array = d_v
		idx += 1
		_carta(d[4] as Texture2D, float(d[0]), float(d[1]), float(d[2]), float(d[3]), -1.8,
			idx % 2 == 1, 0.10, d[9] as Color, 0.96, 1, float(d[5]), float(idx) * 2.11,
			float(d[6]), float(d[7]), float(d[8]))
	# ---- colline vicine: basse e verdi, riempiono i vuoti dell'orizzonte
	var vicine: Array = [
		[292.0, 18.0, 28.0, 38.0, TEX_FB, 1.6, 0.55, 0.06, 0.82, Color(0.86, 0.94, 0.80)],
		[300.0, 74.0, 24.0, 46.0, TEX_IN, 1.2, 0.70, 0.05, 0.80, Color(0.92, 0.94, 0.80)],
		[288.0, 152.0, 30.0, 32.0, TEX_FB, 2.0, 0.25, 0.09, 0.84, Color(0.84, 0.93, 0.78)],
		[296.0, 214.0, 26.0, 44.0, TEX_IN, 1.5, 0.45, 0.08, 0.82, Color(0.90, 0.94, 0.80)],
		[304.0, 286.0, 28.0, 36.0, TEX_FB, 2.4, 0.30, 0.10, 0.80, Color(0.84, 0.92, 0.76)],
		[290.0, 344.0, 26.0, 48.0, TEX_IN, 1.0, 0.80, 0.04, 0.86, Color(0.92, 0.94, 0.82)],
		[298.0, 394.0, 24.0, 34.0, TEX_FB, 1.8, 0.50, 0.07, 0.82, Color(0.86, 0.93, 0.78)],
	]
	idx = 0
	for d_v in vicine:
		var d: Array = d_v
		idx += 1
		_carta(d[4] as Texture2D, float(d[0]), float(d[1]), float(d[2]), float(d[3]), -1.2,
			idx % 2 == 0, 0.045, d[9] as Color, 0.96, 2, float(d[5]), float(idx) * 0.93,
			float(d[6]), float(d[7]), float(d[8]))
