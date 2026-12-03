extends Node2D
## Play the approved baked cel sequence at the original screenshot pixel pitch.

const FLOOR: Texture2D = preload("res://archive/art/runtime/sluice-b-exact-floor-v2.png")
const CELLS: Texture2D = preload("res://archive/art/runtime/sluice-b-exact-poses-v1.png")
const CANVAS := Vector2i(528, 568)
const PANEL_EDGE := 495
const PANEL_ORIGIN := Vector2i(16, 38)
const POSE_COUNT := 6
const SECONDS_PER_POSE := 0.96
const REVIEW_FPS := 25
const FRAMES_PER_POSE := 24
const HEADINGS := ["East", "East", "Southeast", "South", "South", "South"]

@onready var floor_sprite: Sprite2D = $Floor
@onready var pose_sprite: Sprite2D = $Pose
@onready var motion = $Motion
@onready var caption: Label = $Caption
var playing := true
var index := 0
var _held_seconds := 0.0
var _awaiting_first_tick := true
var _frames: Array[AtlasTexture] = []
var _plates: Array[AtlasTexture] = []

func _ready() -> void:
	var window := get_window()
	window.content_scale_size = CANVAS
	if window.size.x < CANVAS.x or window.size.y < CANVAS.y:
		window.size = CANVAS
	for frame in range(POSE_COUNT):
		var region := Rect2(frame % 3 * PANEL_EDGE, floori(frame / 3.0) * PANEL_EDGE,
			PANEL_EDGE, PANEL_EDGE)
		_frames.append(_atlas_cell(CELLS, region))
		_plates.append(_atlas_cell(FLOOR, region))
	motion.configure(FLOOR, CELLS)
	seek(0)

func _atlas_cell(atlas: Texture2D, region: Rect2) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = atlas
	texture.region = region
	texture.filter_clip = true
	return texture

func _process(delta: float) -> void:
	# The first tick ends with the first visible pose. Time its hold from there.
	if _awaiting_first_tick:
		_awaiting_first_tick = false
		return
	if not playing:
		return
	_held_seconds += delta
	if _held_seconds + 0.000001 >= SECONDS_PER_POSE:
		var advance := floori((_held_seconds + 0.000001) / SECONDS_PER_POSE)
		var remainder := maxf(0.0, _held_seconds - advance * SECONDS_PER_POSE)
		seek(posmod(index + advance, POSE_COUNT))
		_held_seconds = remainder
		return
	_update_motion()

func _update_motion() -> void:
	if index < POSE_COUNT - 1 and _held_seconds > 0.0001:
		floor_sprite.hide()
		pose_sprite.hide()
		motion.show()
		motion.tween_pair(index, smoothstep(0.0, 1.0, _held_seconds / SECONDS_PER_POSE))

func _step_frame(direction: int) -> void:
	playing = false
	var frame := index * FRAMES_PER_POSE + roundi(_held_seconds * REVIEW_FPS)
	frame = posmod(frame + direction, POSE_COUNT * FRAMES_PER_POSE)
	seek(floori(float(frame) / FRAMES_PER_POSE))
	_held_seconds = float(frame % FRAMES_PER_POSE) / REVIEW_FPS
	_update_motion()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_SPACE:
			playing = not playing
		KEY_LEFT:
			_step_frame(-1)
		KEY_RIGHT:
			_step_frame(1)
		KEY_R:
			seek(0)
			_awaiting_first_tick = true
			playing = true
		_:
			return
	get_viewport().set_input_as_handled()

func seek(frame: int) -> void:
	index = clampi(frame, 0, POSE_COUNT - 1)
	_held_seconds = 0.0
	motion.hide()
	floor_sprite.show()
	pose_sprite.show()
	floor_sprite.texture = _plates[index]
	pose_sprite.texture = _frames[index]
	caption.text = "Pose %d / %d   %s" % [index + 1, POSE_COUNT, HEADINGS[index]]

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(CANVAS)), Color("322322"))
