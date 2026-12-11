extends SceneTree
## Characterize authored rows independently of any renderer or starting scene.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const MapLayout := preload("res://game/sluice/play/sluice_map_layout.gd")
const ForestLevels := preload("res://game/sluice/play/sluice_forest_levels.gd")
const Flow := preload("res://game/sluice/sluice_scene_flow.gd")
const VORTEX_RAIL_POSE := "game/sluice/presentation/body/sluice_vortex_rail_pose.gd"
const VORTEX_DEFORMATION := "game/sluice/presentation/sluice_vortex_deformation.gd"
const RUN_POSE := "game/sluice/presentation/sluice_run_pose.gd"
const PORTAL_POSE := "game/sluice/presentation/sluice_portal_pose.gd"
const WORLD_ART_UPDATES := "game/sluice/presentation/sluice_world_art_updates.gd"
const AUTHORED_SCENES := [
	Flow.SWITCHYARD, Flow.TIDEBREAK, Flow.CANOPY_BENDS, Flow.JADE_GALLERIES, Flow.THREEFOLD_GATE,
	"res://game/sluice/play/sluice_threefold_gate.tscn",
]

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_numbered_layout()
	_check_builtin_geometry()
	_check_campaign_openings()
	for path: String in AUTHORED_SCENES:
		_check_scene_rows(path)
	_check_export_roots()
	if not _failed:
		print("PASS: authored map rows, reset isolation and all three campaign export roots.")
	quit(int(_failed))


func _check_campaign_openings() -> void:
	var expected := [
		[Vector2i(2, 8), Vector2i(1, 8), Vector2i(0, 8), Vector2i(0, 7)],
		[Vector2i(2, 5), Vector2i(1, 5), Vector2i(0, 5), Vector2i(0, 6)],
		[Vector2i(2, 3), Vector2i(1, 3), Vector2i(0, 3), Vector2i(0, 4)],
		[Vector2i(2, 3), Vector2i(1, 3), Vector2i(0, 3), Vector2i(0, 4)],
		[Vector2i(3, 8), Vector2i(2, 8), Vector2i(1, 8), Vector2i(0, 8)],
	]
	for index in Flow.FOREST_LEVELS.size():
		var scene := (load(Flow.FOREST_LEVELS[index]) as PackedScene).instantiate()
		root.add_child(scene)
		var session: Session = scene.session
		var layout: MapLayout = session._map_layout
		_check(session.cells == expected[index] and layout.initial_cells == expected[index],
			"Campaign opening %d comes from the level layout." % index)
		session.cells[0] = Vector2i(99, 99)
		session.reset()
		_check(session.cells == expected[index] and layout.initial_cells == expected[index],
			"Campaign opening %d remains isolated from mutable run cells." % index)
		_check(layout.exit_requires_forage == (index == 0)
			and layout.altar_forage.is_empty() == (index != 0)
			and layout.single_map_fruit == (index == 4)
			and layout.fruit_growth == (3 if index == 4 else 1),
			"Campaign objective and food settings belong to layout %d." % index)
		var objective := MapLayout.ExitObjective.FORAGE if index == 0 else (
			MapLayout.ExitObjective.PLATES if index == 4 else MapLayout.ExitObjective.KEY)
		_check(layout.exit_objective() == objective,
			"Campaign objective %d derives from its authoritative markers and settings." % index)
		layout.initial_cells[0] += Vector2i.RIGHT
		session.reset()
		_check(session.cells[0] == layout.initial_cells[0],
			"Reset reads the configured opening rather than duplicating it in the session.")
		scene.free()


func _check_builtin_geometry() -> void:
	var layout := MapLayout.new(PackedStringArray())
	var spans: Array = []
	var blocked: Array[Rect2i] = [Rect2i(5, 0, 1, 1)]
	layout.configure_builtin(Vector2i(7, 3), Vector2i(2, 4), spans, blocked)
	blocked.clear()
	_check(layout.size == Vector2i(7, 3) and layout.is_walkable(Vector2i(1, 0))
		and not layout.is_walkable(Vector2i(2, 0))
		and not layout.is_walkable(Vector2i(5, 0))
		and layout.is_walkable(Vector2i(5, 1))
		and not layout.is_walkable(Vector2i(7, 1)),
		"Built-in geometry owns its board bounds, chasm and copied obstacle footprint.")
	spans.assign([Vector2(3, 5), Vector2(5, 3)])
	layout.configure_builtin(Vector2i(5, 5), Vector2i.ZERO, spans, [])
	spans.clear()
	_check(layout.is_walkable(Vector2i(2, 0)) and layout.is_walkable(Vector2i(0, 2))
		and not layout.is_walkable(Vector2i(0, 0)) and not layout.is_walkable(Vector2i(5, 2)),
		"Stepped arenas retain their own spans and reject the corners and outside.")
	var portal := Session.new(false, false, false, false, false, Session.IntroLevel.PORTAL)
	portal.chasm = Vector2i(5, 7)
	portal.board_size = Vector2i(14, 7)
	_check(not portal.is_walkable(Vector2i(5, 0)) and portal.is_walkable(Vector2i(7, 0))
		and not portal.is_walkable(Vector2i(14, 0)),
		"Session geometry accessors and collision use the same layout values.")


func _check_numbered_layout() -> void:
	var rows := PackedStringArray([
		"####E####", "#.......#", "#.K...2.#", "#B.....A#", "#..P.P..#", "T..S.5..#", "#.1.....#",
	])
	var session := Session.new(false, false, false, false, false, Session.IntroLevel.NONE,
		false, Session.Forage.Habitat.FOREST, rows)
	var food := {Vector2i(2, 6): Session.Forage.Item.BERRIES,
		Vector2i(6, 2): Session.Forage.Item.CRABAPPLE, Vector2i(5, 5): Session.Forage.Item.CHERRIES}
	_check(session.board_size == Vector2i(9, 7) and session.cells[0] == Vector2i(3, 5)
		and session.cells[-1] == Vector2i(0, 5), "Authored spawn translates the whole opening trail.")
	_check(session.key_cell == Vector2i(2, 2) and session.door_cell == Vector2i(4, 0)
		and session.blue_vortex == Vector2i(1, 3) and session.amber_vortex == Vector2i(7, 3),
		"Authored key, exit and paired portals keep their cell centers.")
	_check(session.pressure_plates == [Vector2i(3, 4), Vector2i(5, 4)],
		"Plates preserve spatial listing order.")
	_check(session.placed_forage == food and session.placed_forage.keys() == food.keys(),
		"Numbered forage preserves item identity and numeric marker order, with gaps.")
	_check(not session.is_walkable(Vector2i(4, 0)) and not session.is_walkable(Vector2i(0, 0))
		and not session.is_walkable(Vector2i(9, 5)) and session.is_walkable(Vector2i(0, 5)),
		"The exit, walls and outside cells block ordinary travel. The tail marker remains walkable.")
	session.placed_forage.clear()
	session.has_key = true
	session.door_open = true
	session.reset()
	_check(session.placed_forage == food and not session.has_key and not session.door_open,
		"Reset restores authored food independently of mutable run state.")
	session.use_forage_habitat(Session.Forage.Habitat.SEA)
	_check(session._map_layout.forage_habitat == Session.Forage.Habitat.SEA,
		"Changing the Debug forage habitat updates the level's spawn configuration.")


func _check_scene_rows(path: String) -> void:
	var packed := load(path) as PackedScene
	if packed == null:
		_check(false, "Cannot load authored scene " + path)
		return
	var scene := packed.instantiate()
	ForestLevels.configure(scene)
	var rows: PackedStringArray = scene.get("map_rows")
	scene.free()
	if rows.is_empty():
		_check(false, "Missing authored rows in " + path)
		return
	var markers := {}
	for row in rows:
		_check(row.length() == rows[0].length() and not row.is_empty(),
			"Every authored row must span the same columns in " + path)
		for symbol in row:
			if symbol in "SKEBA12345":
				markers[symbol] = int(markers.get(symbol, 0)) + 1
				_check(markers[symbol] == 1, "Duplicate marker %s in %s." % [symbol, path])
	_check(markers.has("S") and markers.has("E") and markers.has("B") == markers.has("A"),
		"Authored scenes require a start, an exit and either both portal mouths or neither: " + path)


func _check_export_roots() -> void:
	var config := ConfigFile.new()
	if config.load("res://export_presets.cfg") != OK:
		_check(false, "Cannot load the Foxtrot export presets.")
		return
	var roots := PackedStringArray([Flow.LANDING, Flow.LEVEL_SELECT])
	roots.append_array(PackedStringArray(Flow.LEVELS))
	for scene in ["first_bites", "key_garden/the_key", "crossing/portal_crossing", "ridge/vortex_pass"]:
		roots.append("res://debug/sluice/autumn/maple/%s.tscn" % scene)
	_check(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc", false),
		"Universal macOS player export requires ETC2/ASTC texture imports.")
	var checked: Array[String] = []
	for section in config.get_sections():
		var features := str(config.get_value(section, "custom_features", "")).split(",")
		if "foxtrot_player" not in features:
			continue
		var label := str(config.get_value(section, "name"))
		checked.append(label)
		_check(config.get_value(section, "export_filter", "") == "scenes"
			and config.get_value(section, "export_files", PackedStringArray()) == roots,
			"%s roots must follow the campaign catalog." % label)
		var includes := str(config.get_value(section, "include_filter", "")).split(",")
		_check(VORTEX_RAIL_POSE in includes, "%s must explicitly pack the vortex rail pose script." % label)
		_check(VORTEX_DEFORMATION in includes, "%s must explicitly pack the vortex deformation script." % label)
		_check(RUN_POSE in includes, "%s must explicitly pack the run pose script." % label)
		_check(PORTAL_POSE in includes, "%s must explicitly pack the portal pose script." % label)
		_check(WORLD_ART_UPDATES in includes, "%s must explicitly pack world-art updates." % label)
	_check(checked == ["Foxtrot Player", "Foxtrot Web", "Foxtrot Mobile Web"],
		"Check native, Web and mobile Web player presets.")


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failed = true
		push_error(message)
