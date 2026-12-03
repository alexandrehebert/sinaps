extends SceneTree
## Independent map integration checks, separate from artistic approval.
const OUT := "res://art/previews/round-56-food-style-snake-outline/"
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
var failures := PackedStringArray()
var checks := 0
var poses := 0
var triangles := 0
var max_attachment_error := 0.0
var revision := "v1"
var source_hashes := {}
func _initialize() -> void: call_deferred("run")
func check(valid: bool,message: String) -> void:
	checks += 1
	if not valid and not failures.has(message): failures.append(message)
func hashes() -> Dictionary:
	var result := {}
	for name in DirAccess.get_files_at("res://presentation/charlie2d/"):
		if name.begins_with("head_led") and (name.ends_with(".gd") or name.ends_with(".gdshader")):
			var p := "res://presentation/charlie2d/"+name
			result[p]=FileAccess.get_sha256(p)
	for name in DirAccess.get_files_at("res://art/exports/snake-rig-v7/"):
		if name.ends_with(".png") or name=="manifest.json":
			var p := "res://art/exports/snake-rig-v7/"+name
			result[p]=FileAccess.get_sha256(p)
	result["res://art/previews/round-01/a-twilight-v1.png"]=FileAccess.get_sha256("res://art/previews/round-01/a-twilight-v1.png")
	return result
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(OUT)
	var report_path := OUT+"review-checks-"+revision+".json"
	if FileAccess.file_exists(report_path):
		push_error("Choose a new report revision")
		quit(1)
		return
	var config:=FileAccess.get_file_as_string("res://project.godot")
	check(config.contains('run/main_scene="res://presentation/charlie_map_review.tscn"'),"Godot project opens integrated map by default")
	check(config.contains('run/main_scene.web="res://presentation/charlie_map_review.tscn"'),"Web feature main-scene setting selects same integrated map")
	check(FileAccess.get_file_as_string("res://Launch-arena.command").contains("presentation/charlie_map_review.tscn"),"macOS map launcher opens current integration")
	source_hashes=hashes()
	var scene_resource=load("res://presentation/charlie_map_review.tscn")
	if scene_resource==null:
		push_error("Map integration scene missing")
		quit(1)
		return
	var wrapper=scene_resource.instantiate()
	root.size=Vector2i(1360,920)
	root.add_child(wrapper)
	await process_frame
	var arena=wrapper.review
	arena.autoplay=false
	arena.set_motion_paused(true)
	check(wrapper.issues.is_empty() and arena.issues.is_empty(),"map source art and runtime load")
	check(arena.ready_for_motion,"integrated renderer ready")
	check(arena.rig.get_script().resource_path=="res://presentation/charlie2d/head_led_rig.gd","same latest head-led rig is used on map")
	check(wrapper.board_view.size==Vector2i(744,764),"approved native map panel scale retained")
	check(arena.position==Vector2(-228,-68),"map crop retains approved origin")
	check(not arena.rig.show_ground_shadow,"map shadow pass replaces standalone footprint")
	check(arena.rig.head_lift_px==6.0 and arena.rig.long_tail and arena.rig.organic_enabled,"latest head lift, taper and subtle motion defaults retained")
	check(not arena.rig.match_body and arena.rig.native_pixel_step==0.0,"original detail retained")
	for id: String in arena.FOOD_CELLS:
		var asset: Dictionary=arena.food_assets[id]
		var bounds: Rect2=asset.body_bounds
		check((arena.food_position(id)+bounds.get_center()).distance_to(arena.center_of(arena.FOOD_CELLS[id]))<0.001,"food main volume centered · "+id)
		check(not arena.arena_wall_cells().has(arena.FOOD_CELLS[id]),"food stays on walkable map cell · "+id)
	var same_rig:=Rig.new()
	root.add_child(same_rig)
	same_rig.configure(arena.motion)
	same_rig.visible=false
	for route in arena.route_count():
		arena.select_route(route)
		for length in [1,2,3,6,10]:
			arena.set_length(length)
			arena.set_motion_paused(true)
			check(arena.motion.issues.is_empty(),"map route and length configure")
			var walls: Array=arena.arena_wall_cells()
			for distance_index in range(ceili(arena.motion.route_length/2.0)+1):
				var state: Dictionary=arena.motion.sample_rail(minf(float(distance_index)*2.0,arena.motion.route_length))
				var cell:=Vector2i((Vector2(state.position)/48.0).floor())
				check(Rect2i(Vector2i.ZERO,arena.GRID).has_point(cell),"replay head rail stays inside playable map")
				check(not walls.has(cell),"replay head rail avoids stone walls")
				check(not arena.FOOD_CELLS.values().has(cell),"context replay does not pass through uneaten food cells")
			for step in range(33):
				arena.seek_motion(arena.motion.duration*float(step)/32.0)
				poses+=1
				var rig=arena.rig
				check(rig.head_position.distance_to(arena.motion.sample(arena.motion.body_length).position)<0.0001,"map head follows same skull-led rail")
				var attachment: float=Vector2(rig.body_sections[-1].position).distance_to(rig.drawn_head_position)
				max_attachment_error=maxf(max_attachment_error,attachment)
				check(attachment<0.0001,"continuous flexible body reaches head on map")
				check(rig.front_sprite.rotation==0.0,"map does not rotate authored head painting")
				for i in range(0,rig.indices.size(),3):
					var a: Vector2=rig.vertices[rig.indices[i]]
					var b: Vector2=rig.vertices[rig.indices[i+1]]
					var c: Vector2=rig.vertices[rig.indices[i+2]]
					triangles+=1
					check(a.is_finite() and b.is_finite() and c.is_finite() and (b-a).cross(c-a)>0.00001,"integrated body retains valid projected mesh")
			arena.seek_motion(minf(1.0,arena.motion.duration))
			same_rig.motion=arena.motion
			same_rig.refresh()
			same_rig.show_guides=false
			check(same_rig.vertices==arena.rig.vertices and same_rig.uvs==arena.rig.uvs and same_rig.view_key==arena.rig.view_key,"map preserves standalone geometry, UVs and selected head")
			var before: Dictionary=arena.motion.report().duplicate(true)
			var held=arena.rig.vertices.duplicate()
			arena.advance_motion(2.0)
			check(arena.motion.report()==before and arena.rig.vertices==held,"pause freezes map path and complete body")
			arena.seek_motion(2.0)
			arena.seek_motion(minf(1.0,arena.motion.duration))
			check(arena.rig.vertices==held,"map seek reproduces exact pose")
	arena.select_route(0)
	arena.set_length(3)
	arena.set_debug(true)
	check(arena.rig.show_guides,"map debug reaches same Charlie guides")
	arena.set_debug(false)
	check(not arena.rig.show_guides,"clean map hides Charlie guides")
	arena.set_grid(true)
	arena.set_shadows(false)
	check(arena.show_grid and not arena.show_shadows,"map grid and shadow controls reach arena")
	arena.set_motion_paused(false)
	arena.advance_motion(0.5)
	wrapper.pause_for_focus_loss()
	check(not arena.motion.playing,"focus loss pauses map replay")
	arena.reset_motion()
	check(is_zero_approx(arena.motion.elapsed) and arena.motion.ingestion_count==0,"restart restores uneaten context map")
	for dimensions in [Vector2i(1360,920),Vector2i(1200,900)]:
		root.size=dimensions
		for frame_index in range(4): await process_frame
		check(wrapper.board_image.size.y>0,"map remains visible at desktop window sizes")
		for control: Control in [wrapper.title,wrapper.toolbar,wrapper.board_image,wrapper.status]:
			check(Rect2(Vector2.ZERO,dimensions).encloses(control.get_global_rect()),"desktop map controls fit window")
	# Actual wrapper signals, not only direct arena setters.
	wrapper.shadows_button.button_pressed=false
	wrapper.set_motion_mode(true)
	arena=wrapper.review
	arena.autoplay=false
	wrapper.route_picker.select(1)
	wrapper.route_picker.item_selected.emit(1)
	wrapper.length_picker.select(3)
	wrapper.length_picker.item_selected.emit(3)
	wrapper.speed_picker.select(1)
	wrapper.speed_picker.item_selected.emit(1)
	check(arena.route_index==1 and arena.length_cells==6 and arena.speed_multiplier==0.5,"map route/length/speed controls update actual replay")
	wrapper.debug_button.button_pressed=true
	wrapper.organic_button.button_pressed=false
	check(arena.show_debug and arena.rig.show_guides and not arena.rig.organic_enabled,"map debug and subtle-motion controls reach shared rig")
	wrapper.step_frame()
	check(not arena.motion.playing and absf(arena.motion.elapsed-1.0/24.0)<0.0001,"single-frame step advances24fps and holds")
	wrapper.scrub.value=0.5
	check(not arena.motion.playing and absf(arena.motion.elapsed-0.5)<0.005,"scrub pauses and seeks map timeline")
	wrapper.set_motion_mode(false)
	arena=wrapper.review
	check(not arena.autoplay and not arena.motion.playing and is_zero_approx(arena.motion.elapsed),"Arena mode is a frozen initial map pose")
	check(arena.route_index==1 and arena.length_cells==6 and arena.show_debug and not arena.show_shadows and not arena.rig.organic_enabled,"mode switch preserves route/length/display choices")
	check(wrapper.board_view.get_child_count()==1,"mode changes retain exactly one map renderer")
	wrapper.set_motion_mode(true)
	arena=wrapper.review
	arena.autoplay=false
	check(arena.route_index==1 and arena.length_cells==6 and arena.motion.playing,"replay mode resumes chosen route from its initial pose")
	check(wrapper.length_picker.selected==3,"length picker reflects actual six-cell replay")
	check(hashes()==source_hashes,"integration checks do not modify original rig/source artwork")
	var report={"passed":failures.is_empty(),"checks":checks,"poses":poses,"triangles":triangles,"max_attachment_error_px":max_attachment_error,"failures":Array(failures),"source_sha256":source_hashes,"limits":"Configured map replays and desktop UI only; not playable steering, feeding, complete collision envelopes, artistic approval or Web/phone acceptance."}
	FileAccess.open(report_path,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s Charlie map: %d checks /%d poses /%d triangles"%["PASS" if failures.is_empty() else "FAIL",checks,poses,triangles])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
