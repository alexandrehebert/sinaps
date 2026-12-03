// Asset pipeline only: crop generated sheets and reduce proportionally.
// Run from epsilon/: swift tools/pack_reference_terrain.swift
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CoreText

let output="art/exports/reference-terrain-v1"
let preview="art/previews/round-11-reference/terrain/terrain-review-v1.png"
let sourceRoot="art/source/round-11-reference/terrain"
try FileManager.default.createDirectory(atPath:output,withIntermediateDirectories:true)
func read(_ path:String)->CGImage {
 guard let s=CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil),let im=CGImageSourceCreateImageAtIndex(s,0,nil) else {fatalError("Missing image \(path)")};return im
}
func save(_ image:CGImage,_ path:String){
 let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
 CGImageDestinationAddImage(d,image,nil);precondition(CGImageDestinationFinalize(d))
}
func rgba(_ image:CGImage)->[UInt8]{
 var p=[UInt8](repeating:0,count:image.width*image.height*4)
 p.withUnsafeMutableBytes{b in
  CGContext(data:b.baseAddress,width:image.width,height:image.height,bitsPerComponent:8,bytesPerRow:image.width*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!.draw(image,in:CGRect(x:0,y:0,width:image.width,height:image.height))
 };return p
}
func image(_ p:[UInt8],_ w:Int,_ h:Int)->CGImage{
 CGImage(width:w,height:h,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGBitmapInfo(rawValue:CGImageAlphaInfo.premultipliedLast.rawValue),provider:CGDataProvider(data:Data(p) as CFData)!,decode:nil,shouldInterpolate:false,intent:.defaultIntent)!
}
let floor=read(sourceRoot+"/floor-source-v1.png")
var frames=[String:Any](),checks=[[String:Any]]()
for index in 0..<4 {
 let x=index%2*floor.width/2,y=index/2*floor.height/2
 let x1=(index%2+1)*floor.width/2,y1=(index/2+1)*floor.height/2
 let crop=floor.cropping(to:CGRect(x:x,y:y,width:x1-x,height:y1-y))!
 let context=CGContext(data:nil,width:48,height:48,bitsPerComponent:8,bytesPerRow:48*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
 context.interpolationQuality = .none;context.draw(crop,in:CGRect(x:0,y:0,width:48,height:48))
 let tile=context.makeImage()!;let name="floor_\(index)"
 save(tile,output+"/\(name).png")
 let pixels=rgba(tile);precondition(stride(from:3,to:pixels.count,by:4).allSatisfy{pixels[$0]==255})
 frames[name]=["image":"\(name).png","size":[48,48],"anchor":[24,24],"source_rect":[x,y,x1-x,y1-y],"opaque":true,"role":"floor"]
 checks.append(["id":name,"size":[48,48],"all_alpha_255":true])
}
let decor=read(sourceRoot+"/decor-source-v2.png"),pixels=rgba(decor),sw=decor.width,sh=decor.height
let specs:[(String,Int,Int)]=[("wall",96,48),("foliage",96,96),("rock_flowers",96,96),("lantern",48,96)]
// Diffuse generated glow is not an object mask. Keep the opaque sprite core and
// discard low-alpha fringe; no colors or object shapes are painted by this tool.
let alphaCutoff:UInt8=200
for (index,spec) in specs.enumerated(){
 let (name,cw,ch)=spec
 let x0=index%2*sw/2,x1=(index%2+1)*sw/2,y0=index/2*sh/2,y1=(index/2+1)*sh/2
 var minX=x1,minY=y1,maxX=x0-1,maxY=y0-1
 for y in y0..<y1 {for x in x0..<x1 {if pixels[(y*sw+x)*4+3]>=alphaCutoff {minX=min(minX,x);maxX=max(maxX,x);minY=min(minY,y);maxY=max(maxY,y)}}}
 precondition(maxX>=minX && maxY>=minY,"Empty decor \(name)")
 let bw=maxX-minX+1,bh=maxY-minY+1
 let factor=min(Double(cw-4)/Double(bw),Double(ch-4)/Double(bh))
 let dw=max(1,Int((Double(bw)*factor).rounded())),dh=max(1,Int((Double(bh)*factor).rounded()))
 let dx=(cw-dw)/2,dy=ch-dh-2
 var packed=[UInt8](repeating:0,count:cw*ch*4),visible=0
 for y in 0..<dh {for x in 0..<dw {
  let sx=minX+min(bw-1,Int((Double(x)+0.5)*Double(bw)/Double(dw))),sy=minY+min(bh-1,Int((Double(y)+0.5)*Double(bh)/Double(dh)))
  let src=(sy*sw+sx)*4,dst=((dy+y)*cw+dx+x)*4
  if pixels[src+3]>=alphaCutoff {for channel in 0..<4 {packed[dst+channel]=pixels[src+channel]};visible+=1}
 }}
 precondition(visible>0 && visible<cw*ch)
 save(image(packed,cw,ch),output+"/\(name).png")
 let reread=read(output+"/\(name).png"),rp=rgba(reread)
 precondition(reread.width==cw && reread.height==ch)
 precondition(stride(from:3,to:rp.count,by:4).contains{rp[$0]==0})
 frames[name]=["image":"\(name).png","size":[cw,ch],"anchor":[cw/2,ch-2],"drawn_rect":[dx,dy,dw,dh],"source_rect":[minX,minY,bw,bh],"alpha_cutoff":Int(alphaCutoff),"role":"decor","collision":"not_defined"]
 checks.append(["id":name,"size":[cw,ch],"visible_pixels":visible,"transparent":true,"proportional_fit":true])
}
let manifest:[String:Any]=["schema_version":1,"status":"static_art_review_pending","runtime_ready":false,"cell_size":48,"floor_source":sourceRoot+"/floor-source-v1.png","decor_source":sourceRoot+"/decor-source-v2.png","frames":frames,"engine_review":"not_run_by_exporter","collision_masks":"not_delivered"]
try JSONSerialization.data(withJSONObject:manifest,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:output+"/terrain.json"))
try JSONSerialization.data(withJSONObject:["checks":checks,"count":8,"alpha_cutoff_decor":Int(alphaCutoff),"art_review":"pending","engine_review":"not_run"],options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:output+"/validation.json"))

// Calculated review board, made only from the real exported textures.
let w=1100,h=1020
let c=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
c.interpolationQuality = .none
func rect(_ x:Int,_ y:Int,_ wi:Int,_ he:Int,_ col:CGColor){c.setFillColor(col);c.fill(CGRect(x:x,y:h-y-he,width:wi,height:he))}
func text(_ s:String,_ x:Int,_ y:Int,_ size:CGFloat){
 let a:[NSAttributedString.Key:Any]=[NSAttributedString.Key(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),NSAttributedString.Key(kCTForegroundColorAttributeName as String):CGColor(red:0.95,green:0.88,blue:0.73,alpha:1)]
 c.textMatrix = .identity;c.textPosition=CGPoint(x:x,y:h-y);CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:s,attributes:a)),c)
}
func draw(_ name:String,_ x:Int,_ y:Int,_ scale:Int){let im=read(output+"/\(name).png");c.draw(im,in:CGRect(x:x,y:h-y-im.height*scale,width:im.width*scale,height:im.height*scale))}
rect(0,0,w,h,CGColor(red:0.10,green:0.06,blue:0.13,alpha:1))
text("SINAPS / TWILIGHT · REFERENCE TERRAIN",24,38,25)
text("Four 48 px tiles and four separate props · static exports for review",24,68,17)
for i in 0..<4 {draw("floor_\(i)",24+i*162,100,3);text("floor_\(i)",24+i*162,271,16)}
for (i,spec) in specs.enumerated(){let x=24+i*260;rect(x,300,248,220,CGColor(red:0.27,green:0.19,blue:0.31,alpha:1));draw(spec.0,x+24,312,2);text(spec.0,x+12,508,16)}
let ox=24,oy=550
for y in 0..<9 {for x in 0..<12 {draw("floor_\((x*7+y*3)%4)",ox+x*48,oy+y*48,1)}}
draw("wall",ox+48*7,oy+48,1);draw("wall",ox+48,oy+48*6,1)
draw("foliage",ox,oy,1);draw("rock_flowers",ox+48*10,oy+48*7,1);draw("lantern",ox+48*10,oy+48*2,1)
text("48 px assembly",640,586,22)
text("Grid assembled from the exported PNGs.",640,620,17)
text("Proposed scenery, shown without the snake or UI.",640,651,17)
text("In-engine lighting and collision checks are pending.",640,682,17)
text("Soft glows from the source scenery",640,744,17)
text("are removed using an alpha cutoff of 200.",640,775,17)
save(c.makeImage()!,preview)
print("PASS: four opaque 48x48 floor tiles + four transparent proportional decor exports, metadata and contact sheet.")
