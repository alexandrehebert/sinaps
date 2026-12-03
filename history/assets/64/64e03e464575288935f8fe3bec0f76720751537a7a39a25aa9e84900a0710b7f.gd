extends Control
## Head-led grid workshop. The skull leads; body and bare neck follow its trail.

const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const NATIVE_SIZE := Vector2i(744,640)
const WORLD_OFFSET := Vector2(36,32)
const BASE_SPEED := 72.0

class Stage extends Node2D:
	var curve: Curve2D
	var motion: RefCounted
	var guides := true
	func _draw() -> void:
		draw_rect(Rect2(0,0,672,576),Color("28232e"))
		for x in range(15):
			draw_line(Vector2(x*48,0),Vector2(x*48,576),Color("3a3443"),1)
		for y in range(13):
			draw_line(Vector2(0,y*48),Vector2(672,y*48),Color("3a3443"),1)
		if guides and curve != null and curve.point_count>1:
			draw_polyline(curve.get_baked_points(),Color(0.76,0.77,0.57,0.35),1)
		if guides and motion != null:
			for turn: Dictionary in motion.turns:
				var entry: Vector2 = motion.sample_rail(float(turn["entry_distance"]))["position"]
				var exit: Vector2 = motion.sample_rail(float(turn["exit_distance"]))["position"]
				draw_circle(entry,3,Color("78c8a5"))
				draw_circle(exit,3,Color("d8af68"))
			for food: Dictionary in motion.foods:
				if food.get("visible",true):
					var point: Vector2 = food["position"]
					draw_rect(Rect2(point-Vector2(24,24),Vector2(48,48)),Color("b984cb"),false,1)
					draw_circle(point,5,Color("bf88d1"))

var motion := Path.new()
var rig := Rig.new()
var viewport := SubViewport.new()
var world := Node2D.new()
var stage := Stage.new()
var detail_atlas := AtlasTexture.new()
var status := Label.new()
var detail_status := Label.new()
var scrub := HSlider.new()
var route_picker := OptionButton.new()
var length_picker := OptionButton.new()
var mode_picker := OptionButton.new()
var play_button: Button
var route_index := 0
var length_cells := 3
var paused := false
var mode := 0
var sweep_angle := 0.0
var speed_multiplier := 1.0
var repeat := false
var issues := PackedStringArray()
var _controls_ready := false


func _ready() -> void:
	get_window().content_scale_size = Vector2i(1360,920)
	_build_viewport()
	_configure_motion()
	rig.configure(motion)
	rig.show_guides = true
	_build_ui()
	_controls_ready = true
	refresh()


func _build_viewport() -> void:
	viewport.name = "PerspectiveNativeViewport"
	viewport.size = NATIVE_SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(viewport)
	var background := ColorRect.new()
	background.size = Vector2(NATIVE_SIZE)
	background.color = Color("17141d")
	viewport.add_child(background)
	world.position = WORLD_OFFSET
	viewport.add_child(world)
	world.add_child(stage)
	world.add_child(rig)


func _label(value: String, pixels: int=16, color: Color=Color("eee6db")) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size",pixels)
	label.modulate = color
	return label


func _button(value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.pressed.connect(callback)
	return button


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = Color("17141d")
	add_child(background)
	var ui := VBoxContainer.new()
	ui.position = Vector2(24,16)
	ui.add_theme_constant_override("separation",8)
	add_child(ui)
	ui.add_child(_label("CHARLIE / HEAD LEADS · FLEXIBLE BODY",25))
	ui.add_child(_label("Original artwork · subtly raised head · flexible neck · long tapered tail",16,Color("b9c4ab")))
	var choice := HBoxContainer.new()
	choice.add_theme_constant_override("separation",10)
	ui.add_child(choice)
	for title in ["Routes","All headings"]:
		mode_picker.add_item(title)
	mode_picker.item_selected.connect(_select_mode)
	choice.add_child(mode_picker)
	for index in Routes.count():
		route_picker.add_item(Routes.name_at(index))
	route_picker.item_selected.connect(select_route)
	choice.add_child(route_picker)
	for length in Routes.LENGTHS:
		length_picker.add_item("1 cell · stress" if length==1 else ("2 cells · compact" if length==2 else ("3 cells · suggested" if length==3 else "%d cells" % length)))
	length_picker.select(Routes.LENGTHS.find(length_cells))
	length_picker.item_selected.connect(func(index: int) -> void: set_length(Routes.LENGTHS[index]))
	choice.add_child(length_picker)
	var speed := OptionButton.new()
	for rate in [0.25,0.5,1.0,2.0]:
		speed.add_item("%s× speed" % str(rate))
	speed.select(2)
	speed.item_selected.connect(func(index: int) -> void: speed_multiplier=[0.25,0.5,1.0,2.0][index])
	choice.add_child(speed)
	var height := OptionButton.new()
	for label in ["Head on floor","Head raised · 6 px","Head raised · 12 px","Head raised · 18 px","Head raised · 24 px","Head raised · 40 px"]: height.add_item(label)
	height.select(5)
	height.item_selected.connect(func(index: int) -> void: rig.head_lift_px=[0.0,6.0,12.0,18.0,24.0,40.0][index];refresh())
	choice.add_child(height)
	var tail := CheckButton.new()
	tail.text = "Long tail"
	tail.button_pressed = true
	tail.toggled.connect(func(value: bool) -> void: rig.long_tail=value;refresh())
	choice.add_child(tail)
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation",10)
	ui.add_child(controls)
	play_button = _button("Pause",toggle_playback)
	controls.add_child(play_button)
	controls.add_child(_button("Restart",restart))
	controls.add_child(_button("Previous frame",func() -> void: step(-1)))
	controls.add_child(_button("Next frame",func() -> void: step(1)))
	var repeat_button := CheckButton.new()
	repeat_button.text = "Repeat fixture"
	repeat_button.toggled.connect(func(value: bool) -> void: repeat=value)
	controls.add_child(repeat_button)
	var plain := CheckButton.new()
	plain.text = "Plain movement"
	plain.toggled.connect(func(value: bool) -> void: rig.plain_mode=value;refresh())
	controls.add_child(plain)
	var material_match := CheckButton.new()
	material_match.text = "Gentle tint"
	material_match.button_pressed = false
	material_match.toggled.connect(func(value: bool) -> void: rig.match_body=value;refresh())
	controls.add_child(material_match)
	var organic := CheckButton.new()
	organic.text = "Subtle motion"
	organic.button_pressed = true
	organic.toggled.connect(func(value: bool) -> void: rig.organic_enabled=value;refresh())
	controls.add_child(organic)
	var guides := CheckButton.new()
	guides.text = "Movement guides"
	guides.button_pressed = true
	guides.toggled.connect(func(value: bool) -> void: stage.guides=value;rig.show_guides=value;stage.queue_redraw();refresh())
	controls.add_child(guides)
	scrub.custom_minimum_size = Vector2(1280,20)
	scrub.step = 0.001
	scrub.value_changed.connect(func(value: float) -> void:
		if mode == 0:
			set_paused(true)
			seek(value)
		else:
			static_pose(deg_to_rad(value))
	)
	ui.add_child(scrub)
	ui.add_child(status)
	var views := HBoxContainer.new()
	views.add_theme_constant_override("separation",24)
	ui.add_child(views)
	var native_column := VBoxContainer.new()
	native_column.add_child(_label("Native board / 1×",14))
	views.add_child(native_column)
	var native := TextureRect.new()
	native.texture = viewport.get_texture()
	native.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	native.custom_minimum_size = Vector2(NATIVE_SIZE)
	native.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	native.stretch_mode = TextureRect.STRETCH_SCALE
	native_column.add_child(native)
	var detail_column := VBoxContainer.new()
	detail_column.add_child(_label("Skull / flexible neck / turn · 2×",14))
	views.add_child(detail_column)
	detail_atlas.atlas = viewport.get_texture()
	var detail := TextureRect.new()
	detail.texture = detail_atlas
	detail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	detail.custom_minimum_size = Vector2(512,512)
	detail.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	detail.stretch_mode = TextureRect.STRETCH_SCALE
	detail_column.add_child(detail)
	detail_column.add_child(detail_status)
	detail_column.add_child(_label("Cyan: ground path / cell · pink: raised skull.\nAmber: painted nose / ground heading.\nGreen / gold: turn entry / exit.\n3 cells suggested · 2 cells supported.",15,Color("b9c4ab")))
	ui.add_child(_label("Movement review: turn completes at the cell exit; body follows earlier head positions. Space: pause · arrows: step · Home: restart.",13,Color("b5a8bd")))


func _configure_motion() -> void:
	motion.configure(Routes.cells(route_index),float(length_cells)*48.0,BASE_SPEED,Routes.meals(route_index,float(length_cells)*48.0))
	motion.set_paused(paused)
	stage.curve = motion.curve
	stage.motion = motion
	stage.queue_redraw()
	issues = motion.issues.duplicate()


func select_route(index: int) -> void:
	route_index = clampi(index,0,Routes.count()-1)
	mode = 0
	rig.clear_pose_override()
	_configure_motion()
	if _controls_ready:
		route_picker.select(route_index)
		mode_picker.select(0)
	set_paused(false)
	refresh()


func set_length(cells: int) -> void:
	length_cells = clampi(cells,1,10)
	_configure_motion()
	if _controls_ready:
		var index := Routes.LENGTHS.find(length_cells)
		if index >= 0:
			length_picker.select(index)
	if mode == 1:
		rig.set_pose_override(sweep_angle,float(length_cells)*48.0,Vector2(336,288))
	refresh()


func seek(time_seconds: float) -> void:
	mode = 0
	rig.clear_pose_override()
	motion.seek(time_seconds)
	refresh()


func static_pose(angle_radians: float) -> void:
	mode = 1
	sweep_angle = fposmod(angle_radians,TAU)
	paused = true
	motion.set_paused(true)
	rig.set_pose_override(sweep_angle,float(length_cells)*48.0,Vector2(336,288))
	if _controls_ready:
		mode_picker.select(1)
	refresh()


func set_route_mode() -> void:
	mode = 0
	rig.clear_pose_override()
	if _controls_ready:
		mode_picker.select(0)
	refresh()


func _select_mode(index: int) -> void:
	if index == 0:
		set_route_mode()
	else:
		static_pose(rig.heading.angle())
	set_paused(false)


func set_paused(value: bool) -> void:
	paused = value
	motion.set_paused(value)
	refresh()


func toggle_playback() -> void:
	if paused and mode == 0 and motion.finished:
		restart()
	else:
		set_paused(not paused)


func restart() -> void:
	if mode == 0:
		motion.reset()
	else:
		sweep_angle = 0.0
		rig.set_pose_override(sweep_angle,float(length_cells)*48.0,Vector2(336,288))
	set_paused(false)
	refresh()


func step(direction: int) -> void:
	set_paused(true)
	if mode == 0:
		seek(motion.elapsed+float(direction)/24.0)
	else:
		static_pose(sweep_angle+float(direction)*TAU/64.0)


func _process(delta: float) -> void:
	if paused or delta<=0.0:
		return
	if mode == 0:
		motion.advance(delta*speed_multiplier)
		if motion.finished:
			if repeat:
				motion.reset()
			else:
				paused = true
	else:
		sweep_angle = fposmod(sweep_angle+delta*deg_to_rad(45.0)*speed_multiplier,TAU)
		rig.set_pose_override(sweep_angle,float(length_cells)*48.0,Vector2(336,288))
	refresh()


func head_screen_position() -> Vector2:
	return rig.drawn_head_position + WORLD_OFFSET


func refresh() -> void:
	rig.refresh()
	stage.queue_redraw()
	if not _controls_ready:
		return
	var heading_degrees := fposmod(rad_to_deg(rig.heading.angle()),360.0)
	if mode == 0:
		scrub.max_value = maxf(motion.duration,0.001)
		scrub.set_value_no_signal(motion.elapsed)
		status.text = "%s · %d cells · %.2f / %.2f s · heading %.1f°" % [Routes.name_at(route_index),length_cells,motion.elapsed,motion.duration,heading_degrees]
	else:
		scrub.max_value = 360.0
		scrub.set_value_no_signal(rad_to_deg(sweep_angle))
		status.text = "Direction sweep · %d cells · %.1f° · 0° East / 90° South / 180° West / 270° North" % [length_cells,heading_degrees]
	play_button.text = "Replay" if paused and mode==0 and motion.finished else ("Play" if paused else "Pause")
	var lift_label := "%.0f px" % rig.effective_head_lift_px
	if absf(rig.effective_head_lift_px-rig.head_lift_px)>0.01: lift_label+=" (%.0f requested)" % rig.head_lift_px
	detail_status.text = "View: %s · lift: %s\nLength: %.0f px · tail taper: %.0f px" % [rig.view_key,lift_label,rig.body_length,float(rig.geometry_report()["tail_taper_px"])]
	var crop_origin := head_screen_position()-Vector2(128,128)
	crop_origin.x = clampf(crop_origin.x,0,float(NATIVE_SIZE.x-256))
	crop_origin.y = clampf(crop_origin.y,0,float(NATIVE_SIZE.y-256))
	detail_atlas.region = Rect2(crop_origin.round(),Vector2(256,256))
	var all_issues := issues.duplicate()
	all_issues.append_array(rig.issues)
	if not all_issues.is_empty():
		status.text = " / ".join(all_issues)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_SPACE: toggle_playback()
		KEY_LEFT: step(-1)
		KEY_RIGHT: step(1)
		KEY_HOME: restart()
