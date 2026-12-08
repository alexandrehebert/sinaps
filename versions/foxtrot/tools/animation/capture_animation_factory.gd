extends SceneTree
## Sample the default game view at exact key times and at fixed 60 Hz.

const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const FPS := 60
const POSES := 12
const GAZE_EPSILON := 0.000001

var _stage
var _output: String
var _config: Dictionary
var _heads: Array
var _failure := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 3 or args[0] not in ["plan", "capture"]:
		printerr("Expected plan or capture, a manifest path and an output directory.")
		quit(1)
		return
	var manifest = JSON.parse_string(FileAccess.get_file_as_string(args[1]))
	if not manifest is Dictionary or not manifest.get("native") is Dictionary:
		printerr("The manifest must specify a native scene or generated route.")
		quit(1)
		return
	_config = manifest.native
	_output = args[2]
	var generated: bool = _config.get("generated_route", false)
	var scene_path: String = _config.get("scene", SceneFlow.DEBUG)
	if generated:
		scene_path = "res://tools/animation/factory_route.tscn"
	var scene := load(scene_path) as PackedScene
	if scene == null:
		printerr("Could not load the Foxtrot scene ", scene_path)
		quit(1)
		return
	var plan: Dictionary
	if generated or args[0] == "capture":
		var saved_plan = JSON.parse_string(FileAccess.get_file_as_string(_output.path_join("plan.json")))
		if not saved_plan is Dictionary or not saved_plan.get("poses") is Array:
			printerr("Run the plan stage before native capture.")
			quit(1)
			return
		plan = saved_plan
	_stage = scene.instantiate()
	if generated and not _stage.prepare_factory_route(plan, manifest, _output):
		_stage.free()
		quit(1)
		return
	root.add_child(_stage)
	_stage.set_process(false)
	_stage.set_process_unhandled_key_input(false)
	if generated:
		_heads = _stage.factory_heads
	else:
		for turn in _config.turns:
			var head := _stage.get_node_or_null(turn.head) as Sprite2D
			if head == null:
				printerr("Could not find the head for ", turn.id, " at ", turn.head)
				quit(1)
				return
			_heads.append(head)

	if args[0] == "plan":
		_write_json("plan.json", _plan())
		quit(int(_failure))
		return
	if DisplayServer.get_name() == "headless":
		printerr("Native capture requires a graphical Godot run.")
		quit(1)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await _capture(plan)
	quit(int(_failure))


func _plan() -> Dictionary:
	var result := {
		"scene": _stage.scene_file_path,
		"viewport": _config.viewport,
		"panel_origin": _xy(_stage.PANEL_ORIGIN),
		"panel_size": _xy(_stage.PANEL),
		"grid_origin": _config.grid_origin,
		"tile_pitch": _config.tile_pitch,
		"body_length": _stage.body.BODY_LENGTH,
		"seconds": _stage.playback_seconds,
		"rail_path": _path(_stage.body.guide_path()),
		"poses": [],
	}
	var last_time := 0.0
	for corner in range(_config.turns.size()):
		var turn: Dictionary = _config.turns[corner]
		var start := deg_to_rad(turn.entry_degrees as float)
		var sweep := deg_to_rad(turn.sweep_degrees as float)
		for key in range(POSES):
			var gaze := start + sweep * key / float(POSES - 1)
			var time := _key_time(gaze, signf(sweep), last_time)
			_set_time(time)
			var progress: float = _stage._travel_progress(time / _stage.playback_seconds)
			var body: Dictionary = _stage.body.set_travel(progress)
			var cells := []
			var grid := turn_grid_origin()
			var pitch := float(_config.tile_pitch)
			for point: Vector2 in body.centerline:
				var cell := _xy(grid + ((point - grid) / pitch).round() * pitch)
				if cells.is_empty() or cells[-1] != cell:
					cells.append(cell)
			cells = cells.slice(maxi(0, cells.size() - 5))
			var row := _state()
			row.merge({
				"turn": turn.id, "corner": corner + 1, "pose": key + 1,
				"gaze_degrees": rad_to_deg(gaze),
				"travel_degrees": rad_to_deg(body.forward.angle()),
				"body_path": _path(body.centerline), "cells": cells,
				"station": body.travel, "seconds": time,
			})
			result.poses.append(row)
			last_time = time
	return result


func turn_grid_origin() -> Vector2:
	return Vector2(_config.grid_origin[0], _config.grid_origin[1])


func _key_time(gaze: float, sense: float, lower: float) -> float:
	_set_time(lower)
	if absf(angle_difference(_stage._yaw, gaze)) < GAZE_EPSILON:
		return lower
	var upper: float = _stage.playback_seconds
	# The first signed crossing after the previous key remains valid when
	# the next corner turns in the opposite sense.
	var previous := lower
	for sample in range(1, 601):
		var time := lerpf(lower, _stage.playback_seconds, sample / 600.0)
		_set_time(time)
		if angle_difference(gaze, _stage._yaw) * sense >= -GAZE_EPSILON:
			upper = time
			break
		previous = time
	for sample in range(24):
		var midpoint := (previous + upper) * 0.5
		_set_time(midpoint)
		if angle_difference(gaze, _stage._yaw) * sense < -GAZE_EPSILON:
			previous = midpoint
		else:
			upper = midpoint
	return upper


func _capture(plan: Dictionary) -> void:
	var report := {"scene": _stage.scene_file_path, "fps": FPS, "poses": [], "frames": [], "heads": []}
	var start: Array = []
	var end: Array = []
	for index in range(_heads.size()):
		var head = _heads[index]
		var atlas: Image = head.texture.get_image()
		_save(atlas, "runtime/corner-%02d-atlas.png" % [index + 1])
		start.append(_runtime_frame(head, 0))
		end.append(_runtime_frame(head, head._frame_count - 1))
		report.heads.append({
			"corner": index + 1, "authored": head._turn_sheet_pins().size(),
			"generated": head._frame_count - head._turn_sheet_pins().size(),
			"frames": head._frame_count, "columns": head.COLUMNS,
			"socket": _xy(head._cel_socket()), "steps": head._yaw_steps(),
			"playback": "held" if head.hold_authored_cels else "morphed",
			"omitted_poses": Array(head.omit_held_poses) if head.hold_authored_cels else [],
			"folded": [] if head.hold_authored_cels else _folds(head),
		})
	for index in range(1, _heads.size()):
		_save(end[index - 1], "runtime/handoff-%02d-out.png" % index)
		_save(start[index], "runtime/handoff-%02d-in.png" % index)

	_stage.guides.hide()
	for key in plan.poses:
		_set_time(key.seconds)
		var row := _state()
		row.merge({"corner": key.corner, "turn": key.turn, "pose": key.pose, "seconds": key.seconds})
		report.poses.append(row)
		var prefix := "native/corner-%02d-pose-%02d" % [int(key.corner), int(key.pose)]
		_save(await _screen(), prefix + ".png")
		for head in _heads:
			head.hide()
		_save(await _screen(), prefix + "-body.png")

	var last := roundi(_stage.playback_seconds * FPS)
	for guided in [false, true]:
		_stage.guides.visible = guided
		for frame in range(last + 1):
			var seconds := float(frame) / FPS
			_set_time(seconds)
			if not guided:
				var row := _state()
				row.merge({"frame": frame, "seconds": seconds})
				report.frames.append(row)
			var directory := "guided" if guided else "clean"
			_save(await _screen(), "frames/%s/%06d.png" % [directory, frame])
	_write_json("native-index.json", report)


func _folds(head) -> Array:
	var failures := []
	var keys: Array = head._turn_sheet_pins()
	for interval in range(keys.size() - 1):
		var a: PackedVector2Array = head._with_frame_corners(keys[interval].duplicate())
		var b: PackedVector2Array = head._with_frame_corners(keys[interval + 1].duplicate())
		var middle: PackedVector2Array = head._interpolate_pins(a, b, 0.5)
		var triangles := Geometry2D.triangulate_delaunay(middle)
		for index in range(0, triangles.size(), 3):
			var triangle := Vector3i(triangles[index], triangles[index + 1], triangles[index + 2])
			var signed := signf(_area(middle, triangle))
			# Area is quadratic over the interval. Check endpoints and its extremum.
			var first := _area(a, triangle) * signed
			var half := _area(middle, triangle) * signed
			var last := _area(b, triangle) * signed
			var quadratic := 2.0 * (last + first - 2.0 * half)
			var linear := last - first - quadratic
			var fraction := clampf(-linear / (2.0 * quadratic), 0.0, 1.0) if quadratic > 0.0 else 0.0
			var minimum := minf(minf(first, last), first + fraction * (linear + quadratic * fraction))
			if minimum <= 0.01:
				failures.append({"from_pose": interval + 1, "to_pose": interval + 2,
					"triangle": [triangle.x, triangle.y, triangle.z], "minimum_area": minimum})
	return failures


func _area(points: PackedVector2Array, tri: Vector3i) -> float:
	return (points[tri.y] - points[tri.x]).cross(points[tri.z] - points[tri.x])


func _runtime_frame(head, frame: int) -> Image:
	return head.texture.get_image().get_region(Rect2i(head._frame_origin(frame), head.CEL_SIZE))


func _state() -> Dictionary:
	for index in range(_heads.size()):
		var head = _heads[index]
		if head.visible:
			return {
				"actual_socket": _xy(head.position), "socket": _xy(_stage._ground),
				"godot_gaze_degrees": rad_to_deg(_stage._yaw),
				"godot_travel_degrees": rad_to_deg(_stage.guides._travel.angle()),
				"sprite_corner": index + 1, "sprite_index": head._shown_frame,
			}
	_failure = true
	return {}


func _set_time(seconds: float) -> void:
	_stage._elapsed = seconds
	_stage._show_pose()


func _screen() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if _xy(image.get_size()) != _config.viewport:
		_failure = true
		printerr("Unexpected native viewport size ", image.get_size())
	return image


func _save(image: Image, relative: String) -> void:
	if image.save_png(_output.path_join(relative)) != OK:
		_failure = true
		printerr("Could not write ", relative)


func _write_json(relative: String, data: Dictionary) -> void:
	var file := FileAccess.open(_output.path_join(relative), FileAccess.WRITE)
	if file == null:
		_failure = true
		return
	file.store_string(JSON.stringify(data, "\t") + "\n")


func _path(points: PackedVector2Array) -> Array:
	var result := []
	for point in points:
		result.append(_xy(point))
	return result


func _xy(point: Vector2) -> Array:
	return [point.x, point.y]
