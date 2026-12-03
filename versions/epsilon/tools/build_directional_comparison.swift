// Compose existing artwork/captures at a common nominal grid step. No redraws,
// rotations, mirroring or non-uniform resizing are performed.
// Run from epsilon/: swift tools/build_directional_comparison.swift [options]
// --image LABEL PATH CELL_PX
// --panel LABEL PATH X Y WIDTH HEIGHT CELL_PX
// --out PATH (a new PNG; existing files are never overwritten)
// --reference-crop PATH (raw first gameplay crop only, no scaling; then exit)
// --no-baseline (omit the two default historical panels)
// --columns 1|2|3
// --zoom 1|2|3 (same display enlargement for every panel)
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CoreText

struct Panel {
 let label: String
 let path: String
 let crop: CGRect
 let cell: CGFloat
 let note: String
}
func read(_ path: String) -> CGImage {
 guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil),
       let image = CGImageSourceCreateImageAtIndex(source,0,nil) else { fatalError("Missing image: \(path)") }
 return image
}
func number(_ value: String) -> CGFloat {
 guard let result = Double(value), result.isFinite else { fatalError("Invalid number: \(value)") }
 return CGFloat(result)
}
var panels = [
 Panel(label:"FIRST CONCEPT / IN GAME",path:"art/previews/round-01/a-twilight-v1.png",crop:CGRect(x:1120,y:330,width:324,height:216),cell:36,note:"Estimated tile size ≈36 px · enlarged ×4/3"),
 Panel(label:"GODOT / ROUND 12",path:"art/previews/round-12-coordination/engine/coordination-start-v2.png",crop:CGRect(x:136,y:300,width:432,height:288),cell:48,note:"48 px tiles · native head, neck and body")
]
let args = Array(CommandLine.arguments.dropFirst())
var output = "art/previews/round-13-directional/audit/comparison-before-v1.png"
var requestedColumns = 3
var displayZoom = 1
var cursor = 0
while cursor < args.count {
 let flag = args[cursor]
 switch flag {
 case "--no-baseline":
  panels.removeAll();cursor += 1
 case "--columns":
  precondition(cursor+1 < args.count,"--columns 1|2|3")
  requestedColumns=Int(args[cursor+1]) ?? 0
  precondition((1...3).contains(requestedColumns));cursor += 2
 case "--zoom":
  precondition(cursor+1 < args.count,"--zoom 1|2|3")
  displayZoom=Int(args[cursor+1]) ?? 0
  precondition((1...3).contains(displayZoom));cursor += 2
 case "--reference-crop":
  precondition(cursor+1 < args.count,"--reference-crop NEW_PATH.png")
  let path=args[cursor+1]
  precondition(!FileManager.default.fileExists(atPath:path),"Refusing overwrite: \(path)")
  let first=panels[0],im=read(first.path)
  let crop=im.cropping(to:first.crop)!
  try FileManager.default.createDirectory(atPath:URL(fileURLWithPath:path).deletingLastPathComponent().path,withIntermediateDirectories:true)
  let destination=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
  CGImageDestinationAddImage(destination,crop,nil);precondition(CGImageDestinationFinalize(destination))
  print("PASS: raw gameplay reference crop \(crop.width)×\(crop.height), no scaling or redraw. \(path)")
  exit(0)
 case "--image":
  precondition(cursor+3 < args.count,"--image LABEL PATH CELL_PX")
  let im=read(args[cursor+2]),cell=number(args[cursor+3]);precondition(cell>0)
  panels.append(Panel(label:args[cursor+1],path:args[cursor+2],crop:CGRect(x:0,y:0,width:im.width,height:im.height),cell:cell,note:"Actual export · declared tile size \(Int(cell)) px"))
  cursor += 4
 case "--panel":
  precondition(cursor+7 < args.count,"--panel LABEL PATH X Y WIDTH HEIGHT CELL_PX")
  let values=args[(cursor+3)...(cursor+7)].map(number)
  precondition(values[2]>0 && values[3]>0 && values[4]>0)
  let note=args[cursor+2]=="art/previews/round-01/a-twilight-v1.png" ? "Concept · estimated tile size ≈36 px":"Actual capture · declared tile size \(Int(values[4])) px"
  panels.append(Panel(label:args[cursor+1],path:args[cursor+2],crop:CGRect(x:values[0],y:values[1],width:values[2],height:values[3]),cell:values[4],note:note))
  cursor += 8
 case "--out":
  precondition(cursor+1 < args.count,"--out NEW_PATH.png")
  output=args[cursor+1];cursor += 2
 default: fatalError("Unknown option: \(flag)")
 }
}
precondition(!FileManager.default.fileExists(atPath:output),"Refusing overwrite: \(output). Choose a new version.")
precondition(output.hasSuffix(".png"))
precondition(!panels.isEmpty,"At least one panel is required")
let columns=min(requestedColumns,panels.count),rows=(panels.count+columns-1)/columns
let panelWidth=464,panelHeight=378,width=columns*panelWidth+32,height=64+rows*panelHeight+48
let context=CGContext(data:nil,width:width,height:height,bitsPerComponent:8,bytesPerRow:width*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
context.interpolationQuality = .none
func color(_ r:CGFloat,_ g:CGFloat,_ b:CGFloat)->CGColor {CGColor(red:r,green:g,blue:b,alpha:1)}
func rect(_ x:Int,_ y:Int,_ w:Int,_ h:Int,_ fill:CGColor) {context.setFillColor(fill);context.fill(CGRect(x:x,y:height-y-h,width:w,height:h))}
func text(_ value:String,_ x:Int,_ y:Int,_ size:CGFloat,_ fill:CGColor) {
 let attributes:[NSAttributedString.Key:Any]=[NSAttributedString.Key(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),NSAttributedString.Key(kCTForegroundColorAttributeName as String):fill]
 context.textMatrix = .identity;context.textPosition=CGPoint(x:x,y:height-y)
 CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:value,attributes:attributes)),context)
}
let ink=color(0.95,0.9,0.77),muted=color(0.63,0.76,0.78)
rect(0,0,width,height,color(0.035,0.08,0.11))
text("SINAPS / ANATOMY AND DIRECTIONS — ACTUAL IMAGES",24,35,24,ink)
for (index,panel) in panels.enumerated() {
 let x=16+(index%columns)*panelWidth,y=64+(index/columns)*panelHeight
 rect(x,y,448,362,color(0.08,0.16,0.2))
 text(panel.label,x+10,y+27,17,ink);text(panel.note + (displayZoom==1 ? "":" · shared detail ×\(displayZoom)"),x+10,y+50,13,muted)
 let im=read(panel.path)
 precondition(CGRect(x:0,y:0,width:im.width,height:im.height).contains(panel.crop),"Crop outside image: \(panel.path)")
 let factor=48.0/panel.cell*CGFloat(displayZoom),w=panel.crop.width*factor,h=panel.crop.height*factor
 precondition(w<=432.1 && h<=288.1,"Crop/image too large at nominal T48. Use a crop of at most 9×6 cells: \(panel.path)")
 let crop=im.cropping(to:panel.crop)!
 context.draw(crop,in:CGRect(x:CGFloat(x)+8+(432-w)/2,y:CGFloat(height)-CGFloat(y)-60-(288-h)/2-h,width:w,height:h))
}
text("Concept spacing is estimated. Exports and captures use declared spacing. Images retain their original orientation and artwork. Art review is pending.",24,height-20,13,muted)
try FileManager.default.createDirectory(atPath:URL(fileURLWithPath:output).deletingLastPathComponent().path,withIntermediateDirectories:true)
let destination=CGImageDestinationCreateWithURL(URL(fileURLWithPath:output) as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(destination,context.makeImage()!,nil);precondition(CGImageDestinationFinalize(destination))
print("PASS: \(panels.count) actual image panels, common nominal T48 at display zoom×\(displayZoom), uniform scaling only. \(output) \(width)×\(height).")
