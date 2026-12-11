extends SceneTree
const Map := preload("res://debug/sluice/autumn/maple/first_bites.tscn")
const Layer := preload("res://debug/sluice/autumn/maple/forest_layer.gd")
const TreeScene := preload("res://debug/sluice/autumn/maple/components/maple_sun.tscn")
const Leaf := preload("res://debug/sluice/autumn/maple/components/scarlet.tscn")
const FRONDS := ["bracken", "bush", "fan", "fern", "frond", "sapling", "sedge", "tuft"]
var failed := false

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, reason: String) -> void:
	if not ok:
		failed = true
		push_error(reason)

func _run() -> void:
	for scene in [Map, preload("res://debug/sluice/autumn/maple/key_garden/the_key.tscn"),
			preload("res://debug/sluice/autumn/maple/crossing/portal_crossing.tscn"),
			preload("res://debug/sluice/autumn/maple/ridge/vortex_pass.tscn")]:
		var forest := (scene as PackedScene).instantiate() as Layer
		root.add_child(forest)
		_check(forest.get_node("GroundLeaves").get_index() == 0, "Litter must be below vegetation")
		_check(forest.get_node("NearCanopy").z_index > 0, "Branches must cover Charlie")
		if forest.scene_file_path.ends_with("/ridge/vortex_pass.tscn"):
			var canopy = forest.get_node("DistantCanopy")
			var south := forest.get_node("NearCanopy") as Node2D
			canopy._place(Vector2i(1, 10))
			var crown := south.get_child(-1) as Sprite2D
			canopy._place(Vector2i(1, 12))
			var near_crown := south.get_child(-1) as Sprite2D
			var birch := south.get_node("birch74") as Node2D
			_check(south.y_sort_enabled and crown != null and crown.offset.y < 0
				and crown.position.y > canopy.clearing.end.y and crown.position.y < birch.position.y
				and near_crown.position.y > birch.position.y,
				"Southern outer crowns must sort on either side of the intervening birch.")
		for plant in forest._plants:
			if not forest.get_node("Grounded").is_ancestor_of(plant):
				continue
			var overhang := plant.motion == Layer.Foliage.Motion.CROWN and forest.to_local(plant.get_parent().global_position).y > 0
			_check((plant.z_index > 0) == overhang, "Wrong foliage depth at " + str(plant.get_path()))
		forest.free()
	for tree in [preload("res://debug/sluice/autumn/maple/components/pine.tscn"),
			preload("res://debug/sluice/autumn/maple/components/tall_pine.tscn"),
			preload("res://debug/sluice/autumn/maple/components/young_pine.tscn")]:
		var pine := (tree as PackedScene).instantiate()
		var wood := pine.get_node("Wood") as Sprite2D
		var shadow := pine.get_node("Contact") as Sprite2D
		var pixels := wood.texture.get_image()
		var foot := -INF
		for y in range(pixels.get_height() - 1, -1, -1):
			for x in pixels.get_width():
				if pixels.get_pixel(x, y).a > 0.5:
					foot = (wood.transform * (wood.get_rect().position + Vector2(x, y + 1))).y
					break
			if is_finite(foot):
				break
		var contact := wood.transform.affine_inverse() * shadow.position - wood.get_rect().position
		_check(absf(foot) <= 2.0 and pixels.get_pixelv(Vector2i(contact)).a > 0.5,
			"The root tips meet the ground pivot and the trunk covers the contact shadow center.")
		pine.free()
	var tall := preload("res://debug/sluice/autumn/maple/components/tall_pine.tscn").instantiate()
	root.add_child(tall)
	var needles := tall.get_node("Needles") as Layer.Foliage
	var leader := needles.get_node("Leader") as Polygon2D
	var still := leader.polygon
	var fixed_wood: Transform2D = tall.get_node("Wood").transform
	var fixed_needles := needles.transform
	var moved := false
	for t in [0.2,1.1,2.7,5.4]:
		needles.sample_wind(t)
		moved = moved or absf(leader.polygon[0].x-still[0].x) > 0.5
		_check(leader.polygon[2] == still[2] and leader.polygon[3] == still[3]
			and needles.transform == fixed_needles and tall.get_node("Wood").transform == fixed_wood,
			"The pine leader stays attached to stationary lower boughs and wood.")
	needles.sample_wind(-1.0)
	_check(moved and leader.polygon == still,"The pine tip sways and returns to rest.")
	tall.free()
	var map := Map.instantiate()
	root.add_child(map)
	var positions := {"Berries": Vector2(217,155), "Apple": Vector2(403,403), "Pear": Vector2(589,155)}
	for item in positions:
		var altar := map.get_node("Offerings/" + item) as Node2D
		_check(altar.position == positions[item] and altar.has_node("Tread"), item + " altar registration")
		var tread := altar.get_node("Tread") as Sprite2D
		var slab_size := tread.texture.get_size()
		_check(tread.scale == Vector2.ONE and slab_size.y <= 46 and slab_size.x >= 113
			and tread.position.y == 3, item + " low slab and unscaled cap")
	# A single ground plane lets a closer crown cover distant masonry, and
	# lets a plant rooted in front of a tree cover its roots.
	var plane := map.get_node("Grounded") as Node2D
	_check(plane.y_sort_enabled, "Grounded scenery must share depth")
	for group in ["Woodland", "EdgeTrees", "Shrine", "Ruins"]:
		var layer := plane.get_node(group) as Node2D
		_check(layer.y_sort_enabled and layer.z_index == 0, "Isolated depth layer " + group)
		for prop: Node2D in layer.get_children():
			_check(not prop.y_sort_enabled and prop.z_index == 0, "Sort at the foot of " + prop.name)
	for id in ["trunk_fork", "trunk_lean", "trunk_curl", "trunk_elder", "block", "tablet", "boulder", "column"]:
		_check_outline(id)
	var fixed := {}
	var moving := {}
	for sprite: Sprite2D in map.find_children("*", "Sprite2D", true, false):
		var art := sprite.texture.resource_path.get_file().get_basename()
		var crown := art.begins_with("crown_")
		var plant := crown or art in FRONDS
		_check(plant or not (sprite is Layer.Foliage), "Wrong animation owner " + str(sprite.get_path()))
		_check(sprite.material == null and not sprite.region_enabled, "Expected an independent sprite " + art)
		if sprite is Layer.Foliage:
			_check(crown == (sprite.motion == Layer.Foliage.Motion.CROWN), "Wrong pivot " + art)
			moving[sprite] = sprite.global_transform
		else:
			fixed[sprite] = sprite.global_transform
	_check(not moving.is_empty() and not fixed.is_empty(), "Empty forest")
	for t in [0.0, 1.7, 3.6, 8.0]:
		map.apply_wind(t)
		for sprite in fixed:
			_check(sprite.global_transform == fixed[sprite], "Wind moved " + str(sprite.get_path()))
		for sprite in moving.keys():
			if sprite.global_transform != moving[sprite]:
				moving.erase(sprite)
	_check(moving.is_empty(), "Some foliage never moved")
	map.apply_wind(-1.0)
	var gate: Node2D = map.gate
	for side in ["WestPost", "EastPost"]:
		var post := gate.get_node(side) as Sprite2D
		_check(post.position.y + post.get_rect().end.y >= 15.0, "Truncated gate roots on " + side)
	var giant := plane.get_node("Shrine/GiantMaple") as Node2D
	_check(giant.position == gate.position and giant.get_index() < gate.get_index(),
		"The giant maple must share the gate sill and draw behind it")
	for part in ["Collar", "WestRoots", "EastRoots"]:
		var bark := giant.get_node(part) as Sprite2D
		var pixels := bark.texture.get_image()
		var overlap := Rect2i(Vector2i(bark.position), pixels.get_size()).intersection(Rect2i(-62,-132,124,132))
		if overlap.has_area():
			overlap.position -= Vector2i(bark.position)
			_check(not pixels.get_region(overlap).get_used_rect().has_area(), "Tree bark enters the passage " + part)
	var sill := plane.get_node("Shrine/SillRoots") as Node2D
	_check(sill.position == gate.position and sill.get_index() > gate.get_index(),
		"Fine roots must overlap the gate housing")
	for detail: Sprite2D in sill.get_children():
		var extent := detail.get_rect()
		extent.position += detail.position
		_check(not extent.intersects(Rect2(-40,-132,80,170)), "Sill decoration covers the center path")
		if detail.name.begins_with("Root"):
			_check(extent.end.y >= 16 and extent.end.y <= 24, "Keep the root tips on the first row")
	var arch: Transform2D = gate.get_node("Arch").global_transform
	_check(gate.position == Vector2(403, 0), "Gate registration")
	for side in ["Left", "Right"]:
		var panel := gate.get_node("Opening/" + side) as Sprite2D
		var ring := panel.get_node("Ring") as Sprite2D
		var start := ring.global_position
		gate.set_opening(0.5)
		_check(ring.global_position == start + Vector2(-31 if side == "Left" else 31, 0), "Ring travel")
		_check(gate.get_node("Arch").global_transform == arch, "Arch moved")
		gate.set_opening(0.0)
	var other := Layer.new()
	var tree := TreeScene.instantiate()
	var leaf := Leaf.instantiate()
	other.add_child(tree)
	other.add_child(leaf)
	root.add_child(other)
	tree.position = Vector2(400, 300)
	other.apply_wind(1.7)
	_check(leaf.get_node("Leaf").global_position == Vector2.ZERO and other._plants.size() == 2,
		"Instanced tree and loose leaf must work independently on an empty layer")
	if not failed:
		print("PASS: Maple components preserve independent motion, anchors and gate travel.")
	quit(int(failed))

# Check the imported silhouette against the warm bark and stone palette.
func _check_outline(id: String) -> void:
	var texture := load("res://debug/sluice/autumn/maple/sprites/" + id + ".png") as Texture2D
	var image := texture.get_image()
	var bounds := Rect2i(Vector2i.ZERO, image.get_size())
	for y in bounds.size.y:
		for x in bounds.size.x:
			var at := Vector2i(x, y)
			var color := image.get_pixelv(at)
			if color.a == 0 or color.b8 <= 70 or color.r8 - color.b8 >= 85:
				continue
			for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var next: Vector2i = at + step
				if not bounds.has_point(next) or image.get_pixelv(next).a == 0:
					_check(false, "Pale matte on " + id + " at " + str(at))
					return
