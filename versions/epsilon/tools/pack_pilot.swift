// Export the generated source atlas into a common, measured game coordinate system.
// Run: swift tools/pack_pilot.swift [source.png] [output-directory]
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let input = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "art/source/pilot/charlie-pilot-source-v2.png"
let output = CommandLine.arguments.count > 2 ? CommandLine.arguments[2] : "art/exports/pilot"
let tile = 48, columns = 8, rows = 5
let names = ["head_e_idle","head_s_idle","head_w_idle","head_n_idle","head_e_bite","head_s_bite","head_w_bite","head_n_bite",
 "head_e_tongue","head_s_tongue","head_w_tongue","head_n_tongue","head_e_blink","head_s_blink","head_w_blink","head_n_blink",
 "body_h","body_v","corner_ne","corner_nw","corner_se","corner_sw","tail_n","tail_e",
 "tail_s","tail_w","bandana_n","bandana_e","bandana_s","bandana_w","food_cricket","food_beetle","food_fish","food_banana"]
guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: input) as CFURL, nil), let image = CGImageSourceCreateImageAtIndex(src, 0, nil) else { fatalError("Cannot read source atlas") }
let width = image.width, height = image.height
var source = [UInt8](repeating: 0, count: width * height * 4)
source.withUnsafeMutableBytes { bytes in
 let context = CGContext(data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width*4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
 context.draw(image, in: CGRect(x:0,y:0,width:width,height:height))
}
let aw = tile*columns, ah = tile*rows
var atlas = [UInt8](repeating:0,count:aw*ah*4)
var frames: [String:Any] = [:], report: [[String:Any]] = []
func pixel(_ x:Int,_ y:Int)->[UInt8] { let i=(y*width+x)*4; return Array(source[i..<i+4]) }
func ports(_ name:String)->[(Double,Double,Double,Double)] {
 switch name {
 case "body_h":return [(0,24.5,48,24.5)]
 case "body_v":return [(24.5,0,24.5,48)]
 case "corner_ne":return [(24.5,0,24.5,24.5),(24.5,24.5,48,24.5)]
 case "corner_nw":return [(24.5,0,24.5,24.5),(24.5,24.5,0,24.5)]
 case "corner_se":return [(24.5,48,24.5,24.5),(24.5,24.5,48,24.5)]
 case "corner_sw":return [(24.5,48,24.5,24.5),(24.5,24.5,0,24.5)]
 default:return []
 }
}
func distance(_ x:Double,_ y:Double,_ segment:(Double,Double,Double,Double))->Double {
 let (ax,ay,bx,by)=segment, dx=bx-ax,dy=by-ay
 let t=max(0,min(1,((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy)))
 return hypot(x-ax-t*dx,y-ay-t*dy)
}
for (index,name) in names.enumerated() {
 let col=index%columns,row=index/columns
 let sx0=col*width/columns,sx1=(col+1)*width/columns,sy0=row*height/rows,sy1=(row+1)*height/rows
 // Locate the dominant opaque object in each source cell, omitting faint fringes.
 var occupied=Set<Int>()
 for y in sy0..<sy1 { for x in sx0..<sx1 { if pixel(x,y)[3]>=224 {occupied.insert(y*width+x)} } }
 var largest=[Int]()
 while let seed=occupied.first {
  occupied.remove(seed);var component=[seed];var cursor=0
  while cursor<component.count {
   let v=component[cursor];cursor+=1;let x=v%width,y=v/width
   for (nx,ny) in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)] where nx>=sx0 && nx<sx1 && ny>=sy0 && ny<sy1 {
    let next=ny*width+nx;if occupied.remove(next) != nil {component.append(next)}
   }
  }
  if component.count>largest.count {largest=component}
 }
 guard !largest.isEmpty else {fatalError("Empty source frame: \(name)")}
 let xmin=largest.map{$0%width}.min()!,xmax=largest.map{$0%width}.max()!,ymin=largest.map{$0/width}.min()!,ymax=largest.map{$0/width}.max()!
 let selected=Set(largest), bw=xmax-xmin+1,bh=ymax-ymin+1
 var dx=0,dy=0,dw=48,dh=48
 if name.hasPrefix("head_") {let vertical=name.hasPrefix("head_n_") || name.hasPrefix("head_s_");dw=vertical ? 30:39;dh=vertical ? 39:30;dx=(tile-dw)/2;dy=(tile-dh)/2}
 else if name=="body_h" {dx=0;dy=14;dw=48;dh=21}
 else if name=="body_v" {dx=14;dy=0;dw=21;dh=48}
 else if name.hasPrefix("tail_") {let v=name=="tail_n" || name=="tail_s";dw=v ? 21:48;dh=v ? 48:21;dx=(tile-dw)/2;dy=(tile-dh)/2}
 else if name.hasPrefix("bandana_") {dw=33;dh=24;dx=7;dy=12}
 else if name.hasPrefix("food_") {dw=25;dh=25;dx=11;dy=11}
 let connections=ports(name)
 for y in 0..<tile { for x in 0..<tile {
  if x<dx || x>=dx+dw || y<dy || y>=dy+dh {continue}
  if !connections.isEmpty && !connections.contains(where:{distance(Double(x)+0.5,Double(y)+0.5,$0)<=10.0}) {continue}
  let sx=min(xmax,xmin+(x-dx)*bw/dw),sy=min(ymax,ymin+(y-dy)*bh/dh)
  var color=pixel(sx,sy)
  let inObject=selected.contains(sy*width+sx)
  if !inObject {
   if connections.isEmpty {continue}
   // Port geometry is authoritative; fill uncovered pixels with the same palette.
   color = [39,115,66,255]
  }
  if name.hasPrefix("corner_") {
   // Reuse the already packed straight textures on the measured corner mask.
   // This prevents the source corner's irregular source ports from producing gaps.
   let vertical = abs(Double(x)-24.0)<abs(Double(y)-24.0)
   let sourceIndex = vertical ? 17:16
   let tx=sourceIndex==17 ? min(34,max(14,x)):x
   let ty=sourceIndex==16 ? min(34,max(14,y)):y
   let at=((sourceIndex/columns*tile+ty)*aw+sourceIndex%columns*tile+tx)*4
   color=Array(atlas[at..<at+4])
  }
  if name.hasPrefix("bandana_") {let grey=UInt8((Int(color[0])+Int(color[1])+Int(color[2]))/3);color=[grey,grey,grey,255]}
  if !connections.isEmpty {
   let edge = (x<2 && connections.contains{$0.2==0}) || (x>45 && connections.contains{$0.2==48}) || (y<2 && connections.contains{$0.1==0}) || (y>45 && connections.contains{$0.1==48})
   if edge {
    let lateral = (x<2 || x>45) ? y: x
    let shade = min(lateral-14,34-lateral)
    color = shade<=1 ? [28,64,43,255] : (shade<=4 ? [73,139,78,255] : [53,119,64,255])
   }
  }
  color[3]=255
  let at=((row*tile+y)*aw+col*tile+x)*4
  for c in 0..<4 {atlas[at+c]=color[c]}
 } }
 frames[name] = ["rect":[col*tile,row*tile,tile,tile],"anchor":[24,24],"source_rect":[xmin,ymin,bw,bh]]
 report.append(["name":name,"source_opaque_pixels":largest.count,"source_rect":[xmin,ymin,bw,bh],"target_box":[dx,dy,dw,dh]])
}
try FileManager.default.createDirectory(atPath:output,withIntermediateDirectories:true)
func savePNG(_ bytes:[UInt8],_ w:Int,_ h:Int,_ path:String) {
 let provider=CGDataProvider(data:Data(bytes) as CFData)!
 let img=CGImage(width:w,height:h,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGBitmapInfo(rawValue:CGImageAlphaInfo.premultipliedLast.rawValue),provider:provider,decode:nil,shouldInterpolate:false,intent:.defaultIntent)!
 let dest=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
 CGImageDestinationAddImage(dest,img,nil);precondition(CGImageDestinationFinalize(dest))
}
savePNG(atlas,aw,ah,output+"/charlie-atlas.png")
let manifest:[String:Any]=["schema_version":1,"cell_size":tile,"image":"charlie-atlas.png","frames":frames,"status":"pilot_art_review_required","source":input,"geometry":["body_width":21,"head_length":39,"head_width":30,"wave_amplitude":3]]
try JSONSerialization.data(withJSONObject:manifest,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:output+"/charlie-atlas.json"))
try JSONSerialization.data(withJSONObject:report,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:output+"/packing-report.json"))
print("Packed \(names.count) frames: \(aw)x\(ah), T=\(tile), anchors24,24. Art/joins still need visual review.")

// Verify the actual exported alpha and joint geometry, not only metadata.
var checks = [String:Any]()
func alpha(_ index:Int,_ x:Int,_ y:Int)->UInt8 {return atlas[(((index/columns*tile+y)*aw)+(index%columns*tile+x))*4+3]}
for (i,name) in names.enumerated() {
 var count=0
 for y in 0..<tile {for x in 0..<tile {if alpha(i,x,y)>0 {count+=1}}}
 precondition(count>0 && count<tile*tile,"Empty/opaque frame: \(name)")
 let required:[String:[String]]=["body_h":["w","e"],"body_v":["n","s"],"corner_ne":["n","e"],"corner_nw":["n","w"],"corner_se":["s","e"],"corner_sw":["s","w"]]
 for side in required[name] ?? [] {
  var positions=[Int]()
  for q in 0..<tile {
   let x=side=="n" || side=="s" ? q : (side=="w" ? 0:47)
   let y=side=="n" ? 0 : (side=="s" ? 47:q)
   if alpha(i,x,y)>0 {positions.append(q)}
  }
  precondition(positions==Array(14...34),"Invalid attachment port: \(name)/\(side)")
 }
 checks[name] = ["opaque_pixels":count,"transparent":true,"ports_checked":(required[name] ?? []).count]
}
try JSONSerialization.data(withJSONObject:["cell_size":tile,"frame_count":names.count,"checks":checks,"visual_review_required":true],options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:output+"/validation.json"))
var zoomed=[UInt8](repeating:0,count:aw*4*ah*4*4)
for y in 0..<ah*4 {for x in 0..<aw*4 {for c in 0..<4 {zoomed[(y*aw*4+x)*4+c]=atlas[((y/4)*aw+x/4)*4+c]}}}
savePNG(zoomed,aw*4,ah*4,output+"/charlie-atlas-preview.png")
print("PASS: 34 non-empty transparent frames; 12 matching centered 21px body ports.")
