extends Control
## The review player runs the existing level scenes in a disposable export.

const Game := preload("res://game/sluice/play/sluice_game.gd")
const MAPS := {
	&"first_bites": preload("res://game/sluice/play/sluice_first_bites.tscn"),
	&"portal_crossing": preload("res://game/sluice/play/sluice_portal_crossing.tscn"),
}
const ORIGINS := {&"first_bites": Vector2(-277, -260), &"portal_crossing": Vector2(-255, -260)}
const CAPTURES := {
	"native": "res://review/native.tscn",
	"viewport": "res://review/capture.tscn",
	"depth": "res://review/production/capture.tscn",
}

var _game: Game
var _menu: CenterContainer
var _frame: SubViewportContainer
var _navigation: CanvasLayer
var _baseline := false


func _ready() -> void:
	var mode := ""
	if OS.has_feature("web"):
		var url_mode: Variant = JavaScriptBridge.eval("new URLSearchParams(location.search).get('review')")
		if url_mode is String:
			mode = url_mode
	if CAPTURES.has(mode):
		get_tree().change_scene_to_file.call_deferred(CAPTURES[mode])
		return
	var background := ColorRect.new()
	background.color = Color("#28232f")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	_menu = CenterContainer.new()
	_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_menu)
	var choices := VBoxContainer.new()
	choices.add_theme_constant_override(&"separation", 12)
	_menu.add_child(choices)
	var heading := Label.new()
	heading.text = "Foxtrot · Forest v3"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override(&"font_size", 24)
	choices.add_child(heading)
	_button(choices, "First Bites", _play.bind(&"first_bites"))
	_button(choices, "Portal Crossing", _play.bind(&"portal_crossing"))
	var baseline := CheckButton.new()
	baseline.text = "Use current game artwork and camera"
	baseline.toggled.connect(func(enabled: bool) -> void: _baseline = enabled)
	choices.add_child(baseline)
	resized.connect(_layout_review_window)
	_layout_review_window()
	print("Forest v3 review menu ready.")


func _button(parent: Node, title: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size.y = 44
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _play(level: StringName) -> void:
	_menu.hide()
	_frame = SubViewportContainer.new()
	_frame.stretch = true
	add_child(_frame)
	_layout_review_window()
	var viewport := SubViewport.new()
	viewport.size = Vector2i(_frame.size)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_frame.add_child(viewport)
	_game = (MAPS[level] as PackedScene).instantiate() as Game
	if not _baseline:
		_game.set_meta(&"viewport_review", true)
	viewport.add_child(_game)
	_game._levels.hide()
	if not _baseline:
		var material := _game._floor_material
		material.set_shader_parameter(&"use_ground_painting", true)
		material.set_shader_parameter(&"ground_painting", load("res://review/%s_terrain.png" % level))
		material.set_shader_parameter(&"ground_painting_origin", ORIGINS[level])
		material.set_shader_parameter(&"ground_painting_edge_fade", 0.5)
		material.set_shader_parameter(&"painted_ground_overhang_shade", 0.0)
		_game._forest_scenery.hide()
		_game.get_node("Board/CourtExit/Door").hide()
		if _game._painted_exit != null:
			_game._painted_exit.hide()
	_navigation = CanvasLayer.new()
	add_child(_navigation)
	_button(_navigation, "Maps · F2", _back).position = Vector2(12, 96)
	_layout_review_window()
	print("Forest v3 opened: ", level, " · current artwork: ", _baseline)


func _layout_review_window() -> void:
	var window := get_window()
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	if is_instance_valid(_frame):
		_frame.size = size.min(Vector2(1320, 932))
		_frame.position = ((size - _frame.size) * 0.5).floor()


func _back() -> void:
	if is_instance_valid(_frame):
		_frame.hide()
		_frame.queue_free()
		_frame = null
		_game = null
		_navigation.queue_free()
	_menu.show()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_F2:
				_back()
			KEY_1:
				if _menu != null and _menu.visible:
					_play(&"first_bites")
			KEY_2:
				if _menu != null and _menu.visible:
					_play(&"portal_crossing")
