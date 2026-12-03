extends SceneTree
## Independent render-only contract: palette toggle cannot change movement or geometry.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const OUT := "res://art/previews/round-45-charlie-raised-head-tail/"
var checks := 0
var failures := PackedStringArray()
var poses := 0
var original_hashes := {}
var revision := "v1"
func _initialize() -> void:
	call_deferred("_run")
func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition and not failures.has(message): failures.append(message)
func _snapshot(rig) -> Dictionary:
	return {"vertices":rig.vertices.duplicate(),"uvs":rig.uvs.duplicate(),"indices":rig.indices.duplicate(),
		"sections":rig.body_sections.duplicate(true),"head_position":rig.head_position,"nose_position":rig.nose_position,
		"skull_bounds":rig.skull_bounds,"heading":rig.heading,"view":rig.view_key,
		"sprite_position":rig.front_sprite.position,"sprite_scale":rig.front_sprite.scale,"sprite_rotation":rig.front_sprite.rotation}
func _toggle_check(rig) -> void:
	rig.match_body = false
	rig.refresh()
	var before := _snapshot(rig)
	rig.match_body = true
	rig.refresh()
	check(before==_snapshot(rig),"palette toggle must preserve every captured geometry, UV, head and nose field")
	check(rig.front_material.get_shader_parameter("match_body")==true,"palette toggle reaches shader")
	check(rig.front_sprite.rotation==0.0,"head image remains unrotated")
	poses += 1
func _run() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--revision="): revision=argument.trim_prefix("--revision=")
	var path := Path.new()
	path.configure(Routes.cells(0),144.0)
	var rig := Rig.new()
	root.add_child(rig)
	rig.configure(path)
	check(rig.issues.is_empty(),"rig starts without missing artwork")
	check(rig.views.size()==32,"all 32 retained head-only views remain available")
	var source := Image.new()
	check(source.load_png_from_buffer(FileAccess.get_file_as_bytes(rig.BODY_SOURCE))==OK,"body source loads")
	var allowed := {}
	for y in range(16,34):
		for x in range(66,315):
			var c := source.get_pixel(x,y)
			if c.a>0.8 and c.g>c.r*1.015 and c.g>c.b*1.10 and c.get_luminance()>0.13:
				allowed[c.to_rgba32() & 0xffffff00] = true
	check(rig.green_ramp.size()==6,"shared green ramp has exactly six colors")
	var unique := {}
	var previous_luminance := -1.0
	for c: Color in rig.green_ramp:
		check(allowed.has(c.to_rgba32() & 0xffffff00),"every palette pigment RGB is an exact eligible body pixel")
		check(c.a==1.0,"pigment palette is deliberately opaque independent of source alpha")
		check(c.get_luminance()>=previous_luminance,"palette is ordered dark to light")
		previous_luminance = c.get_luminance()
		unique[c.to_rgba32()] = true
	check(unique.size()==6,"palette pigments are six distinct colors")
	check(rig.native_pixel_step==0.0,"default artwork sampling has no forced pigment blocks")
	for view: Dictionary in rig.views:
		var filename := rig.SOURCE+str(view.closed)
		original_hashes[filename]=FileAccess.get_sha256(filename)
		rig.set_pose_override(float(view.angle),144.0,Vector2(336,288))
		_toggle_check(rig)
		check(rig.view_key==str(view.id),"exact retained yaw angle selects corresponding head-only drawing")
	rig.clear_pose_override()
	var turn_types := {}
	for route_index in [0,1]:
		path.configure(Routes.cells(route_index),48.0)
		for turn: Dictionary in path.turns:
			turn_types[str(turn.incoming)+" -> "+str(turn.outgoing)] = true
			for fraction in [0.0,0.5,1.0]:
				var distance := lerpf(float(turn.entry_distance),float(turn.exit_distance),fraction)
				path.seek((distance-path.initial_length)/path.speed)
				_toggle_check(rig)
	check(turn_types.size()==8,"both senses cover all eight ordered cardinal turn types")
	for filename: String in original_hashes:
		check(FileAccess.get_sha256(filename)==original_hashes[filename],"source head PNGs remain unchanged during rendering toggles")
	var shader := FileAccess.get_file_as_string("res://presentation/charlie2d/head_led_palette.gdshader")
	check(shader.contains("vec4 original = texture(TEXTURE, UV)"),"shader reads original pixel before pigment work")
	check(shader.contains("pigment,original.a)"),"shader output explicitly preserves original alpha")
	var report := {"passed":failures.is_empty(),"checks":checks,"poses":poses,"turn_types":turn_types.keys(),
		"green_palette_rgba8":Array(rig.green_ramp).map(func(c: Color): return c.to_rgba32()),
		"native_pixel_step":rig.native_pixel_step,"failures":Array(failures),
		"source_head_sha256":original_hashes,
		"limit":"This checks material-only geometry invariants, source palette provenance and explicit alpha code. Native GPU versions/alpha/feature readback and artistic review remain separate checks."}
	var output := OUT+"cohesion-regression-checks-"+revision+".json"
	check(not FileAccess.file_exists(output),"never overwrite an existing named report")
	if not FileAccess.file_exists(output):
		var file := FileAccess.open(output,FileAccess.WRITE)
		file.store_string(JSON.stringify(report,"\t")+"\n")
	print("%s pixel-cohesion material: %d checks / %d poses / six exact body pigments / eight ordered turns" % ["PASS" if failures.is_empty() else "FAIL",checks,poses])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
