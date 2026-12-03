// From epsilon/: swift art/source/round-14-arena/bricks/export.swift
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let sourcePath = "art/source/round-14-arena/bricks/bricks-master-v1.png"
let exportDirectory = URL(fileURLWithPath: "art/exports/arena-review-v1", isDirectory: true)
let sourceURL = URL(fileURLWithPath: sourcePath)
let source = CGImageSourceCreateWithURL(sourceURL as CFURL, nil)!
let master = CGImageSourceCreateImageAtIndex(source, 0, nil)!
precondition(master.width == 1536 && master.height == 1024)
try FileManager.default.createDirectory(at: exportDirectory, withIntermediateDirectories: true)

let swatches = [
    (name: "brick-top.png", crop: CGRect(x: 0, y: 0, width: 768, height: 1024), width: 48, height: 32),
    (name: "brick-face.png", crop: CGRect(x: 768, y: 260, width: 768, height: 572), width: 48, height: 16),
]

for swatch in swatches {
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
    let context = CGContext(data: nil, width: swatch.width, height: swatch.height, bitsPerComponent: 8,
                            bytesPerRow: swatch.width * 4, space: colorSpace,
                            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.interpolationQuality = .none
    let sourceCrop = master.cropping(to: swatch.crop)!
    context.draw(sourceCrop, in: CGRect(x: 0, y: 0, width: swatch.width, height: swatch.height))

    let target = exportDirectory.appendingPathComponent(swatch.name)
    let output = CGImageDestinationCreateWithURL(target as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(output, context.makeImage()!, nil)
    precondition(CGImageDestinationFinalize(output))

    let writtenSource = CGImageSourceCreateWithURL(target as CFURL, nil)!
    let result = CGImageSourceCreateImageAtIndex(writtenSource, 0, nil)!
    precondition(result.width == swatch.width && result.height == swatch.height)
    precondition(result.alphaInfo == .none || result.alphaInfo == .noneSkipLast)
    print("PASS: \(swatch.name) · \(result.width)×\(result.height) · opaque")
}
