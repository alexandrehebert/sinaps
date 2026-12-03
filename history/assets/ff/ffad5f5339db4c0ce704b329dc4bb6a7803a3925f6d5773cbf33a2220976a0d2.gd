extends "res://presentation/arena_review_v4.gd"
## The current head-led Charlie placed on the approved 48 px Twilight map.
const HeadPath := preload("res://presentation/charlie2d/head_led_path.gd")
const HeadRig := preload("res://presentation/charlie2d/head_led_rig.gd")
const MapShadow := preload("res://presentation/charlie2d/map_shadow.gd")
const MAP_ROUTES := [
	{"name":"Forest loop", "cells":[Vector2i(2,8),Vector2i(9,8),Vector2i(9,3),Vector2i(5,3),Vector2i(5,6),Vector2i(8,6)]},
	{"name":"Reverse loop", "cells":[Vector2i(9,8),Vector2i(2,8),Vector2i(2,3),Vector2i(8,3),Vector2i(8,6),Vector2i(5,6)]},
	{"name":"Tight turns", "cells":[Vector2i(2,8),Vector2i(7,8),Vector2i(7,7),Vector2i(8,7),Vector2i(8,6),Vector2i(7,6),Vector2i(7,5),Vector2i(10,5),Vector2i(10,3)]},
]
var motion := HeadPath.new()
var rig := HeadRig.new()
var snake_view := SubViewport.new()
var map_shadow := MapShadow.new()
var ready_for_motion := false
var autoplay := true
var route_index := 0
var length_cells := 3
var speed_multiplier := 1.0
var show_debug := false
var _status := Label.new()

func _load_charlie() -> void:
	# The historical full-snake textures are not used by this renderer.
	pass

func _ready() -> void:
	super._ready()
	_ui.add_child(_status)
	_configure_motion()
	snake_view.size=GRID*TILE
	snake_view.transparent_bg=true
	snake_view.disable_3d=true
	snake_view.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	snake_view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(snake_view)
	snake_view.add_child(map_shadow)
	snake_view.add_child(rig)
	rig.configure(motion)
	rig.show_bandana=true
	rig.show_ground_shadow=false
	rig.show_guides=false
	issues.append_array(rig.issues)
	ready_for_motion=true
	set_clean_capture()
	_refresh_motion()

static func route_count() -> int: return MAP_ROUTES.size()
static func route_name(index: int) -> String: return MAP_ROUTES[index].name

func _configure_motion() -> void:
	var cells: Array[Vector2i]=[]
	cells.assign(MAP_ROUTES[route_index].cells)
	motion.configure(cells,float(length_cells)*TILE,72.0)
	issues.append_array(motion.issues)

func select_route(index: int) -> void:
	var paused := not motion.playing
	route_index=clampi(index,0,route_count()-1)
	_configure_motion()
	motion.set_paused(paused)
	_refresh_motion()

func set_length(cells: int) -> void:
	length_cells=clampi(cells,1,10)
	select_route(route_index)

func _process(delta: float) -> void:
	if ready_for_motion and autoplay: advance_motion(delta*speed_multiplier)

func advance_motion(delta: float) -> void:
	motion.advance(delta)
	_refresh_motion()

func seek_motion(time: float) -> void:
	motion.seek(time)
	_refresh_motion()

func reset_motion() -> void:
	motion.reset()
	_refresh_motion()

func set_motion_paused(paused: bool) -> void:
	motion.set_paused(paused)
	_refresh_motion()

func set_debug(enabled: bool) -> void:
	show_debug=enabled
	rig.show_guides=enabled
	_refresh_motion()

func set_bandana(enabled: bool) -> void:
	rig.show_bandana=enabled
	_refresh_motion()

func set_shadows(enabled: bool) -> void:
	super.set_shadows(enabled)
	if ready_for_motion: _refresh_motion()

func _refresh_motion() -> void:
	if not ready_for_motion: return
	rig.refresh()
	map_shadow.refresh(rig,show_shadows)
	_status.text="%s · %.2f / %.2f s · %d cells · %s" % [route_name(route_index),motion.elapsed,motion.duration,length_cells,rig.view_key]
	if motion.finished: _status.text+=" · Complete; restart to replay"
	queue_redraw()

func charlie_center() -> Vector2:
	return rig.head_position if ready_for_motion else center_of(Vector2i(5,8))

func _draw_charlie() -> void:
	if not ready_for_motion: return
	draw_texture(snake_view.get_texture(),Vector2.ZERO)
	if show_debug:
		draw_polyline(motion.curve.get_baked_points(),Color(0.65,0.9,0.85,0.45),1)
		for turn: Dictionary in motion.turns:
			draw_circle(turn.entry,3,Color("78c8a5"))
			draw_circle(turn.exit,3,Color("d8af68"))
		for id: String in FOOD_CELLS:
			var cell: Vector2i=FOOD_CELLS[id]
			draw_rect(rect_of(cell),Color("c78ddd"),false,1)
			draw_circle(food_center(id),3,Color("c78ddd"))
			var asset: Dictionary=food_assets[id]
			draw_rect(Rect2(food_position(id)+Vector2(asset.body_bounds.position),Vector2(asset.body_bounds.size)),Color("7de0c8"),false,1)
