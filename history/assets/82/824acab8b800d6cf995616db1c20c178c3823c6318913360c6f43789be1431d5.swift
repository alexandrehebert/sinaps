import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

// Depuis epsilon/ : swift -module-cache-path /tmp/sinaps-swift-cache
//   art/previews/round-14-arena/audit/assemble_comparison.swift CAPTURE X Y WIDTH HEIGHT OUTPUT
let arguments = Array(CommandLine.arguments.dropFirst())
precondition(arguments.count == 6, "Usage: CAPTURE X Y WIDTH HEIGHT OUTPUT.png")
let coordinates = arguments[1...4].compactMap(Int.init)
precondition(coordinates.count == 4 && coordinates[0] >= 0 && coordinates[1] >= 0
             && coordinates[2] > 0 && coordinates[3] > 0, "Recadrage invalide")
let captureBounds = CGRect(x: coordinates[0], y: coordinates[1], width: coordinates[2], height: coordinates[3])
let output = arguments[5]
precondition(output.hasSuffix(".png") && !FileManager.default.fileExists(atPath: output),
             "Choose a new PNG output path")

func read(_ path: String) -> CGImage {
    let url = URL(fileURLWithPath: path)
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        fatalError("Cannot read image : \(path)")
    }
    return image
}

let original = read("art/previews/round-14-arena/audit/original-arena-v1.png")
let capture = read(arguments[0])
precondition(CGRect(x: 0, y: 0, width: capture.width, height: capture.height).contains(captureBounds),
             "Crop extends beyond the capture")
let native = capture.cropping(to: captureBounds)!
let scale = 48.0 / 36.0
let referenceWidth = CGFloat(original.width) * scale
let referenceHeight = CGFloat(original.height) * scale
let margin: CGFloat = 20
let top: CGFloat = 57
let width = Int(ceil(referenceWidth)) + native.width + Int(margin * 3)
let height = Int(top + max(ceil(referenceHeight), CGFloat(native.height)) + margin)
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                        bytesPerRow: 0, space: colorSpace,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
context.interpolationQuality = .none
context.setFillColor(CGColor(red: 0.09, green: 0.065, blue: 0.13, alpha: 1))
context.fill(CGRect(x: 0, y: 0, width: width, height: height))

func draw(_ image: CGImage, label: String, x: CGFloat, panelWidth: CGFloat, panelHeight: CGFloat) {
    let attributes: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(kCTFontAttributeName as String): CTFontCreateWithName("Helvetica" as CFString, 19, nil),
        NSAttributedString.Key(kCTForegroundColorAttributeName as String):
            CGColor(red: 0.96, green: 0.87, blue: 0.74, alpha: 1)
    ]
    context.textPosition = CGPoint(x: x, y: CGFloat(height) - 34)
    CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string: label, attributes: attributes)), context)
    context.draw(image, in: CGRect(x: x, y: CGFloat(height) - top - panelHeight,
                                  width: panelWidth, height: panelHeight))
}

draw(original, label: "Original illustration · estimated 36 px cells scaled to 48 px",
     x: margin, panelWidth: referenceWidth, panelHeight: referenceHeight)
draw(native, label: "Twilight Forest · native Godot capture at 48 px per cell",
     x: ceil(referenceWidth) + margin * 2, panelWidth: CGFloat(native.width), panelHeight: CGFloat(native.height))

let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: output) as CFURL,
                                                  UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
precondition(CGImageDestinationFinalize(destination), "Failed to write PNG")
print("\(output) · \(width) × \(height) px")
