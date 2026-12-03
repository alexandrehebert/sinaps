extends SceneTree
const Motion := preload('res://presentation/charlie2d/head_led_organic_motion.gd')
var checks:=0
var failures:=PackedStringArray()
var max_offset:=0.0
var max_width:=0.0
var max_derivative_error:=0.0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok and not failures.has(message): failures.append(message)
func _initialize() -> void:
	for length in [48.0,96.0,144.0,288.0,480.0]:
		for travel in [0.0,6.0,24.0,72.0,144.0,288.0]:
			for curvature in [0.0,1.0/48.0,1.0/24.0,-1.0/24.0]:
				for i in range(201):
					var s:float=length*float(i)/200
					var value:=Motion.sample(s,length,travel,curvature)
					max_offset=maxf(max_offset,absf(value.offset_px))
					max_width=maxf(max_width,absf(value.width_scale-1))
					check(absf(value.offset_px)<=0.750001,'Subpixel lateral bound')
					check(absf(value.width_scale-1)<=0.007001,'Width variation bound')
					check(value==Motion.sample(s,length,travel,curvature),'Same travelled pose is deterministic')
					if s==0.0 or length-s<=24.0:
						check(value.offset_px==0 and value.derivative==0 and value.width_scale==1,'Tip and skull overlap fixed')
					if travel==0.0: check(value.offset_px==0 and value.width_scale==1,'No independent idle clock')
					if s>0.02 and s<length-0.02:
						var a:=Motion.sample(s-0.01,length,travel,curvature)
						var b:=Motion.sample(s+0.01,length,travel,curvature)
						var finite:float=(b.offset_px-a.offset_px)/0.02
						max_derivative_error=maxf(max_derivative_error,absf(finite-value.derivative))
						check(absf(finite-value.derivative)<0.00002,'Analytic local derivative remains correct')
	var report:={'passed':failures.is_empty(),'checks':checks,'max_offset_px':max_offset,'max_width_fraction':max_width,'max_local_derivative_error':max_derivative_error,'failures':Array(failures),'finite_difference_step_px':0.01,'derivative_tolerance':0.00002,'limits':'Finite differences straddle C1 smoothstep knots; 0.00002 tolerance covers that bounded discretization error. Pure deterministic component math. Actual mesh corners and native appearance require parent integration checks.'}
	var file:=FileAccess.open('res://art/previews/round-49-charlie-artwork-cohesion/motion-check-v5.json',FileAccess.WRITE)
	file.store_string(JSON.stringify(report,'\t')+'\n')
	print('PASS' if failures.is_empty() else 'FAIL', ' motion ',report)
	quit(0 if failures.is_empty() else 1)
