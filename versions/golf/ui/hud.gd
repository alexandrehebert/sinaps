extends Node2D

const INK := Color("#0b1424")
const PANEL := Color("#1b2a40")
const SOFT := Color("#acbed5")
const MINT := preload("res://presentation/snake.gd").MINT
const SETTING_SEPARATOR := "   ·   "
const ROSE := Color("#ff8c91")
const WHITE := Color("#f1f6ff")
const Languages = preload("res://localization/languages.gd")
const CJK = {
	"ja": preload("res://localization/fonts/ja.otf"),
	"ko": preload("res://localization/fonts/ko.otf"),
	"zh_CN": preload("res://localization/fonts/zh_CN.otf")
}
var font := FontVariation.new()
var bold := FontVariation.new()
var game
var result := preload("res://ui/result.gd").new()
var landing := preload("res://ui/landing.gd").new()
var hits := {}
var bounds := Vector2.ZERO
var area := Rect2()
var compact := false
var portrait := false
const RADIUS = preload("res://input/steering.gd").RADIUS
const GRIP_TIME := .095
var grip_offset := Vector2.ZERO
var _grip_start := Vector2.ZERO
var _grip_key := Vector2.ZERO
var _grip_elapsed := GRIP_TIME
var hover := Vector2(-1,-1)
var cards := {}

func _ready() -> void:
	add_child(landing)
	update_fonts()

func update_fonts() -> void:
	var extra: Array[Font] = []
	for code in CJK:
		if code == game.language:
			extra.push_front(CJK[code])
		else:
			extra.append(CJK[code])
	font.base_font = ThemeDB.fallback_font
	font.fallbacks = extra
	bold.base_font = ThemeDB.fallback_font
	bold.fallbacks = extra
	bold.variation_embolden = .55

func layout(view: Vector2) -> Rect2:
	var zoom := clampf(minf(view.x / 390, view.y / 360), .35, maxf(1, minf(view.y/840, view.x/840)))
	portrait = view.y > view.x * 1.32
	if portrait:
		zoom = minf(view.x / 390, view.y / 760)
	scale = Vector2.ONE * zoom
	bounds = view / zoom
	compact = bounds.y < 540
	var top := 58 if compact else 126
	var bottom := 56 if compact else (196 if portrait else 96)
	var inset := 0 if portrait else 16
	area = Rect2(inset,top,bounds.x-2*inset,bounds.y-top-bottom)
	return Rect2(area.position*zoom, area.size*zoom)

func hit(point: Vector2) -> String:
	for id in hits:
		if hits[id].has_point(point / scale):
			return id
	return ""

func box(rect: Rect2, color: Color, radius: int = 14) -> void:
	var key := [color, radius]
	if not cards.has(key):
		var style := StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(radius)
		cards[key] = style
	draw_style_box(cards[key],rect)

func label(value: String, rect: Rect2, size: int, color := WHITE, heavy := false, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var f: Font = bold if heavy else font
	while size > 9 and f.get_string_size(value,align,-1,size).x > rect.size.x:
		size -= 1
	var y := rect.get_center().y + (f.get_ascent(size)-f.get_descent(size))*.5
	draw_string(f,Vector2(rect.position.x,y).round(),value,align,rect.size.x,size,color)

func button(id: String, title: String, rect: Rect2, accent := false) -> void:
	hits[id] = rect
	var fill := MINT if accent else PANEL
	box(rect, fill.lightened(.12) if rect.has_point(hover) else fill, 13)
	var c := rect.get_center()
	if id == "pause" and title == "":
		for x in [-6,2]:
			box(Rect2(c.x+x,c.y-8,4,16),WHITE,2)
	elif id == "home" and title == "":
		var house := PackedVector2Array([Vector2(-10,-1),Vector2(0,-10),Vector2(10,-1),
			Vector2(8,-1),Vector2(8,9),Vector2(3,9),Vector2(3,2),Vector2(-3,2),
			Vector2(-3,9),Vector2(-8,9),Vector2(-8,-1)])
		for i in house.size():
			house[i] += c
		draw_colored_polygon(house,WHITE)
		draw_polyline(PackedVector2Array([house[0],house[1],house[2]]),WHITE,1.5,true)
	elif id == "retry" and title == "":
		draw_arc(c,8,-PI*.55,PI,30,WHITE,2.2,true)
		draw_polyline(PackedVector2Array([c+Vector2(-12,0),c+Vector2(-8,-5),c+Vector2(-4,0)]),WHITE,2.2,true)
	elif id == "levels" and title == "":
		for x in [-8,2]:
			for y in [-8,2]:
				box(Rect2(c.x+x,c.y+y,6,6),WHITE,2)
	else:
		label(title,rect.grow(-6),15,INK if accent else WHITE,true)

func pace_label(run) -> String:
	var speed := "%.2f×" % run.pace()
	if game.language in ["fr","it","de","es","pt_BR","pl","ru","tr"]:
		return speed.replace(".",",")
	return speed

func overlay_title(title: String, rect: Rect2) -> void:
	label(title,rect,26,WHITE,true)

func overlay_backdrop() -> void:
	hits.clear()
	draw_rect(Rect2(Vector2.ZERO,bounds),Color(INK,.85))

func _draw() -> void:
	if not game:
		return
	hits.clear()
	landing.visible = game.menu == "home"
	if game.at_home:
		if game.menu == "language":
			overlay_backdrop()
			language_picker(bounds.x*.5)
		else:
			landing.paint(self)
		return
	var run = game.session
	var w = run.world
	var span := minf(bounds.x-32, 880)
	var left := (bounds.x-span)/2
	var mid := bounds.x/2
	var y := 8 if compact else 16
	header(left,span,y,run)
	if game.menu != "":
		overlay_backdrop()
		if game.menu == "language":
			language_picker(mid)
		elif game.menu == "modes":
			modes(mid)
		elif game.menu == "levels":
			selector(mid)
		else:
			settings(mid)
		return
	if w.status != "playing":
		hits.clear()
		if result.elapsed >= result.DELAY:
			overlay_backdrop()
			result.paint(self)
		return
	var foot := bounds.y - (196 if portrait else (50 if compact else 78))
	var line := Rect2(left,foot,span,42)
	if game.developer:
		game.inspector.details(self, line, run)
	else:
		var instruction := tr("Drag anywhere to steer") if game.touch else tr("Arrow keys or %s to steer") % game.keyboard.label()
		if w.classic:
			if compact and run.started:
				instruction = tr("Length %d") % w.body.size() + "    /    " + pace_label(run)
			elif run.started:
				instruction = tr("Eat fruit and keep growing")
		elif run.started:
			instruction = tr("Exit open") if w.exit_open() else tr("Exit locked")
			if not w.keys.is_empty():
				instruction += "    /    " + tr("Keys left  %d") % w.keys.size()
			elif w.level.get("require_food",false):
				instruction += "    /    " + tr("Fruit left  %d") % w.food.size()
			elif not w.doors.is_empty():
				instruction += "    /    " + (tr("Gate open") if w.door_open else tr("Gate closed"))
		if compact and not run.started:
			instruction = tr(w.level.hint) + "   ·   " + instruction
		label(instruction,line,16,MINT,true)
		if not compact:
			var help := tr("R   Retry      ·      Esc   Pause")
			if w.classic and not run.started:
				help = tr(w.level.hint)
			elif game.touch or portrait:
				help = tr("Keep moving until you reach the exit") if not run.started else tr("Drag anywhere to turn")
			label(help,Rect2(left,foot+36,span,21),13,SOFT)
	draw_stick()

func header(left: float, span: float, y: float, run) -> void:
	var w = run.world
	var classic: bool = w.classic
	var wide := span >= 440
	var mode_x := left
	if not compact:
		draw_texture_rect(preload("res://ui/brand/splash.png"),Rect2(left-3,y+6,30,30),false)
		mode_x += 36
		if wide:
			label("S I N A P S",Rect2(left+34,y,104,42),17,WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)
			mode_x = left + span - (218 if classic else 268)
	var picker := Rect2(mode_x,y,118,42)
	hits["modes"] = picker
	box(picker,PANEL.lightened(.12) if picker.has_point(hover) else PANEL,13)
	label(tr("Classic") if classic else tr("Campaign"),Rect2(mode_x+4,y,86,42),15,WHITE,true)
	chevron(Vector2(mode_x+98,y+24),Vector2.DOWN,MINT)
	if not classic:
		button("levels","",Rect2(left+span-142,y,42,42))
	button("retry","",Rect2(left+span-92,y,42,42))
	button("pause","",Rect2(left+span-42,y,42,42))
	var title := "%02d   /   %s" % [game.index+1,tr(w.level.title)]
	if compact:
		if classic:
			label(tr("Best  %d") % game.profile.values.best_length,Rect2(left+124,y,span-222,42),16,MINT,true)
		else:
			label(title,Rect2(left+124,y,span-272,42),17,MINT,true)
		return
	if classic:
		var step := minf(140,span/3)
		var x := left + span*.5 - step*1.5
		var scores := [str(w.body.size()),str(game.profile.values.best_length),pace_label(run)]
		for i in 3:
			label([tr("LENGTH"),tr("BEST"),tr("SPEED")][i],Rect2(x+i*step,63,step,19),12,SOFT,true)
			label(scores[i],Rect2(x+i*step,82,step,34),23,MINT if i==0 else WHITE,true)
	else:
		label(title,Rect2(left,63,span,31),23,WHITE,true)
		label(tr(w.level.hint),Rect2(left,95,span,22),16,SOFT)

func modes(mid: float) -> void:
	var top := (bounds.y - 310)*.5
	var width := minf(bounds.x-36,400)
	var x := mid-width*.5
	overlay_title(tr("Game mode"),Rect2(x,top,width,40))
	for i in 2:
		var classic := i == 1
		var id := "classic" if classic else "campaign"
		var card := Rect2(x,top+54+i*98,width,86)
		hits[id] = card
		var selected: bool = classic == game.select_classic
		if selected:
			box(card.grow(2),MINT,18)
		box(card,PANEL.lightened(.08) if card.has_point(hover) else PANEL,16)
		var heading := tr("Classic") if classic else tr("Campaign")
		var detail := tr("Grow as long as you can. Speed builds with length.") if classic else tr("Solve the puzzles and reach each exit.")
		var score := tr("Best  %d") % game.profile.values.best_length if classic else campaign_progress()
		label(heading,Rect2(x+18,card.position.y+10,width-175,32),20,WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)
		label(score,Rect2(card.end.x-150,card.position.y+10,132,32),14,MINT,true,HORIZONTAL_ALIGNMENT_RIGHT)
		label(detail,Rect2(x+18,card.position.y+42,width-36,30),15,SOFT,false,HORIZONTAL_ALIGNMENT_LEFT)
	button("close",tr("Back"),Rect2(mid-74,top+264,148,42))

func stick_center() -> Vector2:
	return Vector2(bounds.x * .5, bounds.y - 74) if portrait else Vector2.INF

# Retarget from the displayed position even if the last slide is unfinished.
func update_grip(delta: float) -> void:
	var stick = game.steering
	var key := Vector2(stick.key_direction)
	if key != _grip_key:
		_grip_start = grip_offset
		_grip_key = key
		_grip_elapsed = 0.0
	var target := key * RADIUS * .52
	if key == Vector2.ZERO:
		target = stick.grip(RADIUS * scale.x) / scale
	_grip_elapsed = minf(GRIP_TIME, _grip_elapsed + delta)
	if not game.profile.values.motion or game.menu != "" or game.session.world.status != "playing":
		_grip_elapsed = GRIP_TIME
	var t := _grip_elapsed / GRIP_TIME
	var next := _grip_start.lerp(target, t * (2.0 - t)) if t < 1.0 else target
	if grip_offset != next:
		grip_offset = next
		queue_redraw()

func draw_stick() -> void:
	var stick = game.steering
	var pointer: bool = stick.owner != -1
	if not pointer and not portrait:
		return
	var c: Vector2 = stick.anchor / scale if pointer else stick_center()
	var key := Vector2(stick.key_direction)
	var held := pointer or key != Vector2.ZERO
	var offset := grip_offset
	draw_circle(c, RADIUS, Color(PANEL, .72), true, -1, true)
	draw_arc(c, RADIUS, 0, TAU, 64, Color(MINT if held else SOFT, .48), 2, true)
	for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		if key != dir:
			var tint := MINT if key == Vector2.ZERO and Vector2(stick.direction) == dir else Color(SOFT,.72)
			chevron(c + dir * 44, dir, tint)
	draw_circle(c + offset, 20, MINT if held else Color(MINT,.58), true, -1, true)
	if key != Vector2.ZERO:
		chevron(c + offset + key * 3, key, INK)

func chevron(tip: Vector2, dir: Vector2, tint: Color) -> void:
	var base := tip - dir * 5
	var side := dir.orthogonal() * 6
	draw_polyline(PackedVector2Array([base+side,tip,base-side]),tint,2.5,true)

func settings(mid: float) -> void:
	var step := minf(51,bounds.y/7.3)
	var y := (bounds.y-step*7)*.5
	var side := step-8
	button("home","",Rect2(mid-145,y+2,side,side))
	overlay_title(tr("Paused"),Rect2(mid-92,y,184,step))
	y += step
	var height := step-7
	for key in ["sound","motion","haptics"]:
		var title: String = {"sound":tr("Sound"),"motion":tr("Reduced motion"),"haptics":tr("Haptics")}[key]
		var enabled: bool = game.profile.values[key]
		if key == "motion":
			enabled = not enabled
		button(key,title+SETTING_SEPARATOR+(tr("On") if enabled else tr("Off")),Rect2(mid-145,y,290,height))
		y += step
	button("language",tr("Language")+SETTING_SEPARATOR+Languages.NAMES[game.language],Rect2(mid-145,y,290,height))
	y += step
	if game.session.world.classic:
		button("modes",tr("Game mode"),Rect2(mid-145,y,140,height))
	else:
		button("levels",tr("Levels"),Rect2(mid-145,y,140,height))
	button("retry",tr("Restart"),Rect2(mid+5,y,140,height))
	button("close",tr("Resume"),Rect2(mid-145,y+step,290,height),true)

func language_columns() -> int:
	return 3 if compact and bounds.x > 530 else 2

func language_picker(mid: float) -> void:
	var codes := Languages.NAMES.keys()
	var cols := language_columns()
	var rows := ceili(float(codes.size()) / cols)
	var step := minf(54,(bounds.y - 54)/(rows+2))
	var width := minf(186,(bounds.x-24)/cols)
	var y := (bounds.y - step*(rows+2) - 44)*.5
	overlay_title(tr("Language"),Rect2(mid-150,y,300,40))
	y += 44
	button("locale/",tr("Automatic"),Rect2(mid-width*cols*.5+4,y,width*cols-8,step-6),game.language_index==0)
	y += step
	for i in codes.size():
		var x := mid-cols*width*.5+(i%cols)*width
		var top := y+floorf(float(i)/cols)*step
		button("locale/"+codes[i],Languages.NAMES[codes[i]],Rect2(x+4,top,width-8,step-6),game.language_index==i+1)
	button("pause",tr("Back"),Rect2(mid-74,y+rows*step,148,step-6))

func campaign_progress() -> String:
	var count := 0
	for level in game.levels:
		if level.title in game.profile.values.complete:
			count += 1
	return tr("%d / %d cleared") % [count, game.levels.size()]

func level_card(index: int, rect: Rect2) -> void:
	var level = game.levels[index]
	var cleared: bool = level.title in game.profile.values.complete
	hits[str(index)] = rect
	var fill := Color("#163337") if cleared else PANEL
	if game.index == index:
		box(rect.grow(2),MINT,15)
	box(rect,fill.lightened(.09) if rect.has_point(hover) else fill,13)
	var center := Vector2(rect.end.x-19,rect.get_center().y)
	var green := Color("#68ed9e")
	if cleared:
		draw_circle(center,10,Color("#114d3b"),true,-1,true)
		var tick := PackedVector2Array([center+Vector2(-5,0),center+Vector2(-1,4),center+Vector2(6,-4)])
		draw_polyline(tick,green,2.7,true)
	else:
		draw_arc(center,8,0,TAU,32,Color("#8fa7c1"),1.8,true)
	var pos := rect.position
	label("%02d" % (index+1),Rect2(pos.x+5,pos.y,27,rect.size.y),13,SOFT,true)
	label(tr(level.title),Rect2(pos.x+36,pos.y,rect.size.x-70,rect.size.y),15,SOFT if cleared else WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)

func selector(mid: float) -> void:
	var cols := 4 if compact and bounds.x > 570 else 2
	var rows := ceili(float(game.levels.size())/cols)
	var h := minf(61,(bounds.y-126)/rows)
	var width := minf(230,(bounds.x-24)/cols)
	var start := (bounds.y-rows*h-116)*.5
	overlay_title(tr("Choose a level"),Rect2(mid-170,start,340,34))
	label(campaign_progress(),Rect2(mid-150,start+34,300,22),14,MINT,true)
	for i in game.levels.size():
		var x: float = mid-cols*width*.5+(i%cols)*width
		var y := start+66+floorf(float(i)/cols)*h
		level_card(i,Rect2(x+5,y,width-10,h-8))
	button("close",tr("Back"),Rect2(mid-74,start+70+rows*h,148,40))
