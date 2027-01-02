class_name MissioniAreeMondo
extends RefCounted

## Popola le 4 aree con personaggi, oggetti e punti interattivi delle nuove
## missioni (vedi MissioniAree per i dati). Ogni elemento ha un nome stabile
## per i test e per l'aiuto progressivo.

const MOD_CAPOTRIBU := preload("res://assets/models/personaggi/Capotribu_nuragico.glb")
const MOD_PASTORE := preload("res://assets/models/personaggi/Pastore_antico.glb")
const MOD_CONTADINO := preload("res://assets/models/personaggi/Contadino_nuragico.glb")
const MOD_CONTADINO_ZAPP := preload("res://assets/models/personaggi/ContadinoZappatore.glb")
const MOD_PELLEGRINO := preload("res://assets/models/personaggi/Pellegrino_nuragico.glb")
const MOD_TESSITRICE := preload("res://assets/models/personaggi/Tessitrice_sarda.glb")
const MOD_SACERDOTESSA := preload("res://assets/models/personaggi/Sacerdotessa_nuragica.glb")
const MOD_DONNA := preload("res://assets/models/personaggi/Donna_offerente.glb")
const MOD_SUONATORE := preload("res://assets/models/personaggi/Suonatore_sardo.glb")

const MOD_FASCIO_GRANO := preload("res://assets/models/props/Fascio_grano_v01.glb")
const MOD_FUSO := preload("res://assets/models/props/Fuso_lana_v01.glb")
const MOD_CIOTOLA := preload("res://assets/models/props/Ciotola_offerta_v01.glb")
const MOD_BRONZETTO := preload("res://assets/models/props/Bronzetto_v01.glb")
const MOD_BERSAGLIO := preload("res://assets/models/props/Bersaglio_v01.glb")
const MOD_PAGNOTTA := preload("res://assets/models/cibo/Pagnotta.glb")
const MOD_FORMAGGIO := preload("res://assets/models/cibo/Formaggio.glb")
const MOD_BANCHETTO := preload("res://assets/models/cibo/Banchetto.glb")
const MOD_BORRACCIA := preload("res://assets/models/cibo/Borraccia.glb")


# ================================================================ utility
static func _piano(monte: Node3D, x: float, z: float, dy: float = 0.05) -> Vector3:
	var y := 0.0
	if monte != null and monte.has_method("_altezza_rete"):
		var q := float(monte.call("_altezza_rete", x, z))
		if q > -0.05:
			y = q
	return Vector3(x, y + dy, z)


static func _davanti_casa(casa: Node3D, locale: Vector3) -> Vector3:
	if casa == null:
		return Vector3.ZERO
	var p := casa.to_global(locale)
	return Vector3(p.x, 0.02, p.z)


static func _pos_davanti_domus(monte: Node3D, tipo: String, extra_front: float = 1.7, shift_lat: float = 0.0) -> Vector3:
	if monte == null:
		return Vector3.ZERO
	var specs = monte.get("domus_specs")
	if specs == null or typeof(specs) != TYPE_ARRAY:
		return Vector3.ZERO
	for s_v in (specs as Array):
		var s: Dictionary = s_v as Dictionary
		if String(s.get("tipo", "")) != tipo:
			continue
		var dim: Vector3 = s["dim"] as Vector3
		var front: Vector2 = s["front"] as Vector2
		var lat := Vector2(front.y, -front.x)
		var cx := float(s["x"])
		var cy := float(s["y"])
		var cz := float(s["z"])
		var lx := 1.30 if tipo == "fate" else 2.75
		var p := Vector2(cx, cz) + lat * lx + front * (dim.z * 0.5 + extra_front) + lat * shift_lat
		var y := cy
		if monte.has_method("_altezza_rete"):
			var q := float(monte.call("_altezza_rete", p.x, p.y))
			if q > -0.05:
				y = q
		return Vector3(p.x, y + 0.05, p.y)
	return Vector3.ZERO


static func _crea_npc(parent: Node3D, nome: String, npc_id: String, display: String, modello: PackedScene, pos: Vector3, quest_id: String, dialogo: String, attivo: String, completato: String) -> QuestNPC:
	if parent == null:
		return null
	var npc := QuestNPC.new()
	npc.name = nome
	npc.npc_id = npc_id
	npc.display_name = display
	npc.model_scene = modello
	npc.body_height = 1.6
	npc.quest_offer_id = quest_id
	npc.dialogue_text = dialogo
	npc.active_text = attivo
	npc.completed_text = completato
	npc.position = pos
	npc.add_to_group("guida_npc")
	npc.set_meta("guida_quest", quest_id)
	parent.add_child(npc)
	return npc


static func _crea_inspect(parent: Node3D, nome: String, pos: Vector3, inspect_id: String, title: String, desc: String, modello: PackedScene = null) -> InspectableComponent:
	if parent == null:
		return null
	var insp := InspectableComponent.new()
	insp.name = nome
	insp.inspect_id = inspect_id
	insp.title = title
	insp.description = desc
	insp.reward_key = "scoperta." + inspect_id
	insp.reward_xp = 25
	if modello != null:
		var vis := modello.instantiate() as Node3D
		if vis != null:
			vis.name = "Modello"
			insp.add_child(vis)
	insp.position = pos
	insp.add_to_group("guida_target")
	insp.set_meta("guida_tipo", "inspect")
	insp.set_meta("guida_id", inspect_id)
	parent.add_child(insp)
	return insp


static func _crea_action(parent: Node3D, nome: String, pos: Vector3, target: String, prompt: String, required_tools: Array = [], consume: bool = false, toast: String = "", modello: PackedScene = null, scala: float = 1.0) -> QuestActionComponent:
	if parent == null:
		return null
	var act := QuestActionComponent.new()
	act.name = nome
	act.action_type = "action"
	act.target_id = target
	act.prompt_text = prompt
	act.required_tools = required_tools
	act.consume_tools = consume
	act.toast_text = toast
	act.visual_model = modello
	act.visual_scale = scala
	act.position = pos
	act.add_to_group("guida_target")
	act.set_meta("guida_tipo", "action")
	act.set_meta("guida_id", target)
	parent.add_child(act)
	return act


static func _crea_tool(parent: Node3D, nome: String, pos: Vector3, tool_id: String, display: String, scala: float = 1.0) -> ToolComponent:
	if parent == null:
		return null
	var tc := ToolComponent.new()
	tc.name = nome
	tc.tool_id = tool_id
	tc.display_name = display
	tc.visual_scale = scala
	tc.area_height = 0.45
	tc.position = pos
	tc.add_to_group("guida_target")
	tc.set_meta("guida_tipo", "collect_tool")
	tc.set_meta("guida_id", tool_id)
	parent.add_child(tc)
	return tc


static func _crea_checkpoint(parent: Node3D, nome: String, pos: Vector3, checkpoint_id: String, box_size: Vector3 = Vector3(3.0, 2.0, 1.2)) -> CheckpointComponent:
	if parent == null:
		return null
	var cp := CheckpointComponent.new()
	cp.name = nome
	cp.checkpoint_id = checkpoint_id
	cp.one_shot = false
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var box := BoxShape3D.new()
	box.size = box_size
	cs.shape = box
	cs.position = Vector3(0.0, box_size.y * 0.5, 0.0)
	cp.add_child(cs)
	cp.position = pos
	cp.add_to_group("guida_target")
	cp.set_meta("guida_tipo", "checkpoint")
	cp.set_meta("guida_id", checkpoint_id)
	parent.add_child(cp)
	return cp


static func _crea_braciere(parent: Node3D, nome: String, pos: Vector3, fuel: String, objective_id: String) -> Node3D:
	if parent == null:
		return null
	var root := Node3D.new()
	root.name = nome
	root.position = pos
	var base := MeshInstance3D.new()
	base.name = "BaseBraciere"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.42
	cyl.bottom_radius = 0.50
	cyl.height = 0.42
	base.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.26, 0.24, 0.22)
	mat.roughness = 0.95
	base.material_override = mat
	base.position = Vector3(0.0, 0.21, 0.0)
	root.add_child(base)
	var fuoco := FlammableComponent.new()
	fuoco.name = "FuocoMissione"
	fuoco.fuel_name = fuel
	fuoco.objective_id = objective_id
	fuoco.needs_torch = true
	fuoco.position = Vector3(0.0, 0.45, 0.0)
	root.add_child(fuoco)
	root.add_to_group("guida_target")
	root.set_meta("guida_tipo", "light")
	root.set_meta("guida_id", objective_id)
	parent.add_child(root)
	return root


static func _crea_repairable(parent: Node3D, nome: String, pos: Vector3, repair_id: String, display: String, yaw_deg: float = 0.0) -> RepairableComponent:
	if parent == null:
		return null
	var rep := RepairableComponent.new()
	rep.name = nome
	rep.repair_id = repair_id
	rep.display_name = display
	rep.required_tool = "martello"
	rep.hits_required = 3
	rep.reward_xp = 25
	rep.position = pos
	rep.rotation_degrees.y = yaw_deg
	rep.add_to_group("guida_target")
	rep.set_meta("guida_tipo", "repair")
	rep.set_meta("guida_id", repair_id)
	parent.add_child(rep)
	return rep


static func _crea_covone(parent: Node3D, nome: String, pos: Vector3, resource_id: String, required_tool: String, uses_total: int) -> ResourceNodeComponent:
	if parent == null:
		return null
	var rn := ResourceNodeComponent.new()
	rn.name = nome
	rn.resource_id = resource_id
	rn.display_name = "Grano" if resource_id == "grano" else resource_id.capitalize()
	rn.required_tool = required_tool
	rn.amount = 1
	rn.uses_total = uses_total
	var vis := MOD_FASCIO_GRANO.instantiate() as Node3D
	if vis != null:
		vis.name = "VisualGrano"
		rn.add_child(vis)
	rn.position = pos
	rn.add_to_group("guida_target")
	rn.set_meta("guida_tipo", "gather")
	rn.set_meta("guida_id", resource_id)
	parent.add_child(rn)
	return rn


static func _crea_ceppo(parent: Node3D, nome: String, pos: Vector3) -> ResourceNodeComponent:
	if parent == null:
		return null
	var rn := ResourceNodeComponent.new()
	rn.name = nome
	rn.resource_id = "legna"
	rn.display_name = "Ceppo di legna"
	rn.required_tool = "ascia"
	rn.amount = 1
	rn.uses_total = 3
	var vis := MeshInstance3D.new()
	vis.name = "VisualCeppo"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.34
	cyl.bottom_radius = 0.38
	cyl.height = 0.62
	cyl.radial_segments = 12
	vis.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.42, 0.28, 0.16)
	mat.roughness = 0.92
	vis.material_override = mat
	vis.position = Vector3(0.0, 0.31, 0.0)
	vis.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	rn.add_child(vis)
	rn.position = pos
	rn.add_to_group("guida_target")
	rn.set_meta("guida_tipo", "gather")
	rn.set_meta("guida_id", "legna")
	parent.add_child(rn)
	return rn


static func _crea_bersaglio(parent: Node3D, nome: String, pos: Vector3) -> TargetComponent:
	if parent == null:
		return null
	var t := TargetComponent.new()
	t.name = nome
	t.position = pos
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var box := BoxShape3D.new()
	box.size = Vector3(0.9, 1.3, 0.3)
	cs.shape = box
	cs.position = Vector3(0.0, 0.85, 0.0)
	t.add_child(cs)
	var vis := MOD_BERSAGLIO.instantiate() as Node3D
	if vis != null:
		vis.name = "Modello"
		t.add_child(vis)
	t.add_to_group("guida_target")
	t.set_meta("guida_tipo", "target")
	t.set_meta("guida_id", "bersaglio")
	parent.add_child(t)
	return t


static func _crea_abbeveratoio(parent: Node3D, nome: String, pos: Vector3, target: String) -> QuestActionComponent:
	if parent == null:
		return null
	var act := QuestActionComponent.new()
	act.name = nome
	act.action_type = "action"
	act.target_id = target
	act.prompt_text = "Versa l'acqua nell'abbeveratoio del recinto"
	act.required_tools = ["vaso"]
	act.consume_tools = false
	act.toast_text = "Acqua versata nell'abbeveratoio: le pecore sono contente!"
	# L'abbeveratoio e' un oggetto del mondo: resta sempre utilizzabile, accetta
	# qualunque Vaso posseduto dal giocatore e richiede che sia pieno d'acqua.
	act.ripetibile = true
	act.hide_on_use = false
	act.vase_require_full = true
	act.vase_empty_on_use = true
	var legno := StandardMaterial3D.new()
	legno.albedo_color = Color(0.42, 0.28, 0.16)
	legno.roughness = 0.9
	var tino := MeshInstance3D.new()
	tino.name = "Tino"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.55
	cyl.bottom_radius = 0.45
	cyl.height = 0.55
	tino.mesh = cyl
	tino.material_override = legno
	tino.position = Vector3(0.0, 0.275, 0.0)
	var acqua := MeshInstance3D.new()
	acqua.name = "Acqua"
	var disco := CylinderMesh.new()
	disco.top_radius = 0.48
	disco.bottom_radius = 0.48
	disco.height = 0.05
	acqua.mesh = disco
	var m_acqua := StandardMaterial3D.new()
	m_acqua.albedo_color = Color(0.25, 0.55, 0.75)
	m_acqua.roughness = 0.15
	acqua.material_override = m_acqua
	acqua.position = Vector3(0.0, 0.52, 0.0)
	act.add_child(tino)
	act.add_child(acqua)
	act.position = pos
	act.add_to_group("guida_target")
	act.set_meta("guida_tipo", "action")
	act.set_meta("guida_id", target)
	parent.add_child(act)
	return act


static func _assicura_guida(mondo: Node3D) -> void:
	if mondo == null:
		return
	if mondo.get_node_or_null("GuidaMissione") != null:
		return
	var g := GuidaMissione.new()
	g.name = "GuidaMissione"
	mondo.add_child(g)


# ================================================================ GALLURA (nuova missione spiaggia)
static func popola_gallura(mondo: Node3D, extra: Node3D) -> void:
	if mondo == null:
		return
	_assicura_guida(mondo)
	var spiaggia: Node3D = null
	if extra != null:
		spiaggia = extra.get_node_or_null("Spiaggia") as Node3D
	var quota := 0.05
	if spiaggia != null and spiaggia.has_method("_quota_sabbia"):
		quota = float(spiaggia.call("_quota_sabbia", 49.5, -190.0))
	# Il falo' della spiaggia e' il focolare 3D gia' presente (FaloMissioneSpiaggia):
	# diventa l'obiettivo della missione senza un secondo braciere di fianco.
	var falo_spiaggia := mondo.get_node_or_null("FaloMissioneSpiaggia") as FaloNuragico
	if falo_spiaggia != null:
		falo_spiaggia.abilita_missione("falo_spiaggia_gallura")
	var q_ciotola := quota
	if spiaggia != null and spiaggia.has_method("_quota_sabbia"):
		q_ciotola = float(spiaggia.call("_quota_sabbia", 48.0, -188.5))
	_crea_action(mondo, "CiotolaOffertaSpiaggia", Vector3(48.0, q_ciotola + 0.35, -188.5), "ciotola_offerta_spiaggia", "Posa la ciotola di offerta vicino al falo'", [], false, "Ciotola di offerta posata: la festa puo' cominciare!", MOD_CIOTOLA, 0.9)
	var q_feni := quota
	if spiaggia != null and spiaggia.has_method("_quota_sabbia"):
		q_feni = float(spiaggia.call("_quota_sabbia", 42.0, -196.0))
	_crea_inspect(mondo, "OsservazioneFenicotteriGallura", Vector3(42.0, q_feni + 0.8, -196.0), "gallura_fenicotteri", "Fenicotteri sulla riva", "I fenicotteri rosa si nutrono nelle acque basse della laguna. Osservali in silenzio: sono animali timidi e bellissimi.")
	var q_tram := quota
	if spiaggia != null and spiaggia.has_method("_quota_sabbia"):
		q_tram = float(spiaggia.call("_quota_sabbia", 38.0, -192.0))
	_crea_inspect(mondo, "TramontoSpiaggiaGallura", Vector3(38.0, q_tram + 0.8, -192.0), "gallura_tramonto_spiaggia", "Tramonto sulla spiaggia", "Il sole scende sul mare di Gallura: e' il momento migliore per la festa del villaggio.")
	_crea_tool(mondo, "TorciaFestaSpiaggia", Vector3(-1.5, 0.35, 12.6), "torcia", "Torcia")
	# Oggetti delle missioni storiche di Gallura, per renderle completabili anche nel villaggio.
	_crea_tool(mondo, "CestaGallura", Vector3(10.6, 0.25, 5.9), "cesta", "Cesta")
	_crea_covone(mondo, "CovoneGallura", Vector3(12.4, 0.05, 6.3), "grano", "cesta", 2)
	_crea_tool(mondo, "AsciaGallura", Vector3(-7.4, 0.25, -0.2), "ascia", "Ascia")
	_crea_ceppo(mondo, "CeppoGallura", Vector3(-8.4, 0.05, -1.4))
	_crea_tool(mondo, "MartelloGallura", Vector3(-12.6, 0.25, 12.4), "martello", "Martello")
	_crea_repairable(mondo, "StaccionataGallura", Vector3(-18.5, 0.05, 14.6), "staccionata", "Staccionata del recinto")
	_crea_tool(mondo, "ArcoGallura", Vector3(10.0, 0.25, -6.2), "arco", "Arco")
	_crea_bersaglio(mondo, "BersaglioGallura", Vector3(11.8, 0.05, -8.0))
	_crea_inspect(mondo, "FusoGallura", Vector3(-11.2, 0.25, -5.6), "pg.fuso", "Fuso con il gomitolo", "Il fuso e' un piccolo peso che si fa girare per filare la lana: la tessitrice lo usa davanti al telaio.", MOD_FUSO)
	_crea_inspect(mondo, "CiotolaGallura", Vector3(6.2, 0.35, 5.0), "pg.ciotola", "Ciotola di offerta", "La ciotola raccoglieva offerte di cibo e bevande per gli dei del villaggio.", MOD_CIOTOLA)
	_crea_inspect(mondo, "BronzettoGallura", Vector3(3.0, 0.35, 2.2), "pg.bronzetto", "Bronzetto nuragico", "Piccola statuetta di bronzo offerta come voto agli dei.", MOD_BRONZETTO)


# ================================================================ TORRES
static func popola_torres(mondo: Node3D, monte: Node3D) -> void:
	if mondo == null:
		return
	_assicura_guida(mondo)
	var casa_m := mondo.get_node_or_null("CasaPastore") as Node3D
	var casa_e := mondo.get_node_or_null("CasaPastoreRecinto") as Node3D
	var cap := mondo.get_node_or_null("CapannaVisitabile") as Node3D

	# T1 Pane e cortesia
	var pos_cont := _davanti_casa(casa_m, Vector3(2.6, 0.04, 5.7))
	_crea_npc(mondo, "NpcTorresContadino", "torres_contadino", "Contadino di Torres", MOD_CONTADINO, pos_cont, "torres_pane_cortesia",
		"Ho lavorato nei campi tutto il giorno e la pancia brontola. Nella Casa del Pastore c'e' una pagnotta sul tavolo: la prenderesti per me?",
		"Grazie! Ho ancora un po' di fame: il pane e' sul tavolo dentro la Casa del Pastore, a nord-ovest.",
		"Che buono questo pane! Sei un vero amico. Le porte di Torres sono sempre aperte per te.")
	_crea_action(mondo, "ConsegnaPaneTorres", pos_cont + Vector3(0.9, 0.35, 0.45), "torres_pane_consegnato", "Consegna la Pagnotta al contadino", ["pagnotta"], true, "Hai consegnato il pane al contadino.")

	# T2 Il gregge del recinto
	var pos_past := _davanti_casa(casa_e, Vector3(1.6, 0.04, 5.7))
	_crea_npc(mondo, "NpcTorresPastore", "torres_pastore", "Pastore di Torres", MOD_PASTORE, pos_past, "torres_gregge_recinto",
		"Le mie pecore hanno fame. Prendi la cesta qui accanto, raccogli due fasci di grano dal covone e avvicinati alle pecore del recinto.",
		"La cesta e' qui vicino a me; il covone di grano e' a lato del recinto. Seleziona la Cesta con I e premi R (AZIONE) vicino al covone.",
		"Le pecore sono sazie e tranquille. Grazie, giovane pastore!")
	_crea_tool(mondo, "CestaTorres", pos_past + Vector3(-1.4, 0.2, 0.8), "cesta", "Cesta")
	_crea_covone(mondo, "CovoneTorres", pos_past + Vector3(2.4, 0.05, 2.4), "grano", "cesta", 2)

	# T3 Le domus del sentiero
	var ths: Array = []
	if monte != null and monte.get("trailheads") != null and typeof(monte.get("trailheads")) == TYPE_ARRAY:
		ths = monte.get("trailheads") as Array
	var pos_pell := Vector3(0.0, 0.05, 0.0)
	if not ths.is_empty():
		var th0: Vector2 = ths[0] as Vector2
		pos_pell = Vector3(th0.x + 2.4, 0.05, th0.y + 3.2)
	_crea_npc(mondo, "NpcTorresPellegrino", "torres_pellegrino", "Pellegrino di Torres", MOD_PELLEGRINO, pos_pell, "torres_domus_sentiero",
		"Vorrei conoscere le domus del Sentiero Ovest: cerca le spirali dipinte nella prima domus e la stele nella Domus delle Fate. Portati una torcia accesa per vedere nel buio.",
		"Le domus sono lungo il Sentiero Ovest: la prima e' la DomusTorres1, la seconda la DomusTorres2. Avvicinati ai punti luminosi e premi E (MANO).",
		"Ora conosco anch'io i segni delle domus di Torres. Grazie!")
	_crea_inspect(mondo, "OsservazioneSpiraliTorres", _pos_davanti_domus(monte, "inizio"), "torres_domus_spirali", "Spirali dipinte", "Sulla parete della prima domus sono dipinte quattro spirali rosse su fondo ocra: un segno legato al ciclo della vita e all'acqua.")
	_crea_inspect(mondo, "OsservazioneSteleTorres", _pos_davanti_domus(monte, "fate"), "torres_domus_stele", "Stele della Domus delle Fate", "La stele scolpita racconta il passaggio dei pastori e il culto degli antenati nella Sardegna nuragica.")
	_crea_inspect(mondo, "OsservazioneDomusEstTorres", _pos_davanti_domus(monte, "necropoli"), "torres_domus_est", "Domus del Sentiero Est", "La domus a corridoio del Sentiero Est mostra come gli antichi ampliassero le tombe per piu' generazioni.")

	# T4 I fuochi di Torres
	var pos_capo := Vector3(-245.0, 0.02, -135.0)
	if cap != null:
		pos_capo = cap.to_global(Vector3(0.0, 0.04, 4.8))
		pos_capo.y = 0.02
	_crea_npc(mondo, "NpcTorresCapotribu", "torres_capotribu", "Capotribu di Torres", MOD_CAPOTRIBU, pos_capo, "torres_fuochi",
		"Il villaggio ha bisogno di luce. Prendi la Torcia nella capanna, accendi i due fuochi spenti ai piedi dei sentieri, sali fino al fuoco sempre acceso in vetta e torna ad accendere il braciere qui dentro.",
		"La Torcia e' sul tavolo della capanna. Accendila alla fucina (premi F). Poi accendi i due fuochi ai piedi dei sentieri e sali in vetta al Nuraghe.",
		"I fuochi di Torres brillano di nuovo! Il villaggio e' al sicuro.")
	# I 2 fuochi ai piedi dei sentieri sono i focolari 3D gia' presenti sul
	# monte (FuocoSentieroTorres1/2): diventano essi stessi l'obiettivo della
	# missione, senza aggiungere un braciere grigio di fianco.
	if monte != null:
		var falo_ovest := monte.get_node_or_null("FuocoSentieroTorres1") as FaloNuragico
		if falo_ovest != null:
			falo_ovest.abilita_missione("fuoco_sentiero_torres_1")
		var falo_est := monte.get_node_or_null("FuocoSentieroTorres2") as FaloNuragico
		if falo_est != null:
			falo_est.abilita_missione("fuoco_sentiero_torres_2")
	var pos_vetta := Vector3(-300.0, 96.0, 35.0)
	if monte != null:
		var pv = monte.get("nuraghe_vetta_pos")
		if pv is Vector3:
			pos_vetta = pv as Vector3
	_crea_checkpoint(mondo, "CheckpointFuocoVettaTorres", Vector3(pos_vetta.x + 3.8, pos_vetta.y + 0.2, pos_vetta.z + 9.2), "torres_fuoco_vetta", Vector3(4.4, 2.4, 4.0))
	_crea_inspect(mondo, "OsservazionePanoramaTorres", Vector3(pos_vetta.x + 7.0, pos_vetta.y + 0.8, pos_vetta.z + 8.8), "torres_panorama_vetta", "Panorama dalla vetta di Torres", "Dalla cima del Nuraghe di Torres si domina tutto il Giudicato: il mare, i villaggi e le greggi.")
	if cap != null:
		_crea_braciere(cap, "BraciereMissioneCapannaTorres", Vector3(0.0, 0.05, 1.6), "braciere della capanna", "braciere_capanna_torres")

	# T5 La veglia sulla terrazza
	var pos_sac := Vector3(-340.0, 0.02, -126.0)
	_crea_npc(mondo, "NpcTorresSacerdotessa", "torres_sacerdotessa", "Sacerdotessa di Torres", MOD_SACERDOTESSA, pos_sac, "torres_veglia_terrazza",
		"Per la veglia sulla terrazza mi servono due cose: la ciotola di offerta vicino al Nuraghe Quadrilobato e il braciere acceso sulla terrazza del Nuraghe in vetta. Puoi occupartene tu?",
		"La ciotola e' il punto luminoso accanto al Nuraghe Quadrilobato. Poi sali al Nuraghe in vetta e raggiungi la terrazza per accendere il braciere con la Torcia.",
		"La veglia e' pronta: il fuoco sulla terrazza protegge Torres. Grazie!")
	_crea_action(mondo, "CiotolaOffertaTorres", Vector3(-340.0, 0.45, -128.0), "torres_ciotola_presa", "Prendi la ciotola di offerta", [], false, "Hai preso la ciotola di offerta.", MOD_CIOTOLA, 0.9)
	var terrazza := _trova_terrazza(monte, "NuragheTorres")
	if terrazza != null:
		_crea_checkpoint(terrazza, "CheckpointTerrazzaTorres", Vector3(0.0, 0.05, -2.0), "torres_terrazza_veglia", Vector3(4.6, 2.2, 4.2))
		_crea_braciere(terrazza, "BraciereMissioneTerrazzaTorres", Vector3(1.35, 0.06, -1.9), "braciere della terrazza", "braciere_terrazza_torres")
		_crea_inspect(terrazza, "OsservazionePanoramaTerrazzaTorres", Vector3(-1.6, 0.55, -2.0), "torres_panorama_terrazza", "Panorama dalla terrazza", "Dalla terrazza del Nuraghe si vedono le due strade di Torres e le montagne lontane: un luogo perfetto per la veglia.")
	else:
		_crea_checkpoint(mondo, "CheckpointTerrazzaTorres", Vector3(pos_vetta.x, pos_vetta.y + 0.3, pos_vetta.z + 6.8), "torres_terrazza_veglia", Vector3(4.6, 2.2, 4.2))
		_crea_braciere(mondo, "BraciereMissioneTerrazzaTorres", Vector3(pos_vetta.x + 2.0, pos_vetta.y + 0.25, pos_vetta.z + 7.0), "braciere della terrazza", "braciere_terrazza_torres")
		_crea_inspect(mondo, "OsservazionePanoramaTerrazzaTorres", Vector3(pos_vetta.x - 2.0, pos_vetta.y + 0.8, pos_vetta.z + 7.2), "torres_panorama_terrazza", "Panorama dalla terrazza", "Dalla terrazza del Nuraghe si vedono le due strade di Torres e le montagne lontane.")


# ================================================================ ARBOREA
static func popola_arborea(mondo: Node3D, monte_o: Node3D, monte_e: Node3D) -> void:
	if mondo == null:
		return
	_assicura_guida(mondo)
	var casa_m := mondo.get_node_or_null("CasaPastore") as Node3D
	var casa_e := mondo.get_node_or_null("CasaPastoreRecinto") as Node3D
	var cap := mondo.get_node_or_null("CapannaVisitabile") as Node3D

	# A1 Lana e fuso
	var pos_tess := _davanti_casa(casa_m, Vector3(3.2, 0.04, 5.4))
	_crea_npc(mondo, "NpcArboreaTessitrice", "arborea_tessitrice", "Tessitrice di Arborea", MOD_TESSITRICE, pos_tess, "arborea_lana_fuso",
		"Ho lasciato il mio fuso con il gomitolo sul prato qui vicino. Lo vedi? Osservalo e dimmi com'e' fatto.",
		"Il fuso con il gomitolo e' sul prato a sinistra della casa: avvicinati al punto luminoso e premi E (MANO).",
		"Grazie! Con il fuso e la lana si fila e si tessono coperte calde per tutto il villaggio.")
	var p_fuso := _davanti_casa(casa_m, Vector3(-3.0, 0.22, 4.2))
	_crea_inspect(mondo, "FusoArborea", p_fuso, "arborea_fuso", "Fuso con il gomitolo", "Il fuso e' un piccolo peso di pietra o terracotta che si fa girare per filare la lana. Qui e' avvolto da un gomitolo colorato.", MOD_FUSO)

	# A2 Il recinto di Arborea
	var pos_past := _davanti_casa(casa_e, Vector3(1.8, 0.04, 5.8))
	_crea_npc(mondo, "NpcArboreaPastore", "arborea_pastore", "Pastore di Arborea", MOD_PASTORE, pos_past, "arborea_recinto",
		"La staccionata del recinto e' rotta e le pecore potrebbero scappare. Prendi il martello qui vicino e riparala con tre colpi.",
			"Il martello e' appoggiato qui vicino a me. Selezionalo con I, avvicinati alla staccionata rotta e premi R (AZIONE) tre volte.",
		"La staccionata e' di nuovo solida! Le pecore sono al sicuro. Grazie!")
	_crea_tool(mondo, "MartelloArborea", pos_past + Vector3(-1.4, 0.2, 0.8), "martello", "Martello")
	_crea_repairable(mondo, "StaccionataArborea", _davanti_casa(casa_e, Vector3(-9.6, 0.05, 12.3)), "staccionata_arborea", "Staccionata del recinto")

	# A3 A tavola con i pastori
	var pos_madre := _davanti_casa(casa_m, Vector3(-1.6, 0.04, 5.8))
	_crea_npc(mondo, "NpcArboreaMadre", "arborea_madre", "Madre di Arborea", MOD_DONNA, pos_madre, "arborea_tavola_pastori",
		"I pastori tornano dal pascolo e devo preparare il pranzo. Entra in casa, prendi Pagnotta, Formaggio, Banchetto e Borraccia dal tavolo, e portali qui.",
		"Entra nella Casa del Pastore: i 4 cibi sono i punti luminosi sul grande tavolo. Avvicinati a ciascuno e premi E (MANO), poi torna qui da me.",
		"Che bel pranzo! I pastori saranno felici. Grazie per l'aiuto!")
	var interno: Node3D = null
	if casa_m != null:
		interno = casa_m.get_node_or_null("CasaPastoreInterno") as Node3D
	if interno != null:
		_crea_action(interno, "CiboMissionePagnottaArborea", Vector3(2.05, 0.90, -0.55), "arborea_cibo_pagnotta", "Prendi: Pagnotta", [], false, "Pagnotta presa.", MOD_PAGNOTTA, 0.9)
		_crea_action(interno, "CiboMissioneFormaggioArborea", Vector3(2.55, 0.90, -0.95), "arborea_cibo_formaggio", "Prendi: Formaggio", [], false, "Formaggio preso.", MOD_FORMAGGIO, 0.9)
		_crea_action(interno, "CiboMissioneBanchettoArborea", Vector3(1.85, 0.90, -0.20), "arborea_cibo_banchetto", "Prendi: Banchetto", [], false, "Banchetto preso.", MOD_BANCHETTO, 0.9)
		_crea_action(interno, "CiboMissioneBorracciaArborea", Vector3(2.95, 0.90, -0.35), "arborea_cibo_borraccia", "Prendi: Borraccia", [], false, "Borraccia presa.", MOD_BORRACCIA, 0.9)
	_crea_action(mondo, "ServiTavolaArborea", pos_madre + Vector3(0.9, 0.35, 0.45), "arborea_servi_tavola", "Servi il pranzo sulla tavola", [], false, "Pranzo servito: i pastori ringraziano!")

	# A4 Le due cime di Arborea
	var pos_capo := Vector3(-260.0, 0.02, 190.0)
	if cap != null:
		pos_capo = cap.to_global(Vector3(0.0, 0.04, 4.8))
		pos_capo.y = 0.02
	_crea_npc(mondo, "NpcArboreaCapotribu", "arborea_capotribu", "Capotribu di Arborea", MOD_CAPOTRIBU, pos_capo, "arborea_due_cime",
		"Le due montagne di Arborea vegliano sul Giudicato. Sali sulle terrazze dei due nuraghi in vetta: una volta su ciascuna montagna, rinnova la Torcia ai fuochi sempre accesi.",
		"Ci sono due montagne: Ovest ed Est. Segui i sentieri fino ai nuraghi in vetta; in cima avvicinati al punto luminoso (checkpoint) e al fuoco sempre acceso.",
		"Hai raggiunto entrambe le cime! I due fuochi di Arborea vegliano sul Giudicato.")
	for coppia in [[monte_o, "Ovest", "NuragheArboreaOvest"], [monte_e, "Est", "NuragheArboreaEst"]]:
		var m := coppia[0] as Node3D
		var suff := String(coppia[1])
		var key := String(coppia[2])
		if m == null:
			continue
		var pv = m.get("nuraghe_vetta_pos")
		if not (pv is Vector3):
			continue
		var p: Vector3 = pv as Vector3
		var nome_cp := "CheckpointVettaArborea" + suff
		var obj_cp := "arborea_vetta_ovest" if suff == "Ovest" else "arborea_vetta_est"
		_crea_checkpoint(mondo, nome_cp, Vector3(p.x + 3.8, p.y + 0.3, p.z + 9.0), obj_cp, Vector3(4.6, 2.4, 4.2))

	# A5 La via delle domus
	var pos_sac := Vector3(-260.0, 0.02, 194.0)
	_crea_npc(mondo, "NpcArboreaSacerdotessa", "arborea_sacerdotessa", "Sacerdotessa di Arborea", MOD_SACERDOTESSA, pos_sac, "arborea_via_domus",
		"La montagna Ovest custodisce 4 domus. Percorri i suoi due sentieri: osserva le spirali nella Domus 1, la stele nella Domus 2 e dall'esterno la necropoli e la Domus nuragica.",
		"Le domus sono sulla montagna Ovest. Cerca i punti luminosi davanti a ogni domus e premi E (MANO). Le domus visitabili sono buie: accendi la Torcia a un fuoco acceso.",
		"Ora conosci tutte le domus di Arborea Ovest. La loro memoria e' affidata a te.")
	var domus_insp = [
		[monte_o, "inizio", "arborea_domus_o1", "Spirali della Domus 1", "Le quattro spirali rosse su fondo ocra decorano la parete della domus: un simbolo legato all'acqua e al ciclo della vita.", "OsservazioneDomusArboreaO1"],
		[monte_o, "fate", "arborea_domus_o2", "Stele della Domus 2", "La stele della Domus delle Fate racconta il culto degli antenati e il passaggio dei pastori.", "OsservazioneDomusArboreaO2"],
		[monte_o, "necropoli", "arborea_domus_o3", "Domus necropoli", "La domus a corridoio era usata come sepoltura collettiva per piu' generazioni.", "OsservazioneDomusArboreaO3"],
		[monte_o, "nuragica", "arborea_domus_o4", "Domus nuragica", "La Domus nuragica mostra l'ingresso basso e la camera circolare tipica dell'architettura funeraria nuragica.", "OsservazioneDomusArboreaO4"],
		[monte_e, "fate", "arborea_domus_e1", "Domus delle Fate della montagna Est", "Anche la montagna Est ha la sua Domus delle Fate, con la stele e i rilievi sulla pietra.", "OsservazioneDomusArboreaE1"],
	]
	for d_v in domus_insp:
		var dd: Array = d_v
		var m := dd[0] as Node3D
		var p := _pos_davanti_domus(m, String(dd[1]))
		if p != Vector3.ZERO:
			_crea_inspect(mondo, String(dd[5]), p, String(dd[2]), String(dd[3]), String(dd[4]))


# ================================================================ CALARI
static func popola_calari(mondo: Node3D, monte: Node3D) -> void:
	if mondo == null:
		return
	_assicura_guida(mondo)
	var casa_m := mondo.get_node_or_null("CasaPastore") as Node3D
	var casa_e := mondo.get_node_or_null("CasaPastoreRecinto") as Node3D
	var cap := mondo.get_node_or_null("CapannaVisitabile") as Node3D

	# C1 Il raccolto per il pane
	var pos_cont := _davanti_casa(casa_m, Vector3(2.6, 0.04, 5.7))
	_crea_npc(mondo, "NpcCalariContadino", "calari_contadino", "Contadino di Calari", MOD_CONTADINO_ZAPP, pos_cont, "calari_raccolto_pane",
		"Sto preparando il pane per la cena ma il grano e' ancora sul covone. Prendi la cesta qui vicino, raccogli due fasci di grano e portali qui!",
		"La cesta e' qui vicino a me; il covone e' a lato del campo. Seleziona la Cesta con I e premi R (AZIONE) vicino al covone, due volte.",
		"Grazie! Con questo grano faro' il pane per tutto il villaggio.")
	_crea_tool(mondo, "CestaCalari", pos_cont + Vector3(-1.4, 0.2, 0.8), "cesta", "Cesta")
	_crea_covone(mondo, "CovoneCalari", pos_cont + Vector3(2.4, 0.05, 2.4), "grano", "cesta", 2)

	# C2 L'acqua del gregge
	var pos_past := _davanti_casa(casa_e, Vector3(1.8, 0.04, 5.8))
	_crea_npc(mondo, "NpcCalariPastore", "calari_pastore", "Pastore di Calari", MOD_PASTORE, pos_past, "calari_acqua_gregge",
		"Le pecore del recinto hanno sete. Prendi il vaso qui vicino, riempilo alla Fonte Sud e versa l'acqua nell'abbeveratoio davanti al recinto.",
		"Il vaso e' qui vicino a me. La Fonte Sud e' la fonte nuragica in pietra a ovest della casa; l'abbeveratoio e' davanti al recinto.",
		"Le pecore bevono finalmente! Sei stato di grande aiuto.")
	_crea_tool(mondo, "VasoCalari", pos_past + Vector3(-1.4, 0.25, 0.8), "vaso", "Vaso")
	var fonte_sud := _crea_action(mondo, "FonteSudCalari", Vector3(290.0, 0.45, 467.5), "calari_fonte_sud", "Riempi il Vaso alla Fonte Sud", ["vaso"], false, "Vaso riempito alla Fonte Sud.")
	if fonte_sud != null:
		fonte_sud.ripetibile = true
		fonte_sud.hide_on_use = false
		fonte_sud.vase_set_full = true
	var abb_calari := _crea_abbeveratoio(mondo, "AbbeveratoioCalari", _davanti_casa(casa_e, Vector3(-9.6, 0.05, 12.3)), "calari_abbeveratoio")
	if abb_calari != null:
		# Versando l'acqua alle pecore con un vaso pieno (anche riempito altrove)
		# il gioco riconosce anche il passaggio dell'acqua.
		abb_calari.extra_events = [{"type": "action", "target": "calari_fonte_sud"}]

	# C3 Il pane del guardiano
	var cap_ing := mondo.get_node_or_null("CapannaVisitabileIngresso") as Node3D
	var pos_pell := Vector3(190.0, 0.02, 512.0)
	if cap_ing != null:
		pos_pell = cap_ing.to_global(Vector3(0.0, 0.04, 4.8))
		pos_pell.y = 0.02
	_crea_npc(mondo, "NpcCalariPellegrina", "calari_pellegrina", "Pellegrina di Calari", MOD_PELLEGRINO, pos_pell, "calari_pane_guardiano",
		"Un cinghiale affamato mi impedisce di entrare nella Domus delle Fate. Se gli lasci del pane si calmera': il pane e' sul tavolino della capanna qui accanto. Poi osserva la stele per me.",
		"Il pane e' dentro la CapannaVisitabileIngresso. Segui il sentiero, supera il primo fiume con un DOPPIO SALTO e alla Domus delle Fate avvicinati al cinghiale: premi E (MANO) con il Pane.",
		"Grazie! Il cinghiale ha mangiato e io ho potuto vedere la stele della Domus delle Fate.")
	var boar: Node3D = null
	if monte != null:
		boar = monte.get_node_or_null("CinghialeDomusFate") as Node3D
	var pos_feed := _pos_davanti_domus(monte, "fate", 0.4, -2.2)
	if boar != null:
		pos_feed = boar.global_position + Vector3(1.2, 0.35, 1.0)
	_crea_action(mondo, "NutriCinghialeCalari", pos_feed, "calari_nutri_cinghiale", "Lascia il Pane al cinghiale", ["pagnotta"], true, "Il cinghiale mangia il pane e si allontana tranquillo.")
	_crea_inspect(mondo, "OsservazioneSteleCalari", _pos_davanti_domus(monte, "fate"), "calari_stele_domus2", "Stele della Domus delle Fate", "La stele e i rilievi della Domus delle Fate raccontano il culto degli antenati e il passaggio dei pellegrini.")
	_crea_inspect(mondo, "OsservazioneSpiraliCalari", _pos_davanti_domus(monte, "inizio"), "calari_spirali_domus1", "Spirali dipinte della DomusCalari1", "Quattro spirali rosse su fondo ocra decorano la parete della prima domus: un segno legato all'acqua e al ciclo della vita.")

	# C4 Il fuoco del Nuraghe Trilobato
	var pos_capo := Vector3(195.0, 0.02, 252.0)
	if cap != null:
		pos_capo = cap.to_global(Vector3(0.0, 0.04, 4.8))
		pos_capo.y = 0.02
	_crea_npc(mondo, "NpcCalariCapotribu", "calari_capotribu", "Capotribu di Calari", MOD_CAPOTRIBU, pos_capo, "calari_fuoco_losa",
		"Il braciere della capanna deve bruciare con il fuoco del Nuraghe Trilobato. Prendi la Torcia, sali fino ai due fuochi all'ingresso del Nuraghe Trilobato e torna ad accendere il braciere qui dentro.",
		"Torcia dalla capanna; primo fiume = DOPPIO SALTO; secondo fiume = TAVOLA (R); in vetta avvicinati ai due fuochi del Nuraghe Trilobato (checkpoint); poi torna e accendi il braciere (E / MANO).",
		"Il fuoco del Nuraghe Trilobato illumina la capanna! Il Capotribu ti e' grato.")
	var f1 := mondo.get_node_or_null("FuocoLosa1") as Node3D
	var f2 := mondo.get_node_or_null("FuocoLosa2") as Node3D
	var pos_losa := Vector3(190.0, 86.5, 390.0)
	if f1 != null and f2 != null:
		pos_losa = f1.global_position.lerp(f2.global_position, 0.5) + Vector3(0.0, 0.25, 3.0)
	_crea_checkpoint(mondo, "CheckpointFuochiLosa", pos_losa, "calari_losa_fuochi", Vector3(5.0, 2.4, 3.6))
	if cap != null:
		_crea_braciere(cap, "BraciereMissioneCapannaCalari", Vector3(0.0, 0.05, 1.6), "braciere della capanna", "braciere_capanna_calari")

	# C5 Il segreto del Pozzo Sacro Cristina
	var pozzo := mondo.get_node_or_null("PozzoSantaCristina") as Node3D
	var pos_sac := Vector3(-68.0, 0.02, 400.0)
	if pozzo != null:
		pos_sac = pozzo.to_global(Vector3(3.2, 0.04, 11.8))
		pos_sac.y = 0.02
	_crea_npc(mondo, "NpcCalariSacerdotessa", "calari_sacerdotessa", "Sacerdotessa del Pozzo", MOD_SACERDOTESSA, pos_sac, "calari_pozzo_santa_cristina",
		"Il Pozzo Sacro Cristina custodisce l'acqua sacra. Prendi il vaso qui vicino, scendi fino alla vasca, osservala e riempilo con la sua acqua.",
		"Il vaso e' qui vicino a me. Entra nel recinto del pozzo, scendi la scala di pietra fino alla camera a tholos e avvicinati alla vasca turchese: premi E (MANO) per osservarla e riempire il Vaso.",
		"L'acqua sacra del pozzo e' con te. Che il tuo cammino sia benedetto.")
	_crea_tool(mondo, "VasoPozzoCalari", pos_sac + Vector3(-1.2, 0.25, 0.8), "vaso", "Vaso")
	var interno: Node3D = null
	if pozzo != null:
		interno = pozzo.get_node_or_null("PozzoInterno") as Node3D
	if interno != null:
		_crea_inspect(interno, "OsservazioneVascaPozzo", Vector3(0.0, -3.35, -2.15), "calari_pozzo_vasca", "Vasca del Pozzo Sacro Cristina", "La vasca d'acqua turchese si trova sul fondo della camera a tholos: qui i nuragici celebravano il culto delle acque.")
		var riempi_pozzo := _crea_action(interno, "RiempiVasoPozzo", Vector3(0.95, -3.35, -2.15), "calari_riempi_vaso_pozzo", "Riempi il Vaso alla vasca sacra", ["vaso"], false, "Hai riempito il Vaso con l'acqua del Pozzo Sacro Cristina.")
		_configura_riempi_pozzo(riempi_pozzo)
	else:
		_crea_inspect(mondo, "OsservazioneVascaPozzo", Vector3(-68.0, 0.8, 400.0), "calari_pozzo_vasca", "Vasca del Pozzo Sacro Cristina", "La vasca d'acqua turchese si trova sul fondo della camera a tholos.")
		var riempi_pozzo2 := _crea_action(mondo, "RiempiVasoPozzo", Vector3(-67.0, 0.6, 400.0), "calari_riempi_vaso_pozzo", "Riempi il Vaso alla vasca sacra", ["vaso"], false, "Hai riempito il Vaso con l'acqua del Pozzo Sacro Cristina.")
		_configura_riempi_pozzo(riempi_pozzo2)


static func _configura_riempi_pozzo(act: QuestActionComponent) -> void:
	if act == null:
		return
	# Riempie il vaso con l'acqua sacra (sorgente), riutilizzabile e con
	# qualunque Vaso il giocatore possieda.
	act.ripetibile = true
	act.hide_on_use = false
	act.vase_spring_fill = true


static func _trova_terrazza(monte: Node3D, nome_nuraghe: String) -> Node3D:
	if monte == null:
		return null
	var nura := monte.find_child(nome_nuraghe, true, false) as Node3D
	if nura == null:
		return null
	var interno := nura.find_child("NuragheInterno", true, false) as Node3D
	if interno == null:
		return null
	return interno.find_child("Terrazza", true, false) as Node3D
