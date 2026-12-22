extends Node

## Verifica il caricamento con barra: dal menu principale avvia la scena del
## villaggio in background, controlla che l'overlay di caricamento sia visibile
## e che a fine caricamento la scena sia pronta e l'overlay nascosto.
## Il nodo di test viene staccato da current_scene per sopravvivere ai cambi scena.

var _fails: Array[String] = []


func _ready() -> void:
	# resta figlio della radice ma non piu' "current_scene": non viene liberato
	# quando il menu o il villaggio sostituiscono la scena corrente
	call_deferred("_avvia")


func _avvia() -> void:
	var tree := get_tree()
	tree.current_scene = null
	var err := tree.change_scene_to_file("res://ui/main_menu.tscn")
	if err != OK:
		print("TEST_CARICAMENTO_FAIL: menu non caricato")
		tree.quit(1)
		return
	await _attendi_scena("MainMenu", 180)
	await tree.process_frame
	var menu := tree.current_scene
	if menu == null or not menu.has_method("_avvia_caricamento_scena"):
		print("TEST_CARICAMENTO_FAIL: scena menu non trovata")
		tree.quit(1)
		return
	menu.call("_avvia_caricamento_scena", "res://worlds/village/village_demo.tscn")
	await tree.process_frame
	if not bool(Ui.call("is_caricamento_visibile")):
		_fails.append("overlay di caricamento non visibile dopo l'avvio")
	var bar := Ui.get("_loading_bar") as ProgressBar
	if bar == null:
		_fails.append("barra di caricamento mancante")
	var ok_scena := false
	for i in range(1800):
		await tree.process_frame
		var cs := tree.current_scene
		if cs != null and String(cs.name) != "MainMenu" and cs.get_node_or_null("CicloGiornoNotte") != null:
			ok_scena = true
			break
	if not ok_scena:
		_fails.append("la scena del villaggio non e' stata caricata dal menu")
	else:
		await tree.process_frame
		await tree.process_frame
		if bool(Ui.call("is_caricamento_visibile")):
			_fails.append("overlay di caricamento ancora visibile dopo il caricamento")
		if bar != null and bar.value < 99.0:
			_fails.append("barra di caricamento non arrivata a 100%% (%.0f)" % bar.value)
	if _fails.is_empty():
		print("TEST_CARICAMENTO_OK")
		tree.quit(0)
	else:
		for f in _fails:
			print("TEST_CARICAMENTO_FAIL: ", f)
		tree.quit(1)


func _attendi_scena(nome: String, max_frame: int) -> void:
	for i in range(max_frame):
		await get_tree().process_frame
		var cs := get_tree().current_scene
		if cs != null and String(cs.name) == nome:
			return
