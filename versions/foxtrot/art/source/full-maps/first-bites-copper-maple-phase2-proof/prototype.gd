extends Node
## Installed only in the isolated First Bites project by stage.py.
const Session := preload("res://game/sluice/play/sluice_session.gd")
const WAYPOINTS := [Vector2i(3,8),Vector2i(3,2),Vector2i(6,2),Vector2i(6,6),
    Vector2i(9,6),Vector2i(9,2),Vector2i(12,2),Vector2i(12,0),Vector2i(6,0),Vector2i(6,-1)]
var game
var woodland: Node2D
var furniture: Node2D
var shade: Node2D
var rear: Node2D
var near: Node2D
var soil: Sprite2D
var leaves: Array[Sprite2D] = []
var blades: Array[Sprite2D] = []
var panels: Array[Sprite2D] = []
var rock: Sprite2D
var rock_shadow: Polygon2D
var clock_time := 0.0
var inspect := false
var last_id := 0
var waypoint := 0
var direction := Vector2i.ZERO
var textures := {}

func _ready() -> void:
    process_priority = 100

func sprite(parent: Node, key: String, pos: Vector2, pivot: Vector2, factor := 1.0) -> Sprite2D:
    if not textures.has(key):
        textures[key] = load("res://proof/"+key+".png")
    var s := Sprite2D.new()
    s.texture = textures[key]
    s.name = key
    s.centered = false
    s.offset = -pivot
    s.position = pos
    s.scale = Vector2.ONE * factor
    s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    parent.add_child(s, true)
    return s

func contact(at: Vector2, radii: Vector2) -> Polygon2D:
    var s := Polygon2D.new()
    var points := PackedVector2Array()
    for i in 16:
        var phase := TAU*i/16.0
        points.append((Vector2(cos(phase),sin(phase))*radii/2.0).round()*2.0)
    s.polygon = points
    s.position = at
    s.color = Color(0.10,0.045,0.05,0.36)
    shade.add_child(s)
    return s

func tree(foot: Vector2, size: float, amber: bool, foreground: bool) -> void:
    contact(foot+Vector2(3,-3),Vector2(65,12)*size)
    var rooted := Node2D.new()
    rooted.position = foot
    rear.add_child(rooted)
    sprite(rooted,"trunk",Vector2.ZERO,Vector2(83,106),size)
    var socket := Vector2(0,-84)*size
    leaves.append(sprite(near if foreground else rooted,"crown-amber" if amber else "crown",
        foot+socket if foreground else socket,Vector2(171,162),size))

func fern(foot: Vector2, size: float) -> void:
    contact(foot,Vector2(17,3)*size)
    blades.append(sprite(rear,"fern",foot,Vector2(28,40),size))

func install() -> void:
    game.get_window().content_scale_size = Vector2i(1460,888)
    game._layout_view()
    game._map_ambience.hide()
    game._floor.hide()
    var board: Control = game._board
    woodland=Node2D.new()
    furniture=Node2D.new()
    shade=Node2D.new()
    rear=Node2D.new()
    near=Node2D.new()
    var painting := Node2D.new()
    painting.name = "FirstBitesLayerStudy"
    board.add_child(painting)
    board.move_child(painting,0)
    soil = sprite(painting,"soil",Vector2(-327,-165),Vector2.ZERO)
    painting.add_child(shade)
    painting.add_child(woodland)
    woodland.add_child(rear)
    woodland.add_child(near)
    rear.y_sort_enabled = true
    near.z_index = 1
    painting.add_child(furniture)
    for spec in [[-180,118,1.40,false,false],[-184,365,1.40,true,false],[-174,595,1.35,false,false],
            [988,135,1.46,true,false],[991,410,1.36,false,false],[991,610,1.40,true,false],
            [42,0,1.30,false,false],[162,-25,1.12,true,false],[658,-27,1.18,false,false],[798,-2,1.30,false,false],
            [-65,806,1.18,false,true],[233,866,1.26,true,true],[574,856,1.26,false,true],[835,806,1.24,true,true]]:
        tree(Vector2(spec[0],spec[1]),spec[2],spec[3],spec[4])
    for pos in [Vector2(-97,245),Vector2(902,236),Vector2(58,8),Vector2(725,12),Vector2(948,598)]:
        contact(pos,Vector2(27,5))
        sprite(rear,"rock",pos,Vector2(62,88),0.58)
        fern(pos+Vector2(33,3),0.68)
    for pos in [Vector2(-25,559),Vector2(850,527),Vector2(102,0),Vector2(676,2)]:
        fern(pos,0.95)
    rock = sprite(rear,"rock",Vector2(-113,437),Vector2.ZERO)
    rock_shadow = contact(rock.position+Vector2(61,84),Vector2(50,9))
    for cell: Vector2i in game.session.forage_altars:
        var center := Session.cell_center(cell)
        contact(center+Vector2(0,19),Vector2(58,11))
        sprite(furniture,"altar",center+Vector2(0,22),Vector2(61,58))
        fern(center+Vector2(-62,20),0.34)
    gate()
    var berry: Sprite2D = game._placed_food[Session.Forage.Item.BERRIES]
    berry.reparent(board)
    board.move_child(berry,game.snake.get_index())
    if OS.has_feature("web"):
        inspect = str(JavaScriptBridge.eval("window.location.search", true)).contains("inspect")
        print("Review inspection: ", inspect)
    if inspect:
        game.set_physics_process(false)
    geometry()
    print("FIRST_BITES_PROOF_READY")
    if OS.has_feature("web"): JavaScriptBridge.eval("window.proofReady=true")

func gate() -> void:
    var foot := Vector2(Session.cell_center(game.session.door_cell).x,0)
    contact(foot+Vector2(0,4),Vector2(164,12))
    var clip := Control.new()
    clip.position = foot+Vector2(-73,-170)
    clip.size = Vector2(146,171)
    clip.clip_contents = true
    clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
    furniture.add_child(clip)
    # Fill just the arched passage: the space above the arch remains transparent.
    var passage := Polygon2D.new()
    passage.color = Color("#26181a")
    passage.polygon = PackedVector2Array([Vector2(0,171),Vector2(0,77),Vector2(8,47),
        Vector2(24,24),Vector2(48,11),Vector2(73,6),Vector2(98,11),
        Vector2(122,24),Vector2(138,47),Vector2(146,77),Vector2(146,171)])
    clip.add_child(passage)
    for i in 2:
        panels.append(sprite(clip,"door-left" if i==0 else "door-right",Vector2(73*i,1),Vector2.ZERO,1.145))
    sprite(furniture,"gate-frame",foot+Vector2(0,9),Vector2(190,220))
    game._playable_boundary.setup(game.session,Rect2(foot-Vector2(64,0),Vector2(128,1)).grow(5))

func geometry() -> void:
    var travel: float = roundf(74*game.session.door_opening_progress())
    panels[0].position.x = -travel
    panels[1].position.x = 73+travel
    for i in leaves.size():
        leaves[i].rotation = 0.011*sin(clock_time*1.7+i*0.9)
    for i in blades.size():
        blades[i].rotation = 0.052*sin(clock_time*2.4+i*0.7)

func _process(delta: float) -> void:
    if not is_instance_valid(game):
        var level = get_tree().current_scene
        if level and level.scene_file_path.ends_with("/sluice_first_bites.tscn") and level.is_node_ready():
            game=level
            install()
        return
    if not inspect:
        clock_time+=delta
        geometry()
        return
    var cmd = JavaScriptBridge.eval("JSON.stringify(window.proofCmd || null)")
    var req = JSON.parse_string(cmd)
    if not req is Dictionary or int(req.id)==last_id: return
    last_id=int(req.id)
    match str(req.action):
        "tick":
            for i in int(req.get("n",1)):
                tick()
        "wind":
            clock_time=float(req.n)
        "layers":
            show_layers(req.on)
        "crown": leaves[1].visible=req.on
        "depth": depth_fixture()
        "cover":
            game._depth_scenery = rock if req.on else null
            game._refresh_exit_masks()
        "actor": game.snake.visible=req.on
        "stone": rock.visible=req.on
    geometry()
    var session = game.session
    var data := {"id":last_id,"cell":[session.cells[0].x,session.cells[0].y],"score":session.score,
        "opening":session.door_opening_progress(),"phase":Session.Phase.keys()[session.phase],
        "berries":game._placed_food[1].visible,"left":panels[0].position.x,"right":panels[1].position.x,
        "board":[game._board.position.x,game._board.position.y],"length":session.cells.size()}
    JavaScriptBridge.eval("window.proofState="+JSON.stringify(data))

func tick() -> void:
    if waypoint<WAYPOINTS.size():
        var cell: Vector2i = game.session.cells[0]
        if cell==WAYPOINTS[waypoint]: waypoint+=1
        if waypoint<WAYPOINTS.size():
            var target: Vector2i = WAYPOINTS[waypoint]-cell
            var next := Vector2i(signi(target.x),signi(target.y))
            if next!=direction:
                game._steer(next)
                direction=next
    game.step(1.0/60.0)
    clock_time+=1.0/60.0

func depth_fixture() -> void:
    game._restart()
    game.session.placed_forage.clear()
    game.session._pending_growth=24
    for spec in [[Vector2i.UP,5],[Vector2i.RIGHT,8],[Vector2i.DOWN,1],[Vector2i.LEFT,7]]:
        game._steer(spec[0])
        game.step(float(spec[1])/Session.STEPS_PER_SECOND)
    rock.position=Vector2(375,205)
    rock_shadow.position=rock.position+Vector2(61,84)
    rock.set_meta(&"ground_y",276.0)
    game._depth_scenery=rock
    game._refresh_exit_masks()
    game.snake._shadow.hide()

func show_layers(vis: bool) -> void:
    if not inspect: game.set_physics_process(vis)
    woodland.visible=vis
    furniture.visible=vis
    shade.visible=vis
    game.snake.visible=vis
    game.snake._shadow.visible=vis
    game._playable_boundary.visible=vis
    game._forage.get_parent().visible=vis
    if vis:
        game._refresh_placed_food()
    else:
        for item in game._placed_food:
            game._placed_food[item].hide()
            game._placed_food_shadows[item].hide()

func _unhandled_key_input(event: InputEvent) -> void:
    if not is_instance_valid(game) or not event is InputEventKey or not event.pressed or event.echo: return
    if event.keycode==KEY_G:
        show_layers(not woodland.visible)
    elif event.keycode==KEY_C:
        leaves[1].visible=not leaves[1].visible
