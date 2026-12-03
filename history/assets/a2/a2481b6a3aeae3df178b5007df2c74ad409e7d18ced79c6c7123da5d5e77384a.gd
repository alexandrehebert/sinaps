extends SceneTree
const Selection := preload("res://presentation/charlie2d/head_led_heading_views.gd")
const SOURCE := "res://art/exports/snake-rig-v7/"
const OUT := "res://art/previews/round-46-charlie-organic-turn/"
var failures := PackedStringArray()
var checks:=0
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok and not failures.has(message): failures.append(message)
func run() -> void:
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"manifest.json"))
	var views: Array[Dictionary]=[]
	var source_hashes:={}
	var axes:=[]
	for source: Dictionary in manifest.views:
		views.append(source)
		var path:=SOURCE+str(source.closed)
		source_hashes[path]=FileAccess.get_sha256(path)
		var image:=Image.new()
		image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
		var pixels: Array[Vector2]=[]
		var sum:=Vector2.ZERO
		for y in image.get_height():
			for x in image.get_width():
				if image.get_pixel(x,y).a>0.8:
					var p:=Vector2(x+0.5,y+0.5)
					pixels.append(p)
					sum+=p
		var center:=sum/float(pixels.size())
		var xx:=0.0
		var yy:=0.0
		var xy:=0.0
		for p in pixels:
			var q:=p-center
			xx+=q.x*q.x
			yy+=q.y*q.y
			xy+=q.x*q.y
		var theta:=0.5*atan2(2*xy,xx-yy)
		var heading:=float(source.angle)
		if absf(wrapf(theta+PI-heading,-PI,PI))<absf(wrapf(theta-heading,-PI,PI)): theta+=PI
		axes.append({"id":source.id,"requested_degrees":rad_to_deg(heading),"silhouette_principal_axis_degrees":fposmod(rad_to_deg(theta),360),"anisotropy":sqrt(pow(xx-yy,2)+4*xy*xy)/(xx+yy)})
	var previous:=-INF
	var selected_ids:={}
	for i in range(7201):
		var requested:=TAU*float(i)/7200
		var selected:=Selection.select(views,requested)
		check(str(selected.id)!="view-255","misoriented inserted frame is never selected")
		var angle:=float(selected.angle)
		if i>7000 and angle<0.1: angle+=TAU
		check(angle+0.00001>=previous,"calibrated requested yaw order does not regress across forward sweep")
		previous=angle
		selected_ids[str(selected.id)]=true
	for radians in [0.0,PI/2,PI,PI*1.5]:
		check(absf(wrapf(float(Selection.select(views,radians).angle)-radians,-PI,PI))<0.0001,"exact cardinal drawing preserved")
	check(selected_ids.size()==31,"one bad drawing omitted;31retained drawings remain selectable")
	for path: String in source_hashes:
		check(FileAccess.get_sha256(path)==source_hashes[path],"source artwork stays unchanged")
	var file:=FileAccess.open(OUT+"direction-selection-checks-v1.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":failures.is_empty(),"checks":checks,"selected_count":selected_ids.size(),"source_sha256":source_hashes,"failures":Array(failures),"silhouette_axes":axes,"limits":"Principal axes are silhouette diagnostics, not anatomical yaw measurements; source-paint ordering correction is visually reviewed in native strips."},"\t")+"\n")
	print("%s direction selection: %d checks;31retained drawings /7201headings"%["PASS" if failures.is_empty() else "FAIL",checks])
	for axis in axes:
		if str(axis.id) in ["view-210","view-240","view-255","view-270","view-300"]: print(axis)
	quit(0 if failures.is_empty() else 1)
