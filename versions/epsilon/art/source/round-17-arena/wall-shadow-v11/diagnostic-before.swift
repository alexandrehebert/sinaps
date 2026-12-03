// From epsilon/: swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/wall-shadow-v11/diagnostic-before.swift
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let base="art/previews/round-17-arena/wall-shadow-v11/before/"
let c=CGContext(data:nil,width:1000,height:500,bitsPerComponent:8,bytesPerRow:4000,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
c.interpolationQuality = .none
for (row,name) in ["godot-pose-v10.png","godot-pose-no-shadows-v10.png"].enumerated(){
let src=CGImageSourceCreateWithURL(URL(fileURLWithPath:base+name) as CFURL,nil)!
let img=CGImageSourceCreateImageAtIndex(src,0,nil)!
for (col,rect) in [CGRect(x:462,y:88,width:250,height:88),CGRect(x:30,y:616,width:250,height:88)].enumerated(){
c.draw(img.cropping(to:rect)!,in:CGRect(x:col*500,y:(1-row)*250,width:500,height:176))
}
}
let dst=CGImageDestinationCreateWithURL(URL(fileURLWithPath:"art/previews/round-17-arena/wall-shadow-v11/diagnostic-before.png") as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(dst,c.makeImage()!,nil)
precondition(CGImageDestinationFinalize(dst))
