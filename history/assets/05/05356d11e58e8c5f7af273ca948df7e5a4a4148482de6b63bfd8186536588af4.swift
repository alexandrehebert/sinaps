// Asset export only: preserve the generated drawing, fit uniformly, keep alpha.
// Run from epsilon/: swift tools/pack_biome_food.swift <biome_id> [v1|v2|...]
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CoreText

guard (2...3).contains(CommandLine.arguments.count) else { fatalError("Usage: swift tools/pack_biome_food.swift <biome_id> [v1|v2|...] (from epsilon/)") }
let biomeID = CommandLine.arguments[1]
let version = CommandLine.arguments.count == 3 ? CommandLine.arguments[2] : "v1"
precondition(version.range(of: "^v[1-9][0-9]*$", options: .regularExpression) != nil, "Invalid version")
let catalogueData = try Data(contentsOf:URL(fileURLWithPath:"data/design/food-catalogue.json"))
let catalogue = try JSONSerialization.jsonObject(with:catalogueData) as! [String:Any]
let biomes = catalogue["biomes"] as! [[String:Any]]
guard let biome = biomes.first(where:{$0["id"] as? String == biomeID}) else {fatalError("Unknown biome: \(biomeID)")}
let foods = biome["foods"] as! [[String:Any]]
precondition(foods.count == 8,"Expected exactly eight catalogue entries")
let ids = foods.map{$0["id"] as! String}
let labels = foods.map{$0["name"] as! String}
let biomeName = biome["name"] as! String
let input = "art/source/round-09-biome-food/\(biomeID)/source-\(version).png"
let output = "art/exports/\(biomeID)-food-\(version)"
let preview = "art/previews/round-09-biome-food/\(biomeID)/food-check-\(version).png"
try FileManager.default.createDirectory(atPath:"art/previews/round-09-biome-food/\(biomeID)",withIntermediateDirectories:true)
let tile = 48, limit = 28
func read(_ path: String) -> CGImage {
 guard let s = CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil), let im = CGImageSourceCreateImageAtIndex(s,0,nil) else {fatalError("Missing image: \(path)")}; return im
}
func save(_ image: CGImage, _ path: String) {
 let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
 CGImageDestinationAddImage(d,image,nil); precondition(CGImageDestinationFinalize(d))
}
func makeImage(_ data: [UInt8], _ w: Int, _ h: Int) -> CGImage {
 CGImage(width:w,height:h,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGBitmapInfo(rawValue:CGImageAlphaInfo.premultipliedLast.rawValue),provider:CGDataProvider(data:Data(data) as CFData)!,decode:nil,shouldInterpolate:false,intent:.defaultIntent)!
}
let source = read(input), w = source.width, h = source.height
var pixels = [UInt8](repeating:0,count:w*h*4)
pixels.withUnsafeMutableBytes { p in
 let c = CGContext(data:p.baseAddress,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
 c.draw(source,in:CGRect(x:0,y:0,width:w,height:h))
}
try FileManager.default.createDirectory(atPath:output,withIntermediateDirectories:true)
var packed = [UInt8](repeating:0,count:192*96*4)
var frames = [String:Any](), checks = [[String:Any]]()
for i in 0..<8 {
 let x0=(i%4)*w/4, x1=(i%4+1)*w/4, y0=(i/4)*h/2, y1=(i/4+1)*h/2
 var xs=[Int](), ys=[Int]()
 for y in y0..<y1 {for x in x0..<x1 {if pixels[(y*w+x)*4+3]>=32 {xs.append(x);ys.append(y)}}}
 precondition(!xs.isEmpty,"Empty food: \(ids[i])")
 precondition(xs.count < (x1-x0)*(y1-y0)*8/10,"Source cell is opaque; real transparency required: \(ids[i])")
 let minX=xs.min()!, maxX=xs.max()!, minY=ys.min()!, maxY=ys.max()!
 let bw=maxX-minX+1, bh=maxY-minY+1
 let factor=Double(limit)/Double(max(bw,bh))
 let dw=max(1,Int((Double(bw)*factor).rounded())), dh=max(1,Int((Double(bh)*factor).rounded()))
 let dx=(tile-dw)/2, dy=(tile-dh)/2
 var frame=[UInt8](repeating:0,count:tile*tile*4), count=0
 for y in 0..<dh {for x in 0..<dw {
  let sx=minX+min(bw-1,Int((Double(x)+0.5)*Double(bw)/Double(dw)))
  let sy=minY+min(bh-1,Int((Double(y)+0.5)*Double(bh)/Double(dh)))
  let src=(sy*w+sx)*4, dst=((dy+y)*tile+dx+x)*4
  for channel in 0..<4 {frame[dst+channel]=pixels[src+channel]}
  if frame[dst+3]>0 {count+=1}
 }}
 precondition(count>0 && count<tile*tile)
 // Every alpha pixel must fit within the centered 28 px envelope, shadow included.
 for y in 0..<tile {for x in 0..<tile {if frame[(y*tile+x)*4+3]>0 {
  precondition(x>=10 && x<38 && y>=10 && y<38)
 }}}
 save(makeImage(frame,tile,tile),output+"/"+ids[i]+".png")
 for y in 0..<tile {for x in 0..<tile {for channel in 0..<4 {
  packed[(((i/4*tile+y)*192)+(i%4*tile+x))*4+channel]=frame[(y*tile+x)*4+channel]
 }}}
 frames[ids[i]]=["rect":[i%4*tile,i/4*tile,tile,tile],"anchor":[24,24],"source_rect":[minX,minY,bw,bh],"image":ids[i]+".png","animation":"static_only","effect_id":"standard_growth"]
 checks.append(["id":ids[i],"source_rect":[minX,minY,bw,bh],"fitted_box":[dx,dy,dw,dh],"visible_pixels":count,"contained":true])
}
save(makeImage(packed,192,96),output+"/food-atlas.png")
let manifest:[String:Any] = ["schema_version":1,"biome_id":biomeID,"status":"static_export_art_review_pending","runtime_ready":false,"cell_size":48,"image":"food-atlas.png","source":input,"frames":frames]
try JSONSerialization.data(withJSONObject:manifest,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:output+"/food-atlas.json"))
try JSONSerialization.data(withJSONObject:["frame_count":8,"cell_size":48,"max_envelope":28,"checks":checks,"engine_review":"not_run","animations":"not_delivered"],options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:output+"/validation.json"))

// Deterministic contact sheet: artwork is copied from the exports, never redrawn.
let pw=1200, ph=940
let board=CGContext(data:nil,width:pw,height:ph,bitsPerComponent:8,bytesPerRow:pw*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
board.interpolationQuality = .none
func rect(_ x:Int,_ y:Int,_ width:Int,_ height:Int,_ color:CGColor) {
 board.setFillColor(color);board.fill(CGRect(x:x,y:ph-y-height,width:width,height:height))
}
func rgb(_ r:CGFloat,_ g:CGFloat,_ b:CGFloat)->CGColor {CGColor(red:r,green:g,blue:b,alpha:1)}
func text(_ message:String,_ x:Int,_ y:Int,_ size:CGFloat,_ color:CGColor) {
 let font=CTFontCreateWithName("Helvetica" as CFString,size,nil)
 let attrs:[NSAttributedString.Key:Any]=[NSAttributedString.Key(kCTFontAttributeName as String):font,NSAttributedString.Key(kCTForegroundColorAttributeName as String):color]
 let line=CTLineCreateWithAttributedString(NSAttributedString(string:message,attributes:attrs))
 board.textMatrix = .identity;board.textPosition=CGPoint(x:x,y:ph-y);CTLineDraw(line,board)
}
func draw(_ im:CGImage,_ x:Int,_ y:Int,_ width:Int,_ height:Int) {board.draw(im,in:CGRect(x:x,y:ph-y-height,width:width,height:height))}
let bg=rgb(0.035,0.10,0.12), panel=rgb(0.065,0.16,0.18), ink=rgb(0.93,0.88,0.74), muted=rgb(0.58,0.72,0.72)
rect(0,0,pw,ph,bg)
text("SINAPS  /  \(biomeName.uppercased())",32,43,27,ink)
text("8 foods • static artwork for review",32,74,17,muted)
for i in 0..<8 {
 let x=24+(i%4)*294, y=98+(i/4)*255
 rect(x,y,276,238,panel)
 text(labels[i].replacingOccurrences(of:" — fantaisie",with:""),x+15,y+29,18,ink)
 let im=read(output+"/"+ids[i]+".png")
 // Enlarged texture, then exactly 48 px for the lower comparison.
 draw(im,x+42,y+38,192,192)
}
text("IN-GAME SCALE / 48 px cells • Charlie’s head at the same scale",32,646,19,ink)
let gx=120,gy=676
for row in 0..<4 {for col in 0..<20 {
 let color=(row+col)%2==0 ? rgb(0.12,0.24,0.28):rgb(0.14,0.27,0.30)
 rect(gx+col*48+1,gy+row*48+1,46,46,color)
}}
for i in 0..<8 {draw(read(output+"/"+ids[i]+".png"),gx+(2+i*2)*48,gy+48,48,48)}
let charlie=read("art/exports/pilot/charlie-atlas.png")
for (i,x) in [0,48,96,144].enumerated() {
 let head=charlie.cropping(to:CGRect(x:x,y:0,width:48,height:48))!
 draw(head,gx+(3+i*4)*48,gy+2*48,48,48)
}
text("Measurement grid. Final scenery, animation and Godot rendering are pending.",32,912,16,muted)
save(board.makeImage()!,preview)
print("PASS: 8 transparent 48×48 frames, aspect ratio preserved; all alpha inside 28×28 envelope. Static art review pending.")
