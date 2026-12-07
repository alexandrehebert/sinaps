extends Node
## Raster checks at native scale using the actual First Bites scene and shaders.

const LEVEL := preload("res://game/sluice/play/sluice_first_bites.tscn")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const Frames := preload("res://tests/verification_frames.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND
const WEST := Rect2i(-25, 350, 104, 110)
const SOUTH := Rect2i(20, 510, 250, 76)

var _view: SubViewport
var _game: Game
var _ground: Image
var _ground_origin: Vector2i
var _atlas: Image
var _leaves: Node
var _materials: Array[ShaderMaterial]
var _sample_frame: Image
var _failed := false


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "First Bites foliage requires a renderer.")
		get_tree().quit(1)
		return

	_view = SubViewport.new()
	_view.size = Vector2i(1106, 876)
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_view)
	_game = LEVEL.instantiate() as Game
	_view.add_child(_game)
	_game.set_physics_process(false)
	# Keep the plant overlap and the route identical between test runs.
	_game.session._rng.seed = 1
	_game._restart()
	var floor_material := (_game.get_node("Floor") as TextureRect).material as ShaderMaterial
	var painting := floor_material.get_shader_parameter(&"ground_painting") as Texture2D
	_ground = painting.get_image()
	_ground_origin = Vector2i(floor_material.get_shader_parameter(&"ground_painting_origin"))
	_leaves = _game.get_node("Board/MapAmbience/Foliage/Leaves")
	_atlas = (_leaves.get_child(0) as Sprite2D).texture.get_image()
	var snake := _game.snake
	_materials = [snake._body_ink, snake._bandana_ink, snake._tongue_ink, snake._shadow_ink, snake._key_ink]

	_game._steer(Vector2i.UP)
	_game.step(STEP)
	_game._steer(Vector2i.LEFT)
	_game.step(STEP * 2.0)
	_check(_game.session.cells[0].x == 0, "The west route reaches the edge lane.")
	_game._steer(Vector2i.UP)
	await _check_pass(WEST, "West fern", true)

	_game._restart()
	_game._steer(Vector2i.RIGHT)
	await _check_pass(SOUTH, "South bank", false)

	if not _failed:
		print("PASS: First Bites draws Charlie behind foliage and keeps clear ground visible.")
	get_tree().quit(1 if _failed else 0)


func _check_pass(area: Rect2i, label: String, check_motion: bool) -> void:
	var covered := 0
	var clear := 0
	var animated := 0
	var mismatches := 0
	var first_mismatch: Image
	for sample in range(8):
		_game.step(STEP * 0.24)
		var result := await _sample_depth(area)
		covered += result.x
		clear += result.y
		animated += result.z
		mismatches += result.w
		if result.w > 0 and first_mismatch == null:
			first_mismatch = _sample_frame
	var enough_overlap := covered >= 8 and clear >= 80
	if not enough_overlap or (check_motion and animated == 0) or mismatches > 0:
		Frames.save(first_mismatch if first_mismatch != null else _sample_frame, label)
	_check(enough_overlap, "%s must overlap Charlie and leave his exposed outline visible (covered %d, clear %d)."
		% [label, covered, clear])
	if check_motion:
		_check(animated > 0, "%s must exercise a moving edge of the depth silhouette." % label)
	_check(mismatches == 0, "%s has %d pixels of incorrect foreground depth." % [label, mismatches])
	print("%s coverage, %d foreground, %d clear, %d changed by sway." % [label, covered, clear, animated])


func _sample_depth(area: Rect2i) -> Vector4i:
	var viewport_area := Rect2i(area.position + Vector2i(_game._board.position), area.size)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_sample_frame = _view.get_texture().get_image()
	var clipped := _sample_frame.get_region(viewport_area)
	for material in _materials:
		material.set_shader_parameter(&"foreground_cover_bounds", Vector4.ZERO)
	var unclipped := await _pixels(viewport_area)
	_game.snake.hide()
	_game.snake._shadow.hide()
	var scenery := await _pixels(viewport_area)
	_game.snake.show()
	_game.snake._shadow.show()
	var bounds := Vector4(_ground_origin.x, _ground_origin.y, _ground.get_width(), _ground.get_height())
	for material in _materials:
		material.set_shader_parameter(&"foreground_cover_bounds", bounds)

	var samples := Vector4i.ZERO
	for y in area.size.y:
		for x in area.size.x:
			var bare := scenery.get_pixel(x, y)
			var full := unclipped.get_pixel(x, y)
			if _distance(bare, full) < 0.12:
				continue
			var point := area.position + Vector2i(x, y)
			var at_rest := _ground.get_pixelv(point - _ground_origin).a > 0.5
			var behind := _leaf_depth(point, at_rest)
			samples.x += int(behind)
			samples.y += int(not behind)
			samples.z += int(behind != at_rest)
			var expected := bare if behind else full
			if _distance(clipped.get_pixel(x, y), expected) > 0.025:
				samples.w += 1
	return samples


func _leaf_depth(point: Vector2i, at_rest: bool) -> bool:
	for leaf: Sprite2D in _leaves.get_children():
		var sprite_origin := Vector2i(leaf.global_position - _game._board.global_position)
		var frame_size := Vector2i(leaf.get_rect().size)
		var local := point - sprite_origin
		if Rect2i(Vector2i.ZERO, frame_size).has_point(local):
			var depth := _atlas.get_pixelv(leaf.frame_coords * frame_size + local).a
			if depth > 0.0:
				return depth > 0.5
	return at_rest


func _pixels(area: Rect2i) -> Image:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return _view.get_texture().get_image().get_region(area)


func _distance(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))


func _check(expectation: bool, message: String) -> void:
	if not expectation:
		_failed = true
		push_error(message)
