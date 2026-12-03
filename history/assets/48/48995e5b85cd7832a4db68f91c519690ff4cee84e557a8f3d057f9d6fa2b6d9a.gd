extends Node2D
## Skull center leads; the complete flexible ribbon follows its actual trail.
## Uses retained head-ONLY artwork: no painted or articulated rigid neck.
const SkinShader := preload("res://presentation/charlie2d/head_led_skin.gdshader")
const HeadShader := preload("res://presentation/charlie2d/head_led_palette.gdshader")
const OutlineShader := preload("res://presentation/charlie2d/whole_snake_outline.gdshader")
const ArenaRaster := preload("res://presentation/arena/arena_raster.gd")
const Palette := preload("res://presentation/charlie2d/head_led_palette.gd")
const TailProfile := preload("res://presentation/charlie2d/head_led_tail_profile.gd")
const HeadingViews := preload("res://presentation/charlie2d/head_led_heading_views.gd")
const TailDynamics := preload("res://presentation/charlie2d/head_led_tail_dynamics.gd")
const Organic := preload("res://presentation/charlie2d/head_led_organic_motion.gd")
const ViewFinish := preload("res://presentation/charlie2d/head_led_view_finish.gd")
const HeightProfile := preload("res://presentation/charlie2d/head_led_height_profile.gd")
const Bandana := preload("res://presentation/charlie2d/head_led_bandana.gd")
const SOURCE := "res://art/exports/snake-rig-v7/"
const BODY_SOURCE := "res://art/exports/arena-review-v4/charlie-east-finish-v1.png"
const HEAD_SCALE := 0.75
const HALF_WIDTH := 13.0
const SKIN_REPEAT_PX := 48.0
const GAMEPLAY_SOURCE := "res://art/previews/round-01/a-twilight-v1.png"
const GAMEPLAY_BODY_TILE := Rect2i(1290,419,48,28)
const SAMPLE_STEP := 1.0
var motion
var issues := PackedStringArray()
var views: Array[Dictionary] = []
var body_sections: Array[Dictionary] = []
var vertices := PackedVector2Array()
var uvs := PackedVector2Array()
var indices := PackedInt32Array()
var body_strip := MeshInstance2D.new()
var front_sprite := Sprite2D.new()
var bandana := Bandana.new()
var show_bandana := false
var painted_snake := CanvasGroup.new()
var outline_material := ShaderMaterial.new()
var contour_enabled := true
var guide_overlay := Node2D.new()
var body_material := ShaderMaterial.new()
var front_material := ShaderMaterial.new()
var body_length := 0.0
var head_position := Vector2.ZERO
var drawn_head_position := Vector2.ZERO
var ground_nose_position := Vector2.ZERO
var head_lift_px := 6.0:
	set(value):
		head_lift_px = clampf(value,0.0,12.0)
var effective_head_lift_px := 6.0
var artwork_cohesion := true
var long_tail := true
var show_ground_shadow := true
var nose_position := Vector2.ZERO
var muzzle_position := Vector2.ZERO
var heading := Vector2.RIGHT
var skull_bounds := Rect2()
var selected_view: Dictionary = {}
var view_key := ""
var tail_response_px := 0.0
var organic_enabled := true
var legacy_heading_views := false
var seamless_join := true
var jaw_belly_join := true
var organic_travel_override := -1.0
var match_body := false
var native_pixel_step := 0.0
var green_ramp := PackedColorArray()
var plain_mode := false
var show_guides := true
var _override := false
var _override_angle := 0.0
var _override_length := 144.0
var _override_anchor := Vector2(336,288)

func configure(path) -> void:
	motion = path
	issues.clear()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if body_strip.get_parent() == null:
		painted_snake.name = "WholeSnakeContour"
		painted_snake.fit_margin = 2.0
		painted_snake.clear_margin = 2.0
		outline_material.shader = OutlineShader
		outline_material.set_shader_parameter("contour_ink",ArenaRaster.CONTOUR_TINT)
		outline_material.set_shader_parameter("alpha_cutoff",ArenaRaster.CONTOUR_ALPHA_CUTOFF)
		outline_material.set_shader_parameter("side_opacity",ArenaRaster.CONTOUR_SIDE_OPACITY)
		outline_material.set_shader_parameter("lower_opacity",ArenaRaster.CONTOUR_LOWER_OPACITY)
		painted_snake.material = outline_material
		add_child(painted_snake)
		body_strip.name = "FlexibleBodyIncludingNeck"
		painted_snake.add_child(body_strip)
		bandana.configure()
		painted_snake.add_child(bandana)
		front_sprite.name = "HeadOnly"
		front_sprite.centered = false
		painted_snake.add_child(front_sprite)
		guide_overlay.name = "GroundAndRaisedHeadGuides"
		guide_overlay.draw.connect(_draw_guides)
		add_child(guide_overlay)
		body_material.shader = SkinShader
		body_strip.material = body_material
		front_material.shader = HeadShader
		front_material.set_shader_parameter("head_scale",HEAD_SCALE)
		front_sprite.material = front_material
		var body := _image(BODY_SOURCE)
		if body != null:
			green_ramp = Palette.from_body(body)
			front_material.set_shader_parameter("green_ramp",green_ramp)
			var gameplay := _image(GAMEPLAY_SOURCE)
			var painted_tile := gameplay.get_region(GAMEPLAY_BODY_TILE) if gameplay!=null else body.get_region(Rect2i(66,0,249,56))
			var texture := ImageTexture.create_from_image(painted_tile)
			body_strip.texture = texture
			body_material.set_shader_parameter("body_image",texture)
			front_material.set_shader_parameter("body_image",texture)
		_load_views()
	refresh()

func _image(path: String) -> Image:
	var image := ViewFinish.read_image(path)
	if image == null:
		issues.append("Cannot load " + path)
		return null
	return image

func _load_views() -> void:
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"manifest.json"))
	var reference_green := ViewFinish.gameplay_green_mean()
	for source: Dictionary in manifest.views:
		var image := ViewFinish.drawn_east() if str(source.id)=="e" else _image(SOURCE+str(source.closed))
		if image == null: continue
		var bounds := image.get_used_rect()
		# Register the visible skull center, not the old canvas anchor/socket.
		var center := Vector2(bounds.position)+Vector2(bounds.size)*0.5
		var axis := Vector2.from_angle(float(source.angle))
		var nose := center
		var lead := -INF
		for y in range(bounds.position.y,bounds.end.y):
			for x in range(bounds.position.x,bounds.end.x):
				if image.get_pixel(x,y).a < 0.85: continue
				var p := Vector2(x+0.5,y+0.5)
				var projection := (p-center).dot(axis)
				if projection > lead:
					lead = projection
					nose = p
		var entry := source.duplicate(true)
		entry["center"] = center
		entry["bounds"] = bounds
		entry["nose"] = nose
		var cream := PackedVector2Array()
		for y in range(bounds.position.y,bounds.end.y):
			for x in range(bounds.position.x,bounds.end.x):
				var c := image.get_pixel(x,y)
				var point := (Vector2(x+0.5,y+0.5)-center)*HEAD_SCALE
				if c.a>0.85 and c.r>c.g*1.015 and c.g>c.b*1.05 and c.get_luminance()>0.30 and point.y>1.0 and point.dot(axis)<-2.5:
					cream.append(point)
		entry["rear_cream"] = cream
		entry["texture"] = ImageTexture.create_from_image(image)
		entry["green_gain"] = ViewFinish.green_gain(image,reference_green)
		entry["runtime_source"] = ViewFinish.TURNAROUND_SOURCE+"#frame0" if str(source.id)=="e" else SOURCE+str(source.closed)
		views.append(entry)

func set_pose_override(angle_rad: float,length_px: float,anchor: Vector2=Vector2(336,288)) -> void:
	_override = true
	_override_angle = fposmod(angle_rad,TAU)
	_override_length = maxf(length_px,1.0)
	_override_anchor = anchor
	refresh()

func clear_pose_override() -> void:
	_override = false
	refresh()

func _sample(along: float) -> Dictionary:
	if _override:
		var axis := Vector2.from_angle(_override_angle)
		return {"position":_override_anchor-axis*(body_length-along),"tangent":axis,"width_scale":1.0}
	return motion.sample(along)

func refresh() -> void:
	if motion == null and not _override: return
	body_length = _override_length if _override else motion.body_length
	var state := _sample(body_length)
	head_position = state.position
	effective_head_lift_px = HeightProfile.effective_lift(body_length,head_lift_px)
	if organic_enabled:
		var remaining := INF
		if motion != null and not _override and organic_travel_override < 0.0:
			remaining = motion.maximum_travel - motion.travel
		var lift_ceiling := HeightProfile.effective_lift(body_length,HeightProfile.MAX_LIFT_PX)
		var bob_room := minf(effective_head_lift_px,lift_ceiling-effective_head_lift_px)
		effective_head_lift_px += Organic.head_bob(_travel_distance(),remaining)*minf(1.0,bob_room/Organic.HEAD_BOB_PX)
	drawn_head_position = head_position-Vector2(0,effective_head_lift_px)
	heading = state.tangent
	if legacy_heading_views:
		var error := INF
		for view: Dictionary in views:
			var difference := absf(wrapf(heading.angle()-float(view.angle),-PI,PI))
			if difference < error:
				error = difference
				selected_view = view
	else:
		selected_view = HeadingViews.select(views,heading.angle())
	tail_response_px = TailDynamics.response(motion) if organic_enabled and not _override and organic_travel_override<0.0 else 0.0
	_rebuild_body()
	bandana.refresh(self)
	bandana.visible=show_bandana and not plain_mode
	if not selected_view.is_empty():
		view_key = str(selected_view.id)
		front_sprite.texture = selected_view.texture
		front_material.set_shader_parameter("skull_center",selected_view.center)
		front_material.set_shader_parameter("view_green_gain",selected_view.green_gain)
		front_material.set_shader_parameter("skull_half_size",Vector2(selected_view.bounds.size)*0.5)
		front_material.set_shader_parameter("head_forward",heading)
		front_sprite.position = drawn_head_position-Vector2(selected_view.center)*HEAD_SCALE
		front_sprite.scale = Vector2.ONE*HEAD_SCALE
		front_sprite.rotation = 0.0
		var bounds: Rect2i = selected_view.bounds
		skull_bounds = Rect2(drawn_head_position-Vector2(bounds.size)*HEAD_SCALE*0.5,Vector2(bounds.size)*HEAD_SCALE)
		ground_nose_position = head_position+(Vector2(selected_view.nose)-Vector2(selected_view.center))*HEAD_SCALE
		nose_position = ground_nose_position-Vector2(0,effective_head_lift_px)
		muzzle_position = nose_position
	body_material.set_shader_parameter("plain_mode",plain_mode)
	outline_material.set_shader_parameter("contour_enabled",contour_enabled and not plain_mode)
	body_material.set_shader_parameter("cohesion_enabled",artwork_cohesion)
	body_material.set_shader_parameter("organic_enabled",organic_enabled)
	body_material.set_shader_parameter("organic_phase",_travel_distance()*TAU/168.0)
	_update_join_coverage()
	front_material.set_shader_parameter("seamless_join",seamless_join)
	front_material.set_shader_parameter("cohesion_enabled",artwork_cohesion)
	front_material.set_shader_parameter("body_length_px",body_length)
	front_material.set_shader_parameter("body_half_width",HALF_WIDTH)
	front_material.set_shader_parameter("body_repeat_px",SKIN_REPEAT_PX)
	front_material.set_shader_parameter("plain_mode",plain_mode)
	front_material.set_shader_parameter("match_body",match_body)
	front_material.set_shader_parameter("native_pixel_step",native_pixel_step)
	front_material.set_shader_parameter("organic_enabled",organic_enabled)
	front_material.set_shader_parameter("turn_flex",clampf(_ground_curvature(body_length)*24.0,-1.0,1.0))
	front_material.set_shader_parameter("organic_phase",_travel_distance()*TAU/168.0)
	guide_overlay.queue_redraw()
	queue_redraw()

func _update_join_coverage() -> void:
	# Exact projected cross sections of the existing flexible mesh. No rigid neck,
	# guessed socket or second motion path is used to hide the internal outline.
	var sections := PackedVector4Array()
	var first := maxi(0,body_sections.size()-34)
	for i in range(first,body_sections.size()):
		var left: Vector2 = body_sections[i].left-drawn_head_position
		var right: Vector2 = body_sections[i].right-drawn_head_position
		sections.append(Vector4(left.x,left.y,right.x,right.y))
	front_material.set_shader_parameter("join_section_count",sections.size())
	while sections.size()<34: sections.append(Vector4.ZERO)
	front_material.set_shader_parameter("join_sections",sections)

func _travel_distance() -> float:
	if organic_travel_override>=0.0: return organic_travel_override
	return float(motion.travel) if motion!=null and not _override else 0.0

func _ground_curvature(along: float) -> float:
	var lo := maxf(0.0,along-12.0)
	var hi := minf(body_length,along+12.0)
	if hi-lo<0.0001: return 0.0
	var first := _sample(lo)
	var last := _sample(hi)
	return Vector2(first.tangent).angle_to(Vector2(last.tangent))/(hi-lo)

func _display_state(along: float) -> Dictionary:
	var state := _sample(along)
	var height := HeightProfile.height(along,body_length,effective_head_lift_px)
	var organic := {"offset_px":0.0,"derivative":0.0,"width_scale":1.0}
	if organic_enabled:
		organic = Organic.sample(along,body_length,_travel_distance(),_ground_curvature(along),tail_response_px)
	var axis: Vector2 = state.tangent
	var normal := Vector2(-axis.y,axis.x)
	var taper := TailProfile.width_scale(along,body_length) if long_tail else smoothstep(0.0,minf(27.0,body_length*0.6),along)
	var floor_scale := TailProfile.floor_scale(along,body_length) if long_tail else taper
	var floor_offset := TailProfile.floor_offset(floor_scale,HALF_WIDTH if artwork_cohesion else 11.25,axis)
	return {"position":Vector2(state.position)+Vector2(0,floor_offset-height)+normal*float(organic.offset_px),"height_px":height,"floor_offset_px":floor_offset,"organic":organic}

func _rebuild_body() -> void:
	vertices.clear()
	uvs.clear()
	indices.clear()
	body_sections.clear()
	var colors := PackedColorArray()
	var bands := PackedFloat32Array()
	var steps := maxi(1,ceili(body_length/SAMPLE_STEP))
	var samples: Array[float] = []
	var cap_end := 0.0
	if long_tail:
		var trim := TailProfile.tip_trim(body_length)
		cap_end=trim*2.0
		var cap_steps := maxi(1,ceili(trim/SAMPLE_STEP))
		for index in range(cap_steps+1):
			samples.append(lerpf(trim,cap_end,float(index)/float(cap_steps)))
	# Preserve the original sample lattice everywhere beyond the local cap.
	# Resampling the complete ribbon needlessly changed rear-skull coverage.
	for index in range(steps+1):
		var along := body_length*float(index)/float(steps)
		if not long_tail or along>cap_end+0.0001: samples.append(along)
	for index in range(samples.size()):
		var along := samples[index]
		var state := _sample(along)
		var display := _display_state(along)
		var ground_axis: Vector2 = state.tangent
		var ground_center: Vector2 = state.position
		var center: Vector2 = display.position
		# Derive normals from the complete projected/displaced curve, including
		# curvature-dependent attenuation, rather than assuming a straight neck.
		var before := _display_state(maxf(0.0,along-0.5))
		var after := _display_state(minf(body_length,along+0.5))
		var axis := (Vector2(after.position)-Vector2(before.position)).normalized()
		# Elevation translates each ground cross section vertically. Turning its
		# width with the projected centerline made a steep neck pinch/fold.
		var normal := Vector2(-ground_axis.y,ground_axis.x)
		var taper_scale := TailProfile.width_scale(along,body_length) if long_tail else smoothstep(0.0,minf(27.0,body_length*0.6),along)
		var width := (HALF_WIDTH if artwork_cohesion else 11.25)*taper_scale
		width *= float(state.get("width_scale",1.0))*float(display.organic.width_scale)
		var left := center-normal*width
		var right := center+normal*width
		body_sections.append({"along":along,"position":center,"ground_position":ground_center,"ground_tangent":ground_axis,"height_px":display.height_px,"floor_offset_px":display.floor_offset_px,"organic_offset_px":display.organic.offset_px,"organic_derivative":display.organic.derivative,"organic_width_scale":display.organic.width_scale,"tangent":axis,"half_width":width,"taper_scale":taper_scale,"left":left,"right":right})
		vertices.append_array(PackedVector2Array([left,right]))
		var material := along/(SKIN_REPEAT_PX if artwork_cohesion else 249.0*HEAD_SCALE)
		uvs.append_array(PackedVector2Array([Vector2(material,0),Vector2(material,1)]))
		var color := Color(pow(absf(ground_axis.x),1.6),1.0 if ground_axis.x>=0 else 0.0,0,1)
		var band := 0.24*color.r
		if width>0.0001 and seamless_join and jaw_belly_join and body_length-along<40.0 and not selected_view.is_empty():
			for cream: Vector2 in selected_view.rear_cream:
				var delta := drawn_head_position+cream-center
				if absf(delta.dot(ground_axis))>2.0: continue
				var side := 0.5+delta.dot(normal)/(width*2.0)*(1.0 if ground_axis.x>=0.0 else -1.0)
				if side<0.4 or side>1.0: continue
				band=maxf(band,minf(1.0-side,0.24*color.r+0.08*pow(absf(heading.x),1.6)))
		bands.append(band)
		colors.append_array(PackedColorArray([color,color]))
		if index>0:
			var p := (index-1)*2
			if index==1:
				# The coincident first pair is one point; omit its zero-area face.
				indices.append_array(PackedInt32Array([p+1,p+2,p+3]))
			else:
				indices.append_array(PackedInt32Array([p,p+2,p+1,p+1,p+2,p+3]))
	# Short triangular filter follows the drawn jaw without a per-pixel jagged
	# boundary. Only pigment placement changes; the same ribbon stays flexible.
	for index in range(body_sections.size()):
		var total := 0.0
		var weight := 0.0
		for neighbor in range(maxi(0,index-4),mini(body_sections.size(),index+5)):
			var w := 5.0-absf(float(neighbor-index))
			total+=maxf(0.0,bands[neighbor]-0.24*colors[neighbor*2].r)*w
			weight+=w
		var c := colors[index*2]
		# Mesh colors use RGBA8. Carry only fitted excess so quantizing a
		# duplicate baseline cannot leak cream into distant/vertical sections.
		c.b=floorf(clampf(total/weight,0.0,0.08)*255.0)/255.0

		colors[index*2]=c
		colors[index*2+1]=c
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	body_strip.mesh = mesh

func bandana_pose_report() -> Dictionary:
	return bandana.pose_report()

func geometry_report() -> Dictionary:
	return {"head_position":head_position,"heading":heading,"body_length":body_length,"view":view_key,"sections":body_sections.size(),"triangles":indices.size()/3,"rigid_neck":false,"head_scale":HEAD_SCALE,"skull_bounds":skull_bounds,"head_lift_px":head_lift_px,"effective_head_lift_px":effective_head_lift_px,"drawn_head_position":drawn_head_position,"organic_enabled":organic_enabled,"legacy_heading_views":legacy_heading_views,"tail_trim_px":TailProfile.tip_trim(body_length) if long_tail else 0.0,"tail_taper_px":TailProfile.taper_length(body_length) if long_tail else minf(27.0,body_length*0.6)}

func _draw() -> void:
	if show_ground_shadow and effective_head_lift_px>0.0:
		# Stepped plum footprint on the floor; it never changes logical occupancy.
		var shadow_center := head_position+Vector2(1,5)
		for layer in range(3):
			var outline := PackedVector2Array()
			var size := Vector2(maxf(8.0,skull_bounds.size.x*0.42-layer*3.0),8.0-layer*1.5)
			for i in range(16):
				var p := shadow_center+Vector2(cos(TAU*i/16.0)*size.x,sin(TAU*i/16.0)*size.y)
				outline.append((p/2.0).round()*2.0)
			draw_colored_polygon(outline,Color(0.12,0.07,0.16,0.11))

func _draw_guides() -> void:
	if not show_guides: return
	if show_bandana:
		var cloth:=bandana_pose_report()
		guide_overlay.draw_line(cloth.center,cloth.knot,Color("ff876f"),1.0)
		guide_overlay.draw_circle(cloth.knot,2.0,Color("ffcf78"))
	var cell := (head_position/48.0).floor()*48.0
	guide_overlay.draw_rect(Rect2(cell,Vector2(48,48)),Color(0.2,0.9,1,0.65),false,1)
	guide_overlay.draw_rect(skull_bounds,Color(0.75,0.8,0.9,0.5),false,1)
	for index in range(0,body_sections.size(),12):
		guide_overlay.draw_circle(body_sections[index].position,1.8,Color(0.4,0.8,1,0.9))
	guide_overlay.draw_line(head_position,drawn_head_position,Color("f9b5dc"),1.0)
	guide_overlay.draw_circle(drawn_head_position,2,Color("f9b5dc"))
	guide_overlay.draw_circle(head_position,3,Color("55e7ff"))
	guide_overlay.draw_circle(nose_position,2.5,Color("ffd366"))
	var tip := head_position+heading*36
	guide_overlay.draw_line(head_position,tip,Color("55e7ff"),1.5)
	guide_overlay.draw_line(tip,tip-heading.rotated(0.5)*7,Color("55e7ff"),1.5)
	guide_overlay.draw_line(tip,tip-heading.rotated(-0.5)*7,Color("55e7ff"),1.5)
