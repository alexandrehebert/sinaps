extends Control
## Isolated fixed-camera 3D character study; no gameplay or main-scene replacement.

const Motion := preload("res://presentation/motion/snake_motion_path.gd")
const Routes := preload("res://presentation/motion/snake_review_routes.gd")
const Rig := preload("res://presentation/charlie3d/charlie_rig_3d.gd")
const VIEW_SIZE := Vector2i(744, 640)
const ROUTE_NAMES := ["Clockwise", "Counterclockwise", "Tight S bends"]

var motion := Motion.new()
var rig := Rig.new()
var world := Node3D.new()
var viewport := SubViewport.new()
var camera := Camera3D.new()
var route_index := 0
var length_cells := 6
var feeding := true
var autoplay := true
var paused := false
var clean_capture := false
var elapsed_hold := 0.0
var status := Label.new()
var scrub := HSlider.new()
var foods: Array[MeshInstance3D] = []
var ui := VBoxContainer.new()
var screen := TextureRect.new()
var toggles: Dictionary = {}
var route_picker: OptionButton
var length_picker: OptionButton
var detail_view := SubViewport.new()
var detail_camera := Camera3D.new()


func _ready() -> void:
	_build_world()
	configure_motion()
	world.add_child(rig)
	rig.configure(motion)
	_build_ui()
	refresh()


func _build_world() -> void:
	viewport.size = VIEW_SIZE
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	add_child(viewport)
	viewport.add_child(world)
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_COLOR
	settings.background_color = Color("18252a")
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("b7c7a6")
	settings.ambient_light_energy = 0.65
	settings.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	environment.environment = settings
	world.add_child(environment)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-58, -28, 0)
	light.light_color = Color("ffe5b2")
	light.light_energy = 1.0
	light.shadow_enabled = true
	light.directional_shadow_max_distance = 40.0
	world.add_child(light)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.size = 15.5
	camera.position = Vector3(0, 16, 9.5)
	world.add_child(camera)
	camera.look_at(Vector3(0, 0, 0), Vector3.UP)
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("b7b0bc")
	floor_material.albedo_texture = load("res://art/exports/arena-review-v4/tiles/floor_0.png") as Texture2D
	floor_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	floor_material.uv1_scale = Vector3(14.0,12.0,1.0)
	floor_material.roughness = 1.0
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(14.0, 12.0)
	var floor_node := MeshInstance3D.new()
	floor_node.mesh = floor_mesh
	floor_node.material_override = floor_material
	floor_node.position.y = -0.02
	world.add_child(floor_node)
	var lines := ImmediateMesh.new()
	var line_material := StandardMaterial3D.new()
	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_material.albedo_color = Color("62616a")
	lines.surface_begin(Mesh.PRIMITIVE_LINES, line_material)
	for x in range(-7, 8):
		lines.surface_add_vertex(Vector3(x, 0.0, -6))
		lines.surface_add_vertex(Vector3(x, 0.0, 6))
	for z in range(-6, 7):
		lines.surface_add_vertex(Vector3(-7, 0.0, z))
		lines.surface_add_vertex(Vector3(7, 0.0, z))
	lines.surface_end()
	var grid := MeshInstance3D.new()
	grid.mesh = lines
	# The existing forest floor's painted joints provide the visible grid.
	grid.free()
	detail_view.size = Vector2i(256,256)
	detail_view.world_3d = viewport.find_world_3d()
	detail_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(detail_view)
	detail_view.add_child(detail_camera)
	detail_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	detail_camera.size = 4.5
	detail_camera.current = true


func route_cells(index: int) -> Array[Vector2i]:
	if index < 2:
		return Routes.cells(index)
	return [Vector2i(1,8),Vector2i(4,8),Vector2i(4,5),Vector2i(6,5),Vector2i(6,7),Vector2i(8,7),Vector2i(8,4),Vector2i(10,4),Vector2i(10,7),Vector2i(12,7)]


func configure_motion() -> void:
	motion.configure(route_cells(route_index), float(length_cells) * 48.0, 72.0)
	if feeding:
		var meals: Array[Dictionary] = []
		for fraction in [0.30, 0.62]:
			var rail := motion.initial_length + motion.maximum_travel * float(fraction)
			meals.append({"id": "berry-%d" % meals.size(), "rail_distance": rail, "contact_distance": rail - 42.0})
		motion.configure(route_cells(route_index), float(length_cells)*48.0, 72.0, meals)
	motion.set_paused(paused)
	for food in foods:
		food.queue_free()
	foods.clear()
	for item: Dictionary in motion.foods:
		var node := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.18
		sphere.height = 0.36
		node.mesh = sphere
		var material := StandardMaterial3D.new()
		material.albedo_color = Color("ce6472")
		material.roughness = 0.8
		node.material_override = material
		var point: Vector2 = item.position
		node.position = Vector3(point.x/48.0-7.0, 0.18, point.y/48.0-6.0)
		world.add_child(node)
		foods.append(node)


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back := ColorRect.new()
	back.color = Color("111c22")
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	ui.position = Vector2(30, 20)
	ui.add_theme_constant_override("separation", 8)
	add_child(ui)
	var title := Label.new()
	title.text = tr("CHARLIE / 3D MOTION PROTOTYPE")
	title.add_theme_font_size_override("font_size", 25)
	ui.add_child(title)
	var subtitle := Label.new()
	subtitle.text = tr("One continuous surface · fixed camera · 48 px per cell horizontally · appearance study v2")
	subtitle.modulate = Color("b5c7bd")
	ui.add_child(subtitle)
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 14)
	ui.add_child(controls)
	var picker := OptionButton.new()
	route_picker = picker
	for label in ROUTE_NAMES:
		picker.add_item(tr(label))
	picker.item_selected.connect(select_route)
	controls.add_child(picker)
	var lengths := OptionButton.new()
	length_picker = lengths
	for count in [1,2,3,6]:
		lengths.add_item(tr("%d cells") % count, count)
	lengths.select(3)
	lengths.item_selected.connect(func(index: int) -> void: set_length(lengths.get_item_id(index)))
	controls.add_child(lengths)
	for item in [["Bandana",true],["Plain surface",false],["Feeding",true],["Pause",false]]:
		var button := CheckButton.new()
		button.text = tr(str(item[0]))
		button.button_pressed = item[1]
		toggles[str(item[0])] = button
		match item[0]:
			"Bandana": button.toggled.connect(func(on: bool) -> void: rig.bandana_visible = on; refresh())
			"Plain surface": button.toggled.connect(func(on: bool) -> void: rig.plain_mode = on; refresh())
			"Feeding": button.toggled.connect(func(on: bool) -> void: feeding = on; restart())
			"Pause": button.toggled.connect(set_paused)
		controls.add_child(button)
	var replay := Button.new()
	replay.text = tr("Restart")
	replay.pressed.connect(restart)
	controls.add_child(replay)
	screen.texture = viewport.get_texture()
	screen.custom_minimum_size = Vector2(VIEW_SIZE)
	screen.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ui.add_child(screen)
	scrub.custom_minimum_size = Vector2(744,20)
	scrub.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	scrub.step = 0.01
	scrub.value_changed.connect(func(value: float) -> void: seek(value))
	ui.add_child(scrub)
	ui.add_child(status)
	var note := Label.new()
	note.text = tr("Space: pause   R: restart   1–3: routes   B: bandana   M: plain surface\nScripted movement and meals. Visual prototype; steering, collisions and device acceptance remain open.")
	note.modulate = Color("b5c7bd")
	ui.add_child(note)
	var detail_panel := VBoxContainer.new()
	detail_panel.position = Vector2(920,150)
	detail_panel.add_theme_constant_override("separation",12)
	add_child(detail_panel)
	var detail_title := Label.new()
	detail_title.text = tr("ANATOMY DETAIL")
	detail_title.add_theme_font_size_override("font_size",18)
	detail_panel.add_child(detail_title)
	var detail_image := TextureRect.new()
	detail_image.texture = detail_view.get_texture()
	detail_image.custom_minimum_size = Vector2(256,256)
	detail_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	detail_panel.add_child(detail_image)
	var detail_note := Label.new()
	detail_note.text = tr("Same model and pose\nFixed camera, enlarged view\n\nUse the timeline to inspect\nturns and feeding.\n\nToggle Bandana to inspect\nthe exposed neck.\n\nAppearance study v2")
	detail_note.modulate = Color("b5c7bd")
	detail_panel.add_child(detail_note)


func select_route(index: int) -> void:
	route_index = clampi(index,0,2)
	restart()


func set_length(count: int) -> void:
	length_cells = count
	restart()


func restart() -> void:
	configure_motion()
	elapsed_hold = 0.0
	refresh()


func set_paused(value: bool) -> void:
	paused = value
	motion.set_paused(value)


func seek(time: float) -> void:
	motion.seek(time)
	refresh()


func refresh() -> void:
	rig.feeding_enabled = feeding
	rig.refresh()
	var focus: Vector3 = rig.face_position + rig.face_basis.x * 0.1
	detail_camera.position = focus + Vector3(0,16,9.5)
	detail_camera.look_at(focus,Vector3.UP)
	for i in foods.size():
		foods[i].visible = motion.foods[i].visible
	if is_instance_valid(scrub):
		scrub.max_value = motion.duration
		scrub.set_value_no_signal(motion.elapsed)
	status.text = tr("%s · %.2f s · %.1f cells · %d meals") % [tr(ROUTE_NAMES[route_index]),motion.elapsed,motion.body_length/48.0,motion.ingestion_count]
	if not toggles.is_empty():
		toggles["Bandana"].set_pressed_no_signal(rig.bandana_visible)
		toggles["Plain surface"].set_pressed_no_signal(rig.plain_mode)
		toggles["Feeding"].set_pressed_no_signal(feeding)
		toggles["Pause"].set_pressed_no_signal(paused)
		route_picker.select(route_index)
		length_picker.select([1,2,3,6].find(length_cells))


func _process(delta: float) -> void:
	if not autoplay or paused or motion == null:
		return
	if motion.finished:
		elapsed_hold += delta
		if elapsed_hold > 1.0:
			restart()
		return
	motion.advance(delta)
	refresh()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_SPACE: set_paused(not paused)
		KEY_R: restart()
		KEY_1,KEY_2,KEY_3: select_route(event.keycode-KEY_1)
		KEY_B: rig.bandana_visible = not rig.bandana_visible; refresh()
		KEY_M: rig.plain_mode = not rig.plain_mode; refresh()
