extends RefCounted

## Helper per il caricamento reale e progressivo dei mondi.
## Quando l'overlay di caricamento di Ui e' visibile (avvio dal menu), i mondi
## costruiscono per fasi: ogni fase aggiorna barra e testo e lascia ridisegnare
## un frame, cosi' la barra non arriva al 100% prima del mondo finito.
## Quando la scena viene aperta direttamente (test, editor) non c'e' overlay
## e la costruzione resta sincrona, senza cambiare il comportamento dei test.


static func progressivo() -> bool:
	return Ui != null and Ui.has_method("is_caricamento_visibile") and bool(Ui.call("is_caricamento_visibile"))


static var _ultimo_ms := 0


static func passo(nodo: Node, frazione: float, testo: String) -> void:
	if Ui != null:
		if testo != "":
			Ui.imposta_testo_caricamento(testo)
		Ui.aggiorna_caricamento(frazione)
	if OS.has_environment("HK_PROFILE"):
		var adesso := Time.get_ticks_msec()
		if _ultimo_ms > 0:
			print("CARICAMENTO_TEMPO ", testo, " (", adesso - _ultimo_ms, " ms)")
		_ultimo_ms = adesso
	if nodo != null and nodo.is_inside_tree():
		await nodo.get_tree().process_frame
