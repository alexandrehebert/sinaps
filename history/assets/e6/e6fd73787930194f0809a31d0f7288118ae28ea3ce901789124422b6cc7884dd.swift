// Run from epsilon/: swift tools/pack_directional_charlie.swift
// Whole-view uniform sampling. No image rotation, flipping or artistic redraw.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CoreText
let input="art/source/round-13-directional/charlie/four-views-v1.png",out="art/exports/directional-charlie-v1",preview="art/previews/round-13-directional/charlie"
let cutoff:UInt8=240,targetBody=30.0
struct Spec {let id:String,name:String,heading:[Int],roi:[Int],axis:String,cross:Int,range:[Int],anchor:[Int],mouth:[Int],socket:[Int],face:[Int]}
let specs=[
Spec(id:"e",name:"east",heading:[1,0],roi:[60,110,680,220],axis:"horizontal",cross:400,range:[190,300],anchor:[624,242],mouth:[693,236],socket:[510,242],face:[552,164,140,102]),
Spec(id:"w",name:"west",heading:[-1,0],roi:[790,110,720,220],axis:"horizontal",cross:1100,range:[190,300],anchor:[911,244],mouth:[844,236],socket:[1038,244],face:[845,166,139,98]),
Spec(id:"n",name:"north",heading:[0,-1],roi:[300,410,220,560],axis:"vertical",cross:700,range:[330,490],anchor:[407,510],mouth:[407,455],socket:[406,633],face:[351,455,111,107]),
Spec(id:"s",name:"south",heading:[0,1],roi:[990,410,260,540],axis:"vertical",cross:600,range:[1020,1200],anchor:[1116,825],mouth:[1116,877],socket:[1116,715],face:[1047,765,133,118])]
func read(_ path:String)->CGImage {guard let s=CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil),let im=CGImageSourceCreateImageAtIndex(s,0,nil) else {fatalError("Missing PNG: \(path)")};return im}
func image(_ data:[UInt8],_ w:Int,_ h:Int)->CGImage {CGImage(width:w,height:h,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGBitmapInfo(rawValue:CGImageAlphaInfo.premultipliedLast.rawValue),provider:CGDataProvider(data:Data(data) as CFData)!,decode:nil,shouldInterpolate:false,intent:.defaultIntent)!}
func save(_ im:CGImage,_ path:String) {let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!;CGImageDestinationAddImage(d,im,nil);precondition(CGImageDestinationFinalize(d))}
try FileManager.default.createDirectory(atPath:out,withIntermediateDirectories:true)
try FileManager.default.createDirectory(atPath:preview,withIntermediateDirectories:true)
let source=read(input),sw=source.width,sh=source.height
var pixels=[UInt8](repeating:0,count:sw*sh*4)
pixels.withUnsafeMutableBytes {b in let c=CGContext(data:b.baseAddress,width:sw,height:sh,bitsPerComponent:8,bytesPerRow:sw*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!;c.draw(source,in:CGRect(x:0,y:0,width:sw,height:sh))}
var entries=[String:Any](),checks=[[String:Any]]()
for spec in specs {
 let r=spec.roi;var minX=r[0]+r[2],minY=r[1]+r[3],maxX=r[0],maxY=r[1],opaque=0
 for y in r[1]..<r[1]+r[3] {for x in r[0]..<r[0]+r[2] {if pixels[(y*sw+x)*4+3]>=cutoff {minX=min(minX,x);minY=min(minY,y);maxX=max(maxX,x);maxY=max(maxY,y);opaque+=1}}}
 precondition(opaque>0 && opaque<r[2]*r[3]*8/10)
 var transverse=[Int]()
 for t in spec.range[0]..<spec.range[1] {let x=spec.axis=="horizontal" ? spec.cross:t,y=spec.axis=="horizontal" ? t:spec.cross;if pixels[(y*sw+x)*4+3]>=cutoff {transverse.append(t)}}
 precondition(!transverse.isEmpty)
 let diameter=transverse.max()!-transverse.min()!+1,scale=targetBody/Double(diameter),bw=maxX-minX+1,bh=maxY-minY+1
 let w=Int((Double(bw)*scale).rounded()),h=Int((Double(bh)*scale).rounded())
 var frame=[UInt8](repeating:0,count:w*h*4),visible=0
 for y in 0..<h {for x in 0..<w {
  let sx=minX+min(bw-1,Int((Double(x)+0.5)/scale)),sy=minY+min(bh-1,Int((Double(y)+0.5)/scale)),si=(sy*sw+sx)*4,di=(y*w+x)*4
  if pixels[si+3]>=cutoff {for channel in 0..<4 {frame[di+channel]=pixels[si+channel]};visible+=1}
 }}
 precondition(visible>0 && visible<w*h)
 let filename=spec.name+".png";save(image(frame,w,h),out+"/"+filename)
 func point(_ p:[Int])->[Double] {[Double(p[0]-minX)*scale,Double(p[1]-minY)*scale]}
 let face=[Double(spec.face[2])*scale,Double(spec.face[3])*scale]
 entries[spec.id]=["image":filename,"heading":spec.heading,"anchor":point(spec.anchor),"mouth":point(spec.mouth),"body_socket":point(spec.socket),"body_width":30,"source":input,"source_rect":[minX,minY,bw,bh],"source_roi":r,"source_body_diameter":diameter,"source_body_cross_section":[spec.cross,transverse.min()!,transverse.max()!],"body_axis":spec.axis,"scale":scale,"size":[w,h],"face_envelope_estimate":face,"face_source_envelope_estimate":spec.face,"anchor_method":"Visual landmarks measured in the complete assembled source, transformed by its one scale; no separate component resizing.","art_method":"independently_painted_direction_not_rotated_or_mirrored_by_exporter","mouth_visibility":spec.id=="n" ? "occluded_projected_snout_tip":"visible_snout_landmark","animation_status":"static_directional_view_only"]
 checks.append(["direction":spec.id,"size":[w,h],"alpha_pixels":visible,"source_body_diameter":diameter,"target_body_width":30,"uniform_scale":scale,"rotated":false,"flipped":false,"face_estimate":face])
 print("\(spec.id): sourcebody\(diameter) ->30, \(w)×\(h), face estimate\(face)")
}
let manifest:[String:Any]=["schema_version":1,"cell_size":48,"body_width":30,"status":"directional_static_art_review_pending","runtime_ready":false,"body_width_scope":"Local0.625T art review proposal; previous26px contract unchanged.","source":input,"source_size":[sw,sh],"directions":entries,"export_method":"whole-view uniform nearest sampling; no image rotation, mirroring or independent head/cloth normalization","alpha_policy":"Only source alpha>=240 retained to exclude translucent generator halos; silhouette and aspect ratios otherwise preserved.","limitations":["Four static assembled units; no layered rig or jaw animation.","Directional lengths differ and do not represent equal simulation lengths.","Face envelopes and attachment landmarks are visual measurements for review, not approved animation pivots.","North crown is more triangular and South face rounder than side views; style consistency remains under artistic review.","Upper-left world light was requested in painting; fidelity requires native review."]]
try JSONSerialization.data(withJSONObject:manifest,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:out+"/manifest.json"))
try JSONSerialization.data(withJSONObject:["status":"static_export_dimensions_and_alpha_passed","alpha_cutoff":cutoff,"checks":checks,"engine_execution":"not_run_by_exporter","artistic_approval":"pending"],options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:out+"/validation.json"))
let pw=1200,ph=920,c=CGContext(data:nil,width:1200,height:920,bitsPerComponent:8,bytesPerRow:4800,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
c.interpolationQuality = .none
func color(_ r:CGFloat,_ g:CGFloat,_ b:CGFloat)->CGColor {CGColor(red:r,green:g,blue:b,alpha:1)}
func rect(_ x:Int,_ y:Int,_ w:Int,_ h:Int,_ fill:CGColor){c.setFillColor(fill);c.fill(CGRect(x:x,y:ph-y-h,width:w,height:h))}
func text(_ s:String,_ x:Int,_ y:Int,_ size:CGFloat){let a:[NSAttributedString.Key:Any]=[NSAttributedString.Key(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),NSAttributedString.Key(kCTForegroundColorAttributeName as String):color(0.95,0.9,0.78)];c.textMatrix = .identity;c.textPosition=CGPoint(x:x,y:ph-y);CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:s,attributes:a)),c)}
func draw(_ im:CGImage,_ x:Int,_ y:Int,_ zoom:Int){c.draw(im,in:CGRect(x:x,y:ph-y-im.height*zoom,width:im.width*zoom,height:im.height*zoom))}
rect(0,0,pw,ph,color(0.035,0.09,0.12));text("SINAPS / FOUR PAINTED VIEWS — PROPOSAL",26,38,25);text("48 px tiles · 30 px local body width · each complete view exported at a uniform scale",26,70,17)
for(i,spec)in specs.enumerated(){let x=24+(i%2)*588,y=94+(i/2)*398;rect(x,y,564,380,color(0.08,0.16,0.19));text(spec.name.uppercased(),x+16,y+29,20);let im=read(out+"/"+spec.name+".png"),zoom=max(1,min(2,min(520/read(out+"/"+spec.name+".png").width,270/read(out+"/"+spec.name+".png").height)));draw(im,x+(564-im.width*zoom)/2,y+55,zoom);text("\(im.width)×\(im.height)px · detail ×\(zoom), original export orientation",x+16,y+354,15)}
text("Review the proportions, short neck, scales and lighting in these static views.",26,906,16);save(c.makeImage()!,preview+"/food-check-v1.png")
print("PASS: four transparent assembled direction exports; uniform scale, no rotation/flip. Art review pending.")

// Independent re-read of the written PNGs, not the packing buffers.
do {
let directory="art/exports/directional-charlie-v1"
func object(_ path:String)throws->[String:Any]{try JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:path))) as! [String:Any]}
let manifest=try object(directory+"/manifest.json"),entries=manifest["directions"] as! [String:[String:Any]]
var results=[[String:Any]]()
for key in ["e","w","n","s"] {
 let entry=entries[key]!,url=URL(fileURLWithPath:directory+"/"+(entry["image"] as! String))
 let source=CGImageSourceCreateWithURL(url as CFURL,nil)!,im=CGImageSourceCreateImageAtIndex(source,0,nil)!,w=im.width,h=im.height
 precondition(entry["size"] as! [Int]==[w,h])
 var p=[UInt8](repeating:0,count:w*h*4);p.withUnsafeMutableBytes {b in let c=CGContext(data:b.baseAddress,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!;c.draw(im,in:CGRect(x:0,y:0,width:w,height:h))}
 var opaque=0,low=0
 for i in stride(from:3,to:p.count,by:4){if p[i]>0 {opaque+=1;if p[i]<240{low+=1}}}
 precondition(opaque>0 && opaque<w*h && low==0)
 for field in ["anchor","body_socket","mouth"]{let a=entry[field] as! [Double];precondition(a[0]>=0 && a[0]<Double(w) && a[1]>=0 && a[1]<Double(h))}
 let rect=entry["source_rect"] as! [Int],section=entry["source_body_cross_section"] as! [Int],scale=entry["scale"] as! Double
 let isH=(entry["body_axis"] as! String)=="horizontal"
 let at=Int((Double(section[0]-(isH ? rect[0]:rect[1]))*scale).rounded())
 var transverse=[Int]()
 for t in 0..<(isH ? h:w){let x=isH ? min(w-1,at):t,y=isH ? t:min(h-1,at);if p[(y*w+x)*4+3]>0{transverse.append(t)}}
 let extent=transverse.max()!-transverse.min()!+1
 precondition(abs(extent-30)<=1)
 results.append(["direction":key,"size":[w,h],"visible_pixels":opaque,"low_alpha_pixels":low,"reference_cross_section_native_extent":extent,"anchors_inside_canvas":true])
 print("PASS \(key): \(w)x\(h), alpha\(opaque), section\(extent), registered landmarks in bounds")
}
var validation=try object(directory+"/validation.json");validation["independent_png_readback"]=results
try JSONSerialization.data(withJSONObject:validation,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:directory+"/validation.json"))

}
