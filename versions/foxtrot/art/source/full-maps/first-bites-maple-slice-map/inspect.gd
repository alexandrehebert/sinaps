extends Node
const Session:=preload("res://game/sluice/play/sluice_session.gd")
const ROUTE:Array[Vector2i]=[Vector2i(3,8),Vector2i(3,2),Vector2i(6,2),Vector2i(6,6),Vector2i(9,6),Vector2i(9,2),Vector2i(12,2),Vector2i(12,0),Vector2i(6,0),Vector2i(6,-1)]
var waypoint:=0
var direction:=Vector2i.ZERO
var last:=-1
func _ready()->void:
    set_process(OS.has_feature("web") and str(JavaScriptBridge.eval("location.search",true)).contains("inspect") if OS.has_feature("web") else false)
func _process(_dt:float)->void:
    var game=MapReview.game
    if not is_instance_valid(game):return
    game.set_physics_process(false)
    var req=JSON.parse_string(str(JavaScriptBridge.eval("JSON.stringify(window.requestMap||null)")))
    if not req is Dictionary or int(req.id)==last:return
    last=int(req.id)
    for i in int(req.get("ticks",0)):
        var head:Vector2i=game.session.cells[0]
        if waypoint<ROUTE.size() and head==ROUTE[waypoint]:waypoint+=1
        if waypoint<ROUTE.size():
            var next:Vector2i=(ROUTE[waypoint]-head).sign()
            if next!=direction:
                game._steer(next)
                direction=next
        game.step(1.0/60.0)
    var cells:Array=[]
    for cell:Vector2i in game.session.placed_forage:cells.append([cell.x,cell.y])
    var result={"id":last,"cells":cells,"score":game.session.score,"head":[game.session.cells[0].x,game.session.cells[0].y],"phase":Session.Phase.keys()[game.session.phase],"gate":game.session.door_opening_progress()}
    JavaScriptBridge.eval("window.mapResult="+JSON.stringify(result))
