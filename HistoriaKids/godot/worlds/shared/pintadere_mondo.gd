class_name PintadereMondo
extends RefCounted

## Posiziona le pintadere collezionabili (monete) nel mondo:
## - dentro i monumenti visitabili e le case (popola_interno);
## - in giro per il territorio delle 4 aree (popola_esterno).
## Ogni pintadera ha un ID stabile salvato in GameState: se e' gia' stata
## raccolta non viene ricreata al ricaricamento.

const PINTADERA_SCRIPT := preload("res://components/pintadera/pintadera.gd")


static func crea(parent: Node3D, pos: Vector3, id: String) -> Node3D:
	if parent == null or id == "" or GameState.modo_visita:
		return null
	if GameState.ha_pintadera(id):
		return null
	var p := PINTADERA_SCRIPT.new() as Node3D
	p.name = "Pintadera_%d" % absi(id.hash())
	p.set("pintadera_id", id)
	p.position = pos
	parent.add_child(p)
	return p


static func popola_interno(node: Node3D, punti: Array) -> void:
	if node == null or GameState.modo_visita:
		return
	var pref := str(node.get_path())
	for i in range(punti.size()):
		var p_v = punti[i]
		if not (p_v is Vector3):
			continue
		var id := "pint_%s_%s_%d" % [str(GameState.current_area), pref, i]
		crea(node, p_v as Vector3, id)


static func popola_esterno(world: Node3D, area: String, punti: Array) -> void:
	if world == null or GameState.modo_visita:
		return
	for i in range(punti.size()):
		var p_v = punti[i]
		if not (p_v is Vector3):
			continue
		crea(world, p_v as Vector3, "pint_%s_out_%d" % [area, i])


static func punti_anello(centro: Vector2, raggio: float, quanti: int, angolo_iniziale: float = 0.0, y: float = 0.05) -> Array:
	var out: Array = []
	for i in range(quanti):
		var ang := angolo_iniziale + TAU * float(i) / float(maxi(quanti, 1))
		out.append(Vector3(centro.x + cos(ang) * raggio, y, centro.y + sin(ang) * raggio))
	return out
