extends Node2D

const Languages = preload("res://localization/languages.gd")
const Classic = preload("res://levels/classic.gd")
const Session = preload("res://app/session.gd")
const Framing = preload("res://presentation/framing.gd")
const Steering = preload("res://input/steering.gd")
var levels := preload("res://levels/catalog.gd").all()
var profile := preload("res://app/profile.gd").new()
var steering := Steering.new()
var keyboard := preload("res://input/keyboard.gd").new()
var at_home := true
var hud := preload("res://ui/hud.gd").new()
var window_area := Control.new()
var board := preload("res://presentation/board.gd").new()
var objective_hints := preload("res://ui/objective_hints.gd").new()
var inspector := preload("res://debug/inspector.gd").new()
var cues := preload("res://audio/cues.gd").new()
var meter := preload("res://debug/meter.gd").new()
var session
var index := 0
var menu := ""
var select_classic := false
var language := "en"
var language_index := 0
var developer := false
var touch := false
var testing := false
var last_view := Vector2.ZERO

func _ready() -> void:
	# The Web shell and native splash also read this color.
	RenderingServer.set_default_clear_color(ProjectSettings.get_setting("application/boot_splash/bg_color"))
	language = Languages.apply(profile.values.language, not testing)
	hud.game = self
	inspector.game = self
	window_area.clip_contents = true
	window_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window_area.add_child(board)
	objective_hints.board = board
	window_area.add_child(objective_hints)
	window_area.add_child(inspector)
	for child in [window_area, hud, cues]:
		add_child(child)
	keyboard.changed.connect(hud.queue_redraw)
	keyboard.refresh()
	touch = DisplayServer.is_touchscreen_available()
	index = clampi(profile.values.last,0,levels.size()-1)
	show_menu("home")
	refresh()

func load_level(number: int, custom := {}) -> void:
	index = number
	_start(levels[index] if custom.is_empty() else custom, not custom.is_empty())

func start_classic() -> void:
	developer = false
	inspector.queue_redraw()
	_start(Classic.arena(randi()))

func restart() -> void:
	if session.world.classic:
		start_classic()
	else:
		load_level(index)

func _start(definition: Dictionary, custom := false) -> void:
	cues.silence()
	meter.reset()
	hud.result.elapsed = 0.0
	at_home = false
	window_area.show()
	menu = ""
	hud.hits.clear()
	steering.reset()
	session = Session.new(definition)
	hud.update_grip(hud.GRIP_TIME)
	session.modified = custom or developer
	inspector.note = ""
	inspector.rate = 2
	last_view = Vector2.ZERO
	if not testing and not developer:
		if profile.values.classic != session.world.classic or profile.values.last != index:
			profile.values.classic = session.world.classic
			profile.values.last = index
			profile.save()
	refresh()

func _process(delta: float) -> void:
	if at_home:
		refresh()
		return
	if steering.advance_feedback(delta):
		hud.queue_redraw()
	if developer and not session.paused and session.started and session.world.status == "playing":
		meter.frame()
	if session.advance(delta):
		after_step()
	refresh()
	hud.result.advance(hud,delta)
	hud.update_grip(delta)

func after_step() -> void:
	hud.queue_redraw()
	var w = session.world
	if w.status != "playing":
		steering.reset()
	if developer and not testing and w.status != "playing":
		meter.report(w,get_viewport_rect().size)
	cues.play(w.events,profile.values.sound,profile.values.haptics)
	if w.classic:
		if not session.modified and w.body.size() > profile.values.best_length:
			profile.values.best_length = w.body.size()
			if not testing:
				profile.save()
	elif w.status == "won" and not session.modified and not testing:
		if not w.level.title in profile.values.complete:
			profile.values.complete.append(w.level.title)
			profile.save()

func refresh() -> void:
	var view := get_viewport_rect().size
	if view != last_view:
		steering.reset()
		last_view = view
		hud.queue_redraw()
		var rect := hud.layout(view)
		window_area.position = rect.position
		window_area.size = rect.size
	if at_home:
		return
	board.sync(session.world,session.fraction(),not profile.values.motion)
	var cells := Vector2(session.world.width,session.world.height)
	var unit := Framing.cell_size(window_area.size, cells, hud.portrait, profile.values.motion, session.world.classic)
	board.scale = Vector2.ONE * unit
	board.position = Framing.origin(window_area.size, cells, unit, board)
	objective_hints.sync(window_area.size)
	inspector.transform = board.transform
	if developer:
		inspector.queue_redraw()
		hud.queue_redraw()

func show_menu(page: String) -> void:
	hud.queue_redraw()
	hud.hits.clear()
	if page == "pause" and at_home:
		page = "home"
	if page == "pause" and session and session.world.status != "playing":
		page = ""
	if page == "home":
		select_classic = session.world.classic if session else profile.values.classic
		at_home = true
		window_area.hide()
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
		session.pause(not page.is_empty())

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and is_node_ready():
		keyboard.refresh()
	if session and session.world.status == "playing" and not at_home and what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		show_menu("pause")

func action(id: String) -> void:
	hud.queue_redraw()
	match id:
		"home","pause","levels","modes","language":
			show_menu(id)
		"close":
			show_menu("")
		"classic","campaign":
			if session and session.world.classic == (id == "classic") and session.world.status == "playing":
				show_menu("")
			elif id == "classic":
				start_classic()
			else:
				load_level(index)
		"retry":
			restart()
		"continue":
			if not session.world.classic and session.world.status == "won":
				load_level((index+1)%levels.size())
			else:
				restart()
		"sound","motion","haptics":
			profile.values[id] = not profile.values[id]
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
				show_menu("pause")
			elif id.is_valid_int() and int(id) < levels.size():
				load_level(int(id))

func key(code: int) -> void:
	hud.queue_redraw()
	if code == KEY_L:
		show_menu("pause" if menu == "language" else "language")
	elif menu == "language":
		var options := [""] + Languages.NAMES.keys()
		if code == KEY_ESCAPE:
			show_menu("pause")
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
	elif menu in ["home","modes"] and code in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_A,KEY_S,KEY_D,KEY_TAB,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
		if code in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
			action("classic" if select_classic else "campaign")
		else:
			select_classic = not select_classic
	elif at_home:
		return
	elif menu.is_empty() and session.world.status != "playing" and code == KEY_ESCAPE:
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
		developer = not developer
		inspector.queue_redraw()
		session.modified = true
		if not developer:
			load_level(index)
	elif developer and inspector.handle(code):
		return
	elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and session.world.status != "playing":
		action("continue")
	elif code == KEY_SPACE:
		show_menu("pause")
	elif Steering.KEYS.has(code) and session.world.status == "playing":
		steering.press_key(code)
		session.steer(Steering.KEYS[code])

func _input(event: InputEvent) -> void:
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
		pointer(event.index, event.position, event.pressed and not event.canceled)
	elif event is InputEventScreenDrag:
		drag(event.index, event.position)
	elif event.device != InputEvent.DEVICE_ID_EMULATION:
		if event is InputEventMouseMotion:
			hud.hover = event.position/hud.scale
			hud.queue_redraw()
			drag(Steering.MOUSE_POINTER, event.position)
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			pointer(Steering.MOUSE_POINTER, event.position, event.pressed and not event.canceled)

func pointer(id: int, point: Vector2, pressed: bool) -> void:
	hud.queue_redraw()
	if not pressed:
		steering.release(id)
	elif steering.owner == -1:
		var target := hud.hit(point)
		if not target.is_empty():
			action(target)
		elif menu.is_empty() and session.world.status == "playing":
			steering.begin(id, point, hud.stick_center() * hud.scale, hud.RADIUS * hud.scale.x)

func drag(id: int, point: Vector2) -> void:
	if steering.owner != id:
		return
	hud.queue_redraw()
	var turn := steering.drag(id, point)
	if turn != Vector2i.ZERO:
		session.steer(turn)
