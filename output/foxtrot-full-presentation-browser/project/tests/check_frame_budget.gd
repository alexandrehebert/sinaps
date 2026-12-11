extends SceneTree

const Budget := preload("res://game/sluice/play/sluice_frame_budget.gd")


func _initialize() -> void:
	var steady := _sample_run(16683, true)
	var hitch := _sample_run(16667, true, 33334)
	var slow := _sample_run(20000, true)
	var mostly_idle := _sample_run(16667, false)
	var failed: bool = steady.get("status") != "PASS" or steady.get("over_18_ms") != 0 \
		or hitch.get("status") != "FAIL" or hitch.get("over_18_ms") != 1 \
		or slow.get("status") != "FAIL" or mostly_idle.get("status") != "INCOMPLETE"
	if failed:
		printerr("Frame-budget classification failed: ", [steady, hitch, slow, mostly_idle])
	else:
		print("PASS: 59.94 Hz cadence, single missed deadline, sustained slowdown, and insufficient play time.")
	quit(int(failed))


func _sample_run(interval: int, moving: bool, hitch := 0) -> Dictionary:
	var budget := Budget.new()
	var now := 1
	budget.sample(now, true)
	for index in range(ceili(float(Budget.SAMPLE_USEC) / interval)):
		now += hitch if index == 50 and hitch != 0 else interval
		var result := budget.sample(now, moving)
		if not result.is_empty():
			return result
	return {}
