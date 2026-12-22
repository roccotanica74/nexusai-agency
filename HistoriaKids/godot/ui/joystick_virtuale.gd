class_name JoystickVirtuale
extends Control

## Joystick virtuale semitrasparente per smartphone/tablet.
## La base resta ferma in basso a sinistra; il pomello segue il dito e
## produce un vettore normalizzato in [-1, 1] (x = destra, y = basso).
## Supporta multi-touch: il dito del joystick e' tracciato per indice,
## cosi' un secondo dito a destra puo' ruotare la telecamera.

@export var base_radius := 94.0
@export var knob_radius := 38.0
@export var travel_radius := 56.0
@export var deadzone := 0.14

const COLOR_BASE := Color(0.05, 0.08, 0.12, 0.32)
const COLOR_BASE_BORDO := Color(1.0, 1.0, 1.0, 0.45)
const COLOR_ANELLO := Color(1.0, 1.0, 1.0, 0.16)
const COLOR_POMELLO := Color(1.0, 0.88, 0.52, 0.55)
const COLOR_POMELLO_ATTIVO := Color(1.0, 0.90, 0.55, 0.80)
const COLOR_POMELLO_BORDO := Color(1.0, 1.0, 1.0, 0.65)

var value := Vector2.ZERO

var _touch_index := -1
var _mouse_attivo := false
var _attivo := false
var _knob_offset := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_on_resized)
	queue_redraw()


func _on_resized() -> void:
	_knob_offset = value.normalized() * minf(value.length() * travel_radius, travel_radius)
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED or what == NOTIFICATION_EXIT_TREE:
		if not is_visible_in_tree():
			reset()


func _dentro(pos: Vector2) -> bool:
	if not is_visible_in_tree():
		return false
	return get_global_rect().has_point(pos)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			if _touch_index == -1 and _dentro(st.position):
				_touch_index = st.index
				_mouse_attivo = false
				_attivo = true
				_aggiorna_da_posizione(st.position)
				get_viewport().set_input_as_handled()
		elif st.index == _touch_index:
			reset()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _touch_index:
			_aggiorna_da_posizione(sd.position)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _touch_index == -1 and not _mouse_attivo and _dentro(event.position):
				_mouse_attivo = true
				_attivo = true
				_aggiorna_da_posizione(event.position)
				get_viewport().set_input_as_handled()
		elif _mouse_attivo:
			reset()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _mouse_attivo:
		_aggiorna_da_posizione(event.position)
		get_viewport().set_input_as_handled()


func _aggiorna_da_posizione(pos: Vector2) -> void:
	var centro := global_position + size * 0.5
	var delta := pos - centro
	var lunghezza := delta.length()
	if lunghezza < 0.001:
		_knob_offset = Vector2.ZERO
		value = Vector2.ZERO
		queue_redraw()
		return
	var direzione := delta / lunghezza
	var quantita := minf(lunghezza / maxf(travel_radius, 1.0), 1.0)
	_knob_offset = direzione * quantita * travel_radius
	var magnitudine := 0.0
	if quantita > deadzone:
		magnitudine = clampf((quantita - deadzone) / maxf(1.0 - deadzone, 0.001), 0.0, 1.0)
	value = direzione * magnitudine
	queue_redraw()


func reset() -> void:
	_touch_index = -1
	_mouse_attivo = false
	_attivo = false
	value = Vector2.ZERO
	_knob_offset = Vector2.ZERO
	queue_redraw()


func is_active() -> bool:
	return _attivo


func _draw() -> void:
	var centro := size * 0.5
	var raggio := minf(base_radius, minf(size.x, size.y) * 0.5 - 1.0)
	draw_circle(centro, raggio, COLOR_BASE)
	draw_arc(centro, raggio, 0.0, TAU, 64, COLOR_BASE_BORDO, 3.0, true)
	draw_arc(centro, raggio * 0.55, 0.0, TAU, 48, COLOR_ANELLO, 2.0, true)
	# piccoli indicatori direzionali
	for i in range(4):
		var ang := float(i) * PI * 0.5
		var d := Vector2(cos(ang), sin(ang))
		var punta := centro + d * (raggio * 0.78)
		var perp := Vector2(-d.y, d.x)
		draw_colored_polygon(PackedVector2Array([
			punta + d * 6.0,
			punta - d * 4.0 + perp * 5.0,
			punta - d * 4.0 - perp * 5.0,
		]), Color(1.0, 1.0, 1.0, 0.30))
	var pomello := centro + _knob_offset
	draw_circle(pomello, knob_radius, COLOR_POMELLO_ATTIVO if _attivo else COLOR_POMELLO)
	draw_arc(pomello, knob_radius, 0.0, TAU, 48, COLOR_POMELLO_BORDO, 2.5, true)
