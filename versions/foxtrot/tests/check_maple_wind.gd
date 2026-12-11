extends Node
## Compare the installed Debug composition with weather overlays frozen.
const Forest := preload("res://debug/sluice/autumn/forest.gd")
const Level := preload("res://game/sluice/play/sluice_first_bites.tscn")
const KeyLevel := preload("res://game/sluice/play/sluice_key_level.tscn")
const Crossing := preload("res://game/sluice/play/sluice_portal_crossing.tscn")
const RIVER_LEAVES := [Rect2i(202,660,53,48), Rect2i(317,744,34,33), Rect2i(962,684,84,59)]
const KEY_LEAVES := [Rect2i(360, 483, 41, 30), Rect2i(1046, 485, 48, 39), Rect2i(1018, 361, 43, 33)]
const Game := preload("res://game/sluice/play/sluice_game.gd")
const LEAVES := [Rect2i(251, 842, 98, 39), Rect2i(382, 292, 74, 41), Rect2i(966, 851, 69, 48)]

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1408, 1118)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var failures: Array[String] = []
	for level: PackedScene in [Level, KeyLevel, Crossing]:
		view.size = Vector2i(1440,954) if level == Crossing else Vector2i(1408,1118)
		var game := level.instantiate() as Game
		view.add_child(game)
		game.set_physics_process(false)
		game._layout_view()
		var forest := Forest.new()
		forest.install(game, level.resource_path.get_file().get_basename().trim_prefix("sluice_"))
		failures.append_array(await verify(view, forest))
		game.free()
	for message in failures:
		push_error(message)
	if failures.is_empty():
		print("PASS: Maple crowns move while separate fallen leaves stay fixed.")
	get_tree().quit(int(not failures.is_empty()))

static func verify(view: SubViewport, forest: Forest) -> Array[String]:
	var failures: Array[String] = []
	var map := forest.composition
	var patches := KEY_LEAVES if forest._session.has_ground_key() else LEAVES
	if forest._river:
		patches = RIVER_LEAVES
	var leaves := map.get_node("GroundLeaves") as Node2D
	var settings := [forest.wind_enabled, forest.clouds_enabled, forest.leaves_enabled]
	forest.wind_enabled = false
	forest.clouds_enabled = false
	forest.leaves_enabled = false
	forest._update_weather(Vector2.ZERO)
	await RenderingServer.frame_post_draw
	var still := view.get_texture().get_image()
	for time in [1.7, 3.6]:
		map.apply_wind(time)
		await RenderingServer.frame_post_draw
		var moving := view.get_texture().get_image()
		var changed := _difference(still, moving, Rect2i(0, 0, 300, 160))
		print("Crown pixels changed ", changed)
		if changed < 1000:
			failures.append("Crown motion missing.")
		for area in patches:
			if _difference(still, moving, area) != 0:
				failures.append("Wind moved ground pixels at " + str(area))
	map.apply_wind(-1.0)
	leaves.hide()
	await RenderingServer.frame_post_draw
	var bare := view.get_texture().get_image()
	for area in patches:
		var removed := _difference(still, bare, area)
		print("Ground leaf pixels removed ", removed)
		if removed < 50:
			failures.append("No independent leaf visible at " + str(area))
	leaves.show()
	# Compare the gate against the exact same lit ground without its recess.
	# Both sides of the sill must be bare soil, with shade growing deeper inside.
	var gate: Node2D = map.gate
	var recess := gate.get_node("Opening/Recess") as CanvasItem
	var sill := Vector2i(gate.get_global_transform_with_canvas().origin)
	for progress in [0.5, 1.0]:
		gate.set_opening(progress)
		await RenderingServer.frame_post_draw
		var shaded := view.get_texture().get_image()
		recess.hide()
		await RenderingServer.frame_post_draw
		var ground := view.get_texture().get_image()
		recess.show()
		var seam := Rect2i(sill - Vector2i(26, 3), Vector2i(52, 6))
		var inside := Rect2i(sill - Vector2i(26, 50), Vector2i(52, 12))
		if _difference(shaded, ground, seam) != 0 or _difference(shaded, ground, inside) < 500:
			failures.append("Passage shade must fade to the real floor before the sill.")

	if forest._river:
		# Compare the jambs and passage against the same gate over bare soil.
		# A correctly placed tree behind the arch still needs aperture clearance.
		var neighbors: Array[CanvasItem] = []
		for layer in map.get_children():
			if layer == gate.get_parent():
				for prop in layer.get_children():
					if prop != gate and prop is CanvasItem and prop.visible:
						neighbors.append(prop)
			elif layer is CanvasItem and layer.visible:
				neighbors.append(layer)
		for progress in [0.0, 0.5, 1.0]:
			gate.set_opening(progress)
			await RenderingServer.frame_post_draw
			var assembled := view.get_texture().get_image()
			for prop in neighbors:
				prop.hide()
			await RenderingServer.frame_post_draw
			var isolated := view.get_texture().get_image()
			for area in [Rect2i(-60,-98,120,96),Rect2i(-114,-21,43,13),Rect2i(72,-21,43,13)]:
				if _difference(assembled,isolated,Rect2i(sill+area.position,area.size)) != 0:
					failures.append("Scenery crosses the gate at " + str(progress) + " in " + str(area))
			for prop in neighbors:
				prop.show()

	forest.wind_enabled = settings[0]
	forest.clouds_enabled = settings[1]
	forest.leaves_enabled = settings[2]
	forest._update_weather(forest._session.point_at(forest._session.head_station()))
	return failures

static func _difference(a: Image, b: Image, area: Rect2i) -> int:
	var count := 0
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				count += 1
	return count
