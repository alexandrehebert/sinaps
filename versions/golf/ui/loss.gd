extends RefCounted
## Present the result after the collision animation reaches first contact.

const DELAY := .16
var elapsed := 0.0

func advance(hud, delta: float) -> void:
	var game = hud.game
	if game.session.world.status != "lost":
		elapsed = 0.0
	elif elapsed < DELAY and game.board.t >= game.board.contact_fraction:
		elapsed = minf(DELAY,elapsed + delta) if game.profile.values.motion else DELAY
		hud.queue_redraw()

func explanation(hud, reason: String) -> String:
	match reason:
		"Wall": return hud.tr("You hit a wall.")
		"Closed gate": return hud.tr("You hit a closed gate.")
		"Spikes": return hud.tr("The spikes caught you.")
		"Collect the key": return hud.tr("Collect the key before exiting.")
		"Collect the food": return hud.tr("Eat all the fruit before exiting.")
		"Hit your body": return hud.tr("You ran into your own tail.")
		"Blocked boulder": return hud.tr("The stone had nowhere to move.")
		"Patrol", "Patrol crossing": return hud.tr("The patrol caught you.")
	return hud.tr(reason)

func panel_rect(view: Vector2, impact: Vector2, classic: bool) -> Rect2:
	var size := Vector2(minf(364,view.x-32),234 if classic else 206)
	var center := view*.5
	var pos := center - size*.5
	# Place the card in the larger free space, keeping the red ring in view.
	if view.y < 540 and view.x > view.y * 1.4:
		size.x = minf(size.x,center.x-38)
		pos.x = 14 if impact.x > center.x else view.x-size.x-14
	else:
		if view.y < 540:
			size.y = minf(size.y,center.y-30)
		var margin := 10 if view.y < 540 else 20
		pos.y = view.y-size.y-margin if impact.y <= center.y or view.y-impact.y > size.y+66 else margin
	return Rect2(pos,size)

func paint(hud) -> void:
	var game = hud.game
	var w = game.session.world
	hud.hits.clear()
	if elapsed < DELAY or game.menu != "":
		return
	var impact: Vector2 = game.board.to_global(game.board.impact_position()*.01)/hud.scale
	var rect := panel_rect(hud.bounds,impact,w.classic)
	var mid := rect.get_center().x
	var width := rect.size.x - 36
	var x := mid - width*.5
	var y := rect.position.y
	var tight := rect.size.y < (234 if w.classic else 206)
	hud.draw_rect(Rect2(Vector2.ZERO,hud.bounds),Color(hud.INK,.32))
	hud.box(Rect2(rect.position+Vector2(0,5),rect.size),Color("#070f1d"),22)
	hud.box(rect.grow(1),Color("#38506a"),22)
	hud.box(rect,Color("#142337"),22)
	var title: String = hud.tr("Game over")
	var font_size := 21 if tight else 26
	var tw := minf(width-40,hud.bold.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x)
	var top := y + (21 if tight else 33)
	var icon := Vector2(mid-tw*.5-6,top)
	hud.draw_circle(icon,13,Color("#61283e"),true,-1,true)
	hud.draw_arc(icon,12,0,TAU,40,hud.ROSE,2,true)
	for side in [-1,1]:
		var line := Vector2(4,4*side)
		hud.draw_line(icon-line,icon+line,hud.ROSE,2.6,true)
	hud.label(title,Rect2(mid-tw*.5+18,top-18,tw+2,36),font_size,hud.WHITE,true)
	hud.label(explanation(hud,w.reason),Rect2(x,top+(10 if tight else 16),width,25),16,hud.SOFT)
	if w.classic:
		var score: String = hud.tr("Length %d") % w.body.size() + "    ·    " + hud.tr("Best  %d") % game.profile.values.best_length
		hud.label(score,Rect2(x,top+(30 if tight else 44),width,22),15,hud.WHITE,true)
	var bottom := rect.end.y - (10 if tight else 16)
	var h := 36 if tight else 44
	var retry := Rect2(x,bottom-h*2-14,width,h+6)
	var half := (width-10)*.5
	var home := Rect2(x,bottom-h,half,h)
	var browse := Rect2(x+half+10,bottom-h,half,h)
	if tight:
		# One row leaves space for the score on small square displays.
		var side := floorf(width*.28)
		home = Rect2(x,bottom-44,side,44)
		browse = Rect2(x+side+6,bottom-44,side,44)
		retry = Rect2(x+side*2+12,bottom-44,width-side*2-12,44)
	hud.button("home",hud.tr("Home"),home)
	hud.button("modes" if w.classic else "levels",hud.tr("Game mode") if w.classic else hud.tr("Levels"),browse)
	hud.button("continue",hud.tr("Play again") if w.classic else hud.tr("Try again"),retry,true)
	if not tight and not game.touch:
		var k := retry.end - Vector2(25,retry.size.y*.5)
		hud.draw_polyline(PackedVector2Array([k+Vector2(7,-6),k+Vector2(7,2),k+Vector2(-7,2)]),hud.INK,2,true)
		hud.chevron(k+Vector2(-7,2),Vector2.LEFT,hud.INK)
