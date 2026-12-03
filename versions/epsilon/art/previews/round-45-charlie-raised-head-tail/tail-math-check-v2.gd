extends SceneTree
const Tail := preload("res://presentation/charlie2d/head_led_tail_profile.gd")
var count:=0
var failures:=PackedStringArray()
func check(ok: bool,label: String)->void:
	count+=1
	if not ok and not failures.has(label): failures.append(label)
func _initialize()->void:
	var rows:=[]
	for cells in [1,2,3,4,5,6,10]:
		var length:=float(cells)*48.0
		var taper:=Tail.taper_length(length)
		rows.append({"cells":cells,"tail_taper_px":taper,"tail_cells":taper/48.0,"full_width_remaining_px":length-taper})
	var previous_taper:=-1.0
	for i in range(1921):
		var length:=float(i)*0.25
		var taper:=Tail.taper_length(length)
		check(taper>=0 and taper<=96.00001,"bounded two-cell taper")
		check(taper<=length*0.5+0.00001,"at least half-length remains beyond taper")
		check(taper>=previous_taper,"taper grows monotonically")
		if previous_taper>=0: check(taper-previous_taper<=0.12501,"no quarter-pixel growth discontinuity")
		previous_taper=taper
		var previous_width:=-1.0
		for j in range(101):
			var along:=length*float(j)/100.0
			var width:=Tail.width_scale(along,length)
			check(width>=0 and width<=1.000001,"unit width bound")
			check(width>=previous_width-0.000001,"single monotonic taper with no secondary tip")
			previous_width=width
		check(Tail.width_scale(0,length)==0.0,"one exact pointed tip")
		if length>0: check(absf(Tail.width_scale(length,length)-1.0)<0.000001,"full width before head")
	for point in [144.0,240.0]:
		var step:=0.01
		var left:=(Tail.taper_length(point)-Tail.taper_length(point-step))/step
		var right:=(Tail.taper_length(point+step)-Tail.taper_length(point))/step
		check(absf(left-right)<0.0001,"C1 taper-length joins")
	for cells in [1,2,3,6,10]:
		var length:=float(cells)*48.0
		var taper:=Tail.taper_length(length)
		var slope:=(Tail.width_scale(taper,length)-Tail.width_scale(taper-0.001,length))/0.001
		check(slope<0.00001,"C1 width-to-body join")
	check(Tail.taper_length(-48)==0,"nonpositive length handled")
	check(Tail.width_scale(-1,144)==0,"negative along handled")
	var report:={"passed":failures.is_empty(),"checks":count,"failures":Array(failures),"profiles":rows,"recommendation":"Three-cell initial/minimum for character readability; two-cell supported alternate, one-cell stress only. Tail is a proportion of existing occupied path, not extra cells.","limits":"Math validates taper bounds/continuity, not moving artistic approval; native integration review owned by coordinator."}
	var path:="res://art/previews/round-45-charlie-raised-head-tail/tail-math-check-v2.json"
	assert(not FileAccess.file_exists(path))
	var f:=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"\t")+"\n")
	print("%s tail profile: %d checks;1/2/3/6/10cells taper24/48/72/96/96px"%["PASS" if failures.is_empty() else "FAIL",count])
	quit(0 if failures.is_empty() else 1)
