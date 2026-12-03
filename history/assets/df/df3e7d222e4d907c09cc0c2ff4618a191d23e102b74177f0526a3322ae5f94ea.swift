// Run from epsilon/: swift art/source/round-17-arena/walls/compare_refinement.swift
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

let directory = "art/previews/round-17-arena"
let contactOnly = CommandLine.arguments.contains("--contact")
let beforePath = directory + (contactOnly ? "/engine-refined/wall-kit-v2.png" : "/engine/wall-kit-v1.png")
let afterPath = directory + (contactOnly ? "/engine-contact/wall-kit-v3.png" : "/engine-refined/wall-kit-v2.png")
let outputPath = directory + (contactOnly ? "/engine-contact/wall-kit-comparison-v3.png" : "/engine-refined/wall-kit-comparison-v2.png")

func read(_ path: String) -> CGImage {
    let url = URL(fileURLWithPath: path)
    guard let imageFile = CGImageSourceCreateWithURL(url as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(imageFile, 0, nil) else {
        fatalError("Cannot read capture : \(path)")
    }
    precondition(image.width == 1200 && image.height == 900)
    return image
}

let before = read(beforePath)
let after = read(afterPath)
let width = 1096
let height = 694
let cream = CGColor(red: 0.95, green: 0.86, blue: 0.73, alpha: 1)
let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                        bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
context.interpolationQuality = .none
context.setFillColor(CGColor(red: 0.13, green: 0.09, blue: 0.13, alpha: 1))
context.fill(CGRect(x: 0, y: 0, width: width, height: height))

func label(_ string: String, x: Int, y: Int, size: CGFloat) {
    let text = NSAttributedString(string: string, attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): CTFontCreateWithName("Helvetica" as CFString, size, nil),
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): cream,
    ])
    context.textPosition = CGPoint(x: x, y: height - y)
    CTLineDraw(CTLineCreateWithAttributedString(text), context)
}

let samples = [
    ("Coude gauche", CGRect(x: 800, y: 190, width: 124, height: 128)),
    ("Coude droit", CGRect(x: 800, y: 428, width: 124, height: 128)),
    ("Section 2 × 1", CGRect(x: 532, y: 190, width: 124, height: 81)),
    ("Bloc 1 × 1", CGRect(x: 264, y: 428, width: 124, height: 81)),
]

for (index, sample) in samples.enumerated() {
    let x = 16 + (index % 2) * 546
    let y = index < 2 ? 70 : 432
    label(sample.0, x: x, y: y, size: 22)
    for (column, source) in [before, after].enumerated() {
        let px = x + column * 260
        label(column == 0 ? "Previous" : "Retouched", x: px, y: y + 29, size: 17)
        let crop = source.cropping(to: sample.1)!
        let frame = CGRect(x: px, y: height - y - 42 - crop.height * 2,
                           width: crop.width * 2, height: crop.height * 2)
        context.draw(crop, in: frame)
    }
}

let title = contactOnly ? "Wall joins on the right edge · Godot at 2×" : "Twilight Forest · Godot captures at 2×"
label(title, x: 16, y: 31, size: 19)
let output = URL(fileURLWithPath: outputPath)
let destination = CGImageDestinationCreateWithURL(output as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
precondition(CGImageDestinationFinalize(destination))
print("Native comparison : \(outputPath)")
