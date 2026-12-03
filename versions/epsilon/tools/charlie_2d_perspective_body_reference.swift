// Exact approved body crop, enlarged without repainting, for neck material match.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let path="epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png"
let source=CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil)!
let image=CGImageSourceCreateImageAtIndex(source,0,nil)!.cropping(to:CGRect(x:66,y:15,width:249,height:30))!
let w=996,h=120
let c=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
c.interpolationQuality = .none;c.draw(image,in:CGRect(x:0,y:0,width:w,height:h))
let output="epsilon/art/sources/charlie-2d-perspective-v2/body-style-reference-v1.png"
precondition(!FileManager.default.fileExists(atPath:output))
let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:output) as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(d,c.makeImage()!,nil);precondition(CGImageDestinationFinalize(d));print("PASS exact approved body green-scales/cream crop4x nearest")
