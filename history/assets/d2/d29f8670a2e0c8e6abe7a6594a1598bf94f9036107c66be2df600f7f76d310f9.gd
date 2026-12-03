extends SceneTree
const Organic := preload("res://presentation/charlie2d/head_led_organic_motion.gd")
const Tail := preload("res://presentation/charlie2d/head_led_tail_profile.gd")
const OUT := "res://art/previews/round-56-charlie-tail-motion/"
var checks := 0
var failures := PackedStringArray()
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok and not failures.has(message): failures.append(message)
func _initialize() -> void:
	var max_offset := 0.0
	var max_derivative_error := 0.0
	var tail_energy := 0.0
	var body_energy := 0.0
	var different_cycle_samples := 0
	var maximum_temporal_step := 0.0
	var previous_tip := 0.0
	var count := 0
	for travel100 in range(1,2401):
		var travel := float(travel100)*0.5
		var tip := Organic.sample(Tail.tip_trim(144),144,travel)
		var body := Organic.sample(80,144,travel)
		tail_energy+=tip.offset_px*tip.offset_px
		body_energy+=body.offset_px*body.offset_px
		if travel100>1: maximum_temporal_step=maxf(maximum_temporal_step,absf(tip.offset_px-previous_tip))
		previous_tip=tip.offset_px
		var next_cycle := Organic.sample(Tail.tip_trim(144),144,travel+112)
		if absf(tip.offset_px-next_cycle.offset_px)>0.05:different_cycle_samples+=1
		check(tip==Organic.sample(Tail.tip_trim(144),144,travel),"same travel reproduces deterministic tail motion")
		count+=1
	var tail_rms:=sqrt(tail_energy/count)
	var body_rms:=sqrt(body_energy/count)
	check(tail_rms>1.0 and tail_rms>body_rms*4,"tail has visibly greater motion than middle body")
	check(different_cycle_samples>count*0.75,"successive nominal swings have changing shape/timing")
	check(maximum_temporal_step<0.25,"distance steps change sway smoothly")
	for cells in [1,2,3,6,10]:
		var length: float = cells*48.0
		for travel in [0.0,12.0,24.0,79.0,112.0,181.0,360.0,720.0]:
			for i in range(121):
				var along := length*float(i)/120
				var state := Organic.sample(along,length,travel,0.02)
				max_offset=maxf(max_offset,absf(state.offset_px))
				check(absf(state.offset_px)<=5.75,"body plus tail sway has a bounded floor displacement")
				check(absf(state.width_scale-1.0)<=0.007001,"tail motion does not inflate body width")
				if length-along<=24.0: check(state.offset_px==0.0 and state.width_scale==1.0,"complete skull overlap stays fixed")
				if travel==0.0: check(state.offset_px==0.0,"start pose is exact and ramps into motion")
				if along>0.01 and along<length-0.01:
					var eps := 0.001
					var numerical: float=(Organic.sample(along+eps,length,travel,0.02).offset_px-Organic.sample(along-eps,length,travel,0.02).offset_px)/(2*eps)
					var error: float=absf(numerical-float(state.derivative))
					max_derivative_error=maxf(max_derivative_error,error)
					check(error<0.0001,"analytic spatial derivative matches constant-curvature finite differences")
	# Noise knots are C2; values and speed remain continuous at boundaries.
	for knot in range(-10,31):
		var left:=Organic._noise(float(knot)-0.00001,47)
		var right:=Organic._noise(float(knot)+0.00001,47)
		check(absf(left.x-right.x)<0.00001 and absf(left.y-right.y)<0.00001,"noise knots do not create positional or velocity jumps")
	var report:={"passed":failures.is_empty(),"checks":checks,"failures":Array(failures),"normal_length_tail_rms_px":tail_rms,"middle_body_rms_px":body_rms,"tail_to_body_rms_ratio":tail_rms/body_rms,"different_successive_cycle_samples":different_cycle_samples,"cycle_samples":count,"maximum_half_px_travel_step_px":maximum_temporal_step,"sampled_maximum_offset_px":max_offset,"maximum_spatial_derivative_error":max_derivative_error,"limits":"Deterministic distance-driven presentation checks; derivatives hold supplied curvature fixed. No art approval or gameplay collision acceptance."}
	var output:=OUT+"motion-math-v2.json"
	check(not FileAccess.file_exists(output),"Never overwrite report")
	if not FileAccess.file_exists(output): FileAccess.open(output,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s tail sway math: %d checks; tail %.3fpx RMS/body %.3fpx RMS, %.2fx; derivative error %.8f"%["PASS" if failures.is_empty() else "FAIL",checks,tail_rms,body_rms,tail_rms/body_rms,max_derivative_error])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
