extends SceneTree
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Drive := preload("res://presentation/charlie2d/head_led_tail_dynamics.gd")
const Organic := preload("res://presentation/charlie2d/head_led_organic_motion.gd")
const OUT := "res://art/previews/round-57-charlie-driven-tail/"
var failures := PackedStringArray()
var checks := 0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok and not failures.has(message):failures.append(message)
func _initialize() -> void:
	var paths := []
	for direction in [0,1,-1]:
		var path := Path.new()
		var cells: Array[Vector2i] = [Vector2i(0,8),Vector2i(8,8)]
		cells.append(Vector2i(20,8) if direction==0 else Vector2i(8,8+direction*8))
		path.configure(cells,144,72)
		paths.append(path)
	var rows := []
	var maximum := 0.0
	var first_turn_time := (float(paths[1].turns[0].entry_distance)-72.0)/72.0
	var peak_lag := 0.0
	var peak_recoil := 0.0
	var max_temporal_step := 0.0
	var previous := 0.0
	var straight_max := 0.0
	for i in range(721):
		var time := float(i)/60.0
		var values: Array[float]=[]
		for path in paths:
			path.seek(time)
			values.append(Drive.response(path))
		var bent := values[1]-values[0]
		var mirrored := values[2]-values[0]
		if time<first_turn_time-12.0/72.0:
			check(absf(bent)<0.00001 and absf(mirrored)<0.00001,"no bend anticipation before occupied root section bends")
		if time>first_turn_time and time<first_turn_time+2.0:
			peak_lag=minf(peak_lag,bent)
			peak_recoil=maxf(peak_recoil,bent)
		check(absf(values[1])<=7.00001 and absf(values[2])<=7.00001,"smooth tail bound")
		check(absf(bent+mirrored)<0.7,"opposite turns reverse lag with only quiet body-wave asymmetry")
		maximum=maxf(maximum,absf(bent))
		straight_max=maxf(straight_max,absf(values[0]))
		max_temporal_step=maxf(max_temporal_step,absf(values[1]-previous))
		previous=values[1]
		if i%3==0:rows.append({"time":time,"straight":values[0],"right_turn":values[1],"left_turn":values[2]})
	check(peak_lag < -2.0,"body turn produces visible delayed tail lag")
	check(peak_recoil > 0.1,"tail catches up and softly recoils")
	check(straight_max<0.8,"straight travel inherits only quiet body drive")
	check(max_temporal_step<0.7,"no frame-sized snaps")
	var path=paths[1]
	path.seek(path.duration)
	check(absf(Drive.response(path))<0.001,"stopped driver settles during final hold")
	path.seek(first_turn_time+0.4)
	var held := Drive.response(path)
	path.seek(0.5)
	path.seek(first_turn_time+0.4)
	check(Drive.response(path)==held,"seek response is exact independent of call order")
	path.set_paused(true)
	path.advance(1)
	check(Drive.response(path)==held,"pause freezes spring time")
	# Spatial derivative includes the supplied tail field and attachment fade.
	var derivative_error := 0.0
	for i in range(1400):
		var s := 0.2+float(i)*0.1
		var response := Organic.sample(s,144,150,0.0,5.0)
		var a := Organic.sample(s-0.01,144,150,0.0,5.0)
		var b := Organic.sample(s+0.01,144,150,0.0,5.0)
		derivative_error=maxf(derivative_error,absf(float(response.derivative)-(float(b.offset_px)-float(a.offset_px))/0.02))
		if s>=120:check(response.offset_px==0.0,"complete skull overlap stays fixed")
	check(derivative_error<0.001,"driven-tail spatial derivative matches finite difference")
	var report := {"passed":failures.is_empty(),"checks":checks,"failures":Array(failures),"peak_lag_px":peak_lag,"peak_recoil_px":peak_recoil,"straight_driver_max_px":straight_max,"max_frame_delta_px":max_temporal_step,"derivative_error":derivative_error,"samples":rows,"limits":"Engine math/causality, not artistic approval. Driver samples occupied body and reconstructed accepted growth; tail is a damped presentation response, not a full mass-chain simulation."}
	var file := OUT+"drive-check-v2.json"
	assert(not FileAccess.file_exists(file))
	FileAccess.open(file,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s driven-tail:%d checks lag%.4f recoil%.4f straight%.4f maxstep%.4f derivative%.7f"%["PASS" if failures.is_empty() else "FAIL",checks,peak_lag,peak_recoil,straight_max,max_temporal_step,derivative_error])
	for failure in failures:push_error(failure)
	quit(0 if failures.is_empty() else 1)
