extends "res://game/sluice/play/sluice_map_ambience.gd"
const Atlas := preload("res://debug/sluice/autumn/atlas.gd")
const Gate := preload("res://debug/sluice/autumn/gate.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const LEAF_COLORS := [Color.WHITE, Color("#ffc690"), Color("#f5b276")]
const LEAF_COUNT := 6
var _ravine_fog: ShaderMaterial
var _floor: ShaderMaterial
var _leaves: Array[Sprite2D] = []
var _river := false
var _keyed := false
var composition: Node2D
var _reduced := false
var _board_size: Vector2
var _session: Session
var _origin: Vector2
var _sources: Array[Vector2]
var wind_enabled := true
var clouds_enabled := true
var leaves_enabled := true

func install(game, level: String) -> void:
	_session = game.session
	_board_size = Vector2(_session.board_size) * Session.CELL_SIZE
	_sources = [
		Vector2(-105,35), Vector2(_board_size.x*0.19,-132), Vector2(-99,_board_size.y*0.53),
		Vector2(_board_size.x*0.68,-151), Vector2(_board_size.x-111,-92), Vector2(_board_size.x*0.36,-132)
	]
	_floor = game._floor_material
	_river = level == "portal_crossing"
	_reduced = game._low_power
	game._forest_scenery.hide()
	game._board.add_child(self)
	game._board.move_child(self,0)
	game._map_ambience = self
	_floor.set_shader_parameter(&"use_ground_painting",true)
	if _session.has_floor_vortices:
		_floor.set_shader_parameter(&"vortex_surface", preload("res://debug/sluice/autumn/maple/sprites/vortex-marks.png"))
		_floor.set_shader_parameter(&"vortex_ground_shade", 0.22)
		_floor.set_shader_parameter(&"vortex_crown_lensing", false)
	if level == "vortex_pass":
		_install_ridge(game)
	else:
		_install_maple(game, level)
	# Windblown leaves can drift over the stream but stay below the trees.
	var drift_layer := Node2D.new()
	drift_layer.name = "DriftingLeaves"
	composition.add_child(drift_layer)
	composition.move_child(drift_layer, composition.get_node("Grounded").get_index())
	for index in LEAF_COUNT:
		var leaf := Sprite2D.new()
		leaf.texture = Atlas.get_piece("red-leaf" if index%2 == 0 else "gold-leaf")
		leaf.modulate = LEAF_COLORS[index%3]
		drift_layer.add_child(leaf)
		_leaves.append(leaf)
	restart(_session.point_at(_session.head_station()))

func _install_ridge(game) -> void:
	_keyed = true
	composition = preload("res://debug/sluice/autumn/maple/ridge/vortex_pass.tscn").instantiate()
	add_child(composition)
	composition.bind_board(_session)
	_ravine_fog = composition.get_node("Ravine/Fog").material
	composition.dress_arrows(game._board.get_node("FloorArrows"))
	game._board.move_child(game._playable_boundary, get_index())
	_floor.set_shader_parameter(&"has_floor_channel", false)
	_floor.set_shader_parameter(&"ground_painting", composition.SOIL)
	_floor.set_shader_parameter(&"ground_painting_origin", -composition.ORIGIN)
	_floor.set_shader_parameter(&"biome_edge_texture", composition.SOIL)
	_floor.set_shader_parameter(&"key_light_center", Session.cell_center(_session.key_cell))
	# Keep the keyed shutter, warning and insertion marker driven by the live exit.
	if "--full-map" in OS.get_cmdline_user_args() and game.get_viewport() == game.get_window():
		game.get_window().content_scale_size = composition.VIEW
		game._layout_view()

func _install_maple(game, level: String) -> void:
	_keyed = _river or level == "key_level"
	var scene := "key_garden/the_key" if _keyed else "first_bites"
	if _river:
		scene = "crossing/portal_crossing"

	_floor.set_shader_parameter(&"has_floor_channel", false)
	composition = load("res://debug/sluice/autumn/maple/" + scene + ".tscn").instantiate()
	add_child(composition)
	composition.bind_board(_session)
	# The guide lies on soil, beneath roots and fallen leaves.
	game._board.move_child(game._playable_boundary, get_index())
	if "--full-map" in OS.get_cmdline_user_args() and game.get_viewport() == game.get_window():
		game.get_window().content_scale_size = composition.VIEW
		game._layout_view()
	_origin = composition.ORIGIN
	_floor.set_shader_parameter(&"ground_painting", composition.SOIL)
	_floor.set_shader_parameter(&"ground_painting_origin", -_origin)
	_floor.set_shader_parameter(&"biome_edge_texture", composition.SOIL)
	_floor.set_shader_parameter(&"ground_painting_edge_fade", 48.0)
	_floor.set_shader_parameter(&"painted_ground_overhang_shade", 0.25)
	_floor.set_shader_parameter(&"show_forage_stones", false)
	_floor.set_shader_parameter(&"exit_light_center", Session.cell_center(_session.door_cell + Vector2i.DOWN))
	var door := game.get_node("Board/CourtExit/Door") as Node2D
	if _keyed:
		_floor.set_shader_parameter(&"key_light_center", Session.cell_center(_session.key_cell))
		# Preserve the live warning, insertion marker, carried key and dust.
		for child in ["Monument", "Locked", "Open", "Opening"]:
			(door.get_node(child) as Sprite2D).self_modulate.a = 0.0
		for child in ["Glow/Crown", "Glow/Rays", "Glow/Lamps", "Glow/Passage"]:
			door.get_node(child).hide()
	else:
		door.hide()
	if game._painted_exit != null:
		game._painted_exit.hide()
	var sill := Vector2(Session.cell_center(_session.door_cell).x, 0)
	var half_width: float = composition.gate.left.texture.get_width() * composition.gate.scale.x
	game._playable_boundary.setup(_session, Rect2(sill - Vector2(half_width,0), Vector2(2 * half_width,1)).grow(Gate.GUIDE_MARGIN))

func _update_weather(head: Vector2) -> void:
	if _keyed:
		_floor.set_shader_parameter(&"key_light_enabled", _session.has_ground_key())
	if _ravine_fog and not _reduced:
		_ravine_fog.set_shader_parameter(&"seconds", _elapsed)
	var bend := wind_enabled and not _reduced
	if composition:
		composition.advance(_elapsed if bend else -1.0, _session.door_opening_progress())
	queue_redraw()
	_floor.set_shader_parameter(&"autumn_clock",_elapsed if clouds_enabled and not _reduced else -1.0)
	for i in _leaves.size():
		var leaf := _leaves[i]
		if not leaves_enabled or (_reduced and i >= 2):
			leaf.hide()
			continue
		var period := 8.4 + 0.47*i
		var progress := fposmod(_elapsed+1.59*i,period)/(5.0+0.25*i)
		leaf.visible = progress < 1.0
		if leaf.visible:
			drift(leaf,i,progress,head)

const GUST_STARTS := [
	Vector2(0.06,0.29), Vector2(0.54,0.69), Vector2(0.28,0.14),
	Vector2(-0.06,0.74), Vector2(0.62,0.35), Vector2(0.21,0.55)
]

# Draw on the scenery parent so the trees naturally occlude the trails.
func _draw() -> void:
	if _reduced or not wind_enabled:
		return
	for i in GUST_STARTS.size():
		var t := fposmod(_elapsed + 0.65 - i*1.1,6.6)/(1.85+0.12*(i%3))
		if t >= 1.0:
			continue
		var anchor: Vector2 = _board_size*GUST_STARTS[i]
		var opacity := smoothstep(0.0,0.24,t)*(1.0-smoothstep(0.68,1.0,t))
		for strand in 2:
			var last := Vector2.ZERO
			for k in 21:
				var u := k/20.0
				var x := (360.0+36.0*(i%3))*t+(u-1.0)*(116.0-44.0*strand)-45.0*strand
				var y := (0.12 if i%2 == 0 else -0.09)*x+10.0*sin(x*0.027+i*1.7)+strand*9.0
				var point := (anchor+Vector2(x,y)).round()
				if k > 0:
					var strength := opacity*sin(PI*(u-0.025))*(0.38-0.15*strand)
					draw_line(last,point,Color(1.0,0.81,0.51,strength),2.0-strand)
				last = point

func drift(leaf: Sprite2D, index: int, progress: float, head: Vector2) -> void:
	var start := _sources[index]
	var angle := progress*TAU + index
	var flutter := Vector2(14.0*sin(angle),8.0*sin(angle*2.0))
	var gust := pow(maxf(0.0,cos(_elapsed*0.95-start.dot(Vector2(0.006,0.002))*0.68-0.5)),6.0)
	var point := start + Vector2(228+index*16,_board_size.y*0.8)*progress + flutter
	point.x += gust*32.0
	var floating := false
	if _river and index in [1,5]:
		# Land inside the two blocked columns and follow the current south.
		var channel_x := 7.0*Session.CELL_SIZE
		var landing := 0.56 if index == 1 else 0.36
		var fall := minf(1.0,progress/landing)
		point = start.lerp(Vector2(channel_x,55+index*12),fall) + flutter*(1.0-fall)
		floating = progress >= landing
		if floating:
			var drift_time := (progress-landing)/(1.0-landing)
			point.y += drift_time*305
			point.x += 11.0*sin(drift_time*TAU)
	leaf.position = point.round()
	leaf.rotation = snappedf(0.42*sin(angle) if floating else angle*1.6,PI/12.0)
	leaf.scale.x = 1.0 if floating else 0.45+0.55*absf(cos(angle*2.0))
	var opacity := smoothstep(0.0,0.14,progress)*(1.0-smoothstep(0.79,1.0,progress))
	opacity *= smoothstep(50,94,point.distance_to(head-Vector2(0,26)))
	opacity *= smoothstep(68,112,point.distance_to(_session.door_ground()))
	if _river:
		for cell in [_session.blue_vortex,_session.amber_vortex,_session.key_cell]:
			opacity *= smoothstep(50,84,point.distance_to(Session.cell_center(cell)))
	else:
		if _session.has_ground_key():
			opacity *= smoothstep(45,85,point.distance_to(Session.cell_center(_session.key_cell)))
		for cell: Vector2i in _session.placed_forage:
			opacity *= smoothstep(43,69,point.distance_to(Session.cell_center(cell)))
	leaf.modulate.a = opacity*(0.80 if floating else 0.93)
