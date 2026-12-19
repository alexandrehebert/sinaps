extends Node

const Session := preload("res://game/sluice/play/sluice_session.gd")
const ORIGIN := Vector2(327,165)
var game
var panels: Array[Sprite2D] = []
var closed_positions: Array[Vector2] = []
var scenery: Node2D
var data: Dictionary
var inspect := false
var request_id := -1
var planting: Node2D
var waypoint:=0
var steering:=Vector2i.ZERO
const ROUTE: Array[Vector2i]=[Vector2i(3,8),Vector2i(3,2),Vector2i(6,2),Vector2i(6,6),Vector2i(9,6),
    Vector2i(9,2),Vector2i(12,2),Vector2i(12,0),Vector2i(6,0),Vector2i(6,-1)]


func place(parent: Node2D, key: String) -> Sprite2D:
    var node:=Sprite2D.new()
    node.texture=load("res://proof/"+key+".png")
    node.centered=false
    node.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    node.position=Vector2(data[key][0],data[key][1])-ORIGIN
    node.name=key
    parent.add_child(node)
    return node

func aperture() -> void:
    var win:=get_window()
    var target:=win.size if win.size.x>=1106 and win.size.y>=876 else Vector2i(1106,876)
    if win.content_scale_size!=target: win.content_scale_size=target

func install() -> void:
    aperture()
    get_window().size_changed.connect(aperture,CONNECT_DEFERRED)
    game._layout_view()
    game._map_ambience.hide()
    game._floor.hide()
    data=JSON.parse_string(FileAccess.get_file_as_string("res://proof/placements.json"))
    planting=Node2D.new()
    var board:Control=game._board
    board.add_child(planting)
    board.move_child(planting,0)
    for key in ["portrait-north","portrait-south","ground"]:
        place(planting,key)
    scenery=Node2D.new()
    planting.add_child(scenery)
    place(scenery,"passage")
    for key in ["left-door","right-door"]:
        var panel:=place(scenery,key)
        panels.append(panel)
        closed_positions.append(panel.position)
    for key in ["maple-gate","west-bank","east-bank","near-bank","berry-altar","pear-altar","apple-altar"]:
        place(scenery,key)
    var berries: Sprite2D=game._placed_food[Session.Forage.Item.BERRIES]
    berries.reparent(board)
    board.move_child(berries,game.snake.get_index())
    game._playable_boundary.setup(game.session,Rect2(339,-4,130,9))
    if OS.has_feature("web"):
        inspect=str(JavaScriptBridge.eval("location.search",true)).contains("inspect")
        if inspect: game.set_physics_process(false)
        JavaScriptBridge.eval("window.proofReady=true")

func _process(_delta:float) -> void:
    if not is_instance_valid(game):
        var level=get_tree().current_scene
        if level and level.scene_file_path.ends_with("/sluice_first_bites.tscn") and level.is_node_ready():
            game=level
            install()
        return
    for i in panels.size():
        panels[i].position=closed_positions[i]+Vector2((-1 if i==0 else 1)*roundf(64*game.session.door_opening_progress()),0)
    if not inspect:return
    var req=JSON.parse_string(str(JavaScriptBridge.eval("JSON.stringify(window.query||null)")))
    if not req is Dictionary or int(req.id)==request_id:return
    request_id=int(req.id)
    if req.has("scenery"): scenery.visible=req.scenery
    for i in int(req.get("ticks",0)):
        var cell:Vector2i=game.session.cells[0]
        if waypoint<ROUTE.size() and cell==ROUTE[waypoint]:waypoint+=1
        if waypoint<ROUTE.size():
            var next:Vector2i=(ROUTE[waypoint]-cell).sign()
            if next!=steering:
                game._steer(next)
                steering=next
        game.step(1.0/60.0)
    var dashes: Array=[]
    for dash in game._playable_boundary._dashes:
        var pts: Array=[]
        for pt in dash:pts.append([pt.x,pt.y])
        dashes.append(pts)
    var anchors:Array=[]
    for cell:Vector2i in game.session.placed_forage:
        var item:int=game.session.placed_forage[cell]
        var pos:Vector2=game._placed_food[item].global_position
        anchors.append([item,cell.x,cell.y,pos.x,pos.y])
    var board:Vector2=game._board.position
    var view:Vector2=game.get_viewport_rect().size
    var head:Vector2i=game.session.cells[0]
    var gate:Vector2i=game.session.door_cell
    var info={"id":request_id,"board":[board.x,board.y],"view":[view.x,view.y],"anchors":anchors,
        "charlie":[head.x,head.y],"gate":[gate.x,gate.y],"phase":Session.Phase.keys()[game.session.phase],"opening":game.session.door_opening_progress(),"score":game.session.score,"dashes":dashes}
    JavaScriptBridge.eval("window.layout="+JSON.stringify(info))
