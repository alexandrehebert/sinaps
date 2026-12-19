extends RefCounted
## Keep the last move visible before presenting either result.
const Motion = preload("res://presentation/motion.gd")
const Icons = preload("res://ui/icons/icons.gd")
const DELAY := Motion.RESULT
var elapsed := 0.0
var suggest := false

func advance(hud, delta: float) -> void:
	var game = hud.game
	var status: String = game.session.world.status
	if status == "playing" or elapsed >= DELAY:
		return
	var stop: float = game.board.contact_fraction if status == "lost" else 1.0
	if game.board.t < stop:
		return
	elapsed = minf(DELAY,elapsed + delta)
	if status == "won" and not game.session.world.classic and not game.board.reduced:
		game.board.dive = smoothstep(0.0,DELAY*.92,elapsed)
	if elapsed >= DELAY:
		var w = game.session.world
		if status == "lost" and not w.classic and not game.session.modified and not game.session.relaxed and game.losses == 3:
			var seen: Array = game.profile.values.pace_suggestions
			if w.level.title not in seen:
				suggest = true
				seen.append(w.level.title)
				if not game.testing:
					game.profile.save()
		if game.menu.is_empty():
			hud.motion.start(hud,"","result")
		hud.queue_redraw()

func explanation(hud, reason: String) -> String:
	match reason:
		"Wrong way": return hud.tr("Enter in the arrow’s direction.")
		"Broken bridge": return hud.tr("The bridge only holds once.")
		"Wall": return hud.tr("You hit a wall.")
		"Closed gate": return hud.tr("You hit a closed gate.")
		"Spikes": return hud.tr("The spikes caught you.")
		"Collect the key": return hud.tr("Collect the key before exiting.")
		"Collect the food":
			return hud.tr("Eat all the fruit before exiting.")
		"Hit your body": return hud.tr("You ran into your own tail.")
		"Rotary lever": return hud.tr("Push the handle sideways into the target ring.")
		"Rockfall": return hud.tr("Cross behind the rolling boulder.")
		"Eruption": return hud.tr("Clear the vent before it erupts.")
		"Lava": return hud.tr("Stay off the molten rock.")
		"Blocked boulder": return hud.tr("The stone had nowhere to move.")
		"Patrol", "Patrol crossing": return hud.tr("The patrol caught you.")
	return hud.tr(reason)

func badge(hud, center: Vector2, won: bool) -> void:
	var tint: Color = hud.accent_color if won else hud.ROSE
	hud.draw_circle(center,24,Color(tint,.14),true,-1,true)
	hud.draw_arc(center,23,0,TAU,64,tint,2.5,true)
	Icons.draw(hud,Icons.CHECK if won else Icons.CROSS,center,30,tint)

func paint(hud) -> void:
	var game = hud.game
	var w = game.session.world
	var won: bool = w.status == "won"
	var final: bool = won and not w.classic and game.finished
	var title: String = hud.tr("Game over")
	var action: String
	var score: String = hud.tr("Length %d") % w.body.size() + "    ·    " + hud.tr("Best  %d") % game.profile.values.best_length
	var detail: String
	if won:
		title = hud.tr("Board full") if w.classic else (hud.tr("Campaign complete") if final else hud.tr("Level clear"))
		action = hud.tr("Play again") if w.classic else hud.tr("Next level")
		detail = score if w.classic else "%02d   /   %s" % [game.index+1,hud.tr(w.level.title)]
		if final:
			var following: String = game.next_campaign()
			action = hud.tr("Home")
			if not following.is_empty():
				detail = hud.tr("%s unlocked") % hud.tr(game.CAMPAIGNS[following])
				action = hud.tr("Campaign") + "   ·   " + hud.tr(game.CAMPAIGNS[following])
		elif not w.classic and game.index == game.levels.size()-1 and game.cleared(game.campaign) == game.levels.size():
			action = hud.tr("Play again")
	else:
		action = hud.tr("Play again") if w.classic else hud.tr("Try again")
		detail = explanation(hud,w.reason)

	var mid: float = hud.bounds.x*.5
	var width: float = minf(hud.bounds.x-40,340)
	var x := mid-width*.5
	var extra := 28 if suggest else 0
	var top: float = hud.bounds.y*.5-140-extra*.5
	hud.menu_surface(Rect2(x,top,width,280+extra))
	badge(hud,Vector2(mid,top+24),won)
	hud.overlay_title(title,Rect2(x,top+60,width,38))
	hud.label(detail,Rect2(x,top+100,width,26),16,hud.soft)
	if w.classic and not won:
		hud.label(score,Rect2(x,top+127,width,22),15,hud.WHITE,true)
	if suggest:
		var prompt := Rect2(x,top+132,width,46)
		hud.hits["relaxed_retry"] = prompt
		hud.label(hud.tr("Want to slow down? Try Relaxed"),prompt,15,hud.accent_color,true)
		top += extra
	var primary := Rect2(x,top+164,width,52)
	hud.button("continue",action,primary,true)
	if not game.touch:
		var k := primary.end - Vector2(25,primary.size.y*.5)
		Icons.draw(hud,Icons.ENTER,k,21,hud.ink)
	var half := (width-10)*.5
	if final and game.next_campaign().is_empty():
		hud.button("levels",hud.tr("Levels"),Rect2(x,top+226,width,46))
		return
	hud.button("home",hud.tr("Home"),Rect2(x,top+226,half,46))
	hud.button("modes" if w.classic else "levels",hud.tr("Game mode") if w.classic else hud.tr("Levels"),Rect2(mid+5,top+226,half,46))
