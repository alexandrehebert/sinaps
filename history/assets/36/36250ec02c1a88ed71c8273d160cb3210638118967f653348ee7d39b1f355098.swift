// From epsilon/: swift tools/pack_coordinated_charlie.swift
// One master, one reduction, registered pixel partitions. No artistic redraw.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CoreText

let sourceRoot="art/source/round-12-coordination/charlie"
let out="art/exports/coordinated-charlie-v1"
let review="art/previews/round-12-coordination/charlie"
func read(_ p:String)->CGImage {let s=CGImageSourceCreateWithURL(URL(fileURLWithPath:p) as CFURL,nil)!;return CGImageSourceCreateImageAtIndex(s,0,nil)!}
func bytes(_ im:CGImage)->[UInt8] {var p=[UInt8](repeating:0,count:im.width*im.height*4);p.withUnsafeMutableBytes {b in let c=CGContext(data:b.baseAddress,width:im.width,height:im.height,bitsPerComponent:8,bytesPerRow:im.width*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!;c.draw(im,in:CGRect(x:0,y:0,width:im.width,height:im.height))};return p}
func image(_ p:[UInt8],_ w:Int,_ h:Int)->CGImage {CGImage(width:w,height:h,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGBitmapInfo(rawValue:CGImageAlphaInfo.premultipliedLast.rawValue),provider:CGDataProvider(data:Data(p) as CFData)!,decode:nil,shouldInterpolate:false,intent:.defaultIntent)!}
func save(_ p:[UInt8],_ w:Int,_ h:Int,_ path:String) {let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!;CGImageDestinationAddImage(d,image(p,w,h),nil);precondition(CGImageDestinationFinalize(d))}
func crop(_ p:[UInt8],_ w:Int,_ x:Int,_ y:Int,_ cw:Int,_ ch:Int)->[UInt8] {var o=[UInt8](repeating:0,count:cw*ch*4);for yy in 0..<ch {for xx in 0..<cw {for k in 0..<4 {o[(yy*cw+xx)*4+k]=p[((y+yy)*w+x+xx)*4+k]}}};return o}
let original=read(sourceRoot+"/master-dressed-v2.png"),bareImage=read(sourceRoot+"/master-bare-v2.png")
let sw=original.width,sh=original.height
precondition(bareImage.width==sw && bareImage.height==sh)
let originalBytes=bytes(original),bareBytes=bytes(bareImage)
var minX=sw,minY=sh,maxX=0,maxY=0
for y in 0..<sh {for x in 0..<sw {if originalBytes[(y*sw+x)*4+3]>=128 {minX=min(minX,x);maxX=max(maxX,x);minY=min(minY,y);maxY=max(maxY,y)}}}
// Fixed anatomical measurement in the unchanged central body column.
let bodyColumn=1000
let bodyYs=(0..<sh).filter{originalBytes[($0*sw+bodyColumn)*4+3]>=128}
let sourceDiameter=bodyYs.max()!-bodyYs.min()!+1
let scale=26.0/Double(sourceDiameter)
let width=Int((Double(maxX-minX+1)*scale).rounded()),height=Int((Double(maxY-minY+1)*scale).rounded())
func nativePoint(_ x:Double,_ y:Double)->[Int] {[Int(((x-Double(minX))*scale).rounded()),Int(((y-Double(minY))*scale).rounded())]}
func sample(_ source:[UInt8])->[UInt8] {var p=[UInt8](repeating:0,count:width*height*4);for y in 0..<height {for x in 0..<width {let sx=min(maxX,minX+Int((Double(x)+0.5)/scale)),sy=min(maxY,minY+Int((Double(y)+0.5)/scale)),si=(sy*sw+sx)*4,di=(y*width+x)*4;let a=Int(source[si+3]);if a>=128 {for k in 0..<3 {p[di+k]=UInt8(min(255,Int(source[si+k])*255/a))};p[di+3]=255}}};return p}
let master=sample(originalBytes),bare=sample(bareBytes)
try FileManager.default.createDirectory(atPath:out,withIntermediateDirectories:true)
try FileManager.default.createDirectory(atPath:review,withIntermediateDirectories:true)
save(master,width,height,out+"/master.png")

let headCut=nativePoint(1560,0)[0],headX=headCut-4,headWidth=width-headX
let headMaster=crop(master,width,headX,0,headWidth,height)
let headBare=crop(bare,width,headX,0,headWidth,height)
var clothMask=[Bool](repeating:false,count:headWidth*height)
// Extract the coral fabric from the fitted original; holes inside its red
// silhouette include the original cream motif, rather than painting it again.
for y in 0..<height {for x in 0..<headWidth {
 let i=(y*headWidth+x)*4
 let rr=Double(headMaster[i]),gg=Double(headMaster[i+1]),bb=Double(headMaster[i+2])
 let sourceX=Double(minX)+Double(headX+x)/scale
 let sourceY=Double(minY)+Double(y)/scale
 let hi=max(rr,max(gg,bb)),lo=min(rr,min(gg,bb)),delta=hi-lo
 let hue=delta>0 ? (gg-bb)/delta:2
 if sourceX>=1620 && sourceX<=1840 && sourceY>=320 && sourceY<=478 && headMaster[i+3]>0 && rr==hi && delta>=18 && hue>=(-0.15) && hue<=0.4 {clothMask[y*headWidth+x]=true}
}}
// Tiny isolated warm pixels belong to skin/edge antialiasing, not the cloth.
// This only changes partition ownership; the master pixels remain unchanged.
var visited=[Bool](repeating:false,count:clothMask.count)
for seed in 0..<clothMask.count {if clothMask[seed] && !visited[seed] {
 var component=[seed],cursor=0;visited[seed]=true
 while cursor<component.count {let i=component[cursor];cursor+=1;let x=i%headWidth,y=i/headWidth
  for (xx,yy) in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)] {if xx>=0 && yy>=0 && xx<headWidth && yy<height {let n=yy*headWidth+xx;if clothMask[n] && !visited[n] {visited[n]=true;component.append(n)}}}
 }
 if component.count<4 {for i in component {clothMask[i]=false}}
}}
// Fill enclosed motif holes through an exterior flood, preserving outside skin.
var exterior=[Bool](repeating:false,count:clothMask.count),queue=[Int]()
for y in 0..<height {for x in 0..<headWidth {if x==0 || y==0 || x==headWidth-1 || y==height-1 {let i=y*headWidth+x;if !clothMask[i] {exterior[i]=true;queue.append(i)}}}}
var q=0
while q<queue.count {let i=queue[q];q+=1;let x=i%headWidth,y=i/headWidth;for (xx,yy) in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)] {if xx>=0 && yy>=0 && xx<headWidth && yy<height {let n=yy*headWidth+xx;if !clothMask[n] && !exterior[n] {exterior[n]=true;queue.append(n)}}}}
for i in 0..<clothMask.count {if !exterior[i] {clothMask[i]=true}}
var skin=headMaster,front=[UInt8](repeating:0,count:headMaster.count),ends=front
let splitPoint=nativePoint(1725,385)
let splitX=splitPoint[0]-headX,splitY=splitPoint[1]
var clothCount=0,endCount=0,restored=0
for y in 0..<height {for x in 0..<headWidth {let pi=y*headWidth+x,i=pi*4;if clothMask[pi] {
 clothCount+=1
 // Only the covered region receives the generated hidden-neck restoration.
 for k in 0..<4 {skin[i+k]=headBare[i+k]}
 if skin[i+3]>0 {restored+=1}
 let sourceX=Double(minX)+Double(headX+x)/scale,sourceY=Double(minY)+Double(y)/scale
 let isEnd=sourceX<1710 || (sourceX<1740 && sourceY>386)
 for k in 0..<4 {if isEnd {ends[i+k]=headMaster[i+k]} else {front[i+k]=headMaster[i+k]}}
 if isEnd {endCount+=1}
}}}
// An overlap of original fitted knot pixels at the cloth root keeps the two
// visible cloth partitions registered at rest, including cream motif pixels.
let rootPoint=nativePoint(1720,373),rootX=rootPoint[0]-headX,rootY=rootPoint[1]
for y in max(0,rootY-2)...min(height-1,rootY+2) {for x in max(0,rootX-2)...min(headWidth-1,rootX+2) {let i=(y*headWidth+x)*4;if clothMask[y*headWidth+x] {for k in 0..<4 {front[i+k]=headMaster[i+k];ends[i+k]=headMaster[i+k]}}}}
save(headMaster,headWidth,height,out+"/head-master.png")
save(skin,headWidth,height,out+"/head-neck.png")
save(front,headWidth,height,out+"/collar-front.png")
save(ends,headWidth,height,out+"/cloth-ends.png")
// Compose opaque partitions exactly as in the renderer. Quantized alpha is
// binary; every visible layer pixel comes from the one fitted master.
var recomposed=skin
for layer in [ends,front] {for i in stride(from:0,to:layer.count,by:4) {if layer[i+3]>0 {for k in 0..<4 {recomposed[i+k]=layer[i+k]}}}}
precondition(recomposed==headMaster,"Fitted head reconstruction is not exact")
save(recomposed,headWidth,height,out+"/head-recomposed.png")

let bodyTop=max(0,nativePoint(0,339)[1]),bodyBottom=min(height,nativePoint(0,463)[1]+1),bodyHeight=bodyBottom-bodyTop
let centerY=nativePoint(0,Double(bodyYs.min()!+bodyYs.max()!+1)*0.5)[1]-bodyTop
let tailJoint=nativePoint(600,0)[0],overlap=4,bodyX=tailJoint-overlap
let tailWidth=tailJoint+overlap,bodyWidth=headCut+overlap-bodyX
let tail=crop(master,width,0,bodyTop,tailWidth,bodyHeight)
let body=crop(master,width,bodyX,bodyTop,bodyWidth,bodyHeight)
save(tail,tailWidth,bodyHeight,out+"/tail.png")
save(body,bodyWidth,bodyHeight,out+"/body-ribbon.png")
var commonEqual=true
for y in 0..<bodyHeight {for x in 0..<8 {for k in 0..<4 {if tail[(y*tailWidth+tailJoint-overlap+x)*4+k] != body[(y*bodyWidth+x)*4+k] {commonEqual=false}}}}
precondition(commonEqual)
// The front end of the ribbon and the first eight pixels in the head crop
// are equally derived from the same master coordinates.
for y in 0..<bodyHeight {for x in 0..<8 {for k in 0..<4 {precondition(body[(y*bodyWidth+bodyWidth-8+x)*4+k]==headMaster[((y+bodyTop)*headWidth+x)*4+k])}}}
let bodySocket=[4,centerY+bodyTop]
func headPoint(_ x:Double,_ y:Double)->[Int] {var p=nativePoint(x,y);p[0]-=headX;return p}
let headAnchor=headPoint(1857,336),neckSocket=headPoint(1782,377),clothPivot=headPoint(1720,373),mouth=headPoint(1944,336)
let md:[String:Any]=[
 "schema_version":1,"status":"fitted_master_extraction_art_review_pending","runtime_ready":false,
 "source":"\(sourceRoot)/master-dressed-v2.png","restoration_source":"\(sourceRoot)/master-bare-v2.png",
 "source_size":[sw,sh],"source_crop":[minX,minY,maxX-minX+1,maxY-minY+1],"uniform_scale":scale,
 "master_image":"master.png","master_size":[width,height],"canvas_size":[headWidth,height],
 "head_master":"head-master.png","head_anchor":headAnchor,"body_socket":bodySocket,"neck_socket":neckSocket,
 "collar_socket":neckSocket,"cloth_pivot":clothPivot,"mouth_socket":mouth,
 "layers":["head_neck":["image":"head-neck.png"],"collar_front":["image":"collar-front.png"],"cloth_ends":["image":"cloth-ends.png"]],
 "head_unit":["canvas_size":[headWidth,height],"master_origin":[headX,0],"body_socket":bodySocket,"head_anchor":headAnchor,"neck_socket":neckSocket,"cloth_pivot":clothPivot,"mouth_socket":mouth,"shared_head_body_overlap_px":overlap],
 "body_tail":["body_image":"body-ribbon.png","tail_image":"tail.png","center_y":centerY,"height":bodyHeight,"tail_joint_x":tailJoint,"body_joint_x":overlap,"overlap_px":overlap,"axis_direction":"tip_left_head_right","body_width":26,"master_tail_tip_x":0,"master_body_socket_x":headCut,"master_body_ribbon_x":bodyX,"master_body_canvas_y":bodyTop,"body_size":[bodyWidth,bodyHeight],"tail_size":[tailWidth,bodyHeight]],
 "measured_face_source_rect":[1730,251,215,112],"measured_face_native_size":[Int((215*scale).rounded()),Int((112*scale).rounded())],
 "alpha_policy":"Uniform source sampling followed by alpha>=128 binary cutout; no pixel art redraw.",
 "limitations":["One East rest master; no mouth-open drawing or directional library.","Hidden skin is an imagegen restoration pasted only under the fitted fabric mask; it remains an artistic proposal.","No hidden rear cloth layer is fabricated; only visible front and loose-end layers are delivered.","Body ribbon repeats are not guaranteed seamless under arbitrary growth; fixed master-derived lengths support the current proof.","Painted light still follows texture orientation in rotated technical poses."]
]
try JSONSerialization.data(withJSONObject:md,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:out+"/manifest.json"))
let checks:[String:Any]=["source_body_column":bodyColumn,"source_body_diameter":sourceDiameter,"uniform_scale":scale,"master_size":[width,height],"head_canvas":[headWidth,height],"head_recomposition_exact":true,"head_recomposition_mismatched_pixels":0,"tail_body_shared_columns":8,"tail_body_overlap_exact":true,"body_head_shared_columns":8,"body_head_overlap_exact":true,"cloth_pixels":clothCount,"end_pixels":endCount,"restored_hidden_skin_pixels":restored,"engine_review":"not_run_by_exporter","artistic_approval":"pending"]
try JSONSerialization.data(withJSONObject:checks,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:out+"/validation.json"))

let pw=1200,ph=840,c=CGContext(data:nil,width:1200,height:840,bitsPerComponent:8,bytesPerRow:4800,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
c.interpolationQuality = .none
func color(_ r:CGFloat,_ g:CGFloat,_ b:CGFloat)->CGColor {CGColor(red:r,green:g,blue:b,alpha:1)}
func rect(_ x:Int,_ y:Int,_ w:Int,_ h:Int,_ fill:CGColor){c.setFillColor(fill);c.fill(CGRect(x:x,y:ph-y-h,width:w,height:h))}
func text(_ s:String,_ x:Int,_ y:Int,_ size:CGFloat){let a:[NSAttributedString.Key:Any]=[NSAttributedString.Key(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),NSAttributedString.Key(kCTForegroundColorAttributeName as String):color(0.95,0.9,0.78)];c.textMatrix = .identity;c.textPosition=CGPoint(x:x,y:ph-y);CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:s,attributes:a)),c)}
func draw(_ file:String,_ x:Int,_ y:Int,_ zoom:Int){let im=read(out+"/"+file);c.draw(im,in:CGRect(x:x,y:ph-y-im.height*zoom,width:im.width*zoom,height:im.height*zoom))}
rect(0,0,pw,ph,color(0.04,0.09,0.12));text("SINAPS / FITTED MASTER WITH SHARED CUTS",24,38,25)
text("Head, cloth, body and tail share a single scale",24,69,17)
rect(20,94,1160,146,color(0.1,0.18,0.2));draw("master.png",30,117,2);text("Full master ×2",30,224,16)
let files=["head-master.png","head-neck.png","collar-front.png","cloth-ends.png"]
for i in 0..<4 {let x=24+i*294;rect(x,266,276,245,color(0.1,0.18,0.2));text(files[i],x+10,294,16);draw(files[i],x+8,320,2)}
text("CORPS / QUEUE — 8 colonnes communes identiques",24,554,19);draw("tail.png",24,575,2);draw("body-ribbon.png",350,575,2)
text("Body-to-neck join shares the same cut and eight identical columns. Recombined head and cloth differ by zero pixels.",24,684,17)
draw("head-recomposed.png",24,715,1);text("Taille native",135,746,15)
text("Proposed East pose at rest. Review hidden restorations and motion in Godot.",24,814,16)
let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:review+"/food-check-v1.png") as CFURL,UTType.png.identifier as CFString,1,nil)!;CGImageDestinationAddImage(d,c.makeImage()!,nil);precondition(CGImageDestinationFinalize(d))
print("PASS: master \(width)×\(height), head canvas \(headWidth)×\(height); common scale \(scale)")
print("PASS: head recomposition exact; 8 common columns identical at tail/body and body/head; body reference26px")
print("head_anchor \(headAnchor), body_socket \(bodySocket), neck_socket \(neckSocket), cloth_pivot \(clothPivot), mouth_socket \(mouth)")
