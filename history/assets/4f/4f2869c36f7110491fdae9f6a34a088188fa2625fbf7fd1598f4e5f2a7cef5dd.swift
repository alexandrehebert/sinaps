import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let sourceDirectory = "art/source/round-17-arena/food/"
let exportDirectory = "art/exports/arena-review-v4/food/"
let sprites = ["blueberry", "rosehip", "slug_amber"]
let canvasSize = 56
let longestSide = 49
let alphaCutoff: UInt8 = 158
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue

func load(_ path: String) -> CGImage {
    let input = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(input, 0, nil)!
}

func canvas(width: Int, height: Int) -> CGContext {
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                            bytesPerRow: width * 4, space: colorSpace, bitmapInfo: bitmapInfo)!
    context.interpolationQuality = .none
    return context
}

func bounds(_ context: CGContext) -> CGRect? {
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
    var left = context.width
    var top = context.height
    var right = -1
    var bottom = -1
    for y in 0..<context.height {
        for x in 0..<context.width where bytes[y * context.bytesPerRow + x * 4 + 3] >= alphaCutoff {
            left = min(left, x)
            top = min(top, y)
            right = max(right, x)
            bottom = max(bottom, y)
        }
    }
    guard right >= left && bottom >= top else { return nil }
    return CGRect(x: left, y: top, width: right - left + 1, height: bottom - top + 1)
}

func normalizeAlpha(_ context: CGContext) {
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
    for index in stride(from: 0, to: context.height * context.bytesPerRow, by: 4) {
        let alpha = bytes[index + 3]
        if alpha == 255 { continue }
        if alpha < alphaCutoff {
            for channel in 0..<4 { bytes[index + channel] = 0 }
        } else {
            for channel in 0..<3 {
                bytes[index + channel] = UInt8(clamping: Int(bytes[index + channel]) * 255 / Int(alpha))
            }
            bytes[index + 3] = 255
        }
    }
}

let sheet = load(sourceDirectory + "food-master-v2.png")
precondition(sheet.width == sheet.height * sprites.count)
for (index, sprite) in sprites.enumerated() {
    let size = sheet.height
    let swatch = sheet.cropping(to: CGRect(x: index * size, y: 0, width: size, height: size))!
    let section = canvas(width: size, height: size)
    section.draw(swatch, in: CGRect(x: 0, y: 0, width: size, height: size))
    let sourceRect = bounds(section)!
    let art = swatch.cropping(to: sourceRect)!
    let factor = Double(longestSide) / Double(max(art.width, art.height))
    let width = Int((Double(art.width) * factor).rounded())
    let height = Int((Double(art.height) * factor).rounded())
    let output = canvas(width: canvasSize, height: canvasSize)
    output.draw(art, in: CGRect(x: (canvasSize - width) / 2, y: (canvasSize - height) / 2, width: width, height: height))
    normalizeAlpha(output)
    let image = output.makeImage()!
    guard let written = bounds(output) else { fatalError("Missing \(sprite) silhouette") }
    precondition(max(written.width, written.height) == Double(longestSide), "Incorrect extent for \(sprite)")
    precondition(CGRect(x: 2, y: 2, width: canvasSize - 4, height: canvasSize - 4).contains(written))
    let path = exportDirectory + sprite + "-v2.png"
    let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, nil)
    precondition(CGImageDestinationFinalize(destination))
    print("PASS \(sprite) · \(image.width)×\(image.height) · \(written)")
}
