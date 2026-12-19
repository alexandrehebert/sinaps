extends ColorRect
## Keep the framed terrain for Classic follow mode
## and custom layouts without a matching extended wall texture.
var shader := ShaderMaterial.new()
var _world
var _biome := ""
var _origin := Vector2.INF
var _unit := 0.0
var _area := Rect2()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	shader.shader = preload("res://presentation/horizon.gdshader")
	material = shader
	hide()


func sync(board, view: Vector2, area: Rect2, enabled: bool) -> void:
	var world = board.world
	var cells := Vector2(world.width, world.height)
	var unit: float = board.scale.x
	if enabled and (world.classic or board.wall_texture):
		size = view
		if area != _area:
			_area = area
			shader.set_shader_parameter("play_y",Vector2(area.position.y,area.end.y))
		if _world != world or _biome != board.biome_id:
			_world = world
			_biome = board.biome_id
			var walls: Texture2D
			if board.wall_texture:
				var path: String = board.wall_texture.resource_path.replace("/terrain/", "/horizon/")
				walls = load(path)
			shader.set_shader_parameter("walls",walls)
			shader.set_shader_parameter("has_walls",walls != null)
			shader.set_shader_parameter("cells",cells)
			shader.set_shader_parameter("ground",board.biome.floor)
			shader.set_shader_parameter("ink",board.biome.background)
			shader.set_shader_parameter("grid",board.biome.grid)
			shader.set_shader_parameter("rim",board.biome.rim)
		if _origin != board.global_position or _unit != unit:
			_origin = board.global_position
			_unit = unit
			shader.set_shader_parameter("origin",_origin)
			shader.set_shader_parameter("unit",unit)
		show()
	else:
		hide()
	if board.extended != visible:
		board.extended = visible
		board.terrain.queue_redraw()
