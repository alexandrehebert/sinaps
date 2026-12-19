extends RefCounted
## Wall clock between player frames. Enabled only for developer playback.
var previous := 0
var samples := PackedFloat64Array()

func reset() -> void:
	previous = 0
	samples.clear()

func frame() -> void:
	var now := Time.get_ticks_usec()
	if previous:
		samples.append((now-previous)/1000.0)
	previous = now

func report(world, size: Vector2) -> void:
	if samples.is_empty():
		return
	var duration := 0.0
	for value in samples:
		duration += value
	samples.sort()
	print("GOLF %s %s %s ticks=%d frames=%d duration=%.2fs fps=%.1f p95=%.2fms" % [
		world.level.title,world.status,size,world.tick,samples.size(),duration/1000,
		samples.size()*1000/duration,samples[floori(.95*samples.size())]])
