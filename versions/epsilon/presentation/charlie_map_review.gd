extends "res://presentation/web_review.gd"
## Current map review; historical Web/Arena scenes remain reproducible.
const CurrentArena := preload("res://presentation/charlie_map_arena.tscn")
const MapArena := preload("res://presentation/charlie_map_arena.gd")
var route_picker := OptionButton.new()
var length_picker := OptionButton.new()
var speed_picker := OptionButton.new()
var debug_button := CheckButton.new()
var detail_button := CheckButton.new()
var organic_button := CheckButton.new()
var bandana_button := CheckButton.new()
var step_button := Button.new()
var scrub := HSlider.new()
var extras := GridContainer.new()
var content := HBoxContainer.new()
var detail_panel := VBoxContainer.new()
var detail_image := TextureRect.new()
var detail_atlas := AtlasTexture.new()
var detail_label := Label.new()
var _first_mode := true
var _map_controls_ready := false

func _ready() -> void:
	super._ready()
	extras.add_theme_constant_override("h_separation",8)
	extras.add_theme_constant_override("v_separation",4)
	layout.add_child(extras)
	layout.move_child(extras,2)
	for i in MapArena.route_count(): route_picker.add_item(MapArena.route_name(i))
	route_picker.item_selected.connect(func(i: int) -> void: review.select_route(i);_refresh_status())
	for n in [1,2,3,6,10]: length_picker.add_item("%d cells" % n)
	length_picker.select(2)
	length_picker.item_selected.connect(func(i: int) -> void: review.set_length([1,2,3,6,10][i]);_refresh_status())
	for rate in [0.25,0.5,1.0,2.0]: speed_picker.add_item("%s×" % str(rate))
	speed_picker.select(2)
	speed_picker.item_selected.connect(func(i: int) -> void: review.speed_multiplier=[0.25,0.5,1.0,2.0][i])
	debug_button.toggled.connect(func(enabled: bool) -> void: review.set_debug(enabled))
	detail_button.toggled.connect(func(_enabled: bool) -> void: _fit_layout())
	organic_button.button_pressed=true
	organic_button.toggled.connect(func(enabled: bool) -> void: review.rig.organic_enabled=enabled;review._refresh_motion())
	bandana_button.button_pressed=true
	bandana_button.toggled.connect(func(enabled: bool) -> void: review.set_bandana(enabled))
	step_button.pressed.connect(step_frame)
	for control: Control in [route_picker,length_picker,speed_picker,debug_button,organic_button,bandana_button,detail_button,step_button]:
		control.custom_minimum_size.y=36
		control.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		extras.add_child(control)
	scrub.step=1.0/240.0
	scrub.value_changed.connect(func(time: float) -> void: review.set_motion_paused(true);review.seek_motion(time);_refresh_status())
	layout.add_child(scrub)
	layout.move_child(scrub,3)
	layout.remove_child(board_image)
	layout.add_child(content)
	layout.move_child(content,4)
	content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",12)
	content.add_child(board_image)
	board_image.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_child(detail_panel)
	detail_panel.custom_minimum_size.x=384
	detail_panel.add_child(detail_label)
	detail_atlas.atlas=board_view.get_texture()
	detail_image.texture=detail_atlas
	detail_image.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	detail_image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	detail_image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail_image.custom_minimum_size=Vector2(384,256)
	detail_panel.add_child(detail_image)
	var note:=Label.new()
	note.text="D · guides    G · grid    O · shadows\nB · bandana    Space · pause    . · step    V · detail"
	detail_panel.add_child(note)
	_map_controls_ready=true
	_refresh_labels()
	_fit_layout()

func set_motion_mode(enabled: bool) -> void:
	if _first_mode:
		enabled=true
		_first_mode=false
	var old_route:=0
	var old_length:=3
	if review!=null:
		old_route=review.route_index
		old_length=review.length_cells
		board_view.remove_child(review)
		review.queue_free()
	motion_mode=enabled
	review=CurrentArena.instantiate()
	review.autoplay=enabled
	board_view.add_child(review)
	get_window().content_scale_size=Vector2i.ZERO
	review.position=-Vector2(ART_RECT.position)
	review.set_clean_capture()
	review.set_process_unhandled_key_input(false)
	issues=review.issues.duplicate()
	if issues.is_empty():
		review.select_route(old_route)
		review.set_length(old_length)
		review.set_motion_paused(not enabled)
		review.set_grid(grid_button.button_pressed)
		review.set_shadows(shadows_button.button_pressed)
		review.set_debug(debug_button.button_pressed)
		if _map_controls_ready:
			review.speed_multiplier=[0.25,0.5,1.0,2.0][speed_picker.selected]
			review.rig.organic_enabled=organic_button.button_pressed
			review.set_bandana(bandana_button.button_pressed)
	_refresh_labels()

func _fit_layout() -> void:
	super._fit_layout()
	extras.columns=8 if size.x>=1100 else (4 if size.x>=750 else (2 if size.x>=360 else 1))
	detail_panel.visible=detail_button.button_pressed and size.x>=1100
	detail_button.disabled=size.x<1100
	_apply_layout_bounds()

func _refresh_labels() -> void:
	super._refresh_labels()
	if mode_picker.item_count>1: mode_picker.set_item_text(1,"Charlie · 2D")
	debug_button.text="Guides · D"
	organic_button.text="Subtle motion"
	bandana_button.text="Bandana · B"
	detail_button.text="Detail · V"
	step_button.text="Step · ."
	detail_label.text="CHARLIE · 2× / same map render"
	_refresh_status()

func _refresh_status() -> void:
	super._refresh_status()
	if review==null or not issues.is_empty(): return
	if _map_controls_ready:
		scrub.max_value=review.motion.duration
		scrub.set_value_no_signal(review.motion.elapsed)
		scrub.editable=motion_mode
		step_button.disabled=not motion_mode
		route_picker.select(review.route_index)
		length_picker.select([1,2,3,6,10].find(review.length_cells))
	if motion_mode:
		status.text=review._status.text+" · Replay routes · food stays on the map"
	else: status.text=tr("Grid-aligned arena")
	var center: Vector2=review.rig.drawn_head_position+review.ORIGIN-Vector2(ART_RECT.position)
	detail_atlas.region=Rect2((center-Vector2(96,64)).floor(),Vector2(192,128))

func step_frame() -> void:
	if not motion_mode: return
	review.set_motion_paused(true)
	review.seek_motion(review.motion.elapsed+1.0/24.0)
	_refresh_status()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_B: bandana_button.button_pressed=not bandana_button.button_pressed;return
			KEY_D: debug_button.button_pressed=not debug_button.button_pressed;return
			KEY_V: detail_button.button_pressed=not detail_button.button_pressed;return
			KEY_PERIOD: step_frame();return
	super._unhandled_key_input(event)
