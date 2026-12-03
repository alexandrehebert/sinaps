// Read exported PNG pixels and metadata, independent of the packing buffers.
// Run from epsilon/: swift tools/validate_food_exports.swift
import Foundation
import CoreGraphics
import ImageIO

func object(_ path:String)throws->[String:Any] {try JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:path))) as! [String:Any]}
let catalogue=try object("data/design/food-catalogue.json")
let biomes=catalogue["biomes"] as! [[String:Any]]
var count=0,seen=Set<String>()
for biome in biomes {
 let id=biome["id"] as! String
 let foods=biome["foods"] as! [[String:Any]]
 let references=foods.map{($0["static_export"] as! [String:Any])["manifest"] as! String}
 precondition(Set(references).count==1,"A biome must use one coherent atlas")
 let manifestPath=references[0]
 let directory=URL(fileURLWithPath:manifestPath).deletingLastPathComponent().path
 let manifest=try object(manifestPath)
 precondition(manifest["cell_size"] as? Int==48)
 let frames=manifest["frames"] as! [String:[String:Any]]
 precondition(foods.count==8 && frames.count==8)
 precondition(Set(frames.keys)==Set(foods.map{$0["id"] as! String}))
 let atlasURL=URL(fileURLWithPath:directory+"/"+(manifest["image"] as! String))
 guard let atlasSource=CGImageSourceCreateWithURL(atlasURL as CFURL,nil),let atlas=CGImageSourceCreateImageAtIndex(atlasSource,0,nil) else {fatalError("Missing atlas for \(id)")}
 precondition(atlas.width==192 && atlas.height==96)
 for food in foods {
  let key=food["id"] as! String
  precondition(seen.insert(key).inserted,"Duplicate food ID: \(key)")
  let frame=frames[key]!
  precondition(frame["anchor"] as? [Int]==[24,24])
  let region=frame["rect"] as! [Int]
  precondition(region.count==4 && region[2]==48 && region[3]==48 && region[0]>=0 && region[1]>=0 && region[0]+48<=192 && region[1]+48<=96)
  let path=directory+"/"+(frame["image"] as! String)
  guard let source=CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil),let image=CGImageSourceCreateImageAtIndex(source,0,nil) else {fatalError("Missing \(path)")}
  precondition(image.width==48 && image.height==48)
  var pixels=[UInt8](repeating:0,count:48*48*4)
  pixels.withUnsafeMutableBytes { b in
   let c=CGContext(data:b.baseAddress,width:48,height:48,bitsPerComponent:8,bytesPerRow:48*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
   c.draw(image,in:CGRect(x:0,y:0,width:48,height:48))
  }
  var opaque=0
  for y in 0..<48 {for x in 0..<48 {if pixels[(y*48+x)*4+3]>0 {
   opaque+=1;precondition(x>=10 && x<38 && y>=10 && y<38,"Envelope overflow: \(key)")
  }}}
  precondition(opaque>0 && opaque<48*48,"Empty/opaque food: \(key)")
  precondition(food["effect_id"] as? String=="standard_growth")
  count+=1
 }
 print("PASS \(id): 8 files, alpha envelope ≤28 px, anchors, regions and common effect. [\(manifestPath)]")
}
precondition(count==72)
print("PASS: 72 exported foods across 9 biomes. Art, animations and engine behavior require their own review.")
