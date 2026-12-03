extends SceneTree
const Organic := preload("res://presentation/charlie2d/head_led_organic_motion.gd")
const OUT := "res://art/previews/round-46-charlie-organic-turn/"
var failures := PackedStringArray()
var checks := 0
var max_offset := 0.0
var max_derivative := 0.0
var max_width_delta := 0.0
var max_finite_difference_error := 0.0
func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok and not failures.has(label): failures.append(label)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	for length: float in [24.0,48.0,96.0,144.0,288.0,480.0]:
		for distance: float in [0.0,0.01,12.0,24.0,48.0,97.0,213.0,960.0]:
			for curvature: float in [0.0,0.01,1.0/24.0,-1.0/24.0,0.1]:
				for index in range(193):
					var along := length*float(index)/192.0
					var state := Organic.sample(along,length,distance,curvature)
					max_offset=maxf(max_offset,absf(state.offset_px))
					max_derivative=maxf(max_derivative,absf(state.derivative))
					max_width_delta=maxf(max_width_delta,absf(state.width_scale-1.0))
					check(absf(state.offset_px)<=0.42+0.000001,"amplitude remains below subpixel cap")
					check(absf(state.width_scale-1.0)<=0.004001,"width variation below0.4percent")
					check(state==Organic.sample(along,length,distance,curvature),"same distance always produces same sample")
					if distance==0.0: check(state.offset_px==0.0 and state.width_scale==1.0,"no free-clock movement at start")
					if along==0.0 or along>=length-24.0:
						check(state.offset_px==0.0 and state.derivative==0.0 and state.width_scale==1.0,"tailtip and underhead corridor stay anchored")
					if along>0.1 and along<length-0.1:
						var h:=0.001
						var left:=Organic.sample(along-h,length,distance,curvature)
						var right:=Organic.sample(along+h,length,distance,curvature)
						var measured: float=(right.offset_px-left.offset_px)/(2.0*h)
						var error:=absf(measured-state.derivative)
						max_finite_difference_error=maxf(max_finite_difference_error,error)
						check(error<0.00004,"analytic derivative matches finite difference")
	check(Organic.sample(0,0,0)=={"offset_px":0.0,"derivative":0.0,"width_scale":1.0},"zero length stable")
	var report:={"passed":failures.is_empty(),"checks":checks,"failures":Array(failures),"max_offset_px":max_offset,"max_derivative":max_derivative,"max_width_scale_delta":max_width_delta,"max_derivative_finite_difference_error":max_finite_difference_error,"limits":"Local math only; actual projected tube normals must include varying curvature and native geometry/visual integration requires separate checks. No ground path or time state modified."}
	var output:=OUT+"organic-math-check-v1.json"
	assert(not FileAccess.file_exists(output))
	var file:=FileAccess.open(output,FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print("%s organic math: %d checks; offset%.6fpx derivative%.6f widthdelta%.6f finiteerror%.8f"%["PASS" if failures.is_empty() else "FAIL",checks,max_offset,max_derivative,max_width_delta,max_finite_difference_error])
	quit(0 if failures.is_empty() else 1)
