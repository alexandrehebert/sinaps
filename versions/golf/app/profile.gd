extends RefCounted

const PATH = "user://golf.cfg"
var values := {"sound":true, "motion":true, "haptics":false, "complete":[], "last":0,
	"classic":false, "best_length":0, "language":""}

func _init() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		for key in values:
			var saved = cfg.get_value("player", key, values[key])
			if typeof(saved) == typeof(values[key]):
				values[key] = saved

func save() -> void:
	var cfg := ConfigFile.new()
	for key in values:
		cfg.set_value("player", key, values[key])
	if cfg.save(PATH) != OK:
		push_warning("Local progress unavailable. Play can continue.")
