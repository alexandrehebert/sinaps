extends Node2D
## Reusable root for an authored group of trees, ruins and understory.
## Only sprites explicitly carrying the foliage script receive a weather sample.
const Foliage := preload("res://debug/sluice/autumn/maple/foliage.gd")
var _plants: Array[Foliage] = []

func _ready() -> void:
	# Loose litter belongs on the soil, below every rooted object and water.
	var litter := get_node_or_null("GroundLeaves")
	if litter:
		move_child(litter, 0)
	var foreground := get_node_or_null("NearCanopy") as Node2D
	if foreground:
		foreground.z_index = 1
	refresh_foliage()

func refresh_foliage() -> void:
	_plants.clear()
	var grounded := get_node_or_null("Grounded")
	for sprite in find_children("*", "Sprite2D", true, false):
		if sprite is Foliage:
			_plants.append(sprite)
			# Lift only overhanging crowns. Keep trunks, shadows and fronds
			# sorted by their feet, and keep trees behind the exit in the back.
			if grounded and grounded.is_ancestor_of(sprite) and sprite.motion == Foliage.Motion.CROWN:
				var foot := to_local(sprite.get_parent().global_position)
				sprite.z_index = 1 if foot.y > 0 else 0

func apply_wind(seconds: float) -> void:
	for plant in _plants:
		plant.sample_wind(seconds)
