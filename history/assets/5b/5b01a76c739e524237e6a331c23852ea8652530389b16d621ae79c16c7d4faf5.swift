// Run from epsilon/: swift art/source/round-17-arena/walls/export.swift
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let source = "art/exports/arena-review-v3/walls/"
let output = "art/exports/arena-review-v4/walls/"
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let alphaInfo = CGImageAlphaInfo.premultipliedLast.rawValue

func load(_ path: String) -> CGImage {
    let url = URL(fileURLWithPath: path)
    let file = CGImageSourceCreateWithURL(url as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(file, 0, nil)!
}

func canvas(_ width: Int, _ height: Int) -> CGContext {
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                            bytesPerRow: width * 4, space: colorSpace, bitmapInfo: alphaInfo)!
    context.interpolationQuality = .none
    return context
}

func draw(_ image: CGImage, in context: CGContext, at rect: CGRect) {
    let flipped = CGRect(x: rect.minX, y: CGFloat(context.height) - rect.maxY,
                         width: rect.width, height: rect.height)
    context.draw(image, in: flipped)
}

func slice(_ image: CGImage, x: Int, y: Int = 0, width: Int, height: Int = 68) -> CGImage {
    image.cropping(to: CGRect(x: x, y: y, width: width, height: height))!
}

func alpha(_ image: CGImage, x: Int, y: Int) -> UInt8 {
    let reader = canvas(1, 1)
    reader.draw(slice(image, x: x, y: y, width: 1, height: 1), in: CGRect(x: 0, y: 0, width: 1, height: 1))
    return reader.data!.assumingMemoryBound(to: UInt8.self)[3]
}

func save(_ image: CGImage, _ name: String, empty: [(Int, Int)], solid: [(Int, Int)]) {
    let path = output + name + ".png"
    let target = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL,
                                                  UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(target, image, nil)
    precondition(CGImageDestinationFinalize(target))
    let written = load(path)
    precondition(written.width == image.width && written.height == image.height)
    precondition(empty.allSatisfy { alpha(written, x: $0.0, y: $0.1) == 0 }, "Unexpected spill in \(name)")
    precondition(solid.allSatisfy { alpha(written, x: $0.0, y: $0.1) == 255 }, "Missing wall in \(name)")
    print("PASS: \(name) · \(written.width)×\(written.height) · native alpha and placement")
}

func run(_ image: CGImage, cut: Range<Int>, width: Int) -> CGImage {
    let context = canvas(width + 12, 68)
    let section = slice(image, x: cut.lowerBound, width: cut.count)
    draw(section, in: context, at: CGRect(x: 4, y: 0, width: width + 4, height: 68))
    return context.makeImage()!
}

func corner(top: CGImage, foot: CGImage, extensionStone: CGImage, onRight: Bool) -> CGImage {
    let context = canvas(108, 116)
    let x = onRight ? 48 : 0
    draw(top, in: context, at: CGRect(x: 0, y: 0, width: 108, height: 68))
    // At the turn, the wall running toward the viewer conceals the rear frontal courses.
    // Continue the top surface with another piece of the original peach stone.
    let edgeX = onRight ? x + 7 : x + 5
    draw(extensionStone, in: context, at: CGRect(x: edgeX, y: 10, width: 47, height: 44))
    draw(foot, in: context, at: CGRect(x: x, y: 48, width: 60, height: 68))
    return context.makeImage()!
}

try FileManager.default.createDirectory(atPath: output, withIntermediateDirectories: true)
let upper = load(source + "border-top.png")
let lower = load(source + "border-bottom.png")
let oneA = run(upper, cut: 1..<51, width: 48)
let oneB = run(lower, cut: 166..<205, width: 48)
let twoA = run(upper, cut: 87..<199, width: 96)
let twoB = run(lower, cut: 2..<96, width: 96)
let cornerLeft = corner(top: twoA, foot: oneB,
                        extensionStone: slice(upper, x: 125, y: 6, width: 34, height: 19),
                        onRight: false)
let cornerRight = corner(top: twoB, foot: oneA,
                         extensionStone: slice(lower, x: 57, y: 7, width: 35, height: 22),
                         onRight: true)

let sides = [(0, 0), (0, 30)]
save(oneA, "wall-1x1-a", empty: sides, solid: [(27, 16)])
save(oneB, "wall-1x1-b", empty: sides, solid: [(27, 16)])
save(twoA, "wall-2x1-a", empty: sides, solid: [(27, 16), (75, 16)])
save(twoB, "wall-2x1-b", empty: sides, solid: [(27, 16), (75, 16)])
save(cornerLeft, "wall-corner-left", empty: sides + [(78, 76)], solid: [(27, 16), (75, 16), (27, 64)])
save(cornerRight, "wall-corner-right", empty: sides + [(27, 76)], solid: [(27, 16), (75, 16), (75, 64)])
