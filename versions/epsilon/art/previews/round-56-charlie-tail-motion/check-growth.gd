extends SceneTree
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const OUT := "res://art/previews/round-56-charlie-tail-motion/"
var failures := PackedStringArray()
func check(ok: bool,message: String) -> void:
	if not ok: failures.append(message)
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var path:=Path.new()
	path.configure(Routes.cells(11),144,72,Routes.meals(11,144))
	var rig:=Rig.new()
	root.add_child(rig)
	rig.configure(path)
	var contact: float=path.foods[0].contact_distance
	var states:=[]
	for advance in [1.0,20.0]:
		path.seek((contact+advance-path.initial_length)/path.speed)
		rig.refresh()
		var tip: Dictionary=rig.body_sections[0]
		states.append({"tail_distance":path.tail_distance,"travel":path.travel,"offset":tip.organic_offset_px,"height":tip.height_px})
	check(states[0].tail_distance==states[1].tail_distance,"scripted growth holds logical tail distance")
	check(absf(states[0].offset-states[1].offset)>0.01,"lateral tail sway continues during travelled growth hold")
	check(states[0].height==0.0 and states[1].height==0.0,"held tail remains at floor elevation")
	path.set_paused(true)
	var held:=rig.vertices.duplicate()
	var uv:=rig.uvs.duplicate()
	path.advance(1)
	rig.refresh()
	check(held==rig.vertices and uv==rig.uvs,"pause freezes growing geometry and paint phase")
	var position: Vector2=rig.head_position
	var drawn: Vector2=rig.drawn_head_position
	rig.organic_enabled=false
	rig.refresh()
	for section: Dictionary in rig.body_sections:
		check(section.organic_offset_px==0.0 and section.organic_width_scale==1.0,"existing Subtle motion toggle disables all geometric sway")
	check(rig.head_position==position and rig.drawn_head_position==drawn,"sway toggle never shifts head")
	rig.free()
	var filename:=OUT+"growth-and-toggle-v1.json"
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"growth_hold_states":states,"limits":"Scripted fixture growth and presentation toggle only; no accepted gameplay feeding/collision behavior."}
	check(not FileAccess.file_exists(filename),"Never overwrite report")
	if not FileAccess.file_exists(filename): FileAccess.open(filename,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s tail growth/toggle:logicaltailheld,lateralswaycontinues,floorheight0,exactpause,toggledoff"%["PASS" if failures.is_empty() else "FAIL"])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
