// Run from epsilon/: swift tools/pack_forest_rim.swift
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let sourcePath = "art/previews/round-14-arena/audit/original-arena-v1.png"
let output = "art/exports/arena-review-v2"
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let alphaInfo = CGImageAlphaInfo.premultipliedLast.rawValue
let sourceFile = CGImageSourceCreateWithURL(URL(fileURLWithPath: sourcePath) as CFURL, nil)!
let source = CGImageSourceCreateImageAtIndex(sourceFile, 0, nil)!
precondition(source.width == 557 && source.height == 574)

let width = 744
let height = 764
let inner = CGRect(x: 36, y: 94, width: 672, height: 576)

// These breakpoints register the concept's painted joints to the exact scene bounds.
// The middle section is needed only for the horizontal stretches of the rim, and vice versa.
let sourceX = [0, 26, 530, source.width]
let sourceY = [0, 70, 503, source.height]
let outputX = [0, Int(inner.minX), Int(inner.maxX), width]
let outputY = [0, Int(inner.minY), Int(inner.maxY), height]

func coordinate(_ p: Int, from start: [Int], to end: [Int]) -> Int {
    let segment = (0..<start.count - 1).first { p < start[$0 + 1] }!
    let t = (Double(p - start[segment]) + 0.5) / Double(start[segment + 1] - start[segment])
    return end[segment] + Int(t * Double(end[segment + 1] - end[segment]))
}

func readPixels(_ image: CGImage) -> [UInt8] {
    var pixels = [UInt8](repeating: 0, count: image.width * image.height * 4)
    pixels.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: image.width, height: image.height,
                                bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                space: colorSpace, bitmapInfo: alphaInfo)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    }
    return pixels
}

let original = readPixels(source)
let sx = (0..<width).map { coordinate($0, from: outputX, to: sourceX) }
let sy = (0..<height).map { coordinate($0, from: outputY, to: sourceY) }
var rim = [UInt8](repeating: 0, count: width * height * 4)
for y in 0..<height {
    for x in 0..<width where !inner.contains(CGPoint(x: x, y: y)) {
        let index = (y * width + x) * 4
        let from = (sy[y] * source.width + sx[x]) * 4
        rim[index..<(index + 4)] = original[from..<(from + 4)]
    }
}

try FileManager.default.createDirectory(atPath: output, withIntermediateDirectories: true)
let provider = CGDataProvider(data: Data(rim) as CFData)!
let image = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                    bytesPerRow: width * 4, space: colorSpace, bitmapInfo: CGBitmapInfo(rawValue: alphaInfo),
                    provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
let target = URL(fileURLWithPath: "\(output)/forest-rim.png")
let destination = CGImageDestinationCreateWithURL(target as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, image, nil)
precondition(CGImageDestinationFinalize(destination))

let saved = CGImageSourceCreateWithURL(target as CFURL, nil)!
let actual = CGImageSourceCreateImageAtIndex(saved, 0, nil)!
precondition(actual.width == width && actual.height == height)
let checked = readPixels(actual)
for y in 0..<height {
    for x in 0..<width {
        let expectedAlpha: UInt8 = inner.contains(CGPoint(x: x, y: y)) ? 0 : 255
        precondition(checked[(y * width + x) * 4 + 3] == expectedAlpha)
    }
}
print("PASS: \(width)×\(height) forest rim with exact \(Int(inner.width))×\(Int(inner.height)) transparent field")
