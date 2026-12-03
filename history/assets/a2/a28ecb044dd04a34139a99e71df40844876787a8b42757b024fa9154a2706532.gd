extends SceneTree
const Tail := preload("res://presentation/charlie2d/head_led_tail_profile.gd")
var checks := 0
func check(value: bool) -> void:
	checks+=1
	assert(value)
func _initialize() -> void:
	var min_opening := INF
	var max_join_error := 0.0
	var max_floor_rounding := 0.0
	for cells100 in range(100,1001):
		var length := float(cells100)*48.0/100
		var taper := Tail.taper_length(length)
		var trim := Tail.tip_trim(length)
		check(trim>0 and trim<=6)
		check(Tail.width_scale(trim,length)==0)
		var previous := 0.0
		for i in range(201):
			var s := trim+trim*float(i)/200
			var width := Tail.width_scale(s,length)
			check(width>=previous-0.000001)
			var floor_radius := Tail.floor_scale(s,length)
			check(floor_radius>=-0.000001 and floor_radius<=width+0.000001)
			var rounding := (width-floor_radius)*13.0
			max_floor_rounding=maxf(max_floor_rounding,rounding)
			check(rounding<1.0)
			previous=width
		var join := trim*2
		var t := join/taper
		var expected := (1+2*t-3*t*t)/taper
		var eps := 0.0001
		var actual := (Tail.width_scale(join,length)-Tail.width_scale(join-eps,length))/eps
		max_join_error=maxf(max_join_error,absf(expected-actual))
		check(absf(expected-actual)<0.00001)
		for i in range(101):
			t=lerpf(join/taper,1,float(i)/100)
			check(absf(Tail.width_scale(t*taper,length)-(t+t*t-t*t*t))<0.000001)
		var opening := Tail.width_scale(trim+1,length)*13
		min_opening=minf(min_opening,opening)
		check(opening>0.95)
	var report := {"passed":true,"checks":checks,"body_lengths":901,"minimum_first_px_half_width":min_opening,"maximum_floor_rounding_px":max_floor_rounding,"maximum_join_derivative_error":max_join_error,"limits":"Profile continuity/monotonicity and visible first-pixel opening; native appearance checked separately."}
	var out := "res://art/previews/round-54-charlie-soft-tail/cap-checks-v3.json"
	assert(not FileAccess.file_exists(out))
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("PASS rounded cap: %d checks; first pixel radius >= %.4f px; join derivative error %.8f"%[checks,min_opening,max_join_error])
	quit()
