extends RefCounted
## Keep the last move visible before presenting either result.
const DELAY := .45
var elapsed := 0.0

func advance(hud, delta: float) -> void:
	var game = hud.game
	var status: String = game.session.world.status
	if status == "playing" or elapsed >= DELAY:
		return
	var stop: float = game.board.contact_fraction if status == "lost" else 1.0
	if game.board.t < stop:
		return
	elapsed = minf(DELAY,elapsed + delta)
	if elapsed >= DELAY:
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

func badge(hud, center: Vector2, won: bool) -> void:
	var tint: Color = hud.MINT if won else hud.ROSE
	hud.draw_circle(center,24,Color(tint,.14),true,-1,true)
	hud.draw_arc(center,23,0,TAU,64,tint,2.5,true)
	if won:
		hud.draw_polyline(PackedVector2Array([center+Vector2(-10,0),center+Vector2(-3,7),center+Vector2(11,-8)]),tint,4,true)
	else:
		for side in [-1,1]:
			var line := Vector2(8,8*side)
			hud.draw_line(center-line,center+line,tint,4,true)

func paint(hud) -> void:
	var game = hud.game
	var w = game.session.world
	var won: bool = w.status == "won"
	var final: bool = won and not w.classic and game.index == game.levels.size()-1
	var title: String = hud.tr("Game over")
	var action: String
	var score: String = hud.tr("Length %d") % w.body.size() + "    ·    " + hud.tr("Best  %d") % game.profile.values.best_length
	var detail: String
	if won:
		title = hud.tr("Board full") if w.classic else (hud.tr("Campaign complete") if final else hud.tr("Level clear"))
		action = hud.tr("Play again") if final or w.classic else hud.tr("Next level")
		detail = score if w.classic else "%02d   /   %s" % [game.index+1,hud.tr(w.level.title)]
	else:
		action = hud.tr("Play again") if w.classic else hud.tr("Try again")
		detail = explanation(hud,w.reason)

	var mid: float = hud.bounds.x*.5
	var width: float = minf(hud.bounds.x-40,340)
	var x := mid-width*.5
	var top: float = hud.bounds.y*.5-140
	badge(hud,Vector2(mid,top+24),won)
	hud.overlay_title(title,Rect2(x,top+60,width,38))
	hud.label(detail,Rect2(x,top+100,width,26),16,hud.SOFT)
	if w.classic and not won:
		hud.label(score,Rect2(x,top+127,width,22),15,hud.WHITE,true)
	var primary := Rect2(x,top+164,width,52)
	hud.button("continue",action,primary,true)
	if not game.touch:
		var k := primary.end - Vector2(25,primary.size.y*.5)
		hud.draw_polyline(PackedVector2Array([k+Vector2(7,-6),k+Vector2(7,2),k+Vector2(-7,2)]),hud.INK,2,true)
		hud.chevron(k+Vector2(-7,2),Vector2.LEFT,hud.INK)
	var half := (width-10)*.5
	hud.button("home",hud.tr("Home"),Rect2(x,top+226,half,46))
	hud.button("modes" if w.classic else "levels",hud.tr("Game mode") if w.classic else hud.tr("Levels"),Rect2(mid+5,top+226,half,46))
