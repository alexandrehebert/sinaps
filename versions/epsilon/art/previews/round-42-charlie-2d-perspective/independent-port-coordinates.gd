extends SceneTree
const Rig := preload("res://presentation/charlie2d/perspective_rig_2d.gd")
const Motion := preload("res://presentation/motion/snake_motion_path.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var motion := Motion.new()
	var cells: Array[Vector2i] = [Vector2i(0, 0), Vector2i(13, 0)]
	motion.configure(cells, 144.0)
	var rig := Rig.new()
	root.add_child(rig)
	rig.configure(motion)
	var missed: Array[Dictionary] = []
	for degrees in [37.5, 52.5, 67.5, 68.0, 111.0, 111.5, 112.0, 112.5]:
		var angle := deg_to_rad(float(degrees))
		rig.set_pose_override(angle, 48.0)
		var image: Image = rig.front_sprite.texture.get_image()
		var end: Vector2 = (Vector2(rig.vertices[-2]) + Vector2(rig.vertices[-1])) * 0.5 - rig.front_sprite.position
		var half_width := Vector2(rig.vertices[-2]).distance_to(Vector2(rig.vertices[-1])) * 0.5
		var normal := Vector2(-sin(angle), cos(angle))
		for step in 55:
			var across := lerpf(-half_width + 1.0, half_width - 1.0, float(step) / 54.0)
			var point := end + normal * across
			var at := Vector2i(point.floor())
			var alpha := image.get_pixelv(at).a
			if alpha < 0.8:
				missed.append({"requested_degrees":degrees,"selected_view":rig.view_key,"step":step,"source_coordinate":[at.x,at.y],"source_point":[point.x,point.y],"alpha":alpha,"actual_end_center":[end.x,end.y],"actual_half_width":half_width,"left_actual_vertex":[rig.vertices[-2].x,rig.vertices[-2].y],"right_actual_vertex":[rig.vertices[-1].x,rig.vertices[-1].y]})
	var path := "res://art/previews/round-42-charlie-2d-perspective/independent-coverage-coordinates-v4.json"
	if FileAccess.file_exists(path):
		push_error("Refusing to replace coordinate report")
		quit(1)
		return
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify({"missed":missed,"note":"Exact source-pixel misses under actual PackedVector2 render geometry; no assertion threshold relaxed."},"\t")+"\n")
	print(JSON.stringify(missed))
	rig.free()
	quit()
