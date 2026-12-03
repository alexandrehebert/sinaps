extends SceneTree
## Display each authored cel directly at the same grid socket for comparison.

const BEFORE := preload("res://archive/art/runtime/sluice-b-east-07-10-v1.png")
const AFTER := preload("res://archive/art/runtime/sluice-b-east-exit-order-v1.png")
const FRAME_COUNT := 12
const SIZE := Vector2i(496, 176)

class Card extends Node2D:
	const CEL := Vector2(144, 152)
	const SOCKET := Vector2(124, 119)
	const NECK := Vector2(54, 83)
	const INK := Color("302621")
	const GRID := Color("76513b")
	const GOLD := Color("ffe180")

	var pose := 0

	func _draw() -> void:
		for index in range(2):
			var left := float(index * 248)
			var origin := Vector2(left, 0)
			var socket := origin + SOCKET
			draw_rect(Rect2(origin, Vector2(246,176)), Color("4f382a"))
			for x in range(-112, 113, 16):
				draw_line(socket + Vector2(x, -90), socket + Vector2(x, 56), GRID)
			for y in range(-80, 57, 16):
				draw_line(socket + Vector2(-123, y), socket + Vector2(122, y), GRID)
			var gaze := deg_to_rad(pose * 90.0 / 11.0)
			var direction := Vector2.from_angle(gaze)
			var tip := socket + direction * 42.0
			var wing := direction.orthogonal() * 4.0
			var arrow_base := tip - direction * 8.0
			draw_line(socket, arrow_base, GOLD, 2)
			draw_colored_polygon(PackedVector2Array([tip, arrow_base + wing, arrow_base - wing]), GOLD)
			var texture := BEFORE if index == 0 else AFTER
			draw_texture_rect_region(texture, Rect2(socket - NECK, CEL),
				Rect2(Vector2(pose * CEL.x, 0), CEL))
			draw_circle(socket, 3.0, INK)
			draw_circle(socket, 1.5, Color("f9e8c3"))
			draw_rect(Rect2(origin, Vector2(246, 23)), INK)
			var heading := "Before" if index == 0 else "Corrected"
			draw_string(ThemeDB.fallback_font, origin + Vector2(8, 16),
				"%s   Pose %02d   %.1f°" % [heading, pose + 1, rad_to_deg(gaze)],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("fff3db"))

func _initialize() -> void:
	_capture.call_deferred()

func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not DirAccess.dir_exists_absolute(args[0]):
		printerr("Pass an existing frames directory after --.")
		quit(1)
		return
	var viewport := SubViewport.new()
	viewport.size = SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var card := Card.new()
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	viewport.add_child(card)
	for pose in range(FRAME_COUNT):
		card.pose = pose
		card.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		image.resize(SIZE.x * 2, SIZE.y * 2, Image.INTERPOLATE_NEAREST)
		var path := args[0].path_join("pose%04d.png" % pose)
		if image.save_png(path) != OK:
			quit(1)
			return
	print("Saved 12 authored poses in sequence without interpolated sprites.")
	quit()
