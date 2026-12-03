// Run from epsilon/: swift art/previews/round-17-arena/actor-pixels/assemble.swift
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

let directory = "art/previews/round-17-arena/actor-pixels/"
func load(_ path: String) -> CGImage {
    let file = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(file, 0, nil)!
}

let original = load("art/previews/round-14-arena/audit/original-arena-v1.png")
let before = load(directory + "actors-before-v1.png")
let after = load(directory + "actors-pixel-v2.png")
let width = 1408
let height = 526
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                        space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
context.interpolationQuality = .none
context.setFillColor(CGColor(red: 0.13, green: 0.09, blue: 0.13, alpha: 1))
context.fill(CGRect(x: 0, y: 0, width: width, height: height))

let labels: [NSAttributedString.Key: Any] = [
    NSAttributedString.Key(kCTFontAttributeName as String): CTFontCreateWithName("Helvetica" as CFString, 20, nil),
    NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(red: 0.95, green: 0.86, blue: 0.74, alpha: 1)
]

func panel(_ image: CGImage, _ crop: CGRect, x: Int, y: Int, height panelHeight: Int, scale: CGFloat) {
    let detail = image.cropping(to: crop)!
    let left = CGFloat(x)
    let bottom = CGFloat(height - y - panelHeight)
    let size = CGSize(width: CGFloat(detail.width) * scale, height: CGFloat(detail.height) * scale)
    context.draw(detail, in: CGRect(origin: CGPoint(x: left, y: bottom), size: size))
}

let captions = ["Original illustration", "Godot · previous render", "Godot · texture and shadows"]
for (index, caption) in captions.enumerated() {
    let x = 16 + index * 464
    context.textPosition = CGPoint(x: x, y: height - 31)
    CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string: caption, attributes: labels)), context)
    if index == 0 {
        panel(original, CGRect(x: 285, y: 259, width: 168, height: 72), x: x, y: 46, height: 192, scale: 8.0 / 3.0)
        panel(original, CGRect(x: 358, y: 49, width: 168, height: 90), x: x, y: 255, height: 240, scale: 8.0 / 3.0)
    } else {
        let image = index == 1 ? before : after
        panel(image, CGRect(x: 342, y: 365, width: 224, height: 96), x: x, y: 46, height: 192, scale: 2)
        panel(image, CGRect(x: 105, y: 128, width: 224, height: 120), x: x, y: 255, height: 240, scale: 2)
    }
}

let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: directory + "actor-pixels-comparison-v2.png") as CFURL,
                                                  UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
precondition(CGImageDestinationFinalize(destination))
