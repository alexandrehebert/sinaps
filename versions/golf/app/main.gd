extends Node2D

const Motion = preload("res://presentation/motion.gd")
const Languages = preload("res://localization/languages.gd")
const Classic = preload("res://levels/classic.gd")
const Session = preload("res://app/session.gd")
const Framing = preload("res://presentation/framing.gd")
const Steering = preload("res://input/steering.gd")
const Catalog = preload("res://levels/catalog.gd")
const CAMPAIGNS = Catalog.CAMPAIGNS
const ZOOM_TIME := Motion.ZOOM
var campaigns := {}
var campaign := "default"
var preview := "":
	set(id):
		preview = id
		hud.apply_biome(id)
var finished := false
var losses := 0
var levels: Array = []
var profile := preload("res://app/profile.gd").new()
var steering := Steering.new()
var keyboard := preload("res://input/keyboard.gd").new()
var at_home := true
var hud := preload("res://ui/hud.gd").new()
var horizon := preload("res://presentation/horizon.gd").new()
var window_area := Control.new()
var board := preload("res://presentation/board.gd").new()
var objective_hints := preload("res://ui/objective_hints.gd").new()
var inspector := preload("res://debug/inspector.gd").new()
var cues := preload("res://audio/cues.gd").new()
var meter := preload("res://debug/meter.gd").new()
var session
var tips: Array[String] = []
var tip_count := 0
var briefing := false
var zoom_elapsed := ZOOM_TIME
var zoom_from := Transform2D.IDENTITY
var index := 0
var menu := "":
	set(page):
		hud.motion.start(hud,menu,page)
		menu = page
var select_classic := false
var language := "en"
var language_index := 0
var language_back := "pause"
var developer := false
var touch := false
var testing := false
var last_view := Vector2.ZERO
var history := preload("res://input/web_history.gd").new()
var safe_area := Rect2(0,0,1,1)
var _safe_area_callback: JavaScriptObject

func _on_safe_area(args: Array) -> void:
	var rect := Rect2(args[0],args[1],args[2],args[3])
	if rect != safe_area:
		safe_area = rect
		last_view = Vector2.ZERO

func _ready() -> void:
	if OS.has_feature("web"):
		var bridge := JavaScriptBridge.get_interface("sinapsSafeArea")
		if bridge:
			_safe_area_callback = JavaScriptBridge.create_callback(_on_safe_area)
			bridge.connectGame(_safe_area_callback)
	language = Languages.apply(profile.values.language, not testing)
	hud.game = self
	inspector.game = self
	window_area.clip_contents = true
	window_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window_area.add_child(board)
	objective_hints.board = board
	window_area.add_child(objective_hints)
	window_area.add_child(inspector)
	for child in [horizon,window_area, hud, cues]:
		add_child(child)
	keyboard.changed.connect(hud.queue_redraw)
	keyboard.refresh()
	touch = DisplayServer.is_touchscreen_available()
	for id in CAMPAIGNS:
		campaigns[id] = Catalog.all(id)
	_select_campaign(home_target())
	history.traversed.connect(navigate_to)
	history.start()
	show_menu("home")
	refresh()

func cleared(id: String) -> int:
	var count := 0
	for level in campaigns[id]:
		if level.title in profile.values.complete:
			count += 1
	return count

func unlocked(id: String) -> bool:
	var ids := CAMPAIGNS.keys()
	var target := ids.find(id)
	if target < 0:
		return false
	var access := maxi(0,ids.find(profile.values.legacy_access))
	for i in range(access,target):
		if cleared(ids[i]) < campaigns[ids[i]].size():
			return false
	return true

func next_campaign() -> String:
	var ids := CAMPAIGNS.keys()
	var following := ids.find(campaign) + 1
	return ids[following] if following < ids.size() else ""

func _select_campaign(id: String) -> void:
	campaign = id
	preview = id
	levels = campaigns[id]
	index = profile.level_index(id, levels)

func active_campaign() -> String:
	var current: String = profile.values.active_campaign
	if current in CAMPAIGNS and unlocked(current) and cleared(current) < campaigns[current].size():
		return current
	# Cleared puzzles may have moved to a still locked biome.
	for id in CAMPAIGNS:
		var count := cleared(id)
		if unlocked(id) and count > 0 and count < campaigns[id].size():
			return id
	return ""

func home_target() -> String:
	if not preview.is_empty():
		return preview
	var active := active_campaign()
	if not active.is_empty():
		return active
	for id in CAMPAIGNS:
		if cleared(id) < campaigns[id].size():
			return id
	return "default"

func _preview(id: String) -> void:
	if menu == "home" and unlocked(id):
		preview = id

func load_level(number: int, custom := {}) -> void:
	index = number
	_start(levels[index] if custom.is_empty() else custom, not custom.is_empty())

func start_classic() -> void:
	developer = false
	inspector.queue_redraw()
	_start(Classic.arena(randi()))

func restart() -> void:
	var quick: bool = session.world.status == "lost"
	if session.world.classic:
		start_classic()
	else:
		load_level(index)
	if quick and briefing and tips.is_empty():
		set_briefing(false)
		refresh()

func _start(definition: Dictionary, custom := false) -> void:
	cues.silence()
	finished = false
	meter.reset()
	if hud.result.elapsed > 0:
		hud.motion.finish(hud)
	hud.result.elapsed = 0.0
	hud.result.suggest = false
	at_home = false
	window_area.show()
	menu = ""
	hud.hits.clear()
	steering.reset()
	if not session or session.world.level.get("title") != definition.get("title") or custom or developer:
		losses = 0
	session = Session.new(definition)
	session.relaxed = profile.values.relaxed and not session.world.classic
	session.classic_biome = campaign
	if campaign == "default" and not session.world.classic and not custom:
		session.campaign_rate = lerpf(.75,1.0,float(index)/(levels.size()-1))
	hud.update_grip(hud.GRIP_TIME)
	session.modified = custom or developer
	prepare_tips()
	set_briefing(not session.modified)
	inspector.note = ""
	inspector.rate = 2
	if not developer and not custom:
		var values: Dictionary = profile.values
		var changed: bool = values.classic != session.world.classic
		values.classic = session.world.classic
		if not values.classic:
			changed = changed or str(values.positions.get(campaign, "")) != definition.title
			if cleared(campaign) < levels.size() and values.active_campaign != campaign:
				values.active_campaign = campaign
				changed = true
			values.positions[campaign] = definition.title
		if changed and not testing:
			profile.save()
	refresh()

# Inspect the actual puzzle because players can choose levels in any order.
func prepare_tips() -> void:
	tips.clear()
	tip_count = 0
	if not profile.values.tutorial or session.modified or session.started:
		return
	var w = session.world
	var present := {
		"classic": w.classic,
		"fruit": not w.classic and w.food.size() > w.shields.size() and campaign != "circuit",
		"current": not w.arrows.is_empty(),
		"bridge": not w.bridges.is_empty(),
		"shield": not w.shields.is_empty(),
		"charges": w.food.size() > w.shields.size() and campaign == "circuit",
		"keys": not w.keys.is_empty(),
		"rings": not w.portals.is_empty(),
		"switch": not w.switches.is_empty(),
		"plate": not w.plates.is_empty(),
		"stone": not w.boulders.is_empty() and not w.plates.is_empty(),
		"spikes": not w.traps.is_empty(),
		"timer": not w.timer_pads.is_empty(),
		"berry": not w.berries.is_empty(),
		"beam": not w.emitters.is_empty() and not w.level.get("pulse",false) and not w.switches.is_empty(),
		"block_beam": not w.emitters.is_empty() and not w.level.get("pulse",false) and w.switches.is_empty(),
		"pulse": w.level.get("pulse",false),
		"flow": not w.flows.is_empty(),
		"ice": not w.ice.is_empty(),
		"lava": not w.lava.is_empty(),
		"crossing": w.stone_beside(w.lava) != w.ABSENT,
		"rockfall": not w.lanes.is_empty(),
		"lever": not w.handles.is_empty(),
		"vent": not w.vents.is_empty(),
		"patrol": w.enemy != w.ABSENT,
	}
	for id in present:
		if present[id] and id not in profile.values.seen_tips:
			tips.append(id)
	tip_count = tips.size()

func set_briefing(active: bool) -> void:
	zoom_elapsed = ZOOM_TIME
	briefing = active
	if not at_home:
		history.sync(navigation_path())
	session.pause(active or not menu.is_empty())
	last_view = Vector2.ZERO
	hud.hits.clear()
	hud.queue_redraw()

func offer_pace() -> bool:
	return briefing and not profile.values.pace_confirmed and not session.world.classic and not session.started and not session.modified

func advance_briefing() -> void:
	if not briefing or not menu.is_empty():
		return
	if not tips.is_empty():
		profile.values.seen_tips.append(tips.pop_front())
		if not testing:
			profile.save()
		hud.hits.clear()
		hud.queue_redraw()
		return
	if offer_pace():
		profile.values.pace_confirmed = true
		if not testing:
			profile.save()
	set_briefing(false)
	if not session.started and motion_enabled():
		zoom_from = board.transform
		zoom_elapsed = 0.0
	refresh()

func _process(delta: float) -> void:
	hud.advance_toggles(delta)
	if at_home:
		refresh()
		return
	zoom_elapsed = minf(zoom_elapsed + delta, ZOOM_TIME)
	var swipe_demo: bool = not briefing and not session.started and profile.values.controls == "swipe" and hud.portrait
	if (swipe_demo or (briefing and not tips.is_empty())) and menu.is_empty() and motion_enabled():
		hud.queue_redraw()
	if steering.advance_feedback(delta):
		hud.queue_redraw()
	if developer and not session.paused and session.started and session.world.status == "playing":
		meter.frame()
	if session.advance(delta):
		after_step()
	refresh(delta)
	hud.result.advance(hud,delta)
	hud.update_grip(delta)

func after_step() -> void:
	hud.queue_redraw()
	var w = session.world
	if w.status != "playing":
		if w.status == "lost" and not w.classic and not session.modified and not session.relaxed:
			losses += 1
		else:
			losses = 0
		steering.reset()
		history.sync(navigation_path())
	if developer and not testing and w.status != "playing":
		meter.report(w,get_viewport_rect().size)
	cues.play(w.events,profile.values.sound,profile.values.haptics)
	if w.classic:
		if not session.modified and w.body.size() > profile.values.best_length:
			profile.values.best_length = w.body.size()
			if not testing:
				profile.save()
	elif w.status == "won" and not session.modified:
		if not w.level.title in profile.values.complete:
			profile.values.complete.append(w.level.title)
			finished = cleared(campaign) == levels.size()
			if not testing:
				profile.save()

func motion_enabled() -> bool:
	return profile.values.motion and not hud.landing.prefers_reduced_motion()

func refresh(delta := 0.0) -> void:
	var view := get_viewport_rect().size
	if view != last_view:
		if last_view != Vector2.ZERO:
			zoom_elapsed = ZOOM_TIME
		steering.reset()
		last_view = view
		hud.queue_redraw()
		var rect := hud.layout(view,safe_area)
		window_area.position = rect.position
		window_area.size = rect.size
	if at_home:
		return
	board.colorblind = profile.values.colorblind
	var animate := motion_enabled()
	board.sync(session.world,session.fraction(),not animate,campaign,delta if menu.is_empty() else 0.0)
	var cells := Vector2(session.world.width,session.world.height)
	var classic: bool = session.world.classic
	var follow: bool = profile.values.classic_follow if classic else profile.values.campaign_follow
	if briefing and not session.started:
		follow = false
	var unit := Framing.cell_size(window_area.size, cells, hud.portrait, follow, classic)
	board.scale = Vector2.ONE * unit
	board.position = Framing.origin(window_area.size, cells, unit, board)
	# Use spare portrait space above the controls without changing the zoom
	# or displacing a camera that already needs vertical travel.
	if hud.portrait:
		var margin := .5 if classic else Framing.MARGIN
		var spare := window_area.size.y - board.position.y - (cells.y+margin)*unit
		var offset := view.y*safe_area.get_center().y - window_area.get_global_rect().get_center().y
		board.position.y += clampf(offset*.67,0.0,maxf(0.0,spare))
	# Blend toward the live follow camera so steering works throughout the zoom.
	if zoom_elapsed < ZOOM_TIME:
		if not follow or not animate or unit <= zoom_from.get_scale().x:
			zoom_elapsed = ZOOM_TIME
		else:
			var weight := smoothstep(0.0, ZOOM_TIME, zoom_elapsed)
			board.transform = zoom_from.interpolate_with(board.transform, weight)
	horizon.sync(board,view,window_area.get_global_rect(),not (classic and follow))
	objective_hints.sync(window_area.size)
	hud.minimap.sync(follow,delta)
	inspector.transform = board.transform
	if developer:
		inspector.queue_redraw()
		hud.queue_redraw()

func show_menu(page: String, language_parent := "") -> void:
	hud.cancel_scroll()
	if page == "settings" and menu != "language":
		hud.settings_offset = 0.0
	hud.queue_redraw()
	hud.hits.clear()
	if page == "language":
		language_back = menu if at_home or menu == "settings" else "pause"
		if not language_parent.is_empty():
			language_back = language_parent
	if page == "pause" and at_home:
		page = "home"
	if page == "pause" and session and session.world.status != "playing":
		page = ""
	if page == "home":
		hud.minimap.hide()
		if not at_home or menu.is_empty():
			preview = active_campaign()
			select_classic = session.world.classic if session else profile.values.classic
		at_home = true
		window_area.hide()
		horizon.hide()
	elif page.is_empty():
		at_home = false
		window_area.show()
	menu = page
	if page == "language":
		language_index = Languages.NAMES.keys().find(profile.values.language) + 1
	if page == "modes":
		select_classic = session.world.classic
	steering.reset()
	if session:
		session.pause(briefing or not page.is_empty())
	history.sync(navigation_path())

# Preview, Pause and results sit one Back action from Home. Only active
# gameplay adds a history entry above the paused run.
func navigation_path() -> String:
	var path := "home" if at_home else "home/run"
	if menu == "language":
		if language_back == "settings":
			path += "/settings"
		return path + "/language"
	if menu in ["settings", "levels", "modes"]:
		return path + "/" + menu
	if menu.is_empty() and not briefing and session and session.world.status == "playing":
		return path + "/play"
	return path

func go_back() -> bool:
	if menu == "home":
		return false
	navigate_to(navigation_path().get_base_dir())
	return true

func navigate_to(path: String) -> void:
	var in_run := path.begins_with("home/run")
	if path == "home" or (in_run and not session):
		show_menu("home")
		return
	at_home = not in_run
	window_area.visible = in_run
	match path.get_file():
		"language":
			var parent := path.get_base_dir().get_file()
			show_menu("language","pause" if parent == "run" else parent)
		"run":
			show_menu("" if briefing else "pause")
		"play":
			show_menu("" if session.world.status == "playing" else "pause")
		"settings", "levels", "modes":
			show_menu(path.get_file())

func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if not go_back():
			get_tree().quit()
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_IN:
		keyboard.refresh()
	if session and session.world.status == "playing" and menu.is_empty() and not at_home and not briefing and what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		show_menu("pause")

func action(id: String) -> void:
	hud.queue_redraw()
	if id.begins_with("biome/"):
		_preview(id.trim_prefix("biome/"))
		return
	match id:
		"run_info":
			show_menu("home" if briefing else "pause")
		"home","settings","pause","levels","modes","language":
			show_menu(id)
		"language_back":
			show_menu(language_back)
		"close":
			show_menu("")
		"classic","campaign":
			var from_home := at_home
			var classic := id == "classic"
			var target := campaign
			if at_home:
				if not preview.is_empty() or not classic:
					target = home_target()
				if not unlocked(target):
					return
			var changed := target != campaign
			if changed:
				developer = false
				_select_campaign(target)
			else:
				preview = target
			var resume: bool = session and session.world.classic == classic and session.world.status == "playing" and (classic or not changed)
			if resume:
				session.classic_biome = campaign
				if from_home:
					prepare_tips()
					set_briefing(true)
				show_menu("")
				refresh()
			elif id == "classic":
				start_classic()
			else:
				load_level(index)
		"retry":
			restart()
		"continue":
			if not session.world.classic and session.world.status == "won":
				if finished:
					var following := next_campaign()
					if following.is_empty():
						show_menu("home")
					else:
						_select_campaign(following)
						load_level(index)
				else:
					var target := (index+1)%levels.size()
					if not session.modified and cleared(campaign) < levels.size():
						while levels[target].title in profile.values.complete:
							target = (target+1)%levels.size()
					load_level(target)
			else:
				restart()
		"pace","pace_normal","pace_relaxed","relaxed_retry":
			var relaxed: bool = not profile.values.relaxed if id == "pace" else id != "pace_normal"
			profile.values.relaxed = relaxed
			if id == "pace" or id == "relaxed_retry":
				profile.values.pace_confirmed = true
				last_view = Vector2.ZERO
			if session and not session.world.classic:
				session.relaxed = relaxed
			if relaxed:
				losses = 0
			if not testing:
				profile.save()
			if id == "relaxed_retry":
				restart()
		"advance_briefing":
			advance_briefing()
		"sound","tutorial","colorblind","motion","haptics","classic_follow","campaign_follow","controls":
			if id == "controls":
				var options = profile.CONTROLS
				profile.values.controls = options[(options.find(profile.values.controls)+1)%options.size()]
				steering.reset()
				last_view = Vector2.ZERO
			else:
				profile.values[id] = not profile.values[id]
			if id == "tutorial" and session:
				prepare_tips()
				if not tips.is_empty():
					set_briefing(true)
			if id == "sound" and not profile.values.sound:
				cues.silence()
			if not testing:
				profile.save()
		_:
			if id.begins_with("locale/"):
				var choice := id.trim_prefix("locale/")
				profile.values.language = choice
				language = Languages.apply(choice, not testing)
				hud.update_fonts()
				if not testing:
					profile.save()
				show_menu(language_back)
			elif id.is_valid_int() and int(id) < levels.size():
				load_level(int(id))

func key(code: int) -> void:
	hud.queue_redraw()
	if code == KEY_L:
		show_menu(language_back if menu == "language" else "language")
	elif menu == "language":
		var options := [""] + Languages.NAMES.keys()
		if code == KEY_ESCAPE:
			show_menu(language_back)
		elif code in [KEY_ENTER,KEY_SPACE]:
			action("locale/" + options[language_index])
		elif code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_TAB]:
			var cols := hud.language_columns()
			if code == KEY_DOWN:
				language_index = 1 if language_index == 0 else language_index + cols
				if language_index >= options.size():
					language_index = 0
			elif code == KEY_UP:
				language_index = options.size()-1 if language_index == 0 else maxi(0,language_index-cols)
			else:
				language_index = posmod(language_index + (-1 if code == KEY_LEFT else 1), options.size())
	elif menu == "home" and code in [KEY_LEFT, KEY_RIGHT, KEY_A, KEY_D]:
		var ids := CAMPAIGNS.keys().filter(unlocked)
		var step := -1 if code in [KEY_LEFT, KEY_A] else 1
		_preview(ids[posmod((0 if preview.is_empty() and step < 0 else ids.find(preview)) + step, ids.size())])
	elif menu == "settings" and code in [KEY_UP,KEY_DOWN,KEY_PAGEUP,KEY_PAGEDOWN]:
		var step := hud.settings_area.size.y*.8 if code in [KEY_PAGEUP,KEY_PAGEDOWN] else 52.0
		hud.scroll_by(-step if code in [KEY_UP,KEY_PAGEUP] else step)
	elif menu == "settings" and code in [KEY_ESCAPE,KEY_P,KEY_ENTER,KEY_SPACE]:
		show_menu("home" if at_home else "pause")
	elif menu == "home" and code == KEY_P:
		show_menu("settings")
	elif menu == "home" and code == KEY_ESCAPE:
		preview = active_campaign()
	elif menu in ["home","modes"] and code in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_A,KEY_S,KEY_D,KEY_TAB,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
		if code in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
			action("classic" if select_classic else "campaign")
		else:
			select_classic = not select_classic
	elif at_home:
		return
	elif menu.is_empty() and (briefing or session.world.status != "playing") and code == KEY_ESCAPE:
		show_menu("home")
	elif code in [KEY_ESCAPE,KEY_P]:
		show_menu("pause" if menu.is_empty() else "")
	elif code == KEY_R:
		restart()
	elif code == KEY_M:
		show_menu("" if menu == "modes" else "modes")
	elif not menu.is_empty():
		if code in [KEY_SPACE,KEY_ENTER]:
			show_menu("")
	elif code == KEY_F2 and not session.world.classic:
		set_briefing(false)
		tips.clear()
		developer = not developer
		inspector.queue_redraw()
		session.modified = true
		if not developer:
			load_level(index)
	elif developer and inspector.handle(code):
		return
	elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and session.world.status != "playing":
		action("continue")
	elif briefing:
		if code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
			advance_briefing()
	elif code == KEY_SPACE:
		show_menu("pause")
	elif Steering.KEYS.has(code) and session.world.status == "playing":
		steering.press_key(code)
		session.steer(Steering.KEYS[code])

func _input(event: InputEvent) -> void:
	# Pointer and steering code work in pixels relative to the safe rectangle.
	if hud.position != Vector2.ZERO and not event is InputEventKey:
		event = event.xformed_by(Transform2D(0.0,-hud.position))
	if event is InputEventKey and not event.echo:
		var code := keyboard.code(event)
		if event.pressed:
			touch = false
			key(code)
		elif Steering.KEYS.has(code):
			steering.release_key(code)
			hud.queue_redraw()
	elif event is InputEventScreenTouch:
		touch = true
		if event.canceled and event.index == hud.scroll_owner:
			hud.cancel_scroll()
			return
		if not event.pressed and not event.canceled and profile.values.controls == "swipe" and menu.is_empty():
			drag(event.index,event.position)
		pointer(event.index, event.position, event.pressed and not event.canceled)
	elif event is InputEventScreenDrag:
		drag(event.index, event.position)
	elif event.device != InputEvent.DEVICE_ID_EMULATION:
		if event is InputEventMouseMotion:
			hud.hover = event.position/hud.scale
			hud.queue_redraw()
			drag(Steering.MOUSE_POINTER, event.position)
		elif event is InputEventMouseButton and menu == "settings" and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			if event.pressed:
				hud.scroll_by(event.factor * (-52 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 52))
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			pointer(Steering.MOUSE_POINTER, event.position, event.pressed and not event.canceled)

func pointer(id: int, point: Vector2, pressed: bool) -> void:
	hud.queue_redraw()
	if menu == "settings" and hud.scroll_pointer(id,point,pressed):
		return
	if not pressed:
		steering.release(id)
	elif steering.owner == -1:
		var target := hud.hit(point)
		if not target.is_empty():
			action(target)
		elif not briefing and menu.is_empty() and session.world.status == "playing":
			if profile.values.controls == "arrows":
				if hud.arrow_at(point) != Vector2i.ZERO:
					steering.begin(id, point)
					drag(id, point)
			elif profile.values.controls == "swipe":
				# Leave a narrow strip for system Back and Home gestures.
				var pos := point / hud.scale
				if id == Steering.MOUSE_POINTER or (pos.x >= 12 and pos.x <= hud.bounds.x-12 and pos.y <= hud.bounds.y-16):
					steering.begin(id,point,Vector2.INF,hud.RADIUS*hud.scale.x)
			elif id == Steering.MOUSE_POINTER or hud.can_start_stick(point):
				steering.begin(id, point, hud.stick_center() * hud.scale, hud.RADIUS * hud.scale.x)

func drag(id: int, point: Vector2) -> void:
	if menu == "settings" and hud.scroll_owner == id:
		hud.scroll_drag(point)
		return
	if steering.owner != id:
		return
	hud.queue_redraw()
	var turn := Vector2i.ZERO
	match profile.values.controls:
		"arrows": turn = steering.select_direction(hud.arrow_at(point))
		"swipe": turn = steering.swipe(id,point)
		_: turn = steering.drag(id,point)
	if turn != Vector2i.ZERO:
		session.steer(turn)
