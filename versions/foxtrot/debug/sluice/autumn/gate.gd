extends Node2D
## Lift the keyed shutter or slide the two ring-handled panels apart.
const Atlas := preload("res://debug/sluice/autumn/atlas.gd")
var LEFT := Atlas.get_piece("door-left")
var RIGHT := Atlas.get_piece("door-right")
const RECESS_DEPTH := 36
const GUIDE_MARGIN := 6.0
var session
var opened := -1
var passage: ImageTexture
var panel_shadow: Sprite2D
var shutter: AtlasTexture

func _ready() -> void:
	# Carry the shadow past the panel pivot so the soil shows through the sill.
	var width := LEFT.get_width()
	var height := LEFT.get_height()
	var light := Image.create(width * 2, height + 24, false, Image.FORMAT_RGBA8)
	for y in light.get_height():
		for x in width * 2:
			var side := absf(x + 0.5 - width)
			var radius := Vector2(side, minf(y - 46.0, 0.0)).length()
			if y < 46 and radius > 46.5:
				continue
			var depth := height - y
			var edge := smoothstep(36.0, 47.0, radius)
			var color := Color("#100d14").lerp(Color("#291817"), edge * 0.65)
			# The live floor continues beneath the arch. Only cast shadow here.
			color.a = smoothstep(-24.0, RECESS_DEPTH, depth + side * 0.10)
			if depth < 0:
				color.a *= 1.0 - smoothstep(36.0, 47.0, side)
			light.set_pixel(x, y, color)
	passage = ImageTexture.create_from_image(light)

static func install(game, scenery: Node2D, shadow: Sprite2D) -> void:
	game.get_node("Board/CourtExit/Door").hide()
	if game._painted_exit != null:
		game._painted_exit.hide()
	var gate = load("res://debug/sluice/autumn/gate.gd").new()
	gate.session = game.session
	gate.panel_shadow = shadow
	# Center the single light on the approach cell, outside the recess.
	game._floor_material.set_shader_parameter(&"exit_light_center",
		game.Session.cell_center(game.session.door_cell + Vector2i.DOWN))
	gate.position = Vector2((game.session.door_cell.x + 0.5) * 62, 0)
	scenery.add_child(gate)
	if game.session.key_cell != game.Session.NO_FRUIT:
		gate.shutter = Atlas.get_piece("door-keyed")
		# Use the same contact as the carried key's clipping plane. The original
		# shutter is hidden, so move its animated insertion sprite onto this gate.
		game._inserted_key.reparent(gate)
	# Clear the full arch even while the panels are closed.
	var opening := Rect2(gate.position - Vector2(gate.LEFT.get_width(), 0),
		Vector2(gate.LEFT.get_width() + gate.RIGHT.get_width(), 1))
	game._playable_boundary.setup(game.session, opening.grow(GUIDE_MARGIN))
	gate._process(0.0)

func _process(_delta: float) -> void:
	var travel := shutter.get_height() if shutter != null else LEFT.get_width()
	var amount := roundi(travel * session.door_opening_progress())
	if amount != opened:
		opened = amount
		# The closed panels cast a contact shadow. Clear it as they retract.
		panel_shadow.self_modulate.a = 1.0 - float(opened) / travel
		queue_redraw()

func _draw() -> void:
	if opened > 0:
		draw_texture(passage, Vector2(-LEFT.get_width(), -LEFT.get_height()))
	if shutter != null:
		_draw_shutter()
		return
	var width := LEFT.get_width() - opened
	if width <= 0:
		return
	var height := LEFT.get_height()
	if opened == 0:
		draw_texture(LEFT, Vector2(-width,-height))
		draw_texture(RIGHT, Vector2(0,-height))
		return
	# Clip moving panels to the stationary circular arch.
	for x in range(opened, LEFT.get_width()):
		var top := 46 if x >= 46 else ceili(46.0-sqrt(46.0*46.0-x*x))
		var column := Vector2(1,height-top)
		draw_texture_rect_region(RIGHT,Rect2(Vector2(x,top-height),column),
			Rect2(Vector2(x-opened,top),column))
		draw_texture_rect_region(LEFT,Rect2(Vector2(-x-1,top-height),column),
			Rect2(Vector2(LEFT.get_width()-1-x+opened,top),column))

func _draw_shutter() -> void:
	var height := shutter.get_height()
	var width := shutter.get_width()
	var remaining := height-opened
	if remaining <= 0:
		return
	if opened == 0:
		draw_texture(shutter,Vector2(-width/2,-height))
		return
	# One vertical translation for the whole slab, including the brass plate.
	# Clip only the curved part row by row. The lower rectangle is a single draw.
	var radius := width*0.5-0.5
	var spring := floori(radius)
	for y in mini(spring,remaining):
		var dy := spring-y
		var inset := ceili(radius-sqrt(radius*radius-dy*dy))
		var strip := Vector2(width-2*inset,1)
		draw_texture_rect_region(shutter,Rect2(Vector2(inset-width/2,y-height),strip),
			Rect2(Vector2(inset,y+opened),strip))
	if remaining > spring:
		var size := Vector2(width,remaining-spring)
		draw_texture_rect_region(shutter,Rect2(Vector2(-width/2,spring-height),size),
			Rect2(Vector2(0,spring+opened),size))
