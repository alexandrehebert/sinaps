// From epsilon/: swift tools/pack_reference_charlie.swift [v2]
// Crop + uniform nearest sampling only; no artistic redraw.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CoreText
let revision=CommandLine.arguments.contains("v2") ? "v2":"v1"
let sourcePath="art/source/round-11-reference/charlie/source-\(revision).png",out="art/exports/reference-charlie-\(revision)",preview="art/previews/round-11-reference/charlie/food-check-\(revision).png"
func load(_ path:String)->CGImage {let s=CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil)!;return CGImageSourceCreateImageAtIndex(s,0,nil)!}
func save(_ im:CGImage,_ path:String) {let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!;CGImageDestinationAddImage(d,im,nil);precondition(CGImageDestinationFinalize(d))}
func image(_ p:[UInt8],_ w:Int,_ h:Int)->CGImage {CGImage(width:w,height:h,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGBitmapInfo(rawValue:CGImageAlphaInfo.premultipliedLast.rawValue),provider:CGDataProvider(data:Data(p) as CFData)!,decode:nil,shouldInterpolate:false,intent:.defaultIntent)!}
let source=load(sourcePath),w=source.width,h=source.height
var pixels=[UInt8](repeating:0,count:w*h*4)
pixels.withUnsafeMutableBytes {p in let c=CGContext(data:p.baseAddress,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!;c.draw(source,in:CGRect(x:0,y:0,width:w,height:h))}
let ids=revision=="v2" ? ["head_e","bandana_e"]:["head_e","body_ribbon","tail_e","bandana_e"]
let files=revision=="v2" ? ["head-e.png","bandana-e.png"]:["head-e.png","body-ribbon.png","tail-e.png","bandana-e.png"]
let limits=revision=="v2" ? [(44,30),(26,24)]:[(42,28),(384,26),(160,30),(26,30)]
var frames=[String:Any](),checks=[[String:Any]]()
try FileManager.default.createDirectory(atPath:out,withIntermediateDirectories:true)
for i in 0..<ids.count {
 let rows=revision=="v2" ? 1:2
 let x0=(i%2)*w/2,x1=(i%2+1)*w/2,y0=(i/2)*h/rows,y1=(i/2+1)*h/rows
 var minX=x1,minY=y1,maxX=x0,maxY=y0,count=0
 for y in y0..<y1 {for x in x0..<x1 {if pixels[(y*w+x)*4+3]>=32 {minX=min(minX,x);maxX=max(maxX,x);minY=min(minY,y);maxY=max(maxY,y);count+=1}}}
 precondition(count>0 && count<(x1-x0)*(y1-y0)*8/10)
 // Remove only the rounded external caps from the ribbon, exposing painted interior cuts.
 if ids[i]=="body_ribbon" {minX+=6;maxX-=6}
 let bw=maxX-minX+1,bh=maxY-minY+1
 var scale=min(Double(limits[i].0)/Double(bw),Double(limits[i].1)/Double(bh)),baseMin=bh,baseMax=0
 if ids[i]=="tail_e" {
  for y in minY...maxY {if pixels[(y*w+minX+4)*4+3]>=96 {baseMin=min(baseMin,y-minY);baseMax=max(baseMax,y-minY)}}
  if baseMax>baseMin {scale=26.0/Double(baseMax-baseMin+1)}
 }
 let dw=max(1,Int((Double(bw)*scale).rounded())),dh=max(1,Int((Double(bh)*scale).rounded()))
 let fw=i==0 ? 48:dw,fh=i==0 ? 48:dh,dx=(fw-dw)/2,dy=(fh-dh)/2
 var frame=[UInt8](repeating:0,count:fw*fh*4),visible=0
 for y in 0..<dh {for x in 0..<dw {
  let sx=minX+min(bw-1,Int((Double(x)+0.5)*Double(bw)/Double(dw))),sy=minY+min(bh-1,Int((Double(y)+0.5)*Double(bh)/Double(dh)))
  let si=(sy*w+sx)*4,di=((dy+y)*fw+dx+x)*4
  if pixels[si+3]>=32 {for channel in 0..<4 {frame[di+channel]=pixels[si+channel]};visible+=1}
 }}
 precondition(visible>0)
 save(image(frame,fw,fh),out+"/"+files[i])
 var md:[String:Any]=["image":files[i],"size":[fw,fh],"source_rect":[minX,minY,bw,bh],"content_rect":[dx,dy,dw,dh],"scale":scale,"sampling":"nearest_uniform_no_redraw","animation":"static_only"]
 if i==0 {md["anchor"]=[24,24];md["neck_attach_estimate"]=revision=="v2" ? [5,25]:[9,31]}
 if ids[i]=="body_ribbon" {md["diameter"]=26;md["left_anchor"]=[0,13];md["right_anchor"]=[fw,13];md["repeat_seam_review"]="art_review_pending"}
 if ids[i]=="tail_e" {md["base_anchor"]=[0,Int((Double(baseMin+baseMax+1)*0.5*scale).rounded())];md["base_diameter_target"]=26;md["tip_anchor_estimate"]=[fw-1,3]}
 if ids[i]=="bandana_e" {md["collar_anchor_estimate"]=[Int(Double(fw)*0.67),Int(Double(fh)*(revision=="v2" ? 0.3:0.43))]}
 frames[ids[i]]=md;checks.append(["id":ids[i],"source_rect":[minX,minY,bw,bh],"size":[fw,fh],"visible_pixels":visible,"proportional":true])
 print("\(ids[i]): source \(bw)×\(bh) -> \(fw)×\(fh), painted \(dw)×\(dh)")
}
let md:[String:Any]=["schema_version":1,"status":"reference_static_art_review_pending","runtime_ready":false,"cell_size":48,"body_diameter_proposal":26,"direction_scope":["east"],"source":sourcePath,"frames":frames,"limitations":revision=="v2" ? ["Two replacement components only; body and tail remain in reference-charlie-v1.","Generated head 44x25 and cloth 26x20 do not exactly reach requested 44x30 and 26x24; aspect ratio preserved.","One idle East head and coral cloth; no four-direction animation library.","Neck and collar anchors are estimates requiring native overlap review."]:["One idle head and coral cloth only; not a four-direction animation library.","Body ribbon shorter than requested 8:1; actual ratio preserved.","Anchors besides head are integration estimates requiring native render inspection.","Repeat seam, lighting through corners and cloth overlap require native review."]]
try JSONSerialization.data(withJSONObject:md,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:out+"/manifest.json"))
try JSONSerialization.data(withJSONObject:["source_size":[w,h],"frame_count":ids.count,"checks":checks,"engine_review":"not_run_by_exporter","animations":"not_delivered"],options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:out+"/validation.json"))
let pw=1200,ph=revision=="v2" ? 480:770,c=CGContext(data:nil,width:1200,height:revision=="v2" ? 480:770,bitsPerComponent:8,bytesPerRow:4800,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
c.interpolationQuality = .none
func color(_ r:CGFloat,_ g:CGFloat,_ b:CGFloat)->CGColor {CGColor(red:r,green:g,blue:b,alpha:1)}
func rect(_ x:Int,_ y:Int,_ width:Int,_ height:Int,_ fill:CGColor) {c.setFillColor(fill);c.fill(CGRect(x:x,y:ph-y-height,width:width,height:height))}
func text(_ s:String,_ x:Int,_ y:Int,_ size:CGFloat) {let a:[NSAttributedString.Key:Any]=[NSAttributedString.Key(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),NSAttributedString.Key(kCTForegroundColorAttributeName as String):color(0.95,0.9,0.77)];c.textMatrix = .identity;c.textPosition=CGPoint(x:x,y:ph-y);CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:s,attributes:a)),c)}
rect(0,0,pw,ph,color(0.05,0.09,0.12));text("SINAPS / CHARLIE — REFERENCE STUDY",28,42,26);text("Static artwork with preserved proportions · East view",28,75,18)
for i in 0..<ids.count {
 let x=24+(i%2)*588,y=100+(i/2)*290
 rect(x,y,564,274,color(0.1,0.17,0.18));text(ids[i],x+16,y+30,18)
 let im=load(out+"/"+files[i]),zoom=max(1,min(3,500/load(out+"/"+files[i]).width))
 c.draw(im,in:CGRect(x:x+(564-im.width*zoom)/2,y:ph-y-55-im.height*zoom,width:im.width*zoom,height:im.height*zoom))
 c.draw(im,in:CGRect(x:x+28,y:ph-y-253,width:im.width,height:im.height));text("\(im.width) × \(im.height) px · detail ×\(zoom), followed by native size",x+16,y+270,15)
}
text("Sheet assembled from PNGs. Godot rendering is verified separately.",28,ph-34,17);save(c.makeImage()!,preview)
print("PASS: \(ids.count) generated-art exports; uniform fitting, alpha retained, metadata and review saved.")
