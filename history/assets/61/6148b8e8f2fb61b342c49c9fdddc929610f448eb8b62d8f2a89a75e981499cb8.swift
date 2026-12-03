// Native-size evidence assembly only: left v1, right appearance v2; no retouching.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let root = "epsilon/art/previews/round-38-charlie-3d/"
let names = ["turn-final-v1.png", "turn-appearance-v2-final.png"]
let images = names.map { name -> CGImage in
 let source = CGImageSourceCreateWithURL(URL(fileURLWithPath:root+name) as CFURL,nil)!
 let image = CGImageSourceCreateImageAtIndex(source,0,nil)!
 precondition(image.width == 744 && image.height == 640)
 return image
}
let context = CGContext(data:nil,width:1488,height:640,bitsPerComponent:8,bytesPerRow:1488*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
context.interpolationQuality = .none
for (i,image) in images.enumerated() { context.draw(image,in:CGRect(x:i*744,y:0,width:744,height:640)) }
let output = root+"comparison-appearance-v2.png"
precondition(!FileManager.default.fileExists(atPath:output))
let target = CGImageDestinationCreateWithURL(URL(fileURLWithPath:output) as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(target,context.makeImage()!,nil)
precondition(CGImageDestinationFinalize(target))
print("PASS native 744x640 panels at 1:1 scale, left v1 / right v2: \(output)")
