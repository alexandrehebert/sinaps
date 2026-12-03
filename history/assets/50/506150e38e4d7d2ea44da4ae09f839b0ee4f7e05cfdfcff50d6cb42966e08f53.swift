import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

// Depuis epsilon/ : swift art/previews/round-16-arena/audit/assemble_comparison.swift

func readPNG(_ path: String) -> CGImage {
    let url = URL(fileURLWithPath: path)
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        fatalError("Cannot read image : \(path)")
    }
    return image
}

let original = readPNG("art/previews/round-14-arena/audit/original-arena-v1.png")
let previous = readPNG("art/previews/round-15-arena/engine/arena-clean-v1.png")
let current = readPNG("art/previews/round-16-arena/engine/arena-clean-v1.png")
let output = "art/previews/round-16-arena/audit/arena-comparison-v1.png"
let nominalScale = 48.0 / 36.0
let referenceWidth = CGFloat(original.width) * nominalScale
let referenceHeight = CGFloat(original.height) * nominalScale
let nativeWidth = CGFloat(current.width)
let nativeHeight = CGFloat(current.height)

precondition(current.width == previous.width && current.height == previous.height,
             "Les cadrages natifs doivent correspondre")

let margin: CGFloat = 20
let top: CGFloat = 57
let width = Int(ceil(referenceWidth) + 2 * nativeWidth + 4 * margin)
let height = Int(top + max(ceil(referenceHeight), nativeHeight) + margin)
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                        bytesPerRow: 0, space: colorSpace,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
context.interpolationQuality = .none
context.setFillColor(CGColor(red: 0.09, green: 0.065, blue: 0.13, alpha: 1))
context.fill(CGRect(x: 0, y: 0, width: width, height: height))
let labelStyle: [NSAttributedString.Key: Any] = [
    NSAttributedString.Key(kCTFontAttributeName as String): CTFontCreateWithName("Helvetica" as CFString, 19, nil),
    NSAttributedString.Key(kCTForegroundColorAttributeName as String):
        CGColor(red: 0.96, green: 0.87, blue: 0.74, alpha: 1)
]

func draw(_ image: CGImage, label: String, x: CGFloat, panelWidth: CGFloat, panelHeight: CGFloat) {
    context.textPosition = CGPoint(x: x, y: CGFloat(height) - 34)
    CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string: label, attributes: labelStyle)), context)
    context.draw(image, in: CGRect(x: x, y: CGFloat(height) - top - panelHeight,
                                  width: panelWidth, height: panelHeight))
}

let previousX = ceil(referenceWidth) + margin * 2
draw(original, label: "Original illustration · estimated 36 px cells shown at 48 px",
     x: margin, panelWidth: referenceWidth, panelHeight: referenceHeight)
draw(previous, label: "Round 15 · native Godot capture at 48 px per cell",
     x: previousX, panelWidth: nativeWidth, panelHeight: nativeHeight)
draw(current, label: "Round 16 · native Godot capture at 48 px per cell",
     x: previousX + nativeWidth + margin, panelWidth: nativeWidth, panelHeight: nativeHeight)

let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: output) as CFURL,
                                                  UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
precondition(CGImageDestinationFinalize(destination), "Failed to write PNG")
print("\(output) · \(width) × \(height) px")
