// Inspect raw generation on the workshop matte; no source alteration.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let path=CommandLine.arguments[1],out=CommandLine.arguments[2]
let src=CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil)!
let im=CGImageSourceCreateImageAtIndex(src,0,nil)!
let c=CGContext(data:nil,width:im.width,height:im.height,bitsPerComponent:8,bytesPerRow:im.width*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
c.draw(im,in:CGRect(x:0,y:0,width:im.width,height:im.height))
let p=c.data!.assumingMemoryBound(to:UInt8.self)
var histogram=[Int](repeating:0,count:256),green=0,white=0
for i in 0..<im.width*im.height {
    histogram[Int(p[i*4+3])] += 1
    if p[i*4+3]>128 && p[i*4]>160 && p[i*4+1]>160 && p[i*4+2]>160 {white += 1}
    if p[i*4+3]>128 && p[i*4+1]>p[i*4] && p[i*4+1]>p[i*4+2] {green += 1}
}
print("dimensions \(im.width)x\(im.height), zero-alpha \(histogram[0]), alpha1..31 \(histogram[1..<32].reduce(0,+)), alpha32..127 \(histogram[32..<128].reduce(0,+)), alpha128..254 \(histogram[128..<255].reduce(0,+)), opaque \(histogram[255]), white \(white), green \(green)")
c.setFillColor(CGColor(red:0.157,green:0.137,blue:0.18,alpha:1));c.fill(CGRect(x:0,y:0,width:im.width,height:im.height));c.draw(im,in:CGRect(x:0,y:0,width:im.width,height:im.height))
precondition(!FileManager.default.fileExists(atPath:out))
let dst=CGImageDestinationCreateWithURL(URL(fileURLWithPath:out) as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(dst,c.makeImage()!,nil);precondition(CGImageDestinationFinalize(dst))
