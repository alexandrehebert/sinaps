extends SceneTree
## Native head-led evidence. Graphical renderer required; no headless image claims.

const Workshop := preload("res://presentation/charlie2d/head_led_workshop.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const OUTPUT := "res://art/previews/round-43-charlie-head-led/"
const HEAD_ART := "res://art/exports/snake-rig-v7/"
var scene: Workshop
var failures := PackedStringArray()
var states: Array[Dictionary] = []
var boundary_states: Array[Dictionary] = []
var direction_states: Array[Dictionary] = []
var report: Dictionary = {}
var revision := "v1"
var source_hashes := {}

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	if not ok and not failures.has(message):
		failures.append(message)

func _draw() -> void:
	for frame in 2:
		await process_frame
		RenderingServer.force_draw(false)

func _native() -> Image:
	var image := scene.viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image

func _crop(image: Image, size: int=160) -> Image:
	var origin := Vector2i(scene.head_screen_position())-Vector2i(size/2,size/2)
	origin.x = clampi(origin.x,0,image.get_width()-size)
	origin.y = clampi(origin.y,0,image.get_height()-size)
	return image.get_region(Rect2i(origin,Vector2i(size,size)))

func _save(image: Image, path: String) -> void:
	_check(not FileAccess.file_exists(path),"Refuse to overwrite existing capture: "+path)
	if not FileAccess.file_exists(path):
		_check(image.save_png(path)==OK,"Save "+path)

func _guides(on: bool) -> void:
	scene.stage.guides = on
	scene.rig.show_guides = on
	scene.refresh()

func _hashes() -> Dictionary:
	var result := {}
	var paths := ["res://presentation/charlie2d/head_led_path.gd","res://presentation/charlie2d/head_led_workshop.gd","res://presentation/charlie2d/head_led_rig.gd",HEAD_ART+"manifest.json"]
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEAD_ART+"manifest.json"))
	for view: Dictionary in manifest.views:
		paths.append(HEAD_ART+str(view.closed))
	for path: String in paths:
		result[path] = FileAccess.get_sha256(path)
	return result

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		_check(false,"Native capture requires graphical Godot, not headless readback")
		await _finish()
		return
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--revision="):
			revision = argument.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	if FileAccess.file_exists(OUTPUT+"native-checks-"+revision+".json"):
		_check(false,"Capture revision already exists; choose a fresh revision")
		await _finish()
		return
	source_hashes = _hashes()
	root.size = Vector2i(1360,920)
	scene = Workshop.new()
	root.add_child(scene)
	scene.set_paused(true)
	_check(scene.issues.is_empty() and scene.rig.issues.is_empty(),"Workshop and head/body artwork load without issues")
	if not failures.is_empty():
		await _finish()
		return
	await _directions()
	await _matrix()
	await _boundaries()
	await _pause_growth()
	scene.set_length(3)
	scene.select_route(2)
	scene.set_paused(true)
	var turn: Dictionary = scene.motion.turns[0]
	scene.seek((float(turn.entry_distance)+float(turn.exit_distance))*0.5/scene.motion.speed-scene.motion.initial_length/scene.motion.speed)
	_guides(true)
	await _draw()
	_save(root.get_texture().get_image(),OUTPUT+"workshop-guides-"+revision+".png")
	_save(_native(),OUTPUT+"board-guides-"+revision+".png")
	_guides(false)
	await _draw()
	_save(_native(),OUTPUT+"board-clean-"+revision+".png")
	scene.rig.plain_mode = true
	_guides(true)
	await _draw()
	_save(_native(),OUTPUT+"board-plain-guides-"+revision+".png")
	scene.rig.plain_mode = false
	if OS.get_cmdline_user_args().has("--record"):
		await _record()
	_check(source_hashes==_hashes(),"Runtime and exact head sources unchanged during capture")
	report.merge({"revision":revision,"native_size":[744,640],"cell_px":48,"route_count":Routes.count(),"length_cells":Routes.LENGTHS,"route_states":states,"boundary_states":boundary_states,"direction_states":direction_states,"source_sha256":source_hashes,"failures":Array(failures),"limits":"Head-led presentation fixtures. Authored skull views may vary; no gameplay wall/self-collision, joystick or platform acceptance."})
	var file := FileAccess.open(OUTPUT+"native-checks-"+revision+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	await _finish()

func _directions() -> void:
	_guides(false)
	scene.set_length(3)
	var sheet := Image.create_empty(1280,640,false,Image.FORMAT_RGBA8)
	for index in 32:
		var angle := TAU*float(index)/32.0
		scene.static_pose(angle)
		await _draw()
		sheet.blit_rect(_crop(_native()),Rect2i(0,0,160,160),Vector2i(index%8,index/8)*160)
		direction_states.append({"index":index,"angle_degrees":rad_to_deg(angle),"view":scene.rig.view_key,"skull_bounds":str(scene.rig.skull_bounds),"geometry":scene.rig.geometry_report()})
	_save(sheet,OUTPUT+"directions-"+revision+".png")
	scene.set_route_mode()

func _matrix() -> void:
	_guides(true)
	var directory := OUTPUT+"matrix-frames-"+revision+"/"
	_check(not DirAccess.dir_exists_absolute(directory),"New matrix directory")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var frame := 0
	for length in Routes.LENGTHS:
		var overview := Image.create_empty(744,216*Routes.count(),false,Image.FORMAT_RGBA8)
		var joins := Image.create_empty(480,160*Routes.count(),false,Image.FORMAT_RGBA8)
		for route in Routes.count():
			scene.set_length(length)
			scene.select_route(route)
			scene.set_paused(true)
			_check(scene.motion.issues.is_empty(),"Every requested fixture/length configures")
			for index in 3:
				var fraction: float = [0.0,0.5,1.0][index]
				scene.seek(scene.motion.maximum_travel/scene.motion.speed*fraction)
				await _draw()
				var image := _native()
				_save(image,directory+"frame-%04d.png"%frame)
				joins.blit_rect(_crop(image),Rect2i(0,0,160,160),Vector2i(index*160,route*160))
				var thumb := image.duplicate()
				thumb.resize(248,213,Image.INTERPOLATE_NEAREST)
				overview.blit_rect(thumb,Rect2i(0,0,248,213),Vector2i(index*248,route*216))
				states.append({"route":Routes.id_at(route),"length_cells":length,"travel_fraction":fraction,"time":scene.motion.elapsed,"head_position":str(scene.rig.head_position),"geometry":scene.rig.geometry_report(),"native_frame":frame})
				frame += 1
		_save(overview,OUTPUT+"matrix-%d-cells-"%length+revision+".png")
		_save(joins,OUTPUT+"joins-%d-cells-"%length+revision+".png")
	report["matrix_frames"]={"directory":directory,"frames":frame,"states_per_route_length":3}

func _boundaries() -> void:
	_guides(true)
	for route in [2,3,4,5]:
		scene.set_length(3)
		scene.select_route(route)
		scene.set_paused(true)
		var count := mini(4,scene.motion.turns.size())
		var sheet := Image.create_empty(640,160*count,false,Image.FORMAT_RGBA8)
		for index in count:
			var turn: Dictionary = scene.motion.turns[index]
			var entry := float(turn.entry_distance)
			var exit := float(turn.exit_distance)
			for sample_index in 4:
				var distance: float = [entry,(entry+exit)*0.5,exit,exit+12.0][sample_index]
				var seconds := (distance-scene.motion.initial_length)/scene.motion.speed
				if seconds<0.0:
					continue
				scene.seek(seconds)
				await _draw()
				sheet.blit_rect(_crop(_native()),Rect2i(0,0,160,160),Vector2i(sample_index*160,index*160))
				boundary_states.append({"route":Routes.id_at(route),"turn":index,"sample":["entry","middle","exit","after-exit"][sample_index],"rail_distance":distance,"head_position":str(scene.rig.head_position),"heading":str(scene.rig.heading),"view":scene.rig.view_key})
		_save(sheet,OUTPUT+"turn-boundaries-"+Routes.id_at(route)+"-"+revision+".png")

func _pause_growth() -> void:
	scene.select_route(4)
	scene.set_paused(true)
	scene.seek(2.5)
	await _draw()
	var pixels := _native().get_data()
	var time := scene.motion.elapsed
	scene._process(0.8)
	await _draw()
	var same := scene.motion.elapsed==time and pixels==_native().get_data()
	_check(same,"Pause freezes actual native pixels and head-led time")
	report["paused_native_pixels_identical"] = same
	scene.select_route(11)
	scene.set_paused(true)
	var tails: Array[float] = []
	var growth: Array[float] = []
	for after in [0.1,0.4]:
		scene.seek(96.0/scene.motion.speed+after)
		tails.append(scene.motion.tail_distance)
		growth.append(scene.motion.growth)
	_check(is_equal_approx(tails[0],tails[1]) and growth[1]>growth[0],"Growth holds tail while skull leads forward")
	report["growth_hold"]={"tail_distances":tails,"growth":growth}

func _record() -> void:
	var directory := "/tmp/sinaps-head-led-"+revision+"/"
	if DirAccess.dir_exists_absolute(directory):
		_check(false,"Recording directory exists; choose fresh capture revision")
		return
	DirAccess.make_dir_recursive_absolute(directory)
	var fps := 24
	var frame := 0
	var segments: Array[Dictionary] = []
	for fixture in [{"route":2,"rate":1.0},{"route":3,"rate":1.0},{"route":4,"rate":0.25}]:
		scene.set_length(3)
		scene.select_route(int(fixture.route))
		scene.set_paused(true)
		_guides(true)
		var turn: Dictionary = scene.motion.turns[0]
		var start := maxf(0.0,(float(turn.entry_distance)-scene.motion.initial_length)/scene.motion.speed-0.2)
		for index in fps*4:
			scene.seek(start+float(index)/fps*float(fixture.rate))
			await _draw()
			_save(_native(),directory+"frame-%04d.png"%frame)
			frame += 1
		segments.append({"route":Routes.id_at(int(fixture.route)),"start_time":start,"movie_seconds":4,"simulation_seconds_per_movie_second":fixture.rate,"length_cells":3,"guides":true})
	report["video"]={"directory":directory,"frames":frame,"fps":fps,"seconds":float(frame)/fps,"native_size":[744,640],"segments":segments}

func _finish() -> void:
	if is_instance_valid(scene):
		scene.free()
	await process_frame
	for failure in failures:
		push_error(failure)
	print("%s head-led native capture · %d matrix states, %d boundary states, %d headings" % ["PASS" if failures.is_empty() else "FAIL",states.size(),boundary_states.size(),direction_states.size()])
	quit(0 if failures.is_empty() else 1)
