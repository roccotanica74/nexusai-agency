extends Node3D

## Ciclo giorno/notte infinito:
##   0..300 s   giorno (5 minuti, con alba rapida di 4 s al riavvio)
##   300..420 s tramonto (2 minuti: la luce scende)
##   420..720 s notte (5 minuti: stelle, luna piena, falò accesi)
## Gestisce cielo (shader), sole, luna (luce), ambiente/nebbia, falò, uccelli,
## quinte montuose e stella cadente all'orizzonte ogni 2 minuti.

const FALO := preload("res://worlds/village/falo_nuragico.gd")
const UCCELLI := preload("res://worlds/village/uccelli.gd")

const DURATA_GIORNO := 300.0
const DURATA_TRAMONTO := 120.0
const DURATA_NOTTE := 300.0
const CICLO := 720.0
const INTERVALLO_STELLA := 120.0
const DURATA_STELLA := 2.0
const ALBA := 4.0

var posizioni_falo: Array = []
## Zona di ogni falo' in posizioni_falo e indici di quelli sempre accesi.
var zone_falo: Array = []
var indici_sempre_accesi: Array = []
## Centro dell'area per uccelli/aquile (default Gallura = origine).
var uccelli_centro: Vector3 = Vector3.ZERO

var _tempo := 0.0
var _env: Environment
var _cielo: ShaderMaterial
var _sole: DirectionalLight3D
var _luna_luce: DirectionalLight3D
var _falò: Array = []
var _uccelli: Node3D
var _materie_montagne: Array = []
var _materie_mare: Array = []
var _materie_laguna: Array = []
var _materie_alberi: Array = []
var _ultima_tinta_alberi := Color(-1.0, -1.0, -1.0)
var _t_stella := 0.0
var _stella_attiva := false
var _stella_tempo := 0.0
var _notte_corrente := 0.0
var _rng := RandomNumberGenerator.new()
var _perf_web := false
var _accum_web := 0.0

const DIR_LUNA := Vector3(0.742, 0.616, -0.268)


func _ready() -> void:
	_rng.seed = 99173
	_perf_web = OS.has_feature("web") and GameState.web_performance_attiva()
	var radice := get_parent()
	var we := radice.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we != null:
		_env = we.environment
		if _env != null and _env.sky != null:
			_cielo = _env.sky.sky_material as ShaderMaterial
	_sole = radice.get_node_or_null("Sole") as DirectionalLight3D
	# luce della luna piena (bluastra, illumina la notte)
	_luna_luce = DirectionalLight3D.new()
	_luna_luce.name = "LuceLuna"
	_luna_luce.light_color = Color(0.60, 0.72, 1.0)
	_luna_luce.light_energy = 0.0
	_luna_luce.shadow_enabled = false
	_luna_luce.rotation_degrees = Vector3(-38.0, 110.0, 0.0)
	add_child(_luna_luce)
	# falò sparsi nel villaggio e attorno ai monumenti
	for i in range(posizioni_falo.size()):
		var v: Vector3 = posizioni_falo[i]
		var f := FALO.new() as Node3D
		f.position = v
		var z := "villaggio"
		if i < zone_falo.size():
			z = str(zone_falo[i])
		f.set("zona", z)
		f.set("sempre_acceso", i in indici_sempre_accesi)
		add_child(f)
		_falò.append(f)
	# uccelli, stormi e aquile (disattivati in Prestazioni Web)
	if not _perf_web:
		_uccelli = UCCELLI.new() as Node3D
		_uccelli.name = "Uccelli"
		_uccelli.set("centro", uccelli_centro)
		add_child(_uccelli)
	# materiali delle quinte montuose (da oscurare di notte)
	var amb := radice.get_node_or_null("AmbienteEsteso") as Node3D
	if amb != null:
		for c in amb.get_children():
			if c is MeshInstance3D:
				var mo := (c as MeshInstance3D).material_override
				if mo is ShaderMaterial:
					var sm := mo as ShaderMaterial
					if sm.shader != null and String(sm.shader.resource_path).contains("montagna_sfondo"):
						_materie_montagne.append(sm)
	# materiali degli alberi billboard (unshaded) e acque del mare/lagune
	_raccogli_materiali_alberi(radice)
	_tempo = 0.0
	_aggiorna_tutto(0.0)


func _raccogli_materiali_alberi(nodo: Node) -> void:
	if nodo is MeshInstance3D:
		var mi := nodo as MeshInstance3D
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.get_active_material(s)
				if mat is StandardMaterial3D:
					var m := mat as StandardMaterial3D
					if m.billboard_mode == BaseMaterial3D.BILLBOARD_FIXED_Y and not _materie_alberi.has(m):
						_materie_alberi.append(m)
				if mat is ShaderMaterial and mi.material_override == mat:
					var sm := mat as ShaderMaterial
					if sm.shader != null:
						var path := String(sm.shader.resource_path)
						if path.contains("mare.gdshader"):
							_materie_mare.append(sm)
						elif path.contains("laguna.gdshader"):
							_materie_laguna.append(sm)
	for c in nodo.get_children():
		_raccogli_materiali_alberi(c)


func e_notte() -> bool:
	return _notte_corrente > 0.52


func grado_notte() -> float:
	# 0 = pieno giorno, 1 = notte piena
	return _notte_corrente


func imposta_tempo(t: float) -> void:
	_tempo = t
	_t_stella = 0.0
	_stella_attiva = false
	if _cielo != null:
		_cielo.set_shader_parameter("stella_attiva", 0.0)
	_aggiorna_tutto(0.0)


func forza_stella_cadente(az_fissa: float = -1.0) -> void:
	_avvia_stella(az_fissa)


func _process(delta: float) -> void:
	_tempo += delta
	if _perf_web:
		# In Prestazioni Web il cielo/luci si aggiornano 2 volte al secondo:
		# evita di ridisegnare la radiance map e di iterare i materiali ogni frame.
		_t_stella += delta
		_accum_web += delta
		if _accum_web < 0.5:
			return
		delta = _accum_web
		_accum_web = 0.0
	else:
		_t_stella += delta
		if _t_stella >= INTERVALLO_STELLA:
			_t_stella = 0.0
			if _notte_corrente > 0.55 and not _stella_attiva:
				_avvia_stella()
	_aggiorna_tutto(delta)


func _dir_da_angoli(elev_deg: float, azim_deg: float) -> Vector3:
	var e := deg_to_rad(elev_deg)
	var a := deg_to_rad(azim_deg)
	return Vector3(cos(e) * sin(a), sin(e), cos(e) * cos(a)).normalized()


func _avvia_stella(az_fissa: float = -1.0) -> void:
	var az := _rng.randf_range(0.0, 360.0) if az_fissa < 0.0 else az_fissa
	var az2 := az + _rng.randf_range(-38.0, 38.0)
	var inizio := _dir_da_angoli(_rng.randf_range(13.0, 18.0), az)
	var fine := _dir_da_angoli(_rng.randf_range(2.0, 5.0), az2)
	_stella_attiva = true
	_stella_tempo = 0.0
	if _cielo != null:
		_cielo.set_shader_parameter("stella_inizio", inizio)
		_cielo.set_shader_parameter("stella_fine", fine)
		_cielo.set_shader_parameter("stella_progresso", 0.0)
		_cielo.set_shader_parameter("stella_attiva", 0.0)


func _aggiorna_tutto(delta: float) -> void:
	var p := fmod(_tempo, CICLO)
	if p < 0.0:
		p += CICLO
	# orario per la musica dinamica: 0..300s giorno (6-18), 120s tramonto (18-20), 300s notte (20-6)
	var ora_audio := 10.0
	if p < DURATA_GIORNO:
		ora_audio = lerpf(6.0, 18.0, p / DURATA_GIORNO)
	elif p < DURATA_GIORNO + DURATA_TRAMONTO:
		ora_audio = lerpf(18.0, 20.0, (p - DURATA_GIORNO) / DURATA_TRAMONTO)
	else:
		ora_audio = fposmod(20.0 + 10.0 * (p - DURATA_GIORNO - DURATA_TRAMONTO) / DURATA_NOTTE, 24.0)
	AudioManager.set_time_of_day(ora_audio)
	var giorno := 0.0
	var notte := 0.0
	var tramonto := 0.0
	var elev := 48.0
	if p < DURATA_GIORNO:
		if p < ALBA:
			var a := p / ALBA
			giorno = a
			notte = 1.0 - a
			tramonto = 0.22 * sin(a * PI)
			elev = lerpf(-9.0, 46.0, a)
		else:
			giorno = 1.0
			notte = 0.0
			tramonto = 0.0
			elev = 46.0 - 2.0 * ((p - ALBA) / (DURATA_GIORNO - ALBA))
	elif p < DURATA_GIORNO + DURATA_TRAMONTO:
		var x := (p - DURATA_GIORNO) / DURATA_TRAMONTO
		giorno = 1.0 - smoothstep(0.05, 0.85, x)
		notte = smoothstep(0.40, 0.98, x)
		tramonto = sin(clampf(x, 0.0, 1.0) * PI)
		elev = lerpf(44.0, -12.0, smoothstep(0.0, 0.95, x))
	else:
		giorno = 0.0
		notte = 1.0
		tramonto = 0.0
		elev = -15.0
	_notte_corrente = notte
	# Audio coerente con la notte visiva: musica paurosa e ambiente notturno
	# (niente uccellini) quando e' notte.
	if AudioManager != null and AudioManager.has_method("set_notte"):
		AudioManager.call("set_notte", notte > 0.52)

	# ---------- luci direzionali ----------
	var az_sole := -40.0
	var dir_sole := _dir_da_angoli(elev, az_sole)
	if _sole != null:
		_sole.rotation_degrees = Vector3(-elev, az_sole, 0.0)
		var caldo := clampf(1.0 - elev / 28.0, 0.0, 1.0)
		var col_sole := Color(1.0, 0.95, 0.84).lerp(Color(1.0, 0.50, 0.24), caldo)
		_sole.light_color = col_sole
		_sole.light_energy = giorno * 1.35
	if _luna_luce != null:
		_luna_luce.light_energy = notte * 0.95
		_luna_luce.visible = notte > 0.01

	# ---------- colori cielo ----------
	var zen := Color(0.12, 0.34, 0.80).lerp(Color(0.012, 0.022, 0.065), notte)
	zen = zen.lerp(Color(0.16, 0.20, 0.46), clampf(tramonto * 0.55, 0.0, 1.0))
	var oriz := Color(0.58, 0.79, 0.97).lerp(Color(0.055, 0.085, 0.16), notte)
	oriz = oriz.lerp(Color(0.98, 0.48, 0.22), clampf(tramonto, 0.0, 1.0))
	var terra := Color(0.22, 0.30, 0.20).lerp(Color(0.03, 0.04, 0.07), notte)
	var nuvola_luce := Color(0.98, 0.98, 0.99).lerp(Color(0.20, 0.25, 0.38), notte)
	nuvola_luce = nuvola_luce.lerp(Color(1.0, 0.66, 0.45), clampf(tramonto * 0.85, 0.0, 1.0))
	var nuvola_ombra := Color(0.60, 0.67, 0.78).lerp(Color(0.04, 0.055, 0.10), notte)
	nuvola_ombra = nuvola_ombra.lerp(Color(0.32, 0.27, 0.44), clampf(tramonto * 0.85, 0.0, 1.0))
	var copertura := 0.48 + 0.05 * sin(_tempo * 0.0037)
	if _cielo != null:
		if not _perf_web:
			_cielo.set_shader_parameter("tempo", _tempo)
		_cielo.set_shader_parameter("colore_zenit", zen)
		_cielo.set_shader_parameter("colore_orizzonte", oriz)
		_cielo.set_shader_parameter("colore_terra", terra)
		_cielo.set_shader_parameter("colore_sole", _sole.light_color if _sole != null else Color(1.0, 0.95, 0.84))
		_cielo.set_shader_parameter("colore_nuv_luce", nuvola_luce)
		_cielo.set_shader_parameter("colore_nuv_ombra", nuvola_ombra)
		_cielo.set_shader_parameter("direzione_sole", dir_sole)
		_cielo.set_shader_parameter("direzione_luna", DIR_LUNA)
		_cielo.set_shader_parameter("forza_sole", clampf(giorno + tramonto * 0.30, 0.0, 1.0))
		_cielo.set_shader_parameter("forza_tramonto", tramonto)
		_cielo.set_shader_parameter("notte", notte)
		_cielo.set_shader_parameter("stelle", clampf(notte * 1.05, 0.0, 1.0))
		_cielo.set_shader_parameter("luna_vis", clampf(notte * 1.05, 0.0, 1.0))
		_cielo.set_shader_parameter("copertura", copertura)

	# ---------- ambiente e nebbia ----------
	if _env != null:
		var amb_col := Color(0.66, 0.76, 0.88).lerp(Color(0.20, 0.27, 0.46), notte)
		amb_col = amb_col.lerp(Color(0.60, 0.42, 0.36), clampf(tramonto * 0.5, 0.0, 1.0))
		_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_env.ambient_light_color = amb_col
		# Le camere interne delle Domus de Janas sono buie: senza la torcia
		# accesa l'ambiente resta quasi nero; e' la luce della torcia a illuminarle.
		var dentro_domus := false
		var dentro_pozzo := false
		var pl_dom := get_tree().get_first_node_in_group("player") as Node3D
		if pl_dom != null:
			for n_dom in get_tree().get_nodes_in_group("limite_camera_domus"):
				if n_dom != null and n_dom.has_method("contiene_player") and bool(n_dom.call("contiene_player", pl_dom.global_position)):
					dentro_domus = true
					break
			if not dentro_domus:
				for n_p in get_tree().get_nodes_in_group("limite_camera_pozzo"):
					if n_p != null and n_p.has_method("contiene_player") and bool(n_p.call("contiene_player", pl_dom.global_position)):
						dentro_pozzo = true
						break
		# Le domus sono sempre buie; la camera del Pozzo e' buia solo di notte
		# (di giorno la illumina l'oculo). Serve la torcia accesa per vedere.
		var ambiente_buio := dentro_domus or (dentro_pozzo and notte > 0.45)
		_env.ambient_light_energy = lerpf(0.62, 0.66, notte) * (0.045 if ambiente_buio else 1.0)
		_env.fog_light_color = oriz
		_env.fog_light_energy = lerpf(1.0, 0.5, notte)
		_env.fog_density = lerpf(0.0008, 0.0012, notte)

	# ---------- alberi billboard (unshaded): scuriscono con la notte ----------
	var tinta_alberi := Color(1.0, 1.0, 1.0).lerp(Color(0.15, 0.20, 0.32), notte)
	tinta_alberi = tinta_alberi.lerp(Color(0.82, 0.58, 0.46), clampf(tramonto * 0.5, 0.0, 1.0))
	if _ultima_tinta_alberi.r < 0.0 or absf(tinta_alberi.r - _ultima_tinta_alberi.r) + absf(tinta_alberi.g - _ultima_tinta_alberi.g) + absf(tinta_alberi.b - _ultima_tinta_alberi.b) > 0.004:
		_ultima_tinta_alberi = tinta_alberi
		for m in _materie_alberi:
			(m as StandardMaterial3D).albedo_color = tinta_alberi

	# ---------- montagne, mare, lagune, falò, uccelli ----------
	for m in _materie_montagne:
		(m as ShaderMaterial).set_shader_parameter("notte", notte)
	for m in _materie_mare:
		var sm := m as ShaderMaterial
		if not _perf_web:
			sm.set_shader_parameter("tempo", _tempo)
		sm.set_shader_parameter("notte", notte)
	for m in _materie_laguna:
		(m as ShaderMaterial).set_shader_parameter("notte", notte)
	var acceso := notte > 0.52
	# Tutti i fuochi del mondo: quelli "sempre_acceso" restano accesi giorno e
	# notte (circa il 30%), gli altri seguono il ciclo giorno/notte.
	for f in get_tree().get_nodes_in_group("fuochi"):
		if f == null or not is_instance_valid(f) or not f.has_method("accendi"):
			continue
		var sempre := false
		if "sempre_acceso" in f:
			sempre = bool(f.get("sempre_acceso"))
		f.call("accendi", true if sempre else acceso)
	if _uccelli != null and _uccelli.has_method("imposta_notte"):
		_uccelli.call("imposta_notte", notte)

	# ---------- stella cadente ----------
	if _cielo != null and not _perf_web:
		if _stella_attiva:
			_stella_tempo += delta
			var pr := _stella_tempo / DURATA_STELLA
			if pr >= 1.0:
				_stella_attiva = false
				_cielo.set_shader_parameter("stella_attiva", 0.0)
			else:
				_cielo.set_shader_parameter("stella_progresso", pr)
				_cielo.set_shader_parameter("stella_attiva", sin(clampf(pr, 0.0, 1.0) * PI))
