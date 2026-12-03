extends SceneTree
## Actual native matrix, heading sweep, pause and representative route movie.

const Workshop := preload("res://presentation/charlie2d/perspective_workshop.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const OUTPUT := "res://art/previews/round-42-charlie-2d-perspective/"
const ART := "res://art/exports/charlie-2d-perspective-v2/"
var scene: Workshop
var failures := PackedStringArray()
var states: Array[Dictionary] = []
var direction_states: Array[Dictionary] = []
var report: Dictionary = {}
var source_hashes := {}
var revision := "perspective-v2"


func _initialize() -> void:
	call_deferred("_run")


func _check(value: bool, message: String) -> void:
	if not value and not failures.has(message):
		failures.append(message)


func _draw() -> void:
	for frame in 2:
		await process_frame
		RenderingServer.force_draw(false)


func _source_hashes() -> Dictionary:
	var result := {}
	var paths := ["res://presentation/charlie2d/perspective_workshop.gd","res://presentation/charlie2d/perspective_rig_2d.gd","res://presentation/charlie2d/perspective_skin.gdshader","res://presentation/charlie2d/perspective_routes.gd",ART+"manifest.json"]
	var directory := DirAccess.open(ART)
	if directory != null:
		for file in directory.get_files():
			if file.ends_with(".png"):
				paths.append(ART+file)
	for path in paths:
		if FileAccess.file_exists(path):
			result[path] = FileAccess.get_sha256(path)
	return result


func _native() -> Image:
	var image := scene.viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


func _head_crop(image: Image, size: int=160) -> Image:
	var origin := Vector2i(scene.head_screen_position())-Vector2i(size/2,size/2)
	origin.x = clampi(origin.x,0,image.get_width()-size)
	origin.y = clampi(origin.y,0,image.get_height()-size)
	return image.get_region(Rect2i(origin,Vector2i(size,size)))


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false,"Native capture requires a graphical renderer; headless readback is unavailable.")
		await _finish()
		return
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--revision="):
			revision = argument.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	if FileAccess.file_exists(OUTPUT+"native-checks-"+revision+".json"):
		_check(false,"Capture revision already exists; use a fresh revision.")
		await _finish()
		return
	source_hashes = _source_hashes()
	root.size = Vector2i(1360,920)
	scene = Workshop.new()
	root.add_child(scene)
	scene.set_paused(true)
	_check(scene.issues.is_empty() and scene.rig.issues.is_empty(),"Perspective workshop/art loads without issues")
	if not failures.is_empty():
		await _finish()
		return
	await _directions()
	await _matrix()
	await _pause_and_growth()
	scene.set_length(3)
	scene.select_route(2)
	scene.seek(scene.motion.maximum_travel/scene.motion.speed*0.6)
	scene.set_paused(true)
	await _draw()
	_check(root.get_texture().get_image().save_png(OUTPUT+"workshop-"+revision+".png")==OK,"Save native workshop")
	_check(_native().save_png(OUTPUT+"board-"+revision+".png")==OK,"Save native board")
	if OS.get_cmdline_user_args().has("--record"):
		await _record()
	if OS.get_cmdline_user_args().has("--record-overview"):
		await _record_overview()
	_check(source_hashes==_source_hashes(),"Artwork/runtime source hashes remain unchanged throughout capture")
	report.merge({"revision":revision,"native_size":[744,640],"world_offset":[36,32],"cell_px":48,"route_count":Routes.count(),"length_cells":Routes.LENGTHS,"route_states":states,"direction_states":direction_states,"source_sha256":source_hashes,"failures":Array(failures),"limits":"Native review fixtures, not artistic approval, gameplay collision acceptance or proof of every possible snake configuration."})
	var file := FileAccess.open(OUTPUT+"native-checks-"+revision+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	await _finish()


func _directions() -> void:
	scene.set_length(3)
	var sheet := Image.create_empty(1280,640,false,Image.FORMAT_RGBA8)
	for index in 32:
		var angle := TAU*float(index)/32.0
		scene.static_pose(angle)
		await _draw()
		var geometry: Dictionary = scene.rig.geometry_report()
		_check(geometry.finite_vertices,"Direction geometry contains finite positions")
		_check(geometry.reversed_triangles==0 and geometry.degenerate_triangles==0,"Direction geometry has no reversed/degenerate triangles")
		_check(scene.rig.front_sprite.rotation==0.0 and scene.rig.front_sprite.scale==Vector2.ONE,"The authored front is not rotated or warped")
		sheet.blit_rect(_head_crop(_native()),Rect2i(0,0,160,160),Vector2i(index%8,index/8)*160)
		direction_states.append({"index":index,"angle_degrees":rad_to_deg(angle),"geometry":geometry})
	_check(sheet.save_png(OUTPUT+"directions-"+revision+".png")==OK,"Save native32-heading sheet")
	scene.set_route_mode()


func _matrix() -> void:
	var directory := "/tmp/sinaps-charlie2d-perspective-"+revision+"-matrix/"
	if DirAccess.dir_exists_absolute(directory):
		_check(false,"Matrix native frame directory already exists")
		return
	_check(DirAccess.make_dir_recursive_absolute(directory)==OK,"Create native matrix directory")
	var frame := 0
	for length in Routes.LENGTHS:
		var overview := Image.create_empty(744,216*Routes.count(),false,Image.FORMAT_RGBA8)
		var joins := Image.create_empty(480,160*Routes.count(),false,Image.FORMAT_RGBA8)
		for route in Routes.count():
			scene.set_length(length)
			scene.select_route(route)
			scene.set_paused(true)
			_check(scene.motion.issues.is_empty(),"Every requested length fits every fixture")
			for index in 3:
				var fraction: float = [0.0,0.5,1.0][index]
				var seconds := scene.motion.maximum_travel/scene.motion.speed*fraction
				scene.seek(seconds)
				await _draw()
				var image := _native()
				_check(image.get_size()==Vector2i(744,640),"Native matrix viewport stays744x640")
				_check(image.save_png(directory+"frame-%04d.png"%frame)==OK,"Save complete native matrix state")
				frame += 1
				joins.blit_rect(_head_crop(image),Rect2i(0,0,160,160),Vector2i(index*160,route*160))
				var thumbnail := image.duplicate()
				thumbnail.resize(248,213,Image.INTERPOLATE_NEAREST)
				overview.blit_rect(thumbnail,Rect2i(0,0,248,213),Vector2i(index*248,route*216))
				var geometry: Dictionary = scene.rig.geometry_report()
				_check(geometry.finite_vertices,"Matrix geometry remains finite")
				_check(geometry.reversed_triangles==0 and geometry.degenerate_triangles==0,"Matrix geometry has no reversed/degenerate triangles")
				_check(geometry.tail_count==1,"Each matrix state has one tail")
				states.append({"route":Routes.id_at(route),"route_index":route,"initial_length_cells":length,"time":seconds,"travel_fraction":fraction,"growth_px":scene.motion.growth,"geometry":geometry,"native_frame":frame-1})
		_check(overview.save_png(OUTPUT+"matrix-%d-cells-"%length+revision+".png")==OK,"Save full-route overview")
		_check(joins.save_png(OUTPUT+"joins-%d-cells-"%length+revision+".png")==OK,"Save native head/neck matrix")
	report["matrix_frames"]={"directory":directory,"frames":frame,"states_per_route_length":3,"overview_scale":"nearest1/3","join_crops_native_px":160}


func _pause_and_growth() -> void:
	scene.set_length(3)
	scene.select_route(4)
	scene.seek(2.5)
	scene.set_paused(true)
	await _draw()
	var before := _native()
	var time := scene.motion.elapsed
	scene._process(0.8)
	await _draw()
	var paused_identical := scene.motion.elapsed==time and before.get_data()==_native().get_data()
	_check(paused_identical,"Pause freezes actual native pixels and simulation clock")
	report["paused_native_pixels_identical"]=paused_identical
	scene.select_route(Routes.count()-1)
	scene.set_paused(true)
	var growth_sheet := Image.create_empty(744*2,640,false,Image.FORMAT_RGBA8)
	var tail_distances: Array[float] = []
	var growth_values: Array[float] = []
	var contact_time := 96.0/scene.motion.speed
	for index in 2:
		scene.seek(contact_time+([0.1,0.4][index]))
		await _draw()
		tail_distances.append(scene.motion.tail_distance)
		growth_values.append(scene.motion.growth)
		growth_sheet.blit_rect(_native(),Rect2i(0,0,744,640),Vector2i(index*744,0))
	_check(is_equal_approx(tail_distances[0],tail_distances[1]),"Scripted accepted growth holds the tail while head advances")
	_check(growth_values[1]>growth_values[0],"Actual growth progresses during held-tail interval")
	_check(growth_sheet.save_png(OUTPUT+"growth-hold-"+revision+".png")==OK,"Save actual held-growth native pair")
	report["growth_hold"]={"times_after_contact":[0.1,0.4],"tail_distances":tail_distances,"growth_px":growth_values,"source":"scripted accepted review events, not a feeding/collision implementation"}


func _record() -> void:
	var directory := "/tmp/sinaps-charlie2d-perspective-"+revision+"/"
	if DirAccess.dir_exists_absolute(directory):
		_check(false,"Recording native directory already exists; choose a new revision")
		return
	_check(DirAccess.make_dir_recursive_absolute(directory)==OK,"Create unique native recording directory")
	var fps := 24
	var frame := 0
	var segments: Array[Dictionary] = []
	for fixture in [{"route":2,"seconds":6},{"route":3,"seconds":6},{"route":4,"seconds":4}]:
		var route: int = fixture.route
		var seconds: int = fixture.seconds
		scene.set_length(3)
		scene.select_route(route)
		scene.set_paused(true)
		var first_corner := scene.motion.curve.get_closest_offset(scene.motion.curve.get_point_position(1))
		var start := maxf(0.0,(first_corner-scene.motion.initial_length)/scene.motion.speed-0.35)
		for index in fps*seconds:
			# One second of video is one second of simulation, rather than
			# compressing a complete long route into a fast overview.
			scene.seek(start+float(index)/fps)
			await _draw()
			_check(_native().save_png(directory+"frame-%04d.png"%frame)==OK,"Save normal-speed native turn frame")
			frame += 1
		segments.append({"route":Routes.id_at(route),"start_time":start,"end_time":start+seconds,"movie_seconds":seconds,"simulation_seconds_per_movie_second":1.0,"initial_length_cells":3})
	scene.set_length(2)
	for index in fps*4:
		var angle := -PI*0.5*float(index)/float(fps*4-1)
		scene.static_pose(angle)
		await _draw()
		_check(_native().save_png(directory+"frame-%04d.png"%frame)==OK,"Save slow fixed-camera East-to-North view sweep")
		frame += 1
	report["video"]={"directory":directory,"frames":frame,"fps":fps,"native_size":[744,640],"seconds":float(frame)/fps,"segments":segments,"heading_sweep":{"start_degrees":0,"end_degrees":270,"signed_turn_degrees":-90,"movie_seconds":4,"type":"static shared-straight-path direction comparison, not locomotion"}}


func _record_overview() -> void:
	var directory := "/tmp/sinaps-charlie2d-perspective-"+revision+"-overview/"
	if DirAccess.dir_exists_absolute(directory):
		_check(false,"Recording native directory already exists; choose a new revision")
		return
	_check(DirAccess.make_dir_recursive_absolute(directory)==OK,"Create unique native recording directory")
	var fps := 24
	var frame := 0
	var segments: Array[Dictionary] = []
	# Full local turn regions at unmodified native scale; time is compressed for
	# route overview only and that factor is explicitly recorded per segment.
	for route in Routes.count():
		var length := 1 if route==5 else (10 if route in [7,8,9,10] else 3)
		scene.set_length(length)
		scene.select_route(route)
		scene.set_paused(true)
		var end := scene.motion.maximum_travel/scene.motion.speed
		var start := maxf(0.0,end*0.2)
		var finish := minf(end,end*0.8)
		for index in 48:
			var fraction := float(index)/47.0
			scene.seek(lerpf(start,finish,fraction))
			await _draw()
			_check(_native().save_png(directory+"frame-%04d.png"%frame)==OK,"Save native route movie frame")
			frame += 1
		segments.append({"route":Routes.id_at(route),"start_time":start,"end_time":finish,"movie_seconds":2.0,"simulation_seconds_per_movie_second":(finish-start)/2.0,"initial_length_cells":scene.length_cells})
	# Both rotation senses around the full heading range, no head pitch/lift.
	scene.set_length(2)
	for sense in [1,-1]:
		for index in 48:
			var angle := float(sense)*TAU*float(index)/47.0
			scene.static_pose(angle)
			await _draw()
			_check(_native().save_png(directory+"frame-%04d.png"%frame)==OK,"Save native heading sweep movie frame")
			frame += 1
	report["overview_video"]={"directory":directory,"frames":frame,"fps":fps,"native_size":[744,640],"seconds":float(frame)/fps,"segments":segments,"heading_sweeps":"two2-second full rotations in opposite senses; fixedcamera"}


func _finish() -> void:
	if is_instance_valid(scene):
		scene.free()
	await process_frame
	for failure in failures:
		push_error(failure)
	print("%s native2Dperspective · %d route/length states, %d headings, pause and growth" % ["PASS" if failures.is_empty() else "FAIL",states.size(),direction_states.size()])
	quit(0 if failures.is_empty() else 1)
