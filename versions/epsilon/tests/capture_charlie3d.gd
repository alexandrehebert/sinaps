extends SceneTree

const Scene := preload("res://presentation/charlie3d/charlie_3d.tscn")
const OUTPUT := "res://art/previews/round-39-charlie-artwork/"
var scene: Control
var failures := PackedStringArray()
var states: Array[Dictionary] = []
var source_hashes: Dictionary = {}


func _initialize() -> void:
	call_deferred("_run")


func _draw() -> void:
	for frame in 2:
		await process_frame
		RenderingServer.force_draw(false)


func _run() -> void:
	root.size = Vector2i(1200,940)
	scene = Scene.instantiate()
	scene.autoplay = false
	root.add_child(scene)
	source_hashes = _source_hashes()
	await _draw()
	var args := OS.get_cmdline_user_args()
	var suffix := "blockout-v1" if args.has("--blockout") else "styled-v1"
	for argument in args:
		if argument.begins_with("--revision="):
			suffix = argument.trim_prefix("--revision=")
	if args.has("--review"):
		await _review(suffix, args.has("--record"))
		return
	scene.rig.plain_mode = args.has("--blockout")
	scene.seek(2.3)
	await _draw()
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	root.get_texture().get_image().save_png(OUTPUT + "workshop-" + suffix + ".png")
	scene.viewport.get_texture().get_image().save_png(OUTPUT + "turn-" + suffix + ".png")
	var report := FileAccess.open(OUTPUT + "capture-" + suffix + ".json",FileAccess.WRITE)
	report.store_string(JSON.stringify(scene.rig.geometry_report(),"\t") + "\n")
	print("PASS native 3D Charlie capture · " + suffix)
	quit()


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _review(suffix: String, record: bool) -> void:
	var sheet := Image.create_empty(768,1152,false,Image.FORMAT_RGBA8)
	for route in 3:
		scene.select_route(route)
		for i in 4:
			var time: float = scene.motion.maximum_travel / scene.motion.speed * (0.12 + i * 0.21)
			scene.seek(time)
			for plain in [false,true]:
				scene.rig.plain_mode = plain
				scene.refresh()
				await _draw()
				var image: Image = scene.viewport.get_texture().get_image()
				var center: Vector2 = scene.camera.unproject_position(scene.rig.face_position)
				var crop := Rect2i(Vector2i(center)-Vector2i(64,64),Vector2i(128,128))
				var panel := image.get_region(crop)
				panel.resize(192,192,Image.INTERPOLATE_NEAREST)
				sheet.blit_rect(panel,Rect2i(0,0,192,192),Vector2i(i*192,(route*2+int(plain))*192))
				states.append({"route":route,"time":time,"bandana":false,"plain":plain,"geometry":scene.rig.geometry_report()})
	# One row per length: painted at two times, then plain at the same two times.
	var shorts := Image.create_empty(768,768,false,Image.FORMAT_RGBA8)
	for row in 4:
		scene.set_length([1,2,3,6][row])
		scene.select_route(2)
		scene.seek(2.0)
		for column in 4:
			scene.seek(2.0+float(column%2)*0.4)
			scene.rig.plain_mode = column >= 2
			scene.refresh()
			await _draw()
			var image: Image = scene.viewport.get_texture().get_image()
			var center: Vector2 = scene.camera.unproject_position(scene.rig.face_position)
			var panel := image.get_region(Rect2i(Vector2i(center)-Vector2i(64,64),Vector2i(128,128)))
			panel.resize(192,192,Image.INTERPOLATE_NEAREST)
			shorts.blit_rect(panel,Rect2i(0,0,192,192),Vector2i(column*192,row*192))
	_check(sheet.save_png(OUTPUT+"turns-"+suffix+".png")==OK,"save turn sheet")
	_check(shorts.save_png(OUTPUT+"shorts-"+suffix+".png")==OK,"save short sheet")
	scene.rig.plain_mode = false
	scene.rig.bandana_visible = false
	scene.set_length(6)
	scene.select_route(0)
	scene.seek(4.2)
	await _draw()
	root.get_texture().get_image().save_png(OUTPUT+"workshop-"+suffix+".png")
	scene.viewport.get_texture().get_image().save_png(OUTPUT+"turn-"+suffix+".png")
	scene.set_paused(true)
	var paused_image: Image = scene.viewport.get_texture().get_image()
	var elapsed: float = scene.motion.elapsed
	scene._process(1.0)
	await _draw()
	_check(paused_image.get_data()==scene.viewport.get_texture().get_image().get_data(),"paused native pixels remain identical")
	_check(scene.motion.elapsed==elapsed,"pause freezes movement clock")
	scene.set_paused(false)
	await _artwork_readback(suffix)
	await _growth_surface(suffix)
	if record:
		await _record(suffix)
	_check(source_hashes==_source_hashes(),"runtime sources remain unchanged throughout native capture")
	var report := FileAccess.open(OUTPUT+"native-checks-"+suffix+".json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"states":states,"failures":Array(failures),"source_sha256":source_hashes,"pause_pixels_identical":failures.is_empty(),"native_view_size":[744,640],"horizontal_cell_px":48,"vertical_cell_px":48*sin(atan2(16.0,9.5))},"\t")+"\n")
	for failure in failures:
		push_error(failure)
	print("%s native 3D Charlie review · %d painted/plain turn states, 16 short/plain states, pause pixels" % ["PASS" if failures.is_empty() else "FAIL",states.size()])
	quit(0 if failures.is_empty() else 1)


func _growth_surface(suffix: String) -> void:
	for food in scene.foods:
		food.queue_free()
	scene.foods.clear()
	# Accepted growth remains active, while cosmetic bite/lift are disabled so
	# matching camera-relative skull pixels can isolate material attachment.
	scene.feeding = false
	var route: Array[Vector2i] = [Vector2i(1,5),Vector2i(13,5)]
	var meals: Array[Dictionary] = [{"id":"growth-proof","rail_distance":400.0,"contact_distance":358.0}]
	scene.motion.configure(route,144.0,72.0,meals)
	var contact_time: float = (358.0-144.0)/72.0
	var reference: Array[Color] = []
	var sample_points: Array[Vector3] = []
	for x in [0.25,0.35,0.45,0.55,0.65,0.75]:
		for z in [-0.10,-0.05,0.0,0.05,0.10]:
			sample_points.append(Vector3(x,0.24,z))
	var max_difference := 0.0
	var green_samples := 0
	var painted_samples := 0
	var palette := {}
	var head_texture: Texture2D = load("res://art/exports/snake-rig-v7/e-closed.png")
	var head_image := head_texture.get_image()
	for py in head_image.get_height():
		for px in head_image.get_width():
			var pigment := head_image.get_pixel(px,py)
			if pigment.a>0.5:
				palette[pigment.to_rgba32()>>8] = true
	var images: Array[Image] = []
	var tail := 0.0
	for index in 2:
		scene.seek(contact_time + (0.10 if index==0 else 0.40))
		await _draw()
		var image: Image = scene.detail_view.get_texture().get_image()
		images.append(image)
		for i in sample_points.size():
			var at: Vector3 = scene.rig.face_position + scene.rig.face_basis * sample_points[i]
			var pixel := Vector2i(scene.detail_camera.unproject_position(at))
			var color := image.get_pixelv(pixel)
			if index==0:
				reference.append(color)
				green_samples += int(color.g>color.r and color.g>color.b and color.g>0.04)
				var key := color.to_rgba32()>>8
				var painted := false
				for dr in range(-2,3):
					for dg in range(-2,3):
						for db in range(-2,3):
							var near := (clampi((key>>16)+dr,0,255)<<16)|(clampi(((key>>8)&255)+dg,0,255)<<8)|clampi((key&255)+db,0,255)
							painted = painted or palette.has(near)
				painted_samples += int(painted)
			else:
				var before := reference[i]
				max_difference = maxf(max_difference,maxf(absf(before.r-color.r),maxf(absf(before.g-color.g),absf(before.b-color.b))))
		if index==0:
			tail = scene.motion.tail_distance
		else:
			_check(absf(tail-scene.motion.tail_distance)<0.0001,"native material proof uses actual held-tail growth")
	_check(max_difference <= 2.0/255.0,"native skull scale pixels stay attached during growth")
	_check(painted_samples>=20 and green_samples>=5,"native growth samples contain actual painted skull surface, including green")
	var proof := Image.create_empty(512,256,false,Image.FORMAT_RGBA8)
	for i in 2:
		proof.blit_rect(images[i],Rect2i(0,0,256,256),Vector2i(i*256,0))
	proof.save_png(OUTPUT+"growth-surface-"+suffix+".png")
	var report := FileAccess.open(OUTPUT+"growth-surface-"+suffix+".json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"samples":sample_points.size(),"green_skull_samples":green_samples,"source_head_palette_samples":painted_samples,"maximum_rgb_difference":max_difference,"tolerance":2.0/255.0,"held_tail":tail,"times_after_contact":[0.1,0.4],"cosmetic_bite_disabled":true},"\t")+"\n")
	scene.feeding = true
	scene.restart()


func _record(suffix: String) -> void:
	var directory := "/tmp/sinaps-charlie3d-"+suffix+"/"
	DirAccess.make_dir_recursive_absolute(directory)
	var frame := 0
	for route in 3:
		scene.select_route(route)
		# Native real-time 24 fps: all directions and tight alternating bends.
		for index in 240:
			scene.seek(float(index)/24.0)
			await _draw()
			var image: Image = scene.viewport.get_texture().get_image()
			_check(image.save_png(directory+"frame-%04d.png" % frame)==OK,"save native video frame")
			if index in [0,60,120,180,239]:
				image.save_png(OUTPUT+"route-%d-frame-%03d-%s.png" % [route,index,suffix])
			frame += 1
	print("Native frames: " + directory)


func _artwork_readback(suffix: String) -> void:
	for food in scene.foods:
		food.queue_free()
	scene.foods.clear()
	scene.feeding = false
	var route: Array[Vector2i] = [Vector2i(1,6),Vector2i(13,6)]
	scene.motion.configure(route,288.0,72.0)
	scene.seek(1.0)
	await _draw()
	var source_paths := ["res://art/exports/arena-review-v4/charlie-east-finish-v1.png","res://art/exports/snake-rig-v7/e-closed.png"]
	var palette := {}
	for path in source_paths:
		var texture: Texture2D = load(path)
		var image := texture.get_image()
		for y in image.get_height():
			for x in image.get_width():
				var color := image.get_pixel(x,y)
				if color.a>0.5:
					palette[color.to_rgba32()>>8] = true
	var arrays: Array = scene.rig.surface.mesh.surface_get_arrays(0)
	var rect := Rect2(scene.camera.unproject_position(arrays[Mesh.ARRAY_VERTEX][0]),Vector2.ONE)
	for vertex: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		rect = rect.expand(scene.camera.unproject_position(vertex))
	var frame: Image = scene.viewport.get_texture().get_image()
	var crop := frame.get_region(Rect2i(rect.grow(1.0)))
	var greens := 0
	var matched := 0
	var belly := 0
	var cache := {}
	for y in crop.get_height():
		for x in crop.get_width():
			var color := crop.get_pixel(x,y)
			if color.r>0.65 and color.g>0.55 and color.b>0.40 and color.r>color.g:
				belly += 1
			if color.g<=color.r*1.03 or color.g<=color.b*1.03 or color.g<0.12:
				continue
			greens += 1
			var key := color.to_rgba32()>>8
			if not cache.has(key):
				var found := palette.has(key)
				if not found:
					for dr in range(-2,3):
						for dg in range(-2,3):
							for db in range(-2,3):
								var near := (clampi((key>>16)+dr,0,255)<<16)|(clampi(((key>>8)&255)+dg,0,255)<<8)|clampi((key&255)+db,0,255)
								found = found or palette.has(near)
				cache[key] = found
			matched += int(cache[key])
	var fraction := float(matched)/maxi(1,greens)
	_check(greens>1000,"native artwork readback contains substantial painted green surface")
	_check(fraction>0.98,"native green surface preserves the original painting palette within 2/255")
	_check(belly>100,"native cream belly has visible area at game scale")
	_check(not scene.rig.cloth.visible and scene.rig.cloth.mesh==null and not scene.rig.skull.has_node("BandanaKnot"),"native artwork study has no bandana")
	crop.save_png(OUTPUT+"artwork-readback-"+suffix+".png")
	var report := FileAccess.open(OUTPUT+"artwork-readback-"+suffix+".json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"green_pixels":greens,"source_palette_matches":matched,"match_fraction":fraction,"rgb_tolerance":2.0/255.0,"cream_pixels":belly,"no_bandana":not scene.rig.cloth.visible,"source_images":source_paths,"limit":"Palette and visible-area check only; not an exact silhouette or all-angle likeness certification."},"\t")+"\n")
	scene.feeding = true
	scene.restart()


func _source_hashes() -> Dictionary:
	var result := {}
	for path in ["res://presentation/charlie3d/charlie_3d.gd","res://presentation/charlie3d/charlie_rig_3d.gd","res://presentation/charlie3d/charlie_skin.gdshader","res://tests/capture_charlie3d.gd","res://presentation/motion/east_study_art.gd","res://art/exports/arena-review-v4/charlie-east-finish-v1.png","res://art/exports/snake-rig-v7/e-closed.png"]:
		result[path] = FileAccess.get_sha256(path)
	return result
