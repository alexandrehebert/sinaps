// From epsilon/: swift -module-cache-path /tmp/sinaps-portal-warp art/source/round-23-portal-warp/pack.swift
// Calculation only: crop generated energy, uniformly fit, clip and compose exact old stone.
import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers
let root="art/source/round-23-portal-warp/", out="art/exports/portal-warp-v1/", preview="art/previews/round-23-portal-warp/"
let cs=CGColorSpace(name:CGColorSpace.sRGB)!
func load(_ path:String)->CGImage {CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil)!,0,nil)!}
func pixels(_ im:CGImage)->[UInt8] {
 var p=[UInt8](repeating:0,count:im.width*im.height*4)
 p.withUnsafeMutableBytes {b in
  let c=CGContext(data:b.baseAddress,width:im.width,height:im.height,bitsPerComponent:8,bytesPerRow:im.width*4,space:cs,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
  c.draw(im,in:CGRect(x:0,y:0,width:im.width,height:im.height))
 };return p
}
func image(_ p:[UInt8],_ w:Int,_ h:Int)->CGImage {CGImage(width:w,height:h,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:w*4,space:cs,bitmapInfo:CGBitmapInfo(rawValue:CGImageAlphaInfo.premultipliedLast.rawValue),provider:CGDataProvider(data:Data(p) as CFData)!,decode:nil,shouldInterpolate:false,intent:.defaultIntent)!}
func save(_ p:[UInt8],_ w:Int,_ h:Int,_ path:String) {
 let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
 CGImageDestinationAddImage(d,image(p,w,h),nil);precondition(CGImageDestinationFinalize(d))
}
let sheet=load(root+"source-v1.png"), src=pixels(sheet)
let base=try JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:"art/exports/mechanisms-v1/manifest.json"))) as! [String:Any]
let frames=base["frames"] as! [String:[String:Any]]
var entries=[String:Any](),checks=[[String:Any]](),composed=[[UInt8]]()
for (index,color) in ["blue","orange"].enumerated() {
 let id="portal_\(color)_active",f=frames[id]!,stonePath="art/exports/mechanisms-v1/"+(frames[id]!["image"] as! String)
 let stone=load(stonePath),sp=pixels(stone),w=stone.width,h=stone.height,cx=72,plane=110
 var aperture=[UInt8](repeating:0,count:w*h*4),intervals=[(Int,Int,Int)]()
 // Consecutive transparent spans inside the arch, upward from the threshold.
 for y in stride(from:plane,through:0,by:-1) {
  if sp[(y*w+cx)*4+3]>=158 {break}
  var l=cx,r=cx
  while l>0 && sp[(y*w+l-1)*4+3]<158 {l-=1}
  while r<w-1 && sp[(y*w+r+1)*4+3]<158 {r+=1}
  precondition(l>0 && r<w-1,"Unbounded aperture")
  intervals.append((y,l,r))
  for x in l...r {for c in 0..<4 {aperture[(y*w+x)*4+c]=255}}
 }
 let top=intervals.map{$0.0}.min()!,left=intervals.map{$0.1}.min()!,right=intervals.map{$0.2}.max()!
 let aw=right-left+1,ah=plane-top+1
 var sx0=(index+1)*sheet.width/2,sy0=sheet.height,sx1 = -1,sy1 = -1
 for y in 0..<sheet.height {for x in index*sheet.width/2..<(index+1)*sheet.width/2 where src[(y*sheet.width+x)*4+3]>=158 {
  sx0=min(sx0,x);sy0=min(sy0,y);sx1=max(sx1,x);sy1=max(sy1,y)
 }}
 precondition(sx1>=sx0)
 let sw=sx1-sx0+1,sh=sy1-sy0+1,scale=min(Double(aw)/Double(sx1-sx0+1),Double(ah)/Double(sy1-sy0+1))
 let dw=Int((Double(sw)*scale).rounded()),dh=Int((Double(sh)*scale).rounded()),dx=cx-Int((Double(sw)*scale).rounded())/2,dy=plane-Int((Double(sh)*scale).rounded())+1
 var energy=[UInt8](repeating:0,count:w*h*4)
 for y in 0..<dh {for x in 0..<dw {
  let tx=dx+x,ty=dy+y
  if aperture[(ty*w+tx)*4+3]==0 {continue}
  let sx=sx0+min(sw-1,Int((Double(x)+0.5)*Double(sw)/Double(dw))),sy=sy0+min(sh-1,Int((Double(y)+0.5)*Double(sh)/Double(dh)))
  let si=(sy*sheet.width+sx)*4,di=(ty*w+tx)*4,a=Int(src[si+3])
  if a>=158 {for c in 0..<3 {energy[di+c]=UInt8(clamping:Int(src[si+c])*255/a)};energy[di+3]=255}
 }}
 var full=energy,count=0
 for i in stride(from:0,to:energy.count,by:4) {
  if energy[i+3]>0 {precondition(sp[i+3]==0 && aperture[i+3]==255);count+=1}
  if sp[i+3]>0 {for c in 0..<4 {full[i+c]=sp[i+c]}}
 }
 precondition(energy[((top+plane)/2*w+cx)*4+3]==255 && count>1500,"Missing filled warp")
 save(energy,w,h,out+"\(id)-energy.png");save(aperture,w,h,out+"\(id)-aperture.png");save(full,w,h,out+"\(id)-composite.png")
 composed.append(full)
 entries[id]=["energy_image":"\(id)-energy.png","aperture_mask":"\(id)-aperture.png","review_composite":"\(id)-composite.png","stone_image":stonePath,"anchor":f["anchor"]!,"size":[w,h],"threshold":f["threshold"]!,"source_rect":[sx0,sy0,sw,sh],"fitted_energy_rect":[dx,dy,dw,dh],"aperture_bounds":[left,top,aw,ah],"animation":["status":"static_key_pose_animation_later","frames":["\(id)-energy.png"],"reduced_motion":"freeze_energy_phase","fixed_registration":true],"layer_order":["rear_stone","energy_field","masked_charlie_cloth_bulge_and_shadow","front_stone"],"stone_pixels":"exact_from_mechanisms_v1","runtime_ready":false]
 checks.append(["id":id,"energy_pixels":count,"no_stone_overlap":true,"aperture_only":true,"below_threshold_pixels":0,"center_filled":true])
 print("PASS \(id): \(count) energy pixels; fitted \(dw)×\(dh); exact stone pixels")
}
let manifest:[String:Any] = ["schema_version":1,"status":"static_warp_centers_art_review_pending","runtime_ready":false,"base_manifest":"art/exports/mechanisms-v1/manifest.json","source":root+"source-v1.png","prompt":root+"prompt-v1.txt","entries":entries,"inactive_state":"unchanged_empty_opening_no_active_energy","animation":"prepared_separate_layer_not_implemented","transit":"existing_threshold_and_masks_unchanged_full_body_transit_pending"]
try JSONSerialization.data(withJSONObject:manifest,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:out+"manifest.json"))
try JSONSerialization.data(withJSONObject:["checks":checks,"artistic_approval":"pending","animation":"not_implemented"],options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:out+"validation.json"))
let bw=1000,bh=560
let board=CGContext(data:nil,width:bw,height:bh,bitsPerComponent:8,bytesPerRow:bw*4,space:cs,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
board.interpolationQuality = .none
board.setFillColor(CGColor(red:0.08,green:0.1,blue:0.15,alpha:1));board.fill(CGRect(x:0,y:0,width:bw,height:bh))
func text(_ s:String,_ x:Int,_ y:Int,_ size:CGFloat) {
 let a:[NSAttributedString.Key:Any] = [.init(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),.init(kCTForegroundColorAttributeName as String):CGColor(gray:0.9,alpha:1)]
 board.textMatrix = .identity;board.textPosition=CGPoint(x:x,y:bh-y);CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:s,attributes:a)),board)
}
text("SINAPS / MAGICAL PORTAL CENTERS V1",24,36,26)
text("Original stone frames preserved / separate warp layer / animation later",24,66,17)
for (i,color) in ["blue","orange"].enumerated() {
 let x=40+i*480
 text(color.uppercased()+" / ACTIVE WARP",x,108,20)
 board.draw(image(composed[i],144,128),in:CGRect(x:x,y:bh-128-384,width:432,height:384))
}
text("Native 144×128 canvases shown at 3× nearest-neighbor. New art review pending.",24,544,16)
let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:preview+"portal-pair-v1.png") as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(d,board.makeImage()!,nil);precondition(CGImageDestinationFinalize(d))
