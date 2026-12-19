extends RefCounted
## Keep the same physical cluster on every keyboard. Only its labels change.

signal changed

const POSITIONS := [KEY_W, KEY_A, KEY_S, KEY_D]
var _letters := "WASD"
var _web_callback: JavaScriptObject
var _has_map := false

func label() -> String:
	return _letters

func refresh() -> void:
	if OS.has_feature("web"):
		var reader := JavaScriptBridge.get_interface("sinapsKeyboard")
		if reader:
			if not _web_callback:
				_web_callback = JavaScriptBridge.create_callback(_web_result)
			reader.read(_web_callback)
		return
	if DisplayServer.get_name() == "headless":
		return
	var letters := ""
	for position in POSITIONS:
		var key := DisplayServer.keyboard_get_label_from_physical(position)
		letters += OS.get_keycode_string(key)
	_apply_map(letters)

func _web_result(args: Array) -> void:
	_apply_map(args[0])

func _apply_map(letters: String) -> void:
	_has_map = letters.length() == POSITIONS.size()
	if _has_map:
		_set_letters(letters.to_upper())

func _set_letters(letters: String) -> void:
	if letters != _letters and letters.length() == POSITIONS.size():
		_letters = letters
		changed.emit()

# Without a layout API, learn from the physical position and the printed key
# on a steering press. Never infer keyboard layout from the UI language.
func _observe(event: InputEventKey, index: int) -> void:
	if _has_map or not event.pressed or event.echo or event.is_command_or_control_pressed() or event.alt_pressed:
		return
	var printed := event.key_label if event.key_label else event.keycode
	var letter := OS.get_keycode_string(printed).to_upper()
	if letter.length() != 1 or letter == _letters[index]:
		return
	if (index == 0 and letter == "Z") or (index == 1 and letter == "Q"):
		_set_letters("ZQSD")
	elif _letters == "ZQSD" and index < 2 and letter == "WASD"[index]:
		_set_letters("WASD")
	else:
		var updated := _letters
		updated[index] = letter
		_set_letters(updated)

func code(event: InputEventKey) -> int:
	var physical := event.physical_keycode
	var logical := event.keycode
	var index := POSITIONS.find(physical)
	if index >= 0:
		_observe(event, index)
		return physical
	if physical == KEY_NONE:
		# Synthetic input and some platforms only supply logical key codes.
		var letter := OS.get_keycode_string(logical).to_upper()
		index = _letters.find(letter) if letter.length() == 1 else -1
		if index >= 0:
			return POSITIONS[index]
	# A printed A on AZERTY sits on KeyQ, outside the movement cluster.
	if logical in POSITIONS:
		return KEY_NONE
	return logical
