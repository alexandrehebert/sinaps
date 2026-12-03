// Contact sheet assembled from the delivered atlases; no new art is drawn.
// Run from epsilon/: swift tools/build_food_overview.swift
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CoreText

let root="art/previews/round-09-biome-food"
let version=CommandLine.arguments.count>1 ? CommandLine.arguments[1] : "v1"
precondition(version.range(of:"^v[1-9][0-9]*$",options:.regularExpression) != nil)
let data=try Data(contentsOf:URL(fileURLWithPath:"data/design/food-catalogue.json"))
let catalogue=try JSONSerialization.jsonObject(with:data) as! [String:Any]
let biomes=catalogue["biomes"] as! [[String:Any]]
precondition(biomes.count==9)
let width=1488,height=1000
let c=CGContext(data:nil,width:width,height:height,bitsPerComponent:8,bytesPerRow:width*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
c.interpolationQuality = .none
func color(_ r:CGFloat,_ g:CGFloat,_ b:CGFloat)->CGColor {CGColor(red:r,green:g,blue:b,alpha:1)}
func rect(_ x:Int,_ y:Int,_ w:Int,_ h:Int,_ fill:CGColor) {c.setFillColor(fill);c.fill(CGRect(x:x,y:height-y-h,width:w,height:h))}
func text(_ s:String,_ x:Int,_ y:Int,_ size:CGFloat,_ fill:CGColor) {
 let attr:[NSAttributedString.Key:Any]=[NSAttributedString.Key(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),NSAttributedString.Key(kCTForegroundColorAttributeName as String):fill]
 c.textMatrix = .identity;c.textPosition=CGPoint(x:x,y:height-y)
 CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:s,attributes:attr)),c)
}
let ink=color(0.94,0.88,0.74), muted=color(0.6,0.75,0.75)
rect(0,0,width,height,color(0.035,0.1,0.12))
text("SINAPS / 9 BIOMES · 72 FOODS",28,42,28,ink)
text("Initial static artwork · atlases enlarged ×2 without smoothing · art review in progress",28,74,18,muted)
for (i,b) in biomes.enumerated() {
 let name=b["name"] as! String
 let foods=b["foods"] as! [[String:Any]]
 let manifestPath=(foods[0]["static_export"] as! [String:Any])["manifest"] as! String
 let manifest=try JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:manifestPath))) as! [String:Any]
 let path=URL(fileURLWithPath:manifestPath).deletingLastPathComponent().appendingPathComponent(manifest["image"] as! String).path
 guard let s=CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil),let im=CGImageSourceCreateImageAtIndex(s,0,nil) else {fatalError("Missing atlas: \(path)")}
 precondition(im.width==192 && im.height==96)
 let x=24+(i%3)*488,y=102+(i/3)*284
 rect(x,y,464,268,color(0.065,0.16,0.18))
 text(name,x+18,y+30,22,ink)
 c.draw(im,in:CGRect(x:x+40,y:height-y-52-192,width:384,height:192))
}
text("+1 point and +1 cell. Godot lab checked. Animation and phone testing are pending. Includes exploratory biomes.",28,983,17,muted)
try FileManager.default.createDirectory(atPath:root,withIntermediateDirectories:true)
let dst=CGImageDestinationCreateWithURL(URL(fileURLWithPath:root+"/ensemble-biomes-\(version).png") as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(dst,c.makeImage()!,nil);precondition(CGImageDestinationFinalize(dst))
print("PASS: assembled 9 actual 192×96 atlases into overview PNG; source files unchanged.")
