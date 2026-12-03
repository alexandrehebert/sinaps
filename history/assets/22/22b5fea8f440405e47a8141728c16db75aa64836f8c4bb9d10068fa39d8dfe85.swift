// See README.md for the six source rectangles.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let directory = "art/source/round-17-arena/walls/refinement/"
let exports = "art/exports/arena-review-v4/walls/"
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let alphaInfo = CGImageAlphaInfo.premultipliedLast.rawValue

struct Piece {
    let name: String
    let columns: Int
    let rows: Int
    let emptyCorner: Int?
}

let pieces = [
    Piece(name: "wall-1x1-a", columns: 1, rows: 1, emptyCorner: nil),
    Piece(name: "wall-2x1-a", columns: 2, rows: 1, emptyCorner: nil),
    Piece(name: "wall-corner-left", columns: 2, rows: 2, emptyCorner: 1),
    Piece(name: "wall-1x1-b", columns: 1, rows: 1, emptyCorner: nil),
    Piece(name: "wall-2x1-b", columns: 2, rows: 1, emptyCorner: nil),
    Piece(name: "wall-corner-right", columns: 2, rows: 2, emptyCorner: 0),
]

func load(_ path: String) -> CGImage {
    let file = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(file, 0, nil)!
}

func canvas(_ width: Int, _ height: Int) -> CGContext {
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                            bytesPerRow: width * 4, space: colorSpace, bitmapInfo: alphaInfo)!
    context.interpolationQuality = .none
    return context
}

func encode(_ image: CGImage, _ path: String) {
    let output = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL,
                                                  UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(output, image, nil)
    precondition(CGImageDestinationFinalize(output))
}

func pixels(_ image: CGImage) -> CGContext {
    let context = canvas(image.width, image.height)
    context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    return context
}

func alpha(_ context: CGContext, x: Int, y: Int) -> UInt8 {
    return context.data!.assumingMemoryBound(to: UInt8.self)[y * context.bytesPerRow + x * 4 + 3]
}

func removeFringe(_ context: CGContext) {
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    for y in 0..<context.height {
        for x in 0..<context.width {
            let index = y * context.bytesPerRow + x * 4
            let opacity = Int(data[index + 3])
            if opacity == 0 { continue }
            let red = Int(data[index]) * 255 / opacity
            let green = Int(data[index + 1]) * 255 / opacity
            let blue = Int(data[index + 2]) * 255 / opacity
            let redKeyPixel = red >= 150 && green <= 72 && blue <= 74 && red - green >= 90
            if opacity < 80 || redKeyPixel {
                for channel in 0..<4 { data[index + channel] = 0 }
            }
        }
    }
}

func alphaBounds(_ image: CGImage) -> CGRect {
    let data = pixels(image)
    var left = image.width
    var top = image.height
    var right = -1
    var bottom = -1
    for y in 0..<image.height {
        for x in 0..<image.width where alpha(data, x: x, y: y) >= 112 {
            left = min(left, x)
            right = max(right, x)
            top = min(top, y)
            bottom = max(bottom, y)
        }
    }
    precondition(left < right && top < bottom, "The region contains no stone")
    return CGRect(x: left, y: top, width: right - left + 1, height: bottom - top + 1)
}

let arguments = Array(CommandLine.arguments.dropFirst())
precondition(arguments.count == pieces.count, "Six x,y,w,h rectangles required")
let board = load(directory + "low-walls-v2.png")
for (piece, argument) in zip(pieces, arguments) {
    let rect = argument.split(separator: ",").compactMap { Int($0) }
    precondition(rect.count == 4)
    let sourceRect = CGRect(x: rect[0], y: rect[1], width: rect[2], height: rect[3])
    let region = board.cropping(to: sourceRect)!
    let bounds = alphaBounds(region)
    let paint = region.cropping(to: bounds)!
    let width = 48 * piece.columns
    let height = 48 * piece.rows
    let target = canvas(width + 12, height + 20)
    let drawWidth = width + 2
    let drawHeight = height + 4
    target.draw(paint, in: CGRect(x: 5, y: target.height - 4 - drawHeight,
                                  width: drawWidth, height: drawHeight))
    removeFringe(target)

    let path = exports + piece.name + "-v2.png"
    let image = target.makeImage()!
    encode(image, path)
    let written = load(path)
    let data = pixels(written)
    precondition(written.width == width + 12 && written.height == height + 20)
    precondition((0..<written.height).allSatisfy { alpha(data, x: 0, y: $0) == 0 && alpha(data, x: written.width - 1, y: $0) == 0 }, "Clipped outline")
    for column in 0..<piece.columns {
        precondition(alpha(data, x: 6 + column * 48 + 24, y: 20) >= 112, "Missing cap for \(piece.name)")
    }
    if let open = piece.emptyCorner {
        precondition(alpha(data, x: 6 + open * 48 + 24, y: 76) == 0, "Closed corner for \(piece.name)")
        precondition(alpha(data, x: 6 + (1 - open) * 48 + 24, y: 76) >= 112, "Missing leg for \(piece.name)")
    }
    print("PASS \(piece.name) · \(written.width)×\(written.height) · footprint and transparency")
}
