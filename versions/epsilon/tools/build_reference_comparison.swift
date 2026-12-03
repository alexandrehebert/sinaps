// Read-only crops and uniform scaling of real images; no artwork is drawn.
// From epsilon/:
// swift tools/build_reference_comparison.swift
// swift tools/build_reference_comparison.swift <new_capture> <x> <y> <width> <height> [cell_px]
// The optional crop must be chosen from the actual new capture, not guessed.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CoreText

struct Panel {
 let title: String
 let subtitle: String
 let path: String
 let crop: CGRect
 let cell: CGFloat
}
func read(_ path: String) -> CGImage {
 guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil),
       let image = CGImageSourceCreateImageAtIndex(source,0,nil) else { fatalError("Missing image: \(path)") }
 return image
}
var panels = [
 Panel(title:"FIRST CONCEPT / IN GAME", subtitle:"Estimated cell size ≈36 px · scaled ×4/3",path:"art/previews/round-01/a-twilight-v1.png",crop:CGRect(x:1120,y:330,width:324,height:216),cell:36),
 Panel(title:"GODOT / ANCIEN PILOTE", subtitle:"Case 48 px connue · pixels natifs ×1",path:"art/previews/round-10-interface/engine/charlie-ice-review-v1.png",crop:CGRect(x:432,y:370,width:432,height:288),cell:48)
]
if CommandLine.arguments.count > 1 {
 precondition((6...7).contains(CommandLine.arguments.count),"Usage: <capture> <x> <y> <width> <height> [cell_px]")
 let values = CommandLine.arguments[2...5].map { CGFloat(Double($0)!) }
 let cell = CommandLine.arguments.count == 7 ? CGFloat(Double(CommandLine.arguments[6])!) : 48
 precondition(values[2] > 0 && values[3] > 0 && cell > 0)
 panels.append(Panel(title:"GODOT / NEW REFERENCE",subtitle:"Declared cell size \(Int(cell)) px · uniform scale",path:CommandLine.arguments[1],crop:CGRect(x:values[0],y:values[1],width:values[2],height:values[3]),cell:cell))
}
let panelWidth = 464, height = 445, width = panels.count * panelWidth + 32
let context = CGContext(data:nil,width:width,height:height,bitsPerComponent:8,bytesPerRow:width*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
context.interpolationQuality = .none
func color(_ r:CGFloat,_ g:CGFloat,_ b:CGFloat) -> CGColor {CGColor(red:r,green:g,blue:b,alpha:1)}
func box(_ rect: CGRect,_ fill: CGColor) {
 context.setFillColor(fill)
 context.fill(CGRect(x:rect.minX,y:CGFloat(height)-rect.maxY,width:rect.width,height:rect.height))
}
func text(_ value: String,_ x:Int,_ y:Int,_ size:CGFloat,_ fill:CGColor) {
 let attrs:[NSAttributedString.Key:Any] = [NSAttributedString.Key(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),NSAttributedString.Key(kCTForegroundColorAttributeName as String):fill]
 context.textMatrix = .identity
 context.textPosition = CGPoint(x:x,y:height-y)
 CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:value,attributes:attrs)),context)
}
let ink = color(0.94,0.88,0.75), muted = color(0.65,0.75,0.77)
box(CGRect(x:0,y:0,width:width,height:height),color(0.04,0.09,0.12))
text("SINAPS / visible sprite comparison",24,32,23,ink)
for (index,panel) in panels.enumerated() {
 let x = 16 + index * panelWidth
 box(CGRect(x:x,y:52,width:448,height:354),color(0.08,0.16,0.20))
 text(panel.title,x+10,77,17,ink)
 text(panel.subtitle,x+10,102,13,muted)
 let image = read(panel.path)
 precondition(CGRect(x:0,y:0,width:image.width,height:image.height).contains(panel.crop),"Crop outside image: \(panel.path)")
 let crop = image.cropping(to:panel.crop)!
 // Compare terrain + snake together, at a common nominal 48 px per grid cell.
 // Never resize Charlie independently from its terrain.
 let factor = 48.0 / panel.cell
 let w = CGFloat(crop.width) * factor, h = CGFloat(crop.height) * factor
 precondition(w <= 432.1 && h <= 288.1,"Choose a crop ≤9×6 logical cells so it fits at 48px/cell")
 let top = 112.0 + (288.0-h)/2
 let left = CGFloat(x)+8+(432.0-w)/2
 context.draw(crop,in:CGRect(x:left,y:CGFloat(height)-top-h,width:w,height:h))
}
text("Concept grid is approximate and its geometry is unverified. Captures show actual rendering. Art approval is separate.",24,432,13,muted)
var captureVersion = "1"
if panels.count == 3 {
 let name = URL(fileURLWithPath:panels[2].path).lastPathComponent
 if let range = name.range(of:"-v[0-9]+\\.png$",options:.regularExpression) {
  captureVersion = String(name[range]).replacingOccurrences(of:"-v",with:"").replacingOccurrences(of:".png",with:"")
 }
}
let output = "art/previews/round-11-reference/comparison/" + (panels.count == 2 ? "avant-reference-v1.png" : "reference-comparison-v\(captureVersion).png")
try FileManager.default.createDirectory(atPath:URL(fileURLWithPath:output).deletingLastPathComponent().path,withIntermediateDirectories:true)
let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath:output) as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(destination,context.makeImage()!,nil)
precondition(CGImageDestinationFinalize(destination))
print("PASS: \(panels.count) actual image crops; uniform per-panel scale, no new art. Saved \(output) (\(width)×\(height)).")
