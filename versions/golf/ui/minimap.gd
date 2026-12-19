extends Node2D
## Passive overlay pinned to the playfield, outside the steering UI.
const Motion = preload("res://presentation/motion.gd")
const PAD := 8.0
var lens := StyleBoxFlat.new()
var head := Vector2.ZERO
var rim := StyleBoxFlat.new()
var camera := Rect2()
var unit := 0.0

func _init() -> void:
	rim.set_corner_radius_all(14)
	rim.set_border_width_all(1)
	rim.shadow_color = Color(0,0,0,.24)
	rim.shadow_size = 5
	rim.shadow_offset = Vector2(0,2)
	lens.set_corner_radius_all(4)
	lens.set_border_width_all(1)
	hide()

func sync(follow: bool, delta: float) -> void:
	var hud = get_parent()
	var game = hud.game
	var board = game.board
	var w = board.world
	var cells := Vector2(w.width,w.height)
	var view: Vector2 = game.window_area.size / board.scale
	# Use the span, independent of edge padding as the camera moves.
	var was_visible := visible
	visible = follow and not game.briefing and game.menu.is_empty() and w.status == "playing" \
			and (cells.x > view.x or cells.y > view.y)
	if not visible:
		return
	camera = Rect2(-board.position / board.scale,view).intersection(Rect2(Vector2.ZERO,cells))
	var area: Rect2 = hud.area
	var limit := Vector2(minf(area.size.x*.25,148),minf(area.size.y*.18,100))
	unit = minf(limit.x/cells.x,limit.y/cells.y)
	var inset := 16.0 if hud.portrait else 8.0
	# Portrait hints wrap on the left. Use the gap below the toolbar on the right.
	var top := 66.0 if hud.portrait else area.position.y+8
	position = Vector2(area.end.x-inset-PAD-cells.x*unit,top+PAD).round()

	# Follow the rendered head without drawing a path across portal jumps.
	head = Vector2(w.body.front())
	var old := Vector2(board.previous.head)
	var entry = w.breaks.get(0)
	if w.body.size() == 1:
		entry = w.portals.get(w.body.front())
	if entry == null:
		head = old.lerp(head,board.t)
	elif board.t < .5 and old != head:
		head = old.lerp(Vector2(entry),board.t*2)
	head += Vector2.ONE*.5

	# Keep nearby play visible. Measure in HUD units, even on high-DPI phones.
	var panel := Rect2(position,cells*unit).grow(PAD)
	var cell_size: float = board.scale.x/hud.scale.x
	var player: Vector2 = area.position + (board.transform * head)/hud.scale
	var opacity := lerpf(.10,1.0,clearance(panel,player,cell_size))
	for cell in game.objective_hints.goals:
		var point: Vector2 = area.position + (board.transform * (Vector2(cell)+Vector2.ONE*.5))/hud.scale
		if area.has_point(point):
			opacity = minf(opacity,lerpf(.25,1.0,clearance(panel,point,cell_size*.6)))
	for group in game.objective_hints.groups:
		var point: Vector2 = area.position + group.point/hud.scale
		var strength := 1.0-clearance(panel,point,cell_size*.6)
		opacity = minf(opacity,1.0-.75*strength*group.fade)
	# Clear the player immediately. Ease back in when a goal disappears.
	if board.reduced or not was_visible:
		self_modulate.a = opacity
	else:
		self_modulate.a = minf(opacity,self_modulate.a+delta/Motion.RETURN)
	queue_redraw()

func clearance(panel: Rect2, point: Vector2, radius: float) -> float:
	var distance := point.distance_to(point.clamp(panel.position,panel.end))
	return smoothstep(.55,1.65,distance/radius)

func _draw() -> void:
	var hud = get_parent()
	var board = hud.game.board
	var w = board.world
	var size := Vector2(w.width,w.height)*unit
	var frame := Rect2(camera.position*unit,camera.size*unit)
	rim.bg_color = Color(hud.ink,.92)
	rim.border_color = Color(hud.soft,.40)
	draw_style_box(rim,Rect2(Vector2.ZERO,size).grow(PAD))
	lens.bg_color = Color(hud.soft,.13)
	lens.border_color = Color(hud.WHITE,.8)
	draw_rect(Rect2(Vector2.ZERO,size),Color(hud.soft,.07))
	draw_style_box(lens,frame)
	for cell in w.walls:
		draw_rect(Rect2(Vector2(cell)*unit,Vector2.ONE*unit),Color(hud.soft,.52))
	for cell in w.lava:
		draw_rect(Rect2(Vector2(cell)*unit,Vector2.ONE*unit),Color(hud.ROSE,.68))
	if not w.door_open:
		for cell in w.doors:
			draw_rect(Rect2(Vector2(cell)*unit,Vector2.ONE*unit),hud.soft)

	var goals: Dictionary = hud.game.objective_hints.goals
	for cell in goals:
		var point := (Vector2(cell)+Vector2.ONE*.5)*unit
		var tint: Color = hud.ROSE if goals[cell] == "fruit" else board.GOLDEN
		if goals[cell] == "exit":
			tint = board.MINT
		draw_circle(point,unit*.59,hud.ink,true,-1,true)
		draw_circle(point,unit*.43,tint,true,-1,true)
	# Share the board's curves, tail motion and separate strips at portals.
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*(unit/100.0))
	board.Snake.paint(self,w,board.previous,board.t,board.Snake.Eyes.HIDDEN,board.biome,0.0)
	draw_set_transform(Vector2.ZERO)
	draw_circle(head*unit,unit*.76,hud.ink,true,-1,true)
	draw_circle(head*unit,unit*.58,hud.WHITE,true,-1,true)
