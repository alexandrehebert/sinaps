// Calibrated reference layout, not generated artwork. Existing source pixels stay unchanged.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let output="epsilon/art/sources/charlie-2d-perspective-v2/"
let old="epsilon/art/exports/snake-rig-v7/"
let size=192,cols=6,rows=4
func read(_ path:String)->CGImage {let s=CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil)!;return CGImageSourceCreateImageAtIndex(s,0,nil)!}
func save(_ im:CGImage,_ name:String) {
    let path=output+name;precondition(!FileManager.default.fileExists(atPath:path))
    let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
    CGImageDestinationAddImage(d,im,nil);precondition(CGImageDestinationFinalize(d))
}
let meta=try! JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:old+"manifest.json"))) as! [String:Any]
let views=meta["views"] as! [[String:Any]]
let c=CGContext(data:nil,width:size*cols,height:size*rows,bitsPerComponent:8,bytesPerRow:size*cols*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
c.interpolationQuality = .none
c.setFillColor(CGColor(red:40/255,green:35/255,blue:46/255,alpha:1));c.fill(CGRect(x:0,y:0,width:size*cols,height:size*rows))
var records=[[String:Any]]()
for i in 0..<24 {
    let angle=Double(i)*Double.pi/12,dx=cos(angle),dy=sin(angle)
    let view=views.min{abs(($0["angle"] as! Double)-angle)<abs(($1["angle"] as! Double)-angle)}!
    precondition(abs((view["angle"] as! Double)-angle)<0.001)
    let socket=view["socket"] as! [Double]
    let im=read(old+(view["closed"] as! String))
    let x=Double((i%cols)*size),top=Double((i/cols)*size)
    // Posterior presentation port is cell(96,96); short neck extends forward.
    c.saveGState();c.translateBy(x:x,y:Double(size*rows)-top)
    c.scaleBy(x:1,y:-1)
    c.setStrokeColor(CGColor(gray:0.58,alpha:1));c.setLineWidth(30);c.setLineCap(.butt)
    c.move(to:CGPoint(x:96,y:96));c.addLine(to:CGPoint(x:96+dx*42,y:96+dy*42));c.strokePath()
    c.saveGState()
    // CG image draw needs its own vertical flip in top-down coordinates.
    let imageX=96+dx*24-(socket[0]+dx*8),imageY=96+dy*24-(socket[1]+dy*8)
    c.translateBy(x:imageX,y:imageY+Double(im.height));c.scaleBy(x:1,y:-1)
    c.draw(im,in:CGRect(x:0,y:0,width:im.width,height:im.height))
    c.restoreGState();c.restoreGState()
    records.append(["index":i,"angle":angle,"degrees":i*15,"old_view":view["id"]!,"port":[96,96],"nominal_width":30])
}
save(c.makeImage()!,"fixed-camera-guide-v1.png")
let json:[String:Any]=["cell_size":[192,192],"grid":[6,4],"angles":"clockwise from East in15degree steps;90South,180West,270North","views":records,"note":"Old painted yaw is reference only. Gray neck is a geometry guide; final master must draw skin/head/neck together." ]
try! JSONSerialization.data(withJSONObject:json,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:output+"fixed-camera-guide-v1.json"))
let east=read(old+"e-closed.png").cropping(to:CGRect(x:51,y:54,width:64,height:43))!
save(east,"approved-profile-v1.png")
let attempt=read("epsilon/art/sources/charlie-head-attitude-v1/attempt-c-v1.png")
save(attempt.cropping(to:CGRect(x:30,y:130,width:555,height:430))!,"attitude-profile-only-v1.png")
print("PASS24 actual prior yaw references, East/South/West/North and15degree intermediates; no bad pitch poses reused")
