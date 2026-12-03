// Schematic layout only. Final character painting is produced with ImageGen.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let output = "epsilon/art/sources/charlie-2d-master-v1/"
let secondPass = CommandLine.arguments.contains("--v2")
let size = 320, count = secondPass ? 8 : 16, sheetSize = 1280
let cellHeight = secondPass ? 176 : 320
let sheetHeight = cellHeight * (count/4)
let revision = secondPass ? "v2" : "v1"
let yShift = secondPass ? 144.0 : 0.0
let straight = 196.0, radius = 48.0
let arcLength = Double.pi * radius / 2
func rail(_ d: Double) -> CGPoint {
    if d <= straight { return CGPoint(x: 24 + d, y: 276) }
    if d <= straight + arcLength {
        let a = (d-straight)/radius
        return CGPoint(x:220+radius*sin(a),y:228+radius*cos(a))
    }
    return CGPoint(x:268,y:228-(d-straight-arcLength))
}
func tangent(_ d: Double) -> Double {
    return -min(max((d-straight)/radius,0),Double.pi/2)
}
let context = CGContext(data:nil,width:sheetSize,height:sheetHeight,bitsPerComponent:8,bytesPerRow:sheetSize*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
context.translateBy(x:0,y:CGFloat(sheetHeight));context.scaleBy(x:1,y:-1)
var frames = [[String:Any]]()
for i in 0..<count {
    let headD = secondPass ? 184+Double(i)*13 : 170+Double(i)*18
    let tailD = headD-170
    context.saveGState()
    context.translateBy(x:CGFloat((i%4)*size),y:CGFloat((i/4)*cellHeight))
    context.setFillColor(CGColor(red:0.12,green:0.10,blue:0.16,alpha:1))
    context.fill(CGRect(x:0,y:0,width:size,height:cellHeight))
    context.setStrokeColor(CGColor(red:0.36,green:0.33,blue:0.40,alpha:1))
    context.setLineWidth(1)
    context.stroke(CGRect(x:0.5,y:0.5,width:319,height:Double(cellHeight-1)))
    context.translateBy(x:0,y:-yShift)
    let p = CGMutablePath()
    for s in 0...170 {
        let q = rail(tailD+Double(s))
        if s == 0 {p.move(to:q)} else {p.addLine(to:q)}
    }
    context.addPath(p);context.setStrokeColor(CGColor(gray:0.55,alpha:1));context.setLineWidth(30);context.setLineCap(.round);context.strokePath()
    // Tail taper is a guide, not final artwork.
    for s in 0...28 {
        let q = rail(tailD+Double(s))
        let r = max(1,Double(s)*15/28)
        context.setFillColor(CGColor(gray:0.55,alpha:1));context.fillEllipse(in:CGRect(x:q.x-r,y:q.y-r,width:2*r,height:2*r))
    }
    let anchor = rail(headD)
    context.translateBy(x:anchor.x,y:anchor.y);context.rotate(by:tangent(headD))
    context.setFillColor(CGColor(gray:0.78,alpha:1));context.fillEllipse(in:CGRect(x:-10,y:-25,width:64,height:43))
    context.setFillColor(CGColor(red:1,green:0.7,blue:0.2,alpha:1));context.fillEllipse(in:CGRect(x:28,y:-16,width:8,height:8))
    context.restoreGState()
    let tail = rail(tailD)
    frames.append(["index":i,"travel_px":Double(i)*(secondPass ? 13 : 18),"head_rail_distance":headD,"tail_rail_distance":tailD,"head_anchor":[anchor.x,anchor.y-yShift],"tail_tip":[tail.x,tail.y-yShift],"heading_degrees":tangent(headD)*180/Double.pi])
}
precondition(!FileManager.default.fileExists(atPath:output+"layout-guide-"+revision+".png"))
let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath:output+"layout-guide-"+revision+".png") as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(destination,context.makeImage()!,nil);precondition(CGImageDestinationFinalize(destination))
let metadata:[String:Any] = ["frame_size":[320,cellHeight],"grid":[4,count/4],"fps":12,"frame_spacing_px":secondPass ? 13 : 18,"rail":["start":[24,276-yShift],"corner_start":[220,276-yShift],"radius":48,"corner_end":[268,228-yShift],"body_length_px":170],"frames":frames,"note":"Schematic guide only; gray ellipses do not prescribe final head silhouette or camera projection." ]
try! JSONSerialization.data(withJSONObject:metadata,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:output+"layout-guide-"+revision+".json"))
print("PASS \(count) complete-snake guide poses, 4x\(count/4), native 320x\(cellHeight) cells")
