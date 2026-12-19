extends SceneTree

const Keyboard = preload("res://input/keyboard.gd")
var errors := 0

func check(ok: bool, context: String) -> void:
	if not ok:
		printerr("FAIL ",context)
		errors += 1

func stroke(physical: Key, logical: Key, pressed := true) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = physical
	event.keycode = logical
	event.pressed = pressed
	return event

func _initialize() -> void:
	var layout := Keyboard.new()
	check(layout.code(stroke(KEY_W,KEY_W)) == KEY_W and layout.label() == "WASD","QWERTY")
	check(layout.code(stroke(KEY_W,KEY_Z)) == KEY_W and layout.label() == "ZQSD","AZERTY fallback")
	check(layout.code(stroke(KEY_A,KEY_Q)) == KEY_A,"AZERTY left")
	check(layout.code(stroke(KEY_A,KEY_Q,false)) == KEY_A,"AZERTY key release")
	check(layout.code(stroke(KEY_Q,KEY_A)) == KEY_NONE,"avoid duplicate letter bindings")
	check(layout.code(stroke(KEY_NONE,KEY_Z)) == KEY_W,"logical-only AZERTY")
	check(layout.code(stroke(KEY_LEFT,KEY_LEFT)) == KEY_LEFT,"arrow keys")
	check(layout.code(stroke(KEY_R,KEY_R)) == KEY_R,"shortcuts")
	layout._apply_map("wars")
	check(layout.label() == "WARS" and layout.code(stroke(KEY_S,KEY_R)) == KEY_S,"Colemak physical down")
	layout._apply_map("zqsd")
	check(layout.label() == "ZQSD" and layout.code(stroke(KEY_NONE,KEY_Q)) == KEY_A,"reported AZERTY")
	layout._apply_map("")
	layout.code(stroke(KEY_A,KEY_A))
	check(layout.label() == "WASD","return to QWERTY without a map")
	print("Keyboard layouts — %d errors" % errors)
	quit(int(errors > 0))
