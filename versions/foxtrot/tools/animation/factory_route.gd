extends "res://archive/turn_studies/natural_sluice_turn.gd"
## Native review adapter for manifests with a general rounded grid rail.

const FactoryHead := preload("res://tools/animation/factory_route_head.gd")

var factory_heads: Array = []
var _factory_viewport := Vector2i.ZERO
var _factory_panel_size := Vector2i.ZERO
var _factory_panel_origin := Vector2.ZERO
var _active_corner := 0


func prepare_factory_route(plan: Dictionary, manifest: Dictionary, output: String) -> bool:
	var route_body = $Panel/Body
	var first_head = $Panel/Head
	if not is_equal_approx(plan.body_length, route_body.BODY_LENGTH):
		printerr("The native Sluice body expects %s pixels." % route_body.BODY_LENGTH)
		return false
	if Vector2i(_vector(manifest.canvas)) != first_head.CEL_SIZE:
		printerr("The native head atlas expects %s pixels per cel." % first_head.CEL_SIZE)
		return false
	var turns: Array = manifest.turns
	var registration = JSON.parse_string(FileAccess.get_file_as_string(output.path_join("registration.json")))
	if not registration is Array or registration.size() != plan.poses.size() or turns.size() != plan.turns.size():
		printerr("Route, registered sprites, and manifest must contain the same sequence.")
		return false
	for index in range(turns.size()):
		var turn: Dictionary = turns[index]
		var planned: Dictionary = plan.turns[index]
		if turn.id != planned.turn:
			printerr("Expected corner %d to be %s." % [index + 1, planned.turn])
			return false
		var atlas_path := output.path_join("registered/corner-%02d.png" % (index + 1))
		var atlas := Image.load_from_file(atlas_path)
		if atlas == null or atlas.get_size() != first_head.CEL_SIZE * Vector2i(12, 1):
			printerr("Missing twelve-key atlas at ", atlas_path)
			return false
		var sprite: FactoryHead = first_head if index == 0 else FactoryHead.new()
		if index != 0:
			$Panel.add_child(sprite)
		sprite.socket = Vector2i(_vector(turn.socket))
		sprite.entry_yaw = deg_to_rad(planned.entry_degrees)
		sprite.sense = planned.sense
		sprite.turn_sheet = ImageTexture.create_from_image(atlas)
		sprite.fine_yaw = false
		sprite.yaw_steps_override = int(turn.get("yaw_steps", 15))
		sprite.hold_authored_cels = turn.get("playback", "morphed") == "held"
		sprite.omit_held_poses = PackedInt32Array(turn.get("omit_poses", []))
		sprite.preserve_morph_detail = true
		for row in registration.slice(index * 12, (index + 1) * 12):
			var points := PackedVector2Array()
			for point in row.warp_points:
				points.append(_vector(point))
			sprite.registered_pins.append(points)
		factory_heads.append(sprite)
	playback_seconds = plan.seconds
	_factory_viewport = Vector2i(_vector(plan.viewport))
	_factory_panel_size = Vector2i(_vector(plan.panel_size))
	_factory_panel_origin = _vector(plan.panel_origin)
	$Panel.position = _factory_panel_origin
	$Guides.position = _factory_panel_origin
	$Caption.text = " → ".join(_route_labels(plan.turns)) + " · Animation review"
	$Controls.position.y = _factory_panel_origin.y + _factory_panel_size.y + 6
	route_body.configure_route(plan)
	return true


func _ready() -> void:
	if factory_heads.is_empty():
		set_process(false)
		$Caption.text = "Supply a turn manifest through the animation factory"
		return
	for index in range(1, factory_heads.size()):
		factory_heads[index].configure(CELLS, FLOOR)
	super._ready()
	var window := get_window()
	window.content_scale_size = _factory_viewport
	window.size = _factory_viewport


func _travel_progress(phase: float) -> float:
	return phase


func _head_direction(progress: float, travel_direction: Vector2) -> Vector2:
	_active_corner = body.corner_at(body._travel_distance(progress))
	return super._head_direction(progress, travel_direction)


func _show_pose() -> void:
	var progress := _travel_progress(_elapsed / playback_seconds)
	var pose: Dictionary = body.set_travel(progress)
	_ground = pose.ground
	_yaw = _head_direction(progress, pose.forward).angle()
	_put_head_pose()
	# The source shadow sheet has east, south, and west keys. Its north
	# preview uses the matching south shadow until north art is authored.
	_shadow.put_pose(pose.shadow, _ground, absf(_yaw), true)


func _put_head_pose() -> void:
	for index in range(factory_heads.size()):
		factory_heads[index].visible = index == _active_corner
	factory_heads[_active_corner].put_pose(_ground, _yaw)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(_factory_viewport)), Color("322322"))
	if _board != null:
		var size := Vector2(_factory_panel_size)
		draw_texture_rect_region(_board, Rect2(_factory_panel_origin, size), Rect2(Vector2.ZERO, size))


func _route_labels(turns: Array) -> PackedStringArray:
	var headings := PackedStringArray(["East", "South", "West", "North"])
	var labels := PackedStringArray()
	for turn in turns:
		labels.append(headings[posmod(roundi(turn.entry_degrees / 90.0), 4)])
	var last: Dictionary = turns[-1]
	labels.append(headings[posmod(roundi((last.entry_degrees + last.sweep_degrees) / 90.0), 4)])
	return labels


func _vector(point: Array) -> Vector2:
	return Vector2(point[0], point[1])
