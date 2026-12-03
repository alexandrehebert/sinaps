extends SceneTree
const Profile := preload("res://presentation/charlie2d/head_led_height_profile.gd")
var failures:=PackedStringArray()
var checks:=0
var maximum_slope:=0.0
var maximum_finite_derivative_error:=0.0
func check(ok:bool,why:String) -> void:
	checks+=1
	if not ok and not failures.has(why):failures.append(why)
func _initialize() -> void:
	for length in [0.0,1.0,24.0,48.0,72.0,96.0,120.0,144.0,288.0,480.0]:
		for request in [-1.0,0.0,6.0,10.0,12.0,20.0]:
			var effective:=Profile.effective_lift(length,request)
			check(effective>=0.0 and effective<=12.0,"effective height obeys supported bounds")
			check(effective<=maxf(0.0,length)*0.125+0.000001,"short bodies retain the length-relative lift bound")
			check(Profile.height(0.0,length,request)==0.0,"tail tip is grounded")
			check(absf(Profile.height(length,length,request)-effective)<0.000001,"skull end reaches effective lift")
			check(Profile.derivative(0.0,length,request)==0.0 and Profile.derivative(length,length,request)==0.0,"height meets grounded and skull endpoints with zero slope")
			var previous:=-1.0
			for i in range(201):
				var s:float=length*float(i)/200.0
				var value:=Profile.height(s,length,request)
				var slope:=Profile.derivative(s,length,request)
				maximum_slope=maxf(maximum_slope,slope)
				check(value>=previous-0.000001 and value<=effective+0.000001,"rise is monotonic and never overshoots")
				check(slope>=0 and slope<=0.187501,"projected vertical compression slope remains below18.75percent")
				if length>1 and s>0.001 and s<length-0.001:
					var finite:=(Profile.height(s+0.001,length,request)-Profile.height(s-0.001,length,request))/0.002
					maximum_finite_derivative_error=maxf(maximum_finite_derivative_error,absf(finite-slope))
					check(absf(finite-slope)<0.002,"analytic height slope agrees with local samples")
				previous=value
	for i in range(1000):
		var length:=48.0+float(i)*0.5
		check(absf(Profile.effective_lift(length+0.0001,12)-Profile.effective_lift(length-0.0001,12))<=0.000026,"growth does not jump the skull height")
	var report:={"passed":failures.is_empty(),"checks":checks,"maximum_slope":maximum_slope,"maximum_finite_derivative_error":maximum_finite_derivative_error,"profiles":[{"length":48,"effective_lift":Profile.effective_lift(48,12),"rise":Profile.rise_length(48)},{"length":96,"effective_lift":Profile.effective_lift(96,12),"rise":Profile.rise_length(96)},{"length":144,"effective_lift":Profile.effective_lift(144,12),"rise":Profile.rise_length(144)}],"failures":Array(failures),"limits":"Profile math only; actual projected ribbon mesh and native appearance need separate checks."}
	var path:="res://art/previews/round-47-charlie-higher-posture/profile-math-check-v2.json"
	assert(not FileAccess.file_exists(path))
	var file:=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print("%s height profile math: %dchecks; maximumslope%.6f"%["PASS" if failures.is_empty() else "FAIL",checks,maximum_slope])
	quit(0 if failures.is_empty() else 1)
