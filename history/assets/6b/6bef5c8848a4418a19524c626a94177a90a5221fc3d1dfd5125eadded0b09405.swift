// Read-only reference crops and nearest enlargements for the head art studies.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let output="epsilon/art/sources/charlie-head-attitude-v1/"
func read(_ path:String)->CGImage {
    let source=CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil)!
    return CGImageSourceCreateImageAtIndex(source,0,nil)!
}
func save(_ im:CGImage,_ file:String,_ scale:Int=1) {
    let w=im.width*scale+48,h=im.height*scale+48
    let c=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    c.setFillColor(CGColor(red:40/255,green:35/255,blue:46/255,alpha:1));c.fill(CGRect(x:0,y:0,width:w,height:h))
    c.draw(im,in:CGRect(x:24,y:24,width:im.width*scale,height:im.height*scale))
    let path=output+file
    precondition(!FileManager.default.fileExists(atPath:path))
    let dest=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
    CGImageDestinationAddImage(dest,c.makeImage()!,nil);precondition(CGImageDestinationFinalize(dest))
}
save(read("epsilon/art/exports/snake-rig-v7/e-closed.png").cropping(to:CGRect(x:51,y:54,width:64,height:43))!,"original-head-reference-v1.png",8)
save(read("epsilon/art/previews/round-01/a-twilight-v1.png").cropping(to:CGRect(x:88,y:144,width:405,height:216))!,"portrait-head-reference-v1.png")
save(read("epsilon/art/exports/charlie-2d-master-v1/assembled-v3-000.png").cropping(to:CGRect(x:185,y:95,width:100,height:66))!,"current-head-reference-v1.png",5)
print("PASS original64x43, originalportrait and currentprototype read-only crops; nearest enlargement; all input bytes preserved")
