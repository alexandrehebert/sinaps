extends SceneTree

const DEST := "res://art/previews/round-37-belly-jaw/"
const TILE := Vector2i(128, 128)

func _initialize() -> void:
	var report: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DEST + "focused-checks-v18.json"))
	var source := Image.load_from_file(DEST + "focused-turns-v18.png")
	var states: Array = report["states"]
	var wanted := [{"length": 1, "route": 0, "angle": 345.0}, {"length": 2, "route": 0, "angle": 345.0}, {"length": 3, "route": 0, "angle": 345.0}, {"length": 6, "route": 0, "angle": 345.0}]
	var rows := ceili(float(states.size()) / 8.0)
	var image := Image.create_empty(TILE.x * wanted.size(), TILE.y * 2, false, Image.FORMAT_RGBA8)
	for column in wanted.size():
		var index := -1
		var best := INF
		for step in states.size():
			var state: Dictionary = states[step]
			if state["length"] == wanted[column]["length"] and state["route"] == wanted[column]["route"]:
				var error := absf(rad_to_deg(fposmod(float(state["angle"]), TAU)) - float(wanted[column]["angle"]))
				if error < best:
					best = error
					index = step
		var rect := Rect2i(Vector2i(index % 8, index / 8) * TILE, TILE)
		image.blit_rect(source, rect, Vector2i(column, 0) * TILE)
		rect.position.y += rows * TILE.y
		image.blit_rect(source, rect, Vector2i(column, 1) * TILE)
		print("column %d: length %d route %d t%.3f angle%.2f; %s" % [column, states[index]["length"], states[index]["route"], states[index]["seconds"], rad_to_deg(fposmod(float(states[index]["angle"]), TAU)), states[index]["surface"]["cream_connection"]])
	image.resize(image.get_width() * 4, image.get_height() * 4, Image.INTERPOLATE_NEAREST)
	image.save_png(DEST + "focused-diagnostic-v18.png")
	quit()
