extends Sprite2D
## The mascot is behind the HUD. Cards share its font, hit areas and colors.

const WORDMARK := preload("res://ui/brand/wordmark.svg")
var _loader

func _init() -> void:
	if OS.has_feature("web"):
		_loader = JavaScriptBridge.get_interface("sinapsLanding")
	texture = preload("res://ui/brand/mascot.jpg")
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var fade := ShaderMaterial.new()
	fade.shader = preload("res://ui/brand/mascot.gdshader")
	fade.set_shader_parameter("mint",preload("res://presentation/snake.gd").MINT)
	fade.set_shader_parameter("backdrop",ProjectSettings.get_setting("application/boot_splash/bg_color"))
	material = fade
	show_behind_parent = true
	visible = false

func paint(hud) -> void:
	var size: Vector2 = hud.bounds
	var wide := size.y < 560 and size.x >= 660
	var center := size.x * .5
	var hero_x := size.x * .247 if wide else center
	var menu_x := size.x * .727 if wide else center
	var width := minf(420, size.x * .49 if wide else size.x - 40)
	var height := clampf(size.y * .53 if wide else size.y - 422, 0, 290)
	var hero_top := (size.y-height-74)*.5 if wide else (size.y-height-378)*.5
	var card_top := size.y*.5-126 if wide else hero_top+height+94
	# The snake fills the upper 59% of its source image.
	var art_height := height / .59
	visible = height > 24
	scale = Vector2.ONE * maxf(art_height,1) / texture.get_height()
	position = Vector2(hero_x, hero_top + art_height * .422)
	var title_size := WORDMARK.get_size() * .5
	var title := Rect2(Vector2(hero_x,hero_top+height+40) - title_size * .5, title_size)
	hud.draw_texture_rect(WORDMARK,title,false)
	if _loader:
		# Send the actual Home layout in viewport fractions, independent of device DPI.
		_loader.ready(position.x/size.x,position.y/size.y,art_height/size.y,
				title.get_center().y/size.y,title.size.x/size.x,visible and hud.game.profile.values.motion)
		_loader = null
	for i in 2:
		var rect := Rect2(menu_x-width*.5,card_top+100*i,width,86)
		mode_card(hud, rect, i == 1)
	var language: String = hud.Languages.NAMES[hud.game.language]
	var button := Rect2(menu_x-96,card_top+207,192,42)
	hud.hits["language"] = button
	if button.has_point(hud.hover):
		hud.box(button,hud.PANEL,12)
	var c := button.get_center()
	var globe := c - Vector2(70,0)
	hud.draw_arc(globe,9,0,TAU,32,hud.SOFT,1.6,true)
	hud.draw_line(globe-Vector2(9,0),globe+Vector2(9,0),hud.SOFT,1.5,true)
	for side in [-1,1]:
		hud.draw_polyline(PackedVector2Array([globe+Vector2(0,-9),globe+Vector2(3*side,-5),globe+Vector2(4*side,0),globe+Vector2(3*side,5),globe+Vector2(0,9)]),hud.SOFT,1.4,true)
	hud.label(language,Rect2(c.x-55,c.y-20,128,40),15,hud.SOFT,true)
	if not wide and not hud.game.touch and size.y > 690:
		var hint := tr("Enter to play")
		if size.x >= 600:
			hint += "    ·    " + tr("Arrow keys or %s to steer") % hud.game.keyboard.label()
		hud.label(hint,Rect2(20,card_top+256,size.x-40,28),14,hud.SOFT)

func mode_card(hud, rect: Rect2, classic: bool) -> void:
	var game = hud.game
	var selected: bool = game.select_classic == classic
	var id := "classic" if classic else "campaign"
	hud.hits[id] = rect
	if selected:
		hud.box(rect.grow(2),hud.MINT,18)
	var fill: Color = Color("#15373d") if selected else hud.PANEL
	hud.box(rect,fill.lightened(.08) if rect.has_point(hud.hover) else fill,16)
	var x := rect.position.x
	var y := rect.position.y
	var icon := Vector2(x+43,y+43)
	hud.box(Rect2(icon-Vector2(25,25),Vector2(50,50)),Color("#0f2132"),14)
	if classic:
		hud.draw_texture_rect_region(game.board.Marks,Rect2(icon-Vector2(22,22),Vector2(44,44)),game.board._region(game.board.FOOD))
	else:
		for i in 4:
			var pos := icon+Vector2((i%2)*15-13,floori(i/2.0)*15-13)
			hud.box(Rect2(pos,Vector2(11,11)),hud.MINT if i != 3 else Color("#48747b"),3)
	var heading := tr("Classic") if classic else tr("Campaign")
	var detail: String = tr("Best  %d") % game.profile.values.best_length if classic else hud.campaign_progress()
	if game.session and game.session.world.classic == classic and game.session.started and game.session.world.status == "playing":
		detail = tr("Resume") + "   ·   " + detail
	hud.label(heading,Rect2(x+84,y+12,rect.size.x-135,36),22,hud.WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)
	hud.label(detail,Rect2(x+84,y+46,rect.size.x-135,26),15,hud.SOFT,false,HORIZONTAL_ALIGNMENT_LEFT)
	hud.chevron(Vector2(rect.end.x-24,y+43),Vector2.RIGHT,hud.MINT if selected else hud.SOFT)
