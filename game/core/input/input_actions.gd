## Ações de controle do jogo (teclado/mouse + controle). Registradas em código para ficarem
## versionadas num só lugar; a tela de remapear controles entra na Fase 8.
class_name InputActions
extends RefCounted

const MOVE_FORWARD := &"move_forward"
const MOVE_BACK := &"move_back"
const MOVE_LEFT := &"move_left"
const MOVE_RIGHT := &"move_right"
const SPRINT := &"sprint"
const JUMP := &"jump"
const INTERACT := &"interact"
const PAUSE := &"pause"

const _KEYS: Dictionary = {
	MOVE_FORWARD: [KEY_W, KEY_UP],
	MOVE_BACK: [KEY_S, KEY_DOWN],
	MOVE_LEFT: [KEY_A, KEY_LEFT],
	MOVE_RIGHT: [KEY_D, KEY_RIGHT],
	SPRINT: [KEY_SHIFT],
	JUMP: [KEY_SPACE],
	INTERACT: [KEY_E],
	PAUSE: [KEY_ESCAPE],
}
const _PAD_BUTTONS: Dictionary = {
	SPRINT: JOY_BUTTON_LEFT_STICK,
	JUMP: JOY_BUTTON_A,
	INTERACT: JOY_BUTTON_X,
	PAUSE: JOY_BUTTON_START,
}
const _PAD_AXES: Dictionary = {
	MOVE_FORWARD: [JOY_AXIS_LEFT_Y, -1.0],
	MOVE_BACK: [JOY_AXIS_LEFT_Y, 1.0],
	MOVE_LEFT: [JOY_AXIS_LEFT_X, -1.0],
	MOVE_RIGHT: [JOY_AXIS_LEFT_X, 1.0],
}


static func ensure() -> void:
	for action: StringName in _KEYS.keys():
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action, 0.2)
		for k: int in _KEYS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)
		if _PAD_BUTTONS.has(action):
			var jb := InputEventJoypadButton.new()
			jb.button_index = _PAD_BUTTONS[action]
			InputMap.action_add_event(action, jb)
		if _PAD_AXES.has(action):
			var jm := InputEventJoypadMotion.new()
			jm.axis = _PAD_AXES[action][0]
			jm.axis_value = _PAD_AXES[action][1]
			InputMap.action_add_event(action, jm)


static func all() -> Array:
	return _KEYS.keys()
