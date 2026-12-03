// Read-only actual image crops; native scale and nearest-neighbor detail.
import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers
let base="epsilon/art/previews/round-39-charlie-artwork/"
func read(_ path:String)->CGImage {let source=CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil)!;return CGImageSourceCreateImageAtIndex(source,0,nil)!}
let body=read("epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png").cropping(to:CGRect(x:66,y:0,width:249,height:56))!
let head=read("epsilon/art/exports/snake-rig-v7/e-closed.png").cropping(to:CGRect(x:51,y:54,width:64,height:43))!
let actual=read(base+"artwork-readback-artwork-v3-final3.png")
precondition(actual.width==354 && actual.height==42)
let currentHead=actual.cropping(to:CGRect(x:290,y:0,width:64,height:42))!
let w=760,h=478
let context=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
context.setFillColor(CGColor(red:0.07,green:0.11,blue:0.13,alpha:1));context.fill(CGRect(x:0,y:0,width:w,height:h));context.interpolationQuality = .none
func draw(_ image:CGImage,_ x:Int,_ top:Int,_ scale:Int=1){context.draw(image,in:CGRect(x:x,y:h-top-image.height*scale,width:image.width*scale,height:image.height*scale))}
func label(_ value:String,_ x:Int,_ top:Int,_ size:CGFloat=16){let attributes:[NSAttributedString.Key:Any]=[NSAttributedString.Key(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),NSAttributedString.Key(kCTForegroundColorAttributeName as String):CGColor(gray:0.92,alpha:1)];context.textPosition=CGPoint(x:x,y:h-top);CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:value,attributes:attributes)),context)}
label("ORIGINAL ARTWORK / BODY AT NATIVE SIZE",24,30);draw(body,24,40)
label("3D ARTWORK MAPPING / NATIVE GAME CAPTURE",24,130);draw(actual,24,145)
label("SOURCE HEAD / 3x",24,240);draw(head,24,255,3)
label("3D HEAD / 3x",350,240);draw(currentHead,350,255,3)
label("Actual source pixels; 3D projection changes their shape. All-angle likeness remains for review.",24,450,13)
let output=base+"reference-comparison-artwork-v3-final3.png";precondition(!FileManager.default.fileExists(atPath:output))
let target=CGImageDestinationCreateWithURL(URL(fileURLWithPath:output) as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(target,context.makeImage()!,nil);precondition(CGImageDestinationFinalize(target));print("PASS source/native panels at 1:1; head crops 3x nearest; no retouching")
