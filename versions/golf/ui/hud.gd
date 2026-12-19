extends Node2D

const Motion = preload("res://presentation/motion.gd")
const Icons = preload("res://ui/icons/icons.gd")
const Biomes = preload("res://presentation/biomes.gd")
var ink: Color
var panel: Color
var soft: Color
var accent_color: Color
# Shared menu type scale, shape and surface hierarchy.
const TITLE := 28
const HEADING := 21
const BODY := 16
const DETAIL := 14
const CONTROL_RADIUS := 14
const SURFACE_RADIUS := 24
const MENU_WIDTH := 400.0
const MODAL_MARGIN := 24.0
const MODAL_PADDING := 18.0
const ROSE := Color("#ff8c91")
const WHITE := Color("#f6f7ed")
const Languages = preload("res://localization/languages.gd")
const CJK = {
	"ja": preload("res://localization/fonts/ja.otf"),
	"ko": preload("res://localization/fonts/ko.otf"),
	"zh_CN": preload("res://localization/fonts/zh_CN.otf")
}
var font := FontVariation.new()
var bold := FontVariation.new()
var game
var motion := preload("res://ui/menu_motion.gd").new()
var result := preload("res://ui/result.gd").new()
var sky := ColorRect.new()
var backdrop := ColorRect.new()
var landing := preload("res://ui/landing.gd").new()
var minimap := preload("res://ui/minimap.gd").new()
var hits := {}
var settings_area := Rect2()
var settings_offset := 0.0
var scroll_limit := 0.0
var scroll_owner := -1
var _scroll_origin := Vector2.ZERO
var _scroll_start := 0.0
var _scroll_tap := ""
var bounds := Vector2.ZERO
var area := Rect2()
var arrows := {}
var arrow_footer := 0
var compact := false
var portrait := false
const RADIUS = preload("res://input/steering.gd").RADIUS
const STICK_BOTTOM_MARGIN := 20.0
const GRIP_TIME := Motion.FEEDBACK
var grip_offset := Vector2.ZERO
var _grip_start := Vector2.ZERO
var _grip_key := Vector2.ZERO
var _grip_elapsed := GRIP_TIME
var pointer_position := Vector2(-1,-1)
var hover: Vector2:
	get: return pointer_position-motion.offset
	set(value): pointer_position = value
var cards := {}
var _toggles := {}

const NEUTRAL := {
	"background": Color("#101612"),
	"panel": Color("#242d27"), "soft": Color("#b7c1af"), "snake": Color("#c9e6a3")
}

func apply_biome(id: String) -> void:
	var style: Dictionary = Biomes.DATA[id] if not id.is_empty() else NEUTRAL
	ink = style.background
	panel = style.panel
	soft = style.soft
	accent_color = style.snake
	RenderingServer.set_default_clear_color(ink)
	queue_redraw()

func _ready() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sky.show_behind_parent = true
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.material = ShaderMaterial.new()
	sky.material.shader = preload("res://ui/brand/sky.gdshader")
	sky.material.set_shader_parameter("worlds",preload("res://ui/brand/worlds.png"))
	add_child(sky)
	add_child(landing)
	add_child(minimap)
	backdrop.hide()
	backdrop.show_behind_parent = true
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.material = ShaderMaterial.new()
	backdrop.material.shader = preload("res://ui/overlay.gdshader")
	add_child(backdrop)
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

func studio() -> bool:
	return bounds.x >= 800 and bounds.y >= 560 and bounds.x >= bounds.y * 1.25

func portrait_footer() -> int:
	return 142 if game.profile.values.controls == "swipe" else 196

func briefing_height(picker: bool) -> float:
	return (168 if picker else 142) + 2*MODAL_PADDING

func layout(screen: Vector2, safe := Rect2(0,0,1,1)) -> Rect2:
	cancel_scroll()
	position = (screen*safe.position).round()
	var view := (screen*safe.end).round()-position
	var zoom := clampf(minf(view.x / 390, view.y / 360), .35, maxf(1, minf(view.y/840, view.x/840)))
	portrait = view.y > view.x * 1.32
	if portrait:
		zoom = minf(view.x / 390, view.y / 760)
	scale = Vector2.ONE * zoom
	# Rasterize glyphs at display resolution before the HUD transform scales them.
	# Whole-number buckets avoid rebuilding the font cache on every resize.
	get_viewport().oversampling_override = clampf(ceilf(zoom),1.0,4.0)
	bounds = view / zoom
	# Backgrounds extend under the system bars while controls stay inset.
	for layer in [sky,backdrop]:
		layer.position = -position / zoom
		layer.size = screen / zoom
	compact = bounds.y < 540
	var top := 58 if compact else 78
	var bottom := 56 if compact else (portrait_footer() if portrait else 96)
	if game.briefing:
		if bounds.x < 620:
			bottom = briefing_height(game.offer_pace()) + 12 + (MODAL_MARGIN if portrait else 12)
		else:
			bottom = 100 if compact else 132
	var inset := 0 if portrait else 16
	area = Rect2(inset,top,bounds.x-2*inset,bounds.y-top-bottom)
	arrows.clear()
	arrow_footer = 0
	if game.profile.values.controls == "arrows" and not game.briefing:
		layout_arrows()
	return Rect2(position + area.position*zoom, area.size*zoom)

func layout_arrows() -> void:
	# Keep the pad outside the board, even on short landscape screens.
	var center := Vector2(bounds.x*.5, bounds.y-59-STICK_BOTTOM_MARGIN)
	if not portrait:
		if bounds.x >= 640:
			area.size.x -= 192
			center = Vector2(area.end.x+104,area.end.y-64)
		else:
			arrow_footer = 76
			area.size.y -= arrow_footer
			for dir in [Vector2.LEFT, Vector2.DOWN, Vector2.UP, Vector2.RIGHT]:
				arrows[dir] = Rect2(bounds.x*.5-121+62*arrows.size(),bounds.y-54-STICK_BOTTOM_MARGIN,56,54)
			return
	for dir in Icons.DIRECTIONS:
		var offset := Vector2(dir.x*62, -31 if dir == Vector2.UP else 31)
		arrows[dir] = Rect2(center+offset-Vector2.ONE*28,Vector2.ONE*56)

func arrow_at(point: Vector2) -> Vector2i:
	for dir in arrows:
		if arrows[dir].has_point(point/scale):
			return Vector2i(dir)
	return Vector2i.ZERO

func draw_arrows() -> void:
	var stick = game.steering
	var active := Vector2(stick.direction if stick.owner != -1 else stick.key_direction)
	for dir in arrows:
		var rect: Rect2 = arrows[dir]
		var fill := panel.lightened(.12) if rect.has_point(hover) else panel
		box(rect,accent_color if active == dir else fill,13)
		Icons.draw(self,Icons.DIRECTIONS[dir],rect.get_center(),30,ink if active == dir else accent_color)

func hit(point: Vector2) -> String:
	for id in hits:
		if hits[id].has_point(point / scale):
			return id
	return ""

func box(rect: Rect2, color: Color, radius: int = 14, transient := false) -> void:
	var key := [color, radius]
	if not cards.has(key):
		var style := StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(radius)
		# Interpolated colors are transient and rarely reused.
		if landing.blending() or transient:
			draw_style_box(style,rect)
			return
		cards[key] = style
	draw_style_box(cards[key],rect)

func fit_label(value: String, width: float, size: int, heavy := false) -> int:
	var f: Font = bold if heavy else font
	while size > 9 and f.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > width:
		size -= 1
	return size

func snap_text(point: Vector2) -> Vector2:
	return (point * scale).round() / scale

func label(value: String, rect: Rect2, size: int, color := WHITE, heavy := false, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var f: Font = bold if heavy else font
	size = fit_label(value,rect.size.x,size,heavy)
	var y := rect.get_center().y + (f.get_ascent(size)-f.get_descent(size))*.5
	draw_string(f,snap_text(Vector2(rect.position.x,y)),value,align,rect.size.x,size,color)

const ACTION_ICONS := {
	"pause": Icons.PAUSE, "levels": Icons.LEVELS, "home": Icons.HOME,
	"retry": Icons.RETRY, "language": Icons.LANGUAGE, "modes": Icons.MODES,
	"sound": Icons.SOUND, "motion": Icons.MOTION, "haptics": Icons.HAPTICS,
	"classic_follow": Icons.CAMERA, "settings": Icons.SETTINGS,
}

func divider(from: Vector2, width: float, tint: Color = soft) -> void:
	draw_line(from, from + Vector2(width,0), Color(tint,.18), 1.0)

func menu_width(limit := MENU_WIDTH, cell_inset := 0.0) -> float:
	return minf(limit,bounds.x-2*(MODAL_MARGIN+MODAL_PADDING-cell_inset))

func menu_surface(rect: Rect2) -> void:
	var vertical := clampf(minf(rect.position.y,bounds.y-rect.end.y)-5,0,MODAL_PADDING)
	var side := MODAL_PADDING
	var surface := rect.grow_individual(side,vertical,side,vertical)
	box(surface.grow(1),Color(soft,.16),SURFACE_RADIUS+1)
	box(surface,ink.lerp(panel,.38),SURFACE_RADIUS)

func action_surface(rect: Rect2, selected: bool, accent: Color = accent_color) -> void:
	if selected or rect.has_point(hover):
		var fill := accent if selected else Color(WHITE,.07)
		if selected and rect.has_point(hover):
			fill = fill.lightened(.12)
		box(rect,fill,mini(22,roundi(rect.size.y*.24)))

func button_face(id: String, rect: Rect2, fill: Color, interactive: bool) -> void:
	if interactive:
		hits[id] = rect
		if rect.has_point(hover):
			fill = fill.lerp(WHITE,.12)
	box(rect,fill,CONTROL_RADIUS)

func button(id: String, title: String, rect: Rect2, accent := false, symbol := -1) -> void:
	if accent:
		hits[id] = rect
		action_surface(rect,true)
	else:
		button_face(id,rect,Color(WHITE,.07),true)
	var tint := ink if accent else WHITE
	if symbol < 0:
		symbol = ACTION_ICONS.get(id,-1)
	if title.is_empty():
		Icons.draw(self,symbol,rect.get_center(),24,tint)
		return
	var text_rect := rect.grow(-6)
	if symbol >= 0:
		var center := Vector2(rect.position.x+22,rect.get_center().y)
		Icons.draw(self,symbol,center,20,ink if accent else soft)
		# Keep long translations clear of the leading icon.
		var text_width := bold.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
		var inset := clampf(text_rect.size.x-32-text_width,0,32)
		text_rect.position.x += 32
		text_rect.size.x -= 32 + inset
	label(title,text_rect,BODY,tint,true)

func pace_label(run) -> String:
	return format_pace(run.pace())

func format_pace(value: float) -> String:
	var speed := "%.2f×" % value
	if game.language in ["fr","it","de","es","pt_BR","pl","ru","tr"]:
		return speed.replace(".",",")
	return speed

func overlay_title(title: String, rect: Rect2) -> void:
	label(title,rect,TITLE,WHITE,true)

func _draw() -> void:
	if not game:
		return
	hits.clear()
	draw_set_transform(motion.offset)
	_paint()
	if motion.offset != Vector2.ZERO:
		for id in hits:
			hits[id].position += motion.offset

func _paint() -> void:
	sky.visible = game.at_home
	if game.at_home and game.menu != "home":
		sky.material.set_shader_parameter("show_mascot",false)
	landing.visible = game.menu == "home"
	var overlay: bool = not game.at_home and (game.menu != "" or (
		game.session.world.status != "playing" and result.elapsed >= result.DELAY))
	backdrop.visible = overlay
	backdrop.color = ink
	if game.at_home:
		if game.menu == "language":
			language_picker(bounds.x*.5)
		elif game.menu == "settings":
			settings(bounds.x*.5)
		else:
			landing.paint(self)
		return
	var run = game.session
	var w = run.world
	var span := minf(bounds.x-32, 880)
	var left := (bounds.x-span)/2
	var mid := bounds.x/2
	var y := 8 if compact else 16
	if not overlay:
		header(left,span,y,run)
	if game.menu != "":
		if game.menu == "language":
			language_picker(mid)
		elif game.menu == "modes":
			modes(mid)
		elif game.menu == "levels":
			selector(mid)
		elif game.menu == "settings":
			settings(mid)
		else:
			pause_menu(mid)
		return
	if w.status != "playing":
		hits.clear()
		if result.elapsed >= result.DELAY:
			result.paint(self)
		return
	if game.briefing:
		briefing_card()
		return
	var foot := bounds.y - (portrait_footer() if portrait else (50 if compact else 78))
	foot -= arrow_footer
	var line := Rect2(left,foot,span,42)
	if game.developer:
		game.inspector.details(self, line, run)
	else:
		var instruction := steering_hint()
		if w.classic:
			if compact and run.started:
				instruction = tr("Length %d") % w.body.size() + "    /    " + pace_label(run)
			elif run.started:
				instruction = tr("Collect charges to grow") if game.campaign == "circuit" else tr("Eat fruit and keep growing")
		elif run.started:
			instruction = tr("Exit open") if w.exit_open() else tr("Exit locked")
			if not w.keys.is_empty():
				instruction += "    /    " + tr("Keys left  %d") % w.keys.size()
			elif w.level.get("require_food",false):
				instruction += "    /    " + (tr("Charges left  %d") if game.campaign == "circuit" else tr("Fruit left  %d")) % w.food.size()
			elif not w.doors.is_empty():
				instruction += "    /    " + (tr("Gate open") if w.door_open else tr("Gate closed"))
		var hint := tr("Collect charges to grow") if w.classic and game.campaign == "circuit" else tr(w.level.hint)
		if compact and w.classic and not run.started:
			instruction = hint + "   ·   " + instruction
		label(instruction,line,16,accent_color,true)
		if not compact:
			var help := tr("R   Retry      ·      Esc   Pause")
			if w.classic and not run.started:
				help = hint
			elif game.touch or portrait:
				help = tr("Keep moving until you reach the exit")
				if run.started:
					help = touch_hint()
			label(help,Rect2(left,foot+36,span,21),14,soft)
	if game.profile.values.controls == "arrows":
		draw_arrows()
	elif game.profile.values.controls == "joystick":
		draw_stick()
	elif not run.started and portrait:
		var phase := fmod(float(game.board.clock),Motion.POINTER)/Motion.POINTER if game.motion_enabled() else .4
		var center := Vector2(bounds.x*.5,foot+98)
		var opacity := smoothstep(.0,.1,phase)*(1.0-smoothstep(.78,.97,phase))
		draw_line(center-Vector2(36,0),center+Vector2(36,0),Color(soft,.45),4,true)
		draw_circle(center+Vector2(lerpf(-36,28,smoothstep(.1,.75,phase)),0),10,Color(accent_color,opacity),true,-1,true)
		chevron(center+Vector2(45,0),Vector2.RIGHT,accent_color)

func touch_hint() -> String:
	match game.profile.values.controls:
		"swipe": return tr("Swipe anywhere to steer")
		"arrows": return tr("Tap arrows to steer")
		_: return tr("Drag in the lower half to steer")

func steering_hint() -> String:
	return touch_hint() if game.touch else tr("Arrow keys or %s to steer") % game.keyboard.label()

# Resolve the icon and the highlighted cell together so random fruit and
# biome-specific rings match the artwork currently on the board.
func lesson(id: String) -> Array:
	var b = game.board
	var w = b.world
	match id:
		"fruit","classic","charges":
			var fruit: Vector2i = w.food.keys().filter(func(cell): return not w.shields.has(cell)).front()
			if id == "classic":
				return [fruit,b.fruit_marks[fruit],tr("Classic"),tr("Grow as long as you can. Speed builds with length.")]
			if id == "charges":
				return [fruit,b.fruit_marks[fruit],tr("Charge"),tr("Collect charges to grow")]
			return [fruit,b.fruit_marks[fruit],tr("Fruit"),tr("Each fruit adds one segment. Avoid your tail.")]
		"current":
			return [w.arrows.keys().front(),Biomes.CURRENT,tr("Current"),tr("Enter in the arrow’s direction.")]
		"bridge":
			return [w.bridges.keys().front(),Biomes.BRIDGE,tr("Bridge"),tr("The bridge only holds once.")]
		"shield":
			return [w.shields.keys().front(),Biomes.SHIELD,tr("Shield fruit"),tr("Shield fruit disables all spikes.")]
		"keys":
			return [w.keys.keys().front(),b.KEY,tr("Key"),tr("Find the key to unlock the exit.")]
		"rings":
			var ring: Vector2i = w.portals.keys().front()
			var letter: String = w.level.rows[ring.y][ring.x]
			var glyph: int = b.biome.portals[b.PORTAL_PAIRS.find(letter)]
			return [ring,glyph,tr("Portal"),tr("You leave the other ring facing the same way.")]
		"switch":
			return [w.switches.keys().front(),b.SWITCH,tr("Switch"),tr("Cross a switch once. It stays on.")]
		"plate":
			return [w.plates.keys().front(),b.PLATE,tr("Pressure plate"),tr("Keep all plates pressed to open the gate.")]
		"stone":
			var stone: Vector2i = w.stone_beside(w.plates)
			if stone == w.ABSENT:
				stone = w.boulders.keys().front()
			return [stone,b.ROCK,tr("Stone"),tr("Push a stone straight onto a plate to hold it down.")]
		"spikes":
			return [w.traps.keys().front(),b.ACTIVE,tr("Spikes"),tr("Each dot lasts one move. Clear your whole body before the spikes rise!")]
		"timer":
			return [w.timer_pads.keys().front(),Biomes.TIMER,tr("Timed gate"),tr("Step on the clock. Reach the gate before the count ends.")]
		"berry":
			return [w.berries.keys().front(),Biomes.SHRINK,tr("Shrink berry"),tr("Eat this berry to lose two tail segments.")]
		"beam":
			return [w.emitters.keys().front(),Biomes.EMITTER,tr("Electric barrier"),tr("Cross the switch to turn off the beam.")]
		"block_beam":
			return [w.emitters.keys().front(),Biomes.EMITTER,tr("Electric barrier"),tr("Push a stone into the beam to block it.")]
		"pulse":
			return [w.emitters.keys().front(),Biomes.EMITTER,tr("Electric barrier"),tr("Cross when the beam is off. Each dot is one move before it switches.")]
		"flow":
			return [w.flows.keys().front(),Biomes.FLOW,tr("Jet stream"),tr("Currents carry you and stones at 1.5× speed along the arrows.")]
		"ice":
			return [w.ice.keys().front(),Biomes.FROST,tr("Ice floor"),tr("You and stones slide straight. Queue a turn for the far side.")]
		"crossing":
			return [w.stone_beside(w.lava),b.ROCK,tr("Basalt crossing"),tr("Push a stone into lava. That tile stays safe until you retry.")]
		"lava":
			return [w.lava.keys().front(),Biomes.MAGMA,tr("Lava"),tr("Stay off the molten rock.")]
		"rockfall":
			return [game.board.rock_marker(),Biomes.ROLLER,tr("Rockfall"),tr("Cross behind the rolling boulder.")]
		"lever":
			return [w.handles.values().front(),Biomes.KNOB,tr("Rotary lever"),tr("Push the handle sideways into the target ring.")]
		"vent":
			return [w.vents.keys().front(),Biomes.VENT,tr("Eruption"),tr("Each dot is one move. Clear the vent with your whole body.")]
		"patrol":
			return [w.enemy,b.PATROL,tr("Patrol"),tr("The patrol can hit any part of your snake.")]
	return []

# Face centers in the 100-unit artwork (art/compose.py), excluding bases
# and shadows. The spike marker surrounds the safe tile and countdown.
const FACE_Y := {"plate":47, "stone":43, "crossing":43, "switch":47, "spikes":47}

func marker_center(cell: Vector2i, id: String) -> Vector2:
	var anchor := Vector2(.5, FACE_Y.get(id,50.0) / 100.0)
	return to_local(game.board.to_global(Vector2(cell) + anchor))

func point_to(cell: Vector2i, id: String, tint: Color) -> void:
	var unit: float = game.board.scale.x / scale.x
	var center := marker_center(cell,id)
	# Keep the anchor and arrow side fixed throughout the pulse.
	var pulse := 0.0 if game.board.reduced else .5-.5*cos(TAU*game.board.clock/Motion.POINTER)
	var rest := unit*.64
	var radius := rest + minf(unit*.06,2.0)*pulse
	draw_arc(center,radius,0,TAU,64,ink,6,true)
	draw_arc(center,radius,0,TAU,64,tint,3,true)
	var dir := Vector2.UP if center.y-area.position.y > rest+26 else Vector2.DOWN
	var tip := center + dir*(radius+5+5*pulse)
	var base := tip + dir*13
	draw_colored_polygon(PackedVector2Array([tip,base+Vector2.LEFT*9,base+Vector2.RIGHT*9]),tint)

func pace_picker(rect: Rect2) -> void:
	var caption := tr("Pace")
	var space := minf(rect.size.x*.32,bold.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+18)
	label(caption,Rect2(rect.position,Vector2(space-8,rect.size.y)),15,soft,true,HORIZONTAL_ALIGNMENT_LEFT)
	var track := Rect2(rect.position+Vector2(space,0),Vector2(rect.size.x-space,rect.size.y))
	box(track,ink,14)
	for i in 2:
		var active: bool = game.profile.values.relaxed == (i == 0)
		var segment := Rect2(track.position+Vector2(i*track.size.x*.5,0),Vector2(track.size.x*.5,track.size.y))
		hits["pace_relaxed" if i == 0 else "pace_normal"] = segment
		if active or segment.has_point(hover):
			box(segment.grow(-3),Color(accent_color,.22) if active else Color(WHITE,.07),11)
		label(tr("Relaxed") if i == 0 else tr("Normal"),segment.grow(-5),15,accent_color if active else soft,active)

func briefing_card() -> void:
	var run = game.session
	var b = game.board
	var w = run.world
	var narrow := bounds.x < 620
	var width := minf(bounds.x-2*MODAL_MARGIN,680)
	var picker: bool = game.offer_pace() and game.tips.is_empty()
	var height: float = briefing_height(picker) if narrow else (88 if compact else 106)
	var card_y := bounds.y-height-MODAL_MARGIN if portrait else area.end.y+(bounds.y-area.end.y-height)*.5
	var card := Rect2((bounds.x-width)*.5,card_y,width,height)
	var title := tr("Paused") if run.started else tr("Ready?")
	var body := tr("Relaxed runs at 70% speed.") if picker else steering_hint()
	if w.classic:
		body = tr("Collect charges to grow") if w.classic and game.campaign == "circuit" else tr(w.level.hint)
	var tint := accent_color
	var glyph := -1
	if not game.tips.is_empty():
		var id: String = game.tips.front()
		var info := lesson(id)
		if id in ["spikes","patrol","lava","vent","rockfall","beam","block_beam","pulse"]:
			tint = ROSE
		elif id in ["plate","stone","switch","crossing"]:
			tint = b.LILAC
		else:
			tint = b.GOLDEN
		point_to(info[0],id,tint)
		glyph = info[1]
		title = info[2]
		body = info[3]
	box(card.grow(1),Color(soft,.16),SURFACE_RADIUS+1)
	box(card,ink.lerp(panel,.65),SURFACE_RADIUS)
	var origin := card.position
	var inset := MODAL_PADDING if narrow else 14.0
	var icon := Rect2(origin+Vector2(inset,inset if narrow else (height-56)*.5),Vector2(56,56))
	box(icon,ink,16)
	if glyph >= 0:
		if glyph in [Biomes.CURRENT,Biomes.FLOW,Biomes.EMITTER]:
			var arrows: Dictionary = {Biomes.CURRENT:w.arrows,Biomes.FLOW:w.flows,Biomes.EMITTER:w.emitters}[glyph]
			draw_set_transform(icon.get_center(),Vector2(arrows.values().front()).angle())
			draw_texture_rect_region(b.Marks,Rect2(-25,-25,50,50),b._region(glyph))
			draw_set_transform(Vector2.ZERO)
		else:
			draw_texture_rect_region(b.Marks,icon.grow(-3),b._region(glyph))
	else:
		Icons.draw(self,Icons.PLAY,icon.get_center(),30,tint)
	var x := origin.x+inset+70
	var text_width: float = width-(70+2*inset if narrow else 246)
	if picker and not narrow:
		text_width -= 226
	var top: float = origin.y + (inset-2 if narrow else (height-72)*.5)
	var count: int = game.tip_count
	var pages: bool = count > 1 and not game.tips.is_empty()
	label(title,Rect2(x,top,text_width-(48 if pages else 0),26),19,tint,true,HORIZONTAL_ALIGNMENT_LEFT)
	if pages:
		label("%d / %d" % [count-game.tips.size()+1,count],Rect2(x+text_width-48,top,48,26),13,soft,true)
	var size := 15
	while size > 10 and font.get_multiline_string_size(body,HORIZONTAL_ALIGNMENT_LEFT,text_width,size).y > ((42 if picker else 66) if narrow else 44):
		size -= 1
	draw_multiline_string(font,snap_text(Vector2(x,top+30+font.get_ascent(size))),body,HORIZONTAL_ALIGNMENT_LEFT,text_width,size,-1,WHITE)
	if picker:
		if narrow:
			pace_picker(Rect2(origin.x+inset,origin.y+inset+70,width-2*inset,44))
		else:
			pace_picker(Rect2(card.end.x-370,card.get_center().y-22,214,44))
	var more: bool = not game.tips.is_empty()
	var caption := tr("Next") if more else (tr("Resume") if run.started else tr("Play"))
	var action := Rect2(origin.x+inset,card.end.y-inset-44,width-2*inset,44) if narrow else Rect2(card.end.x-142,card.get_center().y-23,126,46)
	button("advance_briefing",caption,action,true,Icons.RIGHT if more else Icons.PLAY)

func header(left: float, span: float, y: float, run) -> void:
	var w = run.world
	var classic: bool = w.classic
	# During the final move the toolbar is visible but no longer interactive.
	var interactive: bool = game.menu.is_empty() and w.status == "playing"
	var right := left + span
	for id in ["home" if game.briefing else "pause","retry","levels"]:
		if classic and id == "levels":
			continue
		var rect := Rect2(right-42,y,42,42)
		button_face(id,rect,panel,interactive)
		Icons.draw(self,ACTION_ICONS[id],rect.get_center(),24,WHITE)
		right -= 50
	var width := right-left-6
	if width < 80:
		return
	var info := Rect2(left-5,y-3,minf(width+5,380),48)
	if interactive:
		hits["run_info"] = info
		action_surface(info,false)
	if classic:
		var step := minf(116,width/3)
		var scores := [str(w.body.size()),str(game.profile.values.best_length),pace_label(run)]
		for i in 3:
			var x := left+i*step
			label([tr("LENGTH"),tr("BEST"),tr("SPEED")][i],Rect2(x,y-2,step-6,17),12,soft,true,HORIZONTAL_ALIGNMENT_LEFT)
			label(scores[i],Rect2(x,y+15,step-6,28),21,accent_color if i==0 else WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)
		return

	var top := y-3
	var size := 18 if compact else 22
	var prefix := "%02d  /" % [game.index+1]
	var lead := ceilf(bold.get_string_size(prefix,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)+10
	label(prefix,Rect2(left,top,lead,25),size,accent_color,true,HORIZONTAL_ALIGNMENT_LEFT)
	label(tr(w.level.title),Rect2(left+lead,top,width-lead,25),size,WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)
	var hint := tr(w.level.hint)
	if compact:
		label(hint,Rect2(left,top+24,width,20),13,soft,false,HORIZONTAL_ALIGNMENT_LEFT)
	else:
		var detail := 15
		while detail > 10 and font.get_multiline_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,width,detail).y > 36:
			detail -= 1
		draw_multiline_string(font,snap_text(Vector2(left,top+26+font.get_ascent(detail))),hint,HORIZONTAL_ALIGNMENT_LEFT,width,detail,-1,soft)

func modes(mid: float) -> void:
	var top := (bounds.y - 306)*.5
	var width := menu_width()
	var x := mid-width*.5
	menu_surface(Rect2(x,top,width,306))
	overlay_title(tr("Game mode"),Rect2(x,top,width,40))
	for i in 2:
		var classic := i == 1
		var id := "classic" if classic else "campaign"
		var card := Rect2(x,top+54+i*98,width,86)
		hits[id] = card
		var selected: bool = classic == game.select_classic
		action_surface(card,selected)
		var primary := ink if selected else WHITE
		var secondary := ink.lerp(accent_color,.18) if selected else soft
		var heading := tr("Classic") if classic else tr("Campaign")
		var detail := tr("Grow as long as you can. Speed builds with length.") if classic else tr(game.CAMPAIGNS[game.campaign])
		var score := tr("Best  %d") % game.profile.values.best_length if classic else campaign_progress()
		label(heading,Rect2(x+18,card.position.y+10,width-175,32),HEADING,primary,true,HORIZONTAL_ALIGNMENT_LEFT)
		label(score,Rect2(card.end.x-150,card.position.y+10,132,32),DETAIL,secondary,true,HORIZONTAL_ALIGNMENT_RIGHT)
		label(detail,Rect2(x+18,card.position.y+42,width-36,30),DETAIL,secondary,false,HORIZONTAL_ALIGNMENT_LEFT)
	button("close",tr("Back"),Rect2(mid-74,top+264,148,42),false,Icons.BACK)

func stick_center() -> Vector2:
	return Vector2(bounds.x * .5, bounds.y - RADIUS - STICK_BOTTOM_MARGIN) if portrait else Vector2.INF

# Only gate the initial touch. A captured thumb can still steer across the screen.
func can_start_stick(point: Vector2) -> bool:
	var pos := point / scale
	return (pos.y >= bounds.y * .5 and pos.y <= bounds.y - STICK_BOTTOM_MARGIN
			and pos.x >= RADIUS and pos.x <= bounds.x - RADIUS)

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
	if not game.motion_enabled() or game.menu != "" or game.session.world.status != "playing":
		_grip_elapsed = GRIP_TIME
	var t := _grip_elapsed / GRIP_TIME
	var next := _grip_start.lerp(target, Motion.settle(t)) if t < 1.0 else target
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
	draw_circle(c, RADIUS, Color(panel, .72), true, -1, true)
	draw_arc(c, RADIUS, 0, TAU, 64, Color(accent_color if held else soft, .48), 2, true)
	for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		if key != dir:
			var tint := accent_color if key == Vector2.ZERO and Vector2(stick.direction) == dir else Color(soft,.72)
			chevron(c + dir * 44, dir, tint)
	draw_circle(c + offset, 20, accent_color if held else Color(accent_color,.58), true, -1, true)
	if key != Vector2.ZERO:
		chevron(c + offset + key * 3, key, ink)

func chevron(tip: Vector2, dir: Vector2, tint: Color) -> void:
	Icons.draw(self,Icons.DIRECTIONS[dir],tip - dir * 3,24,tint)

func pause_menu(mid: float) -> void:
	var width := menu_width()
	var left := mid-width*.5
	var step := minf(51,bounds.y/4.3)
	var y := (bounds.y-(step*4-7))*.5
	var side := step-8
	menu_surface(Rect2(left,y,width,step*4-7))
	button("modes","",Rect2(left,y,side,side))
	if not game.session.world.classic:
		button("levels","",Rect2(left+width-side,y,side,side))
	overlay_title(tr("Paused"),Rect2(mid-92,y,184,step))
	y += step
	var height := step-7
	button("settings",tr("Settings"),Rect2(left,y,width,height))
	Icons.draw(self,Icons.RIGHT,Vector2(left+width-22,y+height*.5),18,soft)
	y += step
	button("home",tr("Home"),Rect2(left,y,width*.5-5,height))
	button("retry",tr("Restart"),Rect2(mid+5,y,width*.5-5,height))
	button("close",tr("Resume"),Rect2(left,y+step,width,height),true,Icons.PLAY)

# Retarget from the current thumb position, even on a second tap mid-slide.
func advance_toggles(delta: float) -> void:
	if game.menu != "settings" or not game.motion_enabled():
		if not _toggles.is_empty():
			_toggles.clear()
			queue_redraw()
		return
	for id in _toggles:
		var target := 1.0 if game.profile.values[id] else 0.0
		if _toggles[id] != target:
			_toggles[id] = move_toward(_toggles[id],target,delta/Motion.FEEDBACK)
			queue_redraw()

func preference(id: String, title: String, rect: Rect2, value := "") -> void:
	hits[id] = rect
	if rect.has_point(hover):
		box(rect,Color(WHITE,.065),CONTROL_RADIUS)
	var y := rect.get_center().y
	var right := rect.end.x-12
	var end := right-60
	if value.is_empty():
		var on: bool = game.profile.values[id]
		if id == "motion":
			on = not on
		var h := minf(24,rect.size.y-3)
		var w := h*1.78
		var amount := 1.0 if on else 0.0
		if id != "motion" and game.motion_enabled():
			amount = smoothstep(0,1,_toggles.get_or_add(id,amount))
		var track := Rect2(right-w,y-h*.5,w,h)
		box(track,Color(soft,.27),ceili(h*.5))
		if amount > 0:
			box(track,Color(accent_color,amount),ceili(h*.5),amount < 1.0)
		draw_circle(Vector2(lerpf(right-w+h*.5,right-h*.5,amount),y),h*.37,WHITE.lerp(ink,amount),true,-1,true)
	else:
		var width := minf(rect.size.x*.43,font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,DETAIL).x+3)
		end = right-width-34
		label(value,Rect2(end+12,rect.position.y,width,rect.size.y),DETAIL,soft,false,HORIZONTAL_ALIGNMENT_RIGHT)
		Icons.draw(self,Icons.RIGHT,Vector2(right-5,y),16,soft)
	label(title,Rect2(rect.position.x+12,rect.position.y,end-rect.position.x-12,rect.size.y),BODY,WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)
	divider(Vector2(rect.position.x+12,rect.end.y+2),rect.size.x-24)

func cancel_scroll() -> void:
	scroll_owner = -1
	_scroll_tap = ""

func scroll_by(amount: float) -> void:
	settings_offset = clampf(settings_offset+amount,0.0,scroll_limit)
	queue_redraw()

func scroll_drag(point: Vector2) -> void:
	var delta := (_scroll_origin-point)/scale
	if delta.length() > 7:
		_scroll_tap = ""
	if _scroll_tap.is_empty():
		scroll_by(_scroll_start+delta.y-settings_offset)

# Defer a tap until release when a drag could scroll the list.
func scroll_pointer(id: int, point: Vector2, pressed: bool) -> bool:
	if scroll_owner != -1:
		if id == scroll_owner and not pressed:
			scroll_drag(point)
			var target := _scroll_tap
			cancel_scroll()
			if not target.is_empty() and hit(point) == target:
				game.action(target)
		return true
	if not pressed or scroll_limit <= 0 or not settings_area.has_point(point/scale-motion.offset):
		return false
	scroll_owner = id
	_scroll_origin = point
	_scroll_start = settings_offset
	_scroll_tap = hit(point)
	return true

func settings(mid: float) -> void:
	var prefs: Dictionary = game.profile.values
	var controls: String = {"arrows":tr("Arrows"),"joystick":tr("Joystick"),"swipe":tr("Swipe")}[prefs.controls]
	var follow := tr("Follow snake")
	var full := tr("Full map")
	var groups := [
		[tr("Gameplay"), [
			["pace",tr("Campaign pace"),tr("Relaxed") if prefs.relaxed else tr("Normal")],
			["controls",tr("Controls"),controls],
			["campaign_follow",tr("Campaign camera"),follow if prefs.campaign_follow else full],
			["classic_follow",tr("Classic camera"),follow if prefs.classic_follow else full],
			["tutorial",tr("Tutorial"),""]]],
		[tr("Accessibility"), [
			["motion",tr("Reduced motion"),""],
			["colorblind",tr("Colorblind mode"),""]]],
		[tr("General"), [
			["sound",tr("Sound"),""],
			["haptics",tr("Haptics"),""],
			["language",tr("Language"),Languages.NAMES[game.language]]]]
	]
	var step := clampf(ceilf(46.0/scale.x)+4,50,64)
	var heading := 38.0
	var content := groups.size()*heading
	for group in groups:
		content += group[1].size()*step
	var width := menu_width()
	var height := minf(content+116,bounds.y-2*(MODAL_MARGIN+MODAL_PADDING))
	var frame := Rect2(mid-width*.5,(bounds.y-height)*.5,width,height)
	var x := frame.position.x
	menu_surface(frame)
	settings_area = Rect2(x,frame.position.y+54,width,height-116)
	scroll_limit = maxf(0,content-settings_area.size.y)
	settings_offset = clampf(settings_offset,0,scroll_limit)
	var y := settings_area.position.y-settings_offset
	for group in groups:
		var section := Rect2(x+12,y+4,width-24,heading-4)
		if section.intersects(settings_area):
			label(group[0],section,DETAIL,accent_color,true,HORIZONTAL_ALIGNMENT_LEFT)
		y += heading
		for row in group[1]:
			var rect := Rect2(x,y,width,step-4)
			if rect.intersects(settings_area):
				preference(row[0],row[1],rect,row[2])
				hits[row[0]] = rect.intersection(settings_area)
			y += step
	# Mask partial rows at the pinned title and Back button.
	var fill := ink.lerp(panel,.38)
	draw_rect(Rect2(x,frame.position.y,width,54),fill)
	draw_rect(Rect2(x,settings_area.end.y,width,62),fill)
	if scroll_limit > 0:
		var track := settings_area.size.y
		var thumb := track*track/content
		var top := settings_area.position.y + (track-thumb)*settings_offset/scroll_limit
		box(Rect2(frame.end.x-3,top,3,thumb),Color(soft,.55),2)
	overlay_title(tr("Settings"),Rect2(x,frame.position.y,width,50))
	button("home" if game.at_home else "pause",tr("Back"),Rect2(x,frame.end.y-48,width,48),true,Icons.BACK)

func language_columns() -> int:
	return 3 if compact and bounds.x > 530 else 2

func language_picker(mid: float) -> void:
	var codes := Languages.NAMES.keys()
	var cols := language_columns()
	var rows := ceili(float(codes.size()) / cols)
	var step := minf(54,(bounds.y - 54)/(rows+2))
	var width := menu_width(186.0*cols,4)/cols
	var y := (bounds.y - step*(rows+2) - 38)*.5
	menu_surface(Rect2(mid-width*cols*.5+4,y,width*cols-8,step*(rows+2)+38))
	overlay_title(tr("Language"),Rect2(mid-150,y,300,40))
	y += 44
	button("locale/",tr("Automatic"),Rect2(mid-width*cols*.5+4,y,width*cols-8,step-6),game.language_index==0)
	y += step
	for i in codes.size():
		var x := mid-cols*width*.5+(i%cols)*width
		var top := y+floorf(float(i)/cols)*step
		button("locale/"+codes[i],Languages.NAMES[codes[i]],Rect2(x+4,top,width-8,step-6),game.language_index==i+1)
	button("language_back",tr("Back"),Rect2(mid-74,y+rows*step,148,step-6),false,Icons.BACK)

func campaign_progress(id := "") -> String:
	if id.is_empty():
		id = game.campaign
	return tr("%d / %d cleared") % [game.cleared(id), game.campaigns[id].size()]

func level_card(index: int, rect: Rect2) -> void:
	var level = game.levels[index]
	var cleared: bool = level.title in game.profile.values.complete
	var active: bool = game.index == index
	button_face(str(index),rect,accent_color if active else Color(WHITE,.065),true)
	var center := Vector2(rect.end.x-16,rect.get_center().y)
	var state := ink if active else (accent_color if cleared else soft)
	Icons.draw(self,Icons.CHECK if cleared else Icons.CIRCLE,center,19,state)
	var pos := rect.position
	label("%02d" % (index+1),Rect2(pos.x+3,pos.y,23,rect.size.y),13,state,true)
	label(tr(level.title),Rect2(pos.x+29,pos.y,rect.size.x-58,rect.size.y),BODY,ink if active else WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)

func selector(mid: float) -> void:
	var cols := 4 if compact and bounds.x > 570 else 2
	var rows := ceili(float(game.levels.size())/cols)
	var h := minf(61,(bounds.y-126)/rows)
	var width := menu_width(230.0*cols,5)/cols
	var start := (bounds.y-rows*h-110)*.5
	menu_surface(Rect2(mid-width*cols*.5+5,start,width*cols-10,rows*h+110))
	overlay_title(tr("Choose a level"),Rect2(mid-width*cols*.5,start,width*cols,34))
	label(tr(game.CAMPAIGNS[game.campaign]) + "   ·   " + campaign_progress(),Rect2(mid-150,start+34,300,22),14,accent_color,true)
	for i in game.levels.size():
		var x: float = mid-cols*width*.5+(i%cols)*width
		var y := start+66+floorf(float(i)/cols)*h
		level_card(i,Rect2(x+5,y,width-10,h-8))
	button("close",tr("Back"),Rect2(mid-74,start+70+rows*h,148,40),false,Icons.BACK)
