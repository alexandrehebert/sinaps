extends "res://archive/turn_studies/sluice_two_turns.gd"
## Hold the registered paint while the original route carries the whole snake.

const ART_SOCKET := Vector2(54, 83)
const SHADOW_COLOR := Color(0.29, 0.15, 0.10, 0.41)
const GALLERY_SHADOW := preload("res://archive/turn_studies/sluice_full_sprite_shadow.gdshader")
const EAST_HOLDS := {
	0: "straight-east", 3: "east-to-south-02", 5: "east-to-south-03",
	8: "east-to-south-04", 11: "straight-south",
}
const WEST_HOLDS := {
	0: "straight-south", 3: "south-to-west-02", 6: "south-to-west-03",
	8: "south-to-west-04", 11: "straight-west",
}
const GALLERY_TURNS := [
	Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3), Vector2i(3, 0),
	Vector2i(0, 3), Vector2i(3, 2), Vector2i(2, 1), Vector2i(1, 0),
]
const DIRECTIONS := ["east", "south", "west", "north"]
const ART_CONTROLS := "3 / 5  Poses   ← →  Step   Space  Pause   R  Replay   G  Guides   P  Scale   V  Art"
const GALLERY_CONTROLS := "← →  Change pose    V / Esc  Back to route"

@export_dir var full_art_directory := "res://archive/art/runtime/sluice-b-full-snake-v22"
@export var gallery_uses_board_positions := false

var _art_id := ""
var _art_head: Sprite2D
var _paint_shadow: Polygon2D
var _paint_cache := {}
var _gallery_sprite: Sprite2D
var _gallery_shadow: Sprite2D
var _gallery_slot := 0
var _viewing_gallery := false
var _saved_guides := false


func _ready() -> void:
	_art_head = Sprite2D.new()
	_art_head.name = "PaintedHeadAndBandana"
	_art_head.centered = false
	_art_head.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	$Panel.add_child(_art_head)

	_paint_shadow = Polygon2D.new()
	_paint_shadow.name = "PaintedContactShadow"
	_paint_shadow.color = SHADOW_COLOR
	$Panel.add_child(_paint_shadow)
	$Panel.move_child(_paint_shadow, 0)

	super._ready()
	_shadow.hide()
	body.set_full_body_flanks(_paint("body", "straight-east"), _paint("body", "straight-west"))
	if _snake != null:
		_art_head.reparent(_snake, false)

	_gallery_shadow = _gallery_layer("GalleryContactShadow")
	_gallery_shadow.position += Vector2(1, 7)
	var shadow_material := ShaderMaterial.new()
	shadow_material.shader = GALLERY_SHADOW
	shadow_material.set_shader_parameter("shadow_color", SHADOW_COLOR)
	_gallery_shadow.material = shadow_material
	_gallery_sprite = _gallery_layer("GalleryArtwork")
	$Controls.text = ART_CONTROLS
	_show_pose()


func _gallery_layer(layer_name: String) -> Sprite2D:
	var layer := Sprite2D.new()
	layer.name = layer_name
	layer.position = (Vector2(PANEL) / 2.0).floor()
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.hide()
	$Panel.add_child(layer)
	return layer


func _process(delta: float) -> void:
	if not _viewing_gallery:
		super._process(delta)


func _show_pose() -> void:
	var progress := _travel_progress(_elapsed / playback_seconds)
	var pose: Dictionary = body.set_travel(progress)
	_ground = pose.ground
	_yaw = _head_direction(progress, pose.forward).angle()
	_put_head_pose()
	_set_contact_shadow(pose.shadow)


func _put_head_pose() -> void:
	# The existing hold selector preserves the exact v20 gaze thresholds.
	super._put_head_pose()
	var next_id: String = EAST_HOLDS[east_head._shown_frame] if east_head.visible else WEST_HOLDS[head._shown_frame]
	east_head.hide()
	head.hide()
	if next_id != _art_id:
		var head_paint := _paint("head", next_id)
		var body_paint := _paint("body", next_id)
		if head_paint == null or body_paint == null:
			return
		_art_head.texture = head_paint
		body.set_full_body_paint(body_paint)
		_art_id = next_id
	_art_head.position = _ground
	# Preserve the fractional motion socket, but put every painted texel
	# on one native screen pixel even at a half-pixel crossing.
	var origin := _ground - ART_SOCKET
	var step := 1
	if _snake_display != null and _snake_display.visible:
		step = PIXEL_SCALE
	_art_head.offset = origin.snapped(Vector2.ONE * step) - _ground


func _paint(layer: String, art_id: String) -> Texture2D:
	var path := full_art_directory.path_join("%s/%s.png" % [layer, art_id])
	if not _paint_cache.has(path):
		_paint_cache[path] = load(path) as Texture2D
	return _paint_cache[path]


func _set_contact_shadow(body_shadow: PackedVector2Array) -> void:
	# A single union keeps the neck overlap at the same opacity as the body.
	# The head footprint stays on the board instead of changing height with yaw.
	var center := _ground + Vector2.from_angle(_yaw) * 8.0 + Vector2(1.0, 8.0)
	var footprint := PackedVector2Array()
	for index in range(20):
		var direction := Vector2.from_angle(TAU * index / 20.0)
		footprint.append(center + direction * Vector2(28.0, 10.0))
	var outline := PackedVector2Array()
	var groups: Array[PackedInt32Array] = []
	for part: PackedVector2Array in Geometry2D.merge_polygons(body_shadow, footprint):
		var group := PackedInt32Array()
		for point: Vector2 in part:
			group.append(outline.size())
			outline.append(point)
		groups.append(group)
	_paint_shadow.polygon = outline
	_paint_shadow.polygons = groups


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_V or (_viewing_gallery and event.physical_keycode == KEY_ESCAPE):
			_set_gallery(not _viewing_gallery)
			get_viewport().set_input_as_handled()
			return
		if _viewing_gallery:
			if event.physical_keycode in [KEY_LEFT, KEY_RIGHT]:
				var step := 1 if event.physical_keycode == KEY_RIGHT else -1
				_gallery_slot = posmod(_gallery_slot + step, GALLERY_TURNS.size() * 5)
				_show_gallery_pose()
			get_viewport().set_input_as_handled()
			return
	super._unhandled_key_input(event)


func _set_gallery(enabled: bool) -> void:
	_viewing_gallery = enabled
	if enabled:
		_saved_guides = guides.visible
		guides.hide()
	else:
		guides.visible = _saved_guides
	_paint_shadow.visible = not enabled
	_art_head.visible = not enabled
	body.visible = not enabled
	_gallery_sprite.visible = enabled
	_gallery_shadow.visible = enabled
	$Controls.text = GALLERY_CONTROLS if enabled else ART_CONTROLS
	if enabled:
		_show_gallery_pose()
	else:
		_update_caption()


func _show_gallery_pose() -> void:
	var turn: Vector2i = GALLERY_TURNS[floori(_gallery_slot / 5.0)]
	var pose := _gallery_slot % 5 + 1
	var incoming: String = DIRECTIONS[turn.x]
	var outgoing: String = DIRECTIONS[turn.y]
	var key := "%s-to-%s-%02d" % [incoming, outgoing, pose]
	# Earlier catalogs share cardinal gallery images. Board-position catalogs
	# paint the whole path at entry and exit, including the tail's prior bend.
	if not gallery_uses_board_positions and (pose == 1 or pose == 5):
		key = "straight-" + (incoming if pose == 1 else outgoing)
	_gallery_sprite.texture = _paint("full", key)
	_gallery_shadow.texture = _gallery_sprite.texture
	$Caption.text = "%s → %s · Full artwork · Pose %d / 5" % [incoming.capitalize(), outgoing.capitalize(), pose]
