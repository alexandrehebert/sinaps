extends Sprite2D
## The mascot is behind the HUD. Cards share its font, hit areas and colors.

const Motion = preload("res://presentation/motion.gd")
const Icons = preload("res://ui/icons/icons.gd")
const Biomes = preload("res://presentation/biomes.gd")
const WORDMARK := preload("res://ui/brand/wordmark.svg")
# The sky and mascot share these weights, including during interrupted fades.
const PALETTES := ["", "default", "forest", "circuit", "reef", "glacier", "volcano"]
var _weights := PackedFloat32Array()
var _target := -1
var _neutral_tab := "default"
var _accent: Color
var _ink: Color
var _soft: Color
var _panel: Color
var _fade: Tween
var _loader
var _reduced_motion
var _version := str(ProjectSettings.get_setting("application/config/version", ""))
var _idle_time := 0.0
var _motes := Node2D.new()

func _init() -> void:
	if OS.has_feature("web"):
		_reduced_motion = JavaScriptBridge.get_interface("window").matchMedia("(prefers-reduced-motion: reduce)")
		_loader = JavaScriptBridge.get_interface("sinapsLanding")
	_motes.show_behind_parent = true
	_motes.draw.connect(_draw_motes)
	add_child(_motes)
	texture = preload("res://ui/brand/mascot.jpg")
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var fade := ShaderMaterial.new()
	fade.shader = preload("res://ui/brand/mascot.gdshader")
	for id in Biomes.DATA:
		for key in ["background", "snake", "shade"]:
			fade.set_shader_parameter(id + "_" + key, Biomes.DATA[id][key])
	material = fade
	show_behind_parent = true
	visible = false

func prefers_reduced_motion() -> bool:
	return _reduced_motion != null and _reduced_motion.matches

func _process(delta: float) -> void:
	if not visible or not get_parent().game.motion_enabled():
		if _idle_time > 0.0:
			_idle_time = 0.0
			material.set_shader_parameter("pose",Vector4.ZERO)
			_set_scenery(Vector2.ZERO)
		return
	_idle_time += delta
	# Let the web loader settle before the first breath.
	var t := _idle_time - .8
	if t <= 0.0:
		return
	var phase := TAU * fmod(t, Motion.BREATH*2) / (Motion.BREATH*2)
	var breath := sin(phase * 2.0)
	var sway := sin(phase)
	var blink := Motion.blink(t,Motion.BREATH,1.9)
	var pose := Vector4(12.0*sway, -8.0*breath, .045*sway, blink)
	var strength := smoothstep(0.0,.6,t)
	material.set_shader_parameter("pose",pose*strength)
	_set_scenery(Vector2(t,strength))

func _set_scenery(idle: Vector2) -> void:
	get_parent().sky.material.set_shader_parameter("idle",idle)
	_motes.queue_redraw()

func _draw_motes() -> void:
	var t := _idle_time - .8
	if t <= 0.0:
		return
	var tint := _accent.lerp(Color.WHITE,.35)
	var span := float(texture.get_height())
	for i in 18:
		var depth := fmod(i*.618,1.0)
		var cycle := fmod(i*.41421356 + t/(12.0+9.0*depth),1.0)
		var x := lerpf(-.72,.47,depth) + .038*sin(t*.48+i)
		var point := Vector2(x, .155-.68*cycle)*span
		var radius := 1.8 + 2.2*fmod(i*.713,1.0)
		tint.a = .33*sin(PI*cycle)*smoothstep(0.0,1.8,t)
		_motes.draw_circle(point,radius,tint,true,-1,true)

func blending() -> bool:
	return _fade != null and _fade.is_running()

func _blend(amount: float, start: PackedFloat32Array, hud) -> void:
	var sky: ShaderMaterial = hud.sky.material
	var base := Color.BLACK
	_accent = Color(0,0,0,0)
	_ink = Color(0,0,0,0)
	_soft = Color(0,0,0,0)
	_panel = Color(0,0,0,0)
	for i in PALETTES.size():
		_weights[i] = lerpf(start[i], 1.0 if i == _target else 0.0, amount)
		var style: Dictionary = hud.NEUTRAL if i == 0 else Biomes.DATA[PALETTES[i]]
		_accent += style.snake * _weights[i]
		_ink += style.background * _weights[i]
		_soft += style.soft * _weights[i]
		_panel += style.panel * _weights[i]
		if i > 0:
			base += style.background * _weights[i]
	material.set_shader_parameter("weights", _weights)
	sky.set_shader_parameter("weights", _weights)
	sky.set_shader_parameter("base", base)
	if amount > 0.0 and hud.game.menu == "home":
		hud.queue_redraw()

func _preview(hud) -> void:
	var next := PALETTES.find(hud.game.preview)
	if next == 0:
		_neutral_tab = hud.game.home_target()
	var animate: bool = hud.game.motion_enabled() and not _weights.is_empty()
	if next == _target and (animate or _weights[next] == 1.0):
		return
	_target = next
	if _fade:
		_fade.kill()
	_weights.resize(PALETTES.size())
	var blend := _blend.bind(_weights.duplicate(), hud)
	if not animate:
		blend.call(1.0)
		return
	_fade = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_fade.tween_method(blend, 0.0, 1.0, Motion.PAGE)

func paint(hud) -> void:
	var game = hud.game
	_preview(hud)
	var size: Vector2 = hud.bounds
	var wide := size.y < 560 and size.x >= 660
	var center := size.x * .5
	var hero_x := size.x * .247 if wide else center
	var menu_x := size.x * .727 if wide else center
	var width := minf(420, size.x * .49 if wide else size.x - 40)
	var compact := size.y < 560
	var portrait: bool = hud.portrait
	var tab_height := 56.0 if portrait else 46.0
	var gap := 16.0 if portrait else (8.0 if compact else 10.0)
	var card_height := 86.0 if portrait else (66.0 if compact else 80.0)
	var battle_height := 56.0 if compact else 68.0
	var first_card := 74.0 if portrait else (54.0 if compact else 62.0)
	var footer_gap := 12.0 if portrait else 4.0
	var controls_height := first_card + 2*(card_height+gap) + battle_height + footer_gap + 42
	var height := clampf(size.y * .53 if wide else size.y - 528, 0, 280)
	var hero_top := (size.y-height-74)*.5 if wide else (size.y-height-474)*.5
	var card_top := (size.y-324)*.5 if wide else hero_top+height+94
	if portrait:
		# Center the complete stack. The loader receives this same final pose below.
		height = minf(228,size.y*.28)
		hero_top = (size.y-height-94-controls_height)*.5
		card_top = hero_top+height+94
	elif compact and not wide:
		card_top = size.y - 334
	# The desktop composition keeps the mascot and controls in a centered pair.
	var studio: bool = hud.studio()
	if studio:
		var spread := minf(300,size.x*.207)
		hero_x = size.x*.27
		menu_x = center + spread
		width = clampf(size.x*.41,360,440)
		height = minf(size.y*.57,spread*1.72)
		hero_top = size.y*.61 - height*.422/.59
		card_top = size.y*.5 - 152
		controls_height = 371 + 42
	card_top = minf(card_top, size.y-controls_height-30)
	var controls_end := card_top + controls_height
	var hint: bool = not studio and not wide and not game.touch and controls_end+54 <= size.y
	var credit_top := maxf(controls_end + (24 if hint else 0), size.y-44)
	_credit(hud, Rect2(0,credit_top,size.x,size.y-credit_top-6))
	# The snake fills the upper 59% of its source image.
	var art_height := height / .59
	visible = height > 24
	scale = Vector2.ONE * maxf(art_height,1) / texture.get_height()
	position = Vector2(hero_x, hero_top + art_height * .422) + hud.motion.offset
	var title_size := WORDMARK.get_size() * .5
	var title_y := hero_top+height+40 if visible else card_top*.5
	var title := Rect2(Vector2(hero_x,title_y) - title_size * .5, title_size)
	if studio:
		title = Rect2(menu_x-width*.5-7,card_top-101,320,320*WORDMARK.get_height()/WORDMARK.get_width())
	var sky: ShaderMaterial = hud.sky.material
	sky.set_shader_parameter("show_mascot",visible)
	sky.set_shader_parameter("side_by_side",wide or studio)
	sky.set_shader_parameter("portrait",size.y > size.x)
	sky.set_shader_parameter("home_world",PALETTES.find(_neutral_tab)-1)
	var screen: Vector2 = hud.sky.size
	var anchor: Vector2 = (position-hud.sky.position)/screen
	sky.set_shader_parameter("anchor",anchor)
	sky.set_shader_parameter("extent",Vector2.ONE * (art_height if visible else size.y*.5) / screen)
	hud.draw_texture_rect(WORDMARK,title,false,hud.WHITE)
	if _loader:
		# Send the actual Home layout in viewport fractions, independent of device DPI.
		var palette := ""
		if not game.preview.is_empty():
			var style: Dictionary = Biomes.DATA[game.preview]
			palette = JSON.stringify({"id": game.preview, "background": style.background.to_html(false),
					"shade": style.shade.to_html(false), "snake": style.snake.to_html(false)})
		var mark: Vector2 = (title.get_center()-hud.sky.position)/screen
		_loader.ready(anchor.x,anchor.y,art_height/screen.y,
				mark.y,title.size.x/screen.x,visible and game.motion_enabled(), palette, mark.x)
		_loader = null
	var left := menu_x-width*.5
	studio_tabs(hud,Rect2(left,card_top,width,tab_height))
	if studio:
		mode_card(hud,Rect2(left,card_top+70,width,94),false)
		mode_card(hud,Rect2(left,card_top+177,width,86),true)
		battle_card(hud,Rect2(left,card_top+275,width,76))
		footer(hud,menu_x,card_top+371,width)
		return
	var top := card_top + first_card
	for i in 2:
		mode_card(hud, Rect2(left,top,width,card_height), i == 1)
		top += card_height + gap
	battle_card(hud, Rect2(left,top,width,battle_height))
	var bottom := top + battle_height + footer_gap
	footer(hud,menu_x,bottom,width)
	if hint:
		hud.label(tr("Enter to play"),Rect2(20,bottom+42,size.x-40,24),14,_soft)

func _credit(hud, area: Rect2) -> void:
	var prefix := "Developed with "
	var build := "Dev" if _version.is_empty() else "Build " + _version
	var suffix := " by Axoune  ·  Golf  ·  " + build
	var font: Font = hud.font
	var size := 13
	var left := font.get_string_size(prefix,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var right := font.get_string_size(suffix,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var center := area.get_center() + Vector2((left-right)*.5,0)
	var tint := Color(_soft,.78)
	hud.label(prefix,Rect2(center.x-6-left,area.position.y,left,area.size.y),size,tint)
	hud.label(suffix,Rect2(center.x+6,area.position.y,right,area.size.y),size,tint)
	# Draw the heart independently of platform emoji fonts.
	var red := Color("#ff6868")
	for side in [-1,1]:
		hud.draw_circle(center+Vector2(side*2.25,-1.5),2.85,red,true,-1,true)
	hud.draw_colored_polygon(PackedVector2Array([center+Vector2(-4.6,0),center+Vector2(4.6,0),
			center+Vector2(0,4.7)]),red)

# Preview only. No hit target, selection outline or launch action.
func battle_card(hud, rect: Rect2) -> void:
	var tint := Color(_soft, .64)
	hud.divider(rect.position+Vector2(12,-5), rect.size.x-24,_soft)
	var center := rect.get_center()
	var icon := Vector2(rect.position.x+43,center.y)
	for side in [-1,1]:
		var point := icon + Vector2(side*10,-2)
		hud.draw_circle(point+Vector2(0,-3),3.5,tint,true,-1,true)
		var start := PI if side < 0 else PI*1.5
		hud.draw_arc(point+Vector2(0,9),5.5,start,start+PI*.5,12,tint,2.5,true)
	hud.draw_circle(icon+Vector2(0,-6),5,tint,true,-1,true)
	hud.draw_arc(icon+Vector2(0,10),7,PI,TAU,20,tint,2.5,true)
	var soon := tr("Coming soon")
	var badge_width := minf(116,hud.bold.get_string_size(soon,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+20)
	var badge := Rect2(rect.end.x-badge_width-14,center.y-13,badge_width,26)
	hud.box(badge,Color(hud.WHITE,.075),13)
	hud.label(soon,badge.grow(-4),12,_soft,true)
	var width := badge.position.x-rect.position.x-90
	hud.label(tr("Battle"),Rect2(rect.position.x+84,center.y-25,width,28),20,tint,true,HORIZONTAL_ALIGNMENT_LEFT)
	hud.label(tr("Online or offline"),Rect2(rect.position.x+84,center.y+2,width,21),14,tint,false,HORIZONTAL_ALIGNMENT_LEFT)

func footer(hud, menu_x: float, top: float, width: float) -> void:
	var language: String = hud.Languages.NAMES[hud.game.language]
	var half := minf(width*.5,168)
	if hud.studio():
		menu_x = menu_x - width*.5 + half - 29
	for id in ["language","settings"]:
		var button := Rect2(menu_x-half if id == "language" else menu_x,top,half,42)
		hud.hits[id] = button
		if button.has_point(hud.hover):
			hud.box(button,_panel,12)
		var caption := language if id == "language" else tr("Settings")
		var span := minf(half-42,hud.bold.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)
		var c := button.get_center() - Vector2(span*.5+4,0)
		Icons.draw(hud,Icons.LANGUAGE if id == "language" else Icons.SETTINGS,c,20,_soft)
		hud.label(caption,Rect2(c.x+18,c.y-20,span+1,40),15,_soft,true)

func mode_card(hud, rect: Rect2, classic: bool) -> void:
	var game = hud.game
	var selected: bool = game.select_classic == classic
	var id := "classic" if classic else "campaign"
	var accent: Color = _accent
	var heading_color: Color = _ink if selected else hud.WHITE
	hud.hits[id] = rect
	hud.action_surface(rect,selected,accent)
	var x := rect.position.x
	var y := rect.get_center().y - 43
	var icon := Vector2(x+43,y+43)
	var detail_color: Color = _ink.lerp(accent,.12) if selected else _soft
	Icons.draw(hud,Icons.APPLE if classic else Icons.LEVELS,icon,30,_ink if selected else accent)
	var heading := tr("Classic") if classic else tr("Campaign")
	var detail: String = tr("Best  %d") % game.profile.values.best_length if classic else hud.campaign_progress(game.home_target())
	var same: bool = classic or game.home_target() == game.campaign
	if same and game.session and game.session.world.classic == classic and game.session.started and game.session.world.status == "playing":
		detail = tr("Resume") + "   ·   " + detail
	var text_width := rect.size.x-135
	var detail_size := 16
	if classic:
		var length: int = game.session.world.body.size() if game.session and game.session.world.classic and game.session.world.status == "playing" else 3
		var target: String = game.campaign if game.preview.is_empty() else game.preview
		var pace: String = hud.format_pace(game.Classic.pace(target, length))
		var speed_x := rect.end.x-116
		hud.label(pace,Rect2(speed_x,y+12,72,36),19,heading_color,true)
		text_width -= 72
		var caption := tr("Speed")
		detail_size = mini(hud.fit_label(detail,text_width,detail_size),hud.fit_label(caption,72,detail_size))
		hud.label(caption,Rect2(speed_x,y+46,72,26),detail_size,detail_color)
	hud.label(heading,Rect2(x+84,y+12,text_width,36),24 if hud.studio() else 22,heading_color,true,HORIZONTAL_ALIGNMENT_LEFT)
	hud.label(detail,Rect2(x+84,y+46,text_width,26),detail_size,detail_color,false,HORIZONTAL_ALIGNMENT_LEFT)
	hud.chevron(Vector2(rect.end.x-24,y+43),Vector2.RIGHT,heading_color if selected else _soft)

# The current biome has a name. The other five use the actual wall textures.
func studio_tabs(hud, area: Rect2) -> void:
	var game = hud.game
	var ids: Array = game.CAMPAIGNS.keys()
	var named := area.size.x >= 318
	var step := clampf((area.size.x-146)/(ids.size()-1),44,54) if named else area.size.x/ids.size()
	var active_width := area.size.x-step*(ids.size()-1)
	var x := area.position.x
	var tile_size := Vector2.ONE * (34 if hud.portrait else 28)
	var marker := 0.0
	# Share the space for the label between tabs as they slide. The same
	# weights drive the artwork, even when a new tap interrupts the tween.
	for id in ids:
		var weight: float = _weights[PALETTES.find(id)]
		if id == _neutral_tab:
			weight += _weights[0]
		marker += weight * (ids.find(id)*step + (20.0 if named else step*.5))
		var locked: bool = not game.unlocked(id)
		var tab := Rect2(x,area.position.y,lerpf(step,active_width,weight),area.size.y)
		x = tab.end.x
		var center := tab.get_center()
		if not locked:
			hud.hits["biome/"+id] = tab
			if tab.has_point(hud.hover):
				hud.box(tab.grow(-2),Color(hud.WHITE,.08),12)
		if named:
			center.x = tab.position.x + lerpf(step*.5,20.0,weight)
			var opacity := smoothstep(.60,.96,weight)
			if opacity > 0.0:
				var name_rect := Rect2(center.x+23,tab.position.y,active_width-49,area.size.y)
				hud.label(tr(game.CAMPAIGNS[id]),name_rect,18,Color(hud.WHITE,opacity),true,HORIZONTAL_ALIGNMENT_LEFT)
		var tile := Rect2(center-tile_size*.5,tile_size)
		hud.draw_texture_rect_region(game.board.Marks,tile,game.board._region(Biomes.DATA[id].walls[0]),
				Color(Color.WHITE,.43 if locked else 1.0))
		if locked:
			hud.draw_arc(center+Vector2(0,-2),4,PI,TAU,16,hud.WHITE,1.8,true)
			hud.box(Rect2(center-Vector2(5.5,2),Vector2(11,9)),hud.WHITE,2)
		elif game.cleared(id) == game.campaigns[id].size():
			Icons.draw(hud,Icons.CHECK,center,19,hud.WHITE)
	hud.box(Rect2(area.position.x+marker-10,area.end.y-4,20,3),_accent,2)
