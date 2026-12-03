extends SceneTree

const DIRECTIONS := ["east", "south", "west", "north"]
const STRIP := preload("res://archive/art/runtime/sluice-b-body-artwork-v19.png")
const FLOOR_SCENE := preload("res://archive/turn_studies/live_sluice_turn.gd")
const SIZE := 528
const BEND_RADIUS := 48.0
const HEAD_AT := Vector2(264, 264)

class PoseBody extends "res://game/sluice/presentation/body/snake_body_mesh.gd":
	var cursor := 0.0
	var radius := 48.0
	var incoming := Vector2.RIGHT
	var outgoing := Vector2.DOWN
	var origin := Vector2.ZERO

	func _travel_distance(_progress: float) -> float:
		return cursor

	func _rail_point(station: float) -> Vector2:
		var arc := radius * PI / 2.0
		if station < 0.0:
			return origin + incoming * station
		if station > arc:
			return origin + radius * (incoming + outgoing) + outgoing * (station - arc)
		var angle := station / radius
		return origin + radius * (incoming * sin(angle) + outgoing * (1.0 - cos(angle)))

	func _rail_tangent(station: float) -> Vector2:
		var angle := clampf(station / radius, 0.0, PI / 2.0)
		return (incoming * cos(angle) + outgoing * sin(angle)).normalized()

	func _neck_profile(forward: Vector2) -> float:
		return smoothstep(0.12, 0.92, absf(forward.x))

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 1 or not DirAccess.dir_exists_absolute(arguments[0]):
		printerr("Supply one existing output directory after --.")
		quit(1)
		return
	var target := arguments[0]
	var floor_source := FLOOR_SCENE.new()
	var floor_image := floor_source._clean_board().get_image()
	floor_source.free()
	if floor_image.save_png(target.path_join("board.png")) != OK:
		printerr("Could not save the clean board.")
		quit(1)
		return
	var viewport := SubViewport.new()
	viewport.size = Vector2i(SIZE, SIZE)
	viewport.disable_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var body := PoseBody.new()
	body.radius = BEND_RADIUS
	body.outline_pixels = 1.0
	body.fit_bends = true
	body.match_profile_neck = true
	body.scale_strip = STRIP
	viewport.add_child(body)
	body.configure(STRIP)

	var index := {}
	for heading in range(DIRECTIONS.size()):
		for sense in [-1, 1]:
			var finish := posmod(heading + sense, DIRECTIONS.size())
			var name: String = DIRECTIONS[heading] + "-to-" + DIRECTIONS[finish]
			for frame in range(1, 6):
				var key := "%s-%02d" % [name, frame]
				body.incoming = Vector2.from_angle(heading * PI / 2.0)
				body.outgoing = Vector2.from_angle((heading + sense) * PI / 2.0)
				var arc := body.radius * PI / 2.0
				# Stage the intermediate artwork as the head, middle and rear
				# of the snake successively round the same bend.
				var stations := [0.0, arc * 0.42, arc + body.BODY_LENGTH * 0.19,
						arc + body.BODY_LENGTH * 0.56, 0.0]
				body.cursor = stations[frame - 1]
				if frame == 1 or frame == 5:
					key = "straight-" + DIRECTIONS[heading if frame == 1 else finish]
					if index.has(key):
						continue
					body.cursor = 0.0
					if frame == 5:
						body.incoming = body.outgoing
				body.origin = Vector2.ZERO
				var center_shift := _staging_shift(body)
				body.origin = HEAD_AT - body._rail_point(body.cursor) + center_shift
				var pose := body.set_travel(0.0)
				await RenderingServer.frame_post_draw
				var image := viewport.get_texture().get_image()
				if image.save_png(target.path_join(key + ".png")) != OK:
					printerr("Could not save " + key)
					quit(1)
					return
				index[key] = {"socket": [pose.ground.x, pose.ground.y], "body_length": body.BODY_LENGTH}
	var output := FileAccess.open(target.path_join("index.json"), FileAccess.WRITE)
	if output == null:
		printerr("Could not save the body pose index.")
		quit(1)
		return
	output.store_string(JSON.stringify(index, "\t"))
	print("Rendered %d distinct five-cell body poses." % index.size())
	quit()

func _staging_shift(body: PoseBody) -> Vector2:
	var head := body._rail_point(body.cursor)
	var tail := body._rail_point(body.cursor - body.BODY_LENGTH)
	var middle := (head + tail) * 0.5
	return head - middle + Vector2(0, 14)
