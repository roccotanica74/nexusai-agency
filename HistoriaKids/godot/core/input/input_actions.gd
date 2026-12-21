class_name InputActions
extends RefCounted

## Registra le azioni della mappa di input (tastiera + gamepad).
## Chiamare ensure() e' idempotente: si puo' invocare da autoload, player e test.
## I tasti sono registrati con physical_keycode per funzionare anche su layout
## diversi da QWERTY (es. AZERTY).

const DEADZONE := 0.25

const AZIONI := {
	"move_forward": {"keys": [KEY_W, KEY_UP], "axes": [[JOY_AXIS_LEFT_Y, -1.0]]},
	"move_back": {"keys": [KEY_S, KEY_DOWN], "axes": [[JOY_AXIS_LEFT_Y, 1.0]]},
	"move_left": {"keys": [KEY_A, KEY_LEFT], "axes": [[JOY_AXIS_LEFT_X, -1.0]]},
	"move_right": {"keys": [KEY_D, KEY_RIGHT], "axes": [[JOY_AXIS_LEFT_X, 1.0]]},
	"sprint": {"keys": [KEY_SHIFT], "buttons": [JOY_BUTTON_RIGHT_SHOULDER]},
	"jump": {"keys": [KEY_SPACE], "buttons": [JOY_BUTTON_A]},
	"interact": {"keys": [KEY_E], "buttons": [JOY_BUTTON_X]},
	"crouch": {"keys": [KEY_CTRL, KEY_C], "buttons": [JOY_BUTTON_B]},
	"drop_item": {"keys": [KEY_G, KEY_Q], "buttons": [JOY_BUTTON_Y]},
	"toggle_torch": {"keys": [KEY_F], "buttons": [JOY_BUTTON_LEFT_SHOULDER]},
	"inventory": {"keys": [KEY_I, KEY_TAB], "buttons": [JOY_BUTTON_BACK]},
	"use_tool": {"keys": [KEY_R], "buttons": [JOY_BUTTON_DPAD_UP]},
}


static func ensure() -> void:
	for nome in AZIONI.keys():
		var azione: String = str(nome)
		if not InputMap.has_action(azione):
			InputMap.add_action(azione, DEADZONE)
		var dati: Dictionary = AZIONI[nome]
		for tasto in dati.get("keys", []):
			var ev := InputEventKey.new()
			ev.physical_keycode = int(tasto)
			ev.keycode = int(tasto)
			if not InputMap.action_has_event(azione, ev):
				InputMap.action_add_event(azione, ev)
		for bottone in dati.get("buttons", []):
			var jb := InputEventJoypadButton.new()
			jb.button_index = int(bottone)
			if not InputMap.action_has_event(azione, jb):
				InputMap.action_add_event(azione, jb)
		for asse in dati.get("axes", []):
			var jm := InputEventJoypadMotion.new()
			jm.axis = int(asse[0])
			jm.axis_value = float(asse[1])
			if not InputMap.action_has_event(azione, jm):
				InputMap.action_add_event(azione, jm)


static func action_names() -> Array:
	return AZIONI.keys()
