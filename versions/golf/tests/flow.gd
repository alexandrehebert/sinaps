extends SceneTree

const Profile = preload("res://app/profile.gd")
const Game = preload("res://app/main.tscn")
const MOVES := {"U":KEY_UP, "D":KEY_DOWN, "L":KEY_LEFT, "R":KEY_RIGHT}
var game
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, label: String):
	if not value:
		printerr("FAIL ",label)
		failures += 1

func press(code: int, echo := false) -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.echo = echo
	event.keycode = code
	game._input(event)

func finger(id: int, point: Vector2, cancel := false):
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = point
	e.pressed = not cancel
	e.canceled = cancel
	game._input(e)

func move(id: int, point: Vector2):
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = point
	game._input(e)

func patrol_contact(path: Array, stop: float, marker: Vector2) -> void:
	game.load_level(0, {"title":"Contact", "hint":"", "rows":["ooH..E","......"],
			"dir":Vector2i.RIGHT, "patrol":path})
	press(KEY_RIGHT)
	game._process(.015)
	var w = game.session.world
	check(w.patrol_hit and w.status == "lost","patrol loss")
	check(game.board.t <= .054,"no teleport on first frame")
	check(game.board.effects.is_empty() == (stop > 0.0),"burst waits for collision")
	for frame in 24:
		var before: float = game.board.t
		game._process(.015)
		check(game.board.t >= before and game.board.t - before <= .054,"smooth patrol approach")
	check(is_equal_approx(game.board.t,stop) and w.tick == 1,"hold first contact")
	check(game.board.impact_position().is_equal_approx(marker),"marker between actors")
	check(game.board.effects.size()==1 and game.board.effects[0].pos.is_equal_approx(marker),"single impact burst")


func check_languages() -> void:
	var languages = game.Languages
	check(languages.resolve("fr-CA") == "fr" and languages.resolve("pt_PT") == "pt_BR","regional languages")
	check(languages.resolve("xx") == "en","unsupported language")
	var attempt = game.session
	var progress: Array = game.profile.values.complete.duplicate()
	var original: String = attempt.world.level.title
	press(KEY_L)
	game.language_index = 0
	press(KEY_DOWN)
	press(KEY_RIGHT)
	press(KEY_ENTER)
	check(game.language == "fr" and game.hud.tr("Awakening") == "Éveil","French selection")
	for locale in languages.NAMES:
		game.action("locale/"+locale)
		var catalog = load("res://localization/"+locale+".po")
		check(game.hud.tr("Paused") == catalog.get_message("Paused"),"translation "+locale)
		check(game.session == attempt and attempt.paused and attempt.world.level.title == original,"stable player state")
	check(progress == game.profile.values.complete,"stable progress")
	game.action("locale/")
	press(KEY_ESCAPE)

func check_arrows() -> void:
	game.load_level(0)
	finish_briefing()
	var attempt = game.session
	game.action("settings")
	await process_frame
	finger(1,game.hud.hits.controls.get_center()*game.hud.scale)
	check(game.profile.values.controls == "arrows" and attempt.paused,"select arrows while paused")
	for view in [Vector2(390,844),Vector2(844,390),Vector2(480,360),Vector2(1280,720)]:
		game.hud.layout(view)
		check(game.hud.arrows.size() == 4,"four arrows")
		for dir in game.hud.arrows:
			var rect: Rect2 = game.hud.arrows[dir]
			check(Rect2(Vector2.ZERO,game.hud.bounds).encloses(rect),"arrow on screen")
			check(not rect.intersects(game.hud.area),"arrow outside board")
			check(game.hud.arrow_at(rect.get_center()*game.hud.scale) == Vector2i(dir),"arrow hit")
	game.refresh()
	game.action("close")
	await process_frame
	var right: Vector2 = game.hud.arrows[Vector2.RIGHT].get_center()*game.hud.scale
	var up: Vector2 = game.hud.arrows[Vector2.UP].get_center()*game.hud.scale
	finger(2,game.hud.area.get_center()*game.hud.scale)
	move(2,right)
	check(not attempt.started,"board drag disabled in arrow mode")
	finger(2,Vector2.ZERO,true)
	finger(3,right)
	check(attempt.started and game.session == attempt,"tap arrow starts same run")
	move(3,up)
	finger(3,up,true)
	move(3,right)
	check(attempt.turns.pending == [Vector2i.UP],"slide to turn and cancel")
	game.action("settings")
	game.action("controls")
	check(game.profile.values.controls == "swipe","cycle to swipe")
	game.action("controls")
	game.refresh()
	check(game.hud.arrows.is_empty(),"restore joystick")

func finish_briefing() -> void:
	for i in game.tips.size() + 1:
		if not game.briefing:
			break
		if not game.tips.is_empty():
			var info: Array = game.hud.lesson(game.tips.front())
			var w = game.session.world
			check(Rect2i(0,0,w.width,w.height).has_point(info[0]) and info[1] >= 0,"lesson has a valid target and icon")
		press(KEY_ENTER)
	check(not game.briefing,"Play closes preview")

func check_modes() -> void:
	game.load_level(6)
	var cleared: Array = game.profile.values.complete.duplicate()
	game.profile.values.best_length = 0
	press(KEY_M)
	check(game.menu == "modes" and game.session.paused,"mode picker pauses play")
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(game.session.world.classic and game.briefing and not game.session.started,"classic ready")
	finish_briefing()
	press(KEY_RIGHT)
	for frame in 11:
		game._process(.09)
	var w = game.session.world
	check(w.body.size() == 4 and game.profile.values.best_length == 4,"new Classic best")
	check(game.board.fruit_marks.keys() == w.food.keys(),"respawned fruit artwork")
	game.action("pause")
	await process_frame
	check(game.hud.backdrop.visible and not game.hud.hits.has("pause"),"pause covers board and hides toolbar")
	check(game.hud.hits.has("close") and not game.hud.hits.has("sound"),"Pause shows game actions")
	finger(1,game.hud.hits.settings.get_center()*game.hud.scale)
	await process_frame
	check(game.menu == "settings" and not game.hud.hits.has("retry"),"open paused settings")
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(game.navigation_path() == "home/run/settings","switching apps keeps settings open")
	game.navigate_to("home/run/settings/language")
	check(game.navigation_path() == "home/run/settings/language","Forward preserves language parent")
	press(KEY_ESCAPE)
	check(game.menu == "settings" and game.session.paused,"language returns to paused settings")
	check(not game.profile.values.classic_follow,"Classic defaults to full map")
	game.refresh()
	var fit: float = game.board.scale.x
	game.action("classic_follow")
	game.refresh()
	check(game.board.scale.x > fit and game.session.paused, "Classic camera while paused")
	game.action("classic_follow")
	game.refresh()
	check(game.board.scale.x == fit and game.session.world == w, "Classic overview preserves run")
	await process_frame
	finger(1,game.hud.hits.pause.get_center()*game.hud.scale)
	check(game.menu == "pause" and game.session.paused,"Back keeps the run paused")
	game.action("modes")
	game._process(.1)
	game.action("classic")
	check(w == game.session.world and not game.session.paused,"current mode resumes")
	await process_frame
	check(not game.hud.backdrop.visible and game.hud.hits.has("pause"),"resume restores board and toolbar")
	for frame in 20:
		game._process(.09)
	check(w.status == "lost", "classic wall")
	check(game.hud.result.elapsed == game.hud.result.DELAY, "Classic result ready")
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(game.menu.is_empty(), "loss survives focus change")
	press(KEY_ENTER)
	check(game.session.world.classic and game.session.world.body.size() == 3,"restart Classic")
	check(game.profile.values.best_length >= 4,"keep best length")
	check(not game.briefing and not game.session.paused and not game.session.started,"Classic quick retry waits for input")
	var small = game.Classic.arena(17)
	small.rows = ["ooHf."]
	game.load_level(game.index,small)
	press(KEY_RIGHT)
	for frame in 14:
		game._process(.09)
	check(game.session.world.status == "won" and game.hud.result.elapsed == game.hud.result.DELAY,"Classic board full")
	press(KEY_SPACE)
	check(game.session.world.classic and not game.session.started,"play again after Classic win")
	game.action("modes")
	game.action("campaign")
	check(not game.session.world.classic and game.index == 6,"restore campaign level")
	check(game.profile.values.complete == cleared,"separate campaign progression")

func solve_current() -> void:
	finish_briefing()
	game.session.playback = game.levels[game.index].solution
	for tick in game.session.playback.length():
		game.session.step()
		game.after_step()

func check_campaign_order() -> void:
	game.developer = false
	game.action("home")
	game.profile.values.complete = ["obsolete"]
	game.profile.values.positions = {}
	# A player can choose the final puzzle first. Its exit alone cannot unlock Forest.
	game.load_level(game.levels.size()-1)
	solve_current()
	check(not game.finished and not game.unlocked("forest"),"last level alone is insufficient")
	game.action("continue")
	check(game.index == 0,"continue wraps to first unfinished puzzle")
	for level in game.levels.slice(1,game.levels.size()-1):
		game.profile.values.complete.append(level.title)
	solve_current()
	check(game.finished and game.unlocked("forest") and not game.unlocked("circuit"),"out-of-order final clear")
	game.action("continue")
	for id in game.CAMPAIGNS.keys().slice(1):
		for i in game.campaigns[id].size():
			check(game.index == i and game.campaign == id and game.board.biome_id == id,id+" order")
			solve_current()
			check(game.session.world.status == "won",id+" solution")
			game.action("continue")
		check(game.cleared(id) == game.campaigns[id].size(),id+" cleared")
	check(game.at_home and game.preview.is_empty(),"last campaign returns home")
	press(KEY_LEFT)
	check(game.preview == "volcano","wrap to last unlocked biome")
	press(KEY_RIGHT)
	check(game.preview == "default","wrap to first biome")
	game.action("biome/circuit")
	game.action("classic")
	check(is_equal_approx(game.session.pace(),1.30),"Circuit Classic speed")
	check(game.board.biome_id == "circuit" and game.board.biome.snake == game.board.Snake.MINT,"Circuit Classic")
	game.action("home")
	game.action("biome/forest")

func check_classic_biome() -> void:
	game.action("classic")
	check(is_equal_approx(game.session.pace(),1.15),"Forest Classic speed")
	check(game.board.biome_id == "forest" and game.hud.ink == game.board.biome.background,"Forest Classic palette")
	finish_briefing()
	press(KEY_RIGHT)
	for frame in 11:
		game._process(.09)
		if game.session.world.body.size() > 3:
			break
	var run = game.session
	var body: Array = run.world.body.duplicate()
	var food: Dictionary = run.world.food.duplicate()
	var best: int = game.profile.values.best_length
	var tick: int = run.world.tick
	var fraction: float = run.fraction()
	check(body.size() == 4 and game.board.fruit_marks.values()[0] in game.board.biome.fruits,"Forest berry respawn")
	game.action("home")
	check(game.preview.is_empty(),"Classic alone leaves Home neutral")
	press(KEY_RIGHT)
	check(game.select_classic and game.preview == "default","biome selection keeps Classic focused")
	press(KEY_ENTER)
	check(is_equal_approx(run.pace(),1.02) and is_equal_approx(run.fraction(),fraction),"retime without jumping")
	game._process(.1)
	check(game.briefing and run.paused and run.world.tick == tick,"Home keeps moving run frozen until Resume")
	press(KEY_ENTER)
	check(game.session == run and not run.paused and run.world.tick == tick,"resume the same Classic run")
	check(body == run.world.body and food == run.world.food and best == game.profile.values.best_length,"retain Classic state")
	check(game.board.biome_id == "default" and game.board.fruit_marks.values()[0] in game.board.biome.fruits,"restore Classic fruit")
	game.action("home")
	press(KEY_RIGHT)
	press(KEY_RIGHT)
	press(KEY_ENTER)
	check(is_equal_approx(run.pace(),1.17),"Forest restores current growth bonus")
	check(game.board.biome_id == "forest" and game.session == run,"restore Forest Classic")
	game.action("retry")
	check(game.board.biome_id == "forest" and game.session != run,"keep biome on retry")
	game.action("modes")
	game.action("campaign")
	check(game.campaign == "forest" and game.index == game.levels.size()-1,"Classic preserves campaign position")

func check_native_back() -> void:
	check(not ProjectSettings.get_setting("application/config/quit_on_go_back"),"Godot delegates Back")
	check(not game.go_back(),"Home permits exit")
	game.action("settings")
	game.action("language")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.menu == "settings" and game.at_home,"Back from Home language")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.menu == "home" and not game.session,"Back from Home settings")

func check_tutorial() -> void:
	var positions: Dictionary = game.profile.values.positions.duplicate()
	game.load_level(8)
	check(game.board.colorblind,"portal markers applied to campaign")
	check(game.tips == ["keys","rings"],"skipping ahead introduces both mechanics")
	press(KEY_P)
	game.action("settings")
	await process_frame
	finger(1,game.hud.hits.tutorial.get_center()*game.hud.scale)
	check(game.tips.is_empty() and game.session.paused,"disable tutorial while paused")
	finger(1,game.hud.hits.colorblind.get_center()*game.hud.scale)
	game.refresh()
	check(not game.board.colorblind and game.session.paused,"disable portal markers while paused")
	press(KEY_ESCAPE)
	press(KEY_ESCAPE)
	await process_frame
	check(game.briefing and game.tips.is_empty(),"disabled tutorial keeps Play without lessons")
	press(KEY_ENTER)
	press(KEY_RIGHT)
	game._process(.03)
	check(game.profile.values.seen_tips.is_empty(),"hidden tips remain unseen")
	game.action("tutorial")
	game.restart()
	await process_frame
	finger(1,game.hud.hits.advance_briefing.get_center()*game.hud.scale)
	check(game.tips == ["rings"] and game.profile.values.seen_tips == ["keys"],"Next acknowledges only one lesson")
	await process_frame
	finger(1,game.hud.hits.advance_briefing.get_center()*game.hud.scale)
	check(not game.session.started and game.tips.is_empty(),"dismiss without starting")
	game._select_campaign("forest")
	game.load_level(0)
	check(game.tips == ["fruit","current"],"skip familiar rings and introduce the current")
	finish_briefing()
	game.load_level(3)
	check(game.tips == ["plate","stone"],"stone, plate and timer introduction")
	press(KEY_RIGHT)
	game._process(.03)
	check(game.session.world.tick == 0 and game.session.paused,"steering cannot start during briefing")
	press(KEY_ENTER)
	var stone: Vector2i = game.hud.lesson("stone")[0]
	check(stone in game.session.world.boulders,"stone marker targets real cell")
	# The headless viewport is only 64 px wide. Use a phone-sized cell.
	game.board.scale = Vector2.ONE * 28
	var marker: Vector2 = game.hud.to_global(game.hud.marker_center(stone,"stone"))
	var local: Vector2 = game.board.to_local(marker) - Vector2(stone)
	check(local.distance_to(Vector2(.5,.43)) < .01,"ring centers on stone engraving above the shadow")
	press(KEY_SPACE)
	finish_briefing()
	game._select_campaign("circuit")
	game.load_level(3)
	check(game.tips == ["timer"] and game.hud.lesson("timer")[0] in game.session.world.timer_pads,"clock marker")
	press(KEY_SPACE)
	check(game.briefing and game.tips.is_empty() and game.session.paused,"last lesson leads to Ready")
	press(KEY_SPACE)
	check(not game.session.started and not game.session.paused,"Play waits for steering")
	press(KEY_RIGHT)
	game._process(.03)
	check(game.session.world.tick == 1 and game.tips.is_empty(),"steering starts after Play")
	game.restart()
	check(game.briefing and game.tips.is_empty() and game.session.paused,"retry shows Ready without seen tips")
	game.load_level(4)
	check(game.tips == ["bridge","spikes"],"preview both hazards")
	press(KEY_ENTER)
	var spike: Array = game.hud.lesson("spikes")
	check(spike[0] in game.session.world.traps and spike[1] == game.board.ACTIVE,"show raised spikes at a real trap")
	press(KEY_ENTER)
	check("spikes" in game.profile.values.seen_tips and not game.session.started,"keyboard dismissal")
	game.profile.values.positions = positions
	game._select_campaign("default")

func check_upgrade() -> void:
	var cfg := ConfigFile.new()
	var old: Array = []
	for id in Profile.PREVIOUS:
		cfg.set_value("player","complete",old.duplicate())
		var migrated = Profile.new(true,cfg)
		check(migrated.values.legacy_access == id,"keep access through "+id)
		old.append_array(Profile.PREVIOUS[id])
	cfg.set_value("player","complete",old)
	cfg.set_value("player","best_length",42)
	cfg.set_value("player","seen_tips",["rings","stone"])
	var veteran = Profile.new(true,cfg)
	check(veteran.values.complete.size() == 48 and veteran.values.legacy_access == "volcano","full legacy campaign")
	check(veteran.values.best_length == 42 and veteran.values.seen_tips == ["rings","stone"],"Classic and tutorials preserved")
	cfg.set_value("player","legacy_access","default")
	check(Profile.new(true,cfg).values.legacy_access == "default","never re-infer legacy access after migration")
	cfg = ConfigFile.new()
	old = Profile.PREVIOUS.default + Profile.PREVIOUS.forest
	cfg.set_value("player","complete",old)
	cfg.set_value("player","active_campaign","circuit")
	cfg.set_value("player","positions",{"circuit":"Relay"})
	cfg.set_value("player","arrows",true)
	var scene = Game.instantiate()
	scene.testing = true
	scene.profile = Profile.new(true,cfg)
	root.add_child(scene)
	check(scene.unlocked("forest") and scene.unlocked("circuit") and not scene.unlocked("reef"),"old biome access")
	check(scene.campaign == "circuit" and scene.levels[scene.index].title == "Relay","resume migrated title")
	check(scene.profile.values.controls == "arrows","preserve arrow controls")
	check(scene.cleared("default")+scene.cleared("forest")+scene.cleared("circuit")==16,"credit moved puzzles once")
	for level in scene.levels:
		if level.title not in scene.profile.values.complete:
			scene.profile.values.complete.append(level.title)
	check(scene.unlocked("reef"),"advance without backtracking")
	scene.free()

func check_pace() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("player","relaxed",true)
	var phone := SubViewport.new()
	phone.size = Vector2i(1170,2532)
	root.add_child(phone)
	var scene = Game.instantiate()
	scene.testing = true
	scene.profile = Profile.new(true,cfg)
	scene.profile.values.tutorial = false
	phone.add_child(scene)
	scene.set_process(false)
	scene.action("campaign")
	await process_frame
	check(phone.oversampling_override == 3.0,"high density text")
	check(is_equal_approx(scene.session.pace(),.75*.7),"saved pace scales Origins")
	var hits: Dictionary = scene.hud.hits
	check(not hits.has("pace_relaxed"),"saved preference skips picker")
	scene.free()
	scene = Game.instantiate()
	scene.testing = true
	scene.profile = Profile.new(true,ConfigFile.new())
	scene.profile.values.tutorial = false
	phone.add_child(scene)
	scene.set_process(false)
	scene.action("campaign")
	await process_frame
	hits = scene.hud.hits
	check(hits.has("pace_relaxed") and hits.has("pace_normal"),"pick pace on first Ready")
	scene.action("pace_relaxed")
	check(is_equal_approx(scene.session.pace(),.75*.7),"choose Relaxed before Play")
	if hits.has("pace_normal"):
		scene.pointer(2,hits.pace_normal.get_center()*scene.hud.scale,true)
	check(scene.briefing and scene.session.pace() == .75,"pace selection waits for Play")
	scene.advance_briefing()
	check(scene.profile.values.pace_confirmed,"Play confirms the pace")
	scene.load_level(1)
	await process_frame
	check(scene.briefing and not hits.has("pace_normal") and hits.has("advance_briefing"),"next Ready skips pace")
	scene.load_level(0)
	scene.advance_briefing()
	for attempt in 3:
		scene.session.steer(Vector2i.UP)
		for frame in 26:
			scene._process(.08)
		await process_frame
		check(scene.losses == attempt+1 and hits.has("relaxed_retry") == (attempt == 2),"offer Relaxed on third loss")
		if attempt < 2:
			scene.action("continue")
	scene.action("relaxed_retry")
	check(scene.session.relaxed and scene.losses == 0 and not scene.session.started,"relaxed retry awaits steering")
	scene.action("settings")
	var run = scene.session
	scene.action("pace")
	check(scene.session == run and not run.relaxed,"settings changes active pace in place")
	scene.action("close")
	for attempt in 3:
		scene.session.steer(Vector2i.UP)
		for frame in 26:
			scene._process(.08)
		await process_frame
		check(not hits.has("relaxed_retry"),"same level cannot offer twice")
		if attempt < 2:
			scene.action("continue")
	for key in scene.profile.values:
		cfg.set_value("player",key,scene.profile.values[key])
	var saved = Profile.new(true,cfg)
	check(saved.values.pace_confirmed and saved.values.pace_suggestions == ["Awakening"],"remember pace and suggestion across launches")
	scene.action("pace")
	scene.start_classic()
	check(not scene.session.relaxed and scene.session.pace() == 1.0,"Classic keeps its own speed")
	phone.free()

func check_swipes() -> void:
	var phone := SubViewport.new()
	phone.size = Vector2i(390,844)
	root.add_child(phone)
	var scene = Game.instantiate()
	scene.testing = true
	scene.profile = Profile.new(true,ConfigFile.new())
	scene.profile.values.tutorial = false
	phone.add_child(scene)
	scene.action("campaign")
	scene.advance_briefing()
	check(scene.profile.values.controls == "swipe" and scene.session.pace() == .75,"easy mobile start")
	scene.pointer(1,Vector2(4,280),true)
	scene.drag(1,Vector2(140,280))
	check(scene.steering.owner == -1 and not scene.session.started,"ignore system Back swipe")
	scene.pointer(1,Vector2(143,280),true)
	scene.drag(2,Vector2(180,280))
	scene.drag(1,Vector2(148,274))
	check(not scene.session.started,"ignore other fingers and jitter")
	scene.drag(1,Vector2(145,260))
	scene.drag(1,Vector2(125,261))
	check(scene.session.turns.pending == [Vector2i.UP,Vector2i.LEFT],"two short continuous swipes above midpoint")
	scene.pointer(1,Vector2(125,261),false)
	scene.action("pause")
	check(scene.steering.owner == -1 and scene.session.turns.pending.is_empty(),"pause clears swipe")
	phone.free()

func check_home_tabs() -> void:
	var phone := SubViewport.new()
	root.add_child(phone)
	var scene = Game.instantiate()
	scene.testing = true
	scene.profile = Profile.new(true, ConfigFile.new())
	phone.add_child(scene)
	for campaign in scene.campaigns.values():
		for level in campaign:
			scene.profile.values.complete.append(level.title)
	for size in [Vector2i(390,844), Vector2i(570,1168), Vector2i(740,320), Vector2i(970,560),
			Vector2i(540,560), Vector2i(390,360), Vector2i(320,568)]:
		phone.size = size
		scene.refresh()
		scene.action("biome/volcano")
		await process_frame
		check(scene.hud.hits.settings.end.y <= scene.hud.bounds.y-30, "home credit clearance")
		if scene.hud.portrait:
			var mascot = scene.hud.landing
			var height: float = mascot.texture.get_height()*mascot.scale.y*.59
			check(height <= scene.hud.bounds.y*.29, "portrait mascot leaves room for controls")
			var tabs: Rect2 = scene.hud.hits["biome/default"]
			var campaign_card: Rect2 = scene.hud.hits.campaign
			var classic_card: Rect2 = scene.hud.hits.classic
			check(tabs.size.y >= 54 and tabs.end.y < campaign_card.position.y, "portrait biome selector")
			check(classic_card.position.y-campaign_card.end.y >= 14, "portrait card spacing")
		var right := 0.0
		for id in scene.CAMPAIGNS:
			var tab: Rect2 = scene.hud.hits.get("biome/"+id,Rect2())
			check(tab.size.x >= 44 and tab.size.y >= 44, "phone biome touch target "+id)
			check(tab.position.x >= right and tab.end.x <= scene.hud.bounds.x, "phone biome spacing "+id)
			right = tab.end.x
			check(scene.hud.hit(tab.get_center()*scene.hud.scale) == "biome/"+id,"phone biome input "+id)
	# The canvas fills the phone, but the system bars consume 80 and 32 pixels.
	phone.size = Vector2i(570,1280)
	scene._on_safe_area([0.0,80.0/1280,1.0,1168.0/1280])
	scene.refresh()
	await process_frame
	check(scene.hud.position == Vector2(0,80), "status bar inset")
	check((scene.hud.bounds*scene.hud.scale).is_equal_approx(Vector2(570,1168)), "safe menu size")
	check(scene.hud.sky.get_global_rect().is_equal_approx(Rect2(0,0,570,1280)), "edge-to-edge sky")
	var tap := InputEventScreenTouch.new()
	tap.position = scene.hud.to_global(scene.hud.hits["biome/reef"].get_center())
	tap.pressed = true
	scene._input(tap)
	check(scene.preview == "reef", "touch uses inset coordinates")
	scene._on_safe_area([0.0,0.0,1.0,1.0])
	phone.size = Vector2i(320,568)
	scene.refresh()
	check(scene.hud.position == Vector2.ZERO, "insets cleared after resize")
	# Switch again mid-slide. Colors and touch targets follow the same weights.
	var landing = scene.hud.landing
	scene.profile.values.motion = false
	scene.action("biome/default")
	await process_frame
	check(landing._accent.is_equal_approx(scene.hud.accent_color), "instant biome color")
	var start_color: Color = landing._accent
	scene.profile.values.motion = true
	scene.action("biome/forest")
	await process_frame
	landing._fade.pause()
	landing._fade.custom_step(.10)
	await process_frame
	var middle: Color = landing._accent
	check(not middle.is_equal_approx(start_color) and not middle.is_equal_approx(scene.hud.accent_color), "intermediate menu color")
	var first_tab: Rect2 = scene.hud.hits["biome/default"]
	var second_tab: Rect2 = scene.hud.hits["biome/forest"]
	check(first_tab.size.x > 54 and second_tab.size.x > 54 and is_equal_approx(first_tab.end.x,second_tab.position.x), "shared label space")
	scene.action("biome/reef")
	await process_frame
	var progress: float = landing._weights[landing.PALETTES.find("reef")]
	check(landing._accent.is_equal_approx(middle.lerp(scene.hud.accent_color,progress)), "interrupted fade starts from current color")
	landing._fade.custom_step(.25)
	await process_frame
	check(landing._accent.is_equal_approx(scene.hud.accent_color) and not landing.blending(), "settled menu color")
	# Interrupt the first transition before it settles, then reverse.
	scene.action("settings")
	check(scene.hud.motion.offset.x > 0, "settings enters from right")
	await process_frame
	var hud = scene.hud
	var back: Rect2 = hud.hits.home
	var point: Vector2 = hud.hits.controls.get_center()*hud.scale
	check(hud.scroll_limit > 0 and not hud.hits.has("language"),"short phone clips settings")
	scene.pointer(1,point,true)
	scene.drag(1,point-Vector2(0,240))
	scene.pointer(1,point-Vector2(0,240),false)
	await process_frame
	check(scene.profile.values.controls == "swipe" and hud.settings_offset == hud.scroll_limit,"drag scrolls without changing controls")
	check(hud.hits.home.position.y == back.position.y,"Back stays pinned")
	var language: Rect2 = scene.hud.hits.language
	check(scene.hud.hit(language.get_center()*scene.hud.scale) == "language", "moving menu receives taps")
	scene.action("language")
	scene.action("language_back")
	check(scene.menu == "settings" and scene.hud.motion.offset.x < 0, "reverse interrupted submenu")
	scene.action("motion")
	scene.action("home")
	check(scene.hud.motion.offset == Vector2.ZERO and scene.hud.self_modulate.a == 1, "instant reduced motion navigation")
	phone.free()

func check_preview_back() -> void:
	var phone := SubViewport.new()
	phone.size = Vector2i(390,844)
	root.add_child(phone)
	var scene = Game.instantiate()
	scene.testing = true
	scene.profile = Profile.new(true, ConfigFile.new())
	phone.add_child(scene)
	scene.action("campaign")
	await process_frame
	check(not scene.tips.is_empty() and scene.navigation_path() == "home/run", "tutorial has Home as parent")
	check(scene.hud.hits.has("home") and not scene.hud.hits.has("pause"), "tutorial Home icon")
	scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(scene.menu.is_empty() and scene.session.paused, "focus loss preserves tutorial")
	scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(scene.at_home and scene.profile.values.seen_tips.is_empty(), "Back leaves tutorial without acknowledging")
	scene.navigate_to("home/run")
	check(scene.briefing and not scene.tips.is_empty() and scene.menu.is_empty(), "Forward restores tutorial")
	while not scene.tips.is_empty():
		scene.advance_briefing()
	scene.action("levels")
	scene.go_back()
	check(scene.briefing and scene.menu.is_empty(), "level picker returns to Ready")
	scene.go_back()
	check(scene.at_home, "Ready Back goes Home")
	for mode in ["campaign","classic"]:
		scene.profile.values.tutorial = false
		scene.action(mode)
		await process_frame
		check(scene.briefing and scene.hud.hits.has("home") and not scene.hud.hits.has("pause"), mode+" Ready toolbar")
		check(not scene.hud.hits.has("modes"),mode+" no toolbar mode picker")
		scene.pointer(1,scene.hud.hits.run_info.get_center()*scene.hud.scale,true)
		check(scene.at_home and scene.session.paused, mode+" Ready header returns Home")
		scene.action(mode)
		await process_frame
		scene.pointer(1,scene.hud.hits.home.get_center()*scene.hud.scale,true)
		check(scene.at_home and scene.session.paused, mode+" Home icon")
		scene.action(mode)
		scene.key(KEY_ESCAPE)
		check(scene.at_home, mode+" Ready Esc")
		scene.action(mode)
		scene.advance_briefing()
		await process_frame
		check(scene.navigation_path() == "home/run/play" and scene.hud.hits.has("pause") and not scene.hud.hits.has("home"), mode+" Play restores Pause")
		scene.pointer(1,scene.hud.hits.run_info.get_center()*scene.hud.scale,true)
		await process_frame
		check(scene.menu == "pause" and scene.session.paused, mode+" header pauses play")
		check(scene.hud.hits.has("modes") and scene.hud.hits.has("levels") == (mode == "campaign"),mode+" Pause pickers")
		scene.action("close")
		scene.go_back()
		check(scene.menu == "pause", mode+" Back after Play pauses")
		scene.go_back()
		check(scene.at_home, mode+" paused Back goes Home")
	phone.free()

func check_ready_zoom() -> void:
	var phone := SubViewport.new()
	phone.size = Vector2i(390, 844)
	root.add_child(phone)
	var scene = Game.instantiate()
	scene.testing = true
	scene.profile = Profile.new(true, ConfigFile.new())
	scene.profile.values.tutorial = false
	phone.add_child(scene)
	scene.set_process(false)
	for mode in ["classic", "campaign"]:
		scene.action(mode)
		check(not scene.hud.minimap.visible, mode+" hides minimap during Ready")
		var overview: Transform2D = scene.board.transform
		scene.advance_briefing()
		check(scene.board.transform.is_equal_approx(overview), mode + " starts from overview")
		scene._process(scene.ZOOM_TIME * .5)
		var midway: Transform2D = scene.board.transform
		scene._process(scene.ZOOM_TIME * .5)
		var target: Transform2D = scene.board.transform
		var map = scene.hud.minimap
		check(map.visible, mode+" shows minimap in follow view")
		var cells := Vector2(scene.session.world.width,scene.session.world.height)
		var panel := Rect2(map.position,cells*map.unit).grow(map.PAD)
		var area: Rect2 = scene.hud.area
		check(absf(area.end.x-panel.end.x-16.0) <= .51 and panel.position.y == 66,mode+" minimap below toolbar")
		check(map.clearance(panel,panel.get_center(),50) == 0 and map.clearance(panel,area.get_center(),50) == 1,mode+" minimap proximity")
		var head := Vector2(scene.session.world.body.front()) + Vector2.ONE*.5
		check(map.camera.has_point(head), mode+" camera frame contains the head")
		check(target.x.x > midway.x.x and midway.x.x > overview.x.x, mode + " zooms progressively")
		check(midway.origin.is_equal_approx(overview.origin.lerp(target.origin, .5)), mode + " pans with zoom")
		scene.refresh()
		check(scene.board.transform.is_equal_approx(target) and not scene.session.started, mode + " settles before input")
		scene.action("pause")
		scene.refresh()
		check(not map.visible, mode+" hides minimap while paused")
		var frozen: float = scene.board.clock
		scene._process(.05)
		scene.refresh()
		check(scene.board.clock == frozen,mode+" pause holds animation time")
		scene.action("close")
		scene._process(.05)
		scene.refresh()
		check(is_equal_approx(scene.board.clock,frozen+.05),mode+" refresh cannot double advance")
		scene.action("home")
	scene._select_campaign("forest")
	scene.load_level(10)
	scene.advance_briefing()
	scene._process(scene.ZOOM_TIME)
	var minimap = scene.hud.minimap
	var room := Vector2(scene.session.world.width,scene.session.world.height)
	var panel_bottom: float = minimap.position.y + room.y*minimap.unit + minimap.PAD
	check(minimap.visible and panel_bottom < scene.board.global_position.y,"Treetops clears minimap")
	check(scene.board.scale.x == 50 and scene.board.global_position.y+room.y*50 <= scene.hud.area.end.y,"Treetops preserves zoom and footer")
	scene._select_campaign("default")
	scene.load_level(3)
	check(scene.briefing and scene.session.paused and scene.tips.is_empty(), "Ready with tutorial off")
	var size := Vector2(scene.session.world.width, scene.session.world.height)
	var bounds := Rect2(scene.board.position, size * scene.board.scale)
	check(Rect2(Vector2.ZERO, scene.window_area.size).encloses(bounds), "entire new map visible")
	scene.advance_briefing()
	scene.session.steer(Vector2i.RIGHT)
	scene._process(.04)
	check(scene.session.world.tick == 1, "steering during zoom starts immediately")
	for frame in 8:
		scene._process(.04)
		for group in scene.objective_hints.groups:
			if group.count == 1:
				var target: Vector2 = scene.board.transform * (Vector2(group.cell) + Vector2(.5,.5))
				check(group.target.is_equal_approx(target), "marker follows zoom")
	var follow: Transform2D = scene.board.transform
	scene.refresh()
	check(scene.board.transform.is_equal_approx(follow), "moving camera settles without a jump")
	var active = scene.session
	scene.action("pause")
	scene.action("settings")
	scene.action("campaign_follow")
	scene.refresh()
	check(active.paused and scene.session == active and scene.profile.values.classic_follow,"campaign camera independent of Classic")
	scene.action("close")
	scene.refresh()
	check(not scene.hud.minimap.visible and scene.board.scale.x < follow.x.x,"campaign full map hides minimap")
	phone.size = Vector2i(844,390)
	scene.refresh()
	var fit: float = scene.board.scale.x
	scene.action("campaign_follow")
	scene.refresh()
	check(scene.board.scale.x > fit and scene.hud.minimap.visible,"landscape campaign follow")
	phone.size = Vector2i(390,844)
	scene.action("home")
	scene.profile.values.motion = false
	scene.action("classic")
	scene.advance_briefing()
	var instant: Transform2D = scene.board.transform
	scene._process(scene.ZOOM_TIME)
	check(scene.board.transform.is_equal_approx(instant), "reduced motion skips zoom")
	check(scene.hud.minimap.visible, "Classic follow still shows minimap with reduced motion")
	scene.action("classic_follow")
	scene.refresh()
	check(not scene.hud.minimap.visible, "Full map hides minimap")
	scene.profile.values.motion = true
	scene.load_level(0)
	scene.advance_briefing()
	scene.session.steer(Vector2i.UP)
	for frame in 26:
		scene._process(.08)
	await process_frame
	check(scene.session.world.status == "lost" and scene.hud.hits.has("continue"),"touch retry available")
	if scene.hud.hits.has("continue"):
		scene.pointer(2,scene.hud.hits["continue"].get_center()*scene.hud.scale,true)
		scene.pointer(2,Vector2.ZERO,false)
		scene._process(.08)
		check(not scene.briefing and not scene.session.paused and scene.session.world.tick == 0,"touch retry skips Ready")
		check(scene.board.effects.is_empty() and scene.board.dive == 0,"retry clears terminal animation")
		scene.key(KEY_RIGHT)
		scene._process(.02)
		check(scene.session.world.tick == 1,"first direction starts retry immediately")
	phone.free()

func run():
	check_upgrade()
	check_swipes()
	await check_pace()
	await check_home_tabs()
	await check_preview_back()
	check_ready_zoom()
	var cfg := ConfigFile.new()
	check(Profile.new(true,cfg).values.campaign_follow and not Profile.new(false,cfg).values.campaign_follow,"campaign camera defaults")
	cfg.set_value("player","campaign_follow",false)
	check(not Profile.new(true,cfg).values.campaign_follow,"saved Campaign full map")
	check(Profile.new(true, cfg).values.classic_follow, "Mobile Classic defaults to Follow snake")
	cfg.set_value("player", "classic_follow", false)
	check(not Profile.new(true, cfg).values.classic_follow, "Mobile respects saved Full map")
	cfg.set_value("player", "classic_follow", true)
	check(Profile.new(false, cfg).values.classic_follow, "Desktop respects saved Follow snake")
	game = Game.instantiate()
	game.profile = Profile.new(false, ConfigFile.new())
	game.testing = true
	game.profile.values.tutorial = true
	game.profile.values.seen_tips = []
	game.profile.values.active_campaign = ""
	game.profile.values.complete = []
	game.profile.values.positions = {"default": 0}
	var screen := SubViewport.new()
	screen.size = Vector2i(390,844)
	root.add_child(screen)
	screen.add_child(game)
	game.set_process(false)
	game.profile.values.motion = true
	check(game.at_home and not game.session and not game.window_area.visible,"launch at home")
	check_native_back()
	press(KEY_L)
	press(KEY_ESCAPE)
	press(KEY_R)
	check(game.menu == "home" and not game.session,"no accidental launch")
	game.select_classic = true
	await process_frame
	var classic_card: Rect2 = game.hud.hits.classic
	var battle := Vector2(classic_card.get_center().x,classic_card.end.y+36)
	finger(1,battle*game.hud.scale)
	check(game.menu == "home" and not game.session and not game.hud.hits.has("battle"),"Battle stays disabled")
	finger(1,game.hud.hits.settings.get_center()*game.hud.scale)
	await process_frame
	check(game.menu == "settings" and not game.session,"settings before play")
	check(not game.profile.values.colorblind,"portal markers default off")
	finger(1,game.hud.hits.colorblind.get_center()*game.hud.scale)
	check(game.profile.values.colorblind,"enable portal markers from Home")
	check(not game.hud.hits.has("retry") and game.hud.hits.has("classic_follow"),"preferences only")
	check(game.hud.hits.has("controls") and game.profile.values.controls == "joystick","Home defaults to joystick")

	finger(1,game.hud.hits.tutorial.get_center()*game.hud.scale)
	check(not game.profile.values.tutorial,"disable tutorial from Home")
	game.action("tutorial")
	var camera: Rect2 = game.hud.hits.classic_follow
	check(camera.size == game.hud.hits.language.size,"camera uses a full settings row")
	finger(1,camera.get_center()*game.hud.scale)
	check(game.profile.values.classic_follow and game.menu == "settings","follow from Home")
	finger(1,camera.get_center()*game.hud.scale)
	check(not game.profile.values.classic_follow,"restore full map from Home")
	finger(1,game.hud.hits.motion.get_center()*game.hud.scale)
	check(not game.profile.values.motion,"change preference on Home")
	game.action("motion")
	press(KEY_L)
	press(KEY_ENTER)
	check(game.menu == "settings","language selection returns to settings")
	await process_frame
	finger(1,game.hud.hits.home.get_center()*game.hud.scale)
	check(game.menu == "home" and game.select_classic and not game.session,"Back preserves mode")
	game.select_classic = false
	await process_frame
	check(game.preview.is_empty() and game.hud.sky.visible,"fresh Home has no biome")
	press(KEY_RIGHT)
	check(game.preview == "default","first arrow previews Origins")
	press(KEY_RIGHT)
	check(game.preview == "default","right skips locked biomes")
	press(KEY_LEFT)
	check(game.preview == "default","left skips locked biomes")
	await process_frame
	for id in ["forest","circuit","reef","glacier","volcano"]:
		check(not game.hud.hits.has("biome/"+id),"no locked tab for "+id)
		game.action("biome/"+id)
		check(game.preview == "default","ignore locked selection "+id)
	check(game.hud.hits.has("campaign") and game.hud.hits.has("classic"),"playable modes stay enabled")
	press(KEY_ESCAPE)
	check(game.preview.is_empty(),"cancel restores neutral Home")
	press(KEY_ENTER)
	check(not game.at_home and not game.session.started,"wait for input after selection")
	var original = game.session
	press(KEY_P)
	await process_frame
	var home: Rect2 = game.hud.hits.home
	var retry: Rect2 = game.hud.hits.retry
	check(home.position.y == retry.position.y and home.end.x < retry.position.x,"Home left of Restart")
	finger(1,home.get_center()*game.hud.scale)
	game._process(.1)
	check(game.preview == "default" and game.profile.values.active_campaign == "default","first puzzle persists before a clear")
	check(game.at_home and original.paused,"home pauses active map")
	press(KEY_P)
	check(game.menu == "settings" and original.paused,"settings keep attempt paused")
	press(KEY_ESCAPE)
	check(game.menu == "home" and original.paused,"leave settings without resuming")
	game.action("campaign")
	check(game.session == original and original.paused and game.briefing,"Home opens preview")
	finger(2,Vector2(300,300))
	move(2,Vector2(380,300))
	check(not original.started and game.steering.owner == -1,"preview rejects drags")
	finger(2,Vector2.ZERO,true)
	finish_briefing()
	game.profile.values.seen_tips = []
	check_languages()
	await check_tutorial()
	await check_modes()
	await check_arrows()
	patrol_contact([Vector2i(4,0),Vector2i(3,0)], .5, Vector2(350,50))
	patrol_contact([Vector2i(3,1),Vector2i(3,0)], 1.0-sqrt(.5), Vector2(350,50)+Vector2(-50,50)*sqrt(.5))
	patrol_contact([Vector2i(3,0),Vector2i(2,0)], 0.0, Vector2(300,50))
	patrol_contact([Vector2i(1,1),Vector2i(1,0)], 0.0, Vector2(150,100))
	game.load_level(0)
	finish_briefing()
	await process_frame
	press(KEY_RIGHT)
	game._process(.03)
	var part: Vector2 = game.hud.grip_offset
	check(part.x > 0 and part.x < game.hud.RADIUS*.52 and part.y == 0,"grip moves on press")
	check(game.session.world.tick == 1,"steering starts before grip settles")
	press(KEY_UP)
	game._process(.02)
	check(game.hud.grip_offset.x > 0 and game.hud.grip_offset.y < 0,"retarget mid-slide")
	game._process(.1)
	check(game.hud.grip_offset.is_equal_approx(Vector2.UP*game.hud.RADIUS*.52),"grip reaches arrow")
	for code in [KEY_RIGHT,KEY_UP]:
		var release := InputEventKey.new()
		release.keycode = code
		game._input(release)
	game._process(.03)
	check(game.hud.grip_offset.y < 0 and game.hud.grip_offset.y > -game.hud.RADIUS*.52,"grip recenters gradually")
	game._process(.1)
	check(game.hud.grip_offset == Vector2.ZERO,"grip centered")
	game.profile.values.motion = false
	press(KEY_LEFT)
	game._process(.01)
	check(game.hud.grip_offset.is_equal_approx(Vector2.LEFT*game.hud.RADIUS*.52),"reduced motion skips slide")
	game.profile.values.motion = true
	game.load_level(0)
	finish_briefing()
	press(KEY_UP,true)
	check(not game.session.started,"keyboard repeat")
	var view: Vector2 = game.hud.bounds * game.hud.scale
	var start := view * Vector2(.5,.75)
	for fraction in [Vector2(.02,.75), Vector2(.98,.75), Vector2(.5,.99), Vector2(.5,.3)]:
		finger(3,view * fraction)
		check(game.steering.owner == -1,"no joystick on gesture start "+str(fraction))
		move(3,start)
		check(not game.session.started and game.steering.owner == -1,"dragging inward stays ignored")
		finger(3,Vector2.ZERO,true)
	game.pointer(game.Steering.MOUSE_POINTER,view * Vector2(.5,.3),true)
	check(game.steering.owner == game.Steering.MOUSE_POINTER,"mouse still works above midpoint")
	game.pointer(game.Steering.MOUSE_POINTER,Vector2.ZERO,false)
	finger(4,start)
	move(5,start + Vector2(50,0))
	check(not game.session.started,"foreign finger")
	move(4,Vector2(view.x-2,start.y))
	finger(4,Vector2.ZERO,true)
	move(4,start + Vector2(0,-100))
	check(game.session.started and game.session.turns.pending.is_empty(),"touch forward and cancellation")
	press(KEY_W)
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	game._process(5)
	check(game.menu=="pause" and game.session.turns.pending.is_empty() and game.session.world.tick==0,"focus loss")
	press(KEY_ESCAPE)
	var attempt = game.session
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.menu == "pause" and attempt.paused,"Back pauses live play")
	game.action("levels")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.menu == "pause" and attempt.paused,"Back from levels keeps play paused")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.at_home and attempt.paused,"Back from pause returns Home")
	game.action("campaign")
	check(game.briefing and attempt.paused,"Back keeps the attempt paused until Resume")
	press(KEY_ENTER)
	check(game.session == attempt and not attempt.paused,"Back preserves the same attempt")
	for i in 44:
		game._process(.095)
	check(game.session.world.status=="lost","wall loss")
	game._process(.1)
	game._process(.1)
	check(game.hud.result.elapsed == game.hud.result.DELAY, "Campaign result ready")
	await process_frame
	check(game.hud.backdrop.visible, "result backdrop")
	game.action("levels")
	game.action("close")
	check(game.menu.is_empty() and game.session.world.status == "lost","level picker back to loss")
	check(game.navigation_path() == "home/run","results replace play")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.at_home and game.menu == "home","Back leaves results")
	game.navigate_to("home/run")
	check(not game.at_home and game.menu.is_empty() and game.session.world.status == "lost","Forward restores results")
	press(KEY_ESCAPE)
	check(game.at_home,"escape goes home on loss")
	game.action("campaign")
	check(game.session.world.status == "playing" and game.hud.result.elapsed == 0,"home clears loss")
	press(KEY_R)
	check(not game.session.started and game.session.world.tick==0 and game.session.tape=="","restart")
	press(KEY_F2)
	press(KEY_SLASH)
	check(game.session.world.body.size()==4,"debug length")
	press(KEY_PERIOD)
	check(game.session.world.tick==1 and game.session.paused,"debug single-step")
	var temp := "user://test-%d.json" % OS.get_process_id()
	game.inspector.recording = temp
	press(KEY_F6)
	press(KEY_R)
	press(KEY_F7)
	for i in 4:
		game._process(.09)
	check(game.session.world.body.size()==4 and game.session.world.tick==1 and game.session.paused,"resume saved replay")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	press(KEY_F2)
	var baseline := []
	for motion in [true,false]:
		game.profile.values.motion = motion
		game.profile.values.sound = motion
		var trace := []
		for i in game.levels.size():
			check(game.index == i,"campaign order")
			check(game.briefing and game.session.paused,"campaign level opens with preview")
			finish_briefing()
			var level = game.levels[i]
			for letter in level.solution:
				if letter != ".":
					press(MOVES[letter])
				var tick: int = game.session.world.tick
				for f in 6:
					game._process(.071251)
					if game.session.world.tick > tick:
						break
				var w = game.session.world
				trace.append([w.tick,w.body.duplicate(),w.status,w.breaks.duplicate(),w.door_open,w.events.duplicate()])
			check(game.session.world.status=="won","win "+level.title)
			check(game.board.t < .26 and game.board.pending_win == motion,"begin exit step "+level.title)
			var arrival_tick: int = game.session.world.tick
			for f in 6:
				if game.board.t == 1.0:
					break
				var before: float = game.board.t
				game._process(.071251)
				check(game.board.t > before and game.board.t-before < .251,"continuous exit "+level.title)
			check(game.board.t == 1.0 and not game.board.pending_win,"arrive at arrow "+level.title)
			check(game.hud.result.elapsed < game.hud.result.DELAY,"show exit before result")
			for delay in 5:
				game._process(.1)
			check(game.hud.result.elapsed == game.hud.result.DELAY,"win overlay ready")
			check(game.board.dive == (1.0 if motion else 0.0),"exit dive respects motion "+level.title)
			game.action("levels")
			game.action("close")
			check(game.menu.is_empty() and game.session.world.status=="won","back to win overlay")
			check(game.session.world.tick == arrival_tick,"no extra winning tick")
			if game.finished:
				check(game.unlocked("forest"),"all clears unlock Forest")
				press(KEY_ENTER)
				check(game.campaign == "forest" and game.index == 0 and game.cleared("forest") == 0,"start next campaign")
				check(game.board.biome.snake != game.board.Snake.MINT,"gold forest snake")
				game.load_level(3)
				game.action("home")
				await process_frame
				check(game.hud.hits.has("biome/default") and game.hud.hits.has("biome/forest"),"both unlocked biomes visible")
				var tab: Rect2 = game.hud.hits.get("biome/default",Rect2())
				finger(7,tab.get_center()*game.hud.scale)
				game.action("campaign")
				check(game.index == game.levels.size()-1 and game.campaign == "default","restore Origins position")
				game.action("home")
				check(game.preview == "forest","unfinished campaign survives Origins replay")
				press(KEY_ENTER)
				check(game.index == 3 and game.campaign == "forest","restore Forest position")
				game.action("home")
				press(KEY_LEFT)
				press(KEY_ENTER)
				game.load_level(0)
			else:
				press(KEY_ENTER)
		check(game.index==0,"campaign wrap")
		if motion:
			baseline = trace
		else:
			check(baseline == trace,"presentation independence")
	press(KEY_F2)
	press(KEY_F8)
	for i in 48:
		game._process(.095)
	check(game.session.world.status=="won" and game.session.modified,"developer replay")
	check(game.board.t == 1.0,"replay finishes the exit glide")
	check_campaign_order()
	check_classic_biome()
	print("Player scene — Origins twice, %d ticks per run, Forest and unlocks, %d errors" % [baseline.size(),failures])
	check(game.cues.clips.has("spikes") and not game.cues.clips.has("warning"), "only spike activation sounds")
	for cue in game.cues.NOTES:
		check(game.cues.clips[cue].get_length()>0, "audio "+cue)
	screen.queue_free()
	await process_frame
	quit(int(failures>0))
