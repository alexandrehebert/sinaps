// Deterministic packing/calibration only; generated masters remain unchanged.
// Run from epsilon/: swift -module-cache-path /tmp/sinaps-mechanisms art/source/round-19-preproduction/mechanisms/pack.swift
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CoreText

let root = "art/source/round-19-preproduction/mechanisms/"
let out = "art/exports/mechanisms-v1/"
let preview = "art/previews/round-19-preproduction/mechanisms/"
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
func load(_ path: String) -> CGImage {
 let s = CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil)!
 return CGImageSourceCreateImageAtIndex(s,0,nil)!
}
func bytes(_ image: CGImage) -> [UInt8] {
 var p = [UInt8](repeating:0,count:image.width*image.height*4)
 p.withUnsafeMutableBytes { b in
  let c = CGContext(data:b.baseAddress,width:image.width,height:image.height,bitsPerComponent:8,bytesPerRow:image.width*4,space:cs,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
  c.draw(image,in:CGRect(x:0,y:0,width:image.width,height:image.height))
 }
 return p
}
func image(_ p: [UInt8], _ w: Int, _ h: Int) -> CGImage {
 return CGImage(width:w,height:h,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:w*4,space:cs,bitmapInfo:CGBitmapInfo(rawValue:CGImageAlphaInfo.premultipliedLast.rawValue),provider:CGDataProvider(data:Data(p) as CFData)!,decode:nil,shouldInterpolate:false,intent:.defaultIntent)!
}
func save(_ p: [UInt8], _ w: Int, _ h: Int, _ path: String) {
 let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
 CGImageDestinationAddImage(d,image(p,w,h),nil); precondition(CGImageDestinationFinalize(d))
}
struct Spec {
 let id: String, family: String, state: String, sheet: String, index: Int, cols: Int, rows: Int, w: Int, h: Int, limit: Int, footprint: [Int], anchor: [Int]
 var isArch: Bool { family.hasPrefix("portal") || family == "exit" || family == "door" }
 var hazardIntent: String {
  if id == "spikes_active" { return "lethal_active_pose" }
  if id == "spikes_warning" { return "nonlethal_warning_pose" }
  if id == "spikes_retreat" { return "transition_exposure_defined_by_simulation" }
  if id == "rolling_boulder" { return "moving_hazard_sweep_defined_by_simulation" }
  return "not_a_lethal_pose"
 }
}
func spec(_ id:String,_ family:String,_ state:String,_ sheet:String,_ index:Int,_ cols:Int=4,_ rows:Int=2,_ w:Int=56,_ h:Int=56,_ limit:Int=49,_ footprint:[Int]=[1,1],_ anchor:[Int]=[28,28]) -> Spec {
 return Spec(id:id,family:family,state:state,sheet:sheet,index:index,cols:cols,rows:rows,w:w,h:h,limit:limit,footprint:footprint,anchor:anchor)
}
let specs = [
 spec("spikes_idle","spikes","idle","traps",0),
 spec("spikes_warning","spikes","warning","traps",1),
 spec("spikes_active","spikes","active","traps",2),
 spec("spikes_retreat","spikes","retreat","traps",3),
 spec("switch_off","switch","off","traps",4),
 spec("switch_on","switch","on","traps",5),
 spec("door_closed","door","closed","traps",6,4,2,144,128,137,[1,1],[72,110]),
 spec("door_open","door","open","traps",7,4,2,144,128,137,[1,1],[72,110]),
 spec("portal_blue_inactive","portal_blue","inactive","portals",0,4,2,144,128,137,[1,1],[72,110]),
 spec("portal_blue_active","portal_blue","active","portals",1,4,2,144,128,137,[1,1],[72,110]),
 spec("portal_orange_inactive","portal_orange","inactive","portals",2,4,2,144,128,137,[1,1],[72,110]),
 spec("portal_orange_active","portal_orange","active","portals",3,4,2,144,128,137,[1,1],[72,110]),
 spec("exit_locked","exit","locked","portals",4,4,2,144,128,137,[1,1],[72,110]),
 spec("exit_open","exit","open","portals",5,4,2,144,128,137,[1,1],[72,110]),
 spec("plate_released","pressure_plate","released","portals",6),
 spec("plate_held","pressure_plate","held","portals",7),
 spec("bridge_retracted","bridge","retracted","crossings",0,2,2,56,104,96,[1,2],[28,52]),
 spec("bridge_deployed","bridge","deployed","crossings",1,2,2,56,104,96,[1,2],[28,52]),
 spec("rolling_boulder","rolling_obstacle","static_pose","crossings",2,2,2,56,56,40),
 spec("groove_crossing","groove","crossable","crossings",3,2,2,104,104,96,[2,2],[52,52])
]
try FileManager.default.createDirectory(atPath:out,withIntermediateDirectories:true)
try FileManager.default.createDirectory(atPath:preview,withIntermediateDirectories:true)
var frames = [String:Any](), checks = [[String:Any]]()
var atlas = [UInt8](repeating:0,count:760*608*4)
var exported = [String:([UInt8],Int,Int)]()
for (number,s) in specs.enumerated() {
 let path = root + "source-" + s.sheet + (s.id == "spikes_retreat" ? "-v2.png" : "-v1.png")
 let master = load(path), p = bytes(master)
 let x0 = s.index%s.cols*master.width/s.cols, x1 = (s.index%s.cols+1)*master.width/s.cols
 let y0 = s.index/s.cols*master.height/s.rows, y1 = (s.index/s.cols+1)*master.height/s.rows
 var l=x1,t=y1,r=x0-1,b=y0-1,opaque=0
 for y in (s.id == "spikes_retreat" ? y0+(y1-y0)*15/100 : y0)..<y1 {for x in x0..<x1 {if p[(y*master.width+x)*4+3]>=158 {
  l=min(l,x);t=min(t,y);r=max(r,x);b=max(b,y);opaque+=1
 }}}
 precondition(r>=l && b>=t,"Empty source \(s.id)")
 precondition(opaque<(x1-x0)*(y1-y0)*9/10,"Opaque sheet cell \(s.id)")
 let bw=r-l+1,bh=b-t+1
 var factor=min(Double(s.w-6)/Double(bw),Double(s.h-6)/Double(bh))
 factor=min(factor,Double(s.limit)/Double(max(bw,bh)))
 let dw=max(1,Int((Double(bw)*factor).rounded())),dh=max(1,Int((Double(bh)*factor).rounded()))
 let dx=(s.w-dw)/2,dy=s.h-(s.isArch ? 3 : 4)-dh
 var frame=[UInt8](repeating:0,count:s.w*s.h*4)
 for y in 0..<dh {for x in 0..<dw {
  let sx=l+min(bw-1,Int((Double(x)+0.5)*Double(bw)/Double(dw))),sy=t+min(bh-1,Int((Double(y)+0.5)*Double(bh)/Double(dh)))
  let src=(sy*master.width+sx)*4,dst=((dy+y)*s.w+dx+x)*4,a=Int(p[src+3])
  if a>=158 {for c in 0..<3 {frame[dst+c]=UInt8(clamping:Int(p[src+c])*255/a)};frame[dst+3]=255}
 }}
 let alpha = stride(from:3,to:frame.count,by:4).map { frame[$0] }
 precondition(alpha.contains(255) && alpha.contains(0) && alpha.allSatisfy { $0 == 0 || $0 == 255 },"Invalid alpha \(s.id)")
 for y in 0..<s.h {for x in 0..<s.w {if frame[(y*s.w+x)*4+3]>0 {precondition(x>=3 && x<s.w-3 && y>=3 && y<s.h-3,"Transparent margin \(s.id)")}}}
 let stem = s.isArch ? s.id+"-v3" : (s.id == "spikes_retreat" ? s.id+"-v2" : s.id)
 let filename = stem+".png"
 save(frame,s.w,s.h,out+filename)
 let ax=number%5*152,ay=number/5*152
 for y in 0..<s.h {for x in 0..<s.w {for c in 0..<4 {atlas[((ay+y)*760+ax+x)*4+c]=frame[(y*s.w+x)*4+c]}}}
 var f:[String:Any] = ["image":filename,"rect":[ax,ay,s.w,s.h],"size":[s.w,s.h],"anchor":s.anchor,"draw_offset":[s.footprint[0]*24-s.anchor[0],s.footprint[1]*24-s.anchor[1]],"footprint":s.footprint,"family":s.family,"state":s.state,"source":path,"source_rect":[l,t,bw,bh],"paint_bounds":[dx,dy,dw,dh],"hazard_intent":s.hazardIntent,"animation":"static_keypose_only","authored_facing":"south","runtime_ready":false]
 if s.isArch {f["footprint_kind"]="logical_trigger_not_blocking_art_extent";f["placement_clearance"]=["visual_canvas_px":[s.w,s.h],"logical_trigger_cells":[1,1],"collision_and_reserved_level_cells":"pending_level_design_not_defined_by_art"]}
 if s.isArch {
  let plane=s.anchor[1]
  var back=frame,front=frame,keep=[UInt8](repeating:0,count:s.w*s.h*4)
  for y in 0..<s.h {for x in 0..<s.w {for c in 0..<4 {
   if y>=plane {back[(y*s.w+x)*4+c]=0;keep[(y*s.w+x)*4+c]=255} else {front[(y*s.w+x)*4+c]=0}
  }}}
  save(back,s.w,s.h,out+stem+"-back.png");save(front,s.w,s.h,out+stem+"-front.png");save(keep,s.w,s.h,out+stem+"-keep-mask.png")
  precondition(zip(back,front).enumerated().allSatisfy { i,v in max(v.0,v.1)==frame[i] },"Split recomposition \(s.id)")
  f["layers"]=["back":stem+"-back.png","front":stem+"-front.png","keep_mask":stem+"-keep-mask.png"]
  if s.family.hasPrefix("portal") || s.state == "open" {
   precondition(frame[(plane*s.w+s.anchor[0])*4+3] == 0,"Blocked aperture center \(s.id)")
   var left=s.anchor[0],right=s.anchor[0]
   while left>0 && frame[(plane*s.w+left-1)*4+3] == 0 {left-=1}
   while right<s.w-1 && frame[(plane*s.w+right+1)*4+3] == 0 {right+=1}
   precondition(right-left+1>=56,"Full silhouette clearance \(s.id)")
   f["aperture_at_threshold"]=[left,plane,right-left+1,1]
   f["minimum_test_silhouette_width_px"]=49
   f["minimum_aperture_px"]=56
  }
  f["threshold"]=["point":s.anchor,"normal":[0,1],"visible_side":"south","mask_semantics":"white_keeps_silhouette_and_shadow","geometry_only_orientations":["south":0,"west":90,"north":180,"east":270],"painted_directions":["south"],"directional_art_review":"pending"] as [String:Any]
 }
 if s.family == "switch" || s.family == "door" {f["circuit_glyph"]="diamond"}
 if s.family == "portal_blue" {f["identity_glyph"]="circle"}
 if s.family == "portal_orange" {f["identity_glyph"]="triangle"}
 if s.family == "exit" {f["identity_glyph"]="double_chevron"}
 frames[s.id]=f
 checks.append(["id":s.id,"size":[s.w,s.h],"binary_alpha":true,"transparent_margin":true,"source_transparent":true,"split_recomposition":f["layers"] != nil ? "pass":"not_applicable"])
 exported[s.id]=(frame,s.w,s.h)
 print("PASS \(s.id) \(s.w)×\(s.h) · \(dw)×\(dh) paint")
}
save(atlas,760,608,out+"mechanism-atlas.png")
var broadMask=[UInt8](repeating:0,count:144*144*4)
for y in 72..<144 {for x in 0..<144 {for c in 0..<4 {broadMask[(y*144+x)*4+c]=255}}}
save(broadMask,144,144,out+"threshold-keep-mask-3x3.png")
let manifest:[String:Any] = ["schema_version":1,"cell_size":48,"image":"mechanism-atlas.png","status":"static_keyposes_review_pending","runtime_ready":false,"frames":frames,"cast_shadows":"separate_runtime_layer_not_baked","transit_mask":["image":"threshold-keep-mask-3x3.png","size":[144,144],"anchor":[72,72],"normal":[0,1],"semantics":"white_keeps_south_approach; apply_identically_to_body_bandana_bulge_and_shadow"],"deferred":["smooth_animation","gameplay_and_cycle_timings","moving_collision_sweeps","full_body_portal_transit","native_directional_art","patrol","fragile_ground","jets"]]
try JSONSerialization.data(withJSONObject:manifest,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:out+"manifest.json"))
try JSONSerialization.data(withJSONObject:["frame_count":specs.count,"checks":checks,"artistic_approval":"pending","gameplay":"not_implemented","source_generation":"built_in_image_gen","limits":["independently_painted_keyposes_have_minor_stone_contour_variation","south_authored_only","no_collision_or_cycle_timing_validation"]],options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:out+"validation.json"))

// Contact sheet uses exact exported pixels on the approved floor palette.
let pw=1200,ph=1140
let board=CGContext(data:nil,width:pw,height:ph,bitsPerComponent:8,bytesPerRow:pw*4,space:cs,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
board.interpolationQuality = .none
func rect(_ x:Int,_ y:Int,_ w:Int,_ h:Int,_ r:CGFloat,_ g:CGFloat,_ b:CGFloat) {board.setFillColor(CGColor(red:r,green:g,blue:b,alpha:1));board.fill(CGRect(x:x,y:ph-y-h,width:w,height:h))}
func text(_ value:String,_ x:Int,_ y:Int,_ size:CGFloat) {
 let line=CTLineCreateWithAttributedString(NSAttributedString(string:value,attributes:[NSAttributedString.Key(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),NSAttributedString.Key(kCTForegroundColorAttributeName as String):CGColor(red:0.94,green:0.89,blue:0.76,alpha:1)]))
 board.textMatrix = .identity;board.textPosition=CGPoint(x:x,y:ph-y);CTLineDraw(line,board)
}
rect(0,0,pw,ph,0.07,0.045,0.09)
text("SINAPS / MECHANISM KEY POSES / CLEARANCE V4",24,38,25)
text("48 px logical tile • small exports 2× / arches 1× • static art review pending",24,67,16)
for (i,s) in specs.enumerated() {
 let x=20+i%5*236,y=90+i/5*250
 rect(x,y,224,238,0.22,0.13,0.23)
 for gy in 0..<2 {for gx in 0..<2 {rect(x+15+gx*96,y+28+gy*96,95,95,0.32,0.20,0.32)}}
 let (p,w,h)=exported[s.id]!
 let scale:CGFloat=s.isArch ? 1 : 2
 board.draw(image(p,w,h),in:CGRect(x:CGFloat(x)+(224-CGFloat(w)*scale)/2,y:CGFloat(ph-y-226),width:CGFloat(w)*scale,height:CGFloat(h)*scale))
 text(s.id.replacingOccurrences(of:"_",with:" "),x+8,y+20,13)
}
text("Static poses only. Warning, active exposure and retreat timings belong to simulation data.",24,1118,15)
let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:preview+"mechanisms-v4.png") as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(d,board.makeImage()!,nil);precondition(CGImageDestinationFinalize(d))
