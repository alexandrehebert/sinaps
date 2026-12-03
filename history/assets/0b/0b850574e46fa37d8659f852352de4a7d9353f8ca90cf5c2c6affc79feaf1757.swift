// From epsilon/: swift art/source/round-17-arena/canopy/pack.swift
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let rim = URL(fileURLWithPath: "art/exports/arena-review-v2/forest-rim.png")
let target = URL(fileURLWithPath: "art/exports/arena-review-v4/forest-canopy-leaves.png")
let decoded = CGImageSourceCreateWithURL(rim as CFURL, nil)!
let source = CGImageSourceCreateImageAtIndex(decoded, 0, nil)!
let width = source.width
let height = source.height
precondition(width == 744 && height == 764)

let occupiedBand = 94..<118
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let alphaMode = CGImageAlphaInfo.premultipliedLast.rawValue

func raster(_ image: CGImage) -> [UInt8] {
    var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: image.width, height: image.height,
                                bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                space: colorSpace, bitmapInfo: alphaMode)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    }
    return bytes
}

struct Cutting {
    let selection: CGPath
    let placement: CGAffineTransform
    let ochre: Bool

    init(_ points: [(Int, Int)], sourceRoot: CGPoint, hangingRoot: CGPoint,
         angle: CGFloat, scale: CGFloat, ochre: Bool) {
        let path = CGMutablePath()
        path.addLines(between: points.map { CGPoint(x: $0.0, y: $0.1) })
        path.closeSubpath()
        selection = path
        placement = CGAffineTransform(translationX: -sourceRoot.x, y: -sourceRoot.y)
            .concatenating(CGAffineTransform(scaleX: scale, y: scale))
            .concatenating(CGAffineTransform(rotationAngle: angle))
            .concatenating(CGAffineTransform(translationX: hangingRoot.x, y: hangingRoot.y))
        self.ochre = ochre
    }
}

// Cut the tip clusters from the already-registered illustration, then stagger their hanging roots.
let cuttings = [
    Cutting([(98, 43), (114, 34), (141, 38), (146, 46), (157, 49), (157, 58),
             (147, 59), (152, 70), (146, 77), (128, 72), (114, 75), (107, 72), (103, 61)],
            sourceRoot: CGPoint(x: 124, y: 45), hangingRoot: CGPoint(x: 112, y: 76),
            angle: 0.28, scale: 1.18, ochre: false),
    Cutting([(284, 34), (297, 23), (310, 27), (319, 19), (340, 19), (348, 31),
             (345, 43), (350, 57), (336, 62), (328, 70), (309, 69), (307, 57), (292, 56)],
            sourceRoot: CGPoint(x: 318, y: 33), hangingRoot: CGPoint(x: 322, y: 69),
            angle: -0.19, scale: 1.18, ochre: true),
    Cutting([(636, 28), (650, 21), (670, 26), (680, 31), (692, 32), (701, 43),
             (710, 45), (710, 56), (704, 64), (707, 71), (695, 78), (681, 82),
             (665, 85), (655, 79), (659, 66), (648, 61), (637, 58), (628, 51)],
            sourceRoot: CGPoint(x: 675, y: 49), hangingRoot: CGPoint(x: 680, y: 79),
            angle: 0.17, scale: 1.05, ochre: true),
]

func smooth(_ x: Double, _ lower: Double, _ upper: Double) -> Double {
    let t = min(max((x - lower) / (upper - lower), 0), 1)
    return t * t * (3 - 2 * t)
}

let input = raster(source)
let workingHeight = occupiedBand.upperBound
var foliage = [UInt8](repeating: 0, count: width * workingHeight * 4)
for cutting in cuttings {
    let inverse = cutting.placement.inverted()
    let bounds = cutting.selection.boundingBoxOfPath.applying(cutting.placement).integral
        .intersection(CGRect(x: 0, y: 0, width: width, height: workingHeight))
    for y in Int(bounds.minY)..<Int(bounds.maxY) {
        for x in Int(bounds.minX)..<Int(bounds.maxX) {
            let sample = CGPoint(x: CGFloat(x) + 0.5, y: CGFloat(y) + 0.5).applying(inverse)
            guard cutting.selection.contains(sample) else { continue }
            let pixel = (Int(sample.y) * width + Int(sample.x)) * 4
            let red = Double(input[pixel])
            let green = Double(input[pixel + 1])
            let blue = Double(input[pixel + 2])
            let warmth = cutting.ochre ? green - blue : min(red - blue, red - green)
            let alpha = smooth(warmth, 0, 24) * smooth(Double(y), 55, 78)
            let dest = (y * width + x) * 4
            foliage[dest] = UInt8(red * alpha)
            foliage[dest + 1] = UInt8(green * alpha)
            foliage[dest + 2] = UInt8(blue * alpha)
            foliage[dest + 3] = UInt8(255 * alpha)
        }
    }
}

// Keep the arena origin and transparent space for the engine's separately rendered shadow.
foliage.append(contentsOf: repeatElement(0, count: width * (height - workingHeight) * 4))

try FileManager.default.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
let provider = CGDataProvider(data: Data(foliage) as CFData)!
let image = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                    bytesPerRow: width * 4, space: colorSpace, bitmapInfo: CGBitmapInfo(rawValue: alphaMode),
                    provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
let encoder = CGImageDestinationCreateWithURL(target as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(encoder, image, nil)
precondition(CGImageDestinationFinalize(encoder))

let readback = CGImageSourceCreateWithURL(target as CFURL, nil)!
let saved = CGImageSourceCreateImageAtIndex(readback, 0, nil)!
let output = raster(saved)
precondition(saved.width == width && saved.height == height)
let inside = (36..<708).filter { x in occupiedBand.contains { y in output[(y * width + x) * 4 + 3] > 120 } }
precondition(inside.count > 30 && inside.count < 170)
var minX = width
var minY = height
var maxX = -1
var maxY = -1
for y in 0..<height {
    for x in 0..<width where output[(y * width + x) * 4 + 3] > 0 {
        minX = min(minX, x)
        minY = min(minY, y)
        maxX = max(maxX, x)
        maxY = max(maxY, y)
    }
}
precondition(maxY >= occupiedBand.lowerBound && maxY < workingHeight)
print("PASS: \(width)×\(height) RGBA, alpha bounds x \(minX)...\(maxX), y \(minY)...\(maxY), \(inside.count) playfield columns")
