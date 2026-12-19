extends "res://proof/prototype.gd"

var planted: Array[Node2D] = []
var outer_stands: Array[Node2D] = []
var crown_bases: Array[Vector2] = []
var tree_shapes := ["spreading","spire","forked","forked-low","spire-low","spreading-low","forked-low","spreading-low","spire-low"]
var last_view := Vector2.ZERO
var bench := false
var intervals: Array[int] = []
var last_draw := 0
var loop_count := 0
var clock_start := 0
var moving_draws := 0
var started := false
var route := [Vector2i(3,8),Vector2i(3,6),Vector2i(0,6),Vector2i(0,7),Vector2i(3,7),
    Vector2i(3,2),Vector2i(6,2),Vector2i(6,6),Vector2i(9,6),Vector2i(9,2),
    Vector2i(12,2),Vector2i(12,0),Vector2i(6,0),Vector2i(6,-1)]
var layout_data := {}
var painting: Node2D
var soil_tiles: Array[Sprite2D] = []

func install() -> void:
    var win := get_window()
    # Native campaign and art-review apertures get a literal 1x framebuffer.
    sync_aperture()
    win.size_changed.connect(sync_aperture,CONNECT_DEFERRED)
    game._layout_view()
    game._map_ambience.hide()
    game._floor.hide()
    var board: Control = game._board
    painting=Node2D.new()
    board.add_child(painting)
    board.move_child(painting,0)
    for y in range(-1,2):
        for x in range(-1,2):
            var tile := sprite(painting,"soil",Vector2(-327+x*1460,-165+y*888),Vector2.ZERO)
            tile.flip_h=x!=0
            tile.flip_v=y!=0
            soil_tiles.append(tile)
    shade=Node2D.new()
    woodland=Node2D.new()
    rear=Node2D.new()
    furniture=Node2D.new()
    painting.add_child(shade)
    painting.add_child(woodland)
    sprite(woodland,"verge",Vector2(-327,-715),Vector2.ZERO)
    woodland.add_child(rear)
    rear.y_sort_enabled=true
    painting.add_child(furniture)
    for index in tree_shapes.size():
        var tree_root := Node2D.new()
        rear.add_child(tree_root)
        planted.append(tree_root)
        var trunk := sprite(tree_root,"root-low" if index>=3 else "root",Vector2.ZERO,Vector2.ZERO)
        trunk.offset=-Vector2(floor(trunk.texture.get_width()/2.0),trunk.texture.get_height()-2)
        var socket := Vector2(0, -33 if index>=3 else -47)
        var crown := sprite(tree_root,tree_shapes[index],socket,Vector2.ZERO)
        var tex_size := crown.texture.get_size()
        crown.offset=-Vector2(round(tex_size.x*([0.48,0.51,0.52][index%3])),round(tex_size.y*0.79))
        leaves.append(crown)
        crown_bases.append(socket)
        var shadow:=contact(Vector2.ZERO,Vector2(32 if index>=3 else 42,6))
        shadow.reparent(tree_root)
        tree_root.move_child(shadow,0)
    for spec in [[-37,199],[834,198],[858,485],[248,-8],[561,-5]]:
        var p:=Vector2(spec[0],spec[1])
        sprite(rear,"stone-low",p,Vector2(36,50))
        contact(p,Vector2(27,5))
        sprite(rear,"fern-low",p+Vector2(-26,3),Vector2(21,30))
    rock=sprite(rear,"rock",Vector2(-65,387),Vector2.ZERO)
    rock_shadow=contact(rock.position+Vector2(61,84),Vector2(48,8))
    rock.set_meta(&"ground_y",451.0)
    game._depth_scenery=rock
    game._refresh_exit_masks()
    for cell: Vector2i in game.session.forage_altars:
        var center:=Session.cell_center(cell)
        var altar:=sprite(furniture,"altar-r2",center+Vector2(0,36),Vector2.ZERO)
        altar.offset=-Vector2(59,altar.texture.get_height()-2)
        contact(center+Vector2(0,33),Vector2(52,7))
        sprite(furniture,"fern-low",center+Vector2(-54,31),Vector2(21,30))
    gate()
    var berry: Sprite2D=game._placed_food[Session.Forage.Item.BERRIES]
    berry.reparent(board)
    board.move_child(berry,game.snake.get_index())
    layout_forest()
    var query := str(JavaScriptBridge.eval("window.location.search",true)) if OS.has_feature("web") else ""
    inspect=query.contains("inspect")
    bench=query.contains("bench")
    if inspect: game.set_physics_process(false)
    clock_start=Time.get_ticks_msec()
    if bench:
        RenderingServer.frame_post_draw.connect(sample_draw)
        if query.contains("no-glass"): game._hint_glass.hide()
        if query.contains("no-scenery"): painting.hide()
    game._playable_boundary.setup(game.session,Rect2(359,-4,88,9))
    geometry()
    if OS.has_feature("web"): JavaScriptBridge.eval("window.proofReady=true")

func sync_aperture() -> void:
    var win := get_window()
    var base := win.size if win.size.x>=1106 and win.size.y>=876 else Vector2i(1106,876)
    if win.content_scale_size!=base: win.content_scale_size=base

func layout_forest() -> void:
    var view: Vector2=game.get_viewport_rect().size
    var origin: Vector2=game._board.position
    last_view=view
    var edges := [Vector2(maxf(112,origin.x*0.49),origin.y+126),
        Vector2(maxf(100,origin.x*0.4),origin.y+376),
        Vector2(view.x-maxf(102,origin.x*0.47),origin.y+540),
        Vector2(origin.x+128,origin.y-4),Vector2(origin.x+686,origin.y-2),
        Vector2(maxf(70,origin.x*0.65),origin.y+612),
        Vector2(view.x-maxf(80,origin.x*0.46),origin.y+126),
        Vector2(view.x*0.34,origin.y+666),Vector2(view.x*0.69,origin.y+667)]
    for i in planted.size():
        planted[i].position=edges[i].round()-origin
    # In portrait, continue the wooded banks above and below the fixed clearing.
    for stand in outer_stands: stand.visible=view.y>1300
    if view.y>1300 and outer_stands.is_empty():
        for p in [Vector2(176,-350),Vector2(528,-399),Vector2(80,938),Vector2(745,1020)]:
            var stand := Node2D.new()
            rear.add_child(stand)
            outer_stands.append(stand)
            stand.position=p
            sprite(stand,"root-low",Vector2.ZERO,Vector2(38,47))
            sprite(stand,"forked-low",Vector2(0,-35),Vector2(71,57))
            contact(p,Vector2(29,4))
            sprite(stand,"stone-low",Vector2(45,6),Vector2(36,50))
            sprite(stand,"fern-low",Vector2(68,9),Vector2(21,30))

func gate() -> void:
    var foot:=Vector2(Session.cell_center(game.session.door_cell).x,4)
    contact(foot,Vector2(88,7))
    var clip:=Control.new()
    clip.position=foot+Vector2(-35,-82)
    clip.size=Vector2(70,82)
    clip.clip_contents=true
    clip.mouse_filter=Control.MOUSE_FILTER_IGNORE
    furniture.add_child(clip)
    var passage:=Polygon2D.new()
    passage.color=Color("#30191b")
    passage.polygon=PackedVector2Array([Vector2(0,82),Vector2(0,39),Vector2(7,15),Vector2(19,5),Vector2(35,1),Vector2(52,6),Vector2(65,22),Vector2(70,41),Vector2(70,82)])
    clip.add_child(passage)
    for i in 2:
        panels.append(sprite(clip,"panel-left" if i==0 else "panel-right",Vector2(i*35,0),Vector2(2,2)))
    sprite(furniture,"arch",foot,Vector2(95,110))

func geometry() -> void:
    var travel:=roundf(36*game.session.door_opening_progress())
    panels[0].position.x=-travel
    panels[1].position.x=35+travel
    for i in leaves.size():
        leaves[i].position=crown_bases[i]+Vector2(round(sin(clock_time*1.45+i)*1.25),0) if clock_time>0 else crown_bases[i]

func steer_route() -> void:
    if waypoint>=route.size(): return
    var cell: Vector2i=game.session.cells[0]
    if cell==route[waypoint]: waypoint+=1
    if waypoint>=route.size(): return
    var delta_cell: Vector2i=route[waypoint]-cell
    var desired:=Vector2i(signi(delta_cell.x),signi(delta_cell.y))
    if desired!=direction:
        game._steer(desired)
        direction=desired

func tick() -> void:
    steer_route()
    game.step(1.0/60.0)
    clock_time+=1.0/60.0

func _physics_process(_delta: float) -> void:
    if not bench or not is_instance_valid(game): return
    if game.session.phase in [Session.Phase.WON,Session.Phase.LOST]:
        game._restart()
        loop_count+=1
        waypoint=0
        direction=Vector2i.ZERO
    steer_route()

func sample_draw() -> void:
    var now:=Time.get_ticks_usec()
    if game.session.phase==Session.Phase.RUNNING: moving_draws+=1
    if last_draw: intervals.append(now-last_draw)
    last_draw=now
    if bench and OS.has_feature("web"):
        var cell: Vector2i=game.session.cells[0]
        JavaScriptBridge.eval("window.transit="+JSON.stringify([cell.x,cell.y,loop_count,game.snake._shadow.is_visible_in_tree(),waypoint,Time.get_ticks_msec()-clock_start]))
    if intervals.size()%10==0:
        JavaScriptBridge.eval("window.drawSample="+JSON.stringify({"us":intervals,"moving_frames":moving_draws}))

func _process(delta:float) -> void:
    super._process(delta)
    if not is_instance_valid(game) or leaves.is_empty(): return
    if last_view!=game.get_viewport_rect().size: layout_forest()
    if inspect:
        var req=JSON.parse_string(str(JavaScriptBridge.eval("JSON.stringify(window.reviewQuery||null)")))
        if req is Dictionary and int(req.id)!=int(layout_data.get("id",-1)):
            if req.get("hide_boundary",false): game._playable_boundary.hide()
            else: game._playable_boundary.show()
            var anchors: Array=[]
            for cell: Vector2i in game.session.placed_forage:
                var item: int=game.session.placed_forage[cell]
                var origin: Vector2=game._placed_food[item].global_position
                anchors.append([item,cell.x,cell.y,origin.x,origin.y])
            var dashes: Array=[]
            for dash in game._playable_boundary._dashes:
                var points: Array=[]
                for pt in dash: points.append([pt.x,pt.y])
                dashes.append(points)
            var shapes: Array=[]
            for item in painting.find_children("*","Sprite2D",true,false):
                var spr:=item as Sprite2D
                var bounds: Rect2=spr.global_transform*spr.get_rect()
                shapes.append([spr.name,bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y])
            var hud: Array=[]
            for ctrl in [game._levels,game._minimap,game._status,game._joystick_caption]:
                var box: Rect2=ctrl.get_global_rect()
                hud.append([ctrl.name,box.position.x,box.position.y,box.size.x,box.size.y])
            var dims: Vector2=game.get_viewport_rect().size
            var offset: Vector2=game._board.position
            layout_data={"id":req.id,"anchors":anchors,"dashes":dashes,"shapes":shapes,"hud":hud,"view":[dims.x,dims.y],
                "board":[offset.x,offset.y],"shadow":game.snake._shadow.is_visible_in_tree()}
            JavaScriptBridge.eval("window.reviewLayout="+JSON.stringify(layout_data))
