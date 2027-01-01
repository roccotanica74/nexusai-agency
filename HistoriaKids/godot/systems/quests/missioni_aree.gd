class_name MissioniAree
extends RefCounted

## Definizione data-driven delle missioni delle 4 aree (Torres, Arborea, Calari
## e la festa sulla spiaggia di Gallura). Le missioni storiche di Gallura
## restano nei .tres esistenti; queste vengono create in codice e caricate da
## QuestManager. Ogni missione ha suggerimenti progressivi (hint1..hint3).

const FACILE := 150
const MEDIA := 300
const PRINCIPALE := 600

## Percorso ufficiale: 5 missioni per Giudicato, sempre in sequenza 1 -> 5.
## Le altre missioni di Gallura (arciere, tessitrice, sacerdotessa) sono
## "Incontri facoltativi" fuori dal percorso.
const PERCORSI := {
	"village": ["contadino_raccolto", "artigiana_forno", "pastore_recinto", "gallura_festa_spiaggia", "prova_capotribu"],
	"torres": ["torres_pane_cortesia", "torres_gregge_recinto", "torres_domus_sentiero", "torres_fuochi", "torres_veglia_terrazza"],
	"arborea": ["arborea_lana_fuso", "arborea_recinto", "arborea_tavola_pastori", "arborea_due_cime", "arborea_via_domus"],
	"calari": ["calari_raccolto_pane", "calari_acqua_gregge", "calari_pane_guardiano", "calari_fuoco_losa", "calari_pozzo_santa_cristina"],
}

const AREE_ORDINE := ["village", "torres", "arborea", "calari"]
const NOMI_AREE := {"village": "Gallura", "torres": "Torres", "arborea": "Arborea", "calari": "Calari"}


static func area_per_zona(zona: String) -> String:
	match zona:
		"gallura", "village", "visita":
			return "village"
		"torres":
			return "torres"
		"arborea":
			return "arborea"
		"calari":
			return "calari"
	return "village"


static func percorso(area: String) -> Array:
	return PERCORSI.get(area, [])


static func area_di(id: String) -> String:
	for area in AREE_ORDINE:
		if id in (PERCORSI[area] as Array):
			return area
	return ""


static func indice_nel_percorso(id: String) -> int:
	var area := area_di(id)
	if area == "":
		return -1
	return (PERCORSI[area] as Array).find(id)


static func numero_missione(id: String) -> int:
	return indice_nel_percorso(id) + 1


static func precedente(id: String) -> String:
	var idx := indice_nel_percorso(id)
	if idx <= 0:
		return ""
	var area := area_di(id)
	return str((PERCORSI[area] as Array)[idx - 1])


static func prossima(id: String) -> String:
	var idx := indice_nel_percorso(id)
	if idx < 0:
		return ""
	var area := area_di(id)
	var arr: Array = PERCORSI[area] as Array
	if idx + 1 >= arr.size():
		return ""
	return str(arr[idx + 1])


static func bloccata_da(id: String, completate: Array) -> String:
	var prev := precedente(id)
	if prev != "" and not (prev in completate):
		return prev
	return ""


static func missione_corrente(area: String, completate: Array) -> String:
	for qid_v in percorso(area):
		var qid := str(qid_v)
		if not (qid in completate):
			return qid
	return ""


static func completate_area(area: String, completate: Array) -> int:
	var n := 0
	for qid_v in percorso(area):
		if str(qid_v) in completate:
			n += 1
	return n


static func totale_completate(completate: Array) -> int:
	var n := 0
	for area in AREE_ORDINE:
		n += completate_area(area, completate)
	return n


static func totale_percorso() -> int:
	return AREE_ORDINE.size() * 5


static func riepilogo_percorsi(completate: Array) -> String:
	var parti: Array[String] = []
	for area in AREE_ORDINE:
		parti.append("%s %d/5" % [str(NOMI_AREE[area]), completate_area(area, completate)])
	return " · ".join(parti)


static func tutte() -> Array:
	var out: Array = []
	out.append(_q("torres_pane_cortesia", "Pane e cortesia", "torres", "facile", FACILE,
		"torres_contadino", "Contadino di Torres",
		"Il contadino di Torres ha lavorato tutto il giorno e ha fame. Nella Casa del Pastore (quella a nord-ovest) trovi il pane sul tavolo: prendilo e portaglielo. Se vuoi, prendi anche la borraccia per la madre.",
		"1) Entra nella Casa del Pastore a nord-ovest. 2) Avvicinati alla PAGNOTTA sul tavolo e premi E (MANO). 3) Torna dal contadino e consegna il pane con E (MANO).",
		"La pagnotta e' sul grande tavolo di legno dentro la Casa del Pastore. Se non la vedi, premi I per aprire l'inventario: potrebbe essere gia' con te.",
		"Manca poco: avvicinati al contadino con la pagnotta nell'inventario e premi E (MANO) per consegnarla.",
		[
			_o("prendi_pagnotta", "collect_tool", "pagnotta", "Prendi la Pagnotta dal tavolo della Casa del Pastore"),
			_o("consegna_pane", "action", "torres_pane_consegnato", "Porta la Pagnotta al contadino e consegnala (E / MANO)"),
			_o("prendi_borraccia", "collect_tool", "borraccia", "Facoltativo: prendi anche la Borraccia", 1, true),
		], "badge_pane_cortesia"))
	out.append(_q("torres_gregge_recinto", "Il gregge del recinto", "torres", "facile", FACILE,
		"torres_pastore", "Pastore di Torres",
		"Il pastore di Torres deve sfamare le pecore del recinto. Prendi la Cesta vicino a lui, raccogli 2 fasci di grano dal covone e avvicinati alle pecore del recinto.",
		"1) Prendi la CESTA vicino al pastore (E / MANO). 2) Avvicinati al COVONE e premi R (AZIONE) per raccogliere il grano. 3) Avvicinati alle pecore del recinto. La Cesta deve essere selezionata: premi I e scegli Cesta.",
		"Per raccogliere il grano serve la Cesta: se non ce l'hai, e' appoggiata vicino al pastore. Selezionala dall'inventario (I) e premi R vicino al covone.",
		"Il covone e' a destra del recinto: avvicinati, seleziona la Cesta e premi R (AZIONE) due volte. Poi avvicinati alle pecore.",
		[
			_o("prendi_cesta", "collect_tool", "cesta", "Prendi la Cesta vicino al pastore"),
			_o("raccogli_grano", "gather", "grano", "Raccogli 2 fasci di grano dal covone con la Cesta (R)", 2),
			_o("saluta_muflone", "meet_animal", "muflone", "Facoltativo: avvicinati a un muflone", 1, true),
		], "badge_amico_gregge"))
	out.append(_q("torres_domus_sentiero", "Le domus del sentiero", "torres", "facile", FACILE,
		"torres_pellegrino", "Pellegrino di Torres",
		"Il pellegrino vuole conoscere le domus del Sentiero Ovest. Accendi la Torcia a un fuoco acceso, entra nella prima domus e osserva le spirali dipinte, poi entra nella Domus delle Fate e osserva la stele.",
		"1) Prendi una Torcia (nella Capanna del Capotribu) e accendila a un fuoco acceso con F/AZIONE. 2) Segui il Sentiero Ovest: entra nella DomusTorres1 e premi E sulle SPIRALI. 3) Piu' avanti entra nella DomusTorres2 e premi E sulla STELE.",
		"Le domus sono sul Sentiero Ovest. La prima e' buia: serve la Torcia accesa (premi F accanto a un fuoco acceso). Le spirali sono sulla parete della prima domus, la stele nella seconda.",
		"Cammina sul Sentiero Ovest fino alla prima domus: avvicinati al punto luminoso all'ingresso e premi E (MANO) per osservare le spirali. Poi prosegui fino alla seconda domus e osserva la stele.",
		[
			_o("spirali", "inspect", "torres_domus_spirali", "Osserva le spirali dipinte nella DomusTorres1 (E / MANO)"),
			_o("stele", "inspect", "torres_domus_stele", "Osserva la stele nella DomusTorres2 (E / MANO)"),
			_o("domus_est", "inspect", "torres_domus_est", "Facoltativo: osserva una domus del Sentiero Est", 1, true),
		], "badge_memoria_domus"))
	out.append(_q("torres_fuochi", "I fuochi di Torres", "torres", "media", MEDIA,
		"torres_capotribu", "Capotribu di Torres",
		"Il Capotribu vuole riaccendere i fuochi di Torres. Prendi la Torcia nella capanna, accendi i 2 fuochi spenti ai piedi dei sentieri, sali fino al fuoco sempre acceso in vetta al Nuraghe, rinnova la torcia e torna ad accendere il braciere della capanna.",
		"1) Prendi la Torcia sul tavolo della Capanna del Capotribu e accendila alla fucina (F/AZIONE). 2) Accendi i 2 fuochi spenti ai piedi dei sentieri con E/AZIONE. 3) Sali al Nuraghe in vetta, avvicinati al fuoco sempre acceso (checkpoint). 4) Torna alla capanna e accendi il braciere con E/AZIONE.",
		"Per accendere qualcosa ti serve la Torcia ACCESA: prendila nella capanna e accendila alla fucina. I due fuochi sono ai piedi del Sentiero Ovest e del Sentiero Est. Il fuoco della vetta e' sempre acceso.",
		"Ricontrolla l'ordine: 1) Torcia accesa. 2) Fuoco del Sentiero Ovest. 3) Fuoco del Sentiero Est. 4) Fuoco in vetta (checkpoint). 5) Braciere dentro la Capanna del Capotribu. Avvicinati al punto luminoso e premi E (MANO).",
		[
			_o("fuoco_ovest", "light", "fuoco_sentiero_torres_1", "Accendi il fuoco spento ai piedi del Sentiero Ovest (E / MANO)"),
			_o("fuoco_est", "light", "fuoco_sentiero_torres_2", "Accendi il fuoco spento ai piedi del Sentiero Est (E / MANO)"),
			_o("vetta", "checkpoint", "torres_fuoco_vetta", "Raggiungi il fuoco sempre acceso in vetta al Nuraghe"),
			_o("braciere", "light", "braciere_capanna_torres", "Accendi il braciere dentro la Capanna del Capotribu (E / MANO)"),
			_o("panorama", "inspect", "torres_panorama_vetta", "Facoltativo: osserva il panorama dalla vetta", 1, true),
		], "badge_guardiano_fuochi"))
	out.append(_q("torres_veglia_terrazza", "La veglia sulla terrazza", "torres", "media", MEDIA,
		"torres_sacerdotessa", "Sacerdotessa di Torres",
		"La Sacerdotessa prepara la veglia sulla terrazza del Nuraghe. Prendi la ciotola di offerta vicino al Nuraghe Quadrilobato, sali fino alla terrazza del Nuraghe in vetta, accendi il braciere con la Torcia e osserva il panorama.",
		"1) Prendi la ciotola di offerta vicino al Nuraghe Quadrilobato (E / MANO). 2) Sali al Nuraghe in vetta e percorri la scala fino alla TERRAZZA. 3) Con la Torcia accesa, premi E sul braciere della terrazza. 4) Osserva il panorama (E / MANO).",
		"La ciotola e' il punto luminoso vicino al Nuraghe Quadrilobato, a ovest del villaggio. Per salire sulla terrazza entra nel Nuraghe in vetta e segui la scala di pietra fino in cima: il braciere e' sulla terrazza.",
		"Sei sulla terrazza? Avvicinati al braciere al centro e premi E (MANO) con la Torcia accesa. Poi avvicinati al punto panoramico e premi E. Se la Torcia e' spenta, accendila a un fuoco acceso con F.",
		[
			_o("ciotola", "action", "torres_ciotola_presa", "Prendi la ciotola di offerta vicino al Nuraghe Quadrilobato (E / MANO)"),
			_o("terrazza", "checkpoint", "torres_terrazza_veglia", "Sali sulla terrazza del Nuraghe in vetta"),
			_o("braciere_terrazza", "light", "braciere_terrazza_torres", "Accendi il braciere sulla terrazza con la Torcia (E / MANO)"),
			_o("panorama", "inspect", "torres_panorama_terrazza", "Osserva il panorama dalla terrazza (E / MANO)"),
		], "badge_veglia_terrazza"))

	out.append(_q("arborea_lana_fuso", "Lana e fuso", "arborea", "facile", FACILE,
		"arborea_tessitrice", "Tessitrice di Arborea",
		"La Tessitrice di Arborea ha lasciato il fuso con il gomitolo sul prato vicino alla Casa del Pastore. Trovalo, osservalo e riferisci alla Tessitrice.",
		"1) Esci dalla Casa del Pastore a nord-ovest e cerca il FUSO con il gomitolo sul prato (punto luminoso). 2) Avvicinati e premi E (MANO) per osservarlo. 3) Torna dalla Tessitrice.",
		"Il fuso e' appoggiato sull'erba davanti alla Casa del Pastore, a sinistra dell'ingresso. Avvicinati al punto luminoso e premi E (MANO).",
		"Segui il prato a sinistra della Casa del Pastore: il fuso con il gomitolo e' il punto luminoso vicino alla recinzione. Premi E (MANO).",
		[
			_o("fuso", "inspect", "arborea_fuso", "Osserva il Fuso con il gomitolo sul prato (E / MANO)"),
			_o("pecora", "meet_animal", "pecora", "Facoltativo: avvicinati a una pecora del cortile", 1, true),
		], "badge_lana_fuso"))
	out.append(_q("arborea_recinto", "Il recinto di Arborea", "arborea", "facile", FACILE,
		"arborea_pastore", "Pastore di Arborea",
		"Il pastore di Arborea ha bisogno di una mano: la staccionata del recinto e' rotta. Prendi il Martello vicino a lui e riparala con 3 colpi, poi avvicinati alle pecore.",
		"1) Prendi il MARTELLO vicino al pastore (E / MANO) e selezionalo con I. 2) Avvicinati alla staccionata rotta e premi R (AZIONE) 3 volte. 3) Avvicinati alle pecore del recinto.",
		"Il Martello e' appoggiato vicino al pastore. Selezionalo dall'inventario (I), avvicinati alla staccionata rotta e premi R (AZIONE) per ogni colpo: servono 3 colpi.",
		"Controlla di avere il Martello selezionato (premi I e scegli Martello). Avvicinati alla staccionata e premi R (AZIONE): 3 colpi e il recinto e' riparato.",
		[
			_o("ripara", "repair", "staccionata_arborea", "Ripara la staccionata rotta con il Martello (R x3)"),
			_o("pecora", "meet_animal", "pecora", "Facoltativo: avvicinati a una pecora del recinto", 1, true),
		], "badge_recinto_sicuro"))
	out.append(_q("arborea_tavola_pastori", "A tavola con i pastori", "arborea", "facile", FACILE,
		"arborea_madre", "Madre di Arborea",
		"I pastori tornano dal pascolo e la madre prepara il pranzo. Entra nella Casa del Pastore, raccogli Pagnotta, Formaggio, Banchetto e Borraccia, e servili sulla tavola vicino a lei.",
		"1) Entra nella Casa del Pastore a nord-ovest. 2) Avvicinati ai 4 cibi sul tavolo e premi E (MANO) su ciascuno: Pagnotta, Formaggio, Banchetto, Borraccia. 3) Torna dalla madre e premi E (MANO) per servire la tavola.",
		"Il pranzo e' composto da 4 cibi: Pagnotta, Formaggio, Banchetto e Borraccia. Sono tutti sul tavolo dentro la Casa del Pastore: avvicinati a ciascun piatto e premi E (MANO).",
		"Se manca un cibo, rientra nella Casa del Pastore: i 4 punti luminosi sul tavolo sono Pagnotta, Formaggio, Banchetto e Borraccia. Dopo averli presi tutti, torna dalla madre e premi E (MANO).",
		[
			_o("pagnotta", "action", "arborea_cibo_pagnotta", "Prendi la Pagnotta dal tavolo (E / MANO)"),
			_o("formaggio", "action", "arborea_cibo_formaggio", "Prendi il Formaggio dal tavolo (E / MANO)"),
			_o("banchetto", "action", "arborea_cibo_banchetto", "Prendi il Banchetto dal tavolo (E / MANO)"),
			_o("borraccia", "action", "arborea_cibo_borraccia", "Prendi la Borraccia dal tavolo (E / MANO)"),
			_o("servi", "action", "arborea_servi_tavola", "Servi il pranzo alla madre (E / MANO)"),
			_o("pecora", "meet_animal", "pecora", "Facoltativo: avvicinati a una pecora del cortile", 1, true),
		], "badge_banchetto_pronto"))
	out.append(_q("arborea_due_cime", "Le due cime di Arborea", "arborea", "media", MEDIA,
		"arborea_capotribu", "Capotribu di Arborea",
		"Le due montagne di Arborea vegliano sul Giudicato. Sali sulla terrazza del Nuraghe della montagna Ovest e su quella della montagna Est: in vetta rinnova la Torcia ai fuochi sempre accesi.",
		"1) Parti dal villaggio e sali su una montagna (Ovest o Est) seguendo un sentiero fino alla vetta. 2) Avvicinati al Nuraghe/terrazza e al fuoco sempre acceso (checkpoint). 3) Scendi e sali sull'altra montagna fino all'altro Nuraghe in vetta. 4) Rinnova la Torcia al fuoco con F.",
		"Ci sono due montagne: Arborea Ovest e Arborea Est, una a sinistra e una a destra del Giudicato. Ogni montagna ha 2 sentieri che portano in vetta al Nuraghe con un fuoco sempre acceso: raggiungi entrambe le vette.",
		"Manca una cima: controlla di aver raggiunto sia il fuoco in vetta alla montagna Ovest sia quello sulla montagna Est. Sei sulla strada giusta? Avvicinati al punto luminoso in cima e premi E (MANO) se richiesto.",
		[
			_o("vetta_ovest", "checkpoint", "arborea_vetta_ovest", "Raggiungi la terrazza del Nuraghe sulla montagna Ovest"),
			_o("vetta_est", "checkpoint", "arborea_vetta_est", "Raggiungi la terrazza del Nuraghe sulla montagna Est"),
			_o("cervo", "meet_animal", "cervo", "Facoltativo: avvicinati a un cervo sul sentiero", 1, true),
		], "badge_due_cime"))
	out.append(_q("arborea_via_domus", "La via delle domus", "arborea", "media", MEDIA,
		"arborea_sacerdotessa", "Sacerdotessa di Arborea",
		"La Sacerdotessa vuole che tu conosca le 4 domus della montagna Ovest. Percorri i due sentieri: entra nelle 2 domus visitabili con la torcia accesa e osserva le altre 2 dall'esterno.",
		"1) Sali sulla montagna Ovest. 2) Sentiero Sud-Est: osserva le spirali della Domus 1 e la stele della Domus 2 (serve la Torcia accesa). 3) Sentiero Nord-Est: osserva dall'esterno la Domus necropoli e la Domus nuragica. Avvicinati ai punti luminosi e premi E (MANO).",
		"Sulla montagna Ovest ci sono 2 sentieri, ognuno con 2 domus. I punti luminosi sono davanti all'ingresso di ogni domus: avvicinati e premi E (MANO). Le domus visitabili sono buie: accendi prima la Torcia a un fuoco acceso.",
		"Ti manca una domus: le 4 della montagna Ovest sono Domus 1 (spirali), Domus 2 (stele), Domus 3 (necropoli) e Domus 4 (nuragica). Cerca i punti luminosi lungo i due sentieri e premi E (MANO).",
		[
			_o("o1", "inspect", "arborea_domus_o1", "Osserva le spirali nella Domus 1 (E / MANO)"),
			_o("o2", "inspect", "arborea_domus_o2", "Osserva la stele nella Domus 2 (E / MANO)"),
			_o("o3", "inspect", "arborea_domus_o3", "Osserva dall'esterno la Domus necropoli (E / MANO)"),
			_o("o4", "inspect", "arborea_domus_o4", "Osserva dall'esterno la Domus nuragica (E / MANO)"),
			_o("e1", "inspect", "arborea_domus_e1", "Facoltativo: osserva una domus della montagna Est", 1, true),
		], "badge_custode_domus"))

	out.append(_q("calari_raccolto_pane", "Il raccolto per il pane", "calari", "facile", FACILE,
		"calari_contadino", "Contadino di Calari",
		"Il contadino di Calari prepara il pane per la cena. Prendi la Cesta in casa, raccogli 2 fasci di grano dal covone e portali al contadino.",
		"1) Entra nella Casa del Pastore a ovest e prendi la CESTA (E / MANO). 2) Esci e avvicinati al COVONE: seleziona Cesta con I e premi R (AZIONE) due volte. 3) Avvicinati alle pecore del cortile se vuoi.",
		"La Cesta e' appoggiata vicino al contadino o dentro la casa. Dopo averla presa, selezionala in Strumenti e inventario (I) e premi R (AZIONE) vicino al covone di grano.",
		"Il covone e' vicino al campo, a lato della Casa del Pastore. Avvicinati con la Cesta selezionata e premi R (AZIONE) due volte. Se non hai la Cesta, e' il punto luminoso vicino al contadino.",
		[
			_o("prendi_cesta", "collect_tool", "cesta", "Prendi la Cesta vicino al contadino"),
			_o("grano", "gather", "grano", "Raccogli 2 fasci di grano dal covone con la Cesta (R)", 2),
			_o("borraccia", "collect_tool", "borraccia", "Facoltativo: prendi la Borraccia dalla Casa del Pastore", 1, true),
		], "badge_panettiere"))
	out.append(_q("calari_acqua_gregge", "L'acqua del gregge", "calari", "facile", FACILE,
		"calari_pastore", "Pastore di Calari",
		"Le pecore del recinto hanno sete. Prendi il Vaso vicino al pastore, riempilo alla Fonte Sud e versa l'acqua nell'abbeveratoio del recinto.",
		"1) Prendi il VASO vicino al pastore (E / MANO). 2) Vai alla FONTE SUD (il punto luminoso con l'acqua, a ovest del recinto) e premi E (MANO) per riempire il Vaso. 3) Torna all'ABBEVERATOIO del recinto e premi E (MANO) per versare l'acqua.",
		"Il Vaso e' il punto luminoso vicino al pastore. La Fonte Sud e' la fonte nuragica in pietra a ovest della casa; l'abbeveratoio e' davanti al recinto delle pecore.",
		"Ordine esatto: 1) Prendi il Vaso. 2) Riempilo alla Fonte Sud (premi E). 3) Avvicinati all'abbeveratoio davanti al recinto e premi E (MANO). Se hai gia' il Vaso dall'inventario, salta il primo passo.",
		[
			_o("vaso", "collect_tool", "vaso", "Prendi il Vaso vicino al pastore"),
			_o("fonte", "action", "calari_fonte_sud", "Riempi il Vaso alla Fonte Sud (E / MANO)"),
			_o("abbeveratoio", "action", "calari_abbeveratoio", "Versa l'acqua nell'abbeveratoio del recinto (E / MANO)"),
			_o("pecora", "meet_animal", "pecora", "Facoltativo: avvicinati a una pecora del recinto", 1, true),
		], "badge_acqua_gregge"))
	out.append(_q("calari_pane_guardiano", "Il pane del guardiano", "calari", "media", MEDIA,
		"calari_pellegrina", "Pellegrina di Calari",
		"La pellegrina non riesce ad avvicinarsi alla Domus delle Fate perche' un cinghiale le blocca la strada. Prendi il Pane dal tavolino della capanna all'ingresso, supera il primo fiume con il doppio salto e lascialo al cinghiale: poi entra nella domus e osserva la stele.",
		"1) Prendi il PANE nella CapannaVisitabileIngresso (E / MANO). 2) Segui il sentiero: al primo fiume fai un DOPPIO SALTO (salto due volte in aria). 3) Alla Domus delle Fate avvicinati al cinghiale e premi E (MANO) per lasciare il pane. 4) Entra nella domus e osserva la STELE (E / MANO).",
		"Il Pane e' sul tavolino dentro la capanna all'ingresso del sentiero. Per superare il primo fiume premi SALTO due volte di seguito: il secondo salto si fa in aria. Se il cinghiale ti insegue, hai 5 secondi per allontanarti: con Torcia accesa o Bastone si allontana.",
		"Se il cinghiale ti attacca, prova con la Torcia accesa (F) o il Bastone: si allontana. Per nutrirlo devi avere il Pane nell'inventario e premere E (MANO) sul punto luminoso vicino a lui. La stele e' davanti alla Domus delle Fate.",
		[
			_o("pane", "action", "calari_nutri_cinghiale", "Lascia il Pane al cinghiale davanti alla Domus delle Fate (serve il Pane, E / MANO)"),
			_o("stele", "inspect", "calari_stele_domus2", "Osserva la stele della Domus delle Fate (E / MANO)"),
			_o("spirali", "inspect", "calari_spirali_domus1", "Facoltativo: osserva le spirali nella DomusCalari1 (E / MANO)", 1, true),
		], "badge_amico_cinghiale"))
	out.append(_q("calari_fuoco_losa", "Il fuoco del Nuraghe Trilobato", "calari", "media", MEDIA,
		"calari_capotribu", "Capotribu di Calari",
		"Il Capotribu vuole riaccendere il braciere della capanna con il fuoco del Nuraghe Trilobato. Prendi la Torcia, sali al Nuraghe Trilobato in vetta passando i 2 fiumi, raggiungi i 2 fuochi all'ingresso del Nuraghe Trilobato e torna ad accendere il braciere.",
		"1) Prendi la Torcia nella Capanna del Capotribu e accendila alla fucina (F). 2) Sentiero: primo fiume = DOPPIO SALTO; DomusCalari1 buia; cinghiali = Torcia accesa o Bastone; secondo fiume = raccogli la TAVOLA sulla riva e posala con R. 3) In vetta avvicinati ai 2 fuochi del Nuraghe Trilobato (checkpoint). 4) Torna alla capanna e accendi il braciere (E / MANO).",
		"Ricorda: primo fiume con DOPPIO SALTO, secondo fiume con la TAVOLA (R). La Torcia si accende al fuoco sempre acceso fuori dalla DomusCalari1 o ai fuochi del Nuraghe Trilobato. I cinghiali si allontanano con Torcia accesa o Bastone.",
		"Controlla i passaggi: Torcia accesa -> doppio salto al primo fiume -> Tavola posata sul secondo fiume (R) -> 2 fuochi all'ingresso del Nuraghe Trilobato -> ritorno alla Capanna del Capotribu -> braciere acceso con E (MANO). Se cadi nel fiume riparti dal bordo: non ti fa perdere progressi.",
		[
			_o("torcia", "collect_tool", "torcia", "Prendi la Torcia nella Capanna del Capotribu"),
			_o("tavola", "bridge", "tavola", "Posa la Tavola sul secondo fiume (R / AZIONE)"),
			_o("losa", "checkpoint", "calari_losa_fuochi", "Raggiungi i 2 fuochi all'ingresso del Nuraghe Trilobato in vetta"),
			_o("braciere", "light", "braciere_capanna_calari", "Accendi il braciere dentro la Capanna del Capotribu (E / MANO)"),
			_o("muflone", "meet_animal", "muflone", "Facoltativo: avvicinati a un muflone", 1, true),
		], "badge_fuoco_losa"))
	out.append(_q("calari_pozzo_santa_cristina", "Il segreto del Pozzo Sacro Cristina", "calari", "media", MEDIA,
		"calari_sacerdotessa", "Sacerdotessa del Pozzo",
		"La Sacerdotessa custodisce il Pozzo Sacro Cristina. Prendi il Vaso vicino a lei, scendi nel pozzo fino alla vasca, riempilo con l'acqua sacra e osserva la vasca.",
		"1) Prendi il VASO vicino alla Sacerdotessa (E / MANO). 2) Entra nel recinto del pozzo e scendi la scala di pietra fino alla camera circolare. 3) Avvicinati alla VASCA e premi E (MANO) per osservarla e riempire il Vaso.",
		"Il Pozzo Sacro Cristina e' a ovest del Giudicato. La Sacerdotessa e' fuori dal recinto. Entra dal varco frontale, scendi i gradini fino alla camera a tholos: la vasca d'acqua turchese e' sul fondo.",
		"Sei dentro il pozzo? Scendi tutti i gradini fino alla camera circolare. Avvicinati alla vasca turchese con il Vaso nell'inventario e premi E (MANO) sul punto luminoso.",
		[
			_o("vaso", "collect_tool", "vaso", "Prendi il Vaso vicino alla Sacerdotessa"),
			_o("vasca", "inspect", "calari_pozzo_vasca", "Osserva la vasca del Pozzo Sacro Cristina (E / MANO)"),
			_o("riempi", "action", "calari_riempi_vaso_pozzo", "Riempi il Vaso alla vasca del pozzo (serve il Vaso, E / MANO)"),
			_o("cervo", "meet_animal", "cervo", "Facoltativo: avvicinati a un cervo del Giudicato", 1, true),
		], "badge_custode_pozzo"))

	out.append(_q("gallura_festa_spiaggia", "La festa sulla spiaggia", "village", "media", MEDIA,
		"suonatore", "Suonatore sardo",
		"Il Suonatore prepara la festa del tramonto sulla spiaggia. Prendi la Torcia, scendi alla spiaggia, accendi il falo' spento, posa la ciotola di offerta e osserva i fenicotteri sulla riva.",
		"1) Prendi la TORCIA vicino al Suonatore e accendila a un fuoco acceso (F/AZIONE). 2) Segui il sentiero fino alla SPIAGGIA (a sud). 3) Accendi il FALO' spento con E/AZIONE. 4) Posa la CIOTOLA di offerta vicino al falo' (E/MANO). 5) Osserva i FENICOTTERI sulla riva (E/MANO).",
		"La spiaggia e' a sud del villaggio: segui il sentiero oltre il bosco. Sulla sabbia trovi il falo' spento, la ciotola di offerta e i fenicotteri sulla riva: avvicinati ai punti luminosi e premi E (MANO). Per accendere il falo' serve la Torcia ACCESA (F).",
		"Passo per passo: 1) Torcia accesa (se e' spenta, accendila a un fuoco acceso con F). 2) Falo' spento sulla spiaggia: premi E (MANO). 3) Ciotola vicino al falo': premi E. 4) Fenicotteri sulla riva: avvicinati e premi E. Se un punto non risponde, allontanati di un passo e riprova.",
		[
			_o("falo", "light", "falo_spiaggia_gallura", "Accendi il falo' spento sulla spiaggia con la Torcia accesa (E / MANO)"),
			_o("ciotola", "action", "ciotola_offerta_spiaggia", "Posa la ciotola di offerta vicino al falo' (E / MANO)"),
			_o("fenicotteri", "inspect", "gallura_fenicotteri", "Osserva i fenicotteri sulla riva (E / MANO)"),
			_o("tramonto", "inspect", "gallura_tramonto_spiaggia", "Facoltativo: osserva il tramonto sulla spiaggia", 1, true),
		], "badge_voce_spiaggia"))
	return out


static func get_quest(id: String) -> QuestData:
	for q_v in tutte():
		var q := q_v as QuestData
		if q != null and q.id == id:
			return q
	return null


static func ids() -> Array:
	var out: Array = []
	for q_v in tutte():
		var q := q_v as QuestData
		if q != null:
			out.append(q.id)
	return out


static func _q(id: String, titolo: String, area: String, difficolta: String, reward: int, giver_id: String, giver_name: String, descrizione: String, hint1: String, hint2: String, hint3: String, obiettivi: Array, badge_id: String) -> QuestData:
	var q := QuestData.new()
	q.id = id
	q.title = titolo
	q.area_id = area
	q.difficulty = difficolta
	q.description = descrizione
	q.giver_id = giver_id
	q.giver_name = giver_name
	q.main_quest = false
	q.sequential = false
	q.show_objectives_in_dialogue = true
	q.reward_xp = reward
	q.hint1 = hint1
	q.hint2 = hint2
	q.hint3 = hint3
	q.badge_id = badge_id
	var lista: Array = []
	for o_v in obiettivi:
		var o := o_v as QuestObjective
		if o != null:
			lista.append(o)
	q.objectives = lista
	return q


static func _o(id: String, type: String, target: String, desc: String, required: int = 1, optional: bool = false) -> QuestObjective:
	var o := QuestObjective.new()
	o.id = id
	o.type = type
	o.target_id = target
	o.description = desc
	o.required = required
	o.optional = optional
	return o
