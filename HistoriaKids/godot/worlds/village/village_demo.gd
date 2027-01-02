extends Node3D

## Villaggio nuragico (Area 1): Nuraghe Monotorre 1, secondo nuraghe, capanne,
## capanna delle riunioni, erba, felci, fiori, massi, alberelli, NPC e reperti.
## Gli asset ambientali sono Poly Haven CC0 (vedi THIRD_PARTY_LICENSES.md).

const PLAYER_SCENE := preload("res://player/controller/player.tscn")
const CARICAMENTO := preload("res://worlds/shared/caricamento_mondo.gd")
const AUDIO_ZONE_DIRECTOR := preload("res://worlds/shared/audio_zone_director.gd")
const NPC_SCENE := preload("res://components/educational_npc/educational_npc.tscn")
const COL_SCENE := preload("res://components/collectible/collectible.tscn")
const NPC_DATA := preload("res://resources/npcs/sacerdote.tres")
const ITEM_DATA := preload("res://resources/collectibles/bronzetto.tres")
const PERSONAGGI_VILLAGGIO := {
	"Capotribu": preload("res://assets/models/personaggi/Capotribu_nuragico.glb"),
	"Pastore": preload("res://assets/models/personaggi/Pastore_antico.glb"),
	"Contadino": preload("res://assets/models/personaggi/Contadino_nuragico.glb"),
	"Artigiana": preload("res://assets/models/personaggi/Artigiana_ceramica.glb"),
	"Pellegrino": preload("res://assets/models/personaggi/Pellegrino_nuragico.glb"),
	"Arciere": preload("res://assets/models/personaggi/Arciere_mediterraneo.glb"),
	"Tessitrice": preload("res://assets/models/personaggi/Tessitrice_sarda.glb"),
	"Sacerdotessa": preload("res://assets/models/personaggi/Sacerdotessa_nuragica.glb"),
	"Suonatore": preload("res://assets/models/personaggi/Suonatore_sardo.glb"),
	"DonnaOfferente": preload("res://assets/models/personaggi/Donna_offerente.glb"),
	"AiutoContadino": preload("res://assets/models/personaggi/AiutoContadino.glb"),
}
const ANIMALI_VILLAGGIO := {
	"pecora": preload("res://assets/models/animali/ANI001_sheep.glb"),
	"muflone": preload("res://assets/models/animali/ANI002_mouflon.glb"),
}

## Edifici
const NURAGHE_SCENE := preload("res://assets/models/Nuraghe_v01.glb")
const NURAGHE_POS := Vector3(0, 0, -23.4)
const NURAGHE_ALTEZZA := 11.0
const NURAGHE_RAGGIO_COLLISIONE := 3.4

const NURAGHE2_SCENE := preload("res://assets/models/Nuraghe2_v01.glb")
const NURAGHE2_POS := Vector3(0, 0, 44.2)
const NURAGHE2_ALTEZZA := 11.0
const NURAGHE2_RAGGIO_COLLISIONE := 5.0

## Due complessi nuragici polilobati in zone lontane dal villaggio (Ovest e Est)
const SANTUANTINE_SCENE := preload("res://assets/models/SantuAntine_v01.glb")
const SANTUANTINE_POS := Vector3(-62.4, 0.0, 10.4)
const SANTUANTINE_ALTEZZA := 24.96
const SANTUANTINE_RAGGIO_COLLISIONE := 17.4

const LOSA_SCENE := preload("res://assets/models/Losa_v01.glb")
const LOSA_POS := Vector3(70.2, 0.0, 65.0)
const LOSA_ALTEZZA := 21.84
const LOSA_RAGGIO_COLLISIONE := 19.4

## Tomba dei giganti in una zona lontana (sud-ovest), da raggiungere a piedi
const TOMBA_SCENE := preload("res://assets/models/TombaGiganti_v01.glb")
const TOMBA_POS := Vector3(-52.0, 0.0, -54.0)
const TOMBA_ALTEZZA := 4.5
const TOMBA_RAGGIO_COLLISIONE := 8.6

## Nuova area remota a sud-est: Nuraghe Monotorre 12, Pozzo Tempiesu, Tomba 12
const FUOCO_TORRE := preload("res://worlds/village/fuoco_torre.gd")
const NURAGHE12_SCENE := preload("res://assets/models/Nuraghe12_v01.glb")
const NURAGHE12_POS := Vector3(62.0, 0.0, -62.0)
## Clone della Casa del Pastore (con oggetti interni) vicino al fiume e al Nuraghe Monotorre 12.
const CASA_FIUME_POS := Vector3(62.0, 0.0, -112.0)
const CASA_FIUME := preload("res://worlds/village/casa_pastore_fiume.gd")
const FAUNA_VILLAGGIO := preload("res://worlds/village/fauna_villaggio.gd")
## Tre fonti nuragiche in pietra (modello da Desktop\nuraghe\Fonte Nuragica in Pietra Antica.png).
const FONTE_NURAGICA := preload("res://assets/models/env/FonteNuragica.glb")
const FONTE_NURAGICA_SCRIPT := preload("res://worlds/village/fonte_nuragica.gd")
const FONTI_POS := {
	"Nuraghe12": Vector3(52.0, 0.0, -68.0),
	"Losa": Vector3(31.0, 0.0, 61.0),
	"FiumeNO": Vector3(-128.0, 0.0, 128.0),
}
const NURAGHE12_ALTEZZA := 14.0
const NURAGHE12_RAGGIO_COLLISIONE := 4.5

const POZZO_SCENE := preload("res://assets/models/PozzoTempiesu_v01.glb")
const POZZO_POS := Vector3(86.0, 0.0, -78.0)
const POZZO_ALTEZZA := 5.85
const POZZO_RAGGIO_COLLISIONE := 5.2

const TOMBA2_SCENE := preload("res://assets/models/TombaGiganti2_v01.glb")
const TOMBA2_POS := Vector3(42.0, 0.0, -84.0)
const TOMBA2_ALTEZZA := 4.5
const TOMBA2_RAGGIO_COLLISIONE := 8.5

const AREA_REMOTA_CENTRO := Vector3(62.0, 0.0, -74.0)

## Capanna nuragica visitabile (interni accessibili) vicino al Nuraghe Quadrilobato
const CAP_VIS_MURO := preload("res://assets/models/capanna_visitabile/Muro_v01.glb")
const CAP_VIS_TETTO := preload("res://assets/models/capanna_visitabile/Tetto_v01.glb")
const CAP_VIS_PAVIMENTO := preload("res://assets/models/capanna_visitabile/Pavimento_v01.glb")
const CAP_VIS_ARREDI := preload("res://assets/models/capanna_visitabile/Arredi_v01.glb")
const CAP_VIS_FORNO := preload("res://assets/models/capanna_visitabile/Forno_v01.glb")
const CAP_VIS_SCAFFALE := preload("res://assets/models/capanna_visitabile/Scaffale_v01.glb")
const CAP_VIS_FABBRO := preload("res://assets/models/Fabbro_v01.glb")
const CAP_VIS_FIAMMA := preload("res://worlds/village/fiamma_fucina.gd")
const FABBRO_SCRIPT := preload("res://components/fabbro/fabbro.gd")
const CAP_VIS_POS := Vector3(-44.0, 0.0, 46.0)
const CAP_VIS_ROT := 135.0

## Pozzo sacro di Santa Cristina, in cima al sentiero del Monte Pulchiana
const POZZO_SC_SCENE := preload("res://assets/models/PozzoSantaCristina_v01.glb")
const POZZO_INTERNO := preload("res://worlds/village/pozzo_interno.gd")
const NURAGHE_INTERNO := preload("res://worlds/village/nuraghe_interno.gd")
const NURAGHE_COMPLESSO := preload("res://worlds/village/nuraghe_complesso.gd")
# Profili radiali (in unita' modello) della base del Nuraghe Quadrilobato e Losa,
# campionati a 15 gradi: servono per la collisione ad anello con varco porta.
const PROF_SANTU := [[0, 18.68], [15, 18.33], [30, 16.6], [45, 13.87], [60, 12.99], [75, 14.41],
	[90, 15.39], [105, 17.15], [120, 22.44], [135, 23.73], [150, 22.72], [165, 19.98],
	[180, 18.73], [195, 20.03], [210, 22.61], [225, 23.84], [240, 22.01], [255, 17.01],
	[270, 12.42], [285, 12.71], [300, 12.84], [315, 12.19], [330, 16.21], [345, 18.15]]
const PROF_LOSA := [[0, 15.04], [15, 15.03], [30, 16.25], [45, 20.13], [60, 21.56], [75, 21.5],
	[90, 20.24], [105, 18.79], [120, 20.93], [135, 21.09], [150, 19.12], [165, 16.42],
	[180, 16.53], [195, 16.4], [210, 18.94], [225, 21.15], [240, 20.93], [255, 19.03],
	[270, 20.32], [285, 21.57], [300, 21.61], [315, 19.97], [330, 16.17], [345, 15.28]]

const CAPANNA_SCENE := preload("res://assets/models/Capanna_v01.glb")
const CAPANNA_ALTEZZA := 3.8
const CAPANNA_RAGGIO_COLLISIONE := 2.3

const CAPANNA2_SCENE := preload("res://assets/models/Capanna2_v01.glb")
const CAPANNA2_ALTEZZA := 3.5
const CAPANNA2_RAGGIO_COLLISIONE := 2.45

const RIUNIONI_SCENE := preload("res://assets/models/CapannaRiunioni_v01.glb")
const RIUNIONI_POS := Vector3(-10.0, 0.0, 0.5)
const RIUNIONI_ALTEZZA := 3.6
const RIUNIONI_RAGGIO_COLLISIONE := 3.1

## Ambiente (Poly Haven, CC0)
const ENV_LECCIO := preload("res://assets/models/env/Leccio_v01.glb")
const ENV_CESPUGLIO := preload("res://assets/models/env/Cespuglio_v01.glb")
const ENV_ARBUSTO := preload("res://assets/models/env/Arbusto_v01.glb")
const ENV_BOULDER := preload("res://assets/models/env/Boulder_v01.glb")
const ENV_SASSO := preload("res://assets/models/env/Sasso_v01.glb")
const ENV_FELCE := preload("res://assets/models/env/Felce_v01.glb")
const ENV_FIORE := preload("res://assets/models/env/Fiore_v01.glb")
const ENV_PINO := preload("res://assets/models/env/Pino_v01.glb")
const ENV_QUERCIA := preload("res://assets/models/env/Quercia_v01.glb")
const ENV_ULIVO := preload("res://assets/models/env/Ulivo_v01.glb")
const GROUND_DIFF := preload("res://assets/textures/ground/grass_ground_diff_1k.jpg")
const GROUND_NOR := preload("res://assets/textures/ground/grass_ground_nor_gl_1k.jpg")
const GROUND_ROUGH := preload("res://assets/textures/ground/grass_ground_rough_1k.jpg")
const GROUND_DIRT := preload("res://assets/textures/ground/dirt_path.png")
const PLAYER_START := Vector3(0.0, 0.3, 16.0)
const BOSCO_CENTRO := Vector3(0.0, 0.0, -82.0)
const NURAGHE_SCALA := 1.30
## Nuraghe Quadrilobato e Losa: scala aumentata del 30% (1,40 * 1,30 = 1,82)
const NURAGHE_SCALA_GRANDE := 1.82
const GROUND_HALF := 380.0
const AMBIENTE_ESTESO := preload("res://worlds/village/ambiente_esteso.gd")
const TERRITORIO_EXTRA := preload("res://worlds/village/territorio_extra.gd")
const CICLO_GIORNO_NOTTE := preload("res://worlds/village/ciclo_giorno_notte.gd")
const CIELO_SHADER := preload("res://worlds/village/cielo.gdshader")
const MISSIONE_1_VILLAGGIO := preload("res://worlds/village/missione_1_village.gd")
const LOTTI_VILLAGGIO := preload("res://worlds/village/lotti_villaggio.gd")
const GUIDA_VISITA_SCRIPT := preload("res://components/visita/guida_visita.gd")
const VISITA_HUD_SCRIPT := preload("res://ui/visita_hud.gd")
const GUIDA_MODELLO_ZAPPA := preload("res://assets/models/personaggi/ContadinoZappa.glb")
const GUIDA_MODELLO_FABBRO := preload("res://assets/models/Fabbro_v01.glb")
## falò di legna: di giorno spenti, di notte accesi e illuminano l'ambiente
const FALO_POS := [
	Vector3(-5.5, 0, 8.5), Vector3(-3.2, 0, -84.5), Vector3(5.0, 0, 32.0),
	Vector3(-48.0, 0, 40.0), Vector3(35.0, 0, 30.0), Vector3(55.0, 0, -46.0),
	Vector3(-38.0, 0, -47.0),
]
## Zone del mondo coperte dai fuochi (almeno 2 fuochi per zona) e regola:
## solo circa il 30% dei fuochi e' sempre acceso giorno e notte.
const FALO_ZONE := ["villaggio", "bosco", "villaggio", "monumenti", "villaggio", "area_remota", "monumenti"]
const FALO_INDICI_SEMPRE_ACCESI := [0, 5]
const FUOCHI_EXTRA := [
	{"pos": Vector3(6.0, 0.02, -72.0), "zona": "bosco", "sempre_acceso": false, "nome": "falo del bosco"},
	{"pos": Vector3(72.0, 0.02, -66.0), "zona": "area_remota", "sempre_acceso": false, "nome": "falo dell'area remota"},
	{"pos": Vector3(49.5, 0.05, -190.0), "zona": "spiaggia", "sempre_acceso": false, "nome": "falo della spiaggia"},
	{"pos": Vector3(46.5, 0.15, -204.0), "zona": "spiaggia", "sempre_acceso": true, "nome": "falo sempre acceso della spiaggia"},
]

var _player: Node3D
var _hud_visita: CanvasLayer = null
## zone occupate da edifici e punti d'interesse: griglia spaziale (griglia 4 m)
## per un controllo _libero rapido anche con migliaia di oggetti.
const OCC_CELL := 4.0
var _occ_x := PackedFloat32Array()
var _occ_z := PackedFloat32Array()
var _occ_r := PackedFloat32Array()
var _occ_grid: Dictionary = {}
## Posizione/orientamento del Pozzo Sacro Cristina (impostati dal Monte Pulchiana).
var _pozzo_sc_pos := Vector3(245.0, 64.0, 130.0)
var _pozzo_sc_rot := 0.0


func _ready() -> void:
	if CARICAMENTO.progressivo():
		await _costruisci_mondo(true)
	else:
		_costruisci_mondo(false)


func _costruisci_mondo(progressivo: bool) -> void:
	var visita := GameState.modo_visita
	GameState.current_area = "visita" if visita else "village"
	# punti riservati: spawn, NPC, reperto
	_occupa(Vector3(0, 0, 8), 3.0)
	_occupa(Vector3(2.5, 0, 3), 1.8)
	_occupa(Vector3(-2.5, 0, 4), 1.6)
	if progressivo:
		await CARICAMENTO.passo(self, 0.86, "Gallura: preparazione del cielo e del suolo...")
	_build_sky()
	_build_ground()
	var ambiente := AMBIENTE_ESTESO.new() as Node3D
	ambiente.name = "AmbienteEsteso"
	add_child(ambiente)
	if progressivo:
		await CARICAMENTO.passo(self, 0.89, "Gallura: costruzione di nuraghi e capanne...")
	_build_sentiero()
	_build_nuraghe()
	_build_tomba()
	_build_area_remota()
	_build_casa_pastore_fiume()
	_build_fonti_nuragiche()
	_build_huts()
	if not visita:
		_build_lotti_villaggio()
	_build_capanna_visitabile()
	if progressivo:
		await CARICAMENTO.passo(self, 0.925, "Gallura: Monte Pulchiana e territorio...")
	var extra := TERRITORIO_EXTRA.new() as Node3D
	extra.name = "TerritorioExtra"
	extra.set("village", self)
	add_child(extra)
	var monte := extra.get_node_or_null("MontePulchiana")
	if monte != null:
		_pozzo_sc_pos = monte.get("pozzo_vetta_pos") as Vector3
		_pozzo_sc_rot = float(monte.get("pozzo_vetta_rot_deg"))
	if progressivo:
		await CARICAMENTO.passo(self, 0.95, "Gallura: Pozzo Sacro Cristina...")
	_build_pozzo_santa_cristina()
	_occupa(_pozzo_sc_pos, 9.6)
	# Missione principale (Missione 5 di Gallura): solo nel gioco, mai nella Visita.
	# Il nodo resta pronto anche se la missione non e' ancora sbloccata, cosi'
	# quando il Capotribu la affida nel Percorso funziona senza ricaricare l'area.
	if not visita:
		var missione := MISSIONE_1_VILLAGGIO.new() as Node3D
		missione.name = "Missione1"
		missione.set("village", self)
		add_child(missione)
		if Quests != null and GameState.missione_1_attiva and not Quests.is_active("prova_capotribu") and not Quests.is_completed("prova_capotribu") and Quests.get_main_quest_state() != "FIND_HUT":
			Quests.start_mission_1()
	for p in FALO_POS:
		_occupa(p, 2.1)
	if not visita:
		if progressivo:
			await CARICAMENTO.passo(self, 0.96, "Gallura: abitanti e animali...")
		_build_personaggi_nuragici()
		_build_fauna_villaggio()
	if progressivo:
		await CARICAMENTO.passo(self, 0.975, "Gallura: alberi, erba e fiori...")
	_build_vegetation()
	_build_erba()
	_build_player()
	_crea_direttore_audio("gallura")
	if not visita:
		_build_npc()
		_build_item()
	_build_fuochi_extra()
	if not visita:
		MissioniAreeMondo.popola_gallura(self, extra)
	_build_pintadere()
	if progressivo:
		await CARICAMENTO.passo(self, 0.99, "Gallura: ultimazione...")
	var ciclo := CICLO_GIORNO_NOTTE.new() as Node3D
	ciclo.name = "CicloGiornoNotte"
	ciclo.set("posizioni_falo", FALO_POS)
	ciclo.set("zone_falo", FALO_ZONE)
	ciclo.set("indici_sempre_accesi", FALO_INDICI_SEMPRE_ACCESI)
	add_child(ciclo)
	if visita:
		Ui.hide_all()
		AudioManager.set_area("gallura")
		AudioManager.set_interno(false)
		if progressivo:
			await CARICAMENTO.passo(self, 0.997, "Gallura: guide della visita...")
		_build_guida_visita(monte)
		if OS.has_feature("web"):
			if not GameState.web_graphics_changed.is_connected(_applica_qualita_web):
				GameState.web_graphics_changed.connect(_applica_qualita_web)
			_applica_qualita_web()
		Ui.aggiorna_caricamento(1.0)
		Ui.nascondi_caricamento()
	else:
		Ui.call("reset_energia")
		Ui.show_hud()
		if GameState.missione_1_attiva:
			Ui.show_toast("Trova la capanna del Capotribu, a ovest del villaggio")
		else:
			Ui.show_toast("Benvenuto nel villaggio nuragico")
		Ui.update_quest_tracker()
		GameState.save_game()
		AudioManager.set_area("gallura")
		AudioManager.set_interno(false)
		if OS.has_feature("web"):
			if progressivo:
				await CARICAMENTO.passo(self, 0.997, "Gallura: ottimizzazione per Web...")
			if not GameState.web_graphics_changed.is_connected(_applica_qualita_web):
				GameState.web_graphics_changed.connect(_applica_qualita_web)
			_applica_qualita_web()
		Ui.aggiorna_caricamento(1.0)
		Ui.nascondi_caricamento()


func _build_pintadere() -> void:
	# Pintadere collezionabili: 14 vicino al villaggio + 200 sparse in tutta
	# la Gallura interna al fiume ad anello (fuori da edifici e acqua).
	var punti: Array = [
		Vector3(4.5, 0.05, 12.0), Vector3(-5.5, 0.05, 13.0),
		Vector3(10.0, 0.05, 18.0), Vector3(-12.0, 0.05, 20.0),
		Vector3(14.0, 0.05, 4.0), Vector3(-14.0, 0.05, 4.0),
		Vector3(8.0, 0.05, -3.0), Vector3(-10.0, 0.05, -6.0),
		Vector3(18.0, 0.05, 32.0), Vector3(-24.0, 0.05, 34.0),
		Vector3(24.0, 0.05, 48.0), Vector3(-28.0, 0.05, 56.0),
		Vector3(40.0, 0.05, -44.0), Vector3(48.0, 0.05, -56.0),
	]
	punti.append_array(PintadereMondo.punti_sparsi(55119, 200, Rect2(-140.0, -140.0, 280.0, 280.0), Callable(self, "_pintadera_valida"), 0.05, 4.0))
	punti.append_array(PintadereMondo.punti_sparsi(55219, 100, Rect2(-140.0, -140.0, 280.0, 280.0), Callable(self, "_pintadera_valida"), 0.05, 4.0))
	PintadereMondo.popola_esterno(self, "gallura", punti)


func _pintadera_valida(x: float, z: float) -> bool:
	# Resta dentro il fiume ad anello (margine 12 m dall'acqua) e fuori dagli
	# edifici/percorsi occupati del villaggio.
	var ax := absf(x)
	var az := absf(z)
	if ax > 140.0 or az > 140.0:
		return false
	var dx := maxf(ax - 106.0, 0.0)
	var dz := maxf(az - 106.0, 0.0)
	if dx * dx + dz * dz > 34.0 * 34.0:
		return false
	if not _libero(x, z, 1.8):
		return false
	return Vector2(x - PLAYER_START.x, z - PLAYER_START.z).length() > 3.0


func _crea_direttore_audio(id_area: String) -> void:
	var d := AUDIO_ZONE_DIRECTOR.new() as Node
	d.name = "AudioZoneDirector"
	d.set("area", id_area)
	add_child(d)
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl != null:
		d.call("aggiorna", pl.global_position)
	if get_node_or_null("Pioggia") == null:
		var pioggia := Pioggia.new() as Node3D
		pioggia.name = "Pioggia"
		add_child(pioggia)


# ---------------------------------------------------------------- occupazione
func _occupa(pos: Vector3, raggio: float) -> void:
	var idx := _occ_x.size()
	_occ_x.append(pos.x)
	_occ_z.append(pos.z)
	_occ_r.append(raggio)
	var ext := int(ceil(raggio / OCC_CELL))
	var cx := int(floor(pos.x / OCC_CELL))
	var cz := int(floor(pos.z / OCC_CELL))
	for gx in range(cx - ext, cx + ext + 1):
		for gz in range(cz - ext, cz + ext + 1):
			var key := Vector2i(gx, gz)
			var lst: Array = _occ_grid.get(key, [])
			if lst.is_empty():
				_occ_grid[key] = lst
			lst.append(idx)


func _libero(x: float, z: float, raggio: float) -> bool:
	var cx := int(floor(x / OCC_CELL))
	var cz := int(floor(z / OCC_CELL))
	for gx in range(cx - 1, cx + 2):
		for gz in range(cz - 1, cz + 2):
			var lst = _occ_grid.get(Vector2i(gx, gz), null)
			if lst == null:
				continue
			for i in lst:
				var dx: float = x - _occ_x[i]
				var dz: float = z - _occ_z[i]
				var rr: float = raggio + _occ_r[i]
				if dx * dx + dz * dz < rr * rr:
					return false
	return true


# ---------------------------------------------------------------- cielo e luce
func _build_sky() -> void:
	# Cielo dinamico con shader: nuvole, sole, luna piena, stelle, stella cadente.
	# Il ciclo giorno/notte (CicloGiornoNotte) aggiorna uniform, luci e ambiente.
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = CIELO_SHADER
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_64

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.background_energy_multiplier = 1.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.ambient_light_sky_contribution = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.62, 0.79, 0.95)
	env.fog_light_energy = 1.0
	env.fog_density = 0.0008
	env.fog_sky_affect = 0.0        # la nebbia non deve ingrigire il cielo
	env.fog_aerial_perspective = 0.35
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.name = "Sole"
	sun.rotation_degrees = Vector3(-48, -40, 0)
	sun.light_energy = 1.35
	sun.light_color = Color(1.0, 0.95, 0.84)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)


# ---------------------------------------------------------------- terreno
func _ground_tri(st: SurfaceTool, a: Vector2, b: Vector2, c: Vector2) -> void:
	var sc := 54.0 / 240.0
	for p in [a, b, c]:
		var v: Vector2 = p
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2((v.x + GROUND_HALF) * sc, (v.y + GROUND_HALF) * sc))
		st.add_vertex(Vector3(v.x, 0.0, v.y))


func _ground_quad_tri(st: SurfaceTool, a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	_ground_tri(st, a, b, c)
	_ground_tri(st, a, c, d)


func _z_shore_suolo(x: float) -> float:
	return -238.0 + 10.0 * sin(x * 0.017 + 0.5) + 4.0 * sin(x * 0.045 + 1.7) - 0.006 * pow(minf(maxf(absf(x) - 200.0, 0.0), 105.0), 2.0)


func _z_back_suolo(x: float) -> float:
	return _z_shore_suolo(x) + 44.0


func _build_ground() -> void:
	var body := StaticBody3D.new()
	body.name = "Ground"
	# prato fotografico Poly Haven CC0 (albedo + normal + roughness), piastrellato
	var m := StandardMaterial3D.new()
	m.albedo_texture = GROUND_DIFF
	m.albedo_color = Color(0.94, 0.98, 0.90)
	m.normal_enabled = true
	m.normal_texture = GROUND_NOR
	m.normal_scale = 1.0
	m.roughness_texture = GROUND_ROUGH
	m.roughness = 1.0
	m.metallic = 0.0
	m.uv1_scale = Vector3(1.0, 1.0, 1.0)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# prato esteso fino alle montagne; il prato si ferma a z_sud, dove inizia la spiaggia
	var gh := GROUND_HALF
	var z_sud := -180.0
	_ground_quad_tri(st, Vector2(-gh, z_sud), Vector2(gh, z_sud), Vector2(gh, gh), Vector2(-gh, gh))
	# fascia costiera a griglia: il prato arriva fino all'inizio della spiaggia (z_back)
	var passo := 4.0
	var nx := int(round((2.0 * gh) / passo))
	var nz := int(round((z_sud - (-gh)) / passo))
	for iz in range(nz):
		var z0 := -gh + float(iz) * passo
		var z1 := minf(z0 + passo, z_sud)
		for ix in range(nx):
			var x0 := -gh + float(ix) * passo
			var x1 := minf(x0 + passo, gh)
			var xm := (x0 + x1) * 0.5
			var limite := minf(_z_back_suolo(x0), minf(_z_back_suolo(xm), _z_back_suolo(x1)))
			if z1 <= limite:
				continue
			_ground_quad_tri(st, Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1))
	var mesh := MeshInstance3D.new()
	mesh.name = "Prato"
	mesh.mesh = st.commit()
	mesh.material_override = m
	body.add_child(mesh)
	# collisione trimesh identica al prato (foro compreso)
	var forma := mesh.mesh.create_trimesh_shape()
	forma.backface_collision = true
	var col := CollisionShape3D.new()
	col.shape = forma
	body.add_child(col)
	add_child(body)


# ---------------------------------------------------------------- sentiero
func _build_sentiero() -> void:
	# Sentiero di terra battuta dal bosco iniziale fino alla piazza del villaggio
	var ctrl: Array[Vector2] = [
		Vector2(0.0, -99.0), Vector2(0.5, -89.0), Vector2(1.6, -79.0),
		Vector2(-1.2, -69.0), Vector2(0.2, -59.0), Vector2(1.2, -49.0),
		Vector2(4.0, -43.0), Vector2(8.0, -38.0), Vector2(11.8, -33.0),
		Vector2(13.2, -27.0), Vector2(12.0, -21.0), Vector2(9.8, -15.0),
		Vector2(8.0, -9.0), Vector2(5.2, -3.0), Vector2(2.2, 2.5), Vector2(0.2, 7.0),
	]
	var punti: Array[Vector2] = []
	var passi := 7
	for i in range(ctrl.size() - 1):
		var p0: Vector2 = ctrl[max(i - 1, 0)]
		var p1: Vector2 = ctrl[i]
		var p2: Vector2 = ctrl[i + 1]
		var p3: Vector2 = ctrl[min(i + 2, ctrl.size() - 1)]
		for k in range(passi):
			var t := float(k) / float(passi)
			var t2 := t * t
			var t3 := t2 * t
			var p := 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
			punti.append(p)
	punti.append(ctrl[ctrl.size() - 1])

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var distanza := 0.0
	var largh := 1.20
	for i in range(punti.size()):
		if i > 0:
			distanza += punti[i].distance_to(punti[i - 1])
		var dirv: Vector2
		if i == 0:
			dirv = (punti[1] - punti[0]).normalized()
		elif i == punti.size() - 1:
			dirv = (punti[i] - punti[i - 1]).normalized()
		else:
			dirv = (punti[i + 1] - punti[i - 1]).normalized()
		var perp := Vector2(-dirv.y, dirv.x)
		var w := largh + 0.12 * sin(float(i) * 0.55) + 0.07 * sin(float(i) * 1.7)
		var l := punti[i] + perp * w
		var r := punti[i] - perp * w
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(0.0, distanza / 2.4))
		st.add_vertex(Vector3(l.x, 0.035, l.y))
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(1.0, distanza / 2.4))
		st.add_vertex(Vector3(r.x, 0.035, r.y))
		if i > 0:
			var i0 := (i - 1) * 2
			var i1 := i * 2
			st.add_index(i0)
			st.add_index(i0 + 1)
			st.add_index(i1)
			st.add_index(i0 + 1)
			st.add_index(i1 + 1)
			st.add_index(i1)
		if i % 2 == 0:
			_occupa(Vector3(punti[i].x, 0.0, punti[i].y), 1.45)
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = "Sentiero"
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = GROUND_DIRT
	mat.albedo_color = Color(0.72, 0.60, 0.45)
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	add_child(mi)


# ---------------------------------------------------------------- edifici
func _costruisci_edificio(nome: String, scena: PackedScene, pos: Vector3, rot_y: float, altezza: float, raggio: float, scala: float = 1.0) -> void:
	var body := StaticBody3D.new()
	body.name = nome
	body.position = pos
	body.rotation_degrees.y = rot_y
	var model := scena.instantiate() as Node3D
	model.name = "Modello"
	model.scale = Vector3.ONE * scala
	body.add_child(model)
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = raggio * scala
	shape.height = altezza * scala
	col.shape = shape
	col.position = Vector3(0, altezza * scala * 0.5, 0)
	body.add_child(col)
	add_child(body)
	_occupa(pos, raggio * scala + 0.8)


func _aggiungi_col_box(radice: Node3D, pos: Vector3, size: Vector3, yaw: float = 0.0) -> void:
	var forma := BoxShape3D.new()
	forma.size = size
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = pos
	col.rotation.y = yaw
	radice.add_child(col)


func _aggiungi_col_cil(radice: Node3D, pos: Vector3, raggio: float, altezza: float) -> void:
	var forma := CylinderShape3D.new()
	forma.radius = raggio
	forma.height = altezza
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = pos
	radice.add_child(col)


func _build_fuochi_extra() -> void:
	# Fuochi delle zone del mondo: bosco (2), area remota (2), spiaggia (2),
	# monumenti (2), villaggio (3), monte (2: domus + Pozzo). Totale 13 fuochi,
	# 4 sempre accesi (~31%): villaggio centro, area remota, spiaggia, Pozzo.
	var spiaggia: Node = null
	var extra := get_node_or_null("TerritorioExtra")
	if extra != null:
		spiaggia = extra.get_node_or_null("Spiaggia")
	for cfg in FUOCHI_EXTRA:
		var pos: Vector3 = cfg["pos"]
		if String(cfg["zona"]) == "spiaggia" and spiaggia != null and spiaggia.has_method("_quota_sabbia"):
			pos.y = float(spiaggia.call("_quota_sabbia", pos.x, pos.z)) + 0.01
		var f := FaloNuragico.new() as Node3D
		if str(cfg["nome"]) == "falo della spiaggia":
			f.name = "FaloMissioneSpiaggia"
		else:
			f.name = "FuocoExtra_" + str(cfg["zona"]) + "_" + str(f.get_instance_id())
		f.position = pos
		f.set("zona", str(cfg["zona"]))
		f.set("sempre_acceso", bool(cfg["sempre_acceso"]))
		f.set("nome_fuoco", str(cfg["nome"]))
		add_child(f)
		_occupa(pos, 2.1)


func _build_pozzo_santa_cristina() -> void:
	# Pozzo con interno visitabile: si entra dall'apertura frontale del modello (+Z locale),
	# si scende la scala interna fino alla camera a tholos sotto la torre.
	var radice := StaticBody3D.new()
	radice.name = "PozzoSantaCristina"
	radice.position = _pozzo_sc_pos
	radice.rotation_degrees.y = _pozzo_sc_rot
	radice.collision_layer = 1
	radice.collision_mask = 0
	var modello := POZZO_SC_SCENE.instantiate() as Node3D
	modello.name = "Modello"
	radice.add_child(modello)
	var interno := POZZO_INTERNO.new() as Node3D
	interno.name = "PozzoInterno"
	radice.add_child(interno)
	# recinto ovale con varco frontale (ellisse, apertura verso +Z)
	var a_ell := 5.55
	var b_ell := 9.15
	var n_seg := 20
	var ang_gap := 0.46
	for i in range(n_seg):
		var a0 := ang_gap + (TAU - 2.0 * ang_gap) * float(i) / float(n_seg)
		var a1 := ang_gap + (TAU - 2.0 * ang_gap) * float(i + 1) / float(n_seg)
		var am := (a0 + a1) * 0.5
		var px := a_ell * sin(am)
		var pz := b_ell * cos(am)
		var tang := Vector2(a_ell * cos(am), -b_ell * sin(am))
		var lung := Vector2(a_ell * (sin(a1) - sin(a0)), b_ell * (cos(a1) - cos(a0))).length() * 1.12
		var yaw := atan2(-tang.y, tang.x)
		_aggiungi_col_box(radice, Vector3(px, 1.2, pz), Vector3(lung, 2.4, 0.65), yaw)
	# pilastri del varco frontale (passaggio 1,5 m)
	_aggiungi_col_box(radice, Vector3(-1.6, 1.2, 9.0), Vector3(1.7, 2.4, 1.2))
	_aggiungi_col_box(radice, Vector3(1.6, 1.2, 9.0), Vector3(1.7, 2.4, 1.2))
	# muri laterali della casa-vestibolo (estesi fino all'innesto con la torre)
	_aggiungi_col_box(radice, Vector3(-1.80, 1.7, 1.95), Vector3(0.60, 3.4, 6.0))
	_aggiungi_col_box(radice, Vector3(1.80, 1.7, 1.95), Vector3(0.60, 3.4, 6.0))
	# facciata frontale ai lati del portale (apertura utile 1,24 m)
	_aggiungi_col_box(radice, Vector3(-1.42, 1.7, 4.90), Vector3(1.6, 3.4, 0.62))
	_aggiungi_col_box(radice, Vector3(1.42, 1.7, 4.90), Vector3(1.6, 3.4, 0.62))
	# muro di raccordo tra casa e recinto sul lato destro
	_aggiungi_col_box(radice, Vector3(3.7, 1.15, 2.9), Vector3(3.4, 2.3, 0.9))
	# torre: collisione prismatica sagomata sul profilo esterno reale del modello
	# (il cilindro centrato a z=-3.44 lasciava scoperti il retro e le spalle della
	# torre, dove il giocatore entrava nei muri visibili). Contorno ricavato dai
	# vertici del modello alla quota del giocatore, estruso da y=0 a y=6.
	var contorno := [
		Vector2(-3.12, -3.52), Vector2(-3.11, -3.83), Vector2(-3.07, -4.14),
		Vector2(-3.02, -4.42), Vector2(-2.93, -4.78), Vector2(-2.83, -5.08),
		Vector2(-2.70, -5.35), Vector2(-2.56, -5.63), Vector2(-2.37, -5.87),
		Vector2(-2.15, -6.09), Vector2(-1.93, -6.30), Vector2(-1.67, -6.47),
		Vector2(-1.40, -6.64), Vector2(-1.10, -6.76), Vector2(-0.78, -6.84),
		Vector2(-0.46, -6.89), Vector2(-0.12, -6.93), Vector2(0.22, -6.91),
		Vector2(0.56, -6.88), Vector2(0.87, -6.82), Vector2(1.18, -6.72),
		Vector2(1.46, -6.59), Vector2(1.73, -6.44), Vector2(1.98, -6.27),
		Vector2(2.18, -6.06), Vector2(2.38, -5.84), Vector2(2.55, -5.59),
		Vector2(2.69, -5.32), Vector2(2.84, -5.03), Vector2(2.95, -4.71),
		Vector2(3.04, -4.40), Vector2(3.10, -3.80), Vector2(3.10, -3.42),
		Vector2(3.06, -3.09), Vector2(3.02, -2.81), Vector2(2.94, -2.48),
		Vector2(2.85, -2.17), Vector2(2.71, -1.85), Vector2(2.59, -1.60),
		Vector2(2.44, -1.32), Vector2(2.41, -1.28), Vector2(2.20, -1.02),
		Vector2(2.14, -0.96), Vector2(2.01, -0.86), Vector2(-2.10, -0.92),
		Vector2(-2.16, -0.95), Vector2(-2.22, -1.01), Vector2(-2.38, -1.21),
		Vector2(-2.55, -1.46), Vector2(-2.57, -1.49), Vector2(-2.69, -1.75),
		Vector2(-2.80, -2.00), Vector2(-2.92, -2.30), Vector2(-2.99, -2.58),
		Vector2(-3.05, -2.89),
	]
	var punti := PackedVector3Array()
	for p in contorno:
		var pv: Vector2 = p
		punti.append(Vector3(pv.x, 0.0, pv.y))
		punti.append(Vector3(pv.x, 6.0, pv.y))
	var forma_torre := ConvexPolygonShape3D.new()
	forma_torre.points = punti
	var col_torre := CollisionShape3D.new()
	col_torre.name = "CollisioneTorreBase"
	col_torre.shape = forma_torre
	radice.add_child(col_torre)
	add_child(radice)


func _build_nuraghe() -> void:
	# Nuraghe 1 monotorre visitabile: interno a tholos sotto la torre, porta
	# sul fronte (+Z) e varco nella collisione per entrarci camminando.
	_costruisci_nuraghe_visitabile("Nuraghe", NURAGHE_SCENE, NURAGHE_POS, 0.0, NURAGHE_SCALA,
		NURAGHE_RAGGIO_COLLISIONE, 10.085, 10.10, Vector3.ONE, Vector2.ZERO)
	# Nuraghe Monotorre 2 monotorre visitabile: stesso interno, sommità più ampia e spostata
	_costruisci_nuraghe_visitabile("Nuraghe2", NURAGHE2_SCENE, NURAGHE2_POS, 180.0, NURAGHE_SCALA,
		NURAGHE2_RAGGIO_COLLISIONE, 11.16, 999.0, Vector3(1.25, 1.12, 1.25), Vector2(-0.12, -2.55))
	# Complessi visitabili: Nuraghe Quadrilobato (4 camere, 3 corridoi, 2 scale + terrazza)
	# e Losa (2 camere, scala + terrazza), con collisione ad anello sul profilo.
	# Nuraghe Quadrilobato: la porta e' sul bastione sinistro rivolto verso la capanna
	# del Capotribu (coordinate modello x=-10.5, z=+6.97, normale esterna ruotata).
	_costruisci_complesso_visitabile("NuragheSantuAntine", SANTUANTINE_SCENE, SANTUANTINE_POS, 90.0,
		NURAGHE_SCALA_GRANDE, SANTUANTINE_RAGGIO_COLLISIONE, "santuantine", PROF_SANTU,
		Vector2(-10.5, 6.97), 0.060, 25.10, 999.0, Vector2(0.40, -8.21))
	# Losa: porta incassata al centro del fronte (x=0, z=+12.62).
	_costruisci_complesso_visitabile("NuragheLosa", LOSA_SCENE, LOSA_POS, -90.0,
		NURAGHE_SCALA_GRANDE, LOSA_RAGGIO_COLLISIONE, "losa", PROF_LOSA,
		Vector2(0.0, 12.62), 0.072, 21.95, 999.0, Vector2(0.55, -0.58))
	# Fuochi notturni in cima alle torri: piccoli sui monotorre, medio su
	# Nuraghe Quadrilobato, grande su Nuraghe Trilobato.
	_aggiungi_fuoco_torre("Nuraghe", Vector3(0.15, 10.55, -0.10), NURAGHE_SCALA, 0.55)
	_aggiungi_fuoco_torre("Nuraghe2", Vector3(-0.09, 11.54, -2.02), NURAGHE_SCALA, 0.55)
	_aggiungi_fuoco_torre("NuragheSantuAntine", Vector3(0.30, 25.40, -4.55), NURAGHE_SCALA_GRANDE, 0.90)
	_aggiungi_fuoco_torre("NuragheLosa", Vector3(0.30, 22.23, -0.32), NURAGHE_SCALA_GRANDE, 1.40)


func _costruisci_nuraghe_visitabile(nome: String, scena: PackedScene, pos: Vector3, rot_y: float,
		scala: float, raggio: float, sommita_modello: float, taglio_balaustra: float,
		scala_terrazza: Vector3, offset_terrazza: Vector2) -> void:
	var corpo := StaticBody3D.new()
	corpo.name = nome
	corpo.position = pos
	corpo.rotation_degrees.y = rot_y
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	var modello := scena.instantiate() as Node3D
	modello.name = "Modello"
	modello.scale = Vector3.ONE * scala
	_rimuovi_balaustra_sommita(modello, taglio_balaustra)
	corpo.add_child(modello)
	# collisione ad anello (non un cilindro pieno) con varco sul fronte +Z
	# allineato alla porta del modello: il giocatore puo' raggiungere la soglia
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
	# interno visitabile: sotto la torre, stessa posizione e rotazione
	var interno := NURAGHE_INTERNO.new() as Node3D
	interno.name = "NuragheInterno"
	var porta_w := corpo.to_global(Vector3(0.0, 0.05, 3.72))
	var fronte_w := corpo.global_transform.basis.z.normalized()
	interno.set("esterno_x", porta_w.x)
	interno.set("esterno_z", porta_w.z)
	interno.set("esterno_y", porta_w.y)
	interno.set("esterno_fx", fronte_w.x)
	interno.set("esterno_fz", fronte_w.z)
	interno.set("sommita_altezza", sommita_modello * scala)
	interno.set("terrazza_scala", scala_terrazza)
	interno.set("terrazza_offset", offset_terrazza)
	interno.position = Vector3(0.0, -30.0, 0.0)
	corpo.add_child(interno)
	_occupa(pos, raggio * scala + 0.8)


func _raggio_profilo(prof: Array, gradi: float) -> float:
	var deg := fposmod(gradi, 360.0)
	for i in range(prof.size()):
		var a0 := float(prof[i][0])
		var r0 := float(prof[i][1])
		var ni := (i + 1) % prof.size()
		var a1 := float(prof[ni][0])
		if a1 <= a0:
			a1 += 360.0
		var d := deg
		if d < a0:
			d += 360.0
		if d >= a0 and d <= a1:
			return lerpf(r0, float(prof[ni][1]), (d - a0) / maxf(a1 - a0, 0.001))
	return float(prof[0][1])


func _costruisci_complesso_visitabile(nome: String, scena: PackedScene, pos: Vector3, rot_y: float,
		scala: float, raggio: float, tipo: String, prof: Array, porta_model: Vector2, gap_half: float,
		sommita_modello: float, taglio: float, offset_terrazza: Vector2) -> void:
	var corpo := StaticBody3D.new()
	corpo.name = nome
	corpo.position = pos
	corpo.rotation_degrees.y = rot_y
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	var modello := scena.instantiate() as Node3D
	modello.name = "Modello"
	modello.scale = Vector3.ONE * scala
	_rimuovi_balaustra_sommita(modello, taglio)
	corpo.add_child(modello)
	# collisione ad anello che segue il profilo della facciata, con varco porta
	# centrato nella direzione reale della porta (porta_model: x,z nel modello)
	var ang_porta := atan2(porta_model.x, porta_model.y)
	var n_seg := 72
	var span := TAU - 2.0 * gap_half
	for i in range(n_seg):
		var a0 := ang_porta + gap_half + span * float(i) / float(n_seg)
		var a1 := ang_porta + gap_half + span * float(i + 1) / float(n_seg)
		var am := (a0 + a1) * 0.5
		var r := _raggio_profilo(prof, rad_to_deg(am)) * scala
		var chord := 2.0 * r * sin((a1 - a0) * 0.5) * 1.12
		_aggiungi_col_box(corpo, Vector3(sin(am) * r, 4.0, cos(am) * r), Vector3(chord, 8.0, 1.6), am)
	if tipo == "losa":
		# ali del vestibolo d'ingresso (la porta di Losa e' incassata)
		for side in [-1.0, 1.0]:
			_aggiungi_col_box(corpo, Vector3(side * 2.45, 2.0, 25.2), Vector3(0.7, 4.0, 4.8))
	add_child(corpo)
	var interno := NURAGHE_COMPLESSO.new() as Node3D
	interno.name = "NuragheInterno"
	var porta_w := corpo.to_global(Vector3(porta_model.x * scala, 0.05, porta_model.y * scala))
	var dir_loc := Vector3(porta_model.x, 0.0, porta_model.y).normalized()
	var fronte_w := (corpo.global_transform.basis * dir_loc).normalized()
	interno.set("tipo", tipo)
	interno.set("esterno_x", porta_w.x)
	interno.set("esterno_z", porta_w.z)
	interno.set("esterno_y", porta_w.y)
	interno.set("esterno_fx", fronte_w.x)
	interno.set("esterno_fz", fronte_w.z)
	interno.set("sommita_altezza", sommita_modello * scala)
	interno.set("terrazza_offset", offset_terrazza)
	interno.position = Vector3(0.0, -30.0, 0.0)
	corpo.add_child(interno)
	_occupa(pos, raggio * scala + 0.8)


func _rimuovi_balaustra_sommita(modello: Node3D, soglia: float = 10.10) -> void:
	# La terrazza sommitale in pietra sostituisce la vecchia balaustra lignea:
	# elimina i triangoli del modello esterno sopra la quota indicata.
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


func _aggiungi_fuoco_torre(nome_edificio: String, pos_locale_modello: Vector3, scala_edificio: float, dimensione: float) -> void:
	var corpo := get_node_or_null(nome_edificio) as Node3D
	if corpo == null:
		return
	var fuoco := FUOCO_TORRE.new() as Node3D
	fuoco.name = "FuocoTorre"
	fuoco.set("dimensione", dimensione)
	fuoco.position = pos_locale_modello * scala_edificio
	corpo.add_child(fuoco)


func _build_tomba() -> void:
	# Tomba dei giganti lontana dal villaggio e da Losa, in zona sud-ovest
	_costruisci_edificio("TombaGiganti", TOMBA_SCENE, TOMBA_POS, 40.0, TOMBA_ALTEZZA, TOMBA_RAGGIO_COLLISIONE)


func _build_area_remota() -> void:
	# Nuova area a sud-est, lontana da tutto il resto: tre monumenti immersi nel bosco
	_costruisci_nuraghe_visitabile("Nuraghe12", NURAGHE12_SCENE, NURAGHE12_POS, -42.0, NURAGHE_SCALA,
		NURAGHE12_RAGGIO_COLLISIONE, 14.15, 999.0, Vector3(1.08, 1.0, 1.08), Vector2(0.01, -0.56))
	_aggiungi_fuoco_torre("Nuraghe12", Vector3(-0.04, 14.45, -0.47), NURAGHE_SCALA, 0.55)
	_costruisci_edificio("PozzoSuTempiesu", POZZO_SCENE, POZZO_POS, -45.0, POZZO_ALTEZZA, POZZO_RAGGIO_COLLISIONE)
	_costruisci_edificio("TombaGiganti2", TOMBA2_SCENE, TOMBA2_POS, -25.0, TOMBA2_ALTEZZA, TOMBA2_RAGGIO_COLLISIONE)


func _build_fonti_nuragiche() -> void:
	# Una fonte nuragica vicino al Nuraghe Monotorre 12, una vicino al Nuraghe Trilobato e
	# una vicino al fiume a nord-ovest.
	var rotazioni := {"Nuraghe12": 35.0, "Losa": 270.0, "FiumeNO": 135.0}
	for chiave in FONTI_POS.keys():
		var k := str(chiave)
		var pos: Vector3 = FONTI_POS[k]
		var radice := Node3D.new()
		radice.name = "FonteNuragica_" + k
		radice.position = pos
		radice.rotation_degrees.y = float(rotazioni.get(k, 0.0))
		add_child(radice)
		var modello := FONTE_NURAGICA.instantiate() as Node3D
		modello.name = "Modello"
		radice.add_child(modello)
		# collisione scatolare della fonte (ingombro pietra + vasca)
		var corpo := StaticBody3D.new()
		corpo.name = "CollisioneFonte"
		corpo.collision_layer = 1
		corpo.collision_mask = 0
		radice.add_child(corpo)
		var forma := BoxShape3D.new()
		forma.size = Vector3(2.9, 2.2, 2.2)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(0.0, 1.1, 0.0)
		corpo.add_child(col)
		# cliccando/interagendo sulla fonte si recupera +30% di energia
		var inter := FONTE_NURAGICA_SCRIPT.new() as Interactable
		inter.name = "FonteInteragibile"
		radice.add_child(inter)
		_occupa(pos, 3.8)


func _build_fauna_villaggio() -> void:
	# 6 pecore sparse nel villaggio (di giorno) e 15 cinghiali notturni
	# lungo il perimetro del gioco; le pecore di notte non si vedono.
	var fauna := FAUNA_VILLAGGIO.new() as Node3D
	fauna.name = "FaunaVillaggio"
	fauna.set("village", self)
	add_child(fauna)


func _build_casa_pastore_fiume() -> void:
	# Clone della Casa del Pastore con interni, recinto (8 pecore dentro) e
	# 5 pecore fuori attorno alla casa; vicino al fiume e al Nuraghe Monotorre 12.
	_occupa(CASA_FIUME_POS, 8.5)
	_occupa(CASA_FIUME_POS + Vector3(-9.6, 0.0, 7.4), 8.0)
	var casa := CASA_FIUME.new() as Node3D
	casa.name = "CasaPastoreFiume"
	casa.position = CASA_FIUME_POS
	add_child(casa)


func _build_huts() -> void:
	# 3 capanne tipo 1 vicino al nuraghe 1 (spostate per il nuraghe +30%), orientate diversamente
	var capanne1 := [
		{"pos": NURAGHE_POS + Vector3(-8.6, 0.0, 4.1), "rot": 28.0},
		{"pos": NURAGHE_POS + Vector3(8.8, 0.0, -3.2), "rot": 205.0},
		{"pos": NURAGHE_POS + Vector3(1.5, 0.0, 9.0), "rot": 300.0},
	]
	for i in capanne1.size():
		_costruisci_edificio("Capanna%d" % (i + 1), CAPANNA_SCENE, capanne1[i]["pos"], float(capanne1[i]["rot"]), CAPANNA_ALTEZZA, CAPANNA_RAGGIO_COLLISIONE)

	# 5 capanne tipo 2 intorno al nuraghe 1 (anello di 10,8 m, angoli scelti per non sovrapporsi)
	var angoli1 := [120.0, 190.0, 235.0, 280.0, 325.0]
	var rot1 := [60.0, 240.0, 15.0, 300.0, 170.0]
	for i in angoli1.size():
		var ang := deg_to_rad(float(angoli1[i]))
		var p := NURAGHE_POS + Vector3(cos(ang) * 10.8, 0.0, sin(ang) * 10.8)
		_costruisci_edificio("Capanna2_N1_%d" % (i + 1), CAPANNA2_SCENE, p, float(rot1[i]), CAPANNA2_ALTEZZA, CAPANNA2_RAGGIO_COLLISIONE)

	# 5 capanne tipo 2 intorno al nuraghe 2 (anello di 10 m; il varco a nord resta libero)
	var angoli2 := [30.0, 90.0, 150.0, 210.0, 330.0]
	for i in angoli2.size():
		var ang := deg_to_rad(float(angoli2[i]))
		var p := NURAGHE2_POS + Vector3(cos(ang) * 12.6, 0.0, sin(ang) * 12.6)
		_costruisci_edificio("Capanna2_N2_%d" % (i + 1), CAPANNA2_SCENE, p, float(angoli2[i]) + 180.0, CAPANNA2_ALTEZZA, CAPANNA2_RAGGIO_COLLISIONE)

	# una sola capanna delle riunioni, presso la piazza del villaggio
	_costruisci_edificio("CapannaRiunioni", RIUNIONI_SCENE, RIUNIONI_POS, 90.0, RIUNIONI_ALTEZZA, RIUNIONI_RAGGIO_COLLISIONE)


func _build_lotti_villaggio() -> void:
	# Primi lotti acquistabili nelle aree libere attorno al villaggio.
	var lotti := LOTTI_VILLAGGIO.new() as Node3D
	lotti.name = "LottiVillaggio"
	lotti.set("village", self)
	add_child(lotti)


func _build_capanna_visitabile() -> void:
	# Capanna circolare con interno visitabile vicino al Nuraghe Quadrilobato.
	# Misure: muratura Ø 7,0 m, h 2,4 m, spessore 0,6 m; ingresso 1,2 x 1,9 m;
	# tetto conico Ø 7,4 m; pavimento Ø 5,8 m.
	var corpo := StaticBody3D.new()
	corpo.name = "CapannaVisitabile"
	corpo.position = CAP_VIS_POS
	corpo.rotation.y = deg_to_rad(CAP_VIS_ROT)
	add_child(corpo)

	var muro := CAP_VIS_MURO.instantiate() as Node3D
	muro.name = "Muro"
	corpo.add_child(muro)
	var pavimento := CAP_VIS_PAVIMENTO.instantiate() as Node3D
	pavimento.name = "Pavimento"
	corpo.add_child(pavimento)
	var tetto := CAP_VIS_TETTO.instantiate() as Node3D
	tetto.name = "Tetto"
	tetto.position.y = 2.4
	corpo.add_child(tetto)
	var arredi := CAP_VIS_ARREDI.instantiate() as Node3D
	arredi.name = "ArrediInterni"
	arredi.position = Vector3(0.0, 0.0, -0.85)
	corpo.add_child(arredi)

	# forno-fucina in pietra sul lato sinistro, con fuoco acceso e animato
	var forno := CAP_VIS_FORNO.instantiate() as Node3D
	forno.name = "FornoFucina"
	forno.position = Vector3(-1.70, 0.02, -0.40)
	forno.rotation.y = deg_to_rad(35.0)
	corpo.add_child(forno)
	var fiamma := CAP_VIS_FIAMMA.new() as Node3D
	fiamma.name = "FuocoFucina"
	fiamma.position = Vector3(0.0, 0.36, 0.56)
	forno.add_child(fiamma)
	# Anche la fucina della capanna permette di accendere la torcia.
	var acc_fucina := TorchIgnitionComponent.new()
	acc_fucina.name = "AccensioneTorciaFucina"
	acc_fucina.fuel_name = "fuoco della fucina"
	acc_fucina.position = Vector3(0.0, 0.25, 0.05)
	fiamma.add_child(acc_fucina)
	# scaffale con vasi sul lato destro
	var scaffale := CAP_VIS_SCAFFALE.instantiate() as Node3D
	scaffale.name = "ScaffaleVasi"
	scaffale.position = Vector3(1.55, 0.02, -1.95)
	scaffale.rotation.y = deg_to_rad(-38.5)
	corpo.add_child(scaffale)

	# Capotribu e oggetti della Missione 1: solo nel gioco, non nella visita.
	if not GameState.modo_visita:
		_aggiungi_capo_capanna(corpo)
		_aggiungi_oggetti_capanna(corpo)
	_aggiungi_fumo_capanna(corpo)

	# luce calda interna per rendere leggibile l'interno anche di giorno
	var luce := OmniLight3D.new()
	luce.name = "LuceInterna"
	luce.position = Vector3(0.0, 2.05, 0.15)
	luce.light_color = Color(1.0, 0.78, 0.50)
	luce.light_energy = 1.5
	luce.omni_range = 6.5
	luce.shadow_enabled = false
	corpo.add_child(luce)

	# Collisione muratura: 24 settori attorno all'anello, con varco frontale (ingresso)
	var r_medio := 3.2
	var spessore := 0.6
	var altezza := 2.4
	var gap := deg_to_rad(11.5)
	var settori := 24
	var passo := (TAU - 2.0 * gap) / float(settori)
	for i in range(settori):
		var a0 := gap + passo * float(i)
		var ac := a0 + passo * 0.5
		var larghezza := 2.0 * r_medio * sin(passo * 0.5) * 1.05
		var forma := BoxShape3D.new()
		forma.size = Vector3(larghezza, altezza, spessore)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(sin(ac) * r_medio, altezza * 0.5, cos(ac) * r_medio)
		col.rotation.y = ac
		corpo.add_child(col)
	# architrave sopra l'ingresso (luce 1,2 m x 1,9 m)
	var architrave := BoxShape3D.new()
	architrave.size = Vector3(1.5, 0.5, spessore)
	var col_arch := CollisionShape3D.new()
	col_arch.shape = architrave
	col_arch.position = Vector3(0.0, 1.9 + 0.25, r_medio)
	corpo.add_child(col_arch)
	# tetto: collisione cilindrica (sopra i 2,4 m) per la telecamera
	var forma_tetto := CylinderShape3D.new()
	forma_tetto.radius = 3.4
	forma_tetto.height = 2.4
	var col_tetto := CollisionShape3D.new()
	col_tetto.shape = forma_tetto
	col_tetto.position = Vector3(0.0, 2.4 + 1.2, 0.0)
	corpo.add_child(col_tetto)
	# collisioni arredi interni (banco, forno, scaffale)
	var forma_banco := BoxShape3D.new()
	forma_banco.size = Vector3(1.15, 0.55, 1.9)
	var col_banco := CollisionShape3D.new()
	col_banco.shape = forma_banco
	col_banco.position = Vector3(0.0, 0.28, -0.30)
	corpo.add_child(col_banco)
	var forma_forno := CylinderShape3D.new()
	forma_forno.radius = 0.86
	forma_forno.height = 1.25
	var col_forno := CollisionShape3D.new()
	col_forno.shape = forma_forno
	col_forno.position = Vector3(-1.70, 0.625, -0.40)
	corpo.add_child(col_forno)
	var forma_scaffale := BoxShape3D.new()
	forma_scaffale.size = Vector3(1.65, 1.55, 0.36)
	var col_scaffale := CollisionShape3D.new()
	col_scaffale.shape = forma_scaffale
	col_scaffale.position = Vector3(1.55, 0.80, -1.95)
	col_scaffale.rotation.y = deg_to_rad(-38.5)
	corpo.add_child(col_scaffale)

	# tiene libero il passaggio davanti alla porta e l'area attorno
	_occupa(CAP_VIS_POS, 4.4)
	var dir_avanti := Vector3(sin(deg_to_rad(CAP_VIS_ROT)), 0.0, cos(deg_to_rad(CAP_VIS_ROT)))
	_occupa(CAP_VIS_POS + dir_avanti * 3.6, 1.2)


func _aggiungi_capo_capanna(corpo: StaticBody3D) -> void:
	# Il Capotribu sta in piedi davanti al fuoco della capanna, rivolto verso
	# l'ingresso: quando il giocatore entra si gira a guardarlo, si muove e parla.
	# Posizione lontana dal forno e dal tavolo, gambe e piedi sempre visibili.
	var pos_loc := Vector3(-1.25, 0.02, 1.15)
	var yaw := PI

	var capo := QuestNPC.new()
	capo.name = "CapoCapanna"
	capo.npc_id = "capotribu"
	capo.display_name = "Capotribu nuragico"
	capo.model_scene = PERSONAGGI_VILLAGGIO["Capotribu"]
	capo.body_height = 1.62
	capo.quest_offer_id = "prova_capotribu"
	capo.seated_animation = &""
	capo.auto_explain_on_enter = true
	capo.explain_radius = 4.9
	capo.dialogue_text = "Il villaggio ha bisogno dell'acqua del Pozzo Sacro Cristina, in cima al Monte Pulchiana. Prendi la torcia e il vaso sul tavolo qui dentro. Nella camera del Nuraghe Monotorre 1 troverai la tavola per il ponte antico. Sul sentiero verso il monte c'e' un ponte antico rotto al centro: posa la tavola per attraversarlo. Alla seconda domus accendi la torcia al fuoco accanto alla domus, entra nella grotta e prosegui verso il Pozzo; riempi il vaso alla vasca e torna da me! Se ti stanchi, riposa 10 secondi, mangia un cibo o clicca una fonte nuragica: recuperi energia (+30%)."
	capo.active_text = "Il Pozzo Sacro Cristina si trova in cima al sentiero del Monte Pulchiana."
	capo.delivery_text = "Hai riportato l'acqua del Pozzo Sacro Cristina! Consegnala a me: il villaggio tornera' a vivere."
	capo.completed_text = "Grazie, Custode dell'acqua! Hai dimostrato coraggio, ingegno e rispetto per l'acqua: il villaggio non dimentichera' la tua impresa."
	capo.position = pos_loc
	capo.rotation.y = yaw
	corpo.add_child(capo)


func _aggiungi_oggetti_capanna(corpo: StaticBody3D) -> void:
	# tavolino di legno dedicato agli oggetti della missione, a destra entrando
	var tavolo := StaticBody3D.new()
	tavolo.name = "TavoloMissione"
	tavolo.position = Vector3(1.55, 0.0, 0.95)
	tavolo.collision_layer = 1
	tavolo.collision_mask = 0
	tavolo.set_meta("superficie_audio", "legno")
	corpo.add_child(tavolo)
	var legno := StandardMaterial3D.new()
	legno.albedo_color = Color(0.42, 0.28, 0.15)
	legno.roughness = 0.9
	var piano := MeshInstance3D.new()
	piano.name = "Piano"
	var bm := BoxMesh.new()
	bm.size = Vector3(1.25, 0.08, 0.75)
	piano.mesh = bm
	piano.material_override = legno
	piano.position = Vector3(0.0, 0.56, 0.0)
	tavolo.add_child(piano)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.25, 0.55, 0.75)
	cs.shape = bs
	cs.position = Vector3(0.0, 0.275, 0.0)
	tavolo.add_child(cs)
	for sx in [-0.52, 0.52]:
		for sz in [-0.28, 0.28]:
			var gamba := MeshInstance3D.new()
			gamba.name = "Gamba"
			var gm := BoxMesh.new()
			gm.size = Vector3(0.08, 0.52, 0.08)
			gamba.mesh = gm
			gamba.material_override = legno
			gamba.position = Vector3(sx, 0.26, sz)
			tavolo.add_child(gamba)
	# Nella capanna del Capotribu si possono prendere: torcia e vaso.
	# La tavola (e la pagnotta) sono nella camera del Nuraghe Monotorre 1.
	var oggetti := [
		{"id": "torcia", "nome": "Torcia", "pos": Vector3(1.27, 0.61, 0.84), "rot": Vector3(0.0, 0.0, -8.0)},
		{"id": "vaso", "nome": "Vaso nuragico", "pos": Vector3(1.84, 0.61, 0.86), "rot": Vector3(0.0, 25.0, 0.0)},
	]
	for voce in oggetti:
		var id: String = str(voce["id"])
		var tc := ToolComponent.new()
		tc.name = "OggettoCapanna_" + id
		tc.tool_id = id
		tc.display_name = str(voce["nome"])
		tc.position = voce["pos"]
		tc.visual_rotation_deg = voce["rot"]
		tc.area_height = 0.45
		corpo.add_child(tc)


func _aggiungi_fumo_capanna(corpo: StaticBody3D) -> void:
	# Fumo visibile da fuori, che esce dal tetto sopra il fuoco della capanna.
	var tex := GradientTexture2D.new()
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	var gtext := Gradient.new()
	gtext.set_color(0, Color(1, 1, 1, 1))
	gtext.set_color(1, Color(1, 1, 1, 0))
	gtext.add_point(0.45, Color(1, 1, 1, 0.55))
	tex.gradient = gtext
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = tex
	mat.albedo_color = Color(0.74, 0.76, 0.80, 1.0)
	mat.vertex_color_use_as_albedo = true
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := QuadMesh.new()
	quad.size = Vector2(1.9, 1.9)
	quad.material = mat
	var fumo := CPUParticles3D.new()
	fumo.name = "FumoCapanna"
	fumo.mesh = quad
	fumo.amount = 96
	fumo.lifetime = 10.5
	fumo.preprocess = 5.5
	fumo.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	fumo.emission_sphere_radius = 0.50
	fumo.direction = Vector3(0.05, 1.0, 0.0)
	fumo.spread = 11.0
	fumo.gravity = Vector3(0.42, 0.55, 0.08)
	fumo.initial_velocity_min = 0.55
	fumo.initial_velocity_max = 1.20
	fumo.scale_amount_min = 1.0
	fumo.scale_amount_max = 2.2
	var curva := Curve.new()
	curva.add_point(Vector2(0.0, 0.55))
	curva.add_point(Vector2(0.25, 1.25))
	curva.add_point(Vector2(0.65, 3.0))
	curva.add_point(Vector2(1.0, 5.8))
	fumo.scale_amount_curve = curva
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.80, 0.81, 0.84, 0.0))
	ramp.set_color(1, Color(0.66, 0.68, 0.72, 0.0))
	ramp.add_point(0.10, Color(0.92, 0.93, 0.96, 0.88))
	ramp.add_point(0.55, Color(0.78, 0.80, 0.84, 0.68))
	ramp.add_point(0.82, Color(0.68, 0.70, 0.74, 0.32))
	fumo.color_ramp = ramp
	fumo.emitting = true
	fumo.position = Vector3(0.0, 5.1, 0.0)
	corpo.add_child(fumo)


# ---------------------------------------------------------------- ambiente
func _piazza_scena(nome: String, scena: PackedScene, rng: RandomNumberGenerator, scala_min: float, scala_max: float, raggio: float, occupa: bool = true, centro: Vector3 = Vector3.ZERO, estensione: float = 42.0, filtro_lontana: int = 0) -> Node3D:
	var tentativi := 60 if filtro_lontana == 0 else 220
	for tentativo in tentativi:
		var x := centro.x + rng.randf_range(-estensione, estensione)
		var z := centro.z + rng.randf_range(-estensione, estensione)
		if filtro_lontana > 0 and not _zona_lontana(x, z):
			continue
		if filtro_lontana < 0 and _zona_lontana(x, z):
			continue
		if not _libero(x, z, raggio):
			continue
		var n := scena.instantiate() as Node3D
		n.name = nome
		var s := rng.randf_range(scala_min, scala_max)
		n.position = Vector3(x, 0.0, z)
		n.scale = Vector3.ONE * s
		n.rotation.y = rng.randf_range(0.0, TAU)
		add_child(n)
		if scena == ENV_PINO or scena == ENV_QUERCIA or scena == ENV_ULIVO:
			_prepara_billboard(n)
		if scena == ENV_LECCIO:
			_collisione_cerchio(Vector3(x, 0.0, z), 0.55 * s, 4.5 * s)
		elif scena == ENV_PINO:
			_collisione_cerchio(Vector3(x, 0.0, z), 0.38 * s, 5.0 * s)
		elif scena == ENV_QUERCIA:
			_collisione_cerchio(Vector3(x, 0.0, z), 0.70 * s, 4.5 * s)
		elif scena == ENV_ULIVO:
			_collisione_cerchio(Vector3(x, 0.0, z), 0.72 * s, 3.2 * s)
		elif scena == ENV_BOULDER:
			_collisione_cerchio(Vector3(x, 0.0, z), 0.95 * s, 1.1 * s)
		elif scena == ENV_CESPUGLIO:
			_collisione_cerchio(Vector3(x, 0.0, z), 0.65 * s, 0.8 * s)
		elif scena == ENV_ARBUSTO:
			_collisione_cerchio(Vector3(x, 0.0, z), 0.55 * s, 0.85 * s)
		if occupa:
			_occupa(Vector3(x, 0.0, z), raggio * s)
		return n
	return null


func _prepara_billboard(n: Node3D) -> void:
	# alberi a pannelli incrociati: alpha scissor, double-sided, niente ombre quadrate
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


func _collisione_cerchio(pos: Vector3, raggio: float, altezza: float) -> void:
	# collisione cilindrica sul terreno per alberi, massi, cespugli, arbusti
	var body := StaticBody3D.new()
	body.name = "CollisioneOggetto"
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0
	var forma := CylinderShape3D.new()
	forma.radius = raggio
	forma.height = maxf(altezza, 0.2)
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position = Vector3(0.0, forma.height * 0.5, 0.0)
	body.add_child(col)
	add_child(body)


func _albero_fisso(nome: String, pos: Vector3, scala: float, rot: float) -> void:
	var n := ENV_LECCIO.instantiate() as Node3D
	n.name = nome
	n.position = pos
	n.scale = Vector3.ONE * scala
	n.rotation.y = rot
	add_child(n)
	_occupa(pos, 1.5)
	_collisione_cerchio(pos, 0.55 * scala, 4.5 * scala)


func _build_vegetation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	# Lecci (Poly Haven island_tree_02, quercia sempreverde mediterranea):
	# due grandi alberi vicino al Nuraghe Monotorre 2, come nell'ambientazione di riferimento
	_albero_fisso("Leccio_N2_1", NURAGHE2_POS + Vector3(-8.0, 0.0, -11.5), 1.35, 0.4)
	_albero_fisso("Leccio_N2_2", NURAGHE2_POS + Vector3(8.4, 0.0, -12.2), 1.20, 2.3)
	for i in range(3):
		_piazza_scena("Leccio%d" % i, ENV_LECCIO, rng, 1.0, 1.35, 3.2)
	# cespugli della macchia (Poly Haven weed_plant_02): sparsi e attorno al Nuraghe Monotorre 2
	for i in range(9):
		_piazza_scena("Cespuglio%d" % i, ENV_CESPUGLIO, rng, 0.9, 1.6, 1.2)
	for i in range(5):
		_piazza_scena("CespuglioN2_%d" % i, ENV_CESPUGLIO, rng, 0.9, 1.5, 1.1, true, NURAGHE2_POS + Vector3(0.0, 0.0, -7.0), 14.0)
	# arbusti (Poly Haven shrub_03)
	for i in range(8):
		_piazza_scena("Arbusto%d" % i, ENV_ARBUSTO, rng, 0.9, 1.4, 0.9)
	# felci e fiori
	for i in range(8):
		_piazza_scena("Felce%d" % i, ENV_FELCE, rng, 0.7, 1.25, 1.0)
	for i in range(10):
		_piazza_scena("Fiore%d" % i, ENV_FIORE, rng, 0.8, 1.2, 0.8)
	# massi grandi (Poly Haven boulder)
	for i in range(10):
		_piazza_scena("Masso%d" % i, ENV_BOULDER, rng, 0.30, 0.70, 1.8, i >= 3)
	# pietre piccole (stesso masso decimato a 400 triangoli), tante e sparse
	for i in range(48):
		_piazza_scena("Sasso%d" % i, ENV_SASSO, rng, 0.05, 0.16, 0.35, false)
	# macchia mediterranea, alberi, massi, sassi ed erba attorno alle due nuove zone
	_build_zone_nuraghe()
	# bosco fitto attorno all'area remota sud-est
	_build_vegetazione_remota()
	# bosco fitto iniziale attorno al punto di partenza, con sentiero centrale
	_build_bosco_iniziale()
	# pini, querce e ulivi nel paesaggio
	_build_nuovi_alberi()


func _build_nuovi_alberi() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8080
	# attorno al bosco iniziale
	for i in range(4):
		_piazza_scena("PinoBosco_%d" % i, ENV_PINO, rng, 0.8, 1.25, 2.4, true, BOSCO_CENTRO, 36.0)
	for i in range(4):
		_piazza_scena("QuerciaBosco_%d" % i, ENV_QUERCIA, rng, 0.8, 1.2, 3.2, true, BOSCO_CENTRO, 36.0)
	for i in range(4):
		_piazza_scena("UlivoBosco_%d" % i, ENV_ULIVO, rng, 0.8, 1.25, 2.6, true, BOSCO_CENTRO, 36.0)
	# area remota sud-est
	for i in range(3):
		_piazza_scena("PinoRemoto_%d" % i, ENV_PINO, rng, 0.8, 1.25, 2.4, true, AREA_REMOTA_CENTRO, 45.0)
	for i in range(3):
		_piazza_scena("QuerciaRemoto_%d" % i, ENV_QUERCIA, rng, 0.8, 1.2, 3.2, true, AREA_REMOTA_CENTRO, 45.0)
	for i in range(3):
		_piazza_scena("UlivoRemoto_%d" % i, ENV_ULIVO, rng, 0.8, 1.25, 2.6, true, AREA_REMOTA_CENTRO, 45.0)
	# campagna attorno al villaggio
	var c := Vector3(0.0, 0.0, 0.0)
	for i in range(3):
		_piazza_scena("PinoCampagna_%d" % i, ENV_PINO, rng, 0.8, 1.2, 2.4, true, c, 62.0)
	for i in range(3):
		_piazza_scena("QuerciaCampagna_%d" % i, ENV_QUERCIA, rng, 0.8, 1.2, 3.2, true, c, 62.0)
	for i in range(2):
		_piazza_scena("UlivoCampagna_%d" % i, ENV_ULIVO, rng, 0.8, 1.25, 2.6, true, c, 62.0)


func _build_bosco_iniziale() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5151
	# grandi alberi che incorniciano il sentiero vicino alla partenza
	_albero_fisso("LeccioBosco_1", Vector3(-5.4, 0.0, -88.0), 1.60, 0.5)
	_albero_fisso("LeccioBosco_2", Vector3(5.6, 0.0, -86.5), 1.55, 2.2)
	_albero_fisso("LeccioBosco_3", Vector3(-5.8, 0.0, -64.0), 1.45, 1.1)
	_albero_fisso("LeccioBosco_4", Vector3(6.2, 0.0, -59.0), 1.50, 2.9)
	# moltissimi lecci fitti attorno al sentiero
	for i in range(48):
		_piazza_scena("LeccioBosco_%d" % i, ENV_LECCIO, rng, 0.95, 1.65, 2.8, true, BOSCO_CENTRO, 32.0)
	# massi grandi (prima del sottobosco, cosi' trovano spazio)
	for i in range(32):
		_piazza_scena("MassoBosco_%d" % i, ENV_BOULDER, rng, 0.35, 0.9, 1.8, true, BOSCO_CENTRO, 35.0)
	# sottobosco: cespugli, arbusti, felci e fiori
	for i in range(46):
		_piazza_scena("CespuglioBosco_%d" % i, ENV_CESPUGLIO, rng, 1.0, 1.9, 1.2, true, BOSCO_CENTRO, 32.0)
	for i in range(40):
		_piazza_scena("ArbustoBosco_%d" % i, ENV_ARBUSTO, rng, 1.0, 1.7, 0.9, true, BOSCO_CENTRO, 32.0)
	for i in range(72):
		_piazza_scena("FelceBosco_%d" % i, ENV_FELCE, rng, 0.8, 1.45, 1.0, true, BOSCO_CENTRO, 32.0)
	for i in range(36):
		_piazza_scena("FioreBosco_%d" % i, ENV_FIORE, rng, 0.8, 1.3, 0.8, true, BOSCO_CENTRO, 32.0)
	# pietre piccole
	for i in range(130):
		_piazza_scena("SassoBosco_%d" % i, ENV_SASSO, rng, 0.05, 0.22, 0.35, false, BOSCO_CENTRO, 31.0)


func _build_vegetazione_remota() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261220
	var c := AREA_REMOTA_CENTRO
	# moltissimi lecci
	for i in range(42):
		_piazza_scena("LeccioRemoto_%d" % i, ENV_LECCIO, rng, 0.95, 1.55, 2.9, true, c, 43.0)
	# cespugli e arbusti della macchia sarda
	for i in range(44):
		_piazza_scena("CespuglioRemoto_%d" % i, ENV_CESPUGLIO, rng, 1.0, 1.8, 1.2, true, c, 42.0)
	for i in range(38):
		_piazza_scena("ArbustoRemoto_%d" % i, ENV_ARBUSTO, rng, 1.0, 1.6, 0.9, true, c, 42.0)
	# cespugli e arbusti sparsi e in macchie nelle zone lontane da nuraghi e case
	for i in range(28):
		_piazza_scena("CespuglioLontano_%d" % i, ENV_CESPUGLIO, rng, 1.0, 1.9, 1.25, true, Vector3.ZERO, 105.0, 1)
	for i in range(22):
		_piazza_scena("ArbustoLontano_%d" % i, ENV_ARBUSTO, rng, 1.0, 1.7, 0.9, true, Vector3.ZERO, 105.0, 1)
	var centri_lontani := [Vector3(55.0, 0.0, 15.0), Vector3(0.0, 0.0, 95.0), Vector3(95.0, 0.0, 18.0), Vector3(-95.0, 0.0, -30.0)]
	var idx_cl := 0
	for c_lont_v in centri_lontani:
		var c_lont: Vector3 = c_lont_v
		for i in range(10):
			idx_cl += 1
			_piazza_scena("CespuglioLontano_%d" % idx_cl, ENV_CESPUGLIO, rng, 1.0, 1.9, 1.25, true, c_lont, 26.0, 1)
		for i in range(8):
			idx_cl += 1
			_piazza_scena("ArbustoLontano_%d" % idx_cl, ENV_ARBUSTO, rng, 1.0, 1.7, 0.9, true, c_lont, 26.0, 1)
	# felci e fiori
	for i in range(28):
		_piazza_scena("FelceRemoto_%d" % i, ENV_FELCE, rng, 0.75, 1.3, 1.0, true, c, 41.0)
	for i in range(34):
		_piazza_scena("FioreRemoto_%d" % i, ENV_FIORE, rng, 0.8, 1.25, 0.8, true, c, 41.0)
	# molti massi grandi
	for i in range(36):
		_piazza_scena("MassoRemoto_%d" % i, ENV_BOULDER, rng, 0.35, 0.90, 1.8, true, c, 42.0)
	# moltissime pietre piccole
	for i in range(120):
		_piazza_scena("SassoRemoto_%d" % i, ENV_SASSO, rng, 0.05, 0.22, 0.35, false, c, 41.0)


func _build_zone_nuraghe() -> void:
	# RNG separato: non altera la disposizione gia' verificata del villaggio
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	_albero_fisso("Leccio_Santu_1", SANTUANTINE_POS + Vector3(-34.0, 0.0, -7.0), 1.40, 0.7)
	_albero_fisso("Leccio_Santu_2", SANTUANTINE_POS + Vector3(32.0, 0.0, 15.0), 1.25, 2.1)
	_albero_fisso("Leccio_Losa_1", LOSA_POS + Vector3(-39.0, 0.0, -8.0), 1.35, 1.1)
	_albero_fisso("Leccio_Losa_2", LOSA_POS + Vector3(38.0, 0.0, 12.0), 1.30, 2.8)
	for zona in [
		{"nome": "Santu", "pos": SANTUANTINE_POS},
		{"nome": "Losa", "pos": LOSA_POS},
	]:
		var c: Vector3 = zona["pos"]
		var n: String = zona["nome"]
		# lecci attorno al complesso
		for i in range(5):
			_piazza_scena("Leccio%s_%d" % [n, i], ENV_LECCIO, rng, 1.05, 1.45, 2.8, true, c, 38.0)
		# cespugli e arbusti tipici della macchia sarda, fitti attorno alla base
		for i in range(16):
			_piazza_scena("Cespuglio%s_%d" % [n, i], ENV_CESPUGLIO, rng, 1.0, 1.8, 1.15, true, c, 35.0)
		for i in range(14):
			_piazza_scena("Arbusto%s_%d" % [n, i], ENV_ARBUSTO, rng, 1.0, 1.6, 0.9, true, c, 35.0)
		# felci e fiori
		for i in range(9):
			_piazza_scena("Felce%s_%d" % [n, i], ENV_FELCE, rng, 0.75, 1.3, 1.0, true, c, 34.0)
		for i in range(11):
			_piazza_scena("Fiore%s_%d" % [n, i], ENV_FIORE, rng, 0.8, 1.25, 0.8, true, c, 34.0)
		# massi grandi
		for i in range(11):
			_piazza_scena("Masso%s_%d" % [n, i], ENV_BOULDER, rng, 0.35, 0.80, 1.8, true, c, 35.0)
		# pietre piccole
		for i in range(36):
			_piazza_scena("Sasso%s_%d" % [n, i], ENV_SASSO, rng, 0.05, 0.18, 0.35, false, c, 34.0)
	# ambiente attorno alla tomba dei giganti
	var nt := "Tomba"
	var ct := TOMBA_POS
	for i in range(4):
		_piazza_scena("Leccio%s_%d" % [nt, i], ENV_LECCIO, rng, 1.05, 1.4, 2.8, true, ct, 18.0)
	for i in range(9):
		_piazza_scena("Cespuglio%s_%d" % [nt, i], ENV_CESPUGLIO, rng, 1.0, 1.7, 1.15, true, ct, 16.0)
	for i in range(8):
		_piazza_scena("Arbusto%s_%d" % [nt, i], ENV_ARBUSTO, rng, 1.0, 1.5, 0.9, true, ct, 16.0)
	for i in range(5):
		_piazza_scena("Felce%s_%d" % [nt, i], ENV_FELCE, rng, 0.75, 1.25, 1.0, true, ct, 15.0)
	for i in range(6):
		_piazza_scena("Fiore%s_%d" % [nt, i], ENV_FIORE, rng, 0.8, 1.2, 0.8, true, ct, 15.0)
	for i in range(7):
		_piazza_scena("Masso%s_%d" % [nt, i], ENV_BOULDER, rng, 0.35, 0.8, 1.8, true, ct, 16.0)
	for i in range(22):
		_piazza_scena("Sasso%s_%d" % [nt, i], ENV_SASSO, rng, 0.05, 0.18, 0.35, false, ct, 15.5)


## Zone vicine a nuraghi, case e monumenti: qui l'erba resta verde e bassa.
## Lontano da queste zone l'erba diventa secca, alta e giallina, con cespugli.
const ZONE_VICINE := [
	{"c": Vector3(0.0, 0.0, 0.0), "r": 48.0},
	{"c": NURAGHE_POS, "r": 28.0},
	{"c": NURAGHE2_POS, "r": 28.0},
	{"c": SANTUANTINE_POS, "r": 36.0},
	{"c": LOSA_POS, "r": 36.0},
	{"c": TOMBA_POS, "r": 22.0},
	{"c": NURAGHE12_POS, "r": 26.0},
	{"c": CASA_FIUME_POS, "r": 26.0},
	{"c": Vector3(52.0, 0.0, -68.0), "r": 14.0},
	{"c": Vector3(31.0, 0.0, 61.0), "r": 14.0},
	{"c": Vector3(-128.0, 0.0, 128.0), "r": 14.0},
	{"c": POZZO_POS, "r": 20.0},
	{"c": TOMBA2_POS, "r": 20.0},
	{"c": CAP_VIS_POS, "r": 16.0},
]


func _zona_vicina(x: float, z: float) -> bool:
	for s in ZONE_VICINE:
		var c: Vector3 = s["c"]
		var r: float = float(s["r"])
		var dx := x - c.x
		var dz := z - c.z
		if dx * dx + dz * dz < r * r:
			return true
	return false


func _zona_lontana(x: float, z: float) -> bool:
	return not _zona_vicina(x, z)


func _build_erba() -> void:
	# erba bassa e alta: ciuffi procedurali in MultiMesh (un draw call per tipo)
	# Nelle zone lontane da nuraghi e case (filtro -1) resta solo l'erba secca.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	mat.normal_enabled = false
	_crea_erba("ErbaBassa", _mesh_ciuffo_erba(12, 0.22, 0.44, 0.020, 0.035, Color(0.18, 0.30, 0.10), Color(0.42, 0.64, 0.24)),
			300, rng, 0.7, 1.6, Vector3.ZERO, 42.0, 0.25, mat, -1)
	_crea_erba("ErbaAlta", _mesh_ciuffo_erba(15, 0.50, 0.95, 0.022, 0.038, Color(0.20, 0.30, 0.09), Color(0.58, 0.66, 0.28)),
			140, rng, 0.7, 1.4, NURAGHE2_POS + Vector3(0.0, 0.0, -7.0), 12.0, 0.35, mat, -1)
	_crea_erba("ErbaAlta2", _mesh_ciuffo_erba(13, 0.45, 0.80, 0.022, 0.036, Color(0.20, 0.30, 0.09), Color(0.52, 0.64, 0.26)),
			90, rng, 0.7, 1.4, Vector3.ZERO, 42.0, 0.35, mat, -1)
	# erba bassa e alta attorno ai due complessi nuragici lontani
	var rngz := RandomNumberGenerator.new()
	rngz.seed = 77
	for zona in [{"nome": "Santu", "pos": SANTUANTINE_POS}, {"nome": "Losa", "pos": LOSA_POS}]:
		var c: Vector3 = zona["pos"]
		var n: String = zona["nome"]
		_crea_erba("ErbaBassa_%s" % n, _mesh_ciuffo_erba(12, 0.22, 0.44, 0.020, 0.035, Color(0.18, 0.30, 0.10), Color(0.42, 0.64, 0.24)),
				700, rngz, 0.7, 1.6, c, 42.0, 0.25, mat, -1)
		_crea_erba("ErbaAlta_%s" % n, _mesh_ciuffo_erba(15, 0.50, 0.95, 0.022, 0.038, Color(0.20, 0.30, 0.09), Color(0.58, 0.66, 0.28)),
				270, rngz, 0.7, 1.4, c, 42.0, 0.35, mat, -1)
		_crea_erba("ErbaAlta2_%s" % n, _mesh_ciuffo_erba(13, 0.45, 0.80, 0.022, 0.036, Color(0.20, 0.30, 0.09), Color(0.52, 0.64, 0.26)),
				200, rngz, 0.7, 1.4, c, 42.0, 0.35, mat, -1)
	# erba attorno alla tomba dei giganti
	_crea_erba("ErbaBassa_Tomba", _mesh_ciuffo_erba(12, 0.22, 0.44, 0.020, 0.035, Color(0.18, 0.30, 0.10), Color(0.42, 0.64, 0.24)),
			220, rngz, 0.7, 1.6, TOMBA_POS, 16.0, 0.25, mat, -1)
	_crea_erba("ErbaAlta_Tomba", _mesh_ciuffo_erba(15, 0.50, 0.95, 0.022, 0.038, Color(0.20, 0.30, 0.09), Color(0.58, 0.66, 0.28)),
			80, rngz, 0.7, 1.4, TOMBA_POS, 16.0, 0.35, mat, -1)
	_crea_erba("ErbaAlta2_Tomba", _mesh_ciuffo_erba(13, 0.45, 0.80, 0.022, 0.036, Color(0.20, 0.30, 0.09), Color(0.52, 0.64, 0.26)),
			60, rngz, 0.7, 1.4, TOMBA_POS, 16.0, 0.35, mat, -1)
	# erba fitta attorno all'area remota sud-est (solo vicino ai monumenti)
	var rngr := RandomNumberGenerator.new()
	rngr.seed = 909
	_crea_erba("ErbaBassa_Remota", _mesh_ciuffo_erba(12, 0.22, 0.44, 0.020, 0.035, Color(0.18, 0.30, 0.10), Color(0.42, 0.64, 0.24)),
			1300, rngr, 0.7, 1.6, AREA_REMOTA_CENTRO, 39.0, 0.25, mat, -1)
	_crea_erba("ErbaAlta_Remota", _mesh_ciuffo_erba(15, 0.50, 0.95, 0.022, 0.038, Color(0.20, 0.30, 0.09), Color(0.58, 0.66, 0.28)),
			480, rngr, 0.7, 1.4, AREA_REMOTA_CENTRO, 39.0, 0.35, mat, -1)
	_crea_erba("ErbaAlta2_Remota", _mesh_ciuffo_erba(13, 0.45, 0.80, 0.022, 0.036, Color(0.20, 0.30, 0.09), Color(0.52, 0.64, 0.26)),
			340, rngr, 0.7, 1.4, AREA_REMOTA_CENTRO, 39.0, 0.35, mat, -1)
	# erba fitta del bosco iniziale (evita il sentiero per occupazione)
	var rngb := RandomNumberGenerator.new()
	rngb.seed = 6161
	_crea_erba("ErbaBassa_Bosco", _mesh_ciuffo_erba(12, 0.22, 0.44, 0.020, 0.035, Color(0.18, 0.30, 0.10), Color(0.42, 0.64, 0.24)),
			1400, rngb, 0.7, 1.7, BOSCO_CENTRO, 32.0, 0.25, mat, -1)
	_crea_erba("ErbaAlta_Bosco", _mesh_ciuffo_erba(15, 0.50, 0.95, 0.022, 0.038, Color(0.20, 0.30, 0.09), Color(0.58, 0.66, 0.28)),
			560, rngb, 0.8, 1.5, BOSCO_CENTRO, 32.0, 0.35, mat, -1)
	_crea_erba("ErbaAlta2_Bosco", _mesh_ciuffo_erba(13, 0.45, 0.80, 0.022, 0.036, Color(0.20, 0.30, 0.09), Color(0.52, 0.64, 0.26)),
			420, rngb, 0.8, 1.5, BOSCO_CENTRO, 32.0, 0.35, mat, -1)
	# erba secca alta di colore giallino nelle zone lontane da nuraghi e case
	var rngs := RandomNumberGenerator.new()
	rngs.seed = 31337
	var secca1 := _mesh_ciuffo_erba(16, 0.70, 1.30, 0.030, 0.055, Color(0.46, 0.38, 0.16), Color(0.88, 0.78, 0.42))
	var secca2 := _mesh_ciuffo_erba(14, 0.60, 1.10, 0.028, 0.050, Color(0.42, 0.35, 0.15), Color(0.82, 0.73, 0.38))
	_crea_erba("ErbaSeccaAlta", secca1, 1300, rngs, 0.8, 1.5, Vector3.ZERO, 105.0, 0.55, mat, 1)
	_crea_erba("ErbaSeccaAlta2", secca2, 900, rngs, 0.8, 1.45, Vector3.ZERO, 105.0, 0.55, mat, 1)
	_crea_erba("ErbaSeccaAlta_Bosco", secca1, 650, rngs, 0.8, 1.4, BOSCO_CENTRO, 34.0, 0.50, mat, 1)
	_crea_erba("ErbaSeccaAlta2_Bosco", secca2, 450, rngs, 0.8, 1.4, BOSCO_CENTRO, 34.0, 0.50, mat, 1)
	_crea_erba("ErbaSeccaAlta_Remota", secca1, 550, rngs, 0.8, 1.45, AREA_REMOTA_CENTRO, 40.0, 0.50, mat, 1)
	_crea_erba("ErbaSeccaAlta2_Remota", secca2, 400, rngs, 0.8, 1.45, AREA_REMOTA_CENTRO, 40.0, 0.50, mat, 1)


func _area_ha_zone(centro: Vector3, estensione: float, vicine: bool) -> bool:
	# vero se nel quadrato di campionamento esiste almeno un punto vicino (o lontano)
	if vicine:
		for s in ZONE_VICINE:
			var c: Vector3 = s["c"]
			var r: float = float(s["r"])
			var dxf := maxf(absf(c.x - centro.x) - estensione, 0.0)
			var dzf := maxf(absf(c.z - centro.z) - estensione, 0.0)
			if dxf * dxf + dzf * dzf < r * r:
				return true
		return false
	# esiste almeno un punto lontano? no se tutto il quadrato e' dentro una zona vicina
	for s in ZONE_VICINE:
		var c2: Vector3 = s["c"]
		var r2: float = float(s["r"])
		var dx := absf(c2.x - centro.x) + estensione
		var dz := absf(c2.z - centro.z) + estensione
		if dx * dx + dz * dz <= r2 * r2:
			return false
	return true


# ---------------------------------------------------------------- Visita Divulgativa

func _davanti_porta(pos: Vector3, rot_y: float, porta_model: Vector2, scala: float, distanza: float, lato: float) -> Dictionary:
	var t := Transform3D(Basis(Vector3.UP, deg_to_rad(rot_y)), pos)
	var porta := t * Vector3(porta_model.x * scala, 0.0, porta_model.y * scala)
	var dir_out := (t.basis * Vector3(porta_model.x, 0.0, porta_model.y)).normalized()
	var lat := Vector3(-dir_out.z, 0.0, dir_out.x)
	var p := porta + dir_out * distanza + lat * lato
	p.y = pos.y + 0.05
	return {"pos": p, "porta": porta + Vector3(0.0, 0.05, 0.0)}


func _crea_guida_visita(lista: Array, id: String, nome: String, titolo: String, testo: String, modello: PackedScene, pos: Vector3, guarda: Vector3, raggio: float = 8.5, tipo: String = "") -> void:
	var g := GUIDA_VISITA_SCRIPT.new() as GuidaVisita
	g.name = "Guida_" + id
	g.guida_id = id
	g.nome = nome
	g.titolo = titolo
	g.testo = testo
	g.tipo_monumento = tipo
	g.audio_path = "res://assets/audio/visita/%s.ogg" % id
	g.modello_scene = modello
	g.raggio_attivazione = raggio
	g.position = pos
	var dir := guarda - pos
	dir.y = 0.0
	if dir.length_squared() > 0.0001:
		g.rotation.y = atan2(-dir.x, -dir.z)
	add_child(g)
	lista.append(g)


func _build_guida_visita(monte: Node3D) -> void:
	var lista: Array = []
	# Modelli riggati/animati (idle + saluta/talk): le guide possono muovere le braccia.
	var m_cont: PackedScene = PERSONAGGI_VILLAGGIO["Contadino"]
	var m_capo: PackedScene = PERSONAGGI_VILLAGGIO["Capotribu"]
	var m_pell: PackedScene = PERSONAGGI_VILLAGGIO["Pellegrino"]
	var m_artig: PackedScene = PERSONAGGI_VILLAGGIO["Artigiana"]
	var m_aiuto: PackedScene = PERSONAGGI_VILLAGGIO["AiutoContadino"]
	var m_pastore: PackedScene = PERSONAGGI_VILLAGGIO["Pastore"]
	var m_zappa: PackedScene = GUIDA_MODELLO_ZAPPA
	var m_fabbro: PackedScene = GUIDA_MODELLO_FABBRO

	# 1. Nuraghe Monotorre 1 del villaggio
	_crea_guida_visita(lista, "nuraghe_monotorre", "Contadino nuragico", "Nuraghe Monotorre 1",
		"Siamo davanti al Nuraghe Monotorre 1, la torre simbolo della civiltà nuragica. È costruito con grandi pietre a secco, senza malta; all'interno una camera a tholos custodiva oggetti e cibo, mentre dalla terrazza si controllava il territorio. La scala in pietra permetteva di salire fino in cima.",
		m_cont, NURAGHE_POS + Vector3(2.8, 0.05, 6.7), NURAGHE_POS + Vector3(0.0, 0.05, 3.7), 8.5, "Visita un nuraghe")

	# 2. Nuraghe Quadrilobato
	var sa := _davanti_porta(SANTUANTINE_POS, 90.0, Vector2(-10.5, 6.97), NURAGHE_SCALA_GRANDE, 4.2, 2.6)
	_crea_guida_visita(lista, "santu_antine", "Capotribù", "Nuraghe Quadrilobato",
		"Il complesso del Nuraghe Quadrilobato è uno dei più imponenti della Sardegna nuragica. Attorno alla torre centrale si sviluppano bastioni, cortili, camere e corridoi: un vero villaggio fortificato che mostra l'abilità degli architetti nuragici.",
		m_capo, sa["pos"], sa["porta"], 8.5, "Visita un nuraghe")

	# 4. Pozzo Sacro Cristina (Monte Pulchiana)
	var t_p := Transform3D(Basis(Vector3.UP, deg_to_rad(_pozzo_sc_rot)), _pozzo_sc_pos)
	var guarda_p := t_p * Vector3(0.0, 0.0, 4.9) + Vector3(0.0, 0.05, 0.0)
	var pos_p := t_p * Vector3(2.8, 0.0, 10.6)
	pos_p.y = _pozzo_sc_pos.y + 0.05
	_crea_guida_visita(lista, "pozzo_santa_cristina", "Artigiana", "Pozzo Sacro Cristina",
		"Il Pozzo Sacro Cristina è un celebre pozzo sacro nuragico. La scala scende fino a una camera a tholos e a una vasca dove scorreva l'acqua: qui si svolgevano riti legati al culto delle acque e al ciclo delle stagioni.",
		m_artig, pos_p, guarda_p, 8.5, "Visita un pozzo sacro")

	# 5. Pozzo Tempiesu
	_crea_guida_visita(lista, "pozzo_su_tempiesu", "Aiuto contadino", "Pozzo Tempiesu",
		"Il Pozzo Tempiesu è un pozzo sacro costruito con pietre accuratamente squadrate. La copertura a tholos e la vasca interna lo rendono uno straordinario esempio di architettura legata all'acqua e alla religiosità nuragica.",
		m_aiuto, POZZO_POS + Vector3(-4.8, 0.05, 4.8), POZZO_POS + Vector3(0.0, 0.05, 0.0), 8.5, "Visita un pozzo sacro")

	# 6. Tomba dei giganti (sud-ovest)
	var dir_t := Vector3(-TOMBA_POS.x, 0.0, -TOMBA_POS.z).normalized()
	var pos_t := TOMBA_POS + dir_t * 11.5 + Vector3(0.0, 0.05, 0.0)
	_crea_guida_visita(lista, "tomba_giganti", "Pellegrino", "Tomba dei giganti",
		"La Tomba dei giganti è una sepoltura collettanea nuragica. La stele centinata e l'esedra di pietre accoglievano i riti funebri della comunità: qui gli antenati del villaggio venivano onorati e ricordati.",
		m_pell, pos_t, TOMBA_POS + Vector3(0.0, 0.05, 0.0), 8.5, "Visita una tomba dei giganti")

	# 7. Domus de Janas / Domus delle Fate e necropoli sul Monte Pulchiana
	if monte != null:
		var specs = monte.get("domus_specs")
		if specs != null and typeof(specs) == TYPE_ARRAY:
			for s_v in specs:
				var s: Dictionary = s_v
				var tipo := str(s.get("tipo", ""))
				if tipo != "inizio" and tipo != "fate" and tipo != "necropoli":
					continue
				var centro := Vector3(float(s["x"]), float(s["y"]), float(s["z"]))
				var front: Vector2 = s["front"]
				var lat := Vector2(front.y, -front.x)
				var dim: Vector3 = s["dim"]
				var pos_d := centro + Vector3(front.x, 0.0, front.y) * (dim.z * 0.5 + 3.3) + Vector3(lat.x, 0.0, lat.y) * 2.4 + Vector3(0.0, 0.05, 0.0)
				var guarda_d := centro + Vector3(front.x, 0.0, front.y) * (dim.z * 0.5)
				if tipo == "inizio":
					_crea_guida_visita(lista, "domus_janas", "Contadino", "Domus de Janas",
						"Le Domus de Janas sono tombe scavate nella roccia già prima dell'età nuragica. Qui sul Monte Pulchiana gli antichi hanno ricavato camere e corridoi per seppellire i propri morti e celebrare i riti degli antenati.",
						m_zappa, pos_d, guarda_d, 7.5, "Visita una Domus")
				elif tipo == "fate":
					_crea_guida_visita(lista, "domus_fate", "Artigiana", "Domus delle Fate",
						"La Domus delle Fate è una tomba ipogeica con camera interna visitabile. Le pareti scolpite nella roccia ci mostrano come le comunità prenuragiche e nuragiche trasformavano la montagna in un luogo sacro.",
						m_artig, pos_d, guarda_d, 7.5, "Visita una Domus")
				else:
					_crea_guida_visita(lista, "domus_necropoli", "Pellegrino", "Necropoli di domus",
						"La necropoli riunisce più domus de Janas scavate lungo il fianco del Monte Pulchiana. Ogni tomba era un luogo di memoria per la famiglia e per il gruppo: insieme formano un paesaggio funerario di grande suggestione.",
						m_pell, pos_d, guarda_d, 7.5, "Visita una necropoli di Domus")

	# 8/11. Capanna visitabile con fucina = Capanna del Capotribù
	var dir_av := Vector3(sin(deg_to_rad(CAP_VIS_ROT)), 0.0, cos(deg_to_rad(CAP_VIS_ROT)))
	var lat_av := Vector3(-dir_av.z, 0.0, dir_av.x)
	var pos_cap := CAP_VIS_POS + dir_av * 5.4 + lat_av * 2.2 + Vector3(0.0, 0.05, 0.0)
	var guarda_cap := CAP_VIS_POS + dir_av * 3.2 + Vector3(0.0, 0.05, 0.0)
	_crea_guida_visita(lista, "capanna_capotribu", "Fabbro", "Capanna del Capotribù e fucina",
		"Questa capanna circolare in pietra è la Capanna del Capotribù, con la fucina del fabbro. Il tetto conico, il focolare e gli oggetti quotidiani mostrano come si viveva e si lavorava nel villaggio nuragico; il capo guidava la comunità e organizzava le risorse.",
		m_fabbro, pos_cap, guarda_cap, 8.5, "Visita una capanna")

	# 9. Casa del Pastore sul Monte Pulchiana
	if monte != null:
		var radice_casa := monte.get_node_or_null("CasaPastore") as Node3D
		if radice_casa != null:
			var dim_c := Vector3(8.5, 4.646, 6.926)
			var porta_c := radice_casa.to_global(Vector3(2.7, 0.0, dim_c.z * 0.5 + 0.10))
			var fronte_c := radice_casa.global_transform.basis.z.normalized()
			fronte_c.y = 0.0
			fronte_c = fronte_c.normalized()
			var lat_c := Vector3(-fronte_c.z, 0.0, fronte_c.x)
			var pos_c := porta_c + fronte_c * 3.4 + lat_c * 2.4
			pos_c.y = radice_casa.global_position.y + 0.05
			var guarda_c := porta_c + Vector3(0.0, 0.05, 0.0)
			_crea_guida_visita(lista, "casa_pastore_monte", "Pastore antico", "Casa del Pastore sul Monte Pulchiana",
				"La Casa del Pastore ci apre una finestra sulla vita quotidiana nuragica. Il focolare riscaldava e illuminava l'ambiente, il telaio serviva per filare e tessere la lana, mentre il recinto e il gregge ricordano il ruolo centrale della pastorizia.",
				m_pastore, pos_c, guarda_c, 8.5, "Visita una Casa del Pastore")

	_hud_visita = VISITA_HUD_SCRIPT.new() as CanvasLayer
	_hud_visita.name = "VisitaHud"
	add_child(_hud_visita)
	_hud_visita.call("configura", self, lista)


# ---------------------------------------------------------------- qualità Web

func _applica_qualita_web() -> void:
	if not OS.has_feature("web"):
		return
	var perf := GameState.web_performance_attiva()
	var ultra := GameState.es_ultra_compatibile()
	var sole := get_node_or_null("Sole") as DirectionalLight3D
	if sole != null:
		sole.shadow_enabled = not perf
		sole.directional_shadow_max_distance = 45.0 if perf else 90.0
	var we := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we != null and we.environment != null:
		var env := we.environment
		env.fog_enabled = not perf
		env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED if perf else Environment.REFLECTION_SOURCE_SKY
		if env.sky != null:
			env.sky.radiance_size = Sky.RADIANCE_SIZE_32 if perf else Sky.RADIANCE_SIZE_64
			var sm := env.sky.sky_material as ShaderMaterial
			if sm != null:
				sm.set_shader_parameter("prestazioni", 2.0 if ultra else (1.0 if perf else 0.0))
	_applica_culling_web(self, perf, ultra, false)
	_applica_luci_web(self, perf, ultra)
	_applica_particelle_web(self, perf, ultra)


func _raggio_aabb_world(gi: GeometryInstance3D) -> float:
	var aabb := gi.get_aabb()
	var sc := gi.global_transform.basis.get_scale().abs()
	var dim := Vector3(aabb.size.x * sc.x, aabb.size.y * sc.y, aabb.size.z * sc.z)
	return dim.length() * 0.5


func _e_terreno_web(gi: GeometryInstance3D) -> bool:
	var p := String(gi.get_path()).to_lower()
	for chiave in ["terreno", "ground", "mare", "laguna", "quinta", "montagna", "cielo", "acqua"]:
		if p.contains(chiave):
			return true
	return false


func _applica_culling_web(nodo: Node, perf: bool, ultra: bool = false, dentro_interno: bool = false, in_guida: bool = false) -> void:
	var interno_qui := dentro_interno
	if not dentro_interno and (String(nodo.name).contains("Interno") or String(nodo.name).contains("DomusInterno")):
		interno_qui = true
	# Le guide della visita non vanno mai nascoste dal culling per distanza.
	var guida_qui := in_guida or nodo.is_in_group("guide_visita") or nodo is GuidaVisita
	if nodo is GeometryInstance3D:
		var gi := nodo as GeometryInstance3D
		if perf:
			var fine := 0.0
			if gi is MultiMeshInstance3D:
				var mmi := gi as MultiMeshInstance3D
				var nm := String(mmi.name).to_lower()
				if nm.contains("erba") or nm.contains("fior") or nm.contains("felce"):
					fine = 22.0 if ultra else 36.0
					# L'erba del villaggio è già ridotta in _crea_erba; le altre zone
					# (monte, spiaggia) vengono alleggerite qui.
					if mmi.get_parent() != self and mmi.multimesh != null and mmi.multimesh.instance_count > 0:
						var fatt := 0.20 if ultra else 0.40
						mmi.multimesh.visible_instance_count = maxi(1, int(round(float(mmi.multimesh.instance_count) * fatt)))
				elif nm.contains("canneto"):
					fine = 38.0 if ultra else 65.0
				elif nm.contains("cespuglio") or nm.contains("arbusto"):
					fine = 35.0 if ultra else 60.0
				else:
					fine = 38.0 if ultra else 65.0
			elif _e_terreno_web(gi):
				fine = 0.0
			else:
				var raggio := _raggio_aabb_world(gi)
				if ultra:
					fine = clampf(18.0 + raggio * 2.5, 24.0, 48.0)
				else:
					fine = clampf(30.0 + raggio * 4.5, 38.0, 95.0)
			if guida_qui:
				fine = 0.0
			elif interno_qui:
				var max_int := 16.0 if ultra else 24.0
				fine = max_int if fine <= 0.0 else minf(fine, max_int)
			gi.visibility_range_end = fine
			gi.visibility_range_end_margin = 2.0 if (ultra and fine > 0.0) else (3.0 if fine > 0.0 else 0.0)
		else:
			if gi is MultiMeshInstance3D:
				var mmi2 := gi as MultiMeshInstance3D
				if mmi2.multimesh != null:
					mmi2.multimesh.visible_instance_count = -1
			gi.visibility_range_end = 0.0
			gi.visibility_range_end_margin = 0.0
	for c in nodo.get_children():
		_applica_culling_web(c, perf, ultra, interno_qui, guida_qui)


func _applica_luci_web(nodo: Node, perf: bool, ultra: bool = false) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if nodo is OmniLight3D or nodo is SpotLight3D:
		var l := nodo as Light3D
		var sotto_player := player != null and (player == nodo or player.is_ancestor_of(nodo))
		if not sotto_player:
			if perf:
				# In Prestazioni/Ultra le luci decorative illuminano solo pochi metri
				# attorno alla sorgente (la torcia del giocatore resta piena).
				if not l.has_meta("web_range_orig"):
					if l is OmniLight3D:
						l.set_meta("web_range_orig", (l as OmniLight3D).omni_range)
					else:
						l.set_meta("web_range_orig", (l as SpotLight3D).spot_range)
				var cap_omni := 1.5 if ultra else 4.0
				var cap_spot := 2.0 if ultra else 5.0
				if l is OmniLight3D:
					(l as OmniLight3D).omni_range = minf(float(l.get_meta("web_range_orig")), cap_omni)
				else:
					(l as SpotLight3D).spot_range = minf(float(l.get_meta("web_range_orig")), cap_spot)
			elif l.has_meta("web_range_orig"):
				var orig := float(l.get_meta("web_range_orig"))
				if l is OmniLight3D:
					(l as OmniLight3D).omni_range = orig
				else:
					(l as SpotLight3D).spot_range = orig
				l.remove_meta("web_range_orig")
			l.distance_fade_enabled = false
	for c in nodo.get_children():
		_applica_luci_web(c, perf, ultra)


func _applica_particelle_web(nodo: Node, perf: bool, ultra: bool = false) -> void:
	if nodo is CPUParticles3D or nodo is GPUParticles3D:
		if perf:
			if not nodo.has_meta("web_amount_orig"):
				nodo.set_meta("web_amount_orig", int(nodo.get("amount")))
			var orig := int(nodo.get_meta("web_amount_orig"))
			var fatt := 0.15 if ultra else 0.35
			nodo.set("amount", maxi(1, int(round(float(orig) * fatt))))
		elif nodo.has_meta("web_amount_orig"):
			nodo.set("amount", int(nodo.get_meta("web_amount_orig")))
			nodo.remove_meta("web_amount_orig")
	for c in nodo.get_children():
		_applica_particelle_web(c, perf, ultra)


func _crea_erba(nome: String, mesh: ArrayMesh, quanti: int, rng: RandomNumberGenerator, scala_min: float, scala_max: float, centro: Vector3, estensione: float, raggio: float, mat: StandardMaterial3D, filtro: int = 0) -> void:
	if OS.has_feature("web") and GameState.web_performance_attiva():
		var fatt := 0.18 if GameState.es_ultra_compatibile() else 0.35
		quanti = maxi(0, int(round(float(quanti) * fatt)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var posizioni: Array[Transform3D] = []
	var colori: Array[Color] = []
	if filtro < 0 and not _area_ha_zone(centro, estensione, true):
		mm.instance_count = 0
		var inst_vuota := MultiMeshInstance3D.new()
		inst_vuota.name = nome
		inst_vuota.multimesh = mm
		inst_vuota.material_override = mat
		add_child(inst_vuota)
		return
	if filtro > 0 and not _area_ha_zone(centro, estensione, false):
		mm.instance_count = 0
		var inst_piena := MultiMeshInstance3D.new()
		inst_piena.name = nome
		inst_piena.multimesh = mm
		inst_piena.material_override = mat
		add_child(inst_piena)
		return
	var tentativi := 9000 if filtro == 0 else mini(12000, maxi(1200, quanti * 8))
	for tentativo in tentativi:
		if posizioni.size() >= quanti:
			break
		var x := centro.x + rng.randf_range(-estensione, estensione)
		var z := centro.z + rng.randf_range(-estensione, estensione)
		if filtro < 0 and _zona_lontana(x, z):
			continue
		if filtro > 0 and not _zona_lontana(x, z):
			continue
		if not _libero(x, z, raggio):
			continue
		var s := rng.randf_range(scala_min, scala_max)
		var b := Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * s)
		posizioni.append(Transform3D(b, Vector3(x, 0.0, z)))
		var g := rng.randf_range(0.75, 1.15)
		colori.append(Color(g, g, g))
	mm.instance_count = posizioni.size()
	for i in posizioni.size():
		mm.set_instance_transform(i, posizioni[i])
		mm.set_instance_color(i, colori[i])
	var inst := MultiMeshInstance3D.new()
	inst.name = nome
	inst.multimesh = mm
	inst.material_override = mat
	add_child(inst)


func _mesh_ciuffo_erba(n_fili: int, h_min: float, h_max: float, w_min: float, w_max: float, c_bassa: Color, c_alta: Color) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(n_fili):
		var ang := rng.randf_range(0.0, TAU)
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-dir.z, 0.0, dir.x)
		var h := rng.randf_range(h_min, h_max)
		var w := rng.randf_range(w_min, w_max)
		var base := dir * rng.randf_range(0.0, 0.07)
		var piega := dir * rng.randf_range(0.04, 0.20)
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


# ---------------------------------------------------------------- personaggi e oggetti
func _build_player() -> void:
	_player = PLAYER_SCENE.instantiate()
	# Chi non possiede una proprietà parte dal centro del villaggio, guardando la piazza.
	var partenza := PLAYER_START
	var yaw_part := 0.0
	if GameState.missione_1_attiva and not GameState.modo_visita:
		# inizio Missione 1 nel villaggio, sguardo verso ovest/nord-ovest
		partenza = Vector3(0.0, 0.3, 16.0)
		yaw_part = 2.15
	elif GameState.modo_visita:
		partenza = Vector3(0.0, 0.3, 16.0)
		yaw_part = 0.0
	var lotti_avvio := get_node_or_null("LottiVillaggio")
	if not GameState.modo_visita and lotti_avvio != null and lotti_avvio.has_method("posizione_partenza_proprietario"):
		var avvio = lotti_avvio.call("posizione_partenza_proprietario")
		if typeof(avvio) == TYPE_DICTIONARY:
			var avvio_dict: Dictionary = avvio
			if avvio_dict.has("pos"):
				partenza = avvio_dict["pos"]
				yaw_part = float(avvio_dict.get("yaw", yaw_part))
	_player.position = partenza
	_player.set("yaw", yaw_part)
	(_player.get_node("Visual") as Node3D).rotation.y = yaw_part
	_player.add_to_group("player")
	add_child(_player)


func _build_personaggi_nuragici() -> void:
	# Personaggi della serie (modelli Rodin/Blender) distribuiti tra piazza,
	# capanna delle riunioni e sentiero d'ingresso al villaggio.
	var elenco := [
		{"n": "Sacerdotessa", "id": "sacerdotessa", "nome": "Sacerdotessa nuragica", "pos": Vector3(4.6, 0.0, 5.2), "h": 1.55,
			"testo": "Il sacerdote e io custodiamo le tradizioni del villaggio. I bronzetti e le offerte raccontano la nostra fede."},
		{"n": "DonnaOfferente", "id": "donna_offerente", "nome": "Donna offerente", "pos": Vector3(-0.5, 0.0, 1.0), "h": 1.53,
			"testo": "Porto un'offerta di ringraziamento per il raccolto e per l'acqua del torrente."},
		{"n": "Artigiana", "id": "artigiana", "nome": "Artigiana della ceramica", "pos": Vector3(-5.6, 0.0, -1.8), "h": 1.52,
			"testo": "Modello l'argilla e cuocio vasi nel forno: ogni vaso serve per l'acqua, il grano o le offerte."},
		{"n": "Suonatore", "id": "suonatore", "nome": "Suonatore sardo", "pos": Vector3(-3.0, 0.0, 11.8), "h": 1.52,
			"testo": "Le launeddas accompagnano le feste del villaggio. Ascolta il vento e la musica della terra.",
			"quest": "gallura_festa_spiaggia",
			"attivo": "La festa del tramonto si avvicina! Prendi una torcia, scendi alla spiaggia e prepara il falo', la ciotola e l'osservazione dei fenicotteri.",
			"completato": "Che festa indimenticabile! La musica delle launeddas e il fuoco sulla spiaggia resteranno nel cuore del villaggio."},
		{"n": "Pellegrino", "id": "pellegrino", "nome": "Pellegrino nuragico", "pos": Vector3(4.5, 0.0, 11.8), "h": 1.56,
			"testo": "Arrivo da lontano portando notizie tra i villaggi. Anche tu sei un viaggiatore curioso!"},
		{"n": "Tessitrice", "id": "tessitrice", "nome": "Tessitrice sarda", "pos": Vector3(-13.0, 0.0, -4.5), "h": 1.52,
			"testo": "Filo la lana con il fuso e tesso coperte per le notti fredde."},
		{"n": "Pastore", "id": "pastore", "nome": "Pastore antico", "pos": Vector3(-14.5, 0.0, 10.5), "h": 1.58,
			"testo": "Le mie pecore e i mufloni pascolano qui vicino. Avvicinati piano e ti guarderanno curiosi."},
		{"n": "Contadino", "id": "contadino", "nome": "Contadino nuragico", "pos": Vector3(8.5, 0.0, 4.5), "h": 1.55,
			"testo": "La zappa e il grano sono il pane del villaggio. Con l'acqua del torrente crescono le spighe."},
		{"n": "AiutoContadino", "id": "aiuto_contadino", "nome": "Aiuto contadino", "pos": Vector3(9.0, 0.0, 9.0), "h": 1.55,
			"testo": "Per ora mi fermo qui in piazza con gli altri abitanti, in attesa del nuovo contadino che lavorera' la terra."},
		{"n": "Arciere", "id": "arciere", "nome": "Arciere mediterraneo", "pos": Vector3(8.5, 0.0, -6.5), "h": 1.58,
			"testo": "Tengo d'occhio il sentiero: chi arriva dal bosco incontra prima me!"},
	]
	for voce in elenco:
		var npc := QuestNPC.new()
		npc.name = "Personaggio_" + str(voce["n"])
		npc.npc_id = str(voce["id"])
		npc.display_name = str(voce["nome"])
		npc.model_scene = PERSONAGGI_VILLAGGIO[voce["n"]]
		npc.body_height = float(voce["h"])
		npc.dialogue_text = str(voce["testo"])
		if voce.has("quest"):
			npc.quest_offer_id = str(voce["quest"])
			npc.active_text = str(voce.get("attivo", npc.active_text))
			npc.completed_text = str(voce.get("completato", npc.completed_text))
		var guida_map := {"contadino": "contadino_raccolto", "artigiana": "artigiana_forno", "pastore": "pastore_recinto", "suonatore": "gallura_festa_spiaggia"}
		var id_npc := str(voce["id"])
		if guida_map.has(id_npc):
			npc.add_to_group("guida_npc")
			npc.set_meta("guida_quest", str(guida_map[id_npc]))
		npc.position = voce["pos"]
		add_child(npc)
		_occupa(voce["pos"], 1.4)
	# piccoli animali vicino al pastore
	for anim in [
		{"id": "pecora", "pos": Vector3(-16.2, 0.0, 12.2), "r": 1.5, "v": 0.55},
		{"id": "muflone", "pos": Vector3(-12.8, 0.0, 13.0), "r": 1.5, "v": 0.65},
	]:
		var a := AnimalActor.new()
		a.name = "Animale_" + str(anim["id"]).capitalize()
		a.animal_id = str(anim["id"])
		a.model_scene = ANIMALI_VILLAGGIO[anim["id"]]
		a.position = anim["pos"]
		a.wander_radius = float(anim["r"])
		a.move_speed = float(anim["v"])
		add_child(a)
		_occupa(anim["pos"], 1.6)


func _build_npc() -> void:
	var npc := NPC_SCENE.instantiate()
	npc.position = Vector3(2.5, 0, 3)
	npc.set("data", NPC_DATA)
	add_child(npc)


func _build_item() -> void:
	var item := COL_SCENE.instantiate()
	item.position = Vector3(-2.5, 0, 4)
	item.set("data", ITEM_DATA)
	add_child(item)
