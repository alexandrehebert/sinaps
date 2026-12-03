// Run from epsilon. Registers the ImageGen skin paint to the existing East silhouette.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let srgb = CGColorSpace(name: CGColorSpace.sRGB)!
let layout = CGImageAlphaInfo.premultipliedLast.rawValue
let sourceRoot = "art/source/round-17-arena/charlie/finish/"
let basePath = "art/exports/arena-review-v1/charlie-east.png"
let outPath = "art/exports/arena-review-v4/charlie-east-finish-v1.png"

struct Raster {
    let context: CGContext
    var width: Int { context.width }
    var height: Int { context.height }
    var bytes: UnsafeMutablePointer<UInt8> { context.data!.assumingMemoryBound(to: UInt8.self) }

    init(_ path: String) {
        let url = URL(fileURLWithPath: path)
        let file = CGImageSourceCreateWithURL(url as CFURL, nil)!
        let image = CGImageSourceCreateImageAtIndex(file, 0, nil)!
        context = CGContext(data: nil, width: image.width, height: image.height,
                            bitsPerComponent: 8, bytesPerRow: image.width * 4,
                            space: srgb, bitmapInfo: layout)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    }

    func pixel(x: Int, y: Int) -> Pixel {
        let index = (y * width + x) * 4
        return Pixel(r: Int(bytes[index]), g: Int(bytes[index + 1]),
                     b: Int(bytes[index + 2]), a: Int(bytes[index + 3]))
    }

    func paint(x: Int, y: Int, with brush: Pixel, opacity: Int) {
        let index = (y * width + x) * 4
        for (channel, value) in [brush.r, brush.g, brush.b].enumerated() {
            bytes[index + channel] = UInt8(clamping: (value * opacity + brush.a / 2) / brush.a)
        }
    }
}

struct Pixel {
    let r: Int
    let g: Int
    let b: Int
    let a: Int

    var isRedFabric: Bool { r * 100 > g * 124 && r * 100 > b * 122 }
    var isGreen: Bool { g >= r + 3 && g >= b }
    var isGreenPaint: Bool { g >= r - 26 && g >= b - 5 }
}

// Each pair gives the x coordinate in the original texture and the ImageGen painting.
// The final two segments keep the edges of the collar and the tip of the snout registered.
let landmarks = [(0, 19), (326, 1700), (349, 1830), (411, 2154)]
func paintX(_ x: Int) -> Int {
    for (left, right) in zip(landmarks, landmarks.dropFirst()) where x <= right.0 {
        return left.1 + ((x - left.0) * (right.1 - left.1) + (right.0 - left.0) / 2) / (right.0 - left.0)
    }
    return landmarks.last!.1
}

let master = Raster(sourceRoot + "master-east-finish-v1.png")
let base = Raster(basePath)
let output = Raster(basePath)
precondition(base.width == 412 && base.height == 56)
var changed = 0

for y in 1..<(base.height - 1) {
    for x in 1..<(base.width - 1) {
        let original = base.pixel(x: x, y: y)
        guard original.a >= 240,
              base.pixel(x: x - 1, y: y).a >= 240,
              base.pixel(x: x + 1, y: y).a >= 240,
              base.pixel(x: x, y: y - 1).a >= 240,
              base.pixel(x: x, y: y + 1).a >= 240 else { continue }
        let brush = master.pixel(x: paintX(x), y: 225 + y * 5)
        guard brush.a >= 240 else { continue }
        switch x {
        case 315...350:
            // The red collar, sprig, and folds keep the fitted master art.
            guard original.isGreen, brush.isGreenPaint, !brush.isRedFabric else { continue }
        case 351...411:
            // Keep the eye, smile and lip silhouette by restricting changes to visible green skin.
            guard original.isGreen, brush.isGreenPaint else { continue }
        default:
            break
        }
        output.paint(x: x, y: y, with: brush, opacity: original.a)
        changed += 1
    }
}

let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: outPath) as CFURL,
                                                  UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, output.context.makeImage()!, nil)
precondition(CGImageDestinationFinalize(destination))
let written = Raster(outPath)
precondition((0..<base.height).allSatisfy { y in
    (0..<base.width).allSatisfy { x in base.pixel(x: x, y: y).a == written.pixel(x: x, y: y).a }
})
print("PASS: East \(written.width)×\(written.height), original alpha exact, \(changed) registered paint pixels")
