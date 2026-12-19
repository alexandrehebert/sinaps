extends Node
const MAP_PATH := "res://prefabs/first-bites-map.tscn"
const ORIGIN:=Vector2(327,165)
var game
var forest
func aperture()->void:
    var win:=get_window()
    var size:=win.size if win.size.x>=1106 and win.size.y>=876 else Vector2i(1106,876)
    if win.content_scale_size!=size:win.content_scale_size=size
func _process(_dt:float)->void:
    if not is_instance_valid(game):
        var level=get_tree().current_scene
        if not level or not level.is_node_ready() or not level.scene_file_path.ends_with("/sluice_first_bites.tscn"):return
        game=level
        aperture()
        if not get_window().size_changed.is_connected(aperture):get_window().size_changed.connect(aperture,CONNECT_DEFERRED)
        game._layout_view()
        game._floor.hide()
        for old in [game._map_ambience,game._forest_scenery,game._court_exit]:
            if is_instance_valid(old):old.hide()
        forest=load(MAP_PATH).instantiate()
        game._board.add_child(forest)
        game._board.move_child(forest,0)
        forest.position=-ORIGIN
        forest.z_index=-150
        game._playable_boundary.setup(game.session,Rect2(339,-4,130,9))
        if OS.has_feature("web"):JavaScriptBridge.eval("window.mapReady=true")
    forest.open_gate(game.session.door_opening_progress())
