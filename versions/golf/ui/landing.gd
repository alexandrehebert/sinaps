extends Sprite2D
## The mascot is behind the HUD. Cards share its font, hit areas and colors.

const Icons = preload("res://ui/icons/icons.gd")
const Biomes = preload("res://presentation/biomes.gd")
const WORDMARK := preload("res://ui/brand/wordmark.svg")
const IVORY := Color("#fff3dd")
const PALETTES := {
	"": Vector4(1,0,0,0),
	"default": Vector4(0,1,0,0),
	"forest": Vector4(0,0,1,0),
	"circuit": Vector4(0,0,0,1),
}
var _weights := Vector4.ZERO
var _target := Vector4.ZERO
var _fade: Tween
var _loader

func _init() -> void:
	if OS.has_feature("web"):
		_loader = JavaScriptBridge.get_interface("sinapsLanding")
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

func _blend(weights: Vector4, sky: ShaderMaterial) -> void:
	_weights = weights
	material.set_shader_parameter("weights", weights)
	sky.set_shader_parameter("weights", weights)
	sky.set_shader_parameter("base", Biomes.DATA.default.background * weights.y
			+ Biomes.DATA.forest.background * weights.z + Biomes.DATA.circuit.background * weights.w)

func _preview(hud) -> void:
	var next: Vector4 = PALETTES[hud.game.preview]
	var animate: bool = hud.game.profile.values.motion and _weights != Vector4.ZERO
	if next == _target and (animate or _weights == next):
		return
	_target = next
	if _fade:
		_fade.kill()
	if not animate:
		_blend(next, hud.sky.material)
		return
	# Retarget from the visible mix even when a third tab interrupts the fade.
	_fade = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_fade.tween_method(_blend.bind(hud.sky.material), _weights, next, 0.42)

func paint(hud) -> void:
	var game = hud.game
	_preview(hud)
	var size: Vector2 = hud.bounds
	var wide := size.y < 560 and size.x >= 660
	var center := size.x * .5
	var hero_x := size.x * .247 if wide else center
	var menu_x := size.x * .727 if wide else center
	var width := minf(420, size.x * .49 if wide else size.x - 40)
	var height := clampf(size.y * .53 if wide else size.y - 480, 0, 290)
	var hero_top := (size.y-height-74)*.5 if wide else (size.y-height-436)*.5
	var card_top := size.y*.5-154 if wide else minf(hero_top+height+94, size.y-312)
	# The snake fills the upper 59% of its source image.
	var art_height := height / .59
	visible = height > 24
	scale = Vector2.ONE * maxf(art_height,1) / texture.get_height()
	position = Vector2(hero_x, hero_top + art_height * .422)
	var title_size := WORDMARK.get_size() * .5
	var title_y := hero_top+height+40 if visible else card_top*.5
	var title := Rect2(Vector2(hero_x,title_y) - title_size * .5, title_size)
	hud.draw_texture_rect(WORDMARK,title,false,IVORY if game.preview.is_empty() else hud.WHITE)
	if _loader:
		# Send the actual Home layout in viewport fractions, independent of device DPI.
		var palette := ""
		if not game.preview.is_empty():
			var style: Dictionary = Biomes.DATA[game.preview]
			palette = JSON.stringify({"id": game.preview, "background": style.background.to_html(false),
					"shade": style.shade.to_html(false), "snake": style.snake.to_html(false)})
		_loader.ready(position.x/size.x,position.y/size.y,art_height/size.y,
				title.get_center().y/size.y,title.size.x/size.x,visible and hud.game.profile.values.motion, palette)
		_loader = null
	var left := menu_x-width*.5
	footer(hud,menu_x,card_top+273,width)
	biome_tabs(hud, Rect2(left,card_top,width,46))
	var locked: bool = not game.unlocked(game.home_target())
	if locked:
		var ids: Array = game.CAMPAIGNS.keys()
		var required: String = game.CAMPAIGNS[ids[ids.find(game.preview)-1]]
		hud.label(tr("Finish %s to unlock") % tr(required), Rect2(left,card_top+49,width,32),15,hud.accent_color,true)
	for i in 2:
		var top := card_top + (84 if locked else 64) + 100*i
		mode_card(hud, Rect2(left,top,width,86), i == 1, locked)
	if not wide and not hud.game.touch and size.y > 690 and not locked:
		hud.label(tr("Enter to play"),Rect2(20,card_top+317,size.x-40,28),14,hud.soft)

func footer(hud, menu_x: float, top: float, width: float) -> void:
	var language: String = hud.Languages.NAMES[hud.game.language]
	var half := minf(width*.5,174)
	for id in ["language","settings"]:
		var button := Rect2(menu_x-half if id == "language" else menu_x,top,half,42)
		hud.hits[id] = button
		if button.has_point(hud.hover):
			hud.box(button,hud.panel,12)
		var caption := language if id == "language" else tr("Settings")
		var span := minf(half-42,hud.bold.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)
		var c := button.get_center() - Vector2(span*.5+4,0)
		if id == "language":
			Icons.draw(hud,Icons.LANGUAGE,c,20,hud.soft)
		else:
			for row in [-1,0,1]:
				var line := c + Vector2(0,row*6)
				hud.draw_line(line-Vector2(9,0),line+Vector2(9,0),hud.soft,2,true)
				hud.draw_circle(line+Vector2(4 if row == 0 else -4,0),2.7,hud.soft,true,-1,true)
		hud.label(caption,Rect2(c.x+18,c.y-20,span+1,40),15,hud.soft,true)

func mode_card(hud, rect: Rect2, classic: bool, locked: bool) -> void:
	var game = hud.game
	var selected: bool = not locked and game.select_classic == classic
	var id := "classic" if classic else "campaign"
	var accent: Color = hud.accent_color
	var apple := Color("#ffa977") if game.preview.is_empty() else Color("#ff8065")
	var heading_color: Color = IVORY if game.preview.is_empty() else hud.WHITE
	if not locked:
		hud.hits[id] = rect
	if selected:
		hud.box(rect.grow(2),accent,18)
	var fill: Color = hud.panel.lerp(accent,.09) if selected else hud.panel
	hud.box(rect,fill.lightened(.06) if not locked and rect.has_point(hud.hover) else fill,16)
	var x := rect.position.x
	var y := rect.position.y
	var icon := Vector2(x+43,y+43)
	hud.box(Rect2(icon-Vector2(25,25),Vector2(50,50)),hud.ink,14)
	Icons.draw(hud,Icons.APPLE if classic else Icons.LEVELS,icon,30,hud.soft if locked else (apple if classic else accent))
	var heading := tr("Classic") if classic else tr("Campaign")
	var detail: String = tr("Best  %d") % game.profile.values.best_length if classic else hud.campaign_progress(game.home_target())
	var same: bool = classic or game.home_target() == game.campaign
	if not locked and same and game.session and game.session.world.classic == classic and game.session.started and game.session.world.status == "playing":
		detail = tr("Resume") + "   ·   " + detail
	var text_width := rect.size.x-135
	var detail_size := 15
	if classic:
		var length: int = game.session.world.body.size() if game.session and game.session.world.classic and game.session.world.status == "playing" else 3
		var target: String = game.campaign if game.preview.is_empty() else game.preview
		var pace: String = hud.format_pace(game.Classic.pace(target, length))
		var speed_x := rect.end.x-116
		hud.label(pace,Rect2(speed_x,y+12,72,36),22,hud.soft if locked else accent,true)
		text_width -= 72
		var caption := tr("Speed")
		detail_size = mini(hud.fit_label(detail,text_width,detail_size),hud.fit_label(caption,72,detail_size))
		hud.label(caption,Rect2(speed_x,y+46,72,26),detail_size,hud.soft)
	hud.label(heading,Rect2(x+84,y+12,text_width,36),22,hud.soft if locked else heading_color,true,HORIZONTAL_ALIGNMENT_LEFT)
	hud.label(detail,Rect2(x+84,y+46,text_width,26),detail_size,hud.soft,false,HORIZONTAL_ALIGNMENT_LEFT)
	if not locked:
		hud.chevron(Vector2(rect.end.x-24,y+43),Vector2.RIGHT,accent if selected else hud.soft)

const TILE_SIZE := 22.0
const TAB_GAP := 6.0
const LOCK_SIZE := 14.0
# Two outer insets and two gaps around the name.
const TAB_CHROME := TILE_SIZE + LOCK_SIZE + 4 * TAB_GAP

func biome_tabs(hud, area: Rect2) -> void:
	var game = hud.game
	var ids: Array = game.CAMPAIGNS.keys()
	# Reserve room for the tile and status even before a campaign is cleared.
	var minimum := 108.0
	for name_key in game.CAMPAIGNS.values():
		minimum = maxf(minimum, TAB_CHROME + hud.bold.get_string_size(tr(name_key),HORIZONTAL_ALIGNMENT_LEFT,-1,12).x)
	var page := biome_page(area.size.x, minimum, ids.size(), ids.find(game.preview))
	var first := page.x
	var capacity := page.y
	if capacity < ids.size():
		if first > 0:
			page_arrow(hud, Rect2(area.position,Vector2(44,46)), Icons.LEFT, ids[first-1])
		if first + capacity < ids.size():
			page_arrow(hud, Rect2(area.end-Vector2(44,46),Vector2(44,46)), Icons.RIGHT, ids[first+capacity])
		area = area.grow_individual(-52,0,-52,0)
	var step := (area.size.x + 8) / capacity
	var count := mini(capacity, ids.size()-first)
	area.position.x += (capacity-count)*step*.5
	# Use the same type size across pages, including tabs without a status.
	var font_size := 15
	for name_key in game.CAMPAIGNS.values():
		font_size = mini(font_size,hud.fit_label(tr(name_key),step-8-TAB_CHROME,15,true))
	for i in range(first,first+count):
		var id: String = ids[i]
		var style: Dictionary = Biomes.DATA[id]
		var active: bool = id == game.preview
		var locked: bool = not game.unlocked(id)
		var tab := Rect2(area.position+Vector2(step*(i-first),0),Vector2(step-8,area.size.y))
		hud.hits["biome/"+id] = tab
		var tint: Color = style.snake
		if active:
			hud.box(tab.grow(1.5),Color(tint,.65) if locked else tint,12)
		var bg: Color = style.floor if active else hud.panel
		if locked:
			bg = bg.lerp(hud.ink,.55)
		elif tab.has_point(hud.hover):
			bg = bg.lightened(.09)
		hud.box(tab,bg,11)
		var c := tab.get_center()
		var complete: bool = not locked and game.cleared(id) == game.campaigns[id].size()
		var title := tr(game.CAMPAIGNS[id])
		var title_width: float = hud.bold.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		var status_width := TAB_GAP + LOCK_SIZE if locked or complete else 0.0
		title_width = minf(title_width,tab.size.x-TILE_SIZE-3*TAB_GAP-status_width)
		var left := c.x - (TILE_SIZE + TAB_GAP + title_width + status_width)*.5
		# Center the visible tile face above its shadow and lift the font baseline slightly.
		var icon := Rect2(left,c.y-TILE_SIZE*.5+.5,TILE_SIZE,TILE_SIZE)
		hud.draw_texture_rect_region(game.board.Marks,icon,game.board._region(style.walls[0]),Color(Color.WHITE,.42 if locked else 1.0))
		var ink: Color = Color(hud.soft,.68) if locked else (tint if active else hud.soft)
		var label_rect := Rect2(icon.end.x+TAB_GAP,c.y-17,title_width,32)
		hud.label(title,label_rect,font_size,ink,true,HORIZONTAL_ALIGNMENT_LEFT)
		var end := Vector2(label_rect.end.x+TAB_GAP+LOCK_SIZE*.5,c.y-.5)
		if locked:
			hud.draw_arc(end-Vector2(0,2),5,PI,TAU,16,ink,2,true)
			hud.box(Rect2(end-Vector2(7,2),Vector2(14,11)),ink,3)
			hud.draw_circle(end+Vector2(0,3),1.6,bg)
		elif complete:
			Icons.draw(hud,Icons.CHECK,end,18,tint)

# Return the first visible index and number of slots. Deriving the page from
# the preview keeps keyboard navigation and viewport changes in sync.
static func biome_page(width: float, minimum: float, total: int, selected: int) -> Vector2i:
	if total * (minimum+8) <= width+8:
		return Vector2i(0,total)
	var slots := maxi(1,floori((width-104+8)/(minimum+8)))
	var index := maxi(0,selected)
	return Vector2i(index-index%slots,slots)

func page_arrow(hud, rect: Rect2, icon: int, target: String) -> void:
	hud.hits["biome/"+target] = rect
	hud.box(rect,hud.panel.lightened(.09) if rect.has_point(hud.hover) else hud.panel,11)
	Icons.draw(hud,icon,rect.get_center(),22,hud.soft)
