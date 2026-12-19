extends Node2D
## Board-space kit scene. Source origins are used only for the world roots;
## attached instances resolve position from the parent's authored socket.
var catalog: Dictionary
var textures := {}
var parts := {}
var base: Node2D
var planting: Node2D
var extension: Node2D
var specimens: Node2D
var breeze := false
var time := 0.0
var moving: Array[Sprite2D] = []
var home := {}
var shutters: Array[Sprite2D] = []
var closed := {}
var wind_mat: ShaderMaterial

func vec(pair: Array) -> Vector2:
    return Vector2(pair[0],pair[1])

func art(key: String) -> Texture2D:
    if not textures.has(key): textures[key]=load("res://proof/kit/"+key+".png")
    return textures[key]

func instance(key: String, parent: Node2D, anchor: Vector2, elevation: int) -> Sprite2D:
    var entry:Dictionary=catalog.parts[key]
    var sprite:=Sprite2D.new()
    sprite.texture=art(key)
    sprite.centered=false
    sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    sprite.offset=-vec(entry.pivot)
    sprite.position=anchor
    sprite.z_as_relative=false
    sprite.z_index=elevation
    parent.add_child(sprite)
    sprite.set_meta("part",key)
    return sprite

func socket(sprite:Sprite2D, socket_name:String)->Marker2D:
    var existing:=sprite.get_node_or_null(socket_name) as Marker2D
    if existing:return existing
    var entry:Dictionary=catalog.parts[sprite.get_meta("part")]
    var marker:=Marker2D.new()
    marker.name=socket_name
    marker.position=vec(entry.sockets[socket_name])-vec(entry.pivot)
    sprite.add_child(marker)
    return marker

func group(parent:Node2D)->Node2D:
    var node:=Node2D.new()
    parent.add_child(node)
    return node

func setup() -> void:
    catalog=JSON.parse_string(FileAccess.get_file_as_string("res://proof/kit.json"))
    extension=group(self)
    base=group(self)
    planting=group(self)
    specimens=group(self)
    var atlas:=art("clay-tiles")
    for tile in catalog.terrain:
        var s:=Sprite2D.new()
        s.centered=false
        s.texture=atlas
        s.region_enabled=true
        s.region_filter_clip_enabled=true
        var pos:=Vector2(tile[0],tile[1])
        var span:=Vector2(124,124).min(Vector2(1460,888)-pos)
        var index:=int(tile[2])
        s.region_rect=Rect2(Vector2(index%12,floori(index/12.0))*124,span)
        s.position=pos
        s.z_index=-620
        s.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
        base.add_child(s)
    # Allocate nodes in paint order, then resolve the socket hierarchy. Parents
    # can sit visually in front of their own rear branches.
    for placement in catalog.placements:
        var key:String=placement.part
        var node:=instance(key,planting,vec(placement.anchor),int(placement.order)-400)
        node.name=key
        parts[key]=node
        if catalog.parts[key].family=="door":
            shutters.append(node)
            closed[key]=node.position
        if catalog.parts[key].motion=="wind optional":moving.append(node)
    for placement in catalog.placements:
        if placement.parent!="world":
            var node:Sprite2D=parts[placement.part]
            node.reparent(socket(parts[placement.parent],placement.socket),false)
            node.position=Vector2.ZERO
    wind_mat=ShaderMaterial.new()
    wind_mat.shader=load("res://proof/review_wind.gdshader")
    # Porch panel and ring shadows stay inside the recessed arch as they slide.
    for k in ["left-door","right-door","west-ring","east-ring"]:
        var mat:=ShaderMaterial.new()
        mat.shader=load("res://proof/aperture.gdshader")
        mat.set_shader_parameter("opening_mask",art("passage"))
        mat.set_shader_parameter("opening_size",vec(catalog.parts.passage.size))
        mat.set_shader_parameter("part_size",vec(catalog.parts[k].size))
        var bounds:Array=catalog.parts[k].source_bounds
        var passage_bounds:Array=catalog.parts.passage.source_bounds
        mat.set_shader_parameter("relative_origin",vec(bounds)-vec(passage_bounds))
        parts[k].material=mat
    build_extensions()
    build_specimens()
    specimens.hide()

func canopy_tree(parent:Node2D, at:Vector2, crown:String, z:int)->void:
    var trunk:=instance("bank-upright",parent,at,z)
    instance(crown,socket(trunk,"canopy"),Vector2.ZERO,z+1)

func base_color(parent:Node2D, rect:Rect2, tint:Color, z:int)->void:
    var p:=Polygon2D.new()
    p.polygon=PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])
    p.color=tint
    p.z_index=z
    parent.add_child(p)

func build_extensions()->void:
    # First Bites-only continuation outside the approved landscape frame.
    base_color(extension,Rect2(-1800,-2000,5100,4800),Color("#482024"),-710)
    # The approved landscape ends at y=0 and y=888. The portrait apron is
    # assembled around two irregular stands, with a clear band behind the HUD.
    for item in [[390,-140,"east-gold-low"],[1040,-225,"red-west-low"],[229,1115,"red-west-low"],[1100,1210,"east-gold-low"]]:
        canopy_tree(extension,Vector2(item[0],item[1]),item[2],-675)
    for item in [["maple-west-fan",298,-266],["upper-west-copper",360,-336],["upper-east-copper",1083,-403],
        ["maple-east-fan",949,-341],["east-honey-bough",1226,-157],["amber-west-mid",224,-74],
        ["east-rim-scarlet",1180,978],["south-red-fork",406,1010],["south-copper-high",337,1025],
        ["east-copper-tip",1170,1100],["plum-west-bottom",196,1066]]:
        instance(item[0],extension,Vector2(item[1],item[2]),-673)
    for item in [["west-split",340,-125],["north-fan",305,-118],["east-low",1065,-216],["east-fan",1123,-214],
        ["moss-round",240,1123],["southwest-fan",287,1128],["southeast-block",1035,1219],["cliff-fan",1008,1221]]:
        instance(item[0],extension,Vector2(item[1],item[2]),-672)
    # Any overlap with the landscape falls behind the native ground.
func build_specimens()->void:
    base_color(specimens,Rect2(-2000,-2000,5500,5200),Color("#332a2c"),-125)
    for i in 2:
        var x:=450+i*530
        var trunk:=instance("bank-upright",specimens,Vector2(x,521),-100)
        instance(["red-west-low","east-gold-low"][i],socket(trunk,"canopy"),Vector2.ZERO,-99)
        var rock:=instance("southwest-wedge",specimens,Vector2(x+73,532),-98)
        instance("west-fan",socket(rock,"plant-west"),Vector2.ZERO,-97)
        instance("fallen-maple",specimens,Vector2(x-74,536),-95)

func mode(which:String)->void:
    planting.visible=which!="ground" and which!="specimens"
    base.visible=which!="specimens"
    specimens.visible=which=="specimens"
    for id in parts:
        var entry:Dictionary=catalog.parts[id]
        parts[id].visible=not (which=="lift" and id in ["red-west-low","west-fan","fallen-maple"]) and not (which=="wood" and entry.family in ["crown","leaves"])

func wind(enabled:bool)->void:
    breeze=enabled
    for node in moving:node.material=wind_mat if enabled else null

func advance(delta:float,progress:float)->void:
    time+=delta
    if breeze:wind_mat.set_shader_parameter("wind_time",time)
    for i in shutters.size():
        var node:=shutters[i]
        var dx:=(-1 if i==0 else 1)*roundi(progress*64)
        node.position=closed[str(node.name)]+Vector2(dx,0)
        node.material.set_shader_parameter("travel",float(dx))
        parts["west-ring" if i==0 else "east-ring"].material.set_shader_parameter("travel",float(dx))
