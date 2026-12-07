extends "res://game/sluice/play/sluice_map_ambience.gd"
## Vents and cinders use the same board coordinates as the scrolling lava.

const SMOKE := preload("res://game/sluice/art/biomes/volcanic-vent-smoke.png")
const GLOW := preload("res://game/sluice/art/biomes/volcanic-vent-glow.png")
const VENTS := [Vector2(254, 407), Vector2(748, 108), Vector2(1108, 347), Vector2(1122, 180),
	Vector2(1098, -53), Vector2(1318, 390), Vector2(1814, 370), Vector2(2113, -48)]
const HOT_EMBER := Color(1.0, 0.76, 0.33, 1.0)
const COOL_EMBER := Color(0.91, 0.26, 0.095, 1.0)

var _head := Vector2.ZERO
var _smoke: Array[Sprite2D] = []
var _glows: Array[Sprite2D] = []

@onready var _near: Node2D = $NearCinders
@onready var _mobile_web := OS.has_feature("foxtrot_mobile_web")


func _ready() -> void:
	var light := CanvasItemMaterial.new()
	light.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for index in VENTS.size():
		var glow := Sprite2D.new()
		glow.texture = GLOW
		glow.material = light
		glow.position = VENTS[index]
		glow.visible = not _in_chasm(index)
		add_child(glow)
		_glows.append(glow)
	for index in VENTS.size():
		var plume := Sprite2D.new()
		plume.texture = SMOKE
		plume.centered = false
		add_child(plume)
		_smoke.append(plume)
	_near.draw.connect(_draw_cinders.bind(_near, true))


func _in_chasm(index: int) -> bool:
	return index >= 2 and index <= 4


func _vent_period(index: int) -> float:
	return 5.2 + 0.61 * (index % 5)


func _vent_phase(index: int) -> float:
	var period := _vent_period(index)
	return fposmod(_elapsed + 1.1 + index * 1.37, period) / period


func _update_weather(head: Vector2) -> void:
	_head = head
	for index in VENTS.size():
		var vent: Vector2 = VENTS[index]
		var age := _vent_phase(index)
		var flare := smoothstep(0.0, 0.10, age) * (1.0 - smoothstep(0.13, 0.43, age))
		var flicker := (0.5 + 0.5 * sin(_elapsed * 10.0 + index * 1.36)) * flare
		_glows[index].modulate.a = 0.18 + 0.58 * flare + 0.16 * flicker
		var plume := _smoke[index]
		var rise := Vector2(39.0 * age + 8.0 * sin(TAU * age), -59.0 * age)
		plume.position = (vent + Vector2(-104.0, -216.0) + rise).round()
		var density := 0.97 if _in_chasm(index) else 0.75
		plume.modulate.a = pow(sin(PI * age), 1.42) * density
	queue_redraw()
	_near.queue_redraw()


func _draw() -> void:
	_draw_cinders(self, false)


func _draw_cinders(canvas: Node2D, foreground: bool) -> void:
	var view := Rect2(to_local(Vector2.ZERO), get_viewport_rect().size).grow(270.0)
	for index in VENTS.size():
		var vent: Vector2 = VENTS[index]
		if not view.has_point(vent):
			continue
		var count := 8 if foreground else 21
		if _mobile_web:
			count = 4 if foreground else 12
		var burst := _vent_phase(index) * _vent_period(index)
		for ember in count:
			var seed := index * 47 + ember + (143 if foreground else 0)
			var drift := fposmod(_elapsed * (0.24 + 0.029 * (seed % 7)) + seed * 0.618, 1.0)
			var plume_age := burst - (ember % 9) * 0.092
			var is_ejected := ember % 3 != 0 and plume_age > 0.0 and plume_age < 1.48
			var rise := plume_age / 1.48 if is_ejected else drift
			var lift := (129.0 + float((seed * 37) % 103)) * (1.26 if foreground else 1.0)
			var spread := float((seed * 71) % 103) - 51.0
			var x := 76.0 * rise + spread * (0.18 + 0.82 * rise) + 9.0 * sin(8.0 * rise + seed)
			var y := -lift * (1.34 * rise - 0.34 * rise * rise)
			var point := vent + Vector2(x, y)
			var color := HOT_EMBER.lerp(COOL_EMBER, rise * rise)
			var light := 0.86 if is_ejected else 0.33
			var eye_clearance := 1.0
			if foreground:
				eye_clearance = lerpf(0.3, 1.0, smoothstep(22.0, 70.0, point.distance_to(_head)))
			color.a = light * pow(sin(PI * rise), 0.8) * eye_clearance
			var width := 2 if foreground or seed % 3 == 0 else 1
			var tail := 3 + seed % 5 if is_ejected else 2 + seed % 3
			var snapped := point.round()
			canvas.draw_rect(Rect2(snapped, Vector2(width, tail)), color)
			if is_ejected and rise < 0.65:
				canvas.draw_rect(Rect2(snapped, Vector2(width, 2)), Color(1.0, 0.89, 0.56, color.a))
