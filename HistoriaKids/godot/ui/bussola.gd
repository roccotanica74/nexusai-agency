extends Control

## Piccola bussola HUD: mostra la direzione dell'obiettivo corrente della
## missione rispetto alla telecamera (in alto = davanti al giocatore) e la
## distanza in metri. La "N" indica il nord.

var _fase: float = 0.0
var _angolo_obiettivo: float = 0.0
var _angolo_nord: float = 0.0
var _distanza: float = -1.0
var _ha_obiettivo: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(76.0, 76.0)
	set_process(true)


func _process(delta: float) -> void:
	_fase += delta
	# Trova l'obiettivo corrente (missione attiva o prossimo incaricato).
	_ha_obiettivo = false
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl != null and is_instance_valid(pl):
		var mondo: Node = pl.get_parent()
		if mondo == null:
			mondo = get_tree().current_scene
		var ob := ObiettivoMissione.corrente()
		if not ob.is_empty() and mondo != null:
			var n := ObiettivoMissione.trova_nodo(mondo, str(ob.get("tipo", "")), str(ob.get("target", "")))
			if n != null and is_instance_valid(n):
				var d := n.global_position - pl.global_position
				d.y = 0.0
				var dist := d.length()
				if dist > 0.02:
					var dir_t := d / dist
					var fwd := Vector3(0.0, 0.0, -1.0)
					var cam := get_viewport().get_camera_3d()
					if cam != null:
						fwd = -cam.global_transform.basis.z
						fwd.y = 0.0
					if fwd.length() < 0.001 and "yaw" in pl:
						var yaw := float(pl.get("yaw"))
						fwd = Vector3(-sin(yaw), 0.0, -cos(yaw))
					if fwd.length() < 0.001:
						fwd = Vector3(0.0, 0.0, -1.0)
					fwd = fwd.normalized()
					var right := Vector3(-fwd.z, 0.0, fwd.x)
					_angolo_obiettivo = atan2(dir_t.dot(right), dir_t.dot(fwd))
					var nord := Vector3(0.0, 0.0, -1.0)
					_angolo_nord = atan2(nord.dot(right), nord.dot(fwd))
					_distanza = dist
					_ha_obiettivo = true
	queue_redraw()


func _draw() -> void:
	var centro := Vector2(size.x * 0.5, 32.0)
	var raggio := 27.0
	# Fondo scuro e bordo dorato.
	draw_circle(centro, raggio + 1.5, Color(0.03, 0.05, 0.08, 0.80))
	draw_arc(centro, raggio, 0.0, TAU, 40, Color(1.0, 0.86, 0.42, 0.90), 2.0, true)
	# Tacche degli 8 settori.
	for k in range(8):
		var a := TAU * float(k) / 8.0
		var dir := Vector2(sin(a), -cos(a))
		var r0 := raggio - (6.0 if k % 2 == 0 else 4.0)
		var r1 := raggio - 1.5
		draw_line(centro + dir * r0, centro + dir * r1, Color(0.95, 0.86, 0.55, 0.80 if k % 2 == 0 else 0.40), 1.5, true)
	# Nord (N) relativo alla direzione della telecamera.
	var dir_n := Vector2(sin(_angolo_nord), -cos(_angolo_nord))
	var pn := centro + dir_n * (raggio - 10.5)
	draw_string(ThemeDB.fallback_font, pn + Vector2(-4.0, 3.8), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.96, 0.88, 0.55, 0.95))
	if _ha_obiettivo:
		var pul := 0.5 + 0.5 * sin(_fase * 4.5)
		draw_circle(centro, raggio * 0.78, Color(1.0, 0.82, 0.25, 0.07 + 0.09 * pul))
		# Freccia dorata verso l'obiettivo (in alto = davanti).
		var dir := Vector2(sin(_angolo_obiettivo), -cos(_angolo_obiettivo))
		var perp := Vector2(-dir.y, dir.x)
		var punta := centro + dir * (raggio * 0.68)
		var base := centro - dir * (raggio * 0.28)
		var poly := PackedVector2Array([
			punta,
			base + perp * raggio * 0.34,
			centro - dir * raggio * 0.05,
			base - perp * raggio * 0.34,
		])
		draw_colored_polygon(poly, Color(1.0, 0.88, 0.30))
		draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[0]]), Color(0.20, 0.12, 0.02), 1.5, true)
		draw_circle(centro, 2.6, Color(1.0, 0.98, 0.86))
		# Distanza in piccolo sotto la bussola.
		var txt := "%d m" % int(round(_distanza))
		draw_string(ThemeDB.fallback_font, Vector2(0.0, 73.0), txt, HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, Color(0.98, 0.93, 0.72, 0.95))
	else:
		draw_circle(centro, 3.0, Color(0.70, 0.72, 0.74, 0.75))
		draw_string(ThemeDB.fallback_font, Vector2(0.0, 73.0), "--", HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, Color(0.75, 0.78, 0.80, 0.75))
